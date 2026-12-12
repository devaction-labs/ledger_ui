// LedgerUI.RailPreview: the active item of `rail/1` is brought into view inside the scrollable nav group.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/rail_active_scroll_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {pathToFileURL, fileURLToPath} from "node:url"
import {dirname, join} from "node:path"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : "jsdom not found (run `npm install` or set JSDOM_PATH)"

let Hook, w
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  w = dom.window
  w.matchMedia = () => ({matches: false, addEventListener() {}, removeEventListener() {}})
  Object.assign(globalThis, {window: w, document: w.document})
  Hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/rail_preview.js")))).default
}

// jsdom has no layout: the group and the items get fake geometry and count reads and writes.
// vertical: group box top 100..300 (200px), items 40px high, item i at top = 100 + i*40 - scrollTop.
function mount({active = 0, count = 10, axis = "y", overflow = true, scroll = 0} = {}) {
  const items = Array.from({length: count}, (_, i) =>
    `<a href="/p${i}" data-rail-item ${i === active ? 'aria-current="page"' : ""}>${i}</a>`).join("")
  document.body.innerHTML = `<nav id="rail"><div data-group="nav">${items}</div></nav>`
  const el = document.getElementById("rail")
  const nav = el.querySelector('[data-group="nav"]')
  const stats = {reads: 0, writesTop: 0, writesLeft: 0}
  const size = overflow ? count * 40 : 100
  const y = axis === "y"
  let top = y ? scroll : 0
  let left = y ? 0 : scroll
  Object.defineProperties(nav, {
    scrollHeight: {get: () => (y ? size : 200)}, clientHeight: {get: () => 200},
    scrollWidth: {get: () => (y ? 200 : size)}, clientWidth: {get: () => 200},
    scrollTop: {get: () => top, set: (v) => { stats.writesTop++; top = v }},
    scrollLeft: {get: () => left, set: (v) => { stats.writesLeft++; left = v }},
  })
  nav.getBoundingClientRect = () => { stats.reads++; return {top: 100, bottom: 300, left: 100, right: 300, width: 200, height: 200} }
  const geo = (node, i) => {
    node.getBoundingClientRect = () => {
      stats.reads++
      return y
        ? {top: 100 + i * 40 - top, bottom: 140 + i * 40 - top, left: 100, right: 300, width: 200, height: 40}
        : {left: 100 + i * 40 - left, right: 140 + i * 40 - left, top: 100, bottom: 140, width: 40, height: 40}
    }
  }
  nav.querySelectorAll("[data-rail-item]").forEach(geo)
  const h = Object.assign(Object.create(Hook), {el})
  return {el, nav, h, stats, pos: () => ({top, left}), setActive: (i) => {
    nav.querySelectorAll("[data-rail-item]").forEach((a, j) => j === i ? a.setAttribute("aria-current", "page") : a.removeAttribute("aria-current"))
  }}
}

function trackPage() {
  const calls = []
  w.scrollTo = (...a) => calls.push(["scrollTo", a])
  w.scrollBy = (...a) => calls.push(["scrollBy", a])
  w.Element.prototype.scrollIntoView = function () { calls.push(["scrollIntoView"]) }
  return calls
}

test("active item below the area scrolls the group to it, with margin", {skip}, () => {
  const page = trackPage()
  const t = mount({active: 8}) // top 420, bottom 460; area 100..300
  t.h.mounted()
  assert.equal(t.pos().top, 460 - 300 + 8)
  assert.equal(t.stats.writesTop, 1)
  assert.equal(t.stats.writesLeft, 0)
  assert.deepEqual(page, [])
  t.h.destroyed()
})

test("active item above the area scrolls the group up", {skip}, () => {
  const t = mount({active: 3, scroll: 200}) // top 100+120-200 = 20
  t.h.mounted()
  assert.equal(t.pos().top, 200 - 88)
  assert.equal(t.stats.writesTop, 1)
  t.h.destroyed()
})

test("active item to the right of the area scrolls horizontally", {skip}, () => {
  const t = mount({active: 7, axis: "x"}) // left 380, right 420; area 100..300
  t.h.mounted()
  assert.equal(t.pos().left, 420 - 300 + 8)
  assert.equal(t.stats.writesLeft, 1)
  assert.equal(t.stats.writesTop, 0)
  t.h.destroyed()
})

test("active item already visible writes nothing", {skip}, () => {
  const t = mount({active: 2}) // top 180, bottom 220
  t.h.mounted()
  assert.equal(t.stats.writesTop + t.stats.writesLeft, 0)
  t.h.destroyed()
})

test("an item partly inside the margin still scrolls", {skip}, () => {
  const t = mount({active: 4}) // top 260, bottom 300: touches the edge, within the 8px margin
  t.h.mounted()
  assert.equal(t.pos().top, 8)
  t.h.destroyed()
})

test("a group without overflow writes nothing and reads no layout", {skip}, () => {
  const t = mount({active: 8, overflow: false})
  t.h.mounted()
  assert.equal(t.stats.writesTop + t.stats.writesLeft, 0)
  assert.equal(t.stats.reads, 0)
  t.h.destroyed()
})

test("updated() without a change of the active item reads no layout and does not scroll again", {skip}, () => {
  const t = mount({active: 8})
  t.h.mounted()
  const reads = t.stats.reads
  t.nav.scrollTop = 0 // the user scrolled away
  const writes = t.stats.writesTop
  t.h.updated()
  t.h.updated()
  assert.equal(t.stats.reads, reads)
  assert.equal(t.stats.writesTop, writes)
  assert.equal(t.pos().top, 0)
  t.h.destroyed()
})

test("updated() with another active item scrolls to it", {skip}, () => {
  const t = mount({active: 0})
  t.h.mounted()
  assert.equal(t.stats.writesTop, 0)
  t.setActive(9) // top 460
  t.h.updated()
  assert.equal(t.pos().top, 200) // 208 clamped to scrollHeight - clientHeight
  t.h.destroyed()
})

test("a client update of aria-current (observer) re-checks the active item", {skip}, async () => {
  const t = mount({active: 0})
  globalThis.MutationObserver = w.MutationObserver
  t.h.mounted()
  t.setActive(9)
  await new Promise((r) => setTimeout(r, 10))
  assert.equal(t.stats.writesTop, 1)
  t.h.destroyed()
})

test("destroyed() disconnects the observer", {skip}, async () => {
  const t = mount({active: 0})
  globalThis.MutationObserver = w.MutationObserver
  t.h.mounted()
  t.h.destroyed()
  t.setActive(9)
  await new Promise((r) => setTimeout(r, 10))
  assert.equal(t.stats.writesTop, 0)
})

test("the page is never scrolled", {skip}, () => {
  const page = trackPage()
  const t = mount({active: 9})
  t.h.mounted()
  t.setActive(0)
  t.h.updated()
  assert.equal(t.stats.writesTop, 2)
  assert.deepEqual(page, [])
  t.h.destroyed()
})
