// The panel of the select (Fase 8): position() never sets `height`, `max-height` is min(282, room - 14),
// `data-side` says where it opens, the width is max(field, 220) and the empty row names what was searched.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/select_panel_test.mjs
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

let select
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  const w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, MutationObserver: w.MutationObserver, Event: w.Event, CSS: {escape: (s) => s}})
  globalThis.ResizeObserver = class { observe() {} unobserve() {} disconnect() {} }
  w.Element.prototype.scrollIntoView = function () { this.dataset.scrolled = "" }
  select = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/select.js")))).default
}

const CLS = {chip: "chip", remove: "rm", icon: "ic", right: "rt", ck: "ck", more: "mr"}

function mount({rect, content = 400, emptyQ, popWidth} = {}) {
  document.body.innerHTML = ""
  window.innerHeight = 800
  window.innerWidth = 1000
  const el = document.createElement("div")
  el.id = "sel1"
  el.dataset.luCls = JSON.stringify(CLS)
  el.dataset.luValue = JSON.stringify([{value: "o2", label: "Option 2"}])
  if (emptyQ) el.dataset.luEmptyQ = emptyQ
  el.innerHTML =
    `<span data-part="select-control"><span data-part="select-value" data-ph>Pick</span><input data-lu-q hidden><svg></svg></span>` +
    `<div data-part="select-panel" hidden><div role="listbox" data-lu-list>` +
    [1, 2, 3].map((i) => `<button type="button" data-part="listbox-option" data-lu-value="o${i}" aria-selected="${i === 2}">Option ${i}</button>`).join("") +
    `</div><div data-lu-empty hidden></div></div><select name="f[v]" hidden></select>`
  document.body.appendChild(el)
  const ctrl = el.querySelector('[data-part="select-control"]')
  ctrl.getBoundingClientRect = () => ({left: rect.left ?? 40, right: (rect.left ?? 40) + rect.width, top: rect.top, bottom: rect.top + 36, width: rect.width, height: 36})
  const pop = el.querySelector('[data-part="select-panel"]')
  Object.defineProperty(pop, "scrollHeight", {get: () => content})
  if (popWidth) Object.defineProperty(pop, "offsetWidth", {get: () => popWidth})
  const h = Object.assign(Object.create(select), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h, pop}
}

test("opens downwards: no height, max-height 282, 6px gap, side bottom", {skip}, () => {
  const {h, pop} = mount({rect: {width: 300, top: 100}})
  h.setOpen(true)
  assert.equal(pop.style.height, "")
  assert.equal(pop.style.maxHeight, "282px")
  assert.equal(pop.style.top, "142px")
  assert.equal(pop.dataset.side, "bottom")
  assert.equal(pop.style.width, "300px")
})

test("the width is never under 220px", {skip}, () => {
  const {h, pop} = mount({rect: {width: 120, top: 100}})
  h.setOpen(true)
  assert.equal(pop.style.width, "220px")
})

test("little room below, more above: opens upwards, limited by the room above", {skip}, () => {
  const {h, pop} = mount({rect: {width: 260, top: 700}})
  h.setOpen(true)
  assert.equal(pop.dataset.side, "top")
  assert.equal(pop.style.top, "auto")
  assert.equal(pop.style.bottom, "106px")
  assert.equal(pop.style.maxHeight, "282px")
  assert.equal(pop.style.height, "")
})

test("max-height is the room left minus 14 when it is under 282", {skip}, () => {
  const {h, pop} = mount({rect: {width: 260, top: 400}, content: 100})
  window.innerHeight = 500
  h.setOpen(true)
  // below: 500 - 436 - 14 = 50; above: 386; the content (100) does not fit below: opens upwards
  assert.equal(pop.dataset.side, "top")
  assert.equal(pop.style.maxHeight, "282px")
  const small = mount({rect: {width: 260, top: 30}, content: 400})
  window.innerHeight = 120
  small.h.setOpen(true)
  assert.equal(small.pop.dataset.side, "bottom")
  assert.equal(small.pop.style.maxHeight, "40px")
})

test("opening scrolls the chosen row into view", {skip}, () => {
  const {el, h} = mount({rect: {width: 260, top: 100}})
  h.setOpen(true)
  assert.ok("scrolled" in el.querySelector('[aria-selected="true"]').dataset)
})

test("the empty row names what was searched; without data-lu-empty-q it is the plain text", {skip}, () => {
  const {el, h} = mount({rect: {width: 260, top: 100}, emptyQ: "No status matching “%{q}”"})
  h.setOpen(true)
  const q = el.querySelector("input[data-lu-q]")
  q.value = "xyz"
  q.dispatchEvent(new window.Event("input", {bubbles: true}))
  const empty = el.querySelector("[data-lu-empty]")
  assert.equal(empty.hidden, false)
  assert.equal(empty.textContent, "No status matching “xyz”")

  const plain = mount({rect: {width: 260, top: 100}})
  plain.h.setOpen(true)
  const q2 = plain.el.querySelector("input[data-lu-q]")
  q2.value = "xyz"
  q2.dispatchEvent(new window.Event("input", {bubbles: true}))
  assert.equal(plain.el.querySelector("[data-lu-empty]").textContent, "No results found")
})

test("a panel wider than the field (min-width) near the right edge stays inside the window, 8px of margin", {skip}, () => {
  const {h, pop} = mount({rect: {width: 260, top: 100, left: 800}, popWidth: 420})
  h.setOpen(true)
  assert.equal(pop.style.width, "260px")
  assert.equal(pop.style.left, "572px") // 1000 - 420 - 8
})

test("a wider panel far from the edge keeps the left of the field", {skip}, () => {
  const {h, pop} = mount({rect: {width: 260, top: 100, left: 100}, popWidth: 420})
  h.setOpen(true)
  assert.equal(pop.style.left, "100px")
})

test("without min-width the panel is as wide as the width it was given (current behaviour)", {skip}, () => {
  const near = mount({rect: {width: 300, top: 100, left: 800}})
  near.h.setOpen(true)
  assert.equal(near.pop.style.left, "692px") // 1000 - 300 - 8, offsetWidth 0 falls back to w
  const far = mount({rect: {width: 300, top: 100, left: 100}})
  far.h.setOpen(true)
  assert.equal(far.pop.style.left, "100px")
})
