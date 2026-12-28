// FilterMenu hook: the Apply button's text follows data-lu-apply-label (the locale).
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/filter_menu_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {readFileSync, writeFileSync, mkdtempSync} from "node:fs"
import {tmpdir} from "node:os"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

let FilterMenu
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  Object.assign(globalThis, {window: dom.window, document: dom.window.document})
  const dir = mkdtempSync(join(tmpdir(), "lu-filter-"))
  writeFileSync(join(dir, "filter_menu.mjs"), readFileSync(join(here, "../../priv/static/ledger_ui/hooks/filter_menu.js"), "utf8"))
  FilterMenu = (await import(pathToFileURL(join(dir, "filter_menu.mjs")))).default
}

function mount(attrs) {
  document.body.innerHTML = `<span id="fm" ${attrs}>
    <button data-lu-trigger>Filtros</button>${attrs.includes("no-count") ? "" : `<span data-part="filter-count" data-lu-count hidden>0</span>`}
    <span data-part="filter-popup" hidden><div data-lu-group="s[]" data-lu-type="multiple">
      <input type="checkbox" name="s[]" value="a" data-lu-count="2" checked>
    </div><button data-lu-clear>Limpar</button><button data-lu-apply>Aplicar</button></span></span>`
  const el = document.getElementById("fm")
  const hook = Object.assign({el, pushEvent() {}, pushEventTo() {}}, FilterMenu)
  hook.mounted()
  return el
}

test("Apply keeps the locale's label once refreshed", {skip}, () => {
  const el = mount('data-lu-locale="pt_BR" data-lu-apply-label="Aplicar" data-lu-results-label="resultados"')
  assert.match(el.querySelector("[data-lu-apply]").textContent, /^Aplicar · 2$/)
})

test("Apply falls back to English with no label", {skip}, () => {
  const el = mount("")
  assert.match(el.querySelector("[data-lu-apply]").textContent, /^Apply · 2$/)
})

test("without the trigger count (show_count={false}) the options keep their data-lu-count untouched", {skip}, () => {
  const el = mount('data-no-count')
  const input = el.querySelector('input[name="s[]"]')
  assert.equal(input.hidden, false)
  assert.equal(input.style.display, "")
  assert.equal(input.dataset.luCount, "2")
  assert.equal(el.querySelector("[data-part=filter-count]"), null)
})

test("show_count=\"multi\": the trigger count stays hidden with 1 applied value", {skip}, () => {
  const el = mount('data-x')
  const c = el.querySelector("[data-part=filter-count]")
  c.dataset.luCountMin = "2"
  el.querySelector('input[name="s[]"]').defaultChecked = true
  const hook = Object.assign({el, pushEvent() {}, pushEventTo() {}}, FilterMenu)
  hook.mounted()
  hook.refresh()
  assert.equal(c.textContent, "1")
  assert.equal(c.dataset.luN, "1")
  assert.ok(c.hidden)
})

test("fmt: the translated date.display_format (data-lu-date-format) writes the custom period", {skip}, () => {
  const el = mount('data-lu-locale="fr" data-lu-date-format="d.m.Y"')
  const hook = Object.assign({el, pushEvent() {}, pushEventTo() {}}, FilterMenu)
  assert.equal(hook.fmt("2026-03-05"), "05.03.2026")
  el.dataset.luDateFormat = "j/n/y"
  assert.equal(hook.fmt("2026-03-05"), "5/3/26")
  el.dataset.luDateFormat = "j M Y"
  assert.match(hook.fmt("2026-03-05"), /^5 mars 2026$|^5 mars\.? 2026$/)
})

test("fmt: without data-lu-date-format pt_BR and Intl are as before", {skip}, () => {
  const el = mount('data-lu-locale="pt_BR"')
  const hook = Object.assign({el, pushEvent() {}, pushEventTo() {}}, FilterMenu)
  assert.equal(hook.fmt("2026-03-05"), "05/03/2026")
  el.dataset.luLocale = "es"
  assert.equal(hook.fmt("2026-03-05"), "05/03/2026")
  el.dataset.luLocale = "en-US"
  assert.equal(hook.fmt("2026-03-05"), "03/05/2026")
  el.removeAttribute("data-lu-locale")
  assert.equal(hook.fmt("2026-03-05"), "2026-03-05")
})

test("fmt: a year below 100 is not turned into 19xx", {skip}, () => {
  const el = mount('data-lu-locale="en-US"')
  const hook = Object.assign({el, pushEvent() {}, pushEventTo() {}}, FilterMenu)
  assert.doesNotMatch(hook.fmt("0050-03-05"), /19/)
  assert.match(hook.fmt("0050-03-05"), /^03\/05\/(00)?50$/)
  el.dataset.luDateFormat = "d/m/Y"
  assert.equal(hook.fmt("0050-03-05"), "05/03/50")
  const dm = new Date(0); dm.setUTCFullYear(50, 2, 5)
  assert.equal(dm.getUTCFullYear(), 50)
})
