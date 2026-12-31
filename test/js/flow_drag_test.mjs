// The flow hook while a card is dragged: one update a frame (not one a `pointermove`), geometry read before it is
// written, only the connections of the dragged card redrawn, and a drop that leaves the board as a full redraw would.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/flow_drag_test.mjs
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

// jsdom has no layout: a card is 200x80 at its `left`/`top` (rounded, as `offsetLeft` is), the stage has the size of
// its style. `reads` counts the layout reads, `log` keeps the order of the reads ("r") and of the writes ("w").
let reads = 0
let log = []
let flow
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  const w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, CustomEvent: w.CustomEvent, requestAnimationFrame: raf, cancelAnimationFrame: caf})
  const px = (el, prop, fallback) => {
    const v = parseFloat(el.style[prop])
    return Number.isNaN(v) ? fallback : Math.round(v)
  }
  const offset = (prop, read) => Object.defineProperty(w.HTMLElement.prototype, prop, {configurable: true, get() { reads++; log.push("r"); return read(this) }})
  offset("offsetLeft", (el) => px(el, "left", 0))
  offset("offsetTop", (el) => px(el, "top", 0))
  offset("offsetWidth", (el) => px(el, "width", 200))
  offset("offsetHeight", (el) => px(el, "height", 80))
  // a path has no geometry here: its "length" is the size of its `d`, and the point at a length is that length twice
  w.SVGElement.prototype.getTotalLength = function () { reads++; log.push("r"); return (this.getAttribute("d") || "").length }
  w.SVGElement.prototype.getPointAtLength = function (len) { reads++; log.push("r"); return {x: len, y: len * 2} }
  flow = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/flow.js")))).default
}

// a -> b, a -> c, c -> d (the markup of `<.flow>`: a stage, an svg of `path[data-edge]`, labels and cards).
function mount({attrs = 'data-lu-move-event="moved"', edges = "", labels = ""} = {}) {
  const node = (id, x, y) => `<div data-node="${id}" id="n-${id}" style="left:${x}px;top:${y}px;width:200px"><b>${id}</b><button id="btn-${id}">x</button></div>`
  document.body.innerHTML =
    `<div id="flow" data-part="flow" phx-hook="LedgerUI.Flow" ${attrs}>` +
    `<div data-flow-stage style="width:900px;height:600px"><svg>` +
    `<path data-edge data-from="a" data-to="b"></path><path data-edge data-from="a" data-to="c"></path><path data-edge data-from="c" data-to="d"></path>${edges}` +
    `</svg><span data-edge-label data-from="a" data-to="b" id="l-ab">yes</span><span data-edge-label data-from="c" data-to="d" id="l-cd">no</span>${labels}` +
    node("a", 300, 0) + node("b", 100, 200) + node("c", 500, 200) + node("d", 500, 400) +
    `</div></div>`
  const el = document.getElementById("flow")
  const pushed = []
  const hook = Object.assign(Object.create(flow), {el, pushEvent(e, p) { pushed.push([e, p]) }, pushEventTo(t, e, p) { pushed.push([e, p, t]) }})
  hook.mounted()
  const $ = (id) => document.getElementById(id)
  const ptr = (type, target, x, y, extra = {}) => {
    const ev = new window.MouseEvent(type, {bubbles: true, cancelable: true, clientX: x, clientY: y, button: 0})
    Object.assign(ev, {pointerId: 1, isPrimary: true, pointerType: "mouse", ...extra})
    target.dispatchEvent(ev)
  }
  const paths = () => Array.from(el.querySelectorAll("path[data-edge]"))
  const edge = (from, to) => el.querySelector(`path[data-from="${from}"][data-to="${to}"]`)
  // every write of a path's `d` from now on, as "from>to"
  const drawn = []
  const watch = () => paths().forEach((p) => {
    const set = p.setAttribute.bind(p)
    p.setAttribute = (k, v) => { if (k === "d") { drawn.push(`${p.dataset.from}>${p.dataset.to}`); log.push("w") } return set(k, v) }
  })
  return {hook, el, $, pushed, paths, edge, drawn, watch,
    stage: () => el.querySelector("[data-flow-stage]"),
    snapshot: () => ({
      d: paths().map((p) => p.getAttribute("d")),
      nodes: Array.from(el.querySelectorAll("[data-node]")).map((n) => [n.style.left, n.style.top]),
      labels: Array.from(el.querySelectorAll("[data-edge-label]")).map((l) => [l.style.left, l.style.top]),
      stage: [el.querySelector("[data-flow-stage]").style.width, el.querySelector("[data-flow-stage]").style.height],
    }),
    down: (target, x, y, extra) => ptr("pointerdown", target, x, y, extra),
    move: (x, y, extra) => ptr("pointermove", window, x, y, extra),
    up: (x, y, extra) => ptr("pointerup", window, x, y, extra)}
}

test("the mount draws every connection and its label from the boxes", {skip}, () => {
  const t = mount()
  // a is 300..500 x 0..80, b is 100..300 at 200: from under a's centre (400, 80) to b's top centre (200, 200); the
  // gap is longer than 72px: the line turns in the last 72px above its end
  assert.equal(t.edge("a", "b").getAttribute("d"), "M400 80 V148 Q400 164 384 164 H216 Q200 164 200 180 V200")
  assert.equal(t.edge("c", "d").getAttribute("d"), "M600 280 V400")
  assert.deepEqual([t.$("l-ab").style.left, t.$("l-ab").style.top], ["300px", "164px"])
  assert.deepEqual([t.$("l-cd").style.left, t.$("l-cd").style.top], ["600px", "364px"])
  t.hook.destroyed()
})

test("a connection that skips rows leaves its card, unless another card stands in the way", {skip}, () => {
  const edges = '<path data-edge data-from="a" data-to="d"></path>'
  const t = mount({edges})
  // a's centre is x 400: b ends at 300 and c starts at 500, so the way down to d's row is free
  assert.equal(t.edge("a", "d").getAttribute("d"), "M400 80 V348 Q400 364 416 364 H584 Q600 364 600 380 V400")
  t.$("n-b").style.left = "300px"
  t.hook.updated()
  assert.equal(t.edge("a", "d").getAttribute("d"), "M400 328 V348 Q400 364 416 364 H584 Q600 364 600 380 V400", "b is under a: only the last 72px")

  // a drag decides it too, from the boxes of the last full redraw
  t.down(t.$("n-a"), 350, 20)
  t.move(350, 20); t.move(550, 20)
  frame()
  assert.equal(t.edge("a", "d").getAttribute("d"), "M600 328 V400", "now under c")
  t.up(550, 20)
  assert.equal(t.edge("a", "d").getAttribute("d"), "M600 328 V400", "the drop draws the same")
  t.hook.destroyed()
})

const FREE = "M400 80 V348 Q400 364 416 364 H584 Q600 364 600 380 V400"
const BLOCKED = "M400 328 V348 Q400 364 416 364 H584 Q600 364 600 380 V400"
const skipping = '<path data-edge data-from="a" data-to="d"></path>'

test("a card dragged over the line of two other cards blocks it during the drag, and frees it when it leaves", {skip}, () => {
  const t = mount({edges: skipping})
  assert.equal(t.edge("a", "d").getAttribute("d"), FREE)
  t.down(t.$("n-b"), 150, 220)
  t.move(350, 220)
  frame()
  assert.equal(t.$("n-b").style.left, "300px")
  assert.equal(t.edge("a", "d").getAttribute("d"), BLOCKED, "b is in the way before the drop")
  t.move(150, 220)
  frame()
  assert.equal(t.edge("a", "d").getAttribute("d"), FREE, "b left: the whole line is back in the frame")
  t.move(350, 220)
  frame()
  t.up(350, 220)
  assert.equal(t.edge("a", "d").getAttribute("d"), BLOCKED, "the drop draws the same")
  t.hook.destroyed()
})

test("a card that was blocking a line and is dragged away frees it in the frame", {skip}, () => {
  const t = mount({edges: skipping})
  t.$("n-b").style.left = "300px"
  t.hook.updated()
  assert.equal(t.edge("a", "d").getAttribute("d"), BLOCKED)
  t.down(t.$("n-b"), 350, 220)
  t.move(150, 220)
  frame()
  assert.equal(t.$("n-b").style.left, "100px")
  assert.equal(t.edge("a", "d").getAttribute("d"), FREE)
  t.up(150, 220)
  assert.equal(t.edge("a", "d").getAttribute("d"), FREE)
  t.hook.destroyed()
})

test("a line the dragged card does not change is not written, and its frames read no layout", {skip}, () => {
  const t = mount({edges: skipping})
  t.watch()
  t.down(t.$("n-b"), 150, 220)
  t.move(170, 220)
  frame()
  assert.deepEqual(t.drawn.filter((d) => d === "a>d"), [], "b is still out of the way")
  t.drawn.length = 0
  reads = 0
  t.move(190, 230)
  frame()
  assert.equal(reads, 0, "a later frame reads no layout")
  assert.ok(!t.drawn.includes("a>d"))
  t.move(350, 230)
  frame()
  assert.equal(t.drawn.filter((d) => d === "a>d").length, 1, "written when b gets in the way")
  t.drawn.length = 0
  t.move(360, 240)
  frame()
  assert.ok(!t.drawn.includes("a>d"), "still in the way: not written again")
  t.up(360, 240)
  t.hook.destroyed()
})

test("another card in the way keeps the line short when the dragged card leaves", {skip}, () => {
  const t = mount({edges: skipping})
  t.$("n-c").style.left = "300px"
  t.$("n-b").style.left = "300px"
  t.hook.updated()
  assert.equal(t.edge("a", "d").getAttribute("d"), BLOCKED)
  t.down(t.$("n-b"), 350, 220)
  t.move(150, 220)
  frame()
  assert.equal(t.$("n-b").style.left, "100px")
  assert.equal(t.edge("a", "d").getAttribute("d"), BLOCKED, "c is still in the way")
  t.up(150, 220)
  assert.equal(t.edge("a", "d").getAttribute("d"), BLOCKED)
  t.hook.destroyed()
})

test("many pointermoves in one frame are one update, and only the connections of the dragged card are redrawn", {skip}, () => {
  const t = mount()
  t.watch()
  t.down(t.$("n-a"), 350, 20)
  t.move(352, 20)
  assert.equal(t.$("n-a").hasAttribute("data-grab"), false, "under 4px: still a click")
  reads = 0
  for (let i = 1; i <= 20; i++) t.move(350 + i * 5, 20 + i * 2)
  assert.ok(t.$("n-a").hasAttribute("data-grab"), "past the threshold: the card is grabbed at once")
  assert.equal(t.$("n-a").style.left, "300px", "nothing is written before the frame")
  assert.deepEqual(t.drawn, [])
  assert.equal(reads, 0, "a pointermove reads no layout")
  assert.equal(frames.size, 1, "one frame asked for, whatever the number of moves")

  log = []
  frame()
  assert.equal(t.$("n-a").style.left, "400px")
  assert.equal(t.$("n-a").style.top, "40px")
  assert.deepEqual(t.drawn.sort(), ["a>b", "a>c"], "c>d does not touch the dragged card: it is left alone")
  assert.equal(t.edge("a", "b").getAttribute("d"), "M500 120 V144 Q500 160 484 160 H216 Q200 160 200 176 V200")
  assert.deepEqual([t.$("l-ab").style.left, t.$("l-ab").style.top], ["350px", "160px"], "the label follows its connection")
  assert.ok(reads <= 10, `the first frame measures the dragged card and its two neighbours, not the board (${reads} reads)`)
  assert.ok(!/wr/.test(log.join("")), `no layout read after a write in the frame (${log.join("")})`)
  assert.equal(frames.size, 0)

  // the following frames read nothing: the other cards did not move
  reads = 0
  t.drawn.length = 0
  t.move(460, 70); t.move(470, 80)
  frame()
  assert.equal(reads, 0, "a later frame reads no layout at all")
  assert.deepEqual(t.drawn.sort(), ["a>b", "a>c"])
  assert.equal(t.$("n-a").style.left, "420px")

  // a frame with no move since the last one does nothing
  t.drawn.length = 0
  frame()
  assert.deepEqual(t.drawn, [])
  t.up(470, 80)
  t.hook.destroyed()
})

test("a drop right after a move, with no frame in between, applies the last position and pushes it", {skip}, () => {
  const t = mount()
  t.down(t.$("n-a"), 350, 20)
  t.move(360, 30); t.move(431, 77)
  assert.equal(t.$("n-a").style.left, "300px", "still waiting for the frame")
  t.up(431, 77)
  assert.equal(t.$("n-a").style.left, "381px")
  assert.equal(t.$("n-a").style.top, "57px")
  assert.deepEqual(t.pushed, [["moved", {id: "a", x: 381, y: 57}]])
  assert.equal(frames.size, 0, "the pending frame was cancelled")
  assert.equal(t.$("n-a").hasAttribute("data-grab"), false)
  assert.equal(t.$("n-a").style.cursor, "")
  assert.equal(t.$("n-a").style.zIndex, "")
  assert.equal(t.hook.drag, null)
  // the board is what a full redraw from the real boxes gives
  const after = t.snapshot()
  assert.equal(t.edge("a", "b").getAttribute("d"), "M481 137 V152.5 Q481 168.5 465 168.5 H216 Q200 168.5 200 184.5 V200")
  t.hook.redraw()
  assert.deepEqual(t.snapshot(), after)
  t.hook.destroyed()
})

test("the drop is the same whether the frames ran or not", {skip}, () => {
  const run = (withFrames) => {
    const t = mount({attrs: 'data-lu-move-event="moved" data-branch'})
    t.down(t.$("n-c"), 550, 220)
    for (const [x, y] of [[560, 230], [900, 500], [1300, 900], [700, 260], [640.4, 251.6]]) {
      t.move(x, y)
      if (withFrames) frame()
    }
    t.up(640.4, 251.6)
    const out = {snapshot: t.snapshot(), pushed: t.pushed}
    t.hook.destroyed()
    return out
  }
  const a = run(true)
  const b = run(false)
  assert.deepEqual(a, b)
  assert.deepEqual(a.pushed, [["moved", {id: "c", x: 590, y: 232}]])
  // the stage grew to the farthest point of the card (1250 + 200 + 24, 880 + 80 + 40), also with no frame there
  assert.deepEqual(a.snapshot.stage, ["1474px", "1000px"])
})

test("the stage grows without reading every card each frame", {skip}, () => {
  const t = mount({attrs: 'data-lu-move-event="moved" data-branch'})
  t.down(t.$("n-d"), 550, 420)
  t.move(560, 430)
  frame()
  assert.deepEqual([t.stage().style.width, t.stage().style.height], ["900px", "600px"], "inside the stage: it keeps its size")
  reads = 0
  t.move(1000, 700)
  frame()
  assert.deepEqual([t.stage().style.width, t.stage().style.height], ["1174px", "800px"])
  assert.equal(reads, 0, "the reach of the other cards and the size of the stage were measured once")
  reads = 0
  t.move(1010, 710)
  frame()
  assert.deepEqual([t.stage().style.width, t.stage().style.height], ["1184px", "810px"])
  assert.equal(reads, 2, "only the stage is read again after it grew")
  t.move(600, 440)
  frame()
  assert.deepEqual([t.stage().style.width, t.stage().style.height], ["1184px", "810px"], "it never shrinks during a drag")
  t.up(600, 440)
  t.hook.destroyed()
})

test("destroyed during a drag cancels the pending frame and removes the listeners", {skip}, () => {
  const t = mount()
  t.watch()
  t.down(t.$("n-a"), 350, 20)
  t.move(400, 60)
  assert.equal(frames.size, 1)
  t.hook.destroyed()
  assert.equal(frames.size, 0, "the frame was cancelled")
  frame()
  t.move(500, 90)
  t.up(500, 90)
  assert.equal(frames.size, 0)
  assert.equal(t.$("n-a").style.left, "300px", "nothing moved after the hook left")
  assert.deepEqual(t.drawn, [])
  assert.deepEqual(t.pushed, [])
})

test("a pointercancel ends the drag like a drop, a press that never moves is a click", {skip}, () => {
  const t = mount()
  t.down(t.$("n-a"), 350, 20)
  t.up(350, 20)
  assert.deepEqual(t.pushed, [])
  assert.equal(t.hook.drag, null)
  t.down(t.$("btn-a"), 350, 20)
  assert.equal(t.hook.drag, null, "a button inside the card does not drag")
  t.down(t.$("n-b"), 150, 220)
  t.move(170, 250)
  window.dispatchEvent(Object.assign(new window.MouseEvent("pointercancel", {bubbles: true}), {pointerId: 1}))
  assert.equal(t.$("n-b").style.left, "120px")
  assert.deepEqual(t.pushed, [["moved", {id: "b", x: 120, y: 230}]])
  assert.equal(frames.size, 0)
  t.hook.destroyed()
})

test("a patch in the middle of a drag: the labels and the connections are looked up again", {skip}, () => {
  const t = mount()
  t.down(t.$("n-a"), 350, 20)
  t.move(360, 30)
  frame()
  // the server replaced the label of a>b and added a connection a>d
  t.$("l-ab").remove()
  t.stage().insertAdjacentHTML("beforeend", `<span data-edge-label data-from="a" data-to="b" id="l-new">maybe</span>`)
  t.stage().querySelector("svg").insertAdjacentHTML("beforeend", `<path data-edge data-from="a" data-to="d"></path>`)
  t.hook.updated()
  assert.equal(t.$("l-new").style.left, "305px", "the new label is placed by the patch")
  t.watch()
  t.move(450, 20)
  frame()
  assert.equal(t.$("l-new").style.left, "350px", "and it follows the drag")
  assert.deepEqual(t.drawn.sort(), ["a>b", "a>c", "a>d"])
  t.up(450, 20)
  t.hook.destroyed()
})

test("a connection added in the browser (data-side): its label is measured on the path, after every path is written", {skip}, () => {
  const t = mount({
    edges: `<path data-edge data-from="a" data-to="d" data-side="r"></path><path data-edge data-from="gone" data-to="d" data-side="b"></path>`,
    labels: `<span data-edge-label data-from="a" data-to="d" id="l-ad">x</span><span data-edge-label data-from="gone" data-to="d" id="l-gone">x</span>`,
  })
  assert.equal(t.edge("gone", "d"), null, "a browser connection whose card left goes with it")
  assert.equal(t.$("l-gone"), null)
  const len = t.edge("a", "d").getAttribute("d").length
  assert.equal(t.$("l-ad").style.left, len * 0.55 + "px")
  t.watch()
  t.down(t.$("n-a"), 350, 20)
  t.move(380, 20); t.move(750, 20)
  log = []
  frame()
  assert.deepEqual(t.drawn.sort(), ["a>b", "a>c", "a>d"])
  assert.equal(t.$("l-ad").style.left, t.edge("a", "d").getAttribute("d").length * 0.55 + "px")
  assert.ok(/^r*w+r*$/.test(log.join("")), `reads, the paths, then the measure of the label: never interleaved (${log.join("")})`)
  t.up(750, 20)
  t.hook.destroyed()
})

test("without requestAnimationFrame a move is applied at once", {skip}, () => {
  const saved = globalThis.requestAnimationFrame
  delete globalThis.requestAnimationFrame
  try {
    const t = mount()
    t.down(t.$("n-a"), 350, 20)
    t.move(400, 60)
    assert.equal(t.$("n-a").style.left, "350px")
    t.move(410, 60)
    assert.equal(t.$("n-a").style.left, "360px")
    t.up(410, 60)
    assert.deepEqual(t.pushed, [["moved", {id: "a", x: 360, y: 40}]])
    t.hook.destroyed()
  } finally {
    globalThis.requestAnimationFrame = saved
  }
})
