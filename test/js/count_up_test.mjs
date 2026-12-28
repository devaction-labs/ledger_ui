// LedgerUI.CountUp: counts to data-value after the card's lu:enter; no count on replay; updated counts and flashes.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/count_up_test.mjs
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

let hook, reducedMotion
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/dash"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document})
  w.matchMedia = () => ({matches: reducedMotion})
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/count_up.js")))).default
}

const reset = () => { reducedMotion = false; clock() }
const span = (attrs, text) => `<span id="c" data-part="count-up" ${attrs}>${text}</span>`
function mount(inner, card = true) {
  document.body.innerHTML = card
    ? `<div id="k" data-lu-enter><div data-part="kpi-status">ok</div>${inner}</div>`
    : inner
  const el = document.getElementById("c")
  const h = Object.assign(Object.create(hook), {el})
  h.mounted()
  return {h, el, card: document.getElementById("k")}
}
const enter = (card, replay) => card.dispatchEvent(new w.CustomEvent("lu:enter", {detail: {replay}}))
// a patch from the server: new attributes and the final text
function patch(h, value, text) {
  h.el.setAttribute("data-value", String(value))
  h.el.textContent = text
  h.updated()
}

test("waits for lu:enter, keeps the server text, then counts to the final value (pt-BR)", {skip}, () => {
  reset()
  const {h, el, card} = mount(span('data-value="40852" data-locale="pt-BR"', "40.852"))
  advance(2000)
  assert.equal(el.textContent, "40.852")
  assert.equal(card.classList.contains("lu-after-count"), false)
  enter(card, false)
  assert.equal(el.textContent, "0")
  advance(300)
  const mid = el.textContent
  assert.notEqual(mid, "0")
  assert.notEqual(mid, "40.852")
  advance(1000)
  assert.equal(el.textContent, "40.852")
  assert.equal(card.classList.contains("lu-after-count"), true)
  h.destroyed()
})

test("decimals and locales: pt-BR 96,3 and en 96.3 / 40,852", {skip}, () => {
  reset()
  let m = mount(span('data-value="96.3" data-decimals="1" data-locale="pt-BR"', "96,3"))
  enter(m.card, false); advance(1500)
  assert.equal(m.el.textContent, "96,3")
  m.h.destroyed()
  m = mount(span('data-value="96.3" data-decimals="1" data-locale="en"', "96.3"))
  enter(m.card, false); advance(1500)
  assert.equal(m.el.textContent, "96.3")
  m.h.destroyed()
  m = mount(span('data-value="40852" data-locale="en"', "40,852"))
  enter(m.card, false); advance(1500)
  assert.equal(m.el.textContent, "40,852")
  m.h.destroyed()
})

test("prefix, suffix and data-from", {skip}, () => {
  reset()
  const {h, el, card} = mount(span('data-value="96.3" data-decimals="1" data-locale="pt-BR" data-prefix="R$ " data-suffix="%" data-from="90"', "R$ 96,3%"))
  enter(card, false)
  assert.equal(el.textContent, "R$ 90,0%")
  advance(1500)
  assert.equal(el.textContent, "R$ 96,3%")
  h.destroyed()
})

test("replay: no count, the server text stays and the seal is on", {skip}, () => {
  reset()
  const {el, card} = mount(span('data-value="40852" data-locale="pt-BR"', "40.852"))
  enter(card, true)
  advance(2000)
  assert.equal(el.textContent, "40.852")
  assert.equal(card.classList.contains("lu-after-count"), true)
})

test("a card already animated at mount: no count, seal on", {skip}, () => {
  reset()
  document.body.innerHTML = `<div id="k" data-lu-enter data-animated>${span('data-value="5"', "5")}</div>`
  const el = document.getElementById("c")
  const h = Object.assign(Object.create(hook), {el})
  h.mounted()
  assert.equal(el.textContent, "5")
  assert.equal(document.getElementById("k").classList.contains("lu-after-count"), true)
})

test("reduced motion: final text and the seal at once", {skip}, () => {
  reset()
  reducedMotion = true
  const {el, card} = mount(span('data-value="40852" data-locale="pt-BR"', "40.852"))
  assert.equal(el.textContent, "40.852")
  assert.equal(card.classList.contains("lu-after-count"), true)
  enter(card, false)
  advance(2000)
  assert.equal(el.textContent, "40.852")
})

test("outside a card it counts on mount", {skip}, () => {
  reset()
  const {h, el} = mount(span('data-value="1200" data-locale="en"', "1,200"), false)
  advance(300)
  assert.notEqual(el.textContent, "1,200")
  advance(1000)
  assert.equal(el.textContent, "1,200")
  h.destroyed()
})

test("updated: counts from the old value and flashes pos / neg for 1.2s", {skip}, () => {
  reset()
  const {h, el, card} = mount(span('data-value="100" data-locale="en"', "100"))
  enter(card, true)
  patch(h, 150, "150")
  assert.equal(card.classList.contains("lu-changed"), true)
  assert.equal(card.getAttribute("data-lu-changed"), "pos")
  advance(200)
  const mid = Number(el.textContent)
  assert.ok(mid > 100 && mid < 150, `mid ${mid}`)
  advance(300)
  assert.equal(el.textContent, "150")
  advance(800)
  assert.equal(card.classList.contains("lu-changed"), false)
  assert.equal(card.hasAttribute("data-lu-changed"), false)
  patch(h, 120, "120")
  assert.equal(card.getAttribute("data-lu-changed"), "neg")
  advance(1300)
  assert.equal(el.textContent, "120")
  assert.equal(card.classList.contains("lu-changed"), false)
  h.destroyed()
})

test("updated with the same value does not count or flash", {skip}, () => {
  reset()
  const {h, el, card} = mount(span('data-value="100" data-locale="en"', "100"))
  enter(card, true)
  patch(h, 100, "100")
  assert.equal(card.classList.contains("lu-changed"), false)
  assert.equal(el.textContent, "100")
  h.destroyed()
})

test("destroyed clears the count, the timers and the listener", {skip}, () => {
  reset()
  const {h, card} = mount(span('data-value="100" data-locale="en"', "100"))
  enter(card, false)
  h.destroyed()
  assert.equal(timers.length, 0)
  assert.equal(frames.length, 0)
  const m = mount(span('data-value="7"', "7"))
  m.h.destroyed()
  enter(m.card, false)
  assert.equal(timers.length, 0)
})

test("data-dec and data-thou (the server's separators) win over what Intl writes for the tag", {skip}, () => {
  reset()
  // Intl writes "1,234.5" for es-MX; the server says "1 234,5"
  let m = mount(span('data-value="1234.5" data-decimals="1" data-locale="es-MX" data-dec="," data-thou=" "', "1 234,5"))
  enter(m.card, false); advance(1500)
  assert.equal(m.el.textContent, "1 234,5")
  m.h.destroyed()
  // negative numbers and no grouping digits
  m = mount(span('data-value="-1234567" data-locale="fr" data-dec="," data-thou="."', "-1.234.567"))
  enter(m.card, false); advance(1500)
  assert.equal(m.el.textContent, "-1.234.567")
  m.h.destroyed()
  // an update re-reads the separators
  m = mount(span('data-value="1000" data-locale="en" data-dec="," data-thou="."', "1.000"))
  enter(m.card, false); advance(1500)
  m.el.setAttribute("data-dec", "."); m.el.setAttribute("data-thou", "'")
  patch(m.h, 2000, "2'000")
  advance(1500)
  assert.equal(m.el.textContent, "2'000")
  m.h.destroyed()
})
