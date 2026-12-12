// LedgerUI.Enter with many cards: one IntersectionObserver for all, sessionStorage read once and written once per
// burst, `destroyed` stops watching the card.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/enter_shared_test.mjs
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

let hook, w, dom
let observers = []
const calls = {get: [], set: []}
if (JSDOM) {
  dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/dash"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document})
  w.matchMedia = () => ({matches: false})
  w.IntersectionObserver = class {
    constructor(cb, opts) { this.cb = cb; this.opts = opts; this.els = new Set(); this.unobserved = []; observers.push(this) }
    observe(el) { this.els.add(el) }
    unobserve(el) { this.els.delete(el); this.unobserved.push(el) }
    disconnect() { this.els.clear(); this.gone = true }
    // one callback for every element given (default: all the watched ones), like a scroll that shows them together
    fire(els = [...this.els], on = true) { this.cb(els.map((target) => ({target, isIntersecting: on}))) }
  }
  const proto = w.Storage.prototype
  const get = proto.getItem
  const set = proto.setItem
  proto.getItem = function (k) { calls.get.push(k); return get.call(this, k) }
  proto.setItem = function (k, v) { calls.set.push([k, v]); return set.call(this, k, v) }
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/enter.js")))).default
}

const tick = () => Promise.resolve()
function reset() {
  w.sessionStorage.clear()
  observers = []
  calls.get.length = 0
  calls.set.length = 0
  document.body.innerHTML = ""
}
// `n` cards mounted in the same turn, as one patch does
function mountAll(n, prefix = "c") {
  const out = []
  for (let i = 0; i < n; i++) {
    const el = document.createElement("div")
    el.id = `${prefix}${i}`
    el.setAttribute("data-lu-enter", "")
    document.body.appendChild(el)
    const events = []
    el.addEventListener("lu:enter", (e) => events.push(e.detail))
    const h = Object.assign(Object.create(hook), {el})
    h.mounted()
    out.push({h, el, events})
  }
  return out
}
const destroyAll = (cards) => cards.forEach((c) => c.h.destroyed())

test("50 cards: one IntersectionObserver, with the 10% threshold", {skip}, async () => {
  reset()
  const cards = mountAll(50)
  assert.equal(observers.length, 1)
  assert.deepEqual(observers[0].opts, {threshold: 0.1})
  assert.equal(observers[0].els.size, 50)
  destroyAll(cards)
  await tick()
})

test("50 cards: sessionStorage is read once on mount and written once when they enter together", {skip}, async () => {
  reset()
  const cards = mountAll(50)
  assert.deepEqual(calls.get, ["lu-enter:/dash"])
  assert.equal(calls.set.length, 0)
  await tick()
  calls.get.length = 0
  observers[0].fire()
  for (const c of cards) {
    assert.equal(c.el.classList.contains("is-ready"), true)
    assert.deepEqual(c.events, [{replay: false}])
  }
  assert.equal(calls.set.length, 0) // not yet: one write for the burst
  await tick()
  assert.deepEqual(calls.get, ["lu-enter:/dash"])
  assert.equal(calls.set.length, 1)
  assert.equal(calls.set[0][0], "lu-enter:/dash")
  assert.deepEqual(JSON.parse(calls.set[0][1]), cards.map((c) => c.el.id))
  destroyAll(cards)
})

test("the cards enter one by one: each when it intersects, the others keep waiting", {skip}, async () => {
  reset()
  const cards = mountAll(3)
  const o = observers[0]
  o.fire([cards[1].el])
  assert.deepEqual(cards.map((c) => c.el.classList.contains("is-ready")), [false, true, false])
  assert.deepEqual(o.unobserved, [cards[1].el])
  assert.equal(o.gone, undefined)
  o.fire([cards[0].el], false) // seen, but not on screen
  assert.equal(cards[0].el.classList.contains("is-ready"), false)
  o.fire([cards[1].el]) // a late entry of a card that already started: nothing twice
  assert.deepEqual(cards[1].events, [{replay: false}])
  o.fire([cards[0].el, cards[2].el])
  assert.deepEqual(cards.map((c) => c.events.length), [1, 1, 1])
  assert.equal(o.gone, true) // nothing left to watch: the observer is dropped
  await tick()
  assert.deepEqual(JSON.parse(w.sessionStorage.getItem("lu-enter:/dash")), ["c1", "c0", "c2"])
  destroyAll(cards)
})

test("destroyed: the card is no longer watched, and the last one drops the observer", {skip}, async () => {
  reset()
  const cards = mountAll(3)
  const o = observers[0]
  cards[0].h.destroyed()
  assert.deepEqual(o.unobserved, [cards[0].el])
  assert.equal(o.els.has(cards[0].el), false)
  o.fire([cards[0].el]) // an entry that was already queued for it
  assert.equal(cards[0].el.classList.contains("is-ready"), false)
  cards[0].h.destroyed() // twice: nothing
  assert.equal(o.unobserved.length, 1)
  cards[1].h.destroyed()
  assert.equal(o.gone, undefined)
  cards[2].h.destroyed()
  assert.equal(o.gone, true)
  // a card mounted after that gets a new observer
  const more = mountAll(1, "d")
  assert.equal(observers.length, 2)
  assert.equal(observers[1].els.has(more[0].el), true)
  destroyAll(more)
  await tick()
  assert.equal(w.sessionStorage.getItem("lu-enter:/dash"), null)
})

test("a remount in the same turn (patch) is a replay, with no other read of the storage", {skip}, async () => {
  reset()
  const [a] = mountAll(1)
  observers[0].fire()
  a.h.destroyed()
  a.el.remove()
  const [b] = mountAll(1)
  assert.deepEqual(b.events, [{replay: true}])
  assert.equal(b.el.hasAttribute("data-animated"), true)
  assert.deepEqual(calls.get, ["lu-enter:/dash"])
  await tick()
  assert.equal(calls.set.length, 1)
})

test("the storage is read again in the next burst: a list the app cleared is respected", {skip}, async () => {
  reset()
  const first = mountAll(2)
  observers[0].fire()
  await tick()
  assert.deepEqual(JSON.parse(w.sessionStorage.getItem("lu-enter:/dash")), ["c0", "c1"])
  destroyAll(first)
  w.sessionStorage.clear() // a sign out, for instance
  document.body.innerHTML = ""
  const again = mountAll(2)
  assert.deepEqual(again.map((c) => c.events), [[], []])
  assert.equal(again[0].el.classList.contains("is-ready"), false)
  destroyAll(again)
  await tick()
})

test("the key is the pathname of the mount: another route has its own list", {skip}, async () => {
  reset()
  const a = mountAll(1)
  dom.reconfigure({url: "https://example.test/other?x=1"})
  const b = mountAll(1, "o")
  assert.deepEqual(calls.get, ["lu-enter:/dash", "lu-enter:/other"])
  observers[0].fire()
  await tick()
  dom.reconfigure({url: "https://example.test/dash"})
  assert.deepEqual(JSON.parse(w.sessionStorage.getItem("lu-enter:/dash")), ["c0"])
  assert.deepEqual(JSON.parse(w.sessionStorage.getItem("lu-enter:/other")), ["o0"])
  assert.equal(calls.set.length, 2)
  destroyAll([...a, ...b])
})

test("a storage that refuses the write does not break the burst", {skip}, async () => {
  reset()
  const cards = mountAll(2)
  await tick()
  const proto = w.Storage.prototype
  const set = proto.setItem
  proto.setItem = function () { throw new w.DOMException("full", "QuotaExceededError") }
  try {
    observers[0].fire()
    await tick()
    assert.deepEqual(cards.map((c) => c.events), [[{replay: false}], [{replay: false}]])
  } finally {
    proto.setItem = set
  }
  destroyAll(cards)
})
