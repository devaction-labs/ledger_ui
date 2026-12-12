// LedgerUI.Enter: is-ready on intersect, lu:enter, data-animated at the end, replay by sessionStorage, reduced motion.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/enter_test.mjs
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

// a fake clock: timers and animation frames only run when the test says so
let w, now, timers, frames, nextId
function clock() {
  now = 0; timers = []; frames = []; nextId = 1
  w.setTimeout = (fn, ms = 0) => { const id = nextId++; timers.push({id, at: now + ms, fn}); return id }
  w.clearTimeout = (id) => { timers = timers.filter((t) => t.id !== id) }
  w.requestAnimationFrame = (fn) => { const id = nextId++; frames.push({id, fn}); return id }
  w.cancelAnimationFrame = (id) => { frames = frames.filter((f) => f.id !== id) }
}
// runs the due timers and one animation frame per 16ms step
function advance(ms) {
  const end = now + ms
  while (now < end) {
    now = Math.min(end, now + 16)
    for (const t of timers.filter((t) => t.at <= now).sort((a, b) => a.at - b.at)) {
      timers = timers.filter((x) => x !== t)
      t.fn()
    }
    const fs = frames; frames = []
    for (const f of fs) f.fn(now)
  }
}

let hook, io, reducedMotion
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/dash"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document})
  w.matchMedia = () => ({matches: reducedMotion})
  w.IntersectionObserver = class {
    constructor(cb) { this.cb = cb; this.els = []; io = this }
    observe(el) { this.els.push(el) }
    disconnect() { this.els = []; this.gone = true }
    fire(on = true) { this.cb(this.els.map((target) => ({target, isIntersecting: on}))) }
  }
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/enter.js")))).default
}

function mount(id = "k1", i = 3) {
  document.body.innerHTML = `<div id="${id}" data-lu-enter style="--i: ${i}"><span data-part="kpi-value"></span></div>`
  const el = document.getElementById(id)
  const events = []
  el.addEventListener("lu:enter", (e) => events.push(e.detail))
  const h = Object.assign(Object.create(hook), {el})
  h.mounted()
  return {h, el, events}
}
const stored = () => w.sessionStorage.getItem("lu-enter:/dash")
function reset() { w.sessionStorage.clear(); reducedMotion = false; io = null; clock() }

test("is-ready and lu:enter only when the card intersects", {skip}, () => {
  reset()
  const {h, el, events} = mount()
  assert.equal(el.classList.contains("is-ready"), false)
  assert.deepEqual(events, [])
  io.fire(false)
  assert.equal(el.classList.contains("is-ready"), false)
  io.fire(true)
  assert.equal(el.classList.contains("is-ready"), true)
  assert.deepEqual(events, [{replay: false}])
  assert.equal(el.hasAttribute("data-animated"), false)
  assert.equal(io.gone, true)
  h.destroyed()
})

test("data-animated when the last transition ends, and the id is remembered", {skip}, async () => {
  reset()
  const {h, el} = mount()
  io.fire()
  await Promise.resolve() // the ids of a burst are written together, in a microtask
  assert.deepEqual(JSON.parse(stored()), ["k1"])
  const a = el.firstElementChild
  const ev = (type, target) => target.dispatchEvent(new w.Event(type, {bubbles: true}))
  ev("transitionrun", a)
  ev("transitionrun", el.firstElementChild)
  ev("transitionend", a)
  assert.equal(el.hasAttribute("data-animated"), true)
  h.destroyed()
})

test("a transition that never runs: the safety timeout sets data-animated", {skip}, () => {
  reset()
  const {h, el} = mount("k2", 0)
  io.fire()
  advance(500)
  assert.equal(el.hasAttribute("data-animated"), false)
  advance(1500)
  assert.equal(el.hasAttribute("data-animated"), true)
  h.destroyed()
})

test("replay: an id that already animated in this session mounts in its end state", {skip}, () => {
  reset()
  w.sessionStorage.setItem("lu-enter:/dash", JSON.stringify(["k1"]))
  const {el, events} = mount()
  assert.equal(el.classList.contains("is-ready"), true)
  assert.equal(el.hasAttribute("data-animated"), true)
  assert.deepEqual(events, [{replay: true}])
  assert.equal(io, null)
})

test("a second mount of the same id (patch, back) does not repeat the entrance", {skip}, () => {
  reset()
  const first = mount()
  io.fire()
  first.h.destroyed()
  const again = mount()
  assert.deepEqual(again.events, [{replay: true}])
  assert.equal(again.el.hasAttribute("data-animated"), true)
})

test("prefers-reduced-motion: the end state at once", {skip}, () => {
  reset()
  reducedMotion = true
  const {el, events} = mount()
  assert.equal(el.classList.contains("is-ready"), true)
  assert.equal(el.hasAttribute("data-animated"), true)
  assert.deepEqual(events, [{replay: true}])
})

test("no IntersectionObserver: the end state at once", {skip}, () => {
  reset()
  const Orig = w.IntersectionObserver
  w.IntersectionObserver = undefined
  const {el, events} = mount()
  w.IntersectionObserver = Orig
  assert.equal(el.hasAttribute("data-animated"), true)
  assert.deepEqual(events, [{replay: true}])
})

test("blocked sessionStorage does not break the entrance", {skip}, () => {
  reset()
  const desc = Object.getOwnPropertyDescriptor(w, "sessionStorage")
  Object.defineProperty(w, "sessionStorage", {configurable: true, get() { throw new w.DOMException("denied", "SecurityError") }})
  try {
    const {h, el, events} = mount()
    io.fire()
    assert.equal(el.classList.contains("is-ready"), true)
    assert.deepEqual(events, [{replay: false}])
    advance(2000)
    assert.equal(el.hasAttribute("data-animated"), true)
    h.destroyed()
  } finally {
    Object.defineProperty(w, "sessionStorage", desc)
  }
})

test("destroyed disconnects the observer and clears the timer", {skip}, () => {
  reset()
  const {h, el} = mount()
  const o = io
  h.destroyed()
  assert.equal(o.gone, true)
  const m = mount("k3")
  io.fire()
  m.h.destroyed()
  assert.equal(timers.length, 0)
  advance(3000)
  assert.equal(m.el.hasAttribute("data-animated"), false)
  void el
})
