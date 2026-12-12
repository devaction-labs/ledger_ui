// LedgerUI.Sidebar, the cost of a patch: `updated` with nothing changed asks the menu nothing, asks the document
// one thing (the toggles outside the menu, which a patch may add anywhere) and does not work out the active group
// again; a real change (route, structure, a toggle replaced) is applied; what a patch erased is put back.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/sidebar_patch_cost_test.mjs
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

let Sidebar, w, dom
const store = {}
if (JSDOM) {
  dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  w = dom.window
  w.matchMedia = () => ({matches: false, addEventListener() {}, removeEventListener() {}})
  Object.defineProperty(w, "localStorage", {value: {getItem: (k) => (k in store ? store[k] : null), setItem: (k, v) => { store[k] = String(v) }}})
  Object.assign(globalThis, {window: w, document: w.document, localStorage: w.localStorage, CSS: {escape: (s) => s}, CustomEvent: w.CustomEvent})
  Sidebar = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/sidebar.js")))).default
}

// Two groups (A with a parent P and its children, B), a parent Q outside the groups, plain items, a toggle inside
// the menu and one outside it.
const html = (attrs = "") => `
<header id="top"><button id="rt" data-rail-toggle="nav" aria-pressed="false"></button></header>
<aside id="nav" data-lu-collapsed="false" data-lu-persist="true" data-lu-groups="true" ${attrs}>
  <button id="tog" data-lu-sb-toggle aria-pressed="false"></button>
  <a id="home" href="/" data-lu-sb-item>Home</a>
  <div id="h-A" data-lu-sb-group="A" aria-expanded="true" aria-controls="b-A"></div>
  <div id="b-A">
    <a id="p" href="/p" data-lu-sb-parent="P" data-lu-sb-dest="1" data-lu-sb-item aria-expanded="true">P</a>
    <a id="p1" href="/p/1" data-lu-sb-child="P" data-lu-sb-item>P1</a>
    <a id="p2" href="/p/2" data-lu-sb-child="P" data-lu-sb-item>P2</a>
  </div>
  <div id="h-B" data-lu-sb-group="B" aria-expanded="true" aria-controls="b-B"></div>
  <div id="b-B"><a id="b1" href="/b" data-lu-sb-item>B1</a></div>
  <a id="q" data-lu-sb-parent="Q" aria-expanded="true">Q</a>
  <a id="q1" href="/q/1" data-lu-sb-child="Q" data-lu-sb-item>Q1</a>
</aside>`

const $ = (id) => document.getElementById(id)
const tick = () => Promise.resolve()
let live = null

function mount({attrs, saved, rail, current} = {}) {
  if (live) live.destroyed()
  for (const k of Object.keys(store)) delete store[k]
  if (saved) store["ledger-sidebar-groups:nav"] = JSON.stringify(saved)
  if (rail) store["ledger-rail"] = rail
  document.body.innerHTML = html(attrs)
  if (current) $(current).setAttribute("aria-current", "page")
  const el = $("nav")
  const h = Object.assign(Object.create(Sidebar), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  live = h
  return {el, h}
}

// counts what `fn` asks the DOM and the hook
function cost(h, fn) {
  const n = {doc: 0, menu: 0, active: 0}
  const docAll = document.querySelectorAll
  const elAll = h.el.querySelectorAll
  const elOne = h.el.querySelector
  const active = h.activeState
  document.querySelectorAll = function (...a) { n.doc++; return docAll.apply(this, a) }
  h.el.querySelectorAll = function (...a) { n.menu++; return elAll.apply(this, a) }
  h.el.querySelector = function (...a) { n.menu++; return elOne.apply(this, a) }
  h.activeState = function (...a) { n.active++; return active.apply(this, a) }
  try { fn() } finally {
    delete document.querySelectorAll
    delete h.el.querySelectorAll
    delete h.el.querySelector
    delete h.activeState
  }
  return n
}

const open = (k) => $(`h-${k}`).getAttribute("aria-expanded") === "true" && !$(`b-${k}`).hasAttribute("hidden")

test("updated with nothing changed: no query of the menu, one of the document (the outside toggles), and the active group is not worked out again", {skip}, () => {
  const {h} = mount({current: "b1"})
  h.updated() // the first one after the mount settles what the mount itself changed (the burger)
  const n = cost(h, () => { for (let i = 0; i < 5; i++) h.updated() })
  assert.deepEqual(n, {doc: 5, menu: 0, active: 0})
  assert.equal(open("B"), true)
  assert.equal(open("A"), false)
})

test("updated with nothing changed, collapsed and with saved groups: the same, and the state stands", {skip}, () => {
  const {h} = mount({rail: "1", saved: {A: false, B: true, Q: false}})
  h.updated()
  const n = cost(h, () => { for (let i = 0; i < 5; i++) h.updated() })
  assert.deepEqual(n, {doc: 5, menu: 0, active: 0})
  assert.equal($("nav").hasAttribute("data-collapsed"), true)
  assert.equal($("rt").getAttribute("aria-pressed"), "true")
  assert.equal($("home").getAttribute("title"), "Home")
  assert.equal(open("A"), false)
  assert.equal(open("B"), true)
  assert.equal($("q1").hasAttribute("hidden"), true)
})

test("a patch that erased what the hook wrote: put back, from the kept lists (no query of the menu)", {skip}, () => {
  const {h, el} = mount({rail: "1", saved: {A: false, B: true, Q: false}})
  h.updated()
  // the server's markup again: no data-collapsed, aria-pressed="false", no titles, everything open
  const wipe = () => {
    el.removeAttribute("data-collapsed")
    $("rt").setAttribute("aria-pressed", "false")
    $("tog").setAttribute("aria-pressed", "false")
    for (const a of el.querySelectorAll("[data-lu-sb-item]")) { a.removeAttribute("title"); a.removeAttribute("data-lu-sb-t") }
    $("h-A").setAttribute("aria-expanded", "true")
    $("b-A").removeAttribute("hidden")
    $("q").setAttribute("aria-expanded", "true")
    $("q1").removeAttribute("hidden")
  }
  wipe()
  const n = cost(h, () => h.updated())
  assert.deepEqual(n, {doc: 1, menu: 0, active: 0})
  assert.equal(el.hasAttribute("data-collapsed"), true)
  assert.equal($("rt").getAttribute("aria-pressed"), "true")
  assert.equal($("tog").getAttribute("aria-pressed"), "true")
  assert.equal($("home").getAttribute("title"), "Home")
  assert.equal($("p1").getAttribute("title"), "P1")
  assert.equal($("b1").hasAttribute("data-lu-sb-t"), true)
  assert.equal(open("A"), false)
  assert.equal(open("B"), true)
  assert.equal($("q").getAttribute("aria-expanded"), "false")
  assert.equal($("q1").hasAttribute("hidden"), true)
  // only one of the children came back open: the parent is put back as a whole
  $("q1").removeAttribute("hidden")
  h.updated()
  assert.equal($("q1").hasAttribute("hidden"), true)
})

test("the route changed in a patch (aria-current moved): worked out once, the new group opens and the old one closes", {skip}, () => {
  const {h} = mount({current: "b1"})
  h.updated()
  $("b1").removeAttribute("aria-current")
  $("p2").setAttribute("aria-current", "page")
  const n = cost(h, () => h.updated())
  assert.equal(n.active, 1)
  assert.equal(n.doc, 1)
  assert.equal(open("A"), true)
  assert.equal(open("B"), false)
  assert.equal($("p").getAttribute("aria-expanded"), "true")
  assert.equal($("q").getAttribute("aria-expanded"), "false")
  assert.equal($("q1").hasAttribute("hidden"), true)
  assert.deepEqual(cost(h, () => h.updated()), {doc: 1, menu: 0, active: 0})
})

test("aria-current moved with no patch (active_link): the observer applies it", {skip}, async () => {
  mount({current: "b1"})
  $("b1").removeAttribute("aria-current")
  $("p1").setAttribute("aria-current", "page")
  await tick()
  assert.equal(open("A"), true)
  assert.equal(open("B"), false)
})

test("aria-current moved and a click read the menu in the same turn: the active group is still applied", {skip}, async () => {
  const {h} = mount({current: "b1"})
  $("b1").removeAttribute("aria-current")
  $("p1").setAttribute("aria-current", "page")
  $("tog").click() // collapses: `apply` reads what the observer had for its callback
  assert.equal(h.collapsed, true)
  await tick()
  assert.equal(open("A"), true)
  assert.equal(open("B"), false)
})

test("the structure changed: new items, children and groups are found by the next updated", {skip}, () => {
  const {h, el} = mount({rail: "1"})
  h.updated()
  // a new child of Q, a new group C with the active item, a new toggle inside the menu
  $("q1").insertAdjacentHTML("afterend", '<a id="q2" href="/q/2" data-lu-sb-child="Q" data-lu-sb-item>Q2</a>')
  el.insertAdjacentHTML("beforeend", '<div id="h-C" data-lu-sb-group="C" aria-expanded="false" aria-controls="b-C"></div><div id="b-C" hidden><a id="c1" href="/c" data-lu-sb-item aria-current="page">C1</a></div><button id="tog2" data-lu-sb-toggle></button>')
  const n = cost(h, () => h.updated())
  assert.equal(n.active, 1)
  assert.equal(n.doc, 1) // the toggles outside the menu, as in every patch
  assert.equal($("q2").getAttribute("title"), "Q2")
  assert.equal($("c1").getAttribute("title"), "C1")
  assert.equal($("tog2").getAttribute("aria-pressed"), "true")
  assert.equal(open("C"), true)
  assert.equal(open("A"), false)
  assert.equal(open("B"), false)
  // the new child follows its parent (the children are found by key)
  $("q").click()
  const shown = !$("q1").hasAttribute("hidden")
  assert.equal(!$("q2").hasAttribute("hidden"), shown)
  $("q").click()
  assert.equal(!$("q2").hasAttribute("hidden"), !shown)
  assert.deepEqual(cost(h, () => h.updated()), {doc: 1, menu: 0, active: 0})
})

test("a key rewritten in place (same elements): the children are indexed again", {skip}, () => {
  const {h} = mount()
  h.updated()
  $("q1").setAttribute("data-lu-sb-child", "P") // morphdom reuses the element for another row
  h.updated()
  h.toggleParent($("p"), false)
  assert.equal($("q1").hasAttribute("hidden"), true)
  assert.equal($("p1").hasAttribute("hidden"), true)
  h.toggleParent($("q"), false)
  h.toggleParent($("p"), true)
  assert.equal($("q1").hasAttribute("hidden"), false)
})

test("the burger a patch took away is put back, and that alone rebuilds nothing", {skip}, () => {
  const {h, el} = mount({rail: "1", current: "b1"})
  h.updated()
  for (let i = 0; i < 3; i++) {
    el.querySelector("[data-lu-sb-burger]").remove() // what morphdom does to a node the server never rendered
    const n = cost(h, () => h.updated())
    assert.deepEqual(n, {doc: 1, menu: 1, active: 0}) // the one query of the menu: is there a burger in the markup?
    assert.equal(el.querySelectorAll("[data-lu-sb-burger]").length, 1)
    assert.equal(el.firstChild, el.querySelector("[data-lu-sb-burger]"))
  }
})

test("an item removed by a patch: the lists drop it", {skip}, () => {
  const {h, el} = mount({rail: "1"})
  h.updated()
  $("b1").remove()
  const n = cost(h, () => h.updated())
  assert.equal(n.active, 1)
  assert.equal(h.idx.items.some((a) => !a.isConnected), false)
  assert.equal(h.idx.items.length, el.querySelectorAll("[data-lu-sb-item]").length)
  assert.deepEqual(cost(h, () => h.updated()), {doc: 1, menu: 0, active: 0})
})

test("the toggle outside the menu was replaced (navigation): the new one is marked", {skip}, () => {
  const {h} = mount({rail: "1"})
  h.updated()
  $("top").innerHTML = '<button id="rt2" data-rail-toggle="nav" aria-pressed="false"></button>'
  const n = cost(h, () => h.updated())
  assert.equal(n.doc, 1)
  assert.equal($("rt2").getAttribute("aria-pressed"), "true")
  assert.equal(cost(h, () => h.updated()).doc, 1)
})

test("a patch added a toggle outside the menu, nothing else changed: it gets the state of the menu in that patch, with one query", {skip}, () => {
  const {h, el} = mount({rail: "1"})
  h.updated()
  // same structure, same address, same `collapsed`; the first toggle is still in the page
  $("top").insertAdjacentHTML("beforeend", '<button id="rt6" data-rail-toggle="nav" aria-pressed="false"></button>')
  document.body.insertAdjacentHTML("beforeend", '<footer><button id="rt7" data-rail-toggle="nav"></button><button id="rt8" data-rail-toggle="other" aria-pressed="false"></button></footer>')
  const n = cost(h, () => h.updated())
  assert.deepEqual(n, {doc: 1, menu: 0, active: 0})
  for (const id of ["rt", "rt6", "rt7"]) assert.equal($(id).getAttribute("aria-pressed"), "true")
  assert.equal($("rt8").getAttribute("aria-pressed"), "false") // the toggle of another menu is not touched
  // nothing differs now: the next patch writes no attribute outside the menu
  const writes = []
  const mo = new w.MutationObserver(() => {})
  mo.observe(document.body, {attributes: true, subtree: true, attributeFilter: ["aria-pressed"]})
  const again = cost(h, () => h.updated())
  writes.push(...mo.takeRecords().filter((r) => !el.contains(r.target)))
  mo.disconnect()
  assert.deepEqual(again, {doc: 1, menu: 0, active: 0})
  assert.equal(writes.length, 0)
  // expanded menu, a new toggle drawn by the server as pressed
  $("rt").click()
  assert.equal(h.collapsed, false)
  $("top").insertAdjacentHTML("beforeend", '<button id="rt9" data-rail-toggle="nav" aria-pressed="true"></button>')
  h.updated()
  assert.equal($("rt9").getAttribute("aria-pressed"), "false")
})

test("another address: a toggle added outside the menu is marked", {skip}, () => {
  const {h} = mount({rail: "1"})
  h.updated()
  $("top").insertAdjacentHTML("beforeend", '<button id="rt3" data-rail-toggle="nav" aria-pressed="false"></button>')
  dom.reconfigure({url: "https://example.test/orders"})
  try {
    assert.equal(cost(h, () => h.updated()).doc, 1)
    assert.equal($("rt3").getAttribute("aria-pressed"), "true")
    assert.equal(cost(h, () => h.updated()).doc, 1)
  } finally {
    dom.reconfigure({url: "https://example.test/"})
  }
})

test("the server changed `collapsed`, or the person collapsed it: every toggle in the document is asked and marked", {skip}, () => {
  const {h, el} = mount()
  h.updated()
  $("top").insertAdjacentHTML("beforeend", '<button id="rt4" data-rail-toggle="nav" aria-pressed="false"></button>')
  el.setAttribute("data-lu-collapsed", "true")
  assert.equal(cost(h, () => h.updated()).doc, 1)
  assert.equal($("rt").getAttribute("aria-pressed"), "true")
  assert.equal($("rt4").getAttribute("aria-pressed"), "true")
  $("top").insertAdjacentHTML("beforeend", '<button id="rt5" data-rail-toggle="nav" aria-pressed="true"></button>')
  $("rt").click()
  assert.equal(h.collapsed, false)
  for (const id of ["rt", "rt4", "rt5", "tog"]) assert.equal($(id).getAttribute("aria-pressed"), "false")
  assert.equal($("home").hasAttribute("title"), false)
})

test("a menu of 200 parents with 10 children each: the active parent is found with one query of the menu", {skip}, () => {
  if (live) live.destroyed()
  for (const k of Object.keys(store)) delete store[k]
  let rows = ""
  for (let i = 0; i < 200; i++) {
    rows += `<a id="P${i}" data-lu-sb-parent="k${i}" aria-expanded="true">P${i}</a>`
    for (let j = 0; j < 10; j++) rows += `<a id="P${i}-${j}" href="/${i}/${j}" data-lu-sb-child="k${i}" data-lu-sb-item>c</a>`
  }
  document.body.innerHTML = `<aside id="nav" data-lu-collapsed="false" data-lu-persist="true" data-lu-groups="true">${rows}</aside>`
  $("P150-7").setAttribute("aria-current", "page")
  const el = $("nav")
  const h = Object.assign(Object.create(Sidebar), {el, pushEvent() {}, pushEventTo() {}})
  h.mounted()
  live = h
  h.updated()
  assert.equal($("P150").getAttribute("aria-expanded"), "true")
  assert.equal($("P150-0").hasAttribute("hidden"), false)
  assert.equal($("P3").getAttribute("aria-expanded"), "false")
  assert.equal($("P3-9").hasAttribute("hidden"), true)
  // the route moves: one pass
  $("P150-7").removeAttribute("aria-current")
  $("P3-2").setAttribute("aria-current", "page")
  const n = cost(h, () => h.updated())
  assert.deepEqual(n, {doc: 1, menu: 1, active: 1})
  assert.equal($("P3").getAttribute("aria-expanded"), "true")
  assert.equal($("P3-9").hasAttribute("hidden"), false)
  assert.equal($("P150-0").hasAttribute("hidden"), true)
})

test("destroyed: the observer is disconnected and nothing is kept", {skip}, async () => {
  const {h} = mount({current: "b1"})
  h.destroyed()
  live = null
  assert.equal(h.activeObserver, null)
  assert.equal(h.idx, null)
  $("b1").removeAttribute("aria-current")
  $("p1").setAttribute("aria-current", "page")
  await tick()
  assert.equal(open("B"), true) // nobody is watching anymore
})
