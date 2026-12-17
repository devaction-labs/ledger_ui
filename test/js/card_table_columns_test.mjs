// The "Colunas" menu hook (`card_table_columns/1`) in jsdom: how many columns fit, the divider, the switches, the
// keyboard and the drag of the handle.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/card_table_columns_test.mjs
// jsdom is a devDependency (npm install): the tests are skipped when it cannot be found, and fail when CI=true.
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

let hook, win
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  win = dom.window
  Object.assign(globalThis, {window: win, document: win.document, HTMLElement: win.HTMLElement, MutationObserver: win.MutationObserver})
  const dir = mkdtempSync(join(tmpdir(), "lu-cols-"))
  writeFileSync(join(dir, "card_table_columns.mjs"), readFileSync(join(here, "../../priv/static/ledger_ui/hooks/card_table_columns.js"), "utf8"))
  hook = (await import(pathToFileURL(join(dir, "card_table_columns.mjs")))).default
}

const BPS = [1180, 960, 720, 520]
const FIT = "Fits %{n} of %{m} at this width (%{w} px)"

// columns: [id, {fixed, on}]; `width` is the width of the table's wrapper
const mount = (cols, {width = 1440, bps = BPS} = {}) => {
  const li = ([id, o = {}], i) => `<li data-part="card-table-columns-item" data-col-id="${id}"${o.fixed ? " data-fixed=\"true\"" : ""} data-on="${o.on !== false}">
    <span data-part="card-table-columns-number">${i + 1}</span>
    ${o.fixed ? "" : `<button type="button" data-handle>::</button><button type="button" role="switch" aria-checked="${o.on !== false}"></button>`}</li>`
  document.body.innerHTML = `<div data-part="table-wrap" id="wrap"><table id="orders"></table></div>
    <div id="menu" data-lu-for="orders" data-lu-bps='${JSON.stringify(bps)}' data-lu-event="changed" data-lu-fit="${FIT}">
      <p data-lu-fit-text></p>
      <ol data-part="card-table-columns-list">${cols.map(li).join("")}
        <li id="divider" data-part="card-table-columns-divider" role="separator" hidden>cut</li></ol></div>`
  Object.defineProperty(document.getElementById("wrap"), "clientWidth", {value: width, configurable: true})
  const pushed = []
  const h = Object.assign(Object.create(hook), {el: document.getElementById("menu"), pushEvent: (ev, p) => pushed.push([ev, p]), pushEventTo: (t, ev, p) => pushed.push([ev, p, t])})
  h.mounted()
  return {h, pushed}
}

const COLS = [["number", {fixed: true}], ["client"], ["issuer"], ["total"], ["status"], ["date"]]
const ids = () => [...document.querySelectorAll("[data-col-id]")].map((x) => x.dataset.colId)
const fitText = () => document.querySelector("[data-lu-fit-text]").textContent
const dividerBefore = () => {
  const d = document.getElementById("divider")
  return d.hidden ? null : d.nextElementSibling && d.nextElementSibling.dataset.colId
}

test("header and divider follow the width: the last columns that are on leave first", {skip}, () => {
  const {h} = mount(COLS, {width: 1440})
  assert.equal(fitText(), "Fits 6 of 6 at this width (1440 px)")
  assert.equal(dividerBefore(), null)
  h.destroyed()

  const a = mount(COLS, {width: 1000}) // under 1180 only
  assert.equal(fitText(), "Fits 5 of 6 at this width (1000 px)")
  assert.equal(dividerBefore(), "date")
  a.h.destroyed()

  const b = mount(COLS, {width: 700}) // under 1180, 960 and 720
  assert.equal(fitText(), "Fits 3 of 6 at this width (700 px)")
  assert.equal(dividerBefore(), "total")
  b.h.destroyed()
})

test("at most as many columns leave as there are breakpoints before the card one (4), the fixed one never", {skip}, () => {
  const {h} = mount(COLS, {width: 100, bps: [1400, 1200, 1000, 800, 600]})
  assert.equal(fitText(), "Fits 2 of 6 at this width (100 px)")
  assert.equal(dividerBefore(), "issuer")
  h.destroyed()
  // with the default four the last is the card layout: three levels
  const d = mount(COLS, {width: 400})
  assert.equal(fitText(), "Fits 3 of 6 at this width (400 px)")
  assert.equal(dividerBefore(), "total")
  d.h.destroyed()
})

test("a column that is off does not count and does not take the cut", {skip}, () => {
  const {h} = mount([["number", {fixed: true}], ["client"], ["issuer", {on: false}], ["total"], ["date"]], {width: 1000})
  assert.equal(fitText(), "Fits 3 of 4 at this width (1000 px)")
  assert.equal(dividerBefore(), "date")
  h.destroyed()
})

test("a resize moves the divider", {skip}, () => {
  const {h} = mount(COLS, {width: 1440})
  Object.defineProperty(document.getElementById("wrap"), "clientWidth", {value: 900, configurable: true})
  window.dispatchEvent(new win.Event("resize"))
  assert.equal(fitText(), "Fits 4 of 6 at this width (900 px)")
  assert.equal(dividerBefore(), "status")
  h.destroyed()
})

test("a switch pushes the whole state with the new value (before the switch flips itself)", {skip}, () => {
  const {h, pushed} = mount(COLS)
  document.querySelector("[data-col-id=issuer] [role=switch]").click()
  assert.deepEqual(pushed, [["changed", {order: ["number", "client", "issuer", "total", "status", "date"], hidden: ["issuer"]}]])
  // one that is already off goes back on
  pushed.length = 0
  document.querySelector("[data-col-id=total] [role=switch]").setAttribute("aria-checked", "false")
  document.querySelector("[data-col-id=total] [role=switch]").click()
  assert.deepEqual(pushed[0][1].hidden, [])
  h.destroyed()
})

test("a switch that is flipped updates the count at once (the attribute is observed)", {skip}, async () => {
  const {h} = mount(COLS, {width: 1440})
  document.querySelector("[data-col-id=total] [role=switch]").setAttribute("aria-checked", "false")
  await new Promise((r) => setTimeout(r, 0))
  assert.equal(fitText(), "Fits 5 of 5 at this width (1440 px)")
  h.destroyed()
})

test("Alt+ArrowDown / Alt+ArrowUp move a column among the movable ones; a fixed one stays", {skip}, () => {
  const {h, pushed} = mount(COLS)
  const key = (id, k, alt = true) => {
    const ev = new win.KeyboardEvent("keydown", {key: k, altKey: alt, bubbles: true, cancelable: true})
    document.querySelector(`[data-col-id=${id}] [data-handle]`).dispatchEvent(ev)
    return ev
  }
  assert.equal(key("client", "ArrowDown").defaultPrevented, true)
  assert.deepEqual(ids(), ["number", "issuer", "client", "total", "status", "date"])
  assert.deepEqual(pushed[0], ["changed", {order: ["number", "issuer", "client", "total", "status", "date"], hidden: []}])
  assert.equal(document.querySelector("[data-col-id=issuer] [data-part=card-table-columns-number]").textContent, "2")
  // the first movable one cannot go up past the fixed one
  pushed.length = 0
  key("issuer", "ArrowUp")
  assert.deepEqual(pushed, [])
  // the last one cannot go down
  key("date", "ArrowDown")
  assert.deepEqual(pushed, [])
  // without Alt nothing happens
  assert.equal(key("client", "ArrowDown", false).defaultPrevented, false)
  h.destroyed()
})

test("the fixed column has no handle: Alt+Arrow on it does nothing", {skip}, () => {
  const {h, pushed} = mount(COLS)
  const li = document.querySelector("[data-col-id=number]")
  li.dispatchEvent(new win.KeyboardEvent("keydown", {key: "ArrowDown", altKey: true, bubbles: true, cancelable: true}))
  assert.deepEqual(pushed, [])
  h.destroyed()
})

test("dragging a handle below another column reorders and pushes the order", {skip}, () => {
  const {h, pushed} = mount(COLS)
  const rects = {}
  document.querySelectorAll("[data-col-id]").forEach((li, i) => {
    rects[li.dataset.colId] = {top: i * 40, height: 40, bottom: i * 40 + 40, left: 0, right: 100, width: 100}
    li.getBoundingClientRect = () => rects[li.dataset.colId]
  })
  const handle = document.querySelector("[data-col-id=client] [data-handle]")
  const ev = (type, y) => Object.assign(new win.Event(type, {bubbles: true}), {clientY: y, pointerId: 1, button: 0})
  handle.dispatchEvent(ev("pointerdown", 60))
  window.dispatchEvent(ev("pointermove", 60 + 2)) // under the threshold
  assert.equal(document.querySelector("[data-col-id=client]").hasAttribute("data-dragging"), false)
  window.dispatchEvent(ev("pointermove", 175)) // under the middle of `total` (row 3: 120..160)? no: below it, over `status`
  assert.equal(document.querySelector("[data-col-id=client]").hasAttribute("data-dragging"), true)
  window.dispatchEvent(ev("pointerup", 175))
  assert.deepEqual(ids(), ["number", "issuer", "total", "client", "status", "date"])
  assert.deepEqual(pushed[0][1].order, ["number", "issuer", "total", "client", "status", "date"])
  assert.equal(document.querySelector("[data-drop]"), null)
  assert.equal(document.querySelector("[data-dragging]"), null)
  h.destroyed()
})

test("a drag that ends where it started, and Escape, push nothing", {skip}, () => {
  const {h, pushed} = mount(COLS)
  document.querySelectorAll("[data-col-id]").forEach((li, i) => {
    li.getBoundingClientRect = () => ({top: i * 40, height: 40, bottom: i * 40 + 40, left: 0, right: 100, width: 100})
  })
  const handle = document.querySelector("[data-col-id=client] [data-handle]")
  const ev = (type, y) => Object.assign(new win.Event(type, {bubbles: true}), {clientY: y, pointerId: 1, button: 0})
  handle.dispatchEvent(ev("pointerdown", 60))
  window.dispatchEvent(ev("pointermove", 70))
  window.dispatchEvent(ev("pointerup", 70))
  assert.deepEqual(pushed, [])

  handle.dispatchEvent(ev("pointerdown", 60))
  window.dispatchEvent(ev("pointermove", 230))
  window.dispatchEvent(new win.KeyboardEvent("keydown", {key: "Escape"}))
  window.dispatchEvent(ev("pointerup", 230))
  assert.deepEqual(pushed, [])
  assert.deepEqual(ids(), ["number", "client", "issuer", "total", "status", "date"])
  h.destroyed()
})

test("with a target the event goes to it; without an event nothing is pushed", {skip}, () => {
  const {h, pushed} = mount(COLS)
  document.getElementById("menu").dataset.luTarget = "#cmp"
  document.querySelector("[data-col-id=date] [role=switch]").click()
  assert.deepEqual(pushed[0].slice(2), ["#cmp"])
  pushed.length = 0
  document.getElementById("menu").removeAttribute("data-lu-event")
  document.querySelector("[data-col-id=date] [role=switch]").click()
  assert.deepEqual(pushed, [])
  h.destroyed()
})

test("updated() puts the divider and the numbers back after a patch", {skip}, () => {
  const {h} = mount(COLS, {width: 1000})
  const list = document.querySelector("[data-part=card-table-columns-list]")
  list.appendChild(document.getElementById("divider")) // as the server's markup has it
  document.querySelector("[data-col-id=date] [data-part=card-table-columns-number]").textContent = "?"
  h.updated()
  assert.equal(dividerBefore(), "date")
  assert.equal(document.querySelector("[data-col-id=date] [data-part=card-table-columns-number]").textContent, "6")
  h.destroyed()
})
