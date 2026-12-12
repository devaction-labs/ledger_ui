// The sortable hook places the dragged card once a frame, not once a `pointermove`: many moves in a frame are one
// `elementsFromPoint`, the geometry is read before anything is written, and a drop (or a cancel, or the hook leaving)
// does not wait for the frame.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/sortable_frame_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

// The frames are run by hand: `frame()` runs what was asked for with `requestAnimationFrame`.
const frames = new Map()
let frameId = 0
const frame = () => { const run = [...frames.values()]; frames.clear(); run.forEach((fn) => fn()) }
const raf = (fn) => { frames.set(++frameId, fn); return frameId }
const caf = (id) => { frames.delete(id) }

// `hits`: calls of `elementsFromPoint`; `log`: the order of the layout reads ("r") and of the writes on the lists ("w").
let hits = 0
let log = []
let sortable
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  const w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, getComputedStyle: w.getComputedStyle.bind(w), requestAnimationFrame: raf, cancelAnimationFrame: caf})
  // jsdom has no layout: lists are 200px-wide columns side by side (data-left), cards 40px tall with a 10px gap.
  const CARD = 40, GAP = 10
  const rectOf = (el) => {
    let r
    if (el.matches("[data-list]")) r = {left: Number(el.dataset.left), top: 0, width: 200, height: 400}
    else {
      const list = el.parentElement
      const pos = Array.from(list.children).filter((c) => !c.hasAttribute("data-drop-slot")).indexOf(el)
      r = {left: Number(list.dataset.left), top: GAP + pos * (CARD + GAP), width: 200, height: CARD}
    }
    return {...r, right: r.left + r.width, bottom: r.top + r.height, x: r.left, y: r.top}
  }
  w.HTMLElement.prototype.getBoundingClientRect = function () { log.push("r"); return rectOf(this) }
  document.elementsFromPoint = (x, y) => {
    hits++
    log.push("r")
    return Array.from(document.querySelectorAll("[data-list]")).filter((l) => {
      const r = rectOf(l)
      return x >= r.left && x < r.right && y >= r.top && y < r.bottom
    })
  }
  window.matchMedia = () => ({matches: true}) // reduced motion: the drop lands at once
  sortable = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/sortable.js")))).default
}

// Two columns "todo" (a1 a2 a3) and "done" (b1) in one board.
function mount() {
  document.body.innerHTML =
    `<div id="board" phx-hook="LedgerUI.Sortable" data-event="moved">` +
    `<div data-list="todo" data-left="0"><div data-id="a1" id="a1">A1</div><div data-id="a2" id="a2">A2</div><div data-id="a3" id="a3">A3</div></div>` +
    `<div data-list="done" data-left="300"><div data-id="b1" id="b1">B1</div></div></div>`
  const el = document.getElementById("board")
  const pushed = []
  const hook = Object.assign(Object.create(sortable), {el, pushEvent(e, p) { pushed.push([e, p]) }, pushEventTo(t, e, p) { pushed.push([e, p, t]) }})
  hook.mounted()
  // the writes on the lists: `data-over` and the slot going in
  el.querySelectorAll("[data-list]").forEach((list) => {
    for (const name of ["setAttribute", "removeAttribute", "insertBefore", "appendChild"]) {
      const real = list[name].bind(list)
      list[name] = (...args) => { log.push("w"); return real(...args) }
    }
  })
  const $ = (id) => document.getElementById(id)
  const ptr = (type, target, x, y) => {
    const ev = new window.MouseEvent(type, {bubbles: true, cancelable: true, clientX: x, clientY: y, button: 0})
    Object.assign(ev, {pointerId: 1, isPrimary: true, pointerType: "mouse"})
    target.dispatchEvent(ev)
  }
  return {hook, el, $, pushed,
    list: (id) => el.querySelector(`[data-list=${id}]`),
    down: (target, x, y) => ptr("pointerdown", target, x, y),
    move: (x, y) => ptr("pointermove", window, x, y),
    up: (x, y) => ptr("pointerup", window, x, y),
    ghost: () => document.querySelector("[data-drag-ghost]"),
    slot: () => document.querySelector("[data-drop-slot]")}
}

test("many pointermoves in one frame are one elementsFromPoint", {skip}, () => {
  const t = mount()
  t.down(t.$("a1"), 50, 20)
  t.move(60, 30)
  assert.ok(t.ghost(), "the lift itself does not wait for a frame")
  assert.ok(t.slot(), "and the card is placed once when it lifts")
  hits = 0
  for (let i = 0; i < 25; i++) t.move(100 + i * 10, 15)
  assert.equal(hits, 0, "a pointermove reads nothing")
  assert.ok(!t.list("done").hasAttribute("data-over"), "nothing is written before the frame")
  frame()
  assert.equal(hits, 1, "the frame looks under the last position, once")
  assert.ok(t.list("done").hasAttribute("data-over"))
  assert.ok(!t.list("todo").hasAttribute("data-over"))
  assert.equal(t.slot().parentElement, t.list("done"))
  assert.match(t.ghost().style.transform, /^translate\(290px, 5px\) /, "the copy is at the last position (340, 15), held where it was picked")
  // a frame with no move since the last one places nothing
  frame()
  assert.equal(hits, 1)
  t.up(340, 15)
  assert.equal(hits, 1, "the drop has nothing left to place")
  assert.deepEqual(t.pushed, [["moved", {id: "a1", from: "todo", to: "done", index: 0}]])
  t.hook.destroyed()
})

test("in a frame the geometry is read before the lists are written", {skip}, () => {
  const t = mount()
  t.down(t.$("b1"), 350, 20)
  t.move(350, 30)
  frame()
  log = []
  t.move(50, 70)
  frame()
  assert.ok(log.includes("r") && log.includes("w"))
  assert.ok(/^r+w+$/.test(log.join("")), `reads, then writes (${log.join("")})`)
  assert.equal(t.slot().nextElementSibling.id, "a2", "y=70 is past a1's middle (30), before a2's (80)")
  t.up(50, 70)
  t.hook.destroyed()
})

test("a drop right after a move, with no frame in between, lands on the last position", {skip}, () => {
  const t = mount()
  t.down(t.$("a1"), 50, 20)
  t.move(60, 30)
  hits = 0
  t.move(350, 15); t.move(50, 300); t.move(350, 300)
  assert.equal(hits, 0)
  assert.ok(!t.list("done").hasAttribute("data-over"), "still waiting for the frame")
  t.up(350, 300)
  assert.equal(hits, 1, "the drop placed the last position itself")
  assert.deepEqual(t.pushed, [["moved", {id: "a1", from: "todo", to: "done", index: 1}]], "below b1: after it")
  assert.equal(frames.size, 0, "no frame is left behind")
  assert.equal(t.ghost(), null)
  assert.equal(t.slot(), null)
  assert.ok(!t.el.querySelector("[data-over]"))
  assert.equal(t.hook.drag, null)
  t.hook.destroyed()
})

test("Escape and destroyed with a frame pending: the frame is cancelled and nothing is placed", {skip}, () => {
  const t = mount()
  t.down(t.$("a1"), 50, 20)
  t.move(60, 30)
  hits = 0
  t.move(350, 15)
  window.dispatchEvent(new window.KeyboardEvent("keydown", {key: "Escape", bubbles: true}))
  assert.equal(frames.size, 0)
  assert.equal(hits, 0, "a cancel does not place the last position")
  assert.deepEqual(t.pushed, [])
  assert.equal(t.hook.drag, null)

  t.down(t.$("a1"), 50, 20)
  t.move(60, 30)
  hits = 0
  t.move(350, 15)
  assert.ok(frames.size > 0)
  t.hook.destroyed()
  assert.equal(frames.size, 0, "destroyed cancels every frame of the drag")
  frame()
  assert.equal(hits, 0)
  assert.equal(t.ghost(), null)
  assert.ok(!t.el.querySelector("[data-over]"))
  assert.deepEqual(t.pushed, [])
})

test("without requestAnimationFrame every move is placed at once", {skip}, () => {
  const saved = [globalThis.requestAnimationFrame, globalThis.cancelAnimationFrame]
  delete globalThis.requestAnimationFrame
  delete globalThis.cancelAnimationFrame
  try {
    const t = mount()
    t.down(t.$("a1"), 50, 20)
    t.move(60, 30)
    t.move(350, 15)
    assert.ok(t.list("done").hasAttribute("data-over"))
    t.up(350, 15)
    assert.deepEqual(t.pushed, [["moved", {id: "a1", from: "todo", to: "done", index: 0}]])
    t.hook.destroyed()
  } finally {
    [globalThis.requestAnimationFrame, globalThis.cancelAnimationFrame] = saved
  }
})
