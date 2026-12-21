// The select hook draws the tone dot of the chosen option in the control and the label of the field in ink.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/select_value_dot_test.mjs
// jsdom is a devDependency (npm install): the tests are skipped when it cannot be found, and fail when CI=true.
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
  Object.assign(globalThis, {window: w, document: w.document, MutationObserver: w.MutationObserver, Event: w.Event, KeyboardEvent: w.KeyboardEvent, CSS: {escape: (s) => s}})
  globalThis.ResizeObserver = class { observe() {} unobserve() {} disconnect() {} }
  w.Element.prototype.scrollIntoView = function () {}
  select = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/select.js")))).default
}

const CLS = {chip: "chip", remove: "rm", icon: "ic", right: "rt", ck: "ck", more: "mr"}
const DOT = '<span data-part="listbox-option-dot" class="size-2 shrink-0 rounded-full bg-neg" aria-hidden="true"></span>'
const HEX = '<span data-part="listbox-option-dot" class="size-2 shrink-0 rounded-full" style="background-color:#7b5cd6" aria-hidden="true"></span>'

function mount(value) {
  document.body.innerHTML = ""
  const el = document.createElement("div")
  el.id = "sel"
  el.dataset.luCls = JSON.stringify(CLS)
  el.dataset.luPlaceholder = "Pick"
  document.body.appendChild(el)
  const opts = [
    {value: "a", label: "Cancelado", dot: DOT},
    {value: "b", label: "Roxo", dot: HEX},
    {value: "c", label: "Sem tom", dot: ""}
  ]
  const rows = opts
    .map((o, i) => `<button type="button" id="r${i}" role="option" data-part="listbox-option" data-lu-value="${o.value}" aria-selected="${o.value === value}">${o.dot}${o.label}</button>`)
    .join("")
  const chosen = opts.find((o) => o.value === value)
  el.dataset.luValue = JSON.stringify(chosen ? [{value: chosen.value, label: chosen.label}] : [])
  el.innerHTML =
    `<span data-part="select-control" tabindex="0"><span data-part="select-value"${chosen ? "" : " data-ph"}>${chosen ? chosen.label : "Pick"}</span><input data-lu-q hidden><svg></svg></span>` +
    `<div data-part="select-panel" hidden><div role="listbox" data-lu-list>${rows}</div><div data-lu-empty hidden></div></div>` +
    `<select name="f[v]" hidden></select>`
  const h = Object.assign(Object.create(select), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h}
}

const dot = (el) => el.querySelector('[data-part="select-value-dot"]')
const row = (el, v) => el.querySelector(`[data-part="listbox-option"][data-lu-value="${v}"]`)

test("choosing a toned option draws its dot in the control, without a round-trip", {skip}, () => {
  const {el, h} = mount("c")
  assert.equal(dot(el), null)
  h.choose(row(el, "a"))
  assert.equal(el.querySelector('[data-part="select-value"]').textContent, "Cancelado")
  assert.ok(dot(el).classList.contains("bg-neg"))
  assert.ok(dot(el).classList.contains("size-2"))
  assert.equal(dot(el).getAttribute("aria-hidden"), "true")
  assert.equal(dot(el).nextElementSibling.dataset.part, "select-value")
  h.destroyed()
})

test("the dot follows the choice: hex in style, then gone for an option without tone", {skip}, () => {
  const {el, h} = mount("a")
  h.choose(row(el, "b"))
  assert.equal(dot(el).style.backgroundColor, "rgb(123, 92, 214)")
  assert.ok(!dot(el).classList.contains("bg-neg"))
  h.choose(row(el, "c"))
  assert.equal(dot(el), null)
  h.choose(row(el, "a"))
  assert.equal(dot(el).hasAttribute("style"), false)
  h.destroyed()
})

test("the search of the field shows the chosen label in ink (data-sel), the real placeholder stays muted", {skip}, () => {
  const {el, h} = mount("a")
  const qi = el.querySelector("input[data-lu-q]")
  h.showSearch()
  assert.equal(qi.placeholder, "Cancelado")
  assert.ok(qi.hasAttribute("data-sel"))
  const empty = mount(null)
  empty.h.showSearch()
  const q2 = empty.el.querySelector("input[data-lu-q]")
  assert.equal(q2.placeholder, "Pick")
  assert.equal(q2.hasAttribute("data-sel"), false)
  h.destroyed()
  empty.h.destroyed()
})

test("a label cut with an ellipsis gets its full name as title on hover; a whole one gets none", {skip}, () => {
  const {el, h} = mount("a")
  const r = row(el, "a")
  r.innerHTML = '<span data-part="listbox-option-label"> Centro Medico Santa Barbara </span>'
  const l = r.firstChild
  const over = () => l.dispatchEvent(new window.Event("pointerover", {bubbles: true}))
  Object.defineProperty(l, "scrollWidth", {value: 300, configurable: true})
  Object.defineProperty(l, "clientWidth", {value: 100, configurable: true})
  over()
  assert.equal(l.title, "Centro Medico Santa Barbara")
  Object.defineProperty(l, "scrollWidth", {value: 100, configurable: true})
  over()
  assert.equal(l.hasAttribute("title"), false)
  h.destroyed()
})
