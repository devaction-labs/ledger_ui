// The slide of the chosen surface in tabs and theme_switch (lib/slide.js; segmented_test.mjs covers segmented).
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/slide_test.mjs
// jsdom is a devDependency (npm install): the tests are skipped when it cannot be found, and fail when CI=true.
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"

const require = createRequire(import.meta.url)
let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

let tabs, theme
let still = false
if (JSDOM) {
  const w = new JSDOM("<!doctype html><html><body></body></html>", {url: "http://localhost/"}).window
  w.matchMedia = () => ({matches: still, addEventListener() {}, removeEventListener() {}})
  const FILL = {backgroundColor: "rgb(255, 255, 255)", boxShadow: "none", borderRadius: "9px", color: "rgb(0, 0, 0)"}
  const NONE = {backgroundColor: "rgba(0, 0, 0, 0)", boxShadow: "none", borderRadius: "9px", color: "rgb(9, 9, 9)", content: "none"}
  // the only style that matters here: the chosen tab has a fill
  const style = (el, pseudo) => (!pseudo && el.dataset.state === "on" ? FILL : NONE)
  Object.assign(globalThis, {window: w, document: w.document, CustomEvent: w.CustomEvent, localStorage: w.localStorage, getComputedStyle: style})
  // jsdom has no layout: a choice is 50px wide, the sliding element is where the test puts it
  w.Element.prototype.getBoundingClientRect = function () {
    const left = this.tagName === "I" ? (this.at ?? 0) : Number(this.dataset.x)
    return {left, top: 0, width: 50, height: 28}
  }
  w.Element.prototype.animate = function (frames, opts) {
    return {el: this, frames, opts, cancelled: false, cancel() { this.cancelled = true }}
  }
  tabs = (await import("../../priv/static/ledger_ui/hooks/tabs.js")).default
  theme = (await import("../../priv/static/ledger_ui/hooks/theme_switch.js")).default
}

const NAMES = ["a", "b", "c"]
function mount(part = "tabs-list", link = false) {
  still = false
  document.body.innerHTML = `<div id="t" role="tablist" data-part="${part}">${NAMES.map((n, i) => {
    const attrs = `data-part="tab" data-x="${i * 52}" id="t-tab-${n}" ${n === "a" ? 'data-state="on"' : ""}`
    return link ? `<a ${attrs}>${n}</a>` : `<button role="tab" ${attrs}>${n}</button>`
  }).join("")}</div>`
  const el = document.getElementById("t")
  const h = Object.assign(Object.create(tabs), {el, pushEvent() {}, liveSocket: {execJS() {}}})
  h.mounted()
  const $ = (n) => document.getElementById(`t-tab-${n}`)
  return {el, h, $, thumbs: () => el.querySelectorAll("i").length, move: () => h.sliding.anims.at(-1),
    click: (n) => $(n).dispatchEvent(new window.MouseEvent("click", {bubbles: true}))}
}

test("tabs: a click slides the fill; at rest there is nothing extra", {skip}, () => {
  const {el, click, thumbs, move} = mount()
  assert.equal(thumbs(), 0)
  click("c")
  assert.equal(thumbs(), 1)
  assert.equal(el.style.isolation, "isolate")
  assert.deepEqual(move().frames.map((f) => f.translate), ["0px 0px", "104px 0px"])
  move().onfinish()
  assert.equal(thumbs(), 0)
  assert.equal(el.style.isolation, "")
})

test("tabs: a click in the middle starts from where the surface is; a patch does not end it", {skip}, () => {
  const {el, h, click, thumbs, move} = mount()
  click("c")
  h.sliding.thumb.at = 40
  click("b")
  assert.equal(move().frames[0].translate, "40px 0px")
  h.sliding.thumb.remove()
  el.removeAttribute("style")
  h.updated()
  assert.equal(thumbs(), 1)
  assert.equal(el.style.isolation, "isolate")
  h.destroyed()
  assert.equal(thumbs(), 0)
})

test("link tabs slide when the patch arrives, not on the click", {skip}, () => {
  const {h, $, click, thumbs} = mount("tabs-list", true)
  click("b")
  assert.equal(thumbs(), 0)
  $("a").removeAttribute("data-state")
  $("b").setAttribute("data-state", "on")
  h.updated()
  assert.equal(thumbs(), 1)
})

test("no slide in folder_tabs (it has a view transition) nor with reduced motion", {skip}, () => {
  const folder = mount("folder-tabs-strip")
  folder.click("b")
  assert.equal(folder.thumbs(), 0)
  const t = mount()
  still = true
  t.click("b")
  assert.equal(t.thumbs(), 0)
  assert.equal(t.$("b").getAttribute("aria-selected"), "true")
  still = false
})

test("theme_switch: the choice slides, not on mount, and the choices stay three", {skip}, () => {
  still = false
  localStorage.setItem("theme", "light")
  document.body.innerHTML = `<span id="ts" data-lu-variant="segmented">${[0, 1, 2].map((i) => `<span role="radio" data-x="${i * 34}"></span>`).join("")}</span>`
  const el = document.getElementById("ts")
  const h = Object.assign(Object.create(theme), {el})
  h.mounted()
  assert.equal(el.querySelectorAll("i").length, 0)
  el.children[1].dispatchEvent(new window.MouseEvent("click", {bubbles: true}))
  assert.equal(el.querySelectorAll("i").length, 1)
  assert.equal(h.items().length, 3)
  assert.equal(h.sliding.anims.at(-1).frames[1].translate, "34px 0px")
  h.destroyed()
  assert.equal(el.querySelectorAll("i").length, 0)
})

test("tabs: in a centred list each frame is measured at its own size", {skip}, () => {
  const {click, move} = mount()
  const real = window.Element.prototype.getBoundingClientRect
  const W = {"t-tab-a": 50, "t-tab-c": 90}
  window.Element.prototype.getBoundingClientRect = function () {
    if (this.tagName !== "I") return {left: Number(this.dataset.x), top: 0, width: W[this.id] ?? 50, height: 28}
    const width = parseFloat(this.style.width) || 0
    return {left: 100 - width / 2, top: 0, width, height: 28} // justify-center: the static position follows the width
  }
  try {
    click("c")
    assert.deepEqual(move().frames.map((f) => [f.translate, f.width]), [["-75px 0px", "50px"], ["49px 0px", "90px"]])
  } finally { window.Element.prototype.getBoundingClientRect = real }
})
