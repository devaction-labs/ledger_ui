// The select hook as a pillbox without a search box (`search={false}`, #162): open, move, choose, remove.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/pillbox_no_search_test.mjs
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
  w.Element.prototype.scrollIntoView = function () {}
  select = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/select.js")))).default
}

const CLS = {chip: "chip", remove: "rm", icon: "ic", right: "rt", ck: "ck", more: "mr"}

// As the server draws `<.pillbox search={false}>` with "a" chosen: no input in the control or in the panel.
function mount() {
  document.body.innerHTML = ""
  const form = document.createElement("form")
  const el = document.createElement("div")
  el.id = "lic"
  el.dataset.luCls = JSON.stringify(CLS)
  el.dataset.luPillbox = ""
  el.dataset.luMultiple = ""
  el.dataset.luRemovable = ""
  el.dataset.luSearch = "none"
  el.dataset.luValue = JSON.stringify([{value: "a", label: "A1"}])
  const o = (v, l, sel) => `<button type="button" role="option" data-part="listbox-option" data-lu-value="${v}" data-lu-label="${l}" aria-selected="${sel}"><span><span>${l}</span><span data-part="listbox-option-description">desc</span></span></button>`
  el.innerHTML =
    `<span data-part="select-control" role="combobox" tabindex="0" aria-expanded="false">` +
    `<span data-part="select-chip" data-lu-value="a" data-lu-label="A1">A1<button type="button" data-part="select-chip-remove" data-lu-remove="a">x</button></span></span>` +
    `<div data-part="select-panel" hidden><div role="listbox" data-lu-list>${o("a", "A1", true)}${o("b", "B1", false)}${o("c", "C1", false)}</div><div data-lu-empty hidden></div></div>` +
    `<select name="lic[]" hidden multiple><option value="" selected></option><option value="a" selected>A1</option></select>`
  form.appendChild(el)
  document.body.appendChild(form)
  const h = Object.assign(Object.create(select), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h}
}

const ctrl = (el) => el.querySelector('[data-part="select-control"]')
const row = (el, v) => el.querySelector(`[data-part="listbox-option"][data-lu-value="${v}"]`)
const press = (target, k) => target.dispatchEvent(new window.KeyboardEvent("keydown", {key: k, bubbles: true, cancelable: true}))
const vals = (el) => [...el.querySelector("select").options].map((o) => o.value)
const chips = (el) => [...el.querySelectorAll('[data-part="select-chip"]')].map((c) => c.dataset.luValue)

test("pillbox without search: the keyboard opens, moves and chooses", {skip}, () => {
  const {el} = mount()
  press(ctrl(el), "ArrowDown")
  assert.equal(ctrl(el).getAttribute("aria-expanded"), "true")
  assert.equal(el.querySelector("[data-part=select-panel]").hidden, false)
  assert.equal(ctrl(el).getAttribute("aria-activedescendant"), el.querySelector("[data-hl]").id)
  press(ctrl(el), "ArrowDown")
  assert.equal(el.querySelector("[data-hl]").dataset.luValue, "b")
  press(ctrl(el), "Enter")
  assert.deepEqual(vals(el), ["", "a", "b"])
  assert.deepEqual(chips(el), ["a", "b"])
  assert.equal(row(el, "b").getAttribute("aria-selected"), "true")
  press(ctrl(el), "Escape")
  assert.equal(ctrl(el).getAttribute("aria-expanded"), "false")
  assert.equal(el.querySelector("[data-part=select-panel]").hidden, true)
})

test("pillbox without search: a click chooses and the chip's x removes", {skip}, () => {
  const {el, h} = mount()
  h.click({target: ctrl(el), preventDefault() {}, stopPropagation() {}})
  assert.equal(ctrl(el).getAttribute("aria-expanded"), "true")
  h.click({target: row(el, "c").querySelector("span"), preventDefault() {}, stopPropagation() {}})
  assert.deepEqual(chips(el), ["a", "c"], "the row stays open and the choice is a chip")
  assert.equal(ctrl(el).getAttribute("aria-expanded"), "true")
  h.click({target: el.querySelector('[data-lu-remove="a"]'), preventDefault() {}, stopPropagation() {}})
  assert.deepEqual(chips(el), ["c"])
  assert.deepEqual(vals(el), ["", "c"])
  assert.equal(row(el, "a").getAttribute("aria-selected"), "false")
})

test("pillbox without search: Backspace removes the last chip", {skip}, () => {
  const {el} = mount()
  press(ctrl(el), "Backspace")
  assert.deepEqual(chips(el), [])
  assert.deepEqual(vals(el), [""])
})
