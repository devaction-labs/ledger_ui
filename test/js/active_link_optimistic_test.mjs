// LedgerUI.ActiveLink: the optimistic mark on pointerdown, its revert and the progress line of the panel.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/active_link_optimistic_test.mjs
// jsdom is a devDependency (npm install): the tests are skipped when it cannot be found, and fail when CI=true.
import {test, mock} from "node:test"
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

let hook, REVERT_MS, PROGRESS_MS, w
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/items"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document})
  const mod = await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/active_link.js")))
  hook = mod.default
  REVERT_MS = mod.REVERT_MS
  PROGRESS_MS = mod.PROGRESS_MS
}

const MENU = `<nav id="m" data-lu-active-class="on" data-lu-inactive-class="off">
  <a id="items" class="off" href="/items" data-phx-link="redirect" data-lu-match="/items"><b id="items-label">Items</b></a>
  <a id="new" class="off" href="/items/new" data-phx-link="patch" data-lu-match="/items/new">New</a>
  <a id="ext" class="off" href="/ext" data-lu-match="/ext">Plain link</a>
  <a id="tab" class="off" href="/tab" target="_blank" data-phx-link="redirect" data-lu-match="/tab">New tab</a>
</nav>`
const PAGE = `${MENU}<main data-part="shell-main"><p>page</p></main><button id="out">out</button>`

const live = []
function mount(html = PAGE, id = "m", lv = null) {
  if (html != null) document.body.innerHTML = html
  const el = document.getElementById(id)
  const h = lv ? lv.hook(hook, el) : Object.assign(Object.create(hook), {el})
  h.mounted()
  live.push(h)
  return h
}
// every test starts with no hook and no line left from the one before
function reset(t) {
  mock.timers.enable({apis: ["setTimeout"]})
  w.history.pushState({}, "", "/items")
  t.after(() => {
    for (const h of live.splice(0)) h.destroyed()
    w.dispatchEvent(new w.CustomEvent("phx:page-loading-stop", {detail: {kind: "redirect"}}))
    mock.timers.tick(1000)
    mock.timers.reset()
  })
}
const $ = (id) => document.getElementById(id)
const go = (path) => w.history.pushState({}, "", path)
const fire = (name, detail) => w.dispatchEvent(new w.CustomEvent(name, {detail}))
const on = (target, type, init = {}) => {
  const e = new w.Event(type, {bubbles: true, cancelable: true})
  Object.assign(e, init)
  target.dispatchEvent(e)
}
const marked = () => [...document.querySelectorAll("#m a")].filter((a) => a.getAttribute("data-state") === "on").map((a) => a.id)
const bar = () => document.querySelector('[data-part="shell-progress"]')

test("mount: the item of the URL gets data-state=on with aria-current and the classes", {skip}, (t) => {
  reset(t)
  mount()
  assert.deepEqual(marked(), ["items"])
  assert.equal($("items").getAttribute("aria-current"), "page")
  assert.equal($("items").className, "on")
})

test("pointerdown on a live link marks its item at once, before any answer", {skip}, (t) => {
  reset(t)
  mount()
  on($("new"), "pointerdown")
  assert.deepEqual(marked(), ["new"])
  assert.equal($("new").getAttribute("aria-current"), "page")
  assert.equal($("new").className, "on")
  assert.equal($("items").className, "off")
  assert.equal($("items").hasAttribute("aria-current"), false)
  assert.equal(window.location.pathname, "/items", "the URL did not change yet")
})

test("the target may be a child of the link; a click (keyboard) marks too", {skip}, (t) => {
  reset(t)
  go("/items/new")
  mount()
  assert.deepEqual(marked(), ["new"])
  on($("items-label"), "pointerdown")
  assert.deepEqual(marked(), ["items"])
  fire("phx:page-loading-stop", {kind: "redirect"})
  assert.deepEqual(marked(), ["new"], "the URL still says /items/new")
  on($("items"), "click")
  assert.deepEqual(marked(), ["items"])
})

test("not optimistic: a plain link, target=_blank, another button, a modifier key", {skip}, (t) => {
  reset(t)
  mount()
  on($("ext"), "pointerdown")
  on($("tab"), "pointerdown")
  on($("new"), "pointerdown", {button: 2})
  on($("new"), "pointerdown", {ctrlKey: true})
  on($("new"), "pointerdown", {metaKey: true})
  on($("new"), "click", {shiftKey: true})
  assert.deepEqual(marked(), ["items"])
})

test("sticky: a patch of the menu and updated() keep the optimistic mark", {skip}, (t) => {
  reset(t)
  const lv = fakeLV()
  const h = mount(PAGE, "m", lv)
  on($("new"), "pointerdown")
  const fresh = document.createElement("div")
  fresh.innerHTML = MENU // what the server still renders: nothing marked
  lv.patch($("m"), fresh.firstElementChild)
  assert.deepEqual(marked(), ["new"], "the patch left data-state where the client put it")
  h.updated()
  assert.deepEqual(marked(), ["new"])
  assert.equal($("new").className, "on")
  assert.equal($("items").className, "off")
})

test("the navigation ends: the mark follows the URL and nothing is pending", {skip}, (t) => {
  reset(t)
  mount()
  on($("new"), "pointerdown")
  fire("phx:page-loading-start", {kind: "patch", to: "/items/new"})
  go("/items/new")
  fire("phx:page-loading-stop", {kind: "patch", to: "/items/new"})
  assert.deepEqual(marked(), ["new"])
  mock.timers.tick(REVERT_MS)
  assert.deepEqual(marked(), ["new"], "no revert after the navigation ended")
  go("/items")
  w.dispatchEvent(new w.Event("popstate"))
  assert.deepEqual(marked(), ["items"])
})

test("the page loading of an element (phx-page-loading) does not end the optimistic mark", {skip}, (t) => {
  reset(t)
  mount()
  on($("new"), "pointerdown")
  fire("phx:page-loading-stop", {kind: "element"})
  assert.deepEqual(marked(), ["new"])
})

test("progress: the line shows only after 150ms of navigation, at the top of shell-main", {skip}, (t) => {
  reset(t)
  mount()
  on($("new"), "pointerdown")
  assert.equal(bar(), null, "pointerdown alone starts no line")
  mock.timers.tick(PROGRESS_MS * 2)
  assert.equal(bar(), null)
  fire("phx:page-loading-start", {kind: "redirect"})
  mock.timers.tick(PROGRESS_MS - 1)
  assert.equal(bar(), null)
  mock.timers.tick(1)
  const el = bar()
  assert.ok(el)
  assert.equal(el.parentElement.getAttribute("data-part"), "shell-main")
  assert.equal(el.parentElement.firstElementChild, el)
  assert.equal(el.getAttribute("data-state"), "loading")
  assert.equal(el.style.top, "0px")

  fire("phx:page-loading-stop", {kind: "redirect"})
  assert.equal(el.getAttribute("data-state"), "done")
  assert.equal(el.isConnected, true)
  mock.timers.tick(400)
  assert.equal(bar(), null)
})

test("progress: a navigation that answers before 150ms shows nothing", {skip}, (t) => {
  reset(t)
  mount()
  fire("phx:page-loading-start", {kind: "patch"})
  mock.timers.tick(PROGRESS_MS - 10)
  fire("phx:page-loading-stop", {kind: "patch"})
  mock.timers.tick(1000)
  assert.equal(bar(), null)
})

test("progress: only for redirect and patch; no shell-main, no line", {skip}, (t) => {
  reset(t)
  mount()
  fire("phx:page-loading-start", {kind: "initial"})
  fire("phx:page-loading-start", {kind: "element"})
  mock.timers.tick(1000)
  assert.equal(bar(), null)
  fire("phx:page-loading-stop", {kind: "initial"})

  mount(MENU)
  fire("phx:page-loading-start", {kind: "redirect"})
  mock.timers.tick(1000)
  assert.equal(bar(), null)
})

test("progress: the navigation replaced the panel, the line ends in the new one", {skip}, (t) => {
  reset(t)
  mount()
  fire("phx:page-loading-start", {kind: "redirect"})
  mock.timers.tick(PROGRESS_MS)
  const el = bar()
  document.querySelector('[data-part="shell-main"]').outerHTML = '<main data-part="shell-main" id="fresh"><p>new</p></main>'
  assert.equal(el.isConnected, false)
  fire("phx:page-loading-stop", {kind: "redirect"})
  assert.equal(bar(), el)
  assert.equal(el.parentElement.id, "fresh")
  assert.equal(el.getAttribute("data-state"), "done")
  mock.timers.tick(400)
  assert.equal(bar(), null)
})

test("progress: one line for the page with two menus", {skip}, (t) => {
  reset(t)
  mount(`${PAGE}<nav id="m2" data-lu-active-class="on"><a href="/x" data-phx-link="redirect" data-lu-match="/x">X</a></nav>`)
  mount(null, "m2")
  fire("phx:page-loading-start", {kind: "redirect"})
  mock.timers.tick(PROGRESS_MS)
  assert.equal(document.querySelectorAll('[data-part="shell-progress"]').length, 1)
  fire("phx:page-loading-stop", {kind: "redirect"})
  mock.timers.tick(400)
  assert.equal(bar(), null)
})

for (const [name, fail] of [
  ["phx:error", () => fire("phx:error", {})],
  ["phx:page-loading-start with kind error", () => fire("phx:page-loading-start", {kind: "error"})],
  ["a global lu:revert", () => fire("lu:revert", {reason: "error"})],
  ["a lu:revert on an item of the menu", () => $("new").dispatchEvent(new w.CustomEvent("lu:revert", {bubbles: true}))],
]) {
  test(`revert on ${name}: the mark goes back and the line is removed`, {skip}, (t) => {
    reset(t)
    mount()
    on($("new"), "pointerdown")
    fire("phx:page-loading-start", {kind: "redirect"})
    mock.timers.tick(PROGRESS_MS)
    assert.ok(bar())
    fail()
    assert.deepEqual(marked(), ["items"])
    assert.equal($("items").className, "on")
    assert.equal($("new").className, "off")
    assert.equal(bar(), null)
    mock.timers.tick(REVERT_MS)
    assert.deepEqual(marked(), ["items"])
  })
}

test("a lu:revert aimed at an element outside the menu is not for it", {skip}, (t) => {
  reset(t)
  mount()
  on($("new"), "pointerdown")
  $("out").dispatchEvent(new w.CustomEvent("lu:revert", {bubbles: true}))
  assert.deepEqual(marked(), ["new"])
})

test("timeout: after 8s with no answer the mark reverts and the hook dispatches lu:revert", {skip}, (t) => {
  reset(t)
  mount()
  const seen = []
  const listener = (e) => seen.push([e.target.id, e.detail])
  w.addEventListener("lu:revert", listener)
  t.after(() => w.removeEventListener("lu:revert", listener))

  on($("new"), "pointerdown")
  fire("phx:page-loading-start", {kind: "redirect"})
  mock.timers.tick(REVERT_MS - 1)
  assert.deepEqual(marked(), ["new"])
  assert.ok(bar())
  mock.timers.tick(1)
  assert.deepEqual(marked(), ["items"])
  assert.equal(bar(), null)
  assert.deepEqual(seen, [["new", {reason: "timeout", href: "/items/new"}]])
})

test("the pointer released outside the link reverts; released on it, the mark waits for the click", {skip}, (t) => {
  reset(t)
  mount()
  on($("new"), "pointerdown")
  on($("new"), "pointerup")
  assert.deepEqual(marked(), ["new"])
  on($("out"), "pointerup")
  assert.deepEqual(marked(), ["items"])

  on($("new"), "pointerdown")
  on($("new"), "pointercancel")
  assert.deepEqual(marked(), ["items"])

  on($("new"), "pointerdown")
  fire("phx:page-loading-start", {kind: "patch"})
  on($("out"), "pointerup")
  assert.deepEqual(marked(), ["new"], "the navigation already started")
})

test("destroyed: no listener and no timer left", {skip}, (t) => {
  reset(t)
  const h = mount()
  on($("new"), "pointerdown")
  h.destroyed()
  live.length = 0
  assert.equal(h.revertTimer, null)
  $("new").removeAttribute("data-state")
  on($("new"), "pointerdown")
  fire("phx:page-loading-start", {kind: "redirect"})
  mock.timers.tick(REVERT_MS)
  assert.deepEqual(marked(), [])
  assert.equal(bar(), null)
})
