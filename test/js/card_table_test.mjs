// The card_table hook in a jsdom document: the details panel with `row_groups` (a <tbody> per row,
// hook on the <table>) and the copy toast.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/card_table_test.mjs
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
  Object.assign(globalThis, {window: win, document: win.document, HTMLElement: win.HTMLElement, CustomEvent: win.CustomEvent})
  Object.defineProperty(globalThis, "navigator", {value: {clipboard: {writeText: async () => {}}}, configurable: true})
  win.isSecureContext = true
  globalThis.isSecureContext = true
  const dir = mkdtempSync(join(tmpdir(), "lu-ct-"))
  // the hook imports ../lib/table_select.js and ../lib/row_peek.js: all go to a temp dir as .mjs
  const base = join(here, "../../priv/static/ledger_ui")
  writeFileSync(join(dir, "table_select.mjs"), readFileSync(join(base, "lib/table_select.js"), "utf8"))
  writeFileSync(join(dir, "row_peek.mjs"), readFileSync(join(base, "lib/row_peek.js"), "utf8").replaceAll("./table_select.js", "./table_select.mjs"))
  writeFileSync(join(dir, "card_table.mjs"), readFileSync(join(base, "hooks/card_table.js"), "utf8").replaceAll("../lib/table_select.js", "./table_select.mjs").replaceAll("../lib/row_peek.js", "./row_peek.mjs"))
  hook = (await import(pathToFileURL(join(dir, "card_table.mjs")))).default
}

const flush = () => new Promise((r) => setTimeout(r, 0))
const mount = (el) => {
  const h = Object.assign(Object.create(hook), {el})
  h.mounted()
  return h
}

test("row_groups: rows are owned through their <tbody>, the hook is on the <table>", {skip}, () => {
  document.body.innerHTML = `<table id="t"><thead><tr><th>a</th></tr></thead>
    <tbody id="g1"><tr id="g1-row" data-ct-row><td>1</td></tr><tr id="g1-panel" data-part="table-panel-row" hidden><td></td></tr></tbody>
    <tbody id="g2"><tr id="g2-row" data-ct-row><td>2</td></tr></tbody></table>`
  const h = mount(document.getElementById("t"))
  const rows = h.rows()
  assert.deepEqual(rows.map((r) => r.id), ["g1-row", "g2-row"])
  assert.ok(h.owns(rows[0]))
  assert.equal(h.panelOf(rows[0]).id, "g1-panel")
  assert.equal(h.panelOf(rows[1]), null)
  h.destroyed()
})

test("single <tbody>: the rows are its children", {skip}, () => {
  document.body.innerHTML = `<table><tbody id="b"><tr id="r1" data-ct-row></tr><tr data-part="table-panel-row" hidden></tr></tbody>
    <tbody><tr id="other" data-ct-row></tr></tbody></table>`
  const h = mount(document.getElementById("b"))
  assert.deepEqual(h.rows().map((r) => r.id), ["r1"])
  h.destroyed()
})

const copyTable = (toast) => {
  document.body.innerHTML = `<div phx-hook="LedgerUI.Toaster" id="toaster"></div>
    <table><tbody id="b"><tr data-ct-row><td><button data-lu-ct-copy="PUB-1"${toast ? ` data-lu-ct-toast="${toast}"` : ""}></button></td></tr></tbody></table>`
  const events = []
  document.getElementById("toaster").addEventListener("ledger:toast", (e) => events.push(e.detail))
  const h = mount(document.getElementById("b"))
  return {h, events, btn: document.querySelector("button")}
}

test("a copy with data-lu-ct-toast sends ledger:toast to the toaster", {skip}, async () => {
  const {h, events, btn} = copyTable("**PUB-1** copiado")
  btn.click()
  await flush(); await flush()
  assert.deepEqual(events, [{op: "show", message: "**PUB-1** copiado", kind: "success"}])
  assert.ok(btn.hasAttribute("data-copied"))
  h.destroyed()
})

test("a copy without data-lu-ct-toast shows no toast", {skip}, async () => {
  const {h, events, btn} = copyTable(null)
  btn.click()
  await flush(); await flush()
  assert.deepEqual(events, [])
  assert.ok(btn.hasAttribute("data-copied"))
  h.destroyed()
})

test("a failed copy shows no toast", {skip}, async () => {
  const {h, events, btn} = copyTable("m")
  const prev = navigator.clipboard.writeText
  navigator.clipboard.writeText = async () => { throw new Error("denied") }
  btn.click()
  await flush(); await flush()
  navigator.clipboard.writeText = prev
  assert.deepEqual(events, [])
  assert.ok(!btn.hasAttribute("data-copied"))
  h.destroyed()
})

// the direction of the panel is measured against the tray (#154)
const panelTable = ({tray, row, panelH}) => {
  document.body.innerHTML = `<div data-part="card-table" id="tray"><table><tbody id="b">
    <tr id="r1" data-ct-row></tr><tr data-part="table-panel-row" hidden><td><div data-part="table-panel"><span data-part="table-panel-item">x</span></div></td></tr>
    <tr id="r2" data-ct-row></tr><tr id="r3" data-ct-row></tr><tr id="r4" data-ct-row></tr></tbody></table></div>`
  const rect = (top, bottom) => ({top, bottom, left: 0, right: 100, width: 100, height: bottom - top})
  document.getElementById("tray").getBoundingClientRect = () => rect(tray[0], tray[1])
  const r1 = document.getElementById("r1")
  r1.getBoundingClientRect = () => rect(row[0], row[1])
  const box = document.querySelector("[data-part=table-panel]")
  Object.defineProperty(box, "offsetHeight", {value: panelH, configurable: true})
  Object.defineProperty(document.querySelector("[data-part=table-panel-item]"), "offsetParent", {value: document.body, configurable: true})
  return {h: mount(document.getElementById("b")), r1, box}
}

test("panel opens up when it does not fit below the row and there is more room above", {skip}, () => {
  const {h, r1} = panelTable({tray: [0, 300], row: [200, 240], panelH: 120})
  h.open(r1, null)
  assert.equal(h.state.up, true)
  h.destroyed()
})

test("panel opens down when it fits below the row, even on a row at the end", {skip}, () => {
  const {h, r1} = panelTable({tray: [0, 400], row: [200, 240], panelH: 120})
  h.open(r1, null)
  assert.equal(h.state.up, false)
  h.destroyed()
})

test("panel stays on the side with more room when it fits on neither", {skip}, () => {
  const {h, r1} = panelTable({tray: [0, 300], row: [50, 90], panelH: 400})
  h.open(r1, null)
  assert.equal(h.state.up, false)
  h.destroyed()
})

test("without layout (height 0) the old rule applies: the last two rows go up", {skip}, () => {
  const {h, r1} = panelTable({tray: [0, 0], row: [0, 0], panelH: 0})
  h.open(r1, null)
  assert.equal(h.state.up, false)
  const r4 = document.getElementById("r4")
  r4.after(r1.nextElementSibling.cloneNode(true))
  Object.defineProperty(document.querySelector("#r4 + tr [data-part=table-panel-item]"), "offsetParent", {value: document.body, configurable: true})
  h.open(r4, null)
  assert.equal(h.state.up, true)
  h.destroyed()
})

test("updated() measures again with the panel open", {skip}, () => {
  const {h, r1} = panelTable({tray: [0, 300], row: [200, 240], panelH: 120})
  h.open(r1, null)
  assert.equal(h.state.up, true)
  r1.getBoundingClientRect = () => ({top: 10, bottom: 50, left: 0, right: 100, width: 100, height: 40})
  h.updated()
  assert.equal(h.state.up, false)
  h.destroyed()
})
