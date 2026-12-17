// LedgerUI.ScrollBar: `data-scrolled` on the bar while its scroll container is past 0.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/scroll_bar_test.mjs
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
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, requestAnimationFrame: w.requestAnimationFrame.bind(w), cancelAnimationFrame: w.cancelAnimationFrame.bind(w)})
  Object.defineProperty(w, "scrollY", {configurable: true, writable: true, value: 0})
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/scroll_bar.js")))).default
}

const frame = () => new Promise((r) => w.requestAnimationFrame(() => w.requestAnimationFrame(r)))

function mount(html) {
  document.body.innerHTML = html
  const h = Object.assign(Object.create(hook), {el: document.getElementById("bar")})
  h.mounted()
  return h
}

test("marks data-scrolled when the scrolling ancestor is past 0 and takes it off at the top", {skip}, async () => {
  const h = mount(`<div id="box" style="overflow-y:auto"><div id="bar"></div></div>`)
  const bar = document.getElementById("bar"), box = document.getElementById("box")
  assert.equal(bar.hasAttribute("data-scrolled"), false)
  box.scrollTop = 40
  box.dispatchEvent(new w.Event("scroll"))
  await frame()
  assert.equal(bar.hasAttribute("data-scrolled"), true)
  box.scrollTop = 0
  box.dispatchEvent(new w.Event("scroll"))
  await frame()
  assert.equal(bar.hasAttribute("data-scrolled"), false)
  h.destroyed()
})

test("is marked on mount when the container is already scrolled", {skip}, () => {
  document.body.innerHTML = `<div id="box" style="overflow-y:scroll"><div id="bar"></div></div>`
  document.getElementById("box").scrollTop = 10
  const h = Object.assign(Object.create(hook), {el: document.getElementById("bar")})
  h.mounted()
  assert.equal(document.getElementById("bar").hasAttribute("data-scrolled"), true)
  h.destroyed()
})

test("data-lu-scroll names the container; without a scrolling ancestor it is the window", {skip}, async () => {
  const h = mount(`<div id="other" style="overflow-y:auto"></div><div><div id="bar" data-lu-scroll="#other"></div></div>`)
  const bar = document.getElementById("bar"), other = document.getElementById("other")
  other.scrollTop = 5
  other.dispatchEvent(new w.Event("scroll"))
  await frame()
  assert.equal(bar.hasAttribute("data-scrolled"), true)
  h.destroyed()

  const g = mount(`<div id="bar"></div>`)
  w.scrollY = 30
  w.dispatchEvent(new w.Event("scroll"))
  await frame()
  assert.equal(document.getElementById("bar").hasAttribute("data-scrolled"), true)
  g.destroyed()
  w.scrollY = 0
})

test("updated puts the mark back after a patch and destroyed stops listening", {skip}, async () => {
  const h = mount(`<div id="box" style="overflow-y:auto"><div id="bar"></div></div>`)
  const bar = document.getElementById("bar"), box = document.getElementById("box")
  box.scrollTop = 20
  box.dispatchEvent(new w.Event("scroll"))
  await frame()
  bar.removeAttribute("data-scrolled")
  h.updated()
  assert.equal(bar.hasAttribute("data-scrolled"), true)
  h.destroyed()
  box.scrollTop = 0
  box.dispatchEvent(new w.Event("scroll"))
  await frame()
  assert.equal(bar.hasAttribute("data-scrolled"), true)
})
