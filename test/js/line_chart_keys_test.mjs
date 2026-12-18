// `LedgerUI.LineChart`: the keyboard (arrows, Home/End, Escape) walks the points like the pointer, and the
// hollow end point of a `ghost` series is placed.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/line_chart_keys_test.mjs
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
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, ResizeObserver: class { observe() {} disconnect() {} }, cancelAnimationFrame() {}, requestAnimationFrame: (f) => f()})
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/line_chart.js")))).default
}

const DATA = {
  w: 400, h: 200, pl: 40, pr: 10, pt: 10, pb: 20, iw: 350, ih: 170, min: 0, max: 10, ticks: 2, pin: null,
  values: [[1, 4, 6, 9], [2, 3, 5, 6]], area: [true, false], dashed: [false, true], ghost: [false, true],
  tips: [0, 1, 2, 3].map((i) => ({title: `P${i}`, rows: [["Atual", String(i)], ["Anterior", String(i)]]}))
}

function mount() {
  const p = (n, extra = "") => `data-part="line-chart-${n}" ${extra}`
  document.body.innerHTML = `<div id="lc" data-lu-chart-data='${JSON.stringify(DATA)}' data-lu-config='{}'>
    <svg ${p("svg")} tabindex="0">
      <line ${p("gridline")}/><line ${p("gridline")}/><line ${p("gridline")}/>
      <text ${p("axis")}></text><text ${p("axis")}></text><text ${p("axis")}></text>
      <path ${p("area")}/>
      <path ${p("line")}/><circle ${p("endpoint")}/>
      <path ${p("line")}/><circle ${p("endpoint", 'data-ghost=""')}/>
      <g ${p("hover")} style="display:none"><line ${p("guide")}/><circle ${p("dot", 'data-s="0"')}/><circle ${p("dot", 'data-s="1"')}/></g>
      <rect ${p("hit")}/>
    </svg>
    <div ${p("tip")} style="display:none"></div></div>`
  const el = document.getElementById("lc")
  Object.defineProperty(el, "clientWidth", {value: 400})
  const h = Object.assign(Object.create(hook), {el})
  h.mounted()
  const svg = el.querySelector("svg")
  const key = (k) => svg.dispatchEvent(new w.KeyboardEvent("keydown", {key: k, bubbles: true, cancelable: true}))
  const title = () => el.querySelector('[data-part="line-chart-tip-title"]')?.textContent
  const shown = () => el.querySelector('[data-part="line-chart-tip"]').style.display !== "none"
  return {h, el, svg, key, title, shown}
}

test("focus shows the last point; the arrows, Home and End move point by point; Escape lets go", {skip}, () => {
  const t = mount()
  t.svg.dispatchEvent(new w.Event("focus"))
  assert.equal(t.title(), "P3")
  assert.ok(t.shown())
  t.key("ArrowLeft"); assert.equal(t.title(), "P2")
  t.key("ArrowLeft"); t.key("ArrowLeft"); t.key("ArrowLeft"); assert.equal(t.title(), "P0", "stops at the first")
  t.key("ArrowRight"); assert.equal(t.title(), "P1")
  t.key("End"); assert.equal(t.title(), "P3")
  t.key("ArrowRight"); assert.equal(t.title(), "P3", "stops at the last")
  t.key("Home"); assert.equal(t.title(), "P0")
  t.key("Escape"); assert.equal(t.shown(), false)
  t.h.destroyed()
})

test("blur hides the tooltip; other keys are left alone", {skip}, () => {
  const t = mount()
  t.svg.dispatchEvent(new w.Event("focus"))
  const ev = new w.KeyboardEvent("keydown", {key: "Tab", bubbles: true, cancelable: true})
  t.svg.dispatchEvent(ev)
  assert.equal(ev.defaultPrevented, false)
  t.svg.dispatchEvent(new w.Event("blur"))
  assert.equal(t.shown(), false)
  t.h.destroyed()
})

test("the ghost series gets its hollow end point at the last value; the solid one too", {skip}, () => {
  const t = mount()
  const ends = t.el.querySelectorAll('[data-part="line-chart-endpoint"]')
  assert.equal(ends.length, 2)
  for (const e of ends) assert.ok(e.getAttribute("cx"), "an end point has a position")
  assert.equal(ends[1].getAttribute("cx"), ends[0].getAttribute("cx"))
  assert.notEqual(ends[1].getAttribute("cy"), ends[0].getAttribute("cy"))
  t.h.destroyed()
})

test("X labels: the last one stays and the earlier one that would touch it is hidden; a fluid chart is released", {skip}, () => {
  const labels = ["jan", "fev", "mar", "abr"]
  const svgLabels = labels.map((l, i) => `<text data-part="line-chart-x-label" data-i="${i}">${l}</text>`).join("")
  document.body.innerHTML = `<div id="lc2" data-lu-fluid="" data-lu-chart-data='${JSON.stringify({...DATA, w: 130, iw: 80})}' data-lu-config='{}'>
    <svg data-part="line-chart-svg" tabindex="0">
      <line data-part="line-chart-gridline"/><line data-part="line-chart-gridline"/><line data-part="line-chart-gridline"/>
      ${svgLabels}
      <path data-part="line-chart-line"/><path data-part="line-chart-line"/>
      <g data-part="line-chart-hover" style="display:none"><line data-part="line-chart-guide"/></g>
      <rect data-part="line-chart-hit"/>
    </svg><div data-part="line-chart-tip" style="display:none"></div></div>`
  const el = document.getElementById("lc2")
  // 130px wide: points 27px apart, "jan" is ~19px wide: 27 < 19 + 8 -> every other label is hidden
  Object.defineProperty(el, "clientWidth", {value: 130})
  Object.assign(Object.create(hook), {el}).mounted()
  const shown = [...el.querySelectorAll('[data-part="line-chart-x-label"]')].map((t) => t.style.display !== "none")
  assert.equal(shown[3], true, "the last label always stays")
  assert.equal(shown[2], false, "the penultimate one would touch the last")
  assert.equal(el.hasAttribute("data-lu-fluid"), false)
})
