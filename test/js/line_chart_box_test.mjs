// `LedgerUI.LineChart` with `x_focus="box"`, `axis_side="end"` and a `stroke: "brand"` series: the box goes to the
// label of the period of the point, a label with no room takes the place of its neighbour while it is in focus.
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

let hook, w
if (JSDOM) {
  w = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true}).window
  Object.assign(globalThis, {window: w, document: w.document, ResizeObserver: class { observe() {} disconnect() {} }, cancelAnimationFrame() {}, requestAnimationFrame: (f) => f()})
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/line_chart.js")))).default
}

const LABELS = ["jan", "", "feb", "", "mar", ""]

function mount(width, labels = LABELS) {
  const data = {
    w: 400, h: 200, pl: 14, pr: 50, pt: 10, pb: 36, iw: 336, ih: 154, min: 0, max: 10, ticks: 1, pin: null,
    axis_end: true, x_box: true, values: [[1, 4, 6, 9, 3, 2]], area: [false], dashed: [false],
    tips: labels.map((_, i) => ({title: `P${i}`, rows: [["A", String(i)]]}))
  }
  const p = (n, extra = "") => `data-part="line-chart-${n}" ${extra}`
  document.body.innerHTML = `<div id="lc" data-lu-chart-data='${JSON.stringify(data)}' data-lu-config='{}'><svg ${p("svg")} tabindex="0">
    <defs><linearGradient ${p("brand-stroke")} x1="0" x2="1"></linearGradient></defs>
    <line ${p("gridline")}/><line ${p("gridline")}/><text ${p("axis")}></text><text ${p("axis")}></text>
    <rect ${p("x-box")} style="display:none"/>
    ${labels.map((l, i) => `<text ${p("x-label", `data-i="${i}"`)}>${l}</text>`).join("")}
    <path ${p("line")}/><circle ${p("endpoint")}/>
    <g ${p("hover")} style="display:none"><line ${p("guide")}/><circle ${p("dot", 'data-s="0"')}/></g><rect ${p("hit")}/>
    </svg><div ${p("tip")} style="display:none"></div></div>`
  const el = document.getElementById("lc")
  Object.defineProperty(el, "clientWidth", {value: width, configurable: true})
  const h = Object.assign(Object.create(hook), {el})
  h.mounted()
  const svg = el.querySelector("svg")
  const key = (k) => svg.dispatchEvent(new w.KeyboardEvent("keydown", {key: k, bubbles: true, cancelable: true}))
  const all = [...el.querySelectorAll('[data-part="line-chart-x-label"]')]
  return {
    h, el, svg, key,
    box: el.querySelector('[data-part="line-chart-x-box"]'),
    on: () => all.filter((t) => t.dataset.state === "on").map((t) => t.textContent),
    drawn: () => all.filter((t) => t.textContent && t.style.display !== "none").map((t) => t.textContent)
  }
}

test("the box goes to the label of the period and leaves with the pointer", {skip}, () => {
  const t = mount(400)
  assert.equal(t.box.style.display, "none")
  t.svg.dispatchEvent(new w.Event("focus"))
  assert.deepEqual(t.on(), ["mar"], "the last point has no label of its own")
  t.key("Home"); assert.deepEqual(t.on(), ["jan"])
  t.key("ArrowRight"); assert.deepEqual(t.on(), ["jan"])
  t.key("ArrowRight"); assert.deepEqual(t.on(), ["feb"])
  const label = t.el.querySelector('[data-i="2"]')
  const [x, wd] = ["x", "width"].map((a) => +t.box.getAttribute(a))
  assert.ok(Math.abs(x + wd / 2 - +label.getAttribute("x")) < 0.2, "centred on the label")
  t.key("Escape")
  assert.equal(t.box.style.display, "none")
  assert.deepEqual(t.on(), [])
  t.h.destroyed()
})

test("a new width moves the box with its label", {skip}, () => {
  const t = mount(400)
  t.svg.dispatchEvent(new w.Event("focus")); t.key("Home"); t.key("ArrowRight"); t.key("ArrowRight")
  Object.defineProperty(t.el, "clientWidth", {value: 600, configurable: true})
  t.h.layout()
  const label = t.el.querySelector('[data-i="2"]')
  const mid = +t.box.getAttribute("x") + +t.box.getAttribute("width") / 2
  assert.ok(Math.abs(mid - +label.getAttribute("x")) < 0.2, `${mid} on ${label.getAttribute("x")}`)
  t.h.destroyed()
})

test("labels with no text take no room; one that has none is drawn while in focus", {skip}, () => {
  const wide = mount(400)
  assert.deepEqual(wide.drawn(), ["jan", "feb", "mar"])
  wide.h.destroyed()

  const t = mount(130)
  const rest = t.drawn()
  assert.ok(rest.includes("mar") && !rest.includes("feb"), `no room for feb: ${rest}`)
  t.svg.dispatchEvent(new w.Event("focus"))
  t.key("Home"); t.key("ArrowRight"); t.key("ArrowRight")
  assert.deepEqual(t.on(), ["feb"])
  assert.ok(t.drawn().includes("feb"))
  t.key("Escape")
  assert.deepEqual(t.drawn(), rest, "the others come back")
  t.h.destroyed()
})

test("the axis labels sit at the right edge and the brand gradient runs over the plot", {skip}, () => {
  const t = mount(500)
  assert.equal(t.el.querySelector('[data-part="line-chart-axis"]').getAttribute("x"), "500")
  const g = t.el.querySelector('[data-part="line-chart-brand-stroke"]')
  assert.deepEqual([g.getAttribute("x1"), +g.getAttribute("x2")], ["14", 450])
  t.h.destroyed()
})
