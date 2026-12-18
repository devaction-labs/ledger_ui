// The data_table reorder hook: handle press, drop line, drop payload, cancel and the click after a drag.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/data_table_reorder_test.mjs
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

let reorder
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  const w = dom.window
  Object.assign(globalThis, {window: w, document: w.document})
  // jsdom has no layout: rows are 40px tall, one under the other
  w.HTMLElement.prototype.getBoundingClientRect = function () {
    const rows = Array.from(document.querySelectorAll("tbody > tr"))
    const i = rows.indexOf(this)
    const top = i < 0 ? 0 : i * 40
    return {left: 0, top, width: 300, height: 40, right: 300, bottom: top + 40, x: 0, y: top}
  }
  reorder = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/data_table_reorder.js")))).default
}

function mount(attrs = 'data-event="reorder"') {
  document.body.innerHTML =
    `<div id="t" phx-hook="LedgerUI.DataTableReorder" ${attrs}><table><tbody>` +
    ["a", "b", "c"].map((id) => `<tr data-id="${id}" id="r-${id}"><td><label data-lu-grip id="g-${id}"><input type="checkbox" id="i-${id}"></label></td><td>${id}</td></tr>`).join("") +
    `</tbody></table></div>`
  const el = document.getElementById("t")
  const pushed = []
  const hook = Object.assign(Object.create(reorder), {el, pushEvent(e, p) { pushed.push([e, p]) }, pushEventTo(t, e, p) { pushed.push([e, p, t]) }})
  hook.mounted()
  const $ = (id) => document.getElementById(id)
  const ptr = (type, target, y, extra = {}) => {
    const ev = new window.MouseEvent(type, {bubbles: true, cancelable: true, clientY: y, button: 0})
    Object.assign(ev, {pointerId: 1, ...extra})
    target.dispatchEvent(ev)
  }
  return {hook, el, $, pushed,
    down: (target, y) => ptr("pointerdown", target, y),
    move: (y) => ptr("pointermove", window, y),
    up: (y) => ptr("pointerup", window, y)}
}

test("dragging a row by its handle and dropping it between two rows pushes the id, the next row and the index", {skip}, () => {
  const t = mount()
  t.down(t.$("g-a"), 20)
  t.move(30)
  assert.ok(t.$("r-a").hasAttribute("data-dragging"))
  t.move(95) // the lower half of c? no: c is 80..120, 95 is its upper half: before c
  assert.equal(t.$("r-c").getAttribute("data-drop"), "before")
  t.up(95)
  assert.deepEqual(t.pushed, [["reorder", {id: "a", before: "c", index: 1}]])
  assert.ok(!t.$("r-a").hasAttribute("data-dragging"))
  assert.ok(!t.$("r-c").hasAttribute("data-drop"))
})

test("dropping under the last row sends an empty `before`", {skip}, () => {
  const t = mount()
  t.down(t.$("g-a"), 20)
  t.move(110)
  assert.equal(t.$("r-c").getAttribute("data-drop"), "after")
  t.up(110)
  assert.deepEqual(t.pushed, [["reorder", {id: "a", before: "", index: 2}]])
})

test("a press on the box of the checkbox is not a drag", {skip}, () => {
  const t = mount()
  t.down(t.$("i-a"), 20)
  t.move(100)
  t.up(100)
  assert.deepEqual(t.pushed, [])
  assert.ok(!t.$("r-a").hasAttribute("data-dragging"))
})

test("a press that does not move is a click and pushes nothing", {skip}, () => {
  const t = mount()
  t.down(t.$("g-b"), 60)
  t.move(62)
  t.up(62)
  assert.deepEqual(t.pushed, [])
})

test("the click that follows a drag does not toggle the checkbox; the next one does", {skip}, () => {
  const t = mount()
  t.down(t.$("g-a"), 20)
  t.move(110)
  t.up(110)
  const box = t.$("i-a")
  t.$("g-a").click()
  assert.equal(box.checked, false)
  t.$("g-a").click()
  assert.equal(box.checked, true)
})

test("Escape cancels: no event and the marks are gone", {skip}, () => {
  const t = mount()
  t.down(t.$("g-a"), 20)
  t.move(100)
  window.dispatchEvent(new window.KeyboardEvent("keydown", {key: "Escape"}))
  t.up(100)
  assert.deepEqual(t.pushed, [])
  assert.ok(!t.$("r-a").hasAttribute("data-dragging"))
  assert.ok(!t.$("r-c").hasAttribute("data-drop"))
})

test("`data-target` pushes to the component", {skip}, () => {
  const t = mount('data-event="reorder" data-target="#deals"')
  t.down(t.$("g-c"), 100)
  t.move(10)
  t.up(10)
  assert.deepEqual(t.pushed, [["reorder", {id: "c", before: "a", index: 0}, "#deals"]])
})

test("destroyed leaves no listener behind", {skip}, () => {
  const t = mount()
  t.hook.destroyed()
  t.down(t.$("g-a"), 20)
  t.move(110)
  t.up(110)
  assert.deepEqual(t.pushed, [])
})
