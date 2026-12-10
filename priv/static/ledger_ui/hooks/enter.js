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
import {stickClass, stickAttr} from "../lib/keep.js"

const PREFIX = "lu-enter:"
const STEP = 40 // ms: --lu-enter-stagger
const CAP = 12 // --lu-enter-cap
const TAIL = 1500 // ms: longest entrance (rays of the ring, bars, lines) after the stagger

function storage() {
  try { return window.sessionStorage } catch (_e) { return null } // blocked cookies: the access itself throws
}

function seenIds(key) {
  try {
    const list = JSON.parse(storage()?.getItem(key) || "[]")
    return Array.isArray(list) ? list : []
  } catch (_e) { return [] }
}

function reduced() {
  try { return !!window.matchMedia("(prefers-reduced-motion: reduce)").matches } catch (_e) { return false }
}

export default {
  mounted() {
    this.key = PREFIX + window.location.pathname
    this.pending = new Set()
    this.timer = null
    this.done = false
    const id = this.el.id
    if (!id) return
    if (seenIds(this.key).includes(id)) return this.finish(true)
    if (reduced() || typeof window.IntersectionObserver !== "function") return this.finish(true)

    this.onRun = (e) => { if (e.target !== this.el) this.pending.add(e.target) }
    this.onEnd = (e) => {
      this.pending.delete(e.target)
      if (this.started && this.pending.size === 0) this.settle()
    }
    this.el.addEventListener("transitionrun", this.onRun)
    this.el.addEventListener("transitionend", this.onEnd)
    this.el.addEventListener("transitioncancel", this.onEnd)
    this.observer = new window.IntersectionObserver((entries) => {
      if (entries.some((e) => e.isIntersecting)) this.start()
    }, {threshold: 0.1})
    this.observer.observe(this.el)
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
    try {
      const list = seenIds(this.key)
      if (list.includes(this.el.id)) return
      list.push(this.el.id)
      storage()?.setItem(this.key, JSON.stringify(list))
    } catch (_e) { /* blocked or full: the card may animate again on the next visit */ }
  },

  unobserve() {
    if (this.observer) this.observer.disconnect()
    this.observer = null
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
