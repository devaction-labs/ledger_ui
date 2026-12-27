// What opens on a click comes in (lib/enter_body.js), and a chevron turns only for a change (collapse.js, treeview.js).
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/open_motion_test.mjs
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

let collapse, tree
let still = false
let entered = []
if (JSDOM) {
  const w = new JSDOM("<!doctype html><html><body></body></html>", {url: "http://localhost/"}).window
  w.matchMedia = () => ({matches: still})
  Object.assign(globalThis, {window: w, document: w.document, MutationObserver: w.MutationObserver, CSS: {escape: (s) => s}})
  w.Element.prototype.animate = function () { entered.push(this.id) }
  collapse = (await import("../../priv/static/ledger_ui/hooks/collapse.js")).default
  tree = (await import("../../priv/static/ledger_ui/hooks/treeview.js")).default
}

function mount(hook, html) {
  still = false
  entered = []
  document.body.innerHTML = html
  const el = document.body.firstElementChild
  const h = Object.assign(Object.create(hook), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h, $: (id) => document.getElementById(id), click: (id) => document.getElementById(id).dispatchEvent(new window.MouseEvent("click", {bubbles: true}))}
}

const item = (open) => `<div id="i" data-part="accordion-item" data-lu-kind="item" data-lu-open="${open}" class="${open ? "on" : ""}">` +
  `<div id="hd" data-part="accordion-header"><span id="ch" data-part="accordion-chevron"></span></div><div id="bd" data-part="accordion-body"></div></div>`

test("accordion: drawn open without a turn or an entrance; a click animates both, closing only turns", {skip}, () => {
  const t = mount(collapse, item(true))
  assert.equal(t.$("ch").style.transform, "rotate(180deg)")
  assert.equal(t.$("ch").style.transition, "none")
  assert.deepEqual(entered, [])
  t.click("hd")
  assert.match(t.$("ch").style.transition, /^transform /)
  assert.deepEqual(entered, [], "closing has no entrance")
  t.click("hd")
  assert.deepEqual(entered, ["bd"])
  t.h.updated()
  assert.deepEqual(entered, ["bd"], "a patch does not play it again")
  t.h.destroyed()
})

test("accordion: nothing comes in with reduced motion", {skip}, () => {
  const t = mount(collapse, item(false))
  still = true
  t.click("hd")
  assert.equal(t.$("bd").style.display, "")
  assert.deepEqual(entered, [])
  still = false
  t.h.destroyed()
})

const branch = '<div id="tree"><div id="b" data-part="tree-item" role="treeitem" aria-expanded="false"><span data-part="tree-chevron"><svg id="ch" data-icon="chevron-right"></svg></span>B</div>' +
  '<div id="kids" data-part="tree-children" role="group" hidden></div></div>'

test("treeview: a click turns the chevron and the children come in; the server's own open icon is placed", {skip}, () => {
  const t = mount(tree, branch)
  assert.equal(t.$("ch").style.transition, "none")
  t.click("b")
  assert.equal(t.$("ch").style.transform, "rotate(90deg)")
  assert.match(t.$("ch").style.transition, /^transform /)
  assert.deepEqual(entered, ["kids"])
  // the server answers with the branch open: the down icon, no rotation, and no turn back from 90deg
  t.$("ch").dataset.icon = "chevron-down"
  t.$("ch").removeAttribute("style")
  t.h.updated()
  assert.equal(t.$("ch").style.transform, "")
  assert.equal(t.$("ch").style.transition, "none")
  assert.equal(t.$("kids").hidden, false)
  assert.deepEqual(entered, ["kids"])
  t.h.destroyed()
})
