// datetime_picker inside a drawer or modal (#291): the click on the field or the trigger toggles the panel even when an
// ancestor of the hook root has role="dialog", and a click inside the panel does not close it.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/datetime_picker_dialog_test.mjs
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
const skip = JSDOM ? false : "jsdom not found (set JSDOM_PATH)"

let hook
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  const w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, Event: w.Event, Node: w.Node, HTMLElement: w.HTMLElement,
    requestAnimationFrame: (f) => setTimeout(f, 0), cancelAnimationFrame: clearTimeout})
  w.Element.prototype.scrollIntoView = function () {}
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/datetime_picker.js")))).default
}

const labels = {datetime_title: "%{month} %{year}", datetime_day: "%{day}", datetime_previous: "<", datetime_next: ">", datetime_times: "t", datetime_time: "t",
  datetime_time_placeholder: "hh:mm", datetime_no_times: "-"}

// The hook root sits inside <div role="dialog"> (a drawer or a modal).
const mount = (field) => {
  const cfg = {mode: "single", today: "2026-11-20", format: "Y-m-d", months: Array(12).fill("m"), weekdays: Array(7).fill("w"),
    weekStart: 0, labels, classes: {day: {letter: "l", tones: {}}}, time: "input", min: null, max: null, minTime: 540, maxTime: 600, interval: 30, h24: true,
    unavailable: {days: [], moments: [], ranges: []}}
  document.body.innerHTML = `<div role="dialog" id="drawer"><div id="root" data-lu-config='${JSON.stringify(cfg)}'>` +
    `${field}<span data-values></span><div role="dialog" hidden></div></div></div>`
  const el = document.getElementById("root")
  const h = Object.assign(Object.create(hook), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h}
}

const click = (n) => n.dispatchEvent(new window.MouseEvent("click", {bubbles: true, cancelable: true}))

test("datetime_picker in a dialog: a click on [data-part=input] opens, the next one closes", {skip}, () => {
  const c = mount(`<span data-part="input"><input type="text" data-field="text" aria-expanded="false"></span>`)
  const field = c.el.querySelector("[data-field=text]")
  assert.equal(c.h.pop().hidden, true)
  click(field)
  assert.equal(c.h.pop().hidden, false)
  click(field)
  assert.equal(c.h.pop().hidden, true)
})

test("datetime_picker in a dialog: a click on [data-trigger] opens, the next one closes", {skip}, () => {
  const c = mount(`<input type="text" data-field="text" aria-expanded="false"><button type="button" data-trigger>cal</button>`)
  const trigger = c.el.querySelector("[data-trigger]")
  click(trigger)
  assert.equal(c.h.pop().hidden, false)
  click(trigger)
  assert.equal(c.h.pop().hidden, true)
})

test("datetime_picker in a dialog: a click on the time field inside the open panel does not close it", {skip}, () => {
  const c = mount(`<span data-part="input"><input type="text" data-field="text" aria-expanded="false"></span>`)
  click(c.el.querySelector("[data-field=text]"))
  assert.equal(c.h.pop().hidden, false)
  const inner = c.h.pop().querySelector("[data-part=input]")
  assert.ok(inner, "the time input is drawn in the panel")
  click(inner)
  click(inner.querySelector("input"))
  assert.equal(c.h.pop().hidden, false)
})
