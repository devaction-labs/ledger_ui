// segmented: the slide of the chosen surface (start, interruption, patch, server value, reduced motion) in a jsdom document.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/segmented_test.mjs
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

let hook
let still = false
if (JSDOM) {
  const w = new JSDOM("<!doctype html><html><body></body></html>", {url: "http://localhost/"}).window
  w.matchMedia = () => ({matches: still})
  Object.assign(globalThis, {window: w, document: w.document, Event: w.Event, getComputedStyle: w.getComputedStyle.bind(w)})
  // jsdom has no layout: a segment is 50px wide, the sliding element is where the test puts it
  w.Element.prototype.getBoundingClientRect = function () {
    const left = this.tagName === "I" ? (this.at ?? 0) : Number(this.dataset.x)
    return {left, top: 0, width: 50, height: 28}
  }
  w.Element.prototype.animate = function (frames, opts) {
    const a = {el: this, frames, opts, cancelled: false, cancel() { this.cancelled = true }}
    return a
  }
  hook = (await import("../../priv/static/ledger_ui/hooks/segmented.js")).default
}

function mount() {
  still = false
  document.body.innerHTML = `<div id="s">${["a", "b", "c"].map((v, i) =>
    `<button data-x="${i * 52}" data-lu-value="${v}" aria-pressed="${v === "a"}">${v}</button>`).join("")}<input type="hidden" value="a" data-lu-v></div>`
  const el = document.getElementById("s")
  const h = Object.assign(Object.create(hook), {el, pushEvent() {}})
  h.mounted()
  const click = (v) => el.querySelector(`[data-lu-value=${v}]`).dispatchEvent(new window.MouseEvent("click", {bubbles: true}))
  const move = () => h.sliding.anims.at(-1)
  return {el, h, click, move, thumbs: () => el.querySelectorAll("i").length}
}

test("no extra element at rest; a click slides from the old segment to the new one", {skip}, () => {
  const {h, click, move, thumbs} = mount()
  assert.equal(thumbs(), 0)
  click("b")
  assert.equal(thumbs(), 1)
  assert.deepEqual(move().frames.map((f) => f.translate), ["0px 0px", "52px 0px"])
  move().onfinish()
  assert.equal(thumbs(), 0)
  assert.equal(h.sliding.thumb, null)
  assert.equal(h.el.style.isolation, "")
})

test("a click in the middle starts from where the surface is", {skip}, () => {
  const {h, click, move, thumbs} = mount()
  click("c")
  const first = [...h.sliding.anims]
  h.sliding.thumb.at = 30
  click("a")
  assert.equal(move().frames[0].translate, "30px 0px")
  assert.ok(first.every((a) => a.cancelled))
  assert.equal(thumbs(), 1)
})

test("a patch that drops the element does not end the slide", {skip}, () => {
  const {h, click} = mount()
  click("b")
  const {thumb, anims} = h.sliding
  thumb.remove()
  h.updated()
  assert.ok(thumb.isConnected)
  assert.equal(h.sliding.anims, anims)
})

test("a new value from the server slides too; the same value does not", {skip}, () => {
  const {el, h, thumbs} = mount()
  h.updated()
  assert.equal(thumbs(), 0)
  el.querySelector("[data-lu-v]").value = "c"
  h.updated()
  assert.equal(thumbs(), 1)
  assert.equal(h.value, "c")
})

test("reduced motion changes at once; destroyed cleans up", {skip}, () => {
  const {el, h, click, thumbs} = mount()
  still = true
  click("b")
  assert.equal(thumbs(), 0)
  assert.equal(el.querySelector("[data-lu-value=b]").getAttribute("aria-pressed"), "true")
  still = false
  click("c")
  h.destroyed()
  assert.equal(thumbs(), 0)
})

test("the sliding surface has the colour of the chosen segment in each theme", {skip}, () => {
  for (const [theme, token] of [["light", "--lu-bg-panel"], ["dark", "--lu-ink"]]) {
    const {h, click} = mount()
    document.documentElement.dataset.theme = theme
    click("b")
    assert.ok(h.sliding.surface.background.includes(`var(${token})`), theme)
  }
  delete document.documentElement.dataset.theme
})

test("selected_style=brand: the sliding surface is the brand gradient, and the segment under it has no image", {skip}, () => {
  const {el, h, click, move} = mount()
  el.dataset.luSelected = "brand"
  click("b")
  assert.equal(h.sliding.surface.background, "var(--lu-fill-brand)")
  const chosen = h.sliding.anims.find((a) => a.el === el.querySelector("[data-lu-value=b]"))
  assert.deepEqual(chosen.frames.backgroundImage, ["none", "none"], "the chosen segment is transparent while the surface slides")
  move().onfinish?.()
})

test("the nearest data-theme decides the sliding surface (light in dark, dark in light, dark > light > dark, four levels)", {skip}, () => {
  const cases = [
    [["dark", "light"], "--lu-bg-panel"],
    [["light", "dark"], "--lu-ink"],
    [["dark", "light", "dark"], "--lu-ink"],
    [["light", "dark", "light"], "--lu-bg-panel"],
    [["dark", "light", "dark", "light"], "--lu-bg-panel"],
    [["light", "dark", "light", "dark"], "--lu-ink"],
  ]
  for (const [chain, token] of cases) {
    const {el, h, click} = mount()
    // wrap the segmented in the nested regions, outermost first
    let host = el
    for (const theme of [...chain].reverse()) {
      const wrap = document.createElement("div")
      wrap.dataset.theme = theme
      host.replaceWith(wrap)
      wrap.appendChild(host)
      host = wrap
    }
    click("b")
    assert.ok(h.sliding.surface.background.includes(`var(${token})`), chain.join(">"))
  }
})
