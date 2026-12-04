// LedgerUI.Tabs with `data-lu-persist`: the chosen tab is kept per route (sessionStorage, the storage of
// LedgerUI.Persist) and chosen again on mount.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/tabs_persist_test.mjs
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

let tabs, persist, w
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/painel"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, CustomEvent: w.CustomEvent})
  tabs = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/tabs.js")))).default
  persist = await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/persist.js")))
}

const NAMES = ["a", "b", "c"]
const KEY = "lu:tabs:/painel:t"

// `folder_tabs/1` as the server renders it: buttons with `phx-click` (or links with `patch`), no panel per tab.
function markup({on = "a", attrs = "data-lu-persist", disabled = [], links = false, more = []} = {}) {
  const tab = (n) => links
    ? `<a role="tab" id="t-tab-${n}" href="/painel?aba=${n}" data-phx-link="patch" data-phx-link-state="push" data-state="${n === on ? "on" : ""}" aria-selected="${n === on}">${n}</a>`
    : `<button type="button" role="tab" id="t-tab-${n}" phx-click="tab" phx-value-tab="${n}" ${disabled.includes(n) ? "disabled" : ""} data-state="${n === on ? "on" : ""}" aria-selected="${n === on}">${n}</button>`
  const menu = more.map((n) => `<button type="button" role="menuitem" id="more-${n}" phx-click="tab" phx-value-tab="${n}">${n}</button>`).join("")
  return `<div id="t" ${attrs}><div role="tablist">${NAMES.map(tab).join("")}</div><div role="menu">${menu}</div></div>`
}

function mount(opts = {}) {
  document.body.innerHTML = markup(opts)
  const el = document.getElementById("t")
  const clicks = []
  // what LiveView would push for a `phx-click`
  el.addEventListener("click", (e) => {
    const b = e.target.closest("[phx-click]")
    if (b) clicks.push(b.getAttribute("phx-value-tab"))
  })
  const hook = Object.assign(Object.create(tabs), {el, pushEvent() {}, pushEventTo() {}, liveSocket: {execJS() {}}})
  hook.mounted()
  const $ = (n) => document.getElementById(`t-tab-${n}`)
  return {hook, el, clicks, $, on: () => NAMES.filter((n) => $(n).getAttribute("aria-selected") === "true")}
}

function reset(path = "/painel") {
  w.sessionStorage.clear()
  w.localStorage.clear()
  w.history.replaceState({}, "", path)
}

test("without data-lu-persist nothing is stored and nothing is restored", {skip}, () => {
  reset()
  w.sessionStorage.setItem(KEY, '"c"')
  const t = mount({attrs: ""})
  assert.deepEqual(t.on(), ["a"])
  assert.deepEqual(t.clicks, [])
  t.$("b").click()
  assert.equal(w.sessionStorage.getItem(KEY), '"c"', "untouched")
  t.hook.destroyed()
})

test("mount writes the server's tab; a click writes the chosen one (JSON, per route and id)", {skip}, () => {
  reset()
  const t = mount()
  assert.equal(w.sessionStorage.getItem(KEY), '"a"')
  t.$("b").click()
  assert.equal(w.sessionStorage.getItem(KEY), '"b"')
  assert.equal(w.sessionStorage.length, 1)
  assert.equal(w.localStorage.length, 0)
  assert.deepEqual(persist.load(KEY), {raw: '"b"', value: "b"}, "the format LedgerUI.Persist reads")
  t.hook.destroyed()
})

test("coming back: the saved tab is clicked, so it is selected and the server is told", {skip}, () => {
  reset()
  const first = mount()
  first.$("c").click()
  first.hook.destroyed()
  // the page is mounted again and the server renders its default
  const t = mount({on: "a"})
  assert.deepEqual(t.on(), ["c"])
  assert.deepEqual(t.clicks, ["c"], "one click on the saved tab: LiveView pushes its phx-click")
  assert.equal(w.sessionStorage.getItem(KEY), '"c"')
  t.hook.destroyed()
})

test("the server already on the saved tab: no click", {skip}, () => {
  reset()
  w.sessionStorage.setItem(KEY, '"b"')
  const t = mount({on: "b"})
  assert.deepEqual(t.on(), ["b"])
  assert.deepEqual(t.clicks, [])
  t.hook.destroyed()
})

test("a saved tab that is gone, disabled or not valid JSON is ignored and replaced", {skip}, () => {
  for (const [saved, opts] of [['"zzz"', {}], ['"b"', {disabled: ["b"]}], ["{oops", {}], ["42", {}]]) {
    reset()
    w.sessionStorage.setItem(KEY, saved)
    const t = mount(opts)
    assert.deepEqual(t.on(), ["a"], saved)
    assert.deepEqual(t.clicks, [], saved)
    assert.equal(w.sessionStorage.getItem(KEY), '"a"', saved)
    t.hook.destroyed()
  }
})

test("the key has the route: another path does not see the tab", {skip}, () => {
  reset()
  const first = mount()
  first.$("c").click()
  first.hook.destroyed()
  w.history.replaceState({}, "", "/relatorios")
  const t = mount({on: "a"})
  assert.deepEqual(t.on(), ["a"])
  assert.deepEqual(t.clicks, [])
  assert.equal(w.sessionStorage.getItem("lu:tabs:/relatorios:t"), '"a"')
  assert.equal(w.sessionStorage.getItem(KEY), '"c"', "the first route keeps its own")
  t.hook.destroyed()
})

test("tabs that are links (patch) keep the state in the URL: nothing stored, nothing restored", {skip}, () => {
  reset()
  w.sessionStorage.setItem(KEY, '"c"')
  const t = mount({links: true})
  assert.deepEqual(t.on(), ["a"])
  assert.equal(w.sessionStorage.getItem(KEY), '"c"')
  t.hook.destroyed()
})

test("a tab the server selects is stored", {skip}, () => {
  reset()
  const t = mount({on: "a"})
  t.$("b").setAttribute("data-state", "on")
  t.$("a").setAttribute("data-state", "")
  t.hook.updated()
  assert.deepEqual(t.on(), ["b"])
  assert.equal(w.sessionStorage.getItem(KEY), '"b"')
  t.hook.destroyed()
})

test("folder_tabs: a saved tab that sits in the +N menu is asked through its menu item", {skip}, () => {
  reset()
  w.sessionStorage.setItem(KEY, '"z"')
  const t = mount({more: ["y", "z"]})
  assert.deepEqual(t.clicks, ["z"])
  assert.equal(w.sessionStorage.getItem(KEY), '"z"', "not written over before the server answers")
  t.hook.destroyed()
})

test('data-lu-storage="local" keeps it in localStorage', {skip}, () => {
  reset()
  const t = mount({attrs: 'data-lu-persist data-lu-storage="local"'})
  t.$("b").click()
  assert.equal(w.localStorage.getItem(KEY), '"b"')
  assert.equal(w.sessionStorage.length, 0)
  t.hook.destroyed()
})

test("a blocked storage does not break the tabs", {skip}, () => {
  reset()
  const real = Object.getOwnPropertyDescriptor(w, "sessionStorage")
  Object.defineProperty(w, "sessionStorage", {configurable: true, get() { throw new Error("blocked") }})
  try {
    const t = mount()
    t.$("b").click()
    assert.deepEqual(t.on(), ["b"])
    t.hook.destroyed()
  } finally {
    Object.defineProperty(w, "sessionStorage", real)
  }
  assert.equal(w.sessionStorage.getItem(KEY), null)
})
