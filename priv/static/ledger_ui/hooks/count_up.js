// LedgerUI.CountUp: a number that counts up to its value. The server writes the FINAL text (prefix + number + suffix), so
// without JS, or with prefers-reduced-motion, the number is right on the first paint.
//   data-value     the target; data-decimals (default 0), data-locale (default: the browser's), data-from (default 0),
//                  data-prefix, data-suffix, data-dec and data-thou (the server's separators, when they are not the ones
//                  of the built-in language: they win over what Intl writes for data-locale)
// Inside a card (`[data-lu-enter]`, see LedgerUI.Enter) it waits for the card's `lu:enter` event: with {replay: true} it does
// not count. Out of a card it counts on mount. After the count the card gets `lu-after-count` (sticky): the CSS shows the status
// seal then. In `updated`, a new data-value counts from the old one in 400ms and the card gets `lu-changed` and
// `data-lu-changed="pos"|"neg"` (it rose / fell) for 1.2s.
import {stickClass, stickAttr} from "../lib/keep.js"
import {reduced} from "../lib/motion.js"

const DELAY = 120 // ms before the first count
const FIRST = 700 // ms of the first count
const CHANGE = 400 // ms of the count after an update
const FLASH = 1200 // ms of lu-changed

// cubic-bezier(.2,.8,.2,1), the same as --lu-enter-ease
function ease(x) {
  const [x1, y1, x2, y2] = [0.2, 0.8, 0.2, 1]
  const at = (a, b, t) => 3 * a * (1 - t) * (1 - t) * t + 3 * b * (1 - t) * t * t + t * t * t
  let lo = 0
  let hi = 1
  let t = x
  for (let i = 0; i < 24; i++) {
    t = (lo + hi) / 2
    if (at(x1, x2, t) < x) lo = t
    else hi = t
  }
  return at(y1, y2, t)
}


const num = (v, d = 0) => {
  const n = Number.parseFloat(v)
  return Number.isFinite(n) ? n : d
}

export default {
  mounted() {
    this.timers = new Set()
    this.frame = null
    this.read()
    this.card = this.el.closest("[data-lu-enter]")
    this.onEnter = (e) => {
      this.card.removeEventListener("lu:enter", this.onEnter)
      this.entered = true
      if (e.detail && e.detail.replay) this.settled()
      else this.first()
    }
    if (reduced()) return this.settled()
    if (!this.card) return this.first()
    if (this.card.hasAttribute("data-animated")) return this.settled()
    if (this.card.classList.contains("is-ready")) return this.first()
    this.card.addEventListener("lu:enter", this.onEnter)
  },

  updated() {
    const before = this.value
    this.read()
    if (this.value === before) return
    this.cancel()
    if (this.card && !this.entered && this.card.hasAttribute("data-lu-enter") && !this.card.hasAttribute("data-animated") && !this.card.classList.contains("is-ready")) {
      return // still waiting for the entrance: it will count to the new value
    }
    this.flash(this.value > before ? "pos" : "neg")
    if (reduced()) return this.show(this.value)
    this.count(before, this.value, CHANGE, () => this.after())
  },

  destroyed() {
    this.cancel()
    for (const t of this.timers) window.clearTimeout(t)
    this.timers.clear()
    if (this.card && this.onEnter) this.card.removeEventListener("lu:enter", this.onEnter)
  },

  read() {
    const d = this.el.dataset
    this.value = num(d.value)
    this.decimals = Math.max(0, Math.min(20, Math.trunc(num(d.decimals))))
    this.from = num(d.from)
    this.prefix = d.prefix || ""
    this.suffix = d.suffix || ""
    const sep = d.dec != null && d.thou != null ? [d.dec, d.thou] : null
    const key = `${d.locale || ""}|${this.decimals}|${sep ? sep.join("|") : ""}`
    if (this.fmt && this.fmtKey === key) return // cached per (locale, decimals)
    // useGrouping "always": the server groups 4-digit numbers in every locale, but Intl "es" and "pt-PT"
    // do not (minimum grouping digits 2): `1234,5` here against `1.234,5` there.
    const opts = {minimumFractionDigits: this.decimals, maximumFractionDigits: this.decimals, useGrouping: "always"}
    let fmt
    try {
      fmt = new Intl.NumberFormat(d.locale || undefined, opts)
    } catch (_e) { // unknown locale
      fmt = new Intl.NumberFormat(undefined, opts)
    }
    // the server's separators: format as "en-US" (digits, "," and ".") and put its own in their place
    if (sep) {
      const us = new Intl.NumberFormat("en-US", opts)
      fmt = {format: (n) => us.format(n).replace(/[.,]/g, (c) => (c === "." ? sep[0] : sep[1]))}
    }
    this.fmt = fmt
    this.fmtKey = key
  },

  show(n) {
    this.el.textContent = this.prefix + this.fmt.format(n) + this.suffix
  },

  // no count (replay, reduced motion): the server's text stays and the status seal appears
  settled() {
    this.after()
  },

  first() {
    this.show(this.from)
    this.later(() => this.count(this.from, this.value, FIRST, () => this.after()), DELAY)
  },

  after() {
    if (this.card) stickClass(this, this.card, "lu-after-count", true)
  },

  flash(dir) {
    if (!this.card) return
    stickClass(this, this.card, "lu-changed", true)
    stickAttr(this, this.card, "data-lu-changed", dir)
    if (this.flashTimer) this.unlater(this.flashTimer)
    this.flashTimer = this.later(() => {
      this.flashTimer = null
      stickClass(this, this.card, "lu-changed", false)
      stickAttr(this, this.card, "data-lu-changed", null)
    }, FLASH)
  },

  later(fn, ms) {
    const t = window.setTimeout(() => {
      this.timers.delete(t)
      fn()
    }, ms)
    this.timers.add(t)
    return t
  },

  unlater(t) {
    window.clearTimeout(t)
    this.timers.delete(t)
  },

  count(from, to, ms, done) {
    this.stopFrame()
    let t0 = null
    const tick = (now) => {
      if (t0 == null) t0 = now
      const p = Math.min(1, (now - t0) / ms)
      this.show(p >= 1 ? to : from + (to - from) * ease(p))
      if (p < 1) this.frame = window.requestAnimationFrame(tick)
      else {
        this.frame = null
        if (done) done()
      }
    }
    this.frame = window.requestAnimationFrame(tick)
  },

  stopFrame() {
    if (this.frame != null) window.cancelAnimationFrame(this.frame)
    this.frame = null
  },

  // stops the count and the timers; a flash in course is kept to its end only while the hook lives
  cancel() {
    this.stopFrame()
    for (const t of this.timers) if (t !== this.flashTimer) this.unlater(t)
  },
}
