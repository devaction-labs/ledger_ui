// The tabs hook, `covers` (#393): a tab that stands for another one the app hides by CSS.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/tabs_covers_test.mjs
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

let tabs
let w
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, CustomEvent: w.CustomEvent})
  tabs = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/tabs.js")))).default
}

const NAMES = ["a", "b", "c"]
const STYLE = "<style>.gone{display:none}</style>"

// Button tabs: `a` covers `b` (and `covers` says so); `hidden` are the names the app hides by CSS.
function buttons({on = "b", hidden = ["b"], covers = "b", panels = true} = {}) {
  const list = NAMES.map((n) =>
    `<button type="button" role="tab" id="t-tab-${n}" data-part="tab" class="${hidden.includes(n) ? "gone" : ""}"` +
    `${n === "a" && covers ? ` data-lu-covers="${covers}"` : ""} data-state="${n === on ? "on" : ""}"` +
    ` aria-selected="${n === on}" tabindex="${n === on ? 0 : -1}">${n}</button>`).join("")
  const body = panels
    ? NAMES.map((n) => `<div role="tabpanel" id="t-panel-${n}" ${n === on ? "" : "hidden"}>panel ${n}</div>`).join("")
    : ""
  return `${STYLE}<div id="t" data-part="tabs"><div role="tablist" data-part="tabs-list">${list}</div>${body}</div>`
}

// Link tabs (`patch`): no role, no id; the server names them with `data-lu-name` when a tab covers another.
function links({on = "b", hidden = ["b"]} = {}) {
  const list = NAMES.map((n) =>
    `<a href="/x?tab=${n}" data-part="tab" data-lu-name="${n}" class="${hidden.includes(n) ? "gone" : ""}"` +
    `${n === "a" ? ' data-lu-covers="b"' : ""} ${n === on ? 'data-state="on" aria-current="page"' : ""}>${n}</a>`).join("")
  return `${STYLE}<div id="t" role="tablist" data-part="tabs-list">${list}</div>`
}

function mount(html) {
  document.body.innerHTML = html
  const el = document.getElementById("t")
  const changes = []
  el.addEventListener("ledger:change", (e) => changes.push(e.detail))
  const hook = Object.assign(Object.create(tabs), {
    el, pushEvent() {}, pushEventTo() {}, liveSocket: {execJS() {}},
  })
  hook.mounted()
  const $ = (n) => document.querySelector(`#t [data-part="tab"]:nth-of-type(${NAMES.indexOf(n) + 1})`)
  const show = (n) => { $(n).classList.remove("gone"); w.dispatchEvent(new w.Event("resize")) }
  const hide = (n) => { $(n).classList.add("gone"); w.dispatchEvent(new w.Event("resize")) }
  const key = (k) => { const ev = new w.KeyboardEvent("keydown", {key: k, bubbles: true, cancelable: true}); document.activeElement.dispatchEvent(ev); return ev }
  const shownPanels = () => NAMES.filter((n) => document.getElementById(`t-panel-${n}`) && !document.getElementById(`t-panel-${n}`).hidden)
  return {hook, el, $, show, hide, key, changes, shownPanels}
}

const painted = (tab) => ({
  state: tab.getAttribute("data-state"), selected: tab.getAttribute("aria-selected"),
  current: tab.getAttribute("aria-current"), tabindex: tab.getAttribute("tabindex"), covering: tab.hasAttribute("data-lu-covering"),
})

test("the chosen tab is hidden: the tab that covers it is painted, the hidden one keeps the choice", {skip}, () => {
  const t = mount(buttons())
  assert.deepEqual(painted(t.$("a")), {state: "on", selected: "true", current: null, tabindex: "0", covering: true})
  assert.equal(t.$("b").getAttribute("tabindex"), "-1")
  assert.equal(t.hook.current, "b")
  assert.equal(t.hook.selectedName(), "b", "the marked tab is not the server's choice")
  assert.equal(t.hook.chosenTab(), t.$("a"), "the slide follows the visible tab")
  t.hook.destroyed()
})

test("the tab shows again: what was painted is undone exactly, b is marked again", {skip}, () => {
  const t = mount(buttons())
  t.show("b")
  assert.deepEqual(painted(t.$("a")), {state: null, selected: "false", current: null, tabindex: "-1", covering: false})
  assert.deepEqual(painted(t.$("b")), {state: "on", selected: "true", current: null, tabindex: "0", covering: false})
  assert.equal(t.$("a").getAttribute("aria-controls"), "t-panel-a")
  assert.equal(t.hook.current, "b")
  t.hide("b")
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), true, "and hidden again")
  t.hook.destroyed()
})

test("the panels of the group show together while the covered tab is hidden", {skip}, () => {
  const t = mount(buttons())
  assert.deepEqual(t.shownPanels(), ["a", "b"])
  assert.equal(t.$("a").getAttribute("aria-controls"), "t-panel-a t-panel-b")
  t.show("b")
  assert.deepEqual(t.shownPanels(), ["b"], "visible: as before")
  assert.equal(t.$("a").getAttribute("aria-controls"), "t-panel-a")
  t.hook.destroyed()
})

test("the tab that covers is the chosen one: the group shows together, nothing is painted over it", {skip}, () => {
  const t = mount(buttons({on: "a"}))
  assert.deepEqual(t.shownPanels(), ["a", "b"])
  assert.equal(t.$("a").getAttribute("aria-controls"), "t-panel-a t-panel-b")
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false)
  assert.equal(t.$("a").getAttribute("data-state"), "on")
  t.show("b")
  assert.deepEqual(t.shownPanels(), ["a"])
  assert.equal(t.$("a").getAttribute("aria-controls"), "t-panel-a")
  t.hook.destroyed()
})

test("another tab chosen: the group is not shown together", {skip}, () => {
  const t = mount(buttons({on: "c"}))
  assert.deepEqual(t.shownPanels(), ["c"])
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false)
  t.hook.destroyed()
})

test("a click on the tab that covers reports it, and the hidden one is no longer chosen", {skip}, () => {
  const t = mount(buttons())
  t.$("a").click()
  assert.deepEqual(t.changes, [{id: "t", value: "a", tab: "a"}])
  assert.equal(t.hook.current, "a")
  assert.equal(t.$("b").getAttribute("aria-selected"), "false")
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false)
  t.hook.destroyed()
})

test("a click on another tab moves the choice away from the hidden one", {skip}, () => {
  const t = mount(buttons())
  t.$("c").click()
  assert.deepEqual(t.changes, [{id: "t", value: "c", tab: "c"}])
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false)
  assert.equal(t.$("a").getAttribute("data-state"), null)
  assert.deepEqual(t.shownPanels(), ["c"])
  t.hook.destroyed()
})

test("the arrows, Home and End skip the tab that is display none", {skip}, () => {
  const t = mount(buttons({on: "a"}))
  t.$("a").focus()
  t.key("ArrowRight")
  assert.equal(document.activeElement, t.$("c"), "b is not there")
  t.key("ArrowLeft")
  assert.equal(document.activeElement, t.$("a"))
  t.key("End")
  assert.equal(document.activeElement, t.$("c"))
  t.key("Home")
  assert.equal(document.activeElement, t.$("a"))
  t.hook.destroyed()
})

test("the arrows with the covering tab focused move on from it", {skip}, () => {
  const t = mount(buttons())
  t.$("a").focus()
  t.key("ArrowRight")
  assert.equal(document.activeElement, t.$("c"))
  assert.equal(t.hook.current, "c")
  t.hook.destroyed()
})

test("a server patch: the choice comes from the server's tab, not from the painted one", {skip}, () => {
  const t = mount(buttons())
  // the server keeps b: the patch rewrote a, taking the paint with it
  t.$("a").removeAttribute("data-lu-covering")
  t.$("a").removeAttribute("data-state")
  t.$("a").setAttribute("aria-selected", "false")
  t.$("a").setAttribute("tabindex", "-1")
  t.hook.updated()
  assert.equal(t.hook.current, "b")
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), true, "painted again")
  // the paint is still there when the patch did not touch a
  t.hook.updated()
  assert.equal(t.hook.serverSel, "b")
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), true)
  // the server chooses c
  t.$("b").removeAttribute("data-state")
  t.$("c").setAttribute("data-state", "on")
  t.hook.updated()
  assert.equal(t.hook.current, "c")
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false)
  assert.equal(t.$("a").getAttribute("aria-selected"), "false")
  assert.deepEqual(t.shownPanels(), ["c"])
  t.hook.destroyed()
})

test("link tabs: aria-current goes to the tab that covers, and back", {skip}, () => {
  const t = mount(links())
  assert.deepEqual(painted(t.$("a")), {state: "on", selected: null, current: "page", tabindex: "0", covering: true})
  assert.equal(t.$("b").getAttribute("tabindex"), "-1")
  assert.equal(t.$("b").getAttribute("aria-current"), "page", "the server's tab is untouched")
  assert.equal(t.hook.chosenTab(), t.$("a"))
  t.show("b")
  assert.deepEqual(painted(t.$("a")), {state: null, selected: null, current: null, tabindex: null, covering: false})
  assert.equal(t.$("b").hasAttribute("tabindex"), false)
  t.hook.destroyed()
})

test("link tabs: a patch that selects another tab takes the paint away", {skip}, () => {
  const t = mount(links())
  // the patch: c is the page now (b and a lose it; a is rewritten by the server)
  for (const n of ["a", "b"]) {
    t.$(n).removeAttribute("data-state")
    t.$(n).removeAttribute("aria-current")
  }
  t.$("a").removeAttribute("data-lu-covering")
  t.$("c").setAttribute("data-state", "on")
  t.$("c").setAttribute("aria-current", "page")
  t.hook.updated()
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false)
  assert.equal(t.$("a").hasAttribute("aria-current"), false)
  t.hook.destroyed()
})

test("a disabled tab never covers: the next one that covers is painted", {skip}, () => {
  const html = buttons().replace('id="t-tab-a"', 'id="t-tab-a" disabled').replace('id="t-tab-c"', 'id="t-tab-c" data-lu-covers="b"')
  const t = mount(html)
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false)
  assert.equal(painted(t.$("c")).tabindex, "0")
  assert.equal(painted(t.$("c")).covering, true)
  t.hook.destroyed()
})

test("link tabs with panels: the group shows together and its panels hide again", {skip}, () => {
  const panels = NAMES.map((n) => `<div role="tabpanel" id="t-panel-${n}" ${n === "b" ? "" : "hidden"}>panel ${n}</div>`).join("")
  const t = mount(links() + panels)
  assert.deepEqual(t.shownPanels(), ["a", "b"])
  t.show("b")
  assert.deepEqual(t.shownPanels(), ["b"])
  t.hide("b")
  for (const n of ["a", "b"]) t.$(n).removeAttribute("data-state")
  t.$("a").removeAttribute("data-lu-covering")
  t.$("c").setAttribute("data-state", "on")
  t.hook.updated()
  assert.deepEqual(t.shownPanels(), ["c"])
  t.hook.destroyed()
})

test("without covers nothing is painted, nothing listens", {skip}, () => {
  const added = []
  const add = w.addEventListener.bind(w)
  w.addEventListener = (type, ...rest) => { added.push(type); return add(type, ...rest) }
  const t = mount(buttons({covers: null}))
  w.addEventListener = add
  assert.equal(document.querySelector("[data-lu-covering]"), null)
  assert.equal(t.$("b").getAttribute("aria-selected"), "true")
  assert.equal(t.$("b").getAttribute("tabindex"), "0")
  assert.equal(added.includes("resize"), false)
  // the arrows are the ones of always: a hidden tab is not skipped without `covers`
  t.$("a").focus()
  t.key("ArrowRight")
  assert.equal(document.activeElement, t.$("b"))
  t.hook.destroyed()
})

test("the window and the list are watched, and let go in destroyed()", {skip}, () => {
  const watched = []
  let fire
  globalThis.ResizeObserver = class {
    constructor(fn) { fire = fn }
    observe(el) { watched.push(["observe", el.getAttribute("role")]) }
    disconnect() { watched.push(["disconnect"]) }
  }
  const t = mount(buttons({hidden: []}))
  assert.deepEqual(watched, [["observe", "tablist"]])
  // the list changed size: the app's CSS now hides b
  t.$("b").classList.add("gone")
  fire()
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), true)
  t.hook.destroyed()
  assert.deepEqual(watched.at(-1), ["disconnect"])
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false, "destroyed() undoes the paint")
  t.$("b").classList.remove("gone")
  t.$("b").classList.add("gone")
  w.dispatchEvent(new w.Event("resize"))
  assert.equal(t.$("a").hasAttribute("data-lu-covering"), false, "no window listener is left")
  delete globalThis.ResizeObserver
})
