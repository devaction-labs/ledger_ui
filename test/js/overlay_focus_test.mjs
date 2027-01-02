// overlay.js, a drawer: where the focus starts. Never on an action of the header (#385).
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/overlay_focus_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {readFileSync, writeFileSync, mkdtempSync} from "node:fs"
import {tmpdir} from "node:os"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : "jsdom not found (set JSDOM_PATH)"

let hook
let w
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "http://localhost/"})
  w = dom.window
  Object.assign(globalThis, {
    window: w, document: w.document, getComputedStyle: w.getComputedStyle.bind(w),
    MutationObserver: w.MutationObserver, MouseEvent: w.MouseEvent, CSS: {escape: (s) => s},
  })
  const dir = mkdtempSync(join(tmpdir(), "lu-overlay-"))
  writeFileSync(join(dir, "overlay.mjs"), readFileSync(join(here, "../../priv/static/ledger_ui/hooks/overlay.js"), "utf8").replace("../lib/keep.js", pathToFileURL(join(here, "../../priv/static/ledger_ui/lib/keep.js")).href).replace("../lib/motion.js", pathToFileURL(join(here, "../../priv/static/ledger_ui/lib/motion.js")).href).replace("../lib/text.js", pathToFileURL(join(here, "../../priv/static/ledger_ui/lib/text.js")).href))
  hook = (await import(pathToFileURL(join(dir, "overlay.mjs")))).default
}

// jsdom has no layout: every element counts as visible
if (JSDOM) Object.defineProperty(w.HTMLElement.prototype, "offsetParent", {get() { return this.parentElement }})

const HEADER =
  '<div data-part="drawer-header"><h3 id="d-title">Order</h3><button id="cancel">Cancel order</button>' +
  '<button id="x" data-part="drawer-close">x</button></div>'

function opened(body, {header = HEADER, ask} = {}) {
  document.body.innerHTML =
    `<div id="d" data-lu-overlay data-lu-kind="drawer" data-state="closed" ${ask ? `data-lu-initial-focus="${ask}"` : ""}>` +
    `<div id="panel" data-part="drawer" role="dialog" tabindex="-1">${header}${body}</div></div>`
  const el = document.getElementById("d")
  const h = Object.assign(Object.create(hook), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  el.classList.add("open")
  h.sync()
  const id = document.activeElement.id
  h.destroyed()
  return id
}

test("only buttons: the panel takes the focus, not the action of the header", {skip}, () => {
  assert.equal(opened('<div data-part="drawer-body"><button id="pay">Pay</button></div>'), "panel")
})

test("the first field, past the buttons and the hidden inputs", {skip}, () => {
  assert.equal(opened('<button id="b">B</button><input type="hidden" id="h"><input type="submit" id="s"><input id="name"><textarea id="t"></textarea>'), "name")
})

test("autofocus wins over the first field", {skip}, () => {
  assert.equal(opened('<input id="name"><input id="note" autofocus>'), "note")
})

test("initial_focus: title, close, panel and a selector", {skip}, () => {
  const body = '<input id="name"><textarea id="note" autofocus></textarea><button id="b">B</button>'
  assert.equal(opened(body, {ask: "title"}), "d-title")
  assert.equal(opened(body, {ask: "close"}), "x")
  assert.equal(opened(body, {ask: "panel"}), "panel")
  assert.equal(opened(body, {ask: "#b"}), "b")
})

test("initial_focus that is not there falls back to the safe default", {skip}, () => {
  assert.equal(opened('<button id="b">B</button>', {ask: "#gone"}), "panel")
})

test("a bare drawer (a menu) still starts on its first link", {skip}, () => {
  assert.equal(opened('<a id="home" href="#">Home</a><input id="q">', {header: ""}), "home")
})

test("a place that cannot take the focus (a disabled field): the panel has it", {skip}, () => {
  assert.equal(opened('<input id="note" disabled>', {ask: "#note"}), "panel")
})

test("an editable element is a field", {skip}, () => {
  assert.equal(opened('<button id="b">B</button><div id="rich" contenteditable="true" tabindex="0"></div>'), "rich")
})

test("a sheet with no header or footer (floating, flush) is as safe as the others", {skip}, () => {
  assert.equal(opened('<div data-part="drawer-body"><button id="pay">Pay</button></div>', {header: ""}), "panel")
})

// ---- a fixed area under the header (`<:subheader>`, tabs of a form, #392)

const SUBHEADER =
  '<div data-part="drawer-subheader"><div role="tablist"><button role="tab" id="tab-a" aria-selected="true">Data</button>' +
  '<button role="tab" id="tab-b">Address</button></div></div>'

test("a subheader with tabs: the focus goes to the first field of the body, not to a tab", {skip}, () => {
  assert.equal(opened('<div data-part="drawer-body"><input id="name"></div>', {header: HEADER + SUBHEADER}), "name")
})

test("a subheader with tabs and a body with no field: the panel has the focus, not a tab", {skip}, () => {
  assert.equal(opened('<div data-part="drawer-body"><button id="pay">Pay</button></div>', {header: HEADER + SUBHEADER}), "panel")
})

test("a sheet that has only the subheader around its body is still a sheet", {skip}, () => {
  assert.equal(opened('<div data-part="drawer-body"><button id="pay">Pay</button></div>', {header: SUBHEADER}), "panel")
})

test("autofocus in the body wins over the tabs", {skip}, () => {
  assert.equal(opened('<div data-part="drawer-body"><input id="n"><input id="note" autofocus></div>', {header: HEADER + SUBHEADER}), "note")
})

// ---- the entrance of an overlay that mounts open (`:if={@order} open`)

function mountedOpen({connected, kind = "drawer", portal = false}) {
  const html =
    `<div id="d" data-lu-overlay data-lu-kind="${kind}" data-lu-open="true" data-lu-on-open="opened" data-state="open">` +
    `<div id="panel" data-lu-side="right" role="dialog" tabindex="-1"><button id="b">B</button></div></div>`
  const view = `<div data-phx-main data-phx-session="s" class="${connected ? "phx-connected" : ""}">${portal ? "" : html}</div>`
  document.body.innerHTML = view + (portal ? html : "")
  const el = document.getElementById("d")
  const moves = []
  const pushed = []
  w.HTMLElement.prototype.animate = function (frames, opts) {
    moves.push([this.id, frames[0], opts])
    return {finished: new Promise(() => {}), cancel() {}, playState: "running"}
  }
  const h = Object.assign(Object.create(hook), {el, pushEvent: (e) => pushed.push(e), pushEventTo() {}})
  h.mounted()
  h.destroyed()
  delete w.HTMLElement.prototype.animate
  return {panel: moves.filter((m) => m[0] === "panel"), pushed}
}

test("open when the page loads: drawn in place", {skip}, () => {
  assert.equal(mountedOpen({connected: false}).panel.length, 0)
})

test("put open on a live page: it slides in, and on_open is still not sent", {skip}, () => {
  for (const portal of [false, true]) {
    const {panel, pushed} = mountedOpen({connected: true, portal})
    assert.equal(panel.length, 1)
    assert.equal(panel[0][1].translate, "calc(100% + 24px) 0")
    assert.equal(panel[0][2].duration, 420)
    assert.deepEqual(pushed, [])
  }
  assert.ok(mountedOpen({connected: true, kind: "modal"}).panel.length > 0, "a modal too")
})
