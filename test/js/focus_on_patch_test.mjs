// LedgerUI.FocusOnPatch: after a navigation or a patch to another path the focus goes to the page title.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/focus_on_patch_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

import {fakeLV} from "./support/fake_lv.mjs"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

let hook, reset, w
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/a"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document})
  const mod = await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/focus_on_patch.js")))
  hook = mod.default
  reset = mod.reset
}

const PAGE = `<button id="link">menu</button>
<div id="page"><main><div id="panel" data-part="shell-panel" tabindex="-1"><h1 id="other">Section</h1><h1 id="title" data-lu-page-title>Contacts</h1><input id="q"></div></main></div>`

function mount(html = PAGE) {
  document.body.innerHTML = html
  document.getElementById("link")?.focus()
  const h = Object.assign(Object.create(hook), {el: document.getElementById("page")})
  h.mounted()
  return h
}
const go = (path) => w.history.pushState({}, "", path)
const navigate = (patch, pop = false) => w.dispatchEvent(new w.CustomEvent("phx:navigate", {detail: {patch, pop, href: w.location.href}}))
const focused = () => document.activeElement && document.activeElement.id

test("the first load leaves the focus alone", {skip}, () => {
  reset(); go("/a")
  const h = mount()
  assert.equal(focused(), "link")
  assert.equal(document.getElementById("title").hasAttribute("tabindex"), false)
  h.destroyed()
})

test("a new page after a navigate (a second mount) focuses [data-lu-page-title], made focusable", {skip}, () => {
  reset(); go("/a")
  mount().destroyed()
  go("/b")
  const h = mount()
  assert.equal(focused(), "title")
  assert.equal(document.getElementById("title").getAttribute("tabindex"), "-1")
  h.destroyed()
})

test("the focus does not scroll the page", {skip}, () => {
  reset(); go("/a")
  mount().destroyed()
  document.body.innerHTML = PAGE
  const title = document.getElementById("title")
  let opts = null
  title.focus = (o) => { opts = o }
  const h = Object.assign(Object.create(hook), {el: document.getElementById("page")})
  h.mounted()
  assert.deepEqual(opts, {preventScroll: true})
  h.destroyed()
})

test("a patch to another path focuses the title; a patch of the query alone does not", {skip}, () => {
  reset(); go("/a")
  const h = mount()
  document.getElementById("q").focus()
  go("/a?q=ana")
  navigate(true)
  assert.equal(focused(), "q")
  go("/a/3")
  navigate(true)
  assert.equal(focused(), "title")
  // back to /a by the history: a patch too
  document.getElementById("q").focus()
  go("/a")
  navigate(true, true)
  assert.equal(focused(), "title")
  h.destroyed()
})

test("the navigate of a redirect is not ours (the element is going away)", {skip}, () => {
  reset(); go("/a")
  const h = mount()
  go("/b")
  navigate(false)
  assert.equal(focused(), "link")
  h.destroyed()
})

test("without a marked title: the first h1; without any: the panel", {skip}, () => {
  reset(); go("/a")
  mount().destroyed()
  let h = mount(`<div id="page"><div id="panel" data-part="shell-panel" tabindex="-1"><h1 id="h">A</h1></div></div>`)
  assert.equal(focused(), "h")
  h.destroyed()
  h = mount(`<div id="page"><div id="panel" data-part="shell-panel" tabindex="-1"><p>no title</p></div></div>`)
  assert.equal(focused(), "panel")
  h.destroyed()
})

test("data-lu-focus picks the target; one that is not there (or invalid) focuses nothing", {skip}, () => {
  reset(); go("/a")
  mount().destroyed()
  let h = mount(`<button id="link">menu</button><div id="page" data-lu-focus="#other"><h1 id="title" data-lu-page-title>T</h1><h2 id="other">O</h2></div>`)
  assert.equal(focused(), "other")
  h.destroyed()
  h = mount(`<button id="link">menu</button><div id="page" data-lu-focus="#gone"><h1 id="title">T</h1></div>`)
  assert.equal(focused(), "link")
  h.destroyed()
  assert.doesNotThrow(() => mount(`<button id="link">menu</button><div id="page" data-lu-focus="[["><h1>T</h1></div>`).destroyed())
})

test("the tabindex is sticky: the patch that follows a back/forward keeps it, and the focus with it", {skip}, () => {
  reset(); go("/a/3")
  const lv = fakeLV()
  document.body.innerHTML = PAGE
  const h = lv.hook(hook, document.getElementById("page"))
  h.mounted()
  // back: the navigate comes before the server's patch
  go("/a")
  navigate(true, true)
  const title = document.getElementById("title")
  assert.equal(focused(), "title")
  // the server renders the title again, without a tabindex
  const next = document.createElement("h1")
  next.id = "title"
  next.setAttribute("data-lu-page-title", "")
  next.textContent = "Contacts"
  lv.patch(title, next)
  assert.equal(title.getAttribute("tabindex"), "-1")
  assert.equal(focused(), "title")
  h.destroyed()
})

test("destroyed removes the listener", {skip}, () => {
  reset(); go("/a")
  const h = mount()
  h.destroyed()
  go("/z")
  navigate(true)
  assert.equal(focused(), "link")
})
