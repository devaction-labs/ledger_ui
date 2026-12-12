// LedgerUI.Enter: the entrance of a card (`data-lu-enter`, `--i` = its index) and of the charts inside it.
// The CSS (scripts/tw/tw_theme.py, "Fase Movimento") hides what has not entered yet and animates it once the card has
// `is-ready`; this hook decides when:
//   - IntersectionObserver (10%): `is-ready` on the card and a `lu:enter` event ({detail: {replay: false}}) on it;
//   - when the last transition is over (transitionrun/transitionend counted, plus a safety timeout): `data-animated`;
//   - sessionStorage "lu-enter:<pathname>" (list of ids): a card that already entered in this session mounts in its end
//     state (`is-ready` + `data-animated`) and fires `lu:enter` with {replay: true}. A patch, a reconnection and
//     back/forward do not repeat the entrance;
//   - prefers-reduced-motion, or no IntersectionObserver: the end state at once ({replay: true}).
// `is-ready` and `data-animated` go through keep.js (sticky): a patch does not undo them.
// Cost of a page with many cards: one IntersectionObserver for all of them (made with the first card, dropped with the
// last), and the list of sessionStorage is read once and written once per burst (the cards that mount in one patch, the
// cards one callback of the observer brings in): see `seen` / `flush`.
import {stickClass, stickAttr} from "../lib/keep.js"
import {reduced} from "../lib/motion.js"

const PREFIX = "lu-enter:"
const STEP = 40 // ms: --lu-enter-stagger
const CAP = 12 // --lu-enter-cap
const TAIL = 1500 // ms: longest entrance (rays of the ring, bars, lines) after the stagger

function storage() {
  try { return window.sessionStorage } catch (_e) { return null } // blocked cookies: the access itself throws
}

// ---- the list of ids per key, kept for one burst ---------------------------------------------------
// Read (getItem + JSON.parse) by the first card that asks and dropped in a microtask, so the next burst reads the
// storage again: what the app did to it in between (a `clear()` on sign out) is respected. The key carries the
// pathname of the card's mount, so a navigation is just another key.
let lists = null // Map key -> {ids: Set (insertion order), dirty}

function seen(key) {
  if (!lists) {
    lists = new Map()
    const run = () => flush()
    typeof queueMicrotask === "function" ? queueMicrotask(run) : Promise.resolve().then(run)
  }
  let entry = lists.get(key)
  if (!entry) {
    let list = []
    try {
      const saved = JSON.parse(storage()?.getItem(key) || "[]")
      if (Array.isArray(saved)) list = saved
    } catch (_e) { /* blocked, or not JSON: nothing was seen */ }
    lists.set(key, (entry = {ids: new Set(list), dirty: false}))
  }
  return entry
}

// one write per key for all the cards of the burst
function flush() {
  const map = lists
  lists = null
  if (!map) return
  for (const [key, entry] of map) {
    if (!entry.dirty) continue
    try { storage()?.setItem(key, JSON.stringify([...entry.ids])) } catch (_e) { /* blocked or full: the cards may animate again on the next visit */ }
  }
}

// ---- one IntersectionObserver for every card ---------------------------------------------------------
let shared = null
const watched = new Map() // element -> what to do when it is on screen

function watch(el, fn) {
  if (!shared) {
    shared = new window.IntersectionObserver((entries) => {
      for (const e of entries) {
        if (!e.isIntersecting) continue
        const run = watched.get(e.target)
        if (run) run()
      }
    }, {threshold: 0.1})
  }
  watched.set(el, fn)
  shared.observe(el)
}

function unwatch(el) {
  if (!watched.delete(el) || !shared) return
  if (watched.size) return shared.unobserve(el)
  shared.disconnect()
  shared = null
}


export default {
  mounted() {
    this.key = PREFIX + window.location.pathname
    this.pending = new Set()
    this.timer = null
    this.done = false
    const id = this.el.id
    if (!id) return
    if (seen(this.key).ids.has(id)) return this.finish(true)
    if (reduced() || typeof window.IntersectionObserver !== "function") return this.finish(true)

    this.onRun = (e) => { if (e.target !== this.el) this.pending.add(e.target) }
    this.onEnd = (e) => {
      this.pending.delete(e.target)
      if (this.started && this.pending.size === 0) this.settle()
    }
    this.el.addEventListener("transitionrun", this.onRun)
    this.el.addEventListener("transitionend", this.onEnd)
    this.el.addEventListener("transitioncancel", this.onEnd)
    this.watching = true
    watch(this.el, () => this.start())
  },

  destroyed() {
    this.stop()
  },

  // the card is on screen: play the entrance
  start() {
    if (this.started || this.done) return
    this.started = true
    this.unobserve()
    this.remember()
    stickClass(this, this.el, "is-ready", true)
    this.announce(false)
    const i = Math.min(Number.parseInt(this.el.style.getPropertyValue("--i"), 10) || 0, CAP)
    // safety: a transition that never runs (display: none, no layout) must not leave the card without `data-animated`
    this.timer = window.setTimeout(() => this.settle(), i * STEP + TAIL)
  },

  settle() {
    if (this.done) return
    this.done = true
    this.stop()
    stickAttr(this, this.el, "data-animated", true)
  },

  // end state at once: nothing to animate
  finish(replay) {
    this.done = true
    stickClass(this, this.el, "is-ready", true)
    stickAttr(this, this.el, "data-animated", true)
    if (!replay) this.remember()
    this.announce(replay)
  },

  announce(replay) {
    this.el.dispatchEvent(new window.CustomEvent("lu:enter", {detail: {replay}}))
  },

  remember() {
    const entry = seen(this.key)
    if (entry.ids.has(this.el.id)) return
    entry.ids.add(this.el.id)
    entry.dirty = true
  },

  unobserve() {
    if (this.watching) unwatch(this.el)
    this.watching = false
  },

  stop() {
    this.unobserve()
    if (this.timer) window.clearTimeout(this.timer)
    this.timer = null
    if (this.onRun) {
      this.el.removeEventListener("transitionrun", this.onRun)
      this.el.removeEventListener("transitionend", this.onEnd)
      this.el.removeEventListener("transitioncancel", this.onEnd)
    }
    this.onRun = this.onEnd = null
    if (this.pending) this.pending.clear()
  },
}
