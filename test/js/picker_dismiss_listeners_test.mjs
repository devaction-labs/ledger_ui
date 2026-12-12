// The date, datetime and time pickers do not leave a `mousedown` listener on `document` per instance:
// `dismiss` (lib/picker.js) puts it there only while the panel is open. Also: the classes the hooks draw
// with come from `data-lu-cls` (`readConfig`), with `classes` of an older config as the fallback.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/picker_dismiss_listeners_test.mjs
// jsdom is not a dependency of the package: the tests are skipped when it cannot be found.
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

// The listeners on `document`, by type (what is added minus what is removed).
const live = {}
const hooks = {}
let picker
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  const w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, Event: w.Event, Node: w.Node, HTMLElement: w.HTMLElement,
    requestAnimationFrame: (f) => setTimeout(f, 0), cancelAnimationFrame: clearTimeout})
  w.Element.prototype.scrollIntoView = function () {}
  const add = w.document.addEventListener.bind(w.document)
  const remove = w.document.removeEventListener.bind(w.document)
  const fns = new Map()
  w.document.addEventListener = (type, fn, ...rest) => {
    const set = fns.get(type) || new Set()
    if (!set.has(fn)) { set.add(fn); fns.set(type, set) }
    add(type, fn, ...rest)
  }
  w.document.removeEventListener = (type, fn, ...rest) => {
    const set = fns.get(type)
    if (set) set.delete(fn)
    remove(type, fn, ...rest)
  }
  live.get = (type) => (fns.get(type) || new Set()).size
  live.all = () => [...fns.values()].reduce((n, s) => n + s.size, 0)
  for (const n of ["date_picker", "datetime_picker", "time_picker"])
    hooks[n] = (await import(pathToFileURL(join(here, `../../priv/static/ledger_ui/hooks/${n}.js`)))).default
  picker = await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/lib/picker.js")))
}

const labels = {picker_previous: "<", picker_next: ">", picker_day: "%{day}", datetime_title: "%{month} %{year}", datetime_day: "%{day}"}
const months = Array(12).fill("m"), weekdays = Array(7).fill("w")
const KINDS = {
  date_picker: {
    cfg: {mode: "single", today: "2026-11-20", format: "Y-m-d", months, weekdays, weekStart: 0, labels, presets: [], disabledDates: [], disabledWeekdays: [], sep: " - "},
    cls: {tones: {normal: "TONE", out: "OUT", s: "SEL"}, letter: "LETTER", today: "TODAY"},
    html: `<span data-part="input"><input type="text" aria-expanded="false"></span><span data-values><input type="hidden" name="d" value=""></span>` +
      `<div role="dialog" hidden><div data-part="date-picker-calendar"><span data-part="date-picker-title"></span>` +
      `<button data-part="date-picker-nav"></button><button data-part="date-picker-nav"></button><div data-part="date-picker-grid"></div></div></div>`,
  },
  datetime_picker: {
    cfg: {mode: "single", today: "2026-11-20", h24: true, format: "Y-m-d H:i", months, weekdays, weekStart: 0, labels, sep: " - ", interval: 30, time: "list",
      minTime: 0, maxTime: 1439, unavailable: {days: [], ranges: [], moments: []}},
    cls: {day: {base: "BASE", tones: {normal: "TONE", out: "OUT", s: "SEL"}, letter: "LETTER", today: "TODAY"}, pop: "POP", nav: "NAV", cal: "CAL", head: "HEAD",
      title: "TITLE", grid: "GRID", time_col: "TCOL", list: "LIST", slot: "SLOT", empty: "EMPTY"},
    html: `<span data-part="input"><input type="text" data-field="text" aria-expanded="false"></span><span data-values><input type="hidden" name="d" value="2026-11-05T10:30"></span><div role="dialog" hidden></div>`,
  },
  time_picker: {
    cfg: {variant: "input", h24: true, format: null, min: 0, max: 600, step: 30, defaultHour: 12, labels: {}},
    cls: {slot: "SLOT"},
    html: `<input type="hidden" data-value value=""><span data-part="input"><input type="text" id="t" aria-expanded="false"></span>` +
      `<div role="dialog" hidden><div data-part="time-picker-list"></div></div>`,
  },
}

let seq = 0
// `legacy`: the HTML of a version before `data-lu-cls`, with the classes inside the config.
function mount(kind, {legacy = false} = {}) {
  const k = KINDS[kind]
  const el = document.createElement("div")
  el.id = `p${++seq}`
  el.dataset.luConfig = JSON.stringify(legacy ? {...k.cfg, classes: k.cls} : k.cfg)
  if (!legacy) el.dataset.luCls = JSON.stringify(k.cls)
  el.dataset.luName = "d"
  el.innerHTML = k.html
  document.body.appendChild(el)
  const h = Object.assign(Object.create(hooks[kind]), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h, pop: () => el.querySelector("[role=dialog]")}
}
const reset = () => { document.body.innerHTML = "" }
const mousedown = (target) => target.dispatchEvent(new window.MouseEvent("mousedown", {bubbles: true}))
const escape = (target) => target.dispatchEvent(new window.KeyboardEvent("keydown", {key: "Escape", bubbles: true, cancelable: true}))

for (const kind of Object.keys(KINDS)) {
  test(`${kind}: closed pickers leave nothing on document; one listener while open`, {skip}, () => {
    reset()
    const before = live.all()
    const all = Array.from({length: 20}, () => mount(kind))
    assert.equal(live.all(), before, "20 closed pickers: no listener on document")
    assert.equal(live.get("mousedown"), 0)

    const a = all[0]
    a.h.openPop()
    assert.equal(a.pop().hidden, false)
    assert.equal(live.get("mousedown"), 1, "open: one listener")
    a.h.openPop()
    assert.equal(live.get("mousedown"), 1, "opening twice does not add another")
    a.h.close()
    assert.equal(a.pop().hidden, true)
    assert.equal(live.get("mousedown"), 0, "closed: none")

    all[1].h.openPop()
    all[2].h.openPop()
    assert.equal(live.get("mousedown"), 2, "one per open picker")
    all[1].h.destroyed()
    assert.equal(live.get("mousedown"), 1, "destroyed while open: its listener goes")
    all[2].h.destroyed()
    assert.equal(live.get("mousedown"), 0)
    all.forEach((c, i) => { if (i !== 1 && i !== 2) c.h.destroyed() })
    assert.equal(live.all(), before)
  })

  test(`${kind}: a click outside and Escape still close the open panel`, {skip}, () => {
    reset()
    const c = mount(kind)
    const outside = document.createElement("button")
    document.body.appendChild(outside)

    mousedown(outside)   // closed: nothing listens, nothing happens
    assert.equal(c.pop().hidden, true)

    c.h.openPop()
    mousedown(c.el.querySelector("input[type=text]"))
    assert.equal(c.pop().hidden, false, "a press inside keeps it open")
    assert.equal(live.get("mousedown"), 1)
    mousedown(outside)
    assert.equal(c.pop().hidden, true, "a press outside closes it")
    assert.equal(live.get("mousedown"), 0, "and takes the listener off")

    c.h.openPop()
    const input = c.el.querySelector("input[type=text]")
    input.focus()
    escape(input)
    assert.equal(c.pop().hidden, true, "Escape closes it")
    assert.equal(live.get("mousedown"), 0)
    assert.equal(document.activeElement, input, "and the focus goes back to the input")
    c.h.destroyed()
  })

  test(`${kind}: after a patch the listener follows the open state`, {skip}, () => {
    reset()
    const c = mount(kind)
    const patch = () => { if (c.h.beforeUpdate) c.h.beforeUpdate(); c.h.updated() }
    patch()
    assert.equal(live.get("mousedown"), 0, "a patch of a closed picker adds nothing")
    c.h.openPop()
    patch()
    assert.equal(c.pop().hidden, false)
    assert.equal(live.get("mousedown"), 1, "a patch of an open picker keeps its one listener")
    // the open state changed without `close()` (the panel was hidden under the hook): `updated()` notices
    c.pop().hidden = true
    patch()
    assert.equal(live.get("mousedown"), 0)
    c.pop().hidden = false
    patch()
    assert.equal(live.get("mousedown"), 1)
    c.h.destroyed()
    assert.equal(live.get("mousedown"), 0)
  })

  test(`${kind}: the classes come from data-lu-cls, or from the config of older HTML`, {skip}, () => {
    reset()
    const marker = kind === "time_picker" ? "SLOT" : "TONE"
    for (const legacy of [false, true]) {
      const c = mount(kind, {legacy})
      c.h.openPop()
      assert.match(c.pop().innerHTML, new RegExp(marker), legacy ? "classes inside the config" : "classes in data-lu-cls")
      c.h.destroyed()
    }
  })

  test(`${kind}: the config and the classes are parsed again only when their text changes`, {skip}, () => {
    reset()
    const c = mount(kind)
    const parse = JSON.parse
    let calls = 0
    JSON.parse = (...a) => { calls++; return parse(...a) }
    try {
      const cfg = c.h.cfg, cls = c.h.cfg.classes
      c.h.updated()
      assert.equal(calls, 0, "nothing changed: nothing parsed")
      assert.equal(c.h.cfg, cfg)
      c.el.dataset.luConfig = JSON.stringify({...KINDS[kind].cfg, sep: " / ", format: "H:i"})
      calls = 0
      c.h.updated()
      assert.equal(calls, 1, "a new config: the config is parsed, the classes are not")
      assert.notEqual(c.h.cfg, cfg)
      assert.equal(c.h.cfg.classes, cls)
    } finally {
      JSON.parse = parse
    }
    c.h.destroyed()
  })
}

test("dismiss: the cleanup function has sync(), and is safe to call twice", {skip}, () => {
  reset()
  const root = document.createElement("div")
  document.body.appendChild(root)
  let open = false, closed = 0
  const off = picker.dismiss(root, () => open, () => { closed++; open = false })
  assert.equal(typeof off, "function")
  assert.equal(live.get("mousedown"), 0)
  open = true
  off.sync()
  off.sync()
  assert.equal(live.get("mousedown"), 1)
  mousedown(document.body)
  assert.equal(closed, 1)
  off.sync()
  assert.equal(live.get("mousedown"), 0)
  open = true
  off.sync()
  off()
  off()
  assert.equal(live.get("mousedown"), 0)
})

test("dismiss: a picker that mounts open (inline) is armed from the start", {skip}, () => {
  reset()
  const root = document.createElement("div")
  document.body.appendChild(root)
  const off = picker.dismiss(root, () => true, () => {})
  assert.equal(live.get("mousedown"), 1)
  off()
  assert.equal(live.get("mousedown"), 0)
})
