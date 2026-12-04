// LedgerUI.ScrollMemory: the scroll of a page per route (sessionStorage by location.pathname), driven by the
// events LiveView 1.2 dispatches on a navigation. The sequences below are the ones of
// deps/phoenix_live_view (historyRedirect, pushHistoryPatch, replaceMain, the popstate handler).
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/scroll_memory_test.mjs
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

const ORIGIN = "https://example.test"
let hook, w
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: ORIGIN + "/"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document})
  // jsdom has no layout: the scroll of the window is a number we own
  Object.defineProperty(w, "scrollY", {configurable: true, writable: true, value: 0})
  w.scrollTo = (_x, y) => { w.scrollY = y }
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/scroll_memory.js")))).default
}

const PAGE = `<main id="m" data-part="shell-main"><div id="p" data-part="shell-panel"></div></main>`
const fire = (name, detail) => w.dispatchEvent(new w.CustomEvent(name, {detail}))
const start = (kind, to) => fire("phx:page-loading-start", {kind, to: ORIGIN + to})
const stop = (kind, to) => fire("phx:page-loading-stop", {kind, to: ORIGIN + to})
const navigate = (patch, pop = false) => fire("phx:navigate", {patch, pop, href: w.location.href})
const go = (path) => w.history.pushState({}, "", path)
const saved = (path) => w.sessionStorage.getItem("lu-scroll:" + path)
const panel = () => document.getElementById("p")
const scroll = (win, top) => { w.scrollY = win; panel().scrollTop = top }
// two frames: every callback asked for so far has run
const frame = () => new Promise((r) => w.requestAnimationFrame(() => w.requestAnimationFrame(r)))

// a fresh page (the body is replaced, as `replaceMain` does) with a mounted hook; `stop` not sent yet
function mount(html = PAGE) {
  document.body.innerHTML = html
  const h = Object.assign(Object.create(hook), {el: document.getElementById("m")})
  h.mounted()
  return h
}

// the first load of `path`: mount and the stop of the initial join
function load(path) {
  go(path)
  w.scrollY = 0
  const h = mount()
  stop("initial", path)
  return h
}

// a click on <.link navigate>: LiveView 1.2 order
function redirect(h, to) {
  start("redirect", to)
  h.destroyed() // the old view is destroyed before the new one joins
  go(to)
  // the pushState of a redirect scrolls the window to the top, in the next animation frame
  w.requestAnimationFrame(() => { w.scrollY = 0 })
  navigate(false)
  stop("redirect", to) // before the new view is patched in: no hook hears it
  const next = mount()
  stop("initial", to)
  return next
}

function reset() {
  w.sessionStorage.clear()
  document.body.innerHTML = ""
  w.scrollY = 0
}

test("nothing is saved or restored before LiveView says the page is the current one", {skip}, () => {
  reset()
  go("/a")
  const h = mount()
  scroll(300, 40)
  start("redirect", "/b")
  assert.equal(saved("/a"), null)
  h.destroyed()
  assert.equal(saved("/a"), null)
})

test("redirect: the page left is saved by its pathname and the new one starts where LiveView put it", {skip}, async () => {
  reset()
  let h = load("/a")
  scroll(300, 40)
  h = redirect(h, "/b")
  assert.equal(saved("/a"), "300,40")
  await frame()
  assert.equal(w.scrollY, 0)
  assert.equal(panel().scrollTop, 0)
  assert.equal(saved("/b"), null)
  h.destroyed()
})

test("redirect back to a route: the window and the panel go back to where they were", {skip}, async () => {
  reset()
  let h = load("/a")
  scroll(300, 40)
  h = redirect(h, "/b")
  await frame()
  scroll(120, 0)
  h = redirect(h, "/a")
  assert.equal(saved("/b"), "120,0")
  assert.equal(w.scrollY, 300)
  assert.equal(panel().scrollTop, 40)
  // LiveView's scroll to the top comes in the next frame: ours comes after it, in the same frame
  await frame()
  assert.equal(w.scrollY, 300)
  h.destroyed()
})

test("the frame asked for is cancelled when the page goes away, and does nothing once the route changed", {skip}, async () => {
  reset()
  let h = load("/a")
  scroll(300, 0)
  h = redirect(h, "/b")
  await frame()
  h = redirect(h, "/a") // restores 300 now and asks for a frame
  h.destroyed() // gone before the frame
  await frame()
  assert.equal(w.scrollY, 0) // only LiveView's scroll to the top ran

  h = mount()
  stop("initial", "/a")
  go("/a/9")
  navigate(true) // the route changed under the element before the frame: /a/9 has nothing saved
  w.scrollY = 5
  await frame()
  assert.equal(w.scrollY, 5)
  h.destroyed()
})

test("an anchor in the URL decides the scroll of the window; the panel is still restored", {skip}, async () => {
  reset()
  let h = load("/a")
  scroll(300, 40)
  h.destroyed()
  go("/a#section")
  w.scrollY = 0
  h = mount()
  stop("initial", "/a#section")
  await frame()
  assert.equal(w.scrollY, 0)
  assert.equal(panel().scrollTop, 40)
  h.destroyed()
  go("/a")
})

test("the stop of the join that arrives while the URL is still the old one restores nothing", {skip}, () => {
  reset()
  let h = load("/a")
  scroll(300, 40)
  h.destroyed()
  // a view joined for /b, the URL has not changed yet
  h = mount()
  stop("initial", "/b")
  assert.equal(panel().scrollTop, 0)
  assert.equal(w.scrollY, 300)
  h.destroyed()
})

test("patch by link: saved on start, restored on the navigate and again after the patch (updated)", {skip}, () => {
  reset()
  const h = load("/a")
  scroll(0, 33)
  start("patch", "/a/1")
  assert.equal(saved("/a"), "0,33")
  go("/a/1")
  navigate(true)
  stop("patch", "/a/1")
  assert.equal(panel().scrollTop, 33) // /a/1 has nothing saved: left where it is

  scroll(0, 75)
  start("patch", "/a")
  assert.equal(saved("/a/1"), "0,75")
  go("/a")
  navigate(true)
  assert.equal(panel().scrollTop, 33)
  stop("patch", "/a")
  // the content arrives shorter and the browser clamps: `updated` gives the position back, once
  panel().scrollTop = 0
  h.updated()
  assert.equal(panel().scrollTop, 33)
  panel().scrollTop = 10
  h.updated()
  assert.equal(panel().scrollTop, 10)
  h.destroyed()
})

test("push_patch from the server and back/forward of a patch: only phx:navigate, and it is enough", {skip}, () => {
  reset()
  const h = load("/list")
  scroll(0, 90)
  go("/list/7") // LiveView pushes the state, then dispatches navigate
  navigate(true)
  assert.equal(saved("/list"), "0,90")
  scroll(0, 5)
  // back: the URL is already the old one when the event comes
  w.history.replaceState({}, "", "/list")
  navigate(true, true)
  assert.equal(saved("/list/7"), "0,5")
  assert.equal(panel().scrollTop, 90)
  h.destroyed()
})

test("back to another LiveView: saved on the navigate (the URL already changed), restored by the new mount", {skip}, async () => {
  reset()
  let h = load("/a")
  scroll(210, 12)
  h = redirect(h, "/b")
  await frame()
  scroll(50, 60)
  // popstate: location is /a before anything else; no page-loading events of kind redirect
  w.history.replaceState({}, "", "/a")
  navigate(false, true)
  assert.equal(saved("/b"), "50,60")
  h.destroyed()
  assert.equal(saved("/b"), "50,60") // the instance left its route: `destroyed` does not write over it
  w.scrollY = 0
  h = mount()
  stop("initial", "/a")
  assert.equal(w.scrollY, 210)
  assert.equal(panel().scrollTop, 12)
  h.destroyed()
})

test("a reload restores (pagehide saves), and a route back at the top forgets its key", {skip}, () => {
  reset()
  let h = load("/a")
  scroll(0, 64)
  w.dispatchEvent(new w.Event("pagehide"))
  assert.equal(saved("/a"), "0,64")
  h.destroyed()
  h = load("/a")
  assert.equal(panel().scrollTop, 64)
  scroll(0, 0)
  w.dispatchEvent(new w.Event("pagehide"))
  assert.equal(saved("/a"), null)
  h.destroyed()
})

test("the loading of an element (phx-page-loading) and a failed join are not navigations", {skip}, () => {
  reset()
  const h = load("/a")
  scroll(0, 20)
  fire("phx:page-loading-start", {kind: "element"})
  fire("phx:page-loading-stop", {kind: "element"})
  fire("phx:page-loading-stop", {kind: "error", to: ORIGIN + "/a"})
  assert.equal(saved("/a"), null)
  assert.equal(panel().scrollTop, 20)
  h.destroyed()
  assert.equal(saved("/a"), "0,20")
})

test("data-lu-scroll picks what scrolls; without a panel it is the element itself", {skip}, () => {
  reset()
  go("/c")
  let h = mount(`<main id="m" data-lu-scroll="#list"><div id="p" data-part="shell-panel"></div><div id="list"></div></main>`)
  stop("initial", "/c")
  document.getElementById("list").scrollTop = 44
  panel().scrollTop = 9
  h.destroyed()
  assert.equal(saved("/c"), "0,44")

  h = mount(`<main id="m"></main>`)
  stop("initial", "/c")
  assert.equal(document.getElementById("m").scrollTop, 44)
  h.destroyed()
})

test("blocked or broken storage does not throw", {skip}, () => {
  reset()
  const h = load("/a")
  scroll(0, 20)
  const real = Object.getOwnPropertyDescriptor(w, "sessionStorage")
  Object.defineProperty(w, "sessionStorage", {configurable: true, get() { throw new Error("blocked") }})
  try {
    assert.doesNotThrow(() => { start("redirect", "/b"); stop("initial", "/a"); h.destroyed() })
  } finally {
    if (real) Object.defineProperty(w, "sessionStorage", real)
    else delete w.sessionStorage
  }
})

test("destroyed removes every listener of the window", {skip}, () => {
  reset()
  const added = [], removed = []
  const add = w.addEventListener, rm = w.removeEventListener
  w.addEventListener = function (t, f, o) { added.push([t, f]); return add.call(this, t, f, o) }
  w.removeEventListener = function (t, f, o) { removed.push([t, f]); return rm.call(this, t, f, o) }
  try {
    const h = load("/a")
    h.destroyed()
  } finally {
    w.addEventListener = add
    w.removeEventListener = rm
  }
  assert.equal(added.length, 4)
  for (const [t, f] of added) assert.ok(removed.some(([rt, rf]) => rt === t && rf === f), t)
})
