// LedgerUI.Sidebar: with an active group only that group (and parent) is open; restore on mount and a route
// change, in jsdom.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/sidebar_active_group_test.mjs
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
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

let Sidebar, w
const store = {}
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  w = dom.window
  w.matchMedia = () => ({matches: false, addEventListener() {}, removeEventListener() {}})
  Object.defineProperty(w, "localStorage", {value: {getItem: (k) => (k in store ? store[k] : null), setItem: (k, v) => { store[k] = String(v) }}})
  Object.assign(globalThis, {window: w, document: w.document, localStorage: w.localStorage, CSS: {escape: (s) => s}, CustomEvent: w.CustomEvent})
  Sidebar = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/sidebar.js")))).default
}

// `cur`: the id of the item with aria-current. A: group with a parent P (children hidden when closed); B, C: groups.
const html = (cur, open = {A: true, B: true, C: true}) => {
  const c = (id) => (cur === id ? ' aria-current="page"' : "")
  const g = (k) => `<div id="h-${k}" data-lu-sb-group="${k}" aria-expanded="${open[k]}" aria-controls="b-${k}"></div>`
  const hid = (k) => (open[k] ? "" : " hidden")
  return `<aside id="nav" data-lu-collapsed="false" data-lu-persist="true" data-lu-groups="true">
  ${g("A")}<div id="b-A"${hid("A")}>
    <a id="p" href="/p" data-lu-sb-parent="P" data-lu-sb-dest="1" aria-expanded="${open.A}"${c("p")}>P</a>
    <a id="p1" href="/p/1" data-lu-sb-child="P"${c("p1")}>P1</a>
    <a id="q" href="/q" data-lu-sb-parent="Q" aria-expanded="true">Q</a>
    <a id="q1" href="/q/1" data-lu-sb-child="Q"${c("q1")}>Q1</a>
  </div>
  ${g("B")}<div id="b-B"${hid("B")}><a id="b1" href="/b"${c("b1")}>B1</a></div>
  ${g("C")}<div id="b-C"${hid("C")}><a id="c1" href="/c"${c("c1")}>C1</a></div>
</aside>`
}

function mount(cur, {saved, open} = {}) {
  for (const k of Object.keys(store)) delete store[k]
  if (saved) store["ledger-sidebar-groups:nav"] = JSON.stringify(saved)
  document.body.innerHTML = html(cur, open)
  const el = document.getElementById("nav")
  const h = Object.assign(Object.create(Sidebar), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h}
}

const $ = (id) => document.getElementById(id)
const open = (k) => $(`h-${k}`).getAttribute("aria-expanded") === "true" && !$(`b-${k}`).hasAttribute("hidden")
const popen = (k) => document.querySelector(`[data-lu-sb-parent="${k}"]`).getAttribute("aria-expanded") === "true"
// the server patch: new markup, then `updated`
const patch = (ctx, cur, o) => { document.body.innerHTML = html(cur, o); ctx.h.el = $("nav"); ctx.h.updated() }

test("mount: a saved open state does not reopen a group that is not the active one", {skip}, () => {
  mount("b1", {saved: {A: true, B: true, C: true, P: true, Q: true}, open: {A: false, B: true, C: false}})
  assert.equal(open("B"), true)
  assert.equal(open("A"), false)
  assert.equal(open("C"), false)
})

test("mount: the active group is opened even if it was saved closed", {skip}, () => {
  mount("c1", {saved: {C: false}, open: {A: true, B: true, C: false}})
  assert.equal(open("C"), true)
  assert.equal(open("A"), false)
  assert.equal(open("B"), false)
})

test("mount: only the active parent stays open", {skip}, () => {
  mount("p1", {saved: {Q: true}})
  assert.equal(popen("P"), true)
  assert.equal(popen("Q"), false)
  assert.equal(document.querySelector('[data-lu-sb-child="Q"]').hasAttribute("hidden"), true)
  assert.equal(document.querySelector('[data-lu-sb-child="P"]').hasAttribute("hidden"), false)
})

test("mount: with no active group the saved state still restores (as before)", {skip}, () => {
  mount(null, {saved: {A: false, C: false}})
  assert.equal(open("A"), false)
  assert.equal(open("B"), true)
  assert.equal(open("C"), false)
})

test("route change: the new active group opens and the old one closes", {skip}, () => {
  const ctx = mount("b1")
  assert.equal(open("B"), true)
  $("h-C").click() // the person opens C by hand: allowed (B closes)
  assert.equal(open("C"), true)
  patch(ctx, "b1") // same route: the choice stands
  assert.equal(open("C"), true)
  patch(ctx, "a1x") // no item: nothing active, nothing forced
  patch(ctx, "c1", {A: false, B: true, C: false}) // the route moved to C; the server drew B open (old sticky)
  assert.equal(open("C"), true)
  assert.equal(open("B"), false)
  assert.equal(open("A"), false)
})

test("route change by aria-current only (active_link): same rule, no patch", {skip}, () => {
  const ctx = mount("b1")
  $("b1").removeAttribute("aria-current")
  $("c1").setAttribute("aria-current", "page")
  assert.equal(ctx.h.syncActive(), true)
  assert.equal(open("C"), true)
  assert.equal(open("B"), false)
  assert.equal(ctx.h.syncActive(), false)
})

test("clicking a header opens another group (closing the open one), and it is remembered", {skip}, () => {
  mount("b1")
  assert.equal(open("A"), false)
  $("h-A").click()
  assert.equal(open("A"), true)
  assert.equal(open("B"), false)
  assert.equal(JSON.parse(store["ledger-sidebar-groups:nav"]).A, true)
})
