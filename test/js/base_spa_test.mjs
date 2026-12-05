// base.js, SPA behaviour: View Transitions (opt-in), `lu:revert` and the silent reconnection (`data-lu-offline`).
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/base_spa_test.mjs
// jsdom is a devDependency (npm install): the tests are skipped when it cannot be found, and fail when CI=true.
// The tests share the module state of base.js and run in order: the ones without `DOM.onDocumentPatch` come first.
import {test, mock} from "node:test"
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

let base, w, root
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  w = dom.window
  root = w.document.documentElement
  Object.assign(globalThis, {window: w, document: w.document, CustomEvent: w.CustomEvent, CSS: {escape: (s) => s}})
  base = await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/base.js")))
}

const fire = (name, detail) => w.dispatchEvent(new w.CustomEvent(name, {detail}))
const tick = () => new Promise((r) => setImmediate(r))

// document.startViewTransition: records the update callbacks; the test calls them like the browser would
let calls = []
let reduce = false
function vt(t, {api = true, optIn = true, reduced = false, throws = false} = {}) {
  calls = []
  reduce = reduced
  mock.timers.enable({apis: ["setTimeout"]})
  w.matchMedia = (q) => ({matches: reduce && q.includes("prefers-reduced-motion")})
  if (api) {
    document.startViewTransition = (cb) => {
      if (throws) throw new Error("InvalidStateError")
      calls.push(cb)
      return {ready: Promise.reject(new Error("skipped")), finished: Promise.resolve(), updateCallbackDone: Promise.resolve()}
    }
  } else delete document.startViewTransition
  root.toggleAttribute("data-lu-transitions", optIn)
  t.after(() => {
    fire("phx:page-loading-stop", {kind: "redirect"})
    mock.timers.tick(10000)
    mock.timers.reset()
    root.removeAttribute("data-lu-transitions")
    root.removeAttribute("data-lu-offline")
    delete document.startViewTransition
    delete w.liveSocket
    document.body.innerHTML = ""
  })
}

// ---- View Transitions, without dom: DOM (opens at page-loading-start, ends at page-loading-stop)

test("transitions: nothing without <html data-lu-transitions>", {skip}, (t) => {
  vt(t, {optIn: false})
  fire("phx:page-loading-start", {kind: "redirect"})
  fire("phx:page-loading-start", {kind: "patch"})
  assert.equal(calls.length, 0)
})

test("transitions: nothing with prefers-reduced-motion: reduce", {skip}, (t) => {
  vt(t, {reduced: true})
  fire("phx:page-loading-start", {kind: "redirect"})
  assert.equal(calls.length, 0)
})

test("transitions: nothing (and no error) in a browser with no View Transitions API", {skip}, (t) => {
  vt(t, {api: false})
  fire("phx:page-loading-start", {kind: "redirect"})
  fire("phx:page-loading-stop", {kind: "redirect"})
  assert.equal(calls.length, 0)
})

test("transitions: only redirect and patch open one", {skip}, (t) => {
  vt(t)
  for (const kind of ["initial", "element", "error", undefined]) fire("phx:page-loading-start", {kind})
  w.dispatchEvent(new w.Event("phx:page-loading-start"))
  assert.equal(calls.length, 0)
})

test("transitions: opens on redirect and the update ends on phx:page-loading-stop", {skip}, async (t) => {
  vt(t)
  fire("phx:page-loading-start", {kind: "redirect", to: "/a"})
  assert.equal(calls.length, 1)
  fire("phx:page-loading-start", {kind: "patch", to: "/b"})
  assert.equal(calls.length, 1, "one transition at a time")

  let done = false
  calls[0]().then(() => (done = true))
  await tick()
  assert.equal(done, false, "the browser waits for the swap")
  fire("phx:page-loading-stop", {kind: "redirect", to: "/a"})
  await tick()
  assert.equal(done, true)

  fire("phx:page-loading-start", {kind: "patch", to: "/b"})
  assert.equal(calls.length, 2, "the next navigation opens another")
})

test("transitions: the safety timeout ends an update whose navigation never stops", {skip}, async (t) => {
  vt(t)
  fire("phx:page-loading-start", {kind: "patch"})
  let done = false
  calls[0]().then(() => (done = true))
  mock.timers.tick(base.VT_TIMEOUT - 1)
  await tick()
  assert.equal(done, false)
  mock.timers.tick(1)
  await tick()
  assert.equal(done, true)
})

test("transitions: a socket error ends the open one", {skip}, async (t) => {
  vt(t)
  fire("phx:page-loading-start", {kind: "redirect"})
  let done = false
  calls[0]().then(() => (done = true))
  fire("phx:page-loading-start", {kind: "error"})
  await tick()
  assert.equal(done, true)
})

test("transitions: startViewTransition throwing leaves nothing open", {skip}, (t) => {
  vt(t, {throws: true})
  assert.doesNotThrow(() => fire("phx:page-loading-start", {kind: "redirect"}))
  document.startViewTransition = (cb) => (calls.push(cb), {})
  fire("phx:page-loading-start", {kind: "redirect"})
  assert.equal(calls.length, 1)
})

// ---- View Transitions, with dom: DOM (LiveView calls DOM.onDocumentPatch for every patch)

test("onDocumentPatch: a patch outside a navigation runs at once", {skip}, (t) => {
  vt(t)
  const ran = []
  base.DOM.onDocumentPatch(() => ran.push(1))
  assert.deepEqual(ran, [1])
  assert.equal(calls.length, 0)
})

test("onDocumentPatch: the patch of a navigation runs inside the transition, the others keep their order", {skip}, (t) => {
  vt(t)
  const ran = []
  fire("phx:page-loading-start", {kind: "redirect"})
  assert.equal(calls.length, 0, "the page is not held while the server works")
  base.DOM.onDocumentPatch(() => ran.push("nav"))
  assert.equal(calls.length, 1)
  assert.deepEqual(ran, [], "LiveView patches when the browser calls back")
  base.DOM.onDocumentPatch(() => ran.push("second"))
  assert.deepEqual(ran, [])
  calls[0]()
  assert.deepEqual(ran, ["nav", "second"])
  calls[0]()
  assert.deepEqual(ran, ["nav", "second"], "never twice")
  base.DOM.onDocumentPatch(() => ran.push("later"))
  assert.deepEqual(ran, ["nav", "second", "later"])
  assert.equal(calls.length, 1, "one transition per navigation")
})

test("onDocumentPatch: no transition after the navigation stopped, with reduced motion or without the opt-in", {skip}, (t) => {
  vt(t)
  const ran = []
  fire("phx:page-loading-start", {kind: "patch"})
  fire("phx:page-loading-stop", {kind: "patch"})
  base.DOM.onDocumentPatch(() => ran.push(1))

  fire("phx:page-loading-start", {kind: "patch"})
  reduce = true
  base.DOM.onDocumentPatch(() => ran.push(2))
  reduce = false
  fire("phx:page-loading-stop", {kind: "patch"})

  root.removeAttribute("data-lu-transitions")
  fire("phx:page-loading-start", {kind: "patch"})
  base.DOM.onDocumentPatch(() => ran.push(3))
  assert.deepEqual(ran, [1, 2, 3])
  assert.equal(calls.length, 0)
})

test("onDocumentPatch: the patch still runs when the browser throws or never calls back", {skip}, (t) => {
  vt(t, {throws: true})
  const ran = []
  fire("phx:page-loading-start", {kind: "redirect"})
  base.DOM.onDocumentPatch(() => ran.push("thrown"))
  assert.deepEqual(ran, ["thrown"])
  fire("phx:page-loading-stop", {kind: "redirect"})

  document.startViewTransition = (cb) => (calls.push(cb), {})
  fire("phx:page-loading-start", {kind: "redirect"})
  base.DOM.onDocumentPatch(() => ran.push("late"))
  assert.deepEqual(ran, ["thrown"])
  mock.timers.tick(500)
  assert.deepEqual(ran, ["thrown", "late"])
  calls[0]()
  assert.deepEqual(ran, ["thrown", "late"])
})

// ---- silent reconnection

test("offline: nothing for 3s, then data-lu-offline=re; back: on for 1.5s, then gone", {skip}, (t) => {
  vt(t, {optIn: false})
  fire("phx:page-loading-start", {kind: "error"})
  mock.timers.tick(base.OFFLINE_GRACE - 1)
  assert.equal(root.hasAttribute("data-lu-offline"), false)
  mock.timers.tick(1)
  assert.equal(root.getAttribute("data-lu-offline"), "re")

  fire("phx:page-loading-start", {kind: "error"}) // every failed rejoin says it again
  mock.timers.tick(base.OFFLINE_GRACE)
  assert.equal(root.getAttribute("data-lu-offline"), "re")

  fire("phx:page-loading-stop", {kind: "initial"})
  assert.equal(root.getAttribute("data-lu-offline"), "on")
  mock.timers.tick(base.ONLINE_HOLD - 1)
  assert.equal(root.getAttribute("data-lu-offline"), "on")
  mock.timers.tick(1)
  assert.equal(root.hasAttribute("data-lu-offline"), false)
})

test("offline: back within the grace, nothing ever shows", {skip}, (t) => {
  vt(t, {optIn: false})
  const seen = []
  const mo = new w.MutationObserver((l) => seen.push(...l))
  mo.observe(root, {attributes: true})
  fire("phx:page-loading-start", {kind: "error"})
  mock.timers.tick(base.OFFLINE_GRACE - 1)
  fire("phx:page-loading-stop", {kind: "initial"})
  mock.timers.tick(10000)
  seen.push(...mo.takeRecords())
  mo.disconnect()
  assert.equal(seen.length, 0)
})

test("offline: phx:disconnected and phx:connected (the banner's bindings) do the same", {skip}, (t) => {
  vt(t, {optIn: false})
  fire("phx:connected") // every join runs phx-connected: nothing to confirm
  assert.equal(root.hasAttribute("data-lu-offline"), false)
  fire("phx:disconnected")
  fire("phx:disconnected")
  mock.timers.tick(base.OFFLINE_GRACE)
  assert.equal(root.getAttribute("data-lu-offline"), "re")
  fire("phx:connected")
  assert.equal(root.getAttribute("data-lu-offline"), "on")
  fire("phx:connected")
  mock.timers.tick(base.ONLINE_HOLD)
  assert.equal(root.hasAttribute("data-lu-offline"), false)
})

test("offline: dropping again while \"connected\" shows starts a new grace", {skip}, (t) => {
  vt(t, {optIn: false})
  fire("phx:disconnected")
  mock.timers.tick(base.OFFLINE_GRACE)
  fire("phx:connected")
  fire("phx:disconnected")
  mock.timers.tick(base.ONLINE_HOLD)
  assert.equal(root.hasAttribute("data-lu-offline"), false, "the confirmation ended")
  mock.timers.tick(base.OFFLINE_GRACE - base.ONLINE_HOLD)
  assert.equal(root.getAttribute("data-lu-offline"), "re")
})

// ---- lu:revert

function listen(t) {
  const seen = []
  const l = (e) => seen.push([e.target === w ? "window" : e.target.id, e.detail])
  w.addEventListener("lu:revert", l)
  t.after(() => w.removeEventListener("lu:revert", l))
  return seen
}

test("lu:revert: push_event(\"lu:revert\", %{id}) dispatches it on the element and runs data-lu-revert", {skip}, (t) => {
  vt(t, {optIn: false})
  document.body.innerHTML = `<button id="pin-7" data-lu-revert='[["toggle_attr",{"attr":["data-pinned","true","false"]}]]'>pin</button>`
  const exec = []
  w.liveSocket = {execJS: (el, js) => exec.push([el.id, js])}
  const seen = listen(t)
  fire("phx:lu:revert", {id: "pin-7"})
  assert.deepEqual(seen, [["pin-7", {id: "pin-7"}]])
  assert.deepEqual(exec, [["pin-7", '[["toggle_attr",{"attr":["data-pinned","true","false"]}]]']])
})

test("lu:revert: preventDefault keeps data-lu-revert from running; no data-lu-revert, only the event", {skip}, (t) => {
  vt(t, {optIn: false})
  document.body.innerHTML = `<button id="a" data-lu-revert="[]">a</button><button id="b">b</button>`
  const exec = []
  w.liveSocket = {execJS: (el, js) => exec.push([el.id, js])}
  const stop = (e) => e.preventDefault()
  document.getElementById("a").addEventListener("lu:revert", stop)
  assert.equal(base.revert("a"), false)
  assert.equal(base.revert(document.getElementById("b"), {why: "x"}), true)
  assert.deepEqual(exec, [])
})

test("lu:revert: no id is for everyone (window); an id that is not on the page is nothing", {skip}, (t) => {
  vt(t, {optIn: false})
  const seen = listen(t)
  fire("phx:lu:revert", {})
  fire("phx:lu:revert", {id: "gone"})
  assert.deepEqual(seen, [["window", {}]])
})

test("lu:revert: a socket error and phx:error dispatch the global one with reason error", {skip}, (t) => {
  vt(t, {optIn: false})
  const seen = listen(t)
  fire("phx:page-loading-start", {kind: "error"})
  fire("phx:error", {})
  assert.deepEqual(seen, [["window", {reason: "error"}], ["window", {reason: "error"}]])
})
