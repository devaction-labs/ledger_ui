// The select hook with `multiple`, a placeholder and the search in the panel: emptying the selection (#159).
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/select_multiple_clear_test.mjs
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
  Object.assign(globalThis, {window: w, document: w.document, MutationObserver: w.MutationObserver, Event: w.Event, CSS: {escape: (s) => s}})
  globalThis.ResizeObserver = class { observe() {} unobserve() {} disconnect() {} }
  w.Element.prototype.scrollIntoView = function () {}
  select = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/select.js")))).default
}

const CLS = {chip: "chip", remove: "rm", icon: "ic", right: "rt", ck: "ck", more: "mr"}

// As the server draws `multiple removable clearable placeholder="Todos"` with value ["pending"]: the search
// field is in the panel, not in the control.
function mount() {
  document.body.innerHTML = ""
  const form = document.createElement("form")
  const el = document.createElement("div")
  el.id = "status"
  el.dataset.luCls = JSON.stringify(CLS)
  el.dataset.luPlaceholder = "Todos"
  el.dataset.luMultiple = ""
  el.dataset.luRemovable = ""
  el.dataset.luValue = JSON.stringify([{value: "pending", label: "Pendente"}])
  el.innerHTML =
    `<span data-part="select-control">` +
    `<span data-part="select-chip" data-lu-value="pending" data-lu-label="Pendente">Pendente<button type="button" data-part="select-chip-remove" data-lu-remove="pending">x</button></span>` +
    `<button type="button" data-lu-clear>c</button><svg></svg></span>` +
    `<div data-part="select-panel" hidden><div data-part="select-panel-search"><input data-lu-q></div>` +
    `<div role="listbox" data-lu-list>` +
    `<button type="button" data-part="listbox-option" data-lu-value="pending" aria-selected="true">Pendente</button>` +
    `<button type="button" data-part="listbox-option" data-lu-value="received" aria-selected="false">Recebido</button>` +
    `</div><div data-lu-empty hidden></div></div>` +
    `<select name="status_key" hidden multiple><option value="" selected></option><option value="pending" selected>Pendente</option></select>`
  form.appendChild(el)
  document.body.appendChild(form)
  const h = Object.assign(Object.create(select), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  let inputs = 0
  el.addEventListener("input", () => inputs++)
  return {el, h, inputs: () => inputs}
}

const row = (el, v) => el.querySelector(`[data-part="listbox-option"][data-lu-value="${v}"]`)
const opts = (el) => [...el.querySelector("select").options].map((o) => o.value)
const ph = (el) => el.querySelectorAll('[data-part="select-control"] > [data-part="select-value"][data-ph]')

const paths = {
  "choosing the marked option again": (el, h) => h.choose(row(el, "pending")),
  "the chip's remove button": (el, h) => h.click({target: el.querySelector("[data-lu-remove]"), preventDefault() {}, stopPropagation() {}}),
  "the clear button": (el, h) => h.click({target: el.querySelector("[data-lu-clear]"), preventDefault() {}, stopPropagation() {}}),
}

for (const [name, run] of Object.entries(paths)) {
  test(`emptying the selection by ${name} does not throw and syncs everything (#159)`, {skip}, () => {
    const {el, h, inputs} = mount()
    assert.doesNotThrow(() => run(el, h))
    assert.deepEqual(opts(el), [""], "hidden select")
    assert.equal(inputs(), 1, "one input event")
    assert.equal(ph(el).length, 1, "placeholder in the control")
    assert.equal(ph(el)[0].textContent, "Todos")
    assert.equal(el.querySelector('[data-part="select-chip"]'), null)
    assert.equal(row(el, "pending").getAttribute("aria-selected"), "false")
    // the hook is in sync with the DOM: choosing again marks again
    h.choose(row(el, "pending"))
    assert.deepEqual(opts(el), ["", "pending"])
    assert.equal(el.querySelectorAll('[data-part="select-chip"]').length, 1)
    assert.equal(ph(el).length, 0)
  })
}
