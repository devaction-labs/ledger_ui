// The motion of the flow hook: a card added in the browser, its branch, the menu and the zoom; nothing moves with
// `prefers-reduced-motion`, and the board ends the same.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/flow_motion_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"

const require = createRequire(import.meta.url)
let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

let flow
let still = false
let anims = []
if (JSDOM) {
  const w = new JSDOM("<!doctype html><body></body>", {url: "https://example.test/"}).window
  w.matchMedia = () => ({matches: still})
  Object.assign(globalThis, {window: w, document: w.document, CustomEvent: w.CustomEvent, getComputedStyle: w.getComputedStyle.bind(w)})
  w.SVGElement.prototype.getTotalLength = () => 10
  w.SVGElement.prototype.getPointAtLength = () => ({x: 0, y: 0})
  w.Element.prototype.animate = function (frames, opts) {
    const a = {el: this, frames, opts, cancelled: false, cancel() { this.cancelled = true }}
    anims.push(a)
    return a
  }
  flow = (await import("../../priv/static/ledger_ui/hooks/flow.js")).default
}

function mount({reduce = false} = {}) {
  still = reduce
  anims = []
  document.body.innerHTML = `<div id="f" data-branch>
    <div data-flow-stage style="width:900px;height:600px"><svg></svg>
      <div data-node="a" style="left:0;top:0"><button data-part="flow-handle" data-side="b">+</button></div></div>
    <template data-flow-template="node" data-type="cond" data-branches='[{"label":"Sim","tone":"pos"},{"label":"Não","tone":"neg"}]'><div data-part="flow-node"></div></template>
    <template data-flow-template="ghost"><div data-part="flow-node"><small data-slot="sub"></small></div></template>
    <template data-flow-template="label" data-type="pos"><span data-edge-label></span></template>
    <template data-flow-template="label" data-type="neg"><span data-edge-label></span></template>
    <div data-part="flow-menu" hidden><button data-flow-type="cond">c</button></div>
    <button data-flow-zoom="in">+</button><button data-flow-zoom="fit">fit</button></div>`
  const el = document.getElementById("f")
  const h = Object.assign(Object.create(flow), {el, pushEvent() {}})
  h.mounted()
  const click = (sel) => el.querySelector(sel).dispatchEvent(new window.MouseEvent("click", {bubbles: true}))
  return {h, el, click}
}
const board = (el) => ({nodes: el.querySelectorAll("[data-node]").length, paths: el.querySelectorAll("path[data-edge]").length, labels: el.querySelectorAll("[data-edge-label]").length})

test("a condition: the card first, then its branch, with no overshoot; the paths are clean at the end", {skip}, () => {
  const {h, el, click} = mount()
  click("[data-part=flow-handle]")
  assert.equal(anims.length, 1, "the menu")
  click("[data-flow-type=cond]")
  const cards = anims.filter((a) => a.el.dataset.part === "flow-node")
  assert.deepEqual(cards.map((a) => a.opts.delay), [0, 80, 80])
  assert.ok(anims.every((a) => a.opts.easing === "cubic-bezier(.2,.8,.2,1)" && a.opts.fill === "backwards"))
  const lines = anims.filter((a) => a.el.tagName === "path")
  assert.equal(lines.length, 3)
  lines.forEach((a) => a.onfinish())
  assert.ok(lines.every((a) => !a.el.hasAttribute("pathLength") && !a.el.style.strokeDasharray))
  assert.deepEqual(board(el), {nodes: 4, paths: 3, labels: 2})
  h.destroyed()
})

test("the zoom glides, a second one takes over, and a click that changes nothing does not move", {skip}, () => {
  const {h, el, click} = mount()
  click("[data-flow-zoom=fit]")
  assert.equal(anims.length, 0)
  click("[data-flow-zoom=in]")
  click("[data-flow-zoom=in]")
  assert.equal(anims.length, 2)
  assert.ok(anims[0].cancelled)
  assert.equal(anims[1].frames[1].transform, "scale(1.2)")
  assert.equal(el.querySelector("[data-flow-stage]").style.transform, "scale(1.2)")
  h.destroyed()
})

test("reduced motion: no animation and the same board", {skip}, () => {
  const {h, el, click} = mount({reduce: true})
  click("[data-part=flow-handle]")
  click("[data-flow-type=cond]")
  click("[data-flow-zoom=in]")
  assert.equal(anims.length, 0)
  assert.deepEqual(board(el), {nodes: 4, paths: 3, labels: 2})
  assert.ok([...el.querySelectorAll("path")].every((p) => !p.hasAttribute("pathLength") && !p.style.strokeDasharray))
  h.destroyed()
})
