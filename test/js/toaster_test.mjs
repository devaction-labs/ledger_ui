// The toaster hook in a jsdom document: formats, queue, dedupe, progress, timers, flash.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/toaster_test.mjs
// jsdom is a devDependency (npm install): the tests are skipped when it cannot be found, and fail when CI=true.
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {readFileSync, writeFileSync, mkdtempSync} from "node:fs"
import {tmpdir} from "node:os"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

// jsdom has no Web Animations: a toast's countdown is recorded here (its duration) and finished by hand.
const clocks = []
let hook
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "http://localhost/"})
  const w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, getComputedStyle: w.getComputedStyle.bind(w), requestAnimationFrame: w.requestAnimationFrame.bind(w)})
  w.Element.prototype.animate = function (_frames, opts) {
    const a = {duration: opts.duration, el: this, cancelled: false, paused: false, onfinish: null,
      cancel() { a.cancelled = true }, pause() { a.paused = true }, play() { a.paused = false }, finish() { a.onfinish && a.onfinish() }}
    clocks.push(a)
    return a
  }
  const dir = mkdtempSync(join(tmpdir(), "lu-toaster-"))
  const lib = (f) => pathToFileURL(join(here, "../../priv/static/ledger_ui/lib", f)).href
  writeFileSync(join(dir, "toaster.mjs"), readFileSync(join(here, "../../priv/static/ledger_ui/hooks/toaster.js"), "utf8").replace("../lib/motion.js", lib("motion.js")).replace("../lib/toast_more.js", lib("toast_more.js")))
  hook = (await import(pathToFileURL(join(dir, "toaster.mjs")))).default
}

const CLS = {
  stoast: "stoast", msg: "msg", act: "act", act_ghost: "ghost", st_pct: "stpct", st_set: "stset", st_auto: "stauto", st_queue: "stqueue", st_liquid: "stliquid",
  close_timer: "close water", close_icon: "cz", dot_ok: "dotok", dot_err: "doterr", dot_warn: "dotwarn", ball_ok: "ballok", ball_err: "ballerr", ball_warn: "ballwarn", st_count: "stcount", card: "card", card_bar: "cbar", card_flat: "cflat", board: "board", board_text: "btext", board_title: "btitle", board_desc: "bdesc", board_act: "bact", board_icon: "bicon", board_ok: "bok", board_err: "berr", board_warn: "bwarn", light: "light", dark: "dark", fail: "fail", tile: "tile",
  tile_light: "tl", tile_dark: "td", body: "body", desc_light: "dl", desc_dark: "dd", close: "close", fill: "fill", fill_run: "fr",
  fill_done: "fd", pct: "pct", segs: "segs", seg: "seg", seg_done: "sd", seg_cur: "sc", counter: "counter",
  wrap: "wrap", tile_filling: "filling", tile_fill: "tfill", icon: "icon", icon_sm: "is", icon_md: "im", spinner: "sp", spinner_tile: "spt",
  colors: {}, buttons: {}, stack: {kids: "kids", top: "top", bottom: "bottom"},
  aura: {base: "a", modes: {}, tones: {}, widths: {}, shadow: ""},
  title: "truncate", clamp: {1: "lc1", 2: "lc2", 3: "lc3", 4: "lc4", 5: "lc5", 6: "lc6"}, more: "more", 
  more_chevron: "mchev", actions_hide: "ahide",
}

let seq = 0
// Mounts the hook on a toaster element; `data` are its `data-*` attributes.
function mount(data = {}) {
  document.body.innerHTML = ""
  clocks.length = 0
  const el = document.createElement("div")
  el.id = "ledger-toaster-" + ++seq
  el.dataset.pos = data.pos || "center-bottom"
  el.dataset.luCls = JSON.stringify(CLS)
  for (const [k, v] of Object.entries(data)) if (k !== "pos") el.dataset[k] = v
  el.innerHTML = '<div data-part="toast-stack"></div>'
  document.body.append(el)
  const handlers = {}
  const pushed = []
  const h = Object.assign(Object.create(hook), {
    el, pushed,
    handleEvent(name, fn) { handlers[name] = fn },
    pushEvent(e, p) { pushed.push([e, p]) },
    pushEventTo(t, e, p) { pushed.push([e, p, t]) },
  })
  h.mounted()
  return {h, el, handlers, pushed,
    toast: (id) => el.querySelector(`[data-toast-id="${id}"]`),
    ids: () => Array.from(el.querySelectorAll("[data-toast-id]")).map((n) => n.dataset.toastId),
    clock: (id) => clocks.filter((c) => c.el.closest("[data-toast-id]")?.dataset.toastId === id && !c.cancelled).pop()}
}

test("the status pill: no description, at most one action, **object** in bold", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "a", title: "Imported **orders.csv**", kind: "status", actions: [{label: "Open", event: "open"}, {label: "Undo"}]})
  const pill = t.toast("a")
  assert.equal(pill.dataset.format, "status")
  assert.equal(pill.dataset.part, "status-toast")
  assert.equal(pill.querySelector("b").textContent, "orders.csv")
  assert.equal(pill.querySelectorAll("[data-part=toast-action]").length, 1)
  pill.querySelector("[data-part=toast-action]").click()
  assert.deepEqual(t.pushed, [["open", {toast_id: "a"}]])
})

test("the pill never runs raw HTML", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "x", title: "<img src=x onerror=1> **<b>**"})
  assert.equal(t.toast("x").querySelector("img"), null)
})

test("the format is inferred: description or more than one action make a card", {skip}, () => {
  const t = mount({luStack: "false", luMaxVisible: "9"})
  t.h.handle({op: "show", id: "plain", title: "Saved", kind: "success"})
  t.h.handle({op: "show", id: "desc", title: "Saved", description: "3 rows", kind: "success"})
  t.h.handle({op: "show", id: "two", title: "Saved", actions: [{label: "A"}, {label: "B"}]})
  t.h.handle({op: "show", id: "one", title: "Saved", actions: [{label: "A"}]})
  t.h.handle({op: "show", id: "forced", title: "Saved", description: "d", kind: "status"})
  t.h.handle({op: "show", id: "forcedcard", title: "Saved", kind: "card"})
  const f = (id) => t.toast(id).dataset.format
  assert.deepEqual(["plain", "desc", "two", "one", "forced", "forcedcard"].map(f), ["status", "card", "card", "status", "status", "card"])
})

test("the card: description, several actions and a title with no **", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "c", kind: "card", title: "Report **ready**", description: "12 pages", actions: [{label: "Open"}, {label: "Share"}]})
  const card = t.toast("c")
  assert.equal(card.querySelector("[data-part=toast-title]").textContent, "Report ready")
  assert.equal(card.querySelector("[data-part=toast-description]").textContent, "12 pages")
  assert.equal(card.querySelectorAll("[data-part=toast-action]").length, 2)
  assert.ok(card.querySelector("[data-part=toast-close]"), "a card closes")
})

test("a running pill is water: the lead holds the liquid, the level is --lu-stp (none: it fills by itself)", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "s", title: "Syncing", status: "run"})
  const lead = (id) => t.toast(id).querySelector("[data-part=status-toast-lead]")
  assert.equal(lead("s").className, "stauto")
  assert.equal(lead("s").style.getPropertyValue("--lu-stp"), "")
  const liquid = lead("s").querySelector("[data-part=status-toast-liquid]")
  assert.ok(liquid && liquid.tagName === "I" && liquid.className === "stliquid", "the liquid is inside the lead")
  // `ring: "spin"` is gone: the lead is the same
  t.h.handle({op: "show", id: "s2", title: "Syncing", status: "run", ring: "spin", progress: 40})
  assert.equal(lead("s2").className, "stset")
  assert.equal(lead("s2").style.getPropertyValue("--lu-stp"), "40%")
  assert.equal(lead("s2").style.getPropertyValue("--lu-p"), "")
  t.h.handle({op: "show", id: "q", title: "Waiting", status: "queue"})
  assert.equal(lead("q").className, "stqueue")
  assert.equal(lead("q").querySelector("[data-part=status-toast-liquid]"), null, "a queued toast has no water")
})

test("progress: the pill fills and shows the %, the update moves it, 100 ends it", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "p", title: "Importing", status: "run", progress: 20})
  const lead = () => t.toast("p").querySelector("[data-part=status-toast-lead]")
  assert.equal(lead().style.getPropertyValue("--lu-stp"), "20%")
  assert.equal(t.toast("p").querySelector("[data-part=status-toast-pct]").textContent, "20%")
  assert.equal(t.clock("p"), undefined, "a running toast has no countdown")
  t.h.handle({op: "update", id: "p", value: 64})
  assert.equal(t.ids().length, 1)
  assert.equal(t.toast("p").querySelector("[data-part=status-toast-pct]").textContent, "64%")
  assert.equal(t.toast("p").querySelector("[data-part=status-toast-msg]").textContent, "Importing", "update keeps the rest")
  t.h.handle({op: "update", id: "p", value: 100, status: "ok"})
  assert.ok(t.toast("p").querySelector("[data-part=status-toast-dot]"))
  assert.equal(t.clock("p").duration, 1600)
})

test("a card shows progress and steps", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "s", kind: "card", title: "Sending", value: 40, steps: 4, step: 1})
  const c = t.toast("s")
  assert.equal(c.querySelector("[data-part=toast-pct]").textContent, "40%")
  assert.equal(c.querySelector("[data-part=toast-fill]").style.transform, "scaleX(0.4)")
  assert.equal(c.querySelectorAll("[data-part=toast-seg]").length, 4)
  assert.match(c.querySelector("[data-part=toast-title]").textContent, /1\/4/)
  assert.equal(t.clock("s"), undefined)
})

test("auto-dismiss: 5 s, 8 s with an action, none while it runs", {skip}, () => {
  const t = mount({luStack: "false", luMaxVisible: "9"})
  t.h.handle({op: "show", id: "a", title: "Done"})
  t.h.handle({op: "show", id: "b", title: "Done", actions: [{label: "Undo"}]})
  t.h.handle({op: "show", id: "c", title: "Working", kind: "loading"})
  t.h.handle({op: "show", id: "d", title: "Queued", status: "queue"})
  assert.equal(t.clock("a").duration, 5000)
  assert.equal(t.clock("b").duration, 8000)
  assert.equal(t.clock("c"), undefined)
  assert.equal(t.clock("d"), undefined)
  assert.ok(t.toast("d").querySelector("[data-part=status-toast-lead]").className.includes("stqueue"), "the queue ring")
  t.clock("a").finish()
  t.h.dismiss("a")
  assert.equal(t.h.toasts.has("a"), false)
})

test("the toaster's duration and a toast's own duration", {skip}, () => {
  const t = mount({luDuration: "3000"})
  t.h.handle({op: "show", id: "a", title: "x"})
  t.h.handle({op: "show", id: "b", title: "x", duration: 700})
  t.h.handle({op: "show", id: "c", title: "x", duration: "infinity"})
  assert.equal(t.clock("a").duration, 3000)
  assert.equal(t.clock("b").duration, 700)
  assert.equal(t.clock("c"), undefined)
})

test("an error or a warning card stays until closed (persist_errors)", {skip}, () => {
  const t = mount({luPersistErrors: "true"})
  t.h.handle({op: "show", id: "e", kind: "card", color: "error", title: "Failed", description: "x"})
  t.h.handle({op: "show", id: "w", kind: "card", color: "warning", title: "Careful", description: "x"})
  t.h.handle({op: "show", id: "i", kind: "card", color: "info", title: "FYI", description: "x"})
  assert.equal(t.clock("e"), undefined)
  assert.equal(t.clock("w"), undefined)
  assert.equal(t.clock("i").duration, 5000)
  t.toast("e").querySelector("[data-part=toast-close]").click()
  assert.equal(t.h.toasts.has("e"), false)
})

test("a stack shows max_visible toasts and queues the rest; a place freed lets the next in", {skip}, () => {
  const t = mount()
  for (const id of ["1", "2", "3", "4", "5"]) t.h.handle({op: "show", id, title: "n" + id})
  assert.deepEqual(t.ids(), ["3", "2", "1"], "the newest is the first child: in front of the pile")
  assert.equal(t.h.pending.size, 2)
  assert.equal(t.clock("4"), undefined, "a queued toast has no clock yet")
  t.h.handle({op: "dismiss", id: "2"})
  assert.deepEqual(t.ids().filter((id) => t.h.toasts.has(id)), ["4", "3", "1"])
  assert.equal(t.clock("4").duration, 5000, "its clock starts when it comes in")
  t.h.handle({op: "dismiss", id: "5"}) // dismissing a queued toast drops it
  assert.equal(t.h.pending.size, 0)
})

test("every card carries its own height in --lu-h (the overlap of the pile leaves a 10px edge)", {skip}, () => {
  // jsdom lays nothing out: the height is faked per card (a pill is 56px, a card with a description 70px).
  const proto = window.HTMLElement.prototype
  Object.defineProperty(proto, "offsetHeight", {configurable: true, get() { return this.dataset?.format === "card" ? 70 : this.dataset?.toastId ? 56 : 0 }})
  try {
    const t = mount()
    t.h.handle({op: "show", id: "pill", title: "Pill", kind: "status", status: "ok"})
    t.h.handle({op: "show", id: "card", title: "Card", description: "With a description"})
    assert.equal(t.toast("pill").style.getPropertyValue("--lu-h"), "56px")
    assert.equal(t.toast("card").style.getPropertyValue("--lu-h"), "70px", "the blade's overlap is 10px - 70px, an edge of 10px")
    t.h.handle({op: "update", id: "pill", replace: true, kind: "card", title: "Pill", description: "now a card"})
    assert.equal(t.toast("pill").style.getPropertyValue("--lu-h"), "70px", "a replaced toast is measured again")
  } finally { delete proto.offsetHeight }
})

test("max_visible is the toaster's, never above the three blades", {skip}, () => {
  const two = mount({luMaxVisible: "2"})
  for (const id of ["1", "2", "3"]) two.h.handle({op: "show", id, title: id})
  assert.deepEqual(two.ids(), ["2", "1"])
  const nine = mount({luMaxVisible: "9"})
  for (const id of ["1", "2", "3", "4"]) nine.h.handle({op: "show", id, title: id})
  assert.equal(nine.ids().length, 3)
  const flat = mount({luMaxVisible: "5", luStack: "false"})
  for (const id of ["1", "2", "3", "4", "5", "6"]) flat.h.handle({op: "show", id, title: id})
  assert.equal(flat.ids().length, 5)
})

test("clear empties the stack and the queue", {skip}, () => {
  const t = mount()
  for (const id of ["1", "2", "3", "4"]) t.h.handle({op: "show", id, title: id})
  t.h.handle({op: "clear"})
  assert.equal(t.h.toasts.size, 0)
  assert.equal(t.h.pending.size, 0)
})

test("dedupe: the same id updates the toast, in view or queued", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "a", title: "First"})
  t.h.handle({op: "show", id: "a", title: "Second"})
  assert.equal(t.ids().length, 1)
  assert.equal(t.toast("a").textContent.includes("Second"), true)
  for (const id of ["b", "c", "q"]) t.h.handle({op: "show", id, title: id})
  t.h.handle({op: "show", id: "q", title: "Queued again"})
  t.h.handle({op: "update", id: "q", title: "Queued updated"})
  assert.equal(t.h.pending.size, 1)
  assert.equal(t.h.pending.get("q").data.title, "Queued updated")
})

test("update replace: swaps the whole toast, format included, and starts its clock", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "w", title: "Working", kind: "loading", duration: "infinity", close: true})
  t.h.handle({op: "update", id: "w", replace: true, kind: "status", color: "success", title: "Sent"})
  assert.equal(t.toast("w").querySelector("[data-part=status-toast-msg]").textContent, "Sent")
  assert.equal(t.toast("w").querySelector("[data-part=status-toast-close]"), null)
  assert.equal(t.clock("w").duration, 5000)
  t.h.handle({op: "update", id: "w", replace: true, kind: "card", color: "success", title: "Sent", description: "all"})
  assert.equal(t.toast("w").dataset.format, "card")
  assert.equal(t.ids().length, 1)
})

test("an update of an unknown id opens the toast", {skip}, () => {
  const t = mount()
  t.h.handle({op: "update", id: "z", title: "New"})
  assert.deepEqual(t.ids(), ["z"])
})

test("position by format: the card goes to its own stack", {skip}, () => {
  const t = mount({luCardPosition: "right-top"})
  t.h.handle({op: "show", id: "s", title: "pill"})
  t.h.handle({op: "show", id: "c", title: "card", kind: "card"})
  t.h.handle({op: "show", id: "o", title: "own", position: "left-top"})
  const pos = (id) => t.toast(id).parentNode.dataset.pos
  assert.equal(pos("s"), undefined, "the pill stays in the toaster's stack")
  assert.equal(pos("c"), "right-top")
  assert.equal(pos("o"), "left-top")
  const stat = mount({luStatusPosition: "center-top"})
  stat.h.handle({op: "show", id: "s", title: "pill"})
  assert.equal(stat.toast("s").parentNode.dataset.pos, "center-top")
})

test("the max_visible of each stack is its own", {skip}, () => {
  const t = mount({luCardPosition: "right-top"})
  for (const id of ["1", "2", "3", "4"]) t.h.handle({op: "show", id, title: id})
  t.h.handle({op: "show", id: "c", title: "card", kind: "card"})
  assert.equal(t.ids().length, 4)
  assert.deepEqual(Array.from(t.h.pending.keys()), ["4"])
})

test("accessibility: status or alert by kind, with aria-live", {skip}, () => {
  const t = mount({luStack: "false", luMaxVisible: "9"})
  t.h.handle({op: "show", id: "i", title: "ok", kind: "info"})
  t.h.handle({op: "show", id: "e", title: "bad", kind: "error"})
  t.h.handle({op: "show", id: "w", title: "warn", kind: "card", color: "warning"})
  t.h.handle({op: "show", id: "c", title: "card", kind: "card", color: "success"})
  const a = (id) => [t.toast(id).getAttribute("role"), t.toast(id).getAttribute("aria-live")]
  assert.deepEqual(a("i"), ["status", "polite"])
  assert.deepEqual(a("e"), ["alert", "assertive"])
  assert.deepEqual(a("w"), ["alert", "assertive"])
  assert.deepEqual(a("c"), ["status", "polite"])
})

test("reduced motion: a toast leaves at once", {skip}, () => {
  const t = mount()
  window.matchMedia = () => ({matches: true})
  t.h.handle({op: "show", id: "a", title: "x"})
  const el = t.toast("a")
  t.h.dismiss("a")
  assert.equal(el.isConnected, false)
  window.matchMedia = undefined
})

test("transport: toast:* events (the server's push_event and the DOM) and ledger:toast", {skip}, () => {
  const t = mount()
  t.handlers["toast:show"]({id: "a", title: "pushed"})
  t.handlers["ledger:toast"]({op: "show", id: "b", title: "pushed"})
  t.el.dispatchEvent(new window.CustomEvent("toast:show", {detail: {id: "c", title: "dom"}}))
  t.el.dispatchEvent(new window.CustomEvent("ledger:toast", {detail: {op: "show", message: "Copied", kind: "success", id: "d"}}))
  assert.deepEqual(t.ids(), ["c", "b", "a"])
  assert.equal(t.h.pending.size, 1, "the fourth waits")
  t.handlers["toast:update"]({id: "a", title: "changed"})
  assert.ok(t.toast("a").textContent.includes("changed"))
  t.handlers["toast:dismiss"]({id: "a"})
  assert.equal(t.h.toasts.has("a"), false)
})

test("the clipboard contract: ledger:toast {op: show, message, kind}", {skip}, () => {
  const t = mount()
  t.el.dispatchEvent(new window.CustomEvent("ledger:toast", {detail: {op: "show", message: "Copied", kind: "success"}}))
  const [id] = t.ids()
  assert.ok(t.toast(id).textContent.includes("Copied"))
  assert.equal(t.toast(id).dataset.format, "status")
})

test("flash: shown once per key, again only if the key leaves and returns", {skip}, () => {
  const t = mount({luFlash: JSON.stringify([{title: "Saved", kind: "success", _k: "k1"}, {title: "Boom", kind: "error", _k: "k2"}])})
  assert.deepEqual(t.ids().length, 2)
  t.h.updated()
  assert.equal(t.ids().length, 2, "a patch with the same flash shows nothing new")
  t.el.dataset.luFlash = JSON.stringify([{title: "Next", _k: "k3"}])
  t.h.updated()
  assert.equal(t.ids().length, 3)
})

test("destroyed removes the listeners the hook put on the toaster", {skip}, () => {
  const t = mount()
  t.h.destroyed()
  t.el.dispatchEvent(new window.CustomEvent("toast:show", {detail: {id: "x", title: "late"}}))
  t.el.dispatchEvent(new window.CustomEvent("ledger:toast", {detail: {op: "show", id: "y", title: "late"}}))
  assert.equal(t.ids().length, 0)
})

test("a warning pill fills the ball amber, an error pill red, a success green", {skip}, () => {
  const t = mount({luStack: "false", luMaxVisible: "9"})
  t.h.handle({op: "show", id: "w", title: "Careful", kind: "status", color: "warning"})
  t.h.handle({op: "show", id: "e", title: "Failed", kind: "status", color: "error"})
  t.h.handle({op: "show", id: "w2", title: "Careful", kind: "warning"})
  t.h.handle({op: "show", id: "o", title: "Done", kind: "status", color: "success"})
  assert.ok(t.toast("w").querySelector("[data-part=status-toast-dot]").className.includes("ballwarn"))
  assert.ok(t.toast("w2").querySelector("[data-part=status-toast-dot]").className.includes("ballwarn"))
  assert.ok(t.toast("o").querySelector("[data-part=status-toast-dot]").className.includes("ballok"))
  assert.ok(t.toast("e").querySelector("[data-part=status-toast-dot]").className.includes("ballerr"))
  assert.equal(t.toast("w").getAttribute("role"), "alert")
})

test("the pill: a ghost action is text only, the default is the full button (events and toast:*)", {skip}, () => {
  const t = mount({luStack: "false", luMaxVisible: "9"})
  t.h.handle({op: "show", id: "g", title: "Hiding", kind: "status", status: "ok", action: {label: "Undo", variant: "ghost", event: "undo"}})
  t.h.handle({op: "show", id: "f", title: "Done", kind: "status", status: "ok", actions: [{label: "View", event: "view"}]})
  t.el.dispatchEvent(new window.CustomEvent("toast:show", {detail: {id: "e", title: "Evt", kind: "status", status: "ok", action: {label: "Hide", variant: "ghost"}}}))
  const cls = (id) => t.toast(id).querySelector("[data-part=toast-action]").className
  assert.equal(cls("g"), "ghost")
  assert.equal(cls("f"), "act")
  assert.equal(cls("e"), "ghost")
  t.toast("g").querySelector("[data-part=toast-action]").click()
  assert.deepEqual(t.pushed, [["undo", {toast_id: "g"}]])
})

test("the card in progress with icon keeps the icon and fills the tile; update moves the level", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "p", kind: "card", title: "NF-e", icon: "check", progress: 30})
  let card = t.toast("p")
  const fill = card.querySelector("[data-part=toast-tile-fill]")
  assert.ok(fill, "tile fill")
  assert.equal(fill.style.transform, "scaleY(0.3)")
  assert.ok(card.querySelector("[data-part=toast-tile]").className.includes("filling"))
  assert.ok(card.querySelector("[data-part=toast-tile] svg"), "icon stays")
  assert.equal(card.querySelector("[data-part=spinner]"), null, "no ring")
  t.h.handle({op: "update", id: "p", progress: 70})
  assert.equal(t.toast("p").querySelector("[data-part=toast-tile-fill]").style.transform, "scaleY(0.3)", "starts from the old level")
  t.h.handle({op: "update", id: "p", progress: 100})
  assert.equal(t.toast("p").querySelector("[data-part=toast-tile-fill]"), null, "done: check, no fill")
})

test("the card in progress without icon is unchanged (ring)", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "n", kind: "card", title: "NF-e", progress: 30})
  assert.equal(t.toast("n").querySelector("[data-part=toast-tile-fill]"), null)
  assert.ok(t.toast("n").querySelector("[data-part=spinner]"))
})

test("the icon's shapes sent by the server are drawn in the tile (not only the built-ins)", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "s", kind: "card", title: "NF-e", icon: "layers", icon_shapes: '<path d="M1 1"/>', progress: 30})
  assert.ok(t.toast("s").querySelector("[data-part=toast-tile] svg path"))
})

test("navigate/patch actions are LiveView links, close the toast on click and href stays a plain link", {skip}, () => {
  const t = mount({luStack: "false", luMaxVisible: "9"})
  t.h.handle({op: "show", id: "n", title: "Sent", kind: "status", status: "ok", action: {label: "View", navigate: "/orders/7?x=1#top"}})
  t.h.handle({op: "show", id: "p", title: "Sent", kind: "status", status: "ok", action: {label: "Tab", patch: "/orders?tab=open"}})
  t.h.handle({op: "show", id: "h", title: "Sent", kind: "status", status: "ok", action: {label: "Plain", href: "/orders"}})
  t.h.handle({op: "show", id: "c", kind: "card", title: "Sent", actions: [{label: "A", navigate: "/a"}, {label: "B", href: "/b"}]})
  const a = (id, i = 0) => t.toast(id).querySelectorAll("[data-part=toast-action]")[i]
  assert.equal(a("n").getAttribute("href"), "/orders/7?x=1#top")
  assert.equal(a("n").dataset.phxLink, "redirect")
  assert.equal(a("n").dataset.phxLinkState, "push")
  assert.equal(a("p").dataset.phxLink, "patch")
  assert.equal(a("p").dataset.phxLinkState, "push")
  assert.equal(a("h").getAttribute("href"), "/orders")
  assert.equal(a("h").dataset.phxLink, undefined)
  assert.equal(a("c", 0).dataset.phxLink, "redirect")
  assert.equal(a("c", 1).dataset.phxLink, undefined)
  a("n").click()
  assert.ok(!t.h.toasts.has("n"), "the click closes the toast")
})

test("navigate/patch only take paths of this site", {skip}, () => {
  const t = mount({luStack: "false", luMaxVisible: "9"})
  const bad = ["javascript:alert(1)", "https://evil.example/x", "//evil.example/x", "/\\evil.example", "data:text/html,x", " javascript:1"]
  bad.forEach((url, i) => t.h.handle({op: "show", id: "b" + i, title: "x", kind: "status", status: "ok", action: {label: "Go", navigate: url}}))
  bad.forEach((_, i) => {
    const el = t.toast("b" + i).querySelector("[data-part=toast-action]")
    assert.equal(el.dataset.phxLink, undefined, bad[i])
    assert.notEqual(el.tagName, "A", bad[i])
  })
  t.h.handle({op: "show", id: "ok", title: "x", kind: "status", status: "ok", action: {label: "Go", patch: "http://localhost/same/host"}})
  assert.equal(t.toast("ok").querySelector("a").getAttribute("href"), "/same/host")
})

test("a flash toast with navigate is shown once, not again on each update", {skip}, () => {
  const flash = JSON.stringify([{_k: "k1", title: "Sent", kind: "status", status: "ok", actions: [{label: "View", navigate: "/orders/1"}]}])
  const t = mount({luFlash: flash})
  assert.equal(t.ids().length, 1)
  t.toast(t.ids()[0]).querySelector("a").click()
  assert.equal(t.h.toasts.size, 0)
  t.h.updated()
  t.h.updated()
  assert.equal(t.h.toasts.size, 0, "the closed flash toast does not come back")
})

test("the countdown pauses while the pointer is over the stack OR focus is inside it, and resumes when both left", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "f", title: "Saved", actions: [{label: "Undo"}]})
  const stack = t.el.querySelector("[data-part=toast-stack]")
  const clock = t.clock("f")
  assert.equal(clock.paused, false)
  // focusin / focusout bubble in browsers; dispatch them as such.
  const focus = (type, related) => stack.dispatchEvent(new window.FocusEvent(type, {bubbles: true, relatedTarget: related || null}))
  focus("focusin")
  assert.equal(clock.paused, true, "focus inside pauses")
  stack.dispatchEvent(new window.MouseEvent("mouseenter"))
  focus("focusout")
  assert.equal(clock.paused, true, "the pointer still holds it")
  stack.dispatchEvent(new window.MouseEvent("mouseleave"))
  assert.equal(clock.paused, false, "both gone: resumes")
  focus("focusin")
  focus("focusout", stack.querySelector("[data-part=toast-action]"))
  assert.equal(clock.paused, true, "focus moving inside the stack does not resume")
  focus("focusout")
  assert.equal(clock.paused, false)
})

test("a status pill that times out in under 7 s gets a close button; close wins, a longer one needs none (#122)", {skip}, () => {
  const t = mount({luMaxVisible: "9", luStack: "false"})
  const btn = (id) => t.toast(id).querySelector("[data-part=toast-close]")
  t.h.handle({op: "show", id: "a", title: "Saved", kind: "status"})
  assert.ok(btn("a"), "5 s: closable")
  btn("a").click()
  assert.ok(!t.h.toasts.has("a"), "the button closes it")
  t.h.handle({op: "show", id: "b", title: "Saved", kind: "status", close: false})
  assert.equal(btn("b"), null, "close: false is respected")
  t.h.handle({op: "show", id: "c", title: "Saved", kind: "status", duration: 7000})
  assert.equal(btn("c"), null, "7 s or more: no button")
  t.h.handle({op: "show", id: "d", title: "Saved", kind: "status", duration: "infinity"})
  assert.equal(btn("d"), null, "stays until replaced: no button")
  t.h.handle({op: "show", id: "e", title: "Saved", kind: "status", actions: [{label: "Undo"}]})
  assert.equal(btn("e"), null, "with an action it lasts 8 s")
})

test("the steps bar drawn by the hook is a progressbar named by the title (#122)", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "s", kind: "card", title: "Importing **file**", steps: 4, step: 2})
  const bar = t.toast("s").querySelector("[data-part=toast-segs]")
  assert.equal(bar.getAttribute("role"), "progressbar")
  assert.equal(bar.getAttribute("aria-label"), "Importing file")
  assert.equal(bar.getAttribute("aria-valuenow"), "2")
  assert.equal(bar.getAttribute("aria-valuemax"), "4")
})

// Anchored placement: the layout is faked (jsdom has no boxes): the anchor reports a rect, the window a size.
function anchored(data, rect = {left: 272, right: 1272, top: 0, bottom: 800, width: 1000}) {
  const m = mount(data)
  const main = document.createElement("main")
  main.dataset.part = "shell-main"
  main.getBoundingClientRect = () => ({...rect, height: rect.bottom - rect.top})
  document.body.append(main)
  m.el.style.position = "fixed"
  Object.assign(window, {innerWidth: 1280, innerHeight: 800})
  m.h.place()
  return {...m, main}
}
const stackOf = (m) => m.el.querySelector(":scope > [data-part=toast-stack]")

test("anchor: the pill centres in the anchor at 24px, the card sits at top 84 / right 24 of it", {skip}, () => {
  document.body.innerHTML = ""
  const m = anchored({luAnchor: "[data-part=shell-main]"})
  const st = stackOf(m)
  assert.equal(st.style.left, "772px")
  assert.equal(st.style.bottom, "24px")
  m.h.show({id: "c", title: "Hi", position: "right-top"})
  const card = m.el.querySelector(':scope > [data-part=toast-stack][data-pos="right-top"]')
  assert.equal(card.style.top, "84px")
  assert.equal(card.style.right, "32px")
  assert.equal(card.style.left, "auto")
})

test("anchor: a resize places the stacks again", {skip}, () => {
  document.body.innerHTML = ""
  const m = anchored({luAnchor: "[data-part=shell-main]"})
  m.main.getBoundingClientRect = () => ({left: 0, right: 1000, top: 0, bottom: 800, width: 1000, height: 800})
  window.dispatchEvent(new window.Event("resize"))
  assert.equal(stackOf(m).style.left, "500px")
  m.h.destroyed()
})

test("anchor: a visible bulk bar lifts the bottom stack to 92px; hidden, it goes back", {skip}, () => {
  document.body.innerHTML = ""
  const m = anchored({luAnchor: "[data-part=shell-main]"})
  const bar = document.createElement("div")
  bar.dataset.part = "bulk-bar"
  document.body.append(bar)
  m.h.place()
  assert.equal(stackOf(m).style.bottom, "92px")
  bar.hidden = true
  m.h.place()
  assert.equal(stackOf(m).style.bottom, "24px")
  m.h.destroyed()
})

test("offset_x and offset_top alone inset from the viewport", {skip}, () => {
  document.body.innerHTML = ""
  const m = anchored({luOffsetX: "40", luOffsetTop: "100", pos: "right-top"}, {left: 0, right: 1280, top: 0, bottom: 800, width: 1280})
  m.main.remove()
  m.h.place()
  const st = stackOf(m)
  assert.equal(st.style.right, "40px")
  assert.equal(st.style.top, "100px")
  m.h.destroyed()
})

test("without anchor or offsets nothing is placed", {skip}, () => {
  const m = mount()
  m.el.style.position = "fixed"
  m.h.place()
  assert.equal(stackOf(m).style.left, "")
  assert.equal(stackOf(m).style.bottom, "")
  assert.equal(m.h.placer, undefined)
})

// jsdom has no layout: the text "overflows" when its element says so.
const overflow = (on) => {
  Object.defineProperty(window.HTMLElement.prototype, "scrollHeight", {configurable: true, get() { return on ? 80 : 0 }})
  Object.defineProperty(window.HTMLElement.prototype, "clientHeight", {configurable: true, get() { return on ? 40 : 0 }})
}

test("Show more: the card cuts the description at 2 lines by default and keeps all of it in the DOM", {skip}, () => {
  overflow(true)
  const t = mount()
  t.h.handle({op: "show", id: "m", kind: "card", title: "Pending", description: "x".repeat(300), actions: [{label: "Undo"}]})
  const card = t.toast("m").querySelector("[data-part=toast-card]")
  const desc = card.querySelector("[data-part=toast-description]")
  assert.equal(desc.dataset.clamp, "2")
  assert.match(desc.className, /lc2/)
  assert.equal(desc.textContent.length, 300)
  const more = card.querySelector("[data-part=toast-more]")
  assert.equal(more.getAttribute("aria-expanded"), "false")
  assert.equal(more.hidden, false)
  assert.equal(more.querySelector("[data-part=toast-more-label]").textContent, "Show more")
  assert.equal(card.hasAttribute("data-clamped"), true)
  assert.match(card.querySelector("[data-part=toast-action]").className, /ahide/)
  assert.match(card.querySelector("[data-part=toast-title]").className, /truncate/)
})

test("Show more: the button hides when the text fits, and clamp false or no description draws none", {skip}, () => {
  overflow(false)
  const t = mount()
  t.h.handle({op: "show", id: "s", kind: "card", title: "Saved", description: "short"})
  const card = t.toast("s").querySelector("[data-part=toast-card]")
  assert.equal(card.querySelector("[data-part=toast-more]").hidden, true)
  assert.equal(card.hasAttribute("data-clamped"), false)
  t.h.handle({op: "show", id: "n", kind: "card", title: "Saved", description: "x".repeat(300), clamp: false})
  assert.equal(t.toast("n").querySelector("[data-part=toast-more]"), null)
  assert.equal(t.toast("n").querySelector("[data-clamp]"), null)
  t.h.handle({op: "show", id: "d", kind: "card", title: "Only a title"})
  assert.equal(t.toast("d").querySelector("[data-part=toast-more]"), null)
})

test("Show more: opening pauses the timers of the toaster, closing resumes them; the label and aria-expanded follow", {skip}, () => {
  overflow(true)
  const t = mount({luMoreLabel: "Ver mais", luLessLabel: "Ver menos"})
  t.h.handle({op: "show", id: "m", kind: "card", title: "Pending", description: "x".repeat(300)})
  const card = t.toast("m").querySelector("[data-part=toast-card]")
  const more = card.querySelector("[data-part=toast-more]")
  const clock = t.clock("m")
  assert.equal(more.textContent.trim(), "Ver mais")
  more.click()
  assert.equal(card.hasAttribute("data-expanded"), true)
  assert.equal(card.hasAttribute("data-lu-paused"), true)
  assert.equal(more.getAttribute("aria-expanded"), "true")
  assert.equal(more.querySelector("[data-part=toast-more-label]").textContent, "Ver menos")
  assert.equal(clock.paused, true, "the toast does not leave while it is open")
  more.click()
  assert.equal(card.hasAttribute("data-expanded"), false)
  assert.equal(more.getAttribute("aria-expanded"), "false")
  assert.equal(clock.paused, false)
})

test("Show more: dismissing an open toast resumes the others", {skip}, () => {
  overflow(true)
  const t = mount()
  t.h.handle({op: "show", id: "a", kind: "card", title: "A", description: "x".repeat(300)})
  t.h.handle({op: "show", id: "b", title: "B"})
  t.toast("a").querySelector("[data-part=toast-more]").click()
  assert.equal(t.clock("b").paused, true)
  t.h.dismiss("a")
  assert.equal(t.clock("b").paused, false)
})

test("Show more: the status pill cuts its message and the button sits beside it", {skip}, () => {
  overflow(true)
  const t = mount()
  t.h.handle({op: "show", id: "p", kind: "status", title: "y".repeat(300)})
  const pill = t.toast("p")
  const msg = pill.querySelector("[data-part=status-toast-msg]")
  assert.equal(msg.dataset.clamp, "2")
  const more = pill.querySelector("[data-part=toast-more]")
  assert.equal(more.className, "more")
  assert.equal(msg.nextElementSibling, more)
  more.click()
  assert.equal(pill.hasAttribute("data-expanded"), true)
  assert.equal(t.clock("p").paused, true)
})

test("width: a short and a long text give the toast the very same classes; expanding does not touch them", {skip}, () => {
  overflow(true)
  const t = mount()
  const short = "one two three four five six seven eight nine ten"
  const long = Array.from({length: 60}, (_, i) => `word${i}`).join(" ")
  t.h.handle({op: "show", id: "s", kind: "card", title: "Short", description: short})
  t.h.handle({op: "show", id: "l", kind: "card", title: "Long", description: long})
  assert.equal(t.toast("s").className, t.toast("l").className)
  const u = mount()
  u.h.handle({op: "show", id: "p1", kind: "status", title: short})
  u.h.handle({op: "show", id: "p2", kind: "status", title: long})
  assert.equal(u.toast("p1").className, u.toast("p2").className)
  const before = t.toast("l").className
  t.toast("l").querySelector("[data-part=toast-more]").click()
  assert.equal(t.toast("l").className, before)
})

test("Show more: opening or closing places the stacks again (the height changes, the width never)", {skip}, () => {
  overflow(true)
  const t = mount()
  t.h.handle({op: "show", id: "m", kind: "card", title: "T", description: "x".repeat(300)})
  let placed = 0
  t.h.place = () => { placed++ }
  const more = t.toast("m").querySelector("[data-part=toast-more]")
  more.click()
  more.click()
  assert.equal(placed, 2)
})

test("the time to close is water draining in the close button (no bar); a toast without a timer has a plain x", {skip}, () => {
  const t = mount({luStack: "false", luMaxVisible: "9"})
  t.h.handle({op: "show", id: "w", title: "Saved", kind: "success", duration: 5000})
  const close = t.toast("w").querySelector("[data-part=toast-close]")
  assert.equal(close.className, "close water", "the button with the water classes")
  assert.equal(close.style.getPropertyValue("--lu-dur"), "5000ms", "the same duration as the clock")
  assert.equal(t.clock("w").duration, 5000)
  assert.ok(close.querySelector("svg").getAttribute("class").startsWith("cz "), "the x is above the water")
  assert.equal(t.toast("w").querySelector("[data-part=toast-bar]"), null)
  assert.equal(t.toast("w").querySelector("i[aria-hidden]"), null, "no line at the bottom")

  // a card with a timer too (`close: true`), and `bar: true` is gone
  t.h.handle({op: "show", id: "c", kind: "card", title: "Report", description: "d", value: 40, bar: true, close: true, duration: 3000})
  assert.equal(t.toast("c").querySelector("[data-part=toast-bar]"), null)
  assert.equal(t.toast("c").querySelector("[data-part=toast-close]").style.getPropertyValue("--lu-dur"), "3000ms")
  assert.ok(t.toast("c").querySelector("[data-part=toast-fill]"), "bar: true no longer swaps the fill for a line")

  // no timer: a running toast, an error that stays (persist_errors) and a toast of duration 0
  t.h.handle({op: "show", id: "r", title: "Syncing", status: "run", close: true})
  assert.equal(t.toast("r").querySelector("[data-part=toast-close]").className, "close")
  assert.equal(t.toast("r").querySelector("[data-part=toast-close]").hasAttribute("data-water"), false)
  t.h.handle({op: "show", id: "z", title: "Pinned", kind: "success", duration: 0})
  assert.equal(t.toast("z").querySelector("[data-part=toast-close]"), null, "no timer, no close by default")
  t.h.handle({op: "show", id: "z2", title: "Pinned", kind: "success", duration: 0, close: true})
  assert.equal(t.toast("z2").querySelector("[data-part=toast-close]").className, "close")
  // `timer: false` turns the water off, the clock stays
  t.h.handle({op: "show", id: "nt", title: "Quiet", kind: "success", duration: 4000, timer: false})
  assert.equal(t.toast("nt").querySelector("[data-part=toast-close]").className, "close")
  assert.equal(t.clock("nt").duration, 4000)
})

test("hovering holds the water (--lu-ps) and the clock together, and a toast that comes in meanwhile starts held", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "h", title: "Saved", kind: "success"})
  const stack = t.el.querySelector("[data-part=toast-stack]")
  const ps = (id) => t.toast(id).querySelector("[data-part=toast-close]").style.getPropertyValue("--lu-ps")
  stack.dispatchEvent(new window.MouseEvent("mouseenter"))
  assert.equal(t.clock("h").paused, true)
  assert.equal(ps("h"), "paused", "animation-play-state of the water")
  t.h.handle({op: "show", id: "h2", title: "Also", kind: "success"})
  assert.equal(t.clock("h2").paused, true)
  assert.equal(ps("h2"), "paused")
  stack.dispatchEvent(new window.MouseEvent("mouseleave"))
  assert.equal(t.clock("h").paused, false)
  assert.equal(ps("h"), "running", "the water goes on from where it stopped")
  assert.equal(ps("h2"), "running")
})

test("the board look: the dot follows the state (ok, err, warn)", {skip}, () => {
  const t = mount()
  for (const [id, status, dot] of [["o", "ok", "dotok"], ["e", "err", "doterr"], ["w", "warn", "dotwarn"]]) {
    t.h.handle({op: "show", id, look: "board", status, title: "T"})
    const el = t.toast(id)
    assert.ok(el.className.includes("board"), "the board surface")
    assert.ok(el.querySelector("[data-part=status-toast-dot]").className.includes(dot), `${status} draws ${dot}`)
  }
})

test("the description accepts **bold** as <b>, in the card and in the board, and stays escaped", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "c", kind: "card", title: "T", description: "File **synced** <script>x</script>"})
  const d = t.toast("c").querySelector("[data-part=toast-description]")
  assert.equal(d.querySelector("b").textContent, "synced")
  assert.equal(d.querySelector("script"), null)
  assert.ok(d.textContent.includes("<script>"))
  t.h.handle({op: "show", id: "b", look: "board", status: "ok", title: "T", description: "File **synced**"})
  assert.equal(t.toast("b").querySelector(".bdesc b").textContent, "synced")
})

test("the card draws the 3px bar only for the tones, never for the neutral kind", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "n", kind: "card", title: "T", description: "d"})
  t.h.handle({op: "show", id: "s", kind: "card", color: "success", title: "T", description: "d"})
  const n = t.toast("n").querySelector("[data-part=toast-card]")
  const s = t.toast("s").querySelector("[data-part=toast-card]")
  assert.ok(n.className.includes("cflat") && !n.className.includes("cbar"))
  assert.ok(s.className.includes("cbar") && !s.className.includes("cflat"))
})

test("an update in place keeps the toast's place in the pile and brings the new message", {skip}, () => {
  const t = mount()
  for (const id of ["a", "b", "c"]) t.h.handle({op: "show", id, title: id, kind: "status", status: "run"})
  t.h.handle({op: "update", id: "b", title: "b changed"})
  assert.deepEqual(t.ids(), ["c", "b", "a"], "nobody moves")
  assert.ok(t.toast("b").textContent.includes("b changed"))
  assert.equal(t.h.pending.size, 0, "no new toast")
})

test("group: the same id sent again counts the event in the open toast", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "orders", title: "New order **#1**", group: true})
  assert.equal(t.toast("orders").querySelector("[data-part=status-toast-count]"), null, "one event: no count")
  t.h.handle({op: "show", id: "orders", title: "New order **#2**", group: true})
  t.h.handle({op: "show", id: "orders", title: "New order **#3**", group: true})
  assert.equal(t.ids().length, 1, "still one toast")
  assert.equal(t.toast("orders").querySelector("[data-part=status-toast-count]").textContent, "3")
  assert.ok(t.toast("orders").textContent.includes("#3"), "the latest message")
  t.h.handle({op: "show", id: "orders", title: "Other", group: false})
  assert.equal(t.toast("orders").querySelector("[data-part=status-toast-count]"), null, "without group the count is gone")
})

test("steps in the status pill: 2/4 while it works, the ball when it ends", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "n", title: "Signing", kind: "status", status: "run", steps: 4, step: 2})
  assert.equal(t.toast("n").querySelector("[data-part=status-toast-step]").textContent, "2/4")
  assert.ok(t.toast("n").querySelector("[data-part=status-toast-lead]"), "the water while it works")
  t.h.handle({op: "update", id: "n", replace: true, kind: "status", color: "success", title: "Authorised"})
  assert.equal(t.toast("n").querySelector("[data-part=status-toast-step]"), null)
  assert.ok(t.toast("n").querySelector("[data-part=status-toast-dot]").className.includes("ballok"))
})

test("steps without a value: the water level follows the step", {skip}, () => {
  const t = mount()
  t.h.handle({op: "show", id: "s", title: "Step", kind: "status", status: "run", steps: 4, step: 2})
  assert.equal(t.toast("s").querySelector("[data-part=status-toast-lead]").style.getPropertyValue("--lu-stp"), "50%")
  assert.equal(t.toast("s").querySelector("[data-part=status-toast-pct]"), null, "the step, not a %")
})
