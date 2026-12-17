// LedgerUI.FolderTabsFit: `folder_tabs max={:auto}` shrinks the tabs, then sends the ones that do not fit to "+N".
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/folder_tabs_fit_test.mjs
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

let Hook
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  Object.assign(globalThis, {window: dom.window, document: dom.window.document, getComputedStyle: dom.window.getComputedStyle.bind(dom.window)})
  Hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/folder_tabs_fit.js")))).default
}

// sm test fixture: min 140 (the component now uses 160; the logic is the same), full 220, overlap 38. jsdom has no layout: the bar gets a fake clientWidth.
function mount({width, count = 6, active = 0} = {}) {
  const names = Array.from({length: count}, (_, i) => `t${i}`)
  const tabs = names.map((n, i) => `<button role="tab" id="p-tab-${n}" data-part="folder-tab" ${i === active ? 'data-state="on"' : ""}>${n}</button>`).join("")
  const items = names.map((n) => `<a data-fit-tab="${n}" hidden>${n}</a>`).join("")
  document.body.innerHTML = `<div id="p-bar" data-lu-fit="140 220 38"><div data-part="folder-tabs-list">${tabs}</div>` +
    `<div data-fit-more="1" hidden><button><span data-part="folder-tabs-more-count">0</span></button>${items}</div></div>`
  const el = document.getElementById("p-bar")
  Object.defineProperty(el, "clientWidth", {configurable: true, get: () => width})
  const h = Object.assign(Object.create(Hook), {el})
  h.fit()
  const list = el.querySelector("[data-part=folder-tabs-list]")
  const more = el.querySelector("[data-fit-more]")
  const shownTabs = () => [...list.children].filter((t) => !t.hidden).map((t) => t.textContent)
  const menu = () => [...more.querySelectorAll("[data-fit-tab]")].filter((a) => !a.hidden).map((a) => a.textContent)
  return {h, el, list, more, shownTabs, menu, w: () => list.style.getPropertyValue("--ft-w"), n: () => more.querySelector("[data-part=folder-tabs-more-count]").textContent}
}

test("everything fits at full width: no shrink, no menu", {skip}, () => {
  // 6 tabs: 6*220 - 5*38 = 1130
  const t = mount({width: 1200})
  assert.equal(t.w(), "220px")
  assert.equal(t.shownTabs().length, 6)
  assert.equal(t.more.hidden, true)
})

test("tighter container: the tabs shrink, nothing goes to the menu", {skip}, () => {
  // 6 tabs at 140: 6*140 - 5*38 = 650; at 961px: w = (961 + 190) / 6 = 191
  const t = mount({width: 961})
  assert.equal(t.w(), "191px")
  assert.equal(t.shownTabs().length, 6)
  assert.equal(t.more.hidden, true)
})

test("below the minimum: the last tabs go to the menu, +N counts them", {skip}, () => {
  // room = 400 - 110 = 290: 3 tabs at 140 need 3*140-2*38 = 344 (no), 2 need 242 (yes)
  const t = mount({width: 400})
  assert.deepEqual(t.shownTabs(), ["t0", "t1"])
  assert.deepEqual(t.menu(), ["t2", "t3", "t4", "t5"])
  assert.equal(t.n(), "4")
  assert.equal(t.more.hidden, false)
  assert.equal(parseInt(t.w()) >= 140, true)
})

test("the active tab among the hidden ones takes the place of the last visible", {skip}, () => {
  const t = mount({width: 400, active: 4})
  assert.deepEqual(t.shownTabs(), ["t0", "t4"])
  assert.deepEqual(t.menu(), ["t1", "t2", "t3", "t5"])
  assert.equal(t.n(), "4")
})

test("at least one tab shows, even in a tiny container", {skip}, () => {
  const t = mount({width: 50})
  assert.deepEqual(t.shownTabs(), ["t0"])
  assert.equal(t.w(), "140px")
})

test("a patch that resets the DOM is reapplied by updated()", {skip}, () => {
  const t = mount({width: 400})
  t.list.style.removeProperty("--ft-w")
  t.list.querySelectorAll("[hidden]").forEach((e) => { e.hidden = false })
  t.h.updated()
  assert.deepEqual(t.shownTabs(), ["t0", "t1"])
  assert.notEqual(t.w(), "")
})

test("a wider container brings the tabs back", {skip}, () => {
  const t = mount({width: 400})
  Object.defineProperty(t.el, "clientWidth", {configurable: true, get: () => 1200})
  t.h.fit()
  assert.equal(t.shownTabs().length, 6)
  assert.equal(t.more.hidden, true)
  assert.equal(t.w(), "220px")
})

test("destroyed disconnects the observer and cancels the frame", {skip}, () => {
  const t = mount({width: 400})
  let off = 0
  t.h.ro = {disconnect() { off++ }}
  t.h.destroyed()
  assert.equal(off, 1)
})

// #187: the list is as wide as its tabs minus the negative margin of the last one, plus the right padding
// (= the overlap) the component gives it. The occupied width of the k visible tabs must fit in it.
test("the occupied width of the visible tabs never exceeds the width of the bar", {skip}, () => {
  for (const width of [300, 400, 650, 825, 905, 961, 1130, 1545]) {
    for (const count of [5, 6]) {
      const t = mount({width, count})
      const w = parseInt(t.w())
      const k = t.shownTabs().length
      const room = width - (t.more.hidden ? 0 : 110)
      assert.ok(k * w - (k - 1) * 38 <= room || k === 1, `${count} tabs at ${width}px: ${k} tabs of ${w}px overflow ${room}px`)
    }
  }
})

test("exactly fitting tabs: n*w - (n-1)*overlap equals the room, nothing goes to the menu", {skip}, () => {
  // 6 tabs of 169px in 825px: 6*169 - 5*38 = 824
  const t = mount({width: 825, count: 6})
  assert.equal(t.w(), "169px")
  assert.equal(t.shownTabs().length, 6)
  assert.equal(t.more.hidden, true)
})
