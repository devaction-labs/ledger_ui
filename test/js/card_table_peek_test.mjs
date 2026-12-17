// The row tooltip (`peek`) and the keyboard click (`on_row_click`) of the card_table hook in jsdom.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/card_table_peek_test.mjs
// jsdom is a devDependency (npm install): the tests are skipped when it cannot be found, and fail when CI=true.
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {readFileSync, writeFileSync, mkdtempSync, mkdirSync} from "node:fs"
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

let hook, win
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  win = dom.window
  Object.assign(globalThis, {window: win, document: win.document, HTMLElement: win.HTMLElement, CustomEvent: win.CustomEvent})
  Object.defineProperty(globalThis, "navigator", {value: {clipboard: {writeText: async () => {}}}, configurable: true})
  globalThis.getComputedStyle = win.getComputedStyle.bind(win)
  const dir = mkdtempSync(join(tmpdir(), "lu-peek-"))
  mkdirSync(join(dir, "hooks")); mkdirSync(join(dir, "lib"))
  const base = join(here, "../../priv/static/ledger_ui")
  const port = (rel) => {
    const src = readFileSync(join(base, rel), "utf8").replaceAll(/from "(\.\.?\/[^"]+)\.js"/g, 'from "$1.mjs"')
    writeFileSync(join(dir, rel.replace(/\.js$/, ".mjs")), src)
  }
  for (const f of ["hooks/card_table.js", "lib/table_select.js", "lib/row_peek.js"]) port(f)
  hook = (await import(pathToFileURL(join(dir, "hooks/card_table.mjs")))).default
}

const CLASSES = JSON.stringify({box: "box-cls", item: "item-cls", key: "key-cls", value: "value-cls", extra: "extra-cls"})

// a table with two columns that may leave (index 1 and 2) and an extra line; `left` are the indexes whose cell is display:none
const table = ({left = [], extra = true, group = false} = {}) => {
  const cell = (i, label) => `<td data-part="table-cell" data-peek-col="${i}"${left.includes(i) ? ' style="display:none"' : ""}>${label}</td>`
  const data = `<div data-part="table-peek-data" hidden>
    <div data-peek-col="1"><span data-peek-key>Issuer</span><span data-peek-value><b id="dup">ACME</b></span></div>
    <div data-peek-col="2"><span data-peek-key>Total</span><span data-peek-value>R$ 10</span></div>
    ${extra ? '<div data-peek-extra>Updated today</div>' : ""}</div>`
  const row = (id) => `<tr id="${id}" data-part="table-row" tabindex="0"><td data-part="table-cell">No. 1${data}</td>${cell(1, "ACME")}${cell(2, "R$ 10")}</tr>`
  document.body.innerHTML = `<table id="t" data-lu-peek="cursor" data-lu-peek-classes='${CLASSES}'><tbody id="b">${row("r1")}${row("r2")}</tbody></table>`
  const h = Object.assign(Object.create(hook), {el: document.getElementById("b")})
  h.mounted()
  return h
}

const move = (el, x = 100, y = 50) =>
  el.dispatchEvent(new win.MouseEvent("mousemove", {bubbles: true, clientX: x, clientY: y}))
const box = () => document.getElementById("t-peek")

test("hover shows only the columns that left, then the extra line, with no delay", {skip}, () => {
  const h = table({left: [2]})
  move(document.querySelector("#r1 td"))
  const b = box()
  assert.ok(b && !b.hidden)
  assert.equal(b.getAttribute("role"), "tooltip")
  assert.equal(b.className, "box-cls")
  assert.deepEqual([...b.querySelectorAll(".key-cls")].map((n) => n.textContent), ["Total"])
  assert.equal(b.querySelector(".value-cls").textContent.trim(), "R$ 10")
  assert.equal(b.querySelector(".extra-cls").textContent.trim(), "Updated today")
  assert.equal(document.getElementById("r1").getAttribute("aria-describedby"), "t-peek")
  assert.equal(b.querySelectorAll("[id]").length, 0, "ids of the copy are dropped")
  h.destroyed()
})

test("the tooltip follows the cursor", {skip}, () => {
  const h = table({left: [1]})
  move(document.querySelector("#r1 td"), 100, 50)
  const first = box().style.transform
  move(document.querySelector("#r1 td"), 130, 80)
  assert.notEqual(box().style.transform, first)
  assert.match(box().style.transform, /translate3d\(144px, 94px/)
  h.destroyed()
})

test("from one row to the next it never hides", {skip}, () => {
  const h = table({left: [1]})
  move(document.querySelector("#r1 td"))
  const b = box()
  let hid = false
  new win.MutationObserver(() => { if (b.hidden) hid = true }).observe(b, {attributes: true, attributeFilter: ["hidden"]})
  move(document.querySelector("#r2 td"))
  assert.equal(b, box(), "same element")
  assert.equal(b.hidden, false)
  assert.equal(document.getElementById("r1").hasAttribute("aria-describedby"), false)
  assert.equal(document.getElementById("r2").getAttribute("aria-describedby"), "t-peek")
  assert.equal(hid, false)
  h.destroyed()
})

test("nothing left and no extra: no tooltip", {skip}, () => {
  const h = table({left: [], extra: false})
  move(document.querySelector("#r1 td"))
  assert.ok(!box() || box().hidden)
  h.destroyed()
})

test("only the extra line when nothing left", {skip}, () => {
  const h = table({left: []})
  move(document.querySelector("#r1 td"))
  assert.equal(box().querySelectorAll(".key-cls").length, 0)
  assert.equal(box().querySelectorAll(".extra-cls").length, 1)
  h.destroyed()
})

test("leaving the table, Esc and a click hide it", {skip}, () => {
  const h = table({left: [1]})
  const root = document.getElementById("b")
  move(document.querySelector("#r1 td"))
  root.dispatchEvent(new win.MouseEvent("mouseleave"))
  assert.equal(box().hidden, true)
  assert.equal(document.getElementById("r1").hasAttribute("aria-describedby"), false)

  move(document.querySelector("#r1 td"))
  assert.equal(box().hidden, false)
  document.dispatchEvent(new win.KeyboardEvent("keydown", {key: "Escape", bubbles: true}))
  assert.equal(box().hidden, true)

  move(document.querySelector("#r1 td"))
  document.querySelector("#r1 td").click()
  assert.equal(box().hidden, true)
  h.destroyed()
})

test("a focused row shows it, a blur hides it", {skip}, () => {
  const h = table({left: [1, 2]})
  const row = document.getElementById("r1")
  row.dispatchEvent(new win.FocusEvent("focusin", {bubbles: true}))
  assert.equal(box().hidden, false)
  assert.deepEqual([...box().querySelectorAll(".key-cls")].map((n) => n.textContent), ["Issuer", "Total"])
  assert.equal(row.getAttribute("aria-describedby"), "t-peek")
  row.dispatchEvent(new win.FocusEvent("focusout", {bubbles: true}))
  assert.equal(box().hidden, true)
  h.destroyed()
})

test("the width changed: updated() rebuilds the content", {skip}, () => {
  const h = table({left: [2]})
  move(document.querySelector("#r1 td"))
  assert.equal(box().querySelectorAll(".key-cls").length, 1)
  document.querySelector("#r1 > td[data-peek-col='1']").style.display = "none"
  h.updated()
  assert.equal(box().querySelectorAll(".key-cls").length, 2)
  h.destroyed()
})

test("destroyed removes the tooltip; a table without data-lu-peek has none", {skip}, () => {
  const h = table({left: [1]})
  move(document.querySelector("#r1 td"))
  h.destroyed()
  assert.equal(box(), null)
  document.getElementById("t").removeAttribute("data-lu-peek")
  const h2 = Object.assign(Object.create(hook), {el: document.getElementById("b")})
  h2.mounted()
  assert.equal(h2.peek, null)
  h2.destroyed()
})

test("Enter and Space on a row with data-ct-act click it; a row without it does nothing", {skip}, () => {
  document.body.innerHTML = `<table id="t"><tbody id="b"><tr id="r1" data-part="table-row" data-ct-act tabindex="0"><td>1</td></tr>
    <tr id="r2" data-part="table-row" tabindex="0"><td>2</td></tr></tbody></table>`
  const h = Object.assign(Object.create(hook), {el: document.getElementById("b")})
  h.mounted()
  let clicks = 0
  document.getElementById("r1").addEventListener("click", () => clicks++)
  document.getElementById("r2").addEventListener("click", () => clicks += 10)
  for (const key of ["Enter", " "]) {
    const ev = new win.KeyboardEvent("keydown", {key, bubbles: true, cancelable: true})
    document.getElementById("r1").dispatchEvent(ev)
    assert.equal(ev.defaultPrevented, true)
  }
  document.getElementById("r2").dispatchEvent(new win.KeyboardEvent("keydown", {key: "Enter", bubbles: true, cancelable: true}))
  assert.equal(clicks, 2)
  h.destroyed()
})
