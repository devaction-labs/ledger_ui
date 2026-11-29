// LedgerUI.Sidebar accordion: opening a group / parent closes its open siblings (saved, sticky), in jsdom.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/sidebar_accordion_test.mjs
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


// non-aurora: groups A, B, C (each with a body); in A two parents P, Q with hidden children; in B one parent R.
const html = (open = {}, popen = {}) => {
  const o = (m, k) => (m[k] === undefined ? true : m[k])
  const g = (k) => `<div id="h-${k}" data-lu-sb-group="${k}" aria-expanded="${o(open, k)}" aria-controls="b-${k}"></div>`
  const hid = (k) => (o(open, k) ? "" : " hidden")
  const par = (k) => `<a id="p-${k}" href="/${k}" data-lu-sb-parent="${k}" aria-expanded="${o(popen, k)}">${k}</a><a id="c-${k}" href="/${k}/1" data-lu-sb-child="${k}"${o(popen, k) ? "" : " hidden"}>${k}1</a>`
  return `<aside id="nav" data-lu-collapsed="false" data-lu-persist="true" data-lu-groups="true">
  ${g("A")}<div id="b-A"${hid("A")}>${par("P")}${par("Q")}</div>
  ${g("B")}<div id="b-B"${hid("B")}>${par("R")}${par("S")}</div>
  ${g("C")}<div id="b-C"${hid("C")}><a href="/c">C1</a></div>
</aside>`
}

// aurora: groups G1, G2 with parents (kids closed by data-closed)
const auroraHtml = (g2 = true) => `<aside id="nav" data-lu-format="aurora" data-lu-collapsed="false" data-lu-persist="true" data-lu-groups="true">
  <button id="h-G1" data-lu-sb-group="G1" aria-expanded="true" aria-controls="b-G1"></button>
  <div id="b-G1" data-lu-au-body>
    <button id="p-X" data-lu-sb-parent="X" data-lu-au-kids="k-X" data-lu-au-menu="m-X" aria-expanded="true" aria-controls="k-X"></button>
    <div id="k-X" data-lu-au-body><a href="/x1" data-lu-au-of="X">x1</a></div>
    <button id="p-Y" data-lu-sb-parent="Y" data-lu-au-kids="k-Y" data-lu-au-menu="m-Y" aria-expanded="false" aria-controls="k-Y"></button>
    <div id="k-Y" data-lu-au-body data-closed><a href="/y1" data-lu-au-of="Y">y1</a></div>
  </div>
  <button id="h-G2" data-lu-sb-group="G2" aria-expanded="${g2}" aria-controls="b-G2"></button>
  <div id="b-G2" data-lu-au-body${g2 ? "" : " data-closed"}><a href="/g2">g2</a></div>
  <div id="m-X" data-lu-au-menu-box></div><div id="m-Y" data-lu-au-menu-box></div>
</aside>`

let current = html
function mount({saved, open, popen, aurora} = {}) {
  for (const k of Object.keys(store)) delete store[k]
  if (saved) store["ledger-sidebar-groups:nav"] = JSON.stringify(saved)
  current = aurora ? () => auroraHtml() : () => html(open, popen)
  document.body.innerHTML = current()
  const el = document.getElementById("nav")
  const h = Object.assign(Object.create(Sidebar), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  return {el, h}
}

const $ = (id) => document.getElementById(id)
const gopen = (k) => $(`h-${k}`).getAttribute("aria-expanded") === "true" && !$(`b-${k}`).hasAttribute("hidden")
const popen = (k) => $(`p-${k}`).getAttribute("aria-expanded") === "true" && !$(`c-${k}`).hasAttribute("hidden")
const saved = () => JSON.parse(store["ledger-sidebar-groups:nav"] || "{}")
const patch = (ctx) => { document.body.innerHTML = current(); ctx.h.el = $("nav"); ctx.h.updated() }

test("groups: opening B closes the open A and C; nothing else opens", {skip}, () => {
  mount({open: {A: true, B: false, C: false}})
  $("h-C").click()
  assert.equal(gopen("C"), true)
  assert.equal(gopen("A"), false)
  $("h-B").click()
  assert.equal(gopen("B"), true)
  assert.equal(gopen("C"), false)
  assert.equal(gopen("A"), false)
})

test("groups: closing a group does not open another", {skip}, () => {
  mount({open: {A: true, B: false, C: false}})
  $("h-A").click()
  assert.equal(gopen("A"), false)
  assert.equal(gopen("B") || gopen("C"), false)
})

test("parents: opening one closes the open parent of any section, never the group (ancestor)", {skip}, () => {
  const ctx = mount({open: {A: true, B: false, C: false}, popen: {P: true, Q: false, R: true, S: false}})
  ctx.h.toggleGroup($("h-B"), true, true) // silent: both groups open
  assert.equal(popen("P"), true)
  $("p-Q").click()
  assert.equal(popen("Q"), true)
  assert.equal(popen("P"), false)
  assert.equal(popen("R"), false) // parent of another section: closes too (one per menu)
  assert.equal(gopen("A"), true) // the ancestor stays
  assert.equal(gopen("B"), true)
  $("p-S").click() // parent in another section
  assert.equal(popen("S"), true)
  assert.equal(popen("Q"), false)
})

test("parents in two different non-collapsible sections: one open in the whole menu", {skip}, () => {
  for (const k of Object.keys(store)) delete store[k]
  document.body.innerHTML = `<aside id="nav" data-lu-collapsed="false" data-lu-persist="true" data-lu-groups="true">
    <section><a id="p-P" data-lu-sb-parent="P" aria-expanded="true"></a><a id="c-P" data-lu-sb-child="P"></a></section>
    <section><a id="p-Q" data-lu-sb-parent="Q" aria-expanded="false"></a><a id="c-Q" data-lu-sb-child="Q" hidden></a></section></aside>`
  const h = Object.assign(Object.create(Sidebar), {el: $("nav"), pushEvent() {}, pushEventTo() {}})
  h.mounted()
  $("p-Q").click()
  assert.equal(popen("Q"), true)
  assert.equal(popen("P"), false)
  assert.equal(saved().P, false)
})

test("persistence: the closed siblings are saved as closed", {skip}, () => {
  mount({open: {A: true, B: false, C: false}})
  $("h-B").click()
  assert.deepEqual([saved().A, saved().B], [false, true])
  $("p-Q").click()
  assert.deepEqual([saved().P, saved().Q], [false, true])
})

test("restore: legacy saved state with two open siblings keeps one (the last chosen)", {skip}, () => {
  mount({saved: {B: true, A: true, C: false}, open: {A: false, B: false, C: false}})
  assert.equal(gopen("A"), true)
  assert.equal(gopen("B"), false)
  assert.equal(gopen("C"), false)
})

test("restore: with nothing saved and two open siblings, the first in the page stays", {skip}, () => {
  mount({saved: {X: true}})
  assert.equal(gopen("A"), true)
  assert.equal(gopen("B"), false)
  assert.equal(gopen("C"), false)
  assert.equal(popen("P"), true)
  assert.equal(popen("Q"), false)
})

test("patch: the server drawing the old state does not reopen the closed siblings", {skip}, () => {
  const ctx = mount({open: {A: true, B: false, C: false}, popen: {P: true, Q: false}})
  $("h-B").click()
  $("p-Q").click()
  patch(ctx) // server html again: all open
  assert.equal(gopen("B"), true)
  assert.equal(gopen("A"), false)
  assert.equal(popen("Q"), true)
  assert.equal(popen("P"), false)
})

test("aurora: opening a group or a parent closes the open sibling", {skip}, () => {
  mount({aurora: true})
  const kopen = (k) => !$(`k-${k}`).hasAttribute("data-closed")
  $("p-Y").click()
  assert.equal(kopen("Y"), true)
  assert.equal(kopen("X"), false)
  assert.equal($("p-X").getAttribute("aria-expanded"), "false")
  assert.equal(saved().X, false)
  $("h-G2").click() // G2 was closed at mount (two open siblings): opening it closes G1
  assert.equal($("h-G1").getAttribute("aria-expanded"), "false")
  assert.equal($("b-G1").hasAttribute("data-closed"), true)
  assert.equal($("b-G2").hasAttribute("data-closed"), false)
})

test("aurora collapsed (floating submenus): nothing is closed", {skip}, () => {
  const ctx = mount({aurora: true})
  ctx.h.setCollapsed(true)
  ctx.h.toggleGroup($("h-G2"), true)
  assert.equal($("h-G1").getAttribute("aria-expanded"), "true")
})
