// LedgerUI.RailPreview, prefetch: `lu:prefetch` after 80ms of hover or focus on a link of the rail.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/rail_prefetch_test.mjs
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
const skip = JSDOM ? false : "jsdom not found (run `npm install` or set JSDOM_PATH)"

let Hook, w
let timers = []
let connection
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  w = dom.window
  w.matchMedia = () => ({matches: false, addEventListener() {}, removeEventListener() {}})
  Object.assign(globalThis, {window: w, document: w.document})
  Object.defineProperty(globalThis, "navigator", {configurable: true, get: () => ({connection})})
  // a fake clock
  globalThis.setTimeout = (fn, ms) => { const t = {fn, ms, live: true}; timers.push(t); return t }
  globalThis.clearTimeout = (t) => { if (t) t.live = false }
  Hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/rail_preview.js")))).default
}

const pending = (ms) => timers.filter((t) => t.live && t.ms === ms)
// runs the timers of `ms` that are still due
const fire = (ms) => pending(ms).forEach((t) => { t.live = false; t.fn() })

function mount({attrs = "data-lu-prefetch", wrap = "", connected = true} = {}) {
  timers = []
  connection = undefined
  document.body.innerHTML = `
    <div id="shell" ${wrap}>
      <nav id="rail" data-lu-delay="150" ${attrs}>
        <a id="here" href="/painel" aria-current="page" data-rail-item>Painel</a>
        <a id="a" href="/contatos" data-phx-link="redirect" data-rail-item aria-describedby="pv-a"><svg id="a-icon"></svg><span id="a-label">Contatos</span></a>
        <a id="b" href="/funil?etapa=1" data-phx-link="redirect">Funil</a>
        <span id="off" role="link" aria-disabled="true" data-rail-item>Relatórios</span>
        <a id="ext" href="https://example.com/x">Fora</a>
        <a id="proto" href="//example.com/x">Fora</a>
        <a id="blank" href="/ajuda" target="_blank">Ajuda</a>
        <a id="hash" href="#topo">Topo</a>
        <div id="pv-a" role="tooltip"><b>Contatos</b></div>
      </nav>
    </div>`
  const el = document.getElementById("rail")
  const pushed = []
  const h = Object.assign(Object.create(Hook), {
    el,
    pushEvent(e, p) { pushed.push([e, p]) },
    liveSocket: {isConnected: () => connected},
  })
  h.mounted()
  return {el, h, pushed}
}

const $ = (id) => document.getElementById(id)
const over = (el, from = null) => el.dispatchEvent(new w.MouseEvent("mouseover", {bubbles: true, relatedTarget: from}))
const out = (el, to = null) => el.dispatchEvent(new w.MouseEvent("mouseout", {bubbles: true, relatedTarget: to}))
const focusin = (el) => el.dispatchEvent(new w.FocusEvent("focusin", {bubbles: true}))
const focusout = (el, to = null) => el.dispatchEvent(new w.FocusEvent("focusout", {bubbles: true, relatedTarget: to}))

test("pushes lu:prefetch with the href after 80ms of hover, not before", {skip}, () => {
  const {h, pushed} = mount()
  over($("a"))
  assert.deepEqual(pushed, [])
  assert.equal(pending(80).length, 1)
  fire(80)
  assert.deepEqual(pushed, [["lu:prefetch", {to: "/contatos"}]])
  h.destroyed()
})

test("off by default: without data-lu-prefetch no timer and no event", {skip}, () => {
  const {h, pushed} = mount({attrs: ""})
  over($("a"))
  assert.equal(pending(80).length, 0)
  fire(150)
  assert.deepEqual(pushed, [])
  h.destroyed()
})

test("data-lu-prefetch on an ancestor turns it on (the aurora sidebar)", {skip}, () => {
  const {h, pushed} = mount({attrs: 'data-lu-when="collapsed"', wrap: "data-lu-prefetch"})
  // the cards are off (the menu is not collapsed) and the link has no preview: the prefetch does not depend on them
  over($("b"))
  fire(80)
  assert.deepEqual(pushed, [["lu:prefetch", {to: "/funil?etapa=1"}]])
  h.destroyed()
})

test("leaving before 80ms cancels it", {skip}, () => {
  const {h, pushed} = mount()
  over($("a"))
  out($("a"), document.body)
  assert.equal(pending(80).length, 0)
  fire(80)
  assert.deepEqual(pushed, [])
  h.destroyed()
})

test("once per hover: moving inside the item does not ask again, a new hover does", {skip}, () => {
  const {h, pushed} = mount()
  over($("a-icon"))
  // the pointer goes from the icon to the label, inside the same link
  out($("a-icon"), $("a-label"))
  over($("a-label"), $("a-icon"))
  assert.equal(pending(80).length, 1, "the first timer is still the only one")
  fire(80)
  over($("a-icon"), $("a-label"))
  assert.equal(pending(80).length, 0, "already asked for this hover")
  assert.equal(pushed.length, 1)
  // leaves and comes back: another hover
  out($("a-icon"), document.body)
  over($("a"))
  fire(80)
  assert.deepEqual(pushed.map(([, p]) => p.to), ["/contatos", "/contatos"])
  h.destroyed()
})

test("another destination replaces the pending one", {skip}, () => {
  const {h, pushed} = mount()
  over($("a"))
  out($("a"), $("b"))
  over($("b"), $("a"))
  assert.equal(pending(80).length, 1)
  fire(80)
  assert.deepEqual(pushed, [["lu:prefetch", {to: "/funil?etapa=1"}]])
  h.destroyed()
})

test("keyboard focus prefetches too, and losing it cancels", {skip}, () => {
  const {h, pushed} = mount()
  focusin($("a"))
  fire(80)
  assert.deepEqual(pushed, [["lu:prefetch", {to: "/contatos"}]])
  focusout($("a"), $("b"))
  focusin($("b"))
  focusout($("b"))
  fire(80)
  assert.equal(pushed.length, 1)
  h.destroyed()
})

test("no destination, no prefetch: current page, disabled, other site, other window, fragment", {skip}, () => {
  const {h, pushed} = mount()
  for (const id of ["here", "off", "ext", "proto", "blank", "hash"]) {
    over($(id))
    assert.equal(pending(80).length, 0, id)
    out($(id), document.body)
  }
  assert.deepEqual(pushed, [])
  h.destroyed()
})

test("navigator.connection.saveData turns it off", {skip}, () => {
  const {h, pushed} = mount()
  connection = {saveData: true}
  over($("a"))
  assert.equal(pending(80).length, 0)
  out($("a"), document.body)
  connection = {saveData: false}
  over($("a"))
  fire(80)
  assert.equal(pushed.length, 1)
  h.destroyed()
})

test("nothing is pushed while the socket is down", {skip}, () => {
  const {h, pushed} = mount({connected: false})
  over($("a"))
  fire(80)
  assert.deepEqual(pushed, [])
  h.destroyed()
})

test("the preview keeps its own delay beside the prefetch", {skip}, () => {
  const {h, pushed} = mount()
  over($("a"))
  assert.equal(pending(150).length, 1)
  assert.equal(pending(80).length, 1)
  fire(80)
  assert.equal($("pv-a").hasAttribute("data-open"), false)
  fire(150)
  assert.equal($("pv-a").hasAttribute("data-open"), true)
  assert.equal(pushed.length, 1)
  h.destroyed()
})

test("destroyed clears the pending prefetch", {skip}, () => {
  const {h, pushed} = mount()
  over($("a"))
  h.destroyed()
  assert.equal(pending(80).length, 0)
  fire(80)
  assert.deepEqual(pushed, [])
})
