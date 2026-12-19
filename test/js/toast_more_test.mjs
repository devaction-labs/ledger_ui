// LedgerUI.ToastMore: the "Show more" button of a toast_card / status_toast rendered in the page.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/toast_more_test.mjs
// jsdom is a devDependency (npm install): the tests are skipped when it cannot be found, and fail when CI=true.
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {dirname, join} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

let hook, reducedMotion = false
const animations = []
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "http://localhost/"})
  const w = dom.window
  w.matchMedia = () => ({matches: reducedMotion})
  w.Element.prototype.animate = function (frames, opts) { const a = {frames, opts, el: this}; animations.push(a); return a }
  Object.assign(globalThis, {window: w, document: w.document})
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/toast_more.js")).href)).default
}

const overflow = (on) => {
  Object.defineProperty(window.HTMLElement.prototype, "scrollHeight", {configurable: true, get() { return on ? 80 : 0 }})
  Object.defineProperty(window.HTMLElement.prototype, "clientHeight", {configurable: true, get() { return on ? 40 : 0 }})
}

function mount(part = "toast-card", textPart = "toast-description") {
  document.body.innerHTML = `<div data-part="${part}" id="c"><span data-part="${textPart}" data-clamp="2">long text</span>` +
    `<button id="c-more" data-part="toast-more" data-more="Ver mais" data-less="Ver menos" aria-expanded="false"><span data-part="toast-more-label">Ver mais</span></button></div>`
  const el = document.getElementById("c-more")
  const h = Object.assign(Object.create(hook), {el})
  h.mounted()
  return {h, el, card: document.getElementById("c")}
}

test("mount: the button stays when the text is cut and hides when it fits (scrollHeight <= clientHeight)", {skip}, () => {
  overflow(true)
  assert.equal(mount().el.hidden, false)
  overflow(false)
  const t = mount()
  assert.equal(t.el.hidden, true)
  assert.equal(t.card.hasAttribute("data-clamped"), false)
  overflow(true)
  t.h.updated()
  assert.equal(t.el.hidden, false, "updated measures again")
  assert.equal(t.card.hasAttribute("data-clamped"), true)
})

test("click: toggles data-expanded and data-lu-paused on the card, aria-expanded and the label", {skip}, () => {
  overflow(true)
  const {el, card} = mount()
  const label = el.querySelector("[data-part=toast-more-label]")
  el.click()
  assert.equal(card.hasAttribute("data-expanded"), true)
  assert.equal(card.hasAttribute("data-lu-paused"), true)
  assert.equal(el.getAttribute("aria-expanded"), "true")
  assert.equal(label.textContent, "Ver menos")
  el.click()
  assert.equal(card.hasAttribute("data-expanded"), false)
  assert.equal(card.hasAttribute("data-lu-paused"), false)
  assert.equal(el.getAttribute("aria-expanded"), "false")
  assert.equal(label.textContent, "Ver mais")
})

test("an open card keeps its button even if the text now fits, and survives a patch that drops the attributes", {skip}, () => {
  overflow(true)
  const {h, el, card} = mount()
  el.click()
  overflow(false)
  card.removeAttribute("data-expanded")
  h.updated()
  assert.equal(el.hidden, false)
  assert.equal(card.hasAttribute("data-expanded"), true)
})

test("the height animates in 160 ms with the canvas easing; reduced motion has no animation", {skip}, () => {
  overflow(true)
  const {el, card} = mount()
  let height = 56
  Object.defineProperty(card, "offsetHeight", {configurable: true, get() { return card.hasAttribute("data-expanded") ? 120 : height }})
  animations.length = 0
  el.click()
  assert.equal(animations.length, 1)
  assert.equal(animations[0].opts.duration, 160)
  assert.equal(animations[0].opts.easing, "cubic-bezier(.2,.8,.2,1)")
  assert.deepEqual(animations[0].frames, [{height: "56px"}, {height: "120px"}])
  reducedMotion = true
  animations.length = 0
  el.click()
  assert.equal(animations.length, 0)
  reducedMotion = false
})

test("the click event reaches the toaster: ledger:toast-more bubbles with the state", {skip}, () => {
  overflow(true)
  const {el} = mount()
  const seen = []
  document.body.addEventListener("ledger:toast-more", (e) => seen.push(e.detail.expanded))
  el.click()
  el.click()
  assert.deepEqual(seen, [true, false])
})

test("the status toast: the same button, the same card attributes", {skip}, () => {
  overflow(true)
  const {el, card} = mount("status-toast", "status-toast-msg")
  el.click()
  assert.equal(card.hasAttribute("data-expanded"), true)
})

test("destroyed stops listening and leaves the card closed", {skip}, () => {
  overflow(true)
  const {h, el, card} = mount()
  el.click()
  h.destroyed()
  assert.equal(card.hasAttribute("data-expanded"), false)
  el.click()
  assert.equal(card.hasAttribute("data-expanded"), false)
})

test("measured small, then the text grows: the button shows and data-clamped turns on (ResizeObserver)", {skip}, () => {
  const observers = []
  globalThis.ResizeObserver = class { constructor(fn) { this.fn = fn; this.on = true; observers.push(this) } observe() {} disconnect() { this.on = false } }
  let width = 0, tall = false
  Object.defineProperty(window.HTMLElement.prototype, "clientWidth", {configurable: true, get() { return width }})
  Object.defineProperty(window.HTMLElement.prototype, "scrollHeight", {configurable: true, get() { return tall ? 144 : 36 }})
  Object.defineProperty(window.HTMLElement.prototype, "clientHeight", {configurable: true, get() { return 36 }})
  try {
    const {h, el, card} = mount()
    el.hidden = true
    h.updated() // no size yet: nothing is decided
    assert.equal(el.hidden, true)
    assert.equal(card.hasAttribute("data-clamped"), false)
    width = 340
    observers[0].fn() // it fits
    assert.equal(el.hidden, true)
    tall = true // the layout settled and the text is cut
    observers[0].fn()
    assert.equal(el.hidden, false)
    assert.equal(card.hasAttribute("data-clamped"), true)
    h.destroyed()
    assert.equal(observers[0].on, false, "destroyed disconnects the observer")
  } finally {
    delete globalThis.ResizeObserver
    delete window.HTMLElement.prototype.clientWidth
  }
})
