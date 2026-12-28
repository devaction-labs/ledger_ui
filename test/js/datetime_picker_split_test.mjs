// datetime_picker, split date/time fields: the date field shows the date only, also for formats with no comma
// ("d/m/Y H:i" of es and pt_BR), and a range row names its day without the time.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/datetime_picker_split_test.mjs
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
  datetime_time_placeholder: "hh:mm", datetime_no_times: "-", datetime_start: "Start", datetime_end: "End", datetime_cancel: "c", datetime_select_range: "ok"}
const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]

const mount = (format, mode, values) => {
  const cfg = {mode, today: "2026-11-20", format, sep: " - ", months, weekdays: Array(7).fill("Sunday"),
    weekStart: 0, labels, classes: {day: {letter: "l", tones: {}}, range_row: "r", range_label: "l", range_day: "d", box: "b", input: "i"},
    time: "input", min: null, max: null, minTime: 0, maxTime: 1439, interval: 30, h24: true,
    unavailable: {days: [], moments: [], ranges: []}}
  const vals = values.map((v) => `<input type="hidden" value="${v}">`).join("")
  document.body.innerHTML = `<div id="root" data-lu-config='${JSON.stringify(cfg)}'>` +
    `<input data-field="date"><input data-field="time"><span data-values>${vals}</span><div role="dialog" hidden></div></div>`
  const el = document.getElementById("root")
  const h = Object.assign(Object.create(hook), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h}
}

test("the split date field has no time, with or without a comma in the format", {skip}, () => {
  for (const [format, date] of [["d/m/Y H:i", "05/03/2026"], ["M j, Y, h:i K", "Mar 5, 2026"], ["Y-m-d H:i", "2026-03-05"], ["d/m/Y", "05/03/2026"],
    ["(M j, Y), H:i", "(Mar 5, 2026)"], ["d.m.Y. H:i", "05.03.2026."], ["H:i d/m/Y", "05/03/2026"], ["h:i K, M j, Y", "Mar 5, 2026"]]) {
    const c = mount(format, "single", ["2026-03-05T14:30"])
    assert.equal(c.el.querySelector("[data-field=date]").value, date, format)
  }
})

test("a range row names its day without the time", {skip}, () => {
  const c = mount("d/m/Y H:i", "range", ["2026-03-05T14:30", "2026-03-08T09:00"])
  c.h.pop().hidden = false
  c.h.draw()
  const days = [...c.h.pop().querySelectorAll(".d")].map((n) => n.textContent)
  assert.deepEqual(days, ["05/03/2026", "08/03/2026"])
})
