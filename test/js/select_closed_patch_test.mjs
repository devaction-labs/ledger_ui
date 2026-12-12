// The select hook and a patch that arrives while the list is closed: `updated` draws what shows (the value,
// the chips, the hidden <select>) and leaves the walk over the options to the next opening.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/select_closed_patch_test.mjs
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

const flush = () => new Promise((r) => setTimeout(r, 0))
const CLS = {chip: "chip", remove: "rm", icon: "ic", right: "rt", ck: "ck", more: "mr"}
const ITEM = '[data-part="listbox-option"][data-lu-value]'
const esc = (s) => s.replace(/&/g, "&amp;").replace(/"/g, "&quot;")
const CHECK = '<span data-part="listbox-option-right"><svg data-icon="check"></svg></span>'

// The root as the server renders it for `value` over the options `opts` ({value, label}): the chips (or the
// single value), the hidden <select>, the rows with `aria-selected` and the check, the footer count.
function draw(el, value, {multiple, opts, bare = false}) {
  const chosen = value.map((v) => opts.find((o) => o.value === v) || {value: v, label: v})
  el.dataset.luValue = JSON.stringify(chosen)
  const rows = opts.map((o, i) => {
    const on = value.includes(o.value)
    // `bare`: rows drawn without `aria-selected` (hand-written markup); the hook writes "false" on them
    const aria = bare && !on ? "" : ` aria-selected="${on}"`
    return `<button type="button" id="${el.id}-r${i}" role="option" data-part="listbox-option" data-lu-value="${esc(o.value)}"${aria}>${o.label}${on ? CHECK : ""}</button>`
  })
  const control = multiple
    ? chosen.map((c) => `<span data-part="select-chip" data-lu-value="${esc(c.value)}" data-lu-label="${c.label}">${c.label}</span>`).join("")
    : `<span data-part="select-value"${chosen.length ? "" : " data-ph"}>${chosen.length ? chosen[0].label : "Pick"}</span>`
  el.innerHTML =
    `<span data-part="select-control" tabindex="0">${control}<svg></svg></span>` +
    `<div data-part="select-panel" hidden><div role="listbox" data-lu-list>${rows.join("")}</div>` +
    `<span data-lu-footer-count>${value.length} of ${opts.length}</span><div data-lu-empty hidden></div></div>` +
    `<select name="f[v]" hidden ${multiple ? "multiple" : ""}>${multiple ? '<option value="" selected></option>' : ""}${chosen.map((c) => `<option value="${esc(c.value)}" selected>${c.label}</option>`).join("")}</select>`
}

const options = (n) => Array.from({length: n}, (_, i) => ({value: "o" + (i + 1), label: "Option " + (i + 1)}))

function mount(value = ["o1"], {multiple = false, opts = options(40), bare = false, id = "sel"} = {}) {
  document.body.innerHTML = ""
  const form = document.createElement("form")
  const el = document.createElement("div")
  el.id = id
  el.dataset.luCls = JSON.stringify(CLS)
  el.dataset.luPlaceholder = "Pick"
  el.dataset.luFooterCount = "%{count} of %{total}"
  if (multiple) el.dataset.luMultiple = ""
  form.appendChild(el)
  document.body.appendChild(form)
  draw(el, value, {multiple, opts, bare})
  const h = Object.assign(Object.create(select), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  // A patch: the server's markup over the browser's, then `updated`.
  const patch = (v, o = {}) => { draw(el, v, {multiple, opts, bare, ...o}); h.updated() }
  return {el, h, form, patch}
}

const trigger = (el) => el.querySelector('[data-part="select-value"]').textContent
const chips = (el) => [...el.querySelectorAll('[data-part="select-chip"]')].filter((c) => !c.hidden).map((c) => c.dataset.luValue)
const values = (el) => [...el.querySelector("select").options].filter((o) => o.value && o.selected).map((o) => o.value)
const aria = (el) => [...el.querySelectorAll('[data-lu-value][aria-selected="true"]')].map((r) => r.dataset.luValue)
const checked = (el) => [...el.querySelectorAll(`${ITEM}`)].filter((r) => r.querySelector('[data-part="listbox-option-right"] svg')).map((r) => r.dataset.luValue)
const row = (el, v) => [...el.querySelectorAll(ITEM)].find((r) => r.dataset.luValue === v)
const footer = (el) => el.querySelector("[data-lu-footer-count]").textContent
const lit = (el) => [...el.querySelectorAll("[data-hl]")].map((r) => r.dataset.luValue)
const panel = (el) => el.querySelector('[data-part="select-panel"]').outerHTML

// Counts what walks the options: the hook's own passes and the listing of the rows.
function watch(h, el) {
  const calls = {syncItems: 0, filter: 0, renderFooter: 0, items: 0, visible: 0, listed: 0}
  for (const n of ["syncItems", "filter", "renderFooter", "items", "visible"]) {
    const f = select[n]
    h[n] = function (...a) { calls[n]++; return f.apply(this, a) }
  }
  const list = el.querySelector("[data-lu-list]")
  const qsa = list.querySelectorAll.bind(list)
  list.querySelectorAll = (s) => { if (s === ITEM) calls.listed++; return qsa(s) }
  return calls
}

test("a patch on a closed select does not walk the options", {skip}, () => {
  const {el, h} = mount(["o7"], {opts: options(500)})
  const calls = watch(h, el)
  for (let i = 0; i < 5; i++) h.updated() // ticks: the server drew the same thing
  assert.deepEqual(calls, {syncItems: 0, filter: 0, renderFooter: 0, items: 0, visible: 0, listed: 0})
  assert.equal(h._items, null, "the options are not listed")
  assert.equal(trigger(el), "Option 7")
  h.destroyed()
})

test("a closed patch that changes the value does not walk the options either, and the trigger shows the new label", {skip}, () => {
  const {el, h, patch} = mount(["o7"], {opts: options(500)})
  draw(el, ["o300"], {multiple: false, opts: options(500)})
  const calls = watch(h, el) // the list is a new node after `draw`
  h.updated()
  assert.deepEqual(calls, {syncItems: 0, filter: 0, renderFooter: 0, items: 0, visible: 0, listed: 0})
  assert.equal(trigger(el), "Option 300")
  assert.deepEqual(values(el), ["o300"])
  assert.equal(el.querySelector('[data-part="select-control"]').getAttribute("aria-expanded"), "false")
  patch([])
  assert.equal(trigger(el), "Pick")
  assert.ok(el.querySelector('[data-part="select-value"]').hasAttribute("data-ph"))
  assert.deepEqual(values(el), [])
  h.destroyed()
})

test("multiple: a closed patch that changes the value draws the server's chips and hidden <select>", {skip}, () => {
  const {el, h, patch} = mount(["o1"], {multiple: true})
  h.choose(row(el, "o10")) // the person's choice, then the server's value wins
  assert.deepEqual(chips(el), ["o1", "o10"])
  patch(["o3", "o4"])
  assert.deepEqual(chips(el), ["o3", "o4"])
  assert.deepEqual(values(el), ["o3", "o4"])
  assert.deepEqual(aria(el), ["o3", "o4"])
  h.destroyed()
})

test("opening after a closed patch: aria-selected, the checks, the footer and the lit row are the new value's", {skip}, () => {
  const {el, h, patch} = mount(["o2", "o5"], {multiple: true})
  patch(["o9", "o12", "o30"])
  h.setOpen(true)
  assert.deepEqual(aria(el), ["o9", "o12", "o30"])
  assert.deepEqual(checked(el), ["o9", "o12", "o30"])
  assert.equal(footer(el), "3 of 40")
  assert.deepEqual(lit(el), ["o9"])
  assert.equal(el.querySelectorAll(`${ITEM}:not([aria-selected])`).length, 0)
  assert.equal(el.querySelector('[data-part="select-control"]').getAttribute("aria-expanded"), "true")
  h.destroyed()
})

test("the person's choice survives a closed patch that redraws the rows, at once and on opening", {skip}, () => {
  const {el, h, patch} = mount(["o1"], {multiple: true})
  h.choose(row(el, "o10"))
  patch(["o1"]) // a tick: the rows come back as the server drew them (o1 only)
  assert.deepEqual(chips(el), ["o1", "o10"])
  assert.deepEqual(values(el), ["o1", "o10"])
  assert.deepEqual(aria(el), ["o1", "o10"])
  assert.deepEqual(checked(el), ["o1", "o10"])
  h.setOpen(true)
  assert.deepEqual(aria(el), ["o1", "o10"])
  assert.equal(footer(el), "2 of 40") // the server drew "1 of 40"
  h.destroyed()
})

test("a chosen value with quotes and backslashes is found again after a closed patch", {skip}, () => {
  const odd = {value: 'a"b\\c]', label: "Odd"}
  const opts = [...options(5), odd]
  const {el, h, patch} = mount(["o1"], {opts})
  h.choose(row(el, odd.value))
  patch(["o1"], {opts})
  assert.equal(trigger(el), "Odd")
  assert.deepEqual(aria(el), [odd.value])
  assert.deepEqual(values(el), [odd.value])
  h.destroyed()
})

test("a chosen value the list does not show (server search) keeps the patch cheap", {skip}, () => {
  const {el, h} = mount(["gone"], {opts: options(50)})
  const calls = watch(h, el)
  h.updated()
  assert.equal(calls.syncItems + calls.filter + calls.listed, 0)
  assert.equal(trigger(el), "gone")
  h.destroyed()
})

test("the options the server changed while closed are counted and marked on opening", {skip}, () => {
  const {el, h, patch} = mount(["o2"], {multiple: true, bare: true})
  patch(["o2"], {opts: options(8)})
  h.setOpen(true)
  assert.equal(footer(el), "1 of 8")
  assert.deepEqual(aria(el), ["o2"])
  assert.equal(el.querySelectorAll(`${ITEM}[aria-selected="false"]`).length, 7) // drawn without the attribute
  assert.equal(h.items().length, 8)
  h.destroyed()
})

// The same patches, then the opening: once as the hook does it (deferred), once with the full render forced
// right after each closed patch (what `updated` did before). The panel must come out the same.
for (const multiple of [false, true]) {
  test(`opening after closed patches draws the same panel as rendering at each patch (multiple: ${multiple})`, {skip}, () => {
    const run = (eager) => {
      const {el, h, patch} = mount(["o2"], {multiple, bare: true})
      const step = (v, o) => { patch(v, o); if (eager) h.render() }
      step(["o2"])
      h.choose(row(el, "o6"))
      step(["o2"])
      step(["o11"])
      step(["o11"], {opts: options(25)})
      h.setOpen(true)
      const out = {panel: panel(el), control: el.querySelector('[data-part="select-control"]').outerHTML, values: values(el), active: h.active && h.active.dataset.luValue}
      h.destroyed()
      return out
    }
    assert.deepEqual(run(false), run(true))
  })
}

test("the keyboard opens a list brought up to date; Escape and a new closed patch start over", {skip}, () => {
  const {el, h, patch} = mount(["o2"])
  patch(["o20"])
  const ctrl = el.querySelector('[data-part="select-control"]')
  ctrl.dispatchEvent(new window.KeyboardEvent("keydown", {key: "ArrowDown", bubbles: true}))
  assert.equal(h.isOpen, true)
  assert.deepEqual(aria(el), ["o20"])
  assert.deepEqual(lit(el), ["o20"])
  assert.equal(footer(el), "1 of 40")
  ctrl.dispatchEvent(new window.KeyboardEvent("keydown", {key: "ArrowDown", bubbles: true}))
  assert.deepEqual(lit(el), ["o21"])
  h.setOpen(false)
  patch(["o5"])
  assert.equal(trigger(el), "Option 5")
  h.setOpen(true)
  assert.deepEqual(aria(el), ["o5"])
  assert.deepEqual(lit(el), ["o5"])
  h.destroyed()
})

test("a patch on an open select still renders everything at once", {skip}, () => {
  const {el, h, patch} = mount(["o2"], {multiple: true})
  h.setOpen(true)
  const calls = watch(h, el)
  patch(["o2", "o3"])
  assert.equal(h.isOpen, true)
  assert.deepEqual(aria(el), ["o2", "o3"])
  assert.equal(footer(el), "2 of 40")
  assert.ok(calls.syncItems >= 1 && calls.filter >= 1 && calls.renderFooter >= 1)
  h.destroyed()
})

test("a form reset after a closed patch gives back the server's value, rows included", {skip}, async () => {
  const {el, h, form, patch} = mount(["o1"], {multiple: true})
  patch(["o4"])
  h.choose(row(el, "o9"))
  patch(["o4"])
  form.dispatchEvent(new window.Event("reset", {bubbles: true}))
  await flush()
  assert.deepEqual(chips(el), ["o4"])
  assert.deepEqual(aria(el), ["o4"])
  assert.equal(footer(el), "1 of 40")
  h.destroyed()
})
