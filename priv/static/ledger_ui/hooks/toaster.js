// LedgerUI.Toaster: draws the toasts of `<.toaster>` (flash, `send_toast/3` pushes and the
// `show_toast/2` JS command), stacks them, counts their time and handles actions.
//
// Wire: the server pushes `ledger:toast` events (`{op: "show" | "update" | "dismiss" | "clear", ...}`),
// `show_toast/2` dispatches the same event on the toaster element, and the flash arrives as a JSON
// list in `data-lu-flash`. `toast:show`, `toast:update` and `toast:dismiss` (push_event or DOM event)
// are the same ops under the names an app may already push. Client-owned DOM: the stack
// (`[data-part=toast-stack]`) is `phx-update="ignore"`.
//
// Two formats: the status pill (the lead is water, one action, `**object**` in bold, progress in %, 5 s, 8 s
// with an action) and the card (description, actions, progress, steps; an error or a warning stays
// with `persist_errors`). `kind: "status" | "card"` picks one; otherwise a description, an aura,
// steps or more than one action make a card. Per stack, `max_visible` toasts are in view and the
// rest wait in a queue; the same `id` updates the toast instead of adding another.
//
// Anchor (opt-in): `data-lu-anchor` (a CSS selector, e.g. `[data-part=shell-main]`), `data-lu-offset-x` and
// `data-lu-offset-top` move the stacks off the viewport edges onto the content area: the centred pill sits
// in the middle of the anchor (`bottom: 24px` of it), the corner card at `top: 84px; right: 24px` of it, and
// both are placed again on resize. With an anchor or an offset, a visible `[data-part=bulk-bar]` lifts the
// bottom stacks to `92px`. Without these attributes nothing is placed here.
//
// Styling: the toasts are drawn with Tailwind utilities. The class strings come from the server
// (`LedgerUI.Components.Toast.hook_classes/0`, JSON in `data-lu-cls`), so the cards drawn here and the
// ones `toast_card/1` renders in the page are the same, and the stylesheet generator sees every class.
import {reduced} from "../lib/motion.js"
import {bindMore, syncMore} from "../lib/toast_more.js"

const ICONS = {
  "check-circle": "<path d=\"M22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22C17.5228 22 22 17.5228 22 12Z\"/><path d=\"M8 12.5L10.5 15L16 9\"/>",
  "x-circle": "<path d=\"M14.9994 15L9 9M9.00064 15L15 9\"/><path d=\"M22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22C17.5228 22 22 17.5228 22 12Z\"/>",
  "alert": "<path d=\"M5.32171 9.6829C7.73539 5.41196 8.94222 3.27648 10.5983 2.72678C11.5093 2.42437 12.4907 2.42437 13.4017 2.72678C15.0578 3.27648 16.2646 5.41196 18.6783 9.6829C21.092 13.9538 22.2988 16.0893 21.9368 17.8293C21.7376 18.7866 21.2469 19.6548 20.535 20.3097C19.241 21.5 16.8274 21.5 12 21.5C7.17265 21.5 4.75897 21.5 3.46496 20.3097C2.75308 19.6548 2.26239 18.7866 2.06322 17.8293C1.70119 16.0893 2.90803 13.9538 5.32171 9.6829Z\"/><path d=\"M11.992 16H12.001\"/><path d=\"M12 13L12 8.99997\"/>",
  "info": "<path d=\"M22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22C17.5228 22 22 17.5228 22 12Z\"/><path d=\"M12.2422 17V12C12.2422 11.5286 12.2422 11.2929 12.0957 11.1464C11.9493 11 11.7136 11 11.2422 11\"/><path d=\"M11.992 8H12.001\"/>",
  "chevron-down": "<path d=\"m7 10 5 5 5-5\"/>",
  "x": "<path d=\"M19.0005 4.99988L5.00049 18.9999M5.00049 4.99988L19.0005 18.9999\"/>",
  "check": "<path d=\"M5 14L8.5 17.5L19 6.5\"/>"
}

// `shapes` is the markup inside the svg of an icon the server sent along (`icon_shapes`); the built-ins need none.
const icon = (C, name, size, shapes) =>
  `<svg class="${C.icon} ${size === "sm" ? C.icon_sm : C.icon_md}" viewBox="0 0 24 24" aria-hidden="true" data-icon="${esc(name)}">${shapes || ICONS[name] || ""}</svg>`

const esc = (s) =>
  String(s == null ? "" : s).replace(/[&<>"']/g, (c) => ({"&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"})[c])

// `**name**` highlights a name; everything else is escaped.
const rich = (s) => esc(s).replace(/\*\*(.+?)\*\*/g, "<b>$1</b>")

// kind => [colour name (a key of `cls.colors`), icon]
const KINDS = {
  neutral: ["neutral", "info"],
  info: ["info", "info"],
  success: ["success", "check-circle"],
  warning: ["warning", "alert"],
  error: ["error", "x-circle"],
  loading: ["primary", null],
}
const COLORS = {primary: "primary", secondary: "secondary", info: "info", success: "success", warning: "warning", error: "error", neutral: "neutral", light: "neutral", dark: "neutral"}
const AURA_TONES = {assistant: "ai", primary: "accent", secondary: "violet", info: "info", success: "pos", warning: "warn", error: "neg"}
const AURA_MODES = {true: "spin", default: "spin", spin: "spin", dual: "dual", glow: "glow"}
const STATUS_OF = {success: "ok", info: "ok", neutral: "ok", error: "err", warning: "warn", loading: "run"}
const POSITIONS = {
  "left-top": "left:16px;right:auto;top:16px;bottom:auto;transform:none;align-items:flex-start;flex-direction:column",
  "center-top": "left:50%;right:auto;top:16px;bottom:auto;transform:translateX(-50%);align-items:center;flex-direction:column",
  "right-top": "right:16px;left:auto;top:16px;bottom:auto;transform:none;align-items:flex-end;flex-direction:column",
  "left-bottom": "left:16px;right:auto;bottom:16px;top:auto;transform:none;align-items:flex-start;flex-direction:column-reverse",
  "center-bottom": "left:50%;right:auto;bottom:16px;top:auto;transform:translateX(-50%);align-items:center;flex-direction:column-reverse",
  "right-bottom": "right:16px;left:auto;bottom:16px;top:auto;transform:none;align-items:flex-end;flex-direction:column-reverse",
}

const INF = Infinity
const FORMATS = {status: true, card: true}
const MAX_STACKED = 3 // the blades of a stack: the CSS shows three
const ACTION_MS = 8000
const MIN_READ_MS = 7000 // a pill that goes away sooner than this gets a close button (keyboard users cannot race it)
const LIVE = ["show", "update", "dismiss"]

// The kind that names a colour: `kind` is a format ("status", "card") or a colour kind; `color` then names it.
const colorKind = (d) => (FORMATS[d.kind] ? (d.color && KINDS[d.color] ? d.color : "neutral") : d.kind || "neutral")
const actionsOf = (d) => d.actions || []
const busy = (d) => d.kind === "loading" || d.status === "run" || d.status === "queue"
const inCourse = (d) => busy(d) || (d.value != null && d.value < 100) || !!(d.steps && d.step < d.steps)
const clamp = (v) => Math.max(0, Math.min(100, Number(v)))

export default {
  mounted() {
    this.cls = this.loadClasses()
    this.toasts = new Map()
    this.seen = new Set()
    this.stacks = new Map()
    this.sizers = new Map()
    this.pending = new Map()
    this.paused = false
    this.watched = new Set()
    this.mores = new Map()
    // A toast opened with "Show more" (`data-lu-paused`, see lib/toast_more.js) holds the timers like the pointer does.
    this.onMore = () => { this.holdOpen(); this.place() }
    this.onEvent = (e) => this.handle(e.detail || {})
    this.el.addEventListener("ledger:toast", this.onEvent)
    this.el.addEventListener("ledger:toast-more", this.onMore)
    this.handleEvent("ledger:toast", (p) => this.handle(p))
    this.aliases = LIVE.map((op) => [`toast:${op}`, (e) => this.handle(Object.assign({}, e.detail, {op}))])
    this.aliases.forEach(([name, fn]) => this.el.addEventListener(name, fn))
    LIVE.forEach((op) => this.handleEvent(`toast:${op}`, (p) => this.handle(Object.assign({}, p, {op}))))
    this.holds = {hover: false, focus: false, expanded: false}
    this.onEnter = () => this.hold("hover", true)
    this.onLeave = () => this.hold("hover", false)
    this.onFocusIn = () => this.hold("focus", true)
    // Focus moving between elements of the same stack (e.g. toast to toast) is not leaving it.
    this.onFocusOut = (e) => { if (!(e.relatedTarget && e.currentTarget.contains(e.relatedTarget))) this.hold("focus", false) }
    this.watch(this.stack())
    this.flash()
    this.startPlacing()
  },

  updated() {
    this.cls = this.loadClasses()
    this.flash()
    this.startPlacing()
  },

  // Anchored placement: only when `data-lu-anchor`, `data-lu-offset-x` or `data-lu-offset-top` is there.
  placing() {
    const d = this.el.dataset
    return !!(d.luAnchor || d.luOffsetX != null || d.luOffsetTop != null)
  },

  startPlacing() {
    if (!this.placing() || this.placer) return this.place()
    this.placer = () => this.place()
    window.addEventListener("resize", this.placer)
    if (typeof MutationObserver !== "undefined") {
      // a bulk bar appearing or going away (`hidden`) moves the bottom stacks
      this.mutations = new MutationObserver(this.placer)
      this.mutations.observe(document.body, {childList: true, subtree: true, attributes: true, attributeFilter: ["hidden", "class", "style"]})
    }
    this.place()
  },

  stopPlacing() {
    if (this.placer) window.removeEventListener("resize", this.placer)
    if (this.mutations) this.mutations.disconnect()
    if (this.resizer) this.resizer.disconnect()
    this.placer = this.mutations = this.resizer = null
  },

  // True when a bulk bar is on screen (not `hidden`, not `display: none`).
  bulkBar() {
    return Array.from(document.querySelectorAll("[data-part=bulk-bar]")).some((b) => {
      if (b.hidden || !b.isConnected) return false
      const cs = getComputedStyle(b)
      return cs.display !== "none" && cs.visibility !== "hidden"
    })
  },

  place() {
    if (!this.placing() || !this.fixed()) return
    const d = this.el.dataset
    const anchor = d.luAnchor ? document.querySelector(d.luAnchor) : null
    if (anchor && typeof ResizeObserver !== "undefined" && this.resizing !== anchor) {
      if (this.resizer) this.resizer.disconnect()
      this.resizer = new ResizeObserver(() => this.place())
      this.resizer.observe(anchor)
      this.resizing = anchor
    }
    const vw = window.innerWidth, vh = window.innerHeight
    const r = anchor ? anchor.getBoundingClientRect() : {left: 0, right: vw, top: 0, bottom: vh, width: vw}
    const ox = d.luOffsetX != null ? Number(d.luOffsetX) : null
    const top = d.luOffsetTop != null ? Number(d.luOffsetTop) : anchor ? 84 : 16
    const edge = ox != null ? ox : anchor ? 24 : 16
    const base = this.bulkBar() ? 92 : anchor ? 24 : 16
    const stacks = [this.stack()].concat(Array.from(this.stacks.values())).filter(Boolean)
    stacks.forEach((st) => {
      const pos = st.dataset.pos || this.cfg().position
      const [h, v] = pos.split("-")
      const s = st.style
      if (h === "center") { s.left = `${r.left + r.width / 2 + (ox || 0)}px`; s.right = "auto" }
      else if (h === "left") { s.left = `${r.left + edge}px`; s.right = "auto" }
      else { s.right = `${vw - r.right + edge}px`; s.left = "auto" }
      if (v === "top") { s.top = `${r.top + top}px`; s.bottom = "auto" }
      else { s.bottom = `${vh - r.bottom + base}px`; s.top = "auto" }
    })
  },

  loadClasses() {
    try { return JSON.parse(this.el.dataset.luCls || "{}") } catch (_) { return {} }
  },

  stack() {
    return this.el.querySelector(":scope > [data-part=toast-stack]")
  },

  destroyed() {
    this.stopPlacing()
    this.el.removeEventListener("ledger:toast", this.onEvent)
    this.el.removeEventListener("ledger:toast-more", this.onMore)
    this.mores.forEach((off) => off())
    this.mores.clear()
    this.sizers.forEach((ro) => ro.disconnect())
    this.sizers.clear()
    this.aliases.forEach(([name, fn]) => this.el.removeEventListener(name, fn))
    this.pending.clear()
    this.watched.forEach((st) => {
      st.removeEventListener("mouseenter", this.onEnter)
      st.removeEventListener("mouseleave", this.onLeave)
      st.removeEventListener("focusin", this.onFocusIn)
      st.removeEventListener("focusout", this.onFocusOut)
    })
    this.toasts.forEach((t) => t.anim && t.anim.cancel())
    this.toasts.clear()
  },

  // The pointer over a stack, or keyboard focus inside it, holds the timers of every toast.
  watch(st) {
    if (!st || this.watched.has(st)) return
    this.watched.add(st)
    st.addEventListener("mouseenter", this.onEnter)
    st.addEventListener("mouseleave", this.onLeave)
    st.addEventListener("focusin", this.onFocusIn)
    st.addEventListener("focusout", this.onFocusOut)
  },

  cfg() {
    const d = this.el.dataset
    return {
      duration: d.luDuration ? Number(d.luDuration) : 5000,
      stack: d.luStack !== "false",
      timer: d.luTimer !== "false",
      invert: d.luInvert === "true",
      persistErrors: d.luPersistErrors === "true",
      closeLabel: d.luCloseLabel || "Close",
      moreLabel: d.luMoreLabel || "Show more",
      lessLabel: d.luLessLabel || "Show less",
      loadingLabel: d.luLoadingLabel || "Loading",
      position: d.pos || "center-bottom",
      statusPosition: d.luStatusPosition || null,
      cardPosition: d.luCardPosition || null,
      maxVisible: d.luMaxVisible ? Number(d.luMaxVisible) : MAX_STACKED,
    }
  },

  // Flash toasts: `data-flash` is a JSON list; each key is shown once while it stays in the flash.
  flash() {
    let list = []
    try { list = JSON.parse(this.el.dataset.luFlash || "[]") } catch (_) { list = [] }
    const keys = new Set()
    list.forEach((t) => {
      const key = t._k || t.id || t.title
      keys.add(key)
      if (!this.seen.has(key)) this.show(t)
    })
    this.seen = keys
  },

  handle(p) {
    switch (p.op || "show") {
      case "show": return this.show(p)
      case "update": return this.update(p.id, p)
      case "dismiss": return this.dismiss(p.id)
      case "clear":
        this.pending.clear()
        return Array.from(this.toasts.keys()).forEach((id) => this.dismiss(id))
    }
  },

  // `progress` is `value` under the name apps use; `message` is the title.
  prep(d) {
    if (d.value == null && d.progress != null) d.value = d.progress
    delete d.progress
    delete d.op
    delete d.replace
    if (d.title == null && d.message != null) d.title = d.message
    // `action` is one action: it goes first in `actions`
    if (d.action != null) {
      if (typeof d.action === "object") d.actions = [d.action].concat(Array.isArray(d.actions) ? d.actions : [])
      delete d.action
    }
    return d
  },

  show(data) {
    data = this.prep(Object.assign({}, data))
    if (!data.id) data.id = "t" + Math.random().toString(36).slice(2, 9)
    // `group`: the same id sent again counts one more event in the toast already open, instead of a new toast
    const open = this.toasts.get(data.id) || this.pending.get(data.id)
    if (data.group && open) data.count = (open.data.count || 1) + 1
    this.render(data)
    return data.id
  },

  // `replace: true` swaps the whole toast (its timer starts again); otherwise only the given options change.
  update(id, changes) {
    // an update's `progress` moves the level (the toast it changes already has a `value`)
    if (changes.value == null && changes.progress != null) changes = Object.assign({}, changes, {value: changes.progress})
    const cur = this.toasts.get(id)
    const wait = this.pending.get(id)
    const base = cur ? cur.data : wait ? wait.data : null
    if (!base) return this.show(Object.assign({}, changes, {id}))
    const next = this.prep(changes.replace ? Object.assign({}, changes, {id}) : Object.assign({}, base, changes))
    if (!changes.replace && changes.message != null && changes.title == null) next.title = changes.message
    if (wait) wait.data = next
    else this.render(next)
  },

  // Where a toast goes: its own `position`, else the one of its format, else the toaster's.
  positionOf(d, fmt, cfg) {
    return d.position || (fmt === "card" ? cfg.cardPosition : fmt === "status" ? cfg.statusPosition : null) || cfg.position
  },

  limit(cfg) {
    return Math.max(1, cfg.stack ? Math.min(cfg.maxVisible, MAX_STACKED) : cfg.maxVisible)
  },

  inView(st) {
    let n = 0
    this.toasts.forEach((t) => { if (t.stack === st) n++ })
    return n
  },

  // A place frees up: the first of the queue that goes to this stack comes in.
  drain(st) {
    const cfg = this.cfg()
    for (const [id, w] of Array.from(this.pending)) {
      if (this.inView(st) >= this.limit(cfg)) return
      if (w.stack !== st) continue
      this.pending.delete(id)
      this.render(w.data)
    }
  },

  stackFor(pos) {
    const base = this.stack()
    const cfg = this.cfg()
    if (!pos || pos === cfg.position || !POSITIONS[pos]) return base
    let st = this.stacks.get(pos)
    if (!st || !st.isConnected) {
      const S = this.cls.stack || {}
      st = document.createElement("div")
      st.dataset.part = "toast-stack"
      st.className = [S.kids, cfg.stack ? (pos.endsWith("top") ? S.top : S.bottom) : ""].join(" ")
      st.dataset.pos = pos
      st.style.cssText = "position:absolute;display:flex;gap:8px;" + POSITIONS[pos] + (this.fixed() ? ";pointer-events:none" : "")
      this.el.appendChild(st)
      this.stacks.set(pos, st)
      this.watch(st)
      this.place()
    }
    return st
  },

  fixed() { return getComputedStyle(this.el).position === "fixed" },

  format(d) {
    if (d.template) return "template"
    if (d.look === "board") return "status"
    if (FORMATS[d.kind]) return d.kind
    if (d.status) return "status"
    const plain = !d.description && !d.aura && d.value == null && !d.steps && actionsOf(d).length < 2
    return plain && STATUS_OF[colorKind(d)] ? "status" : "card"
  },

  // How the pill reads: filling or queue ring while it works, then a dot.
  pillStatus(d) {
    if (d.status) return d.status
    const k = STATUS_OF[colorKind(d)]
    if (k === "err" || k === "warn") return k
    return inCourse(d) ? "run" : k || "ok"
  },

  durationOf(d, cfg, fmt) {
    const done = (d.value != null && d.value >= 100) || (d.steps && d.step >= d.steps)
    if (d.duration != null) return d.duration === "infinity" || d.duration === 0 || d.duration === "0" ? INF : Number(d.duration)
    if (done) return 1600
    const k = colorKind(d)
    const sticky =
      d.template || d.aura === "glow" || inCourse(d) ||
      (fmt === "card" && actionsOf(d).length > 0) ||
      (cfg.persistErrors && (fmt === "card" ? k === "error" || k === "warning" : d.kind === "error"))
    if (sticky) return INF
    return fmt === "status" && actionsOf(d).length > 0 ? ACTION_MS : cfg.duration
  },

  render(d) {
    const cfg = this.cfg()
    const prev = this.toasts.get(d.id)
    const fmt = this.format(d)
    const st = this.stackFor(this.positionOf(d, fmt, cfg))

    // A full stack keeps the toast in the queue (a new one with the id of a queued one replaces it).
    if (!prev && this.inView(st) >= this.limit(cfg)) {
      this.pending.delete(d.id)
      this.pending.set(d.id, {data: d, stack: st})
      return
    }
    this.pending.delete(d.id)
    if (prev && prev.anim) prev.anim.cancel()
    if (prev) this.unfit(prev.el)

    const duration = this.durationOf(d, cfg, fmt)
    const course = inCourse(d)
    // The water in the close button: only when the toast has a timer (`duration` > 0) and it is not turned off (`timer: false`).
    const water = duration !== INF && (d.timer == null ? cfg.timer : d.timer) ? duration : 0
    const el = fmt === "template" ? this.fromTemplate(d) : fmt === "status" ? this.statusEl(d, cfg, duration, water) : this.cardEl(d, cfg, course, water)
    el.dataset.toastId = d.id
    el.dataset.format = fmt
    el.style.pointerEvents = "auto"
    if (!el.style.position) el.style.position = "relative"
    if (fmt !== "template") this.announce(el, d, fmt)
    if (prev && fmt !== "template") this.carry(prev.el, el)

    // Close buttons and actions.
    el.querySelectorAll("[data-toast-dismiss]").forEach((b) => b.addEventListener("click", () => this.dismiss(d.id)))
    ;(fmt === "status" ? actionsOf(d).slice(0, 1) : actionsOf(d)).forEach((a, i) => {
      const b = el.querySelector(`[data-action="${i}"]`)
      if (b) b.addEventListener("click", () => this.act(d, a))
    })

    if (!cfg.stack) el.style.cssText += ";margin:0;transform:none;opacity:1;display:flex"

    if (prev && prev.el.isConnected) {
      if (prev.el.parentNode === st) prev.el.replaceWith(el)
      else { prev.el.remove(); st.prepend(el) }
    } else {
      if (!cfg.stack) st.style.gap = "8px"
      // the newest is the first child: in front of the pile, next to the edge
      st.prepend(el)
    }

    // Count down: the clock is an animation with no visible effect on the toast (pausable, resumes with the time left). What
    // people see of it is the water draining in the close button (CSS, `lu-drain`, the same duration); `pause` holds both.
    let anim = null
    if (duration !== INF) {
      anim = el.animate([{}, {}], {duration, fill: "forwards", easing: "linear"})
      anim.onfinish = () => this.dismiss(d.id)
      if (this.paused) { anim.pause(); this.holdWater(el, true) }
    }
    this.fit(el)
    this.toasts.set(d.id, {el, data: d, anim, stack: st})
    if (prev && this.mores.has(prev.el)) this.mores.get(prev.el)()
    this.mountMore(el)
    if (prev && prev.stack !== st) this.drain(prev.stack)
  },

  // The collapsed pile overlaps the blades by `10px - var(--lu-h)`, so every blade shows a 10px edge whatever the height of the
  // card (title only, with a description, a status pill). `--lu-h` is the card's own height; a resize (a "show more", a font) writes it again.
  fit(el) {
    const set = () => { const h = el.offsetHeight; if (h > 0) el.style.setProperty("--lu-h", `${h}px`) }
    set()
    if (typeof ResizeObserver === "undefined") return
    const ro = new ResizeObserver(set)
    ro.observe(el)
    this.sizers.set(el, ro)
  },

  unfit(el) {
    const ro = this.sizers.get(el)
    if (ro) { ro.disconnect(); this.sizers.delete(el) }
  },

  // What a screen reader gets: an error or a warning interrupts (alert), the rest waits its turn (status).
  announce(el, d, fmt) {
    const k = colorKind(d)
    const urgent = fmt === "status" ? ["err", "warn"].includes(this.pillStatus(d)) : k === "error" || k === "warning"
    el.setAttribute("role", urgent ? "alert" : "status")
    el.setAttribute("aria-live", urgent ? "assertive" : "polite")
    el.setAttribute("aria-atomic", "true")
  },

  // The progress moves from where it was instead of jumping: the new element starts at the old level.
  carry(old, el) {
    ;["toast-fill", "toast-tile-fill"].forEach((part) => {
      const from = old.querySelector(`[data-part=${part}]`)
      const to = el.querySelector(`[data-part=${part}]`)
      if (from && to) {
        const next = to.style.transform
        to.style.transform = from.style.transform
        requestAnimationFrame(() => requestAnimationFrame(() => { to.style.transform = next }))
      }
    })
    const lead = old.querySelector("[data-part=status-toast-lead]")
    const now = el.querySelector("[data-part=status-toast-lead]")
    const was = lead && lead.style.getPropertyValue("--lu-stp")
    const level = now && now.style.getPropertyValue("--lu-stp")
    if (was && level) {
      now.style.setProperty("--lu-stp", was)
      requestAnimationFrame(() => requestAnimationFrame(() => now.style.setProperty("--lu-stp", level)))
    }
    if (typeof el.animate !== "function" || reduced()) return
    // a new message comes up in the same place; the water that became the result fills into the ball
    const from = old.querySelector("[data-part=status-toast-msg]")
    const to = el.querySelector("[data-part=status-toast-msg]")
    if (from && to && from.textContent !== to.textContent) {
      to.animate([{transform: "translateY(60%)", opacity: 0}, {transform: "none", opacity: 1}], {duration: 220, easing: "cubic-bezier(.2,.8,.2,1)"})
    }
    const ball = el.querySelector("[data-part=status-toast-dot]")
    if (lead && ball) ball.animate([{transform: "scale(.7)", opacity: .5}, {transform: "none", opacity: 1}], {duration: 260, easing: "cubic-bezier(.2,.8,.2,1)"})
  },

  // The lines a text is cut in: `clamp` of the toast (default 2; `false`/`0` never), `null` when there is no text.
  linesOf(d, text) {
    if (!text) return null
    const n = d.clamp === false ? 0 : d.clamp == null ? 2 : Number(d.clamp)
    return Number.isInteger(n) && n >= 1 && n <= 6 ? n : null
  },

  moreHtml(lines, cfg, cls, inner) {
    if (!lines) return ""
    return `<button type="button" data-part="toast-more" data-more="${esc(cfg.moreLabel)}" data-less="${esc(cfg.lessLabel)}" aria-expanded="false" class="${cls}">${inner}</button>`
  },

  // `water` (ms) > 0: the toast has a timer; the button draws the time left as water draining in `water` ms (`lu-drain`).
  closeBtn(label, water) {
    const C = this.cls
    if (!(water > 0)) return `<button class="${C.close}" type="button" aria-label="${esc(label)}" data-part="toast-close" data-toast-dismiss>${icon(C, "x", "sm")}</button>`
    return `<button class="${C.close_timer}" type="button" aria-label="${esc(label)}" data-part="toast-close" data-toast-dismiss data-water style="--lu-dur:${Math.round(water)}ms">${icon(C, "x", "sm").replace('class="', `class="${C.close_icon} `)}</button>`
  },

  // `navigate`/`patch` become a LiveView link (the LiveSocket's delegated click on `data-phx-link` handles it,
  // no reload). Only a path of this site is accepted; anything else (`javascript:`, another host) is dropped.
  liveTarget(a) {
    for (const kind of ["navigate", "patch"]) {
      const raw = a[kind]
      if (typeof raw !== "string" || !raw) continue
      if (/[\u0000-\u001f\\]/.test(raw)) continue
      try {
        const u = new URL(raw, window.location.href)
        if (u.origin !== window.location.origin || !/^https?:$/.test(u.protocol)) continue
        return {kind: kind === "navigate" ? "redirect" : "patch", href: u.pathname + u.search + u.hash}
      } catch (_) { /* invalid URL */ }
    }
    return null
  },

  actionsHtml(d, cls, ghostCls) {
    return (d.actions || []).map((a, i) => {
      const live = this.liveTarget(a)
      if (a.dismiss === true && !a.event && !a.js && !a.href && !live) return `<button class="${cls(a)}" type="button" data-part="toast-action" data-toast-dismiss>${esc(a.label)}</button>`
      if (live) return `<a class="${cls(a)}" href="${esc(live.href)}" data-phx-link="${live.kind}" data-phx-link-state="push" data-part="toast-action" data-action="${i}">${esc(a.label)}</a>`
      if (a.href) return `<a class="${cls(a)}" href="${esc(a.href)}" data-part="toast-action" data-action="${i}">${esc(a.label)}</a>`
      return `<button class="${cls(a)}" type="button" data-part="toast-action" data-action="${i}">${esc(a.label)}</button>`
    }).join("")
  },

  act(d, a) {
    const payload = Object.assign({}, a.value || {}, {toast_id: d.id})
    if (a.event) a.target ? this.pushEventTo(a.target, a.event, payload) : this.pushEvent(a.event, payload)
    if (a.js) this.js().exec(typeof a.js === "string" ? a.js : JSON.stringify(a.js))
    if (a.dismiss !== false) this.dismiss(d.id)
  },

  // `look: "board"`: the card of the app boards (icon or dot, title, dimmed description, the action as a link)
  boardEl(d, cfg, status, water) {
    const C = this.cls
    const el = document.createElement("div")
    el.className = C.board
    el.dataset.part = "status-toast"
    el.dataset.look = "board"
    const tone = C["board_" + status] || C.board_ok
    const lead = d.icon
      ? `<svg class="${C.icon} ${C.board_icon} ${tone}" viewBox="0 0 24 24" aria-hidden="true" data-icon="${esc(d.icon)}">${d.icon_shapes || ICONS[d.icon] || ""}</svg>`
      : `<span data-part="status-toast-dot" class="${status === "err" ? C.dot_err : status === "warn" ? C.dot_warn : C.dot_ok}"></span>`
    const desc = d.description ? `<span class="${C.board_desc}">${rich(d.description)}</span>` : ""
    const link = () => C.board_act
    el.innerHTML = `${lead}<span data-part="status-toast-msg" class="${C.board_text}"><span class="${C.board_title}">${rich(d.title)}</span>${desc}</span>${this.actionsHtml({actions: actionsOf(d).slice(0, 1)}, link)}${d.close === true ? this.closeBtn(cfg.closeLabel, water) : ""}`
    return el
  },

  statusEl(d, cfg, duration, water) {
    const C = this.cls
    const status = this.pillStatus(d)
    if (d.look === "board") return this.boardEl(d, cfg, status, water)
    const el = document.createElement("div")
    el.className = C.stoast
    el.dataset.part = "status-toast"
    // with `steps` and no `value`, the water rises with the step (2 of 4 is half full)
    const level = d.value != null ? clamp(d.value) : d.steps && d.step != null ? clamp((d.step / d.steps) * 100) : null
    // the lead of a running toast is water: the level is `--lu-stp` (no level: it fills by itself, `st_auto`)
    const lead = {
      run: `<span data-part="status-toast-lead" class="${level != null ? C.st_set : C.st_auto}"${level != null ? ` style="--lu-stp:${level}%"` : ""}><i data-part="status-toast-liquid" class="${C.st_liquid}"></i></span>`,
      queue: `<span data-part="status-toast-lead" class="${C.st_queue}"></span>`,
      ok: `<span data-part="status-toast-dot" class="${C.ball_ok}"></span>`,
      err: `<span data-part="status-toast-dot" class="${C.ball_err}"></span>`,
      warn: `<span data-part="status-toast-dot" class="${C.ball_warn}"></span>`,
    }[status] || `<span data-part="status-toast-dot" class="${C.ball_ok}"></span>`
    const working = status === "run" || status === "queue"
    const cls = (a) => (a.variant === "ghost" || (working && !a.variant) ? C.act_ghost : C.act)
    const pct = d.value != null && status === "run" ? `<span data-part="status-toast-pct" class="${C.st_pct}">${Math.round(level)}%</span>` : ""
    const step = d.steps && d.step != null && working && d.value == null ? `<span data-part="status-toast-step" class="${C.st_pct}">${Math.min(d.step, d.steps)}/${d.steps}</span>` : ""
    const count = d.count > 1 ? `<span data-part="status-toast-count" class="${C.st_count}">${d.count > 99 ? "99+" : d.count}</span>` : ""
    // `close` wins; otherwise a pill that times out in under 7 s is closable, so it can be dismissed by keyboard.
    // The automatic end of a progress pill (done, 1.6 s) is the exception: it only confirms what was followed.
    const autoDone = d.duration == null && ((d.value != null && d.value >= 100) || (d.steps && d.step >= d.steps))
    const showClose = d.close != null ? d.close === true : duration < MIN_READ_MS && !autoDone
    const lines = this.linesOf(d, d.title)
    el.innerHTML = `${lead}<span data-part="status-toast-msg" class="${C.msg}${lines ? ` ${C.clamp[lines]}` : ""}"${lines ? ` data-clamp="${lines}"` : ""}>${rich(d.title)}</span>${this.moreHtml(lines, cfg, C.more, `<span data-part="toast-more-label">${esc(cfg.moreLabel)}</span>`)}${pct}${step}${count}${this.actionsHtml({actions: actionsOf(d).slice(0, 1)}, cls)}${showClose ? this.closeBtn(cfg.closeLabel, water) : ""}`
    return el
  },

  cardEl(d, cfg, course, water) {
    const C = this.cls
    const ck = colorKind(d)
    const [kname, kicon] = KINDS[ck] || KINDS.neutral
    const color = d.color && COLORS[d.color]
    const invert = d.invert ?? cfg.invert
    const failed = ck === "error" && d.value != null
    const done = (d.value != null && d.value >= 100 && !failed) || (d.steps && d.step >= d.steps)
    const dark = d.color === "dark"
    const inverse = dark || invert
    const surface = failed ? `${C.fail} text-ink` : inverse ? C.dark : C.light
    const hue = done ? "success" : color || kname
    // the 3px bar only for the tones; the neutral kind (its `--c` is the ink) has none and the padding of the other surfaces
    const cls = [C.card, hue === "neutral" ? C.card_flat : C.card_bar, C.colors[hue], surface]

    const spinner = (extra) => `<span data-part="spinner" class="${extra ? C.spinner : C.spinner_tile}" role="status" aria-label="${esc(cfg.loadingLabel)}"></span>`
    // `icon` + progress: the type icon stays and the tile's background fills with the progress (no ring)
    const filling = d.value != null && !done && !failed && !!d.icon
    const tileFill = filling ? `<span data-part="toast-tile-fill" class="${C.tile_fill}" style="transform:scaleY(${Math.max(0, Math.min(1, d.value / 100))})"></span>` : ""
    const tile = d.value != null && !done && !failed ? icon(C, d.icon || "check-circle", "md", d.icon ? d.icon_shapes : null)
      : busy(d) && d.value == null ? spinner(false)
      : icon(C, done ? "check" : kicon || "info", "md")
    const showSpinner = (d.value != null && !done && !failed && !filling) || (d.aura && course && !busy(d) && d.aura !== "glow" && d.aura !== "dual")
    const pct = d.value != null && !failed ? `<span data-part="toast-pct" class="${C.pct}${done ? " text-pos" : ""}">${Math.round(d.value)}%</span>` : ""
    const fill = d.value != null ? `<span data-part="toast-fill" class="${C.fill} ${done ? C.fill_done : C.fill_run}" style="transform:scaleX(${Math.max(0, Math.min(1, d.value / 100))})"></span>` : ""
    const segs = d.steps ? `<div data-part="toast-segs" class="${C.segs}" role="progressbar" aria-label="${esc(String(d.title == null ? "" : d.title).replace(/\*\*/g, ""))}" aria-valuemin="0" aria-valuemax="${d.steps}" aria-valuenow="${Math.min(d.step, d.steps)}">${Array.from({length: d.steps}, (_, i) => `<i data-part="toast-seg" class="${i < d.step ? C.seg_done : i === d.step ? C.seg_cur : C.seg}"></i>`).join("")}</div>` : ""
    const counter = d.steps ? ` <span class="${C.counter}">${Math.min(d.step, d.steps)}/${d.steps}</span>` : ""
    const abtn = (a) => C.buttons[`${a.color === "primary" ? "primary" : a.color === "error" ? "error" : "neutral"}:${a.variant || "outline"}`] || C.buttons["neutral:outline"]
    const closable = d.close != null ? d.close : !course
    const desc = inverse ? C.desc_dark : C.desc_light
    const lines = this.linesOf(d, d.description)
    const html =
      `${fill}<span data-part="toast-tile" class="${C.tile} ${dark ? C.tile_dark : C.tile_light}${filling ? ` ${C.tile_filling}` : ""}">${tileFill}${tile}</span>` +
      `<div data-part="toast-body" class="${C.body}"><b data-part="toast-title" class="${C.title}">${esc(String(d.title == null ? "" : d.title).replace(/\*\*/g, ""))}${counter}</b>${d.description ? `<span data-part="toast-description" class="${desc}${lines ? ` ${C.clamp[lines]}` : ""}"${lines ? ` data-clamp="${lines}"` : ""}>${rich(d.description)}</span>${this.moreHtml(lines, cfg, C.more, `<span data-part="toast-more-label">${esc(cfg.moreLabel)}</span>${icon(C, "chevron-down", "sm").replace(/class="[^"]*"/, `class="${C.more_chevron}"`)}`)}` : ""}${segs}</div>` +
      `${this.actionsHtml(d, lines ? (a) => `${abtn(a)} ${C.actions_hide}` : abtn)}${showSpinner ? spinner(true) : ""}${pct}` +
      `${closable ? this.closeBtn(cfg.closeLabel, water) : ""}`

    const card = document.createElement("div")
    card.className = cls.join(" ")
    card.dataset.part = "toast-card"
    card.innerHTML = html
    if (!d.aura) {
      const wrap = document.createElement("div")
      wrap.className = C.wrap
      wrap.appendChild(card)
      return wrap
    }
    const A = C.aura
    const mode = AURA_MODES[String(d.aura)] || "spin"
    const tone = AURA_TONES[d.aura_color || "assistant"] || "ai"
    const size = d.aura_size || "default"
    const aura = document.createElement("span")
    aura.dataset.part = "toast-aura"
    aura.className = [A.base, A.modes[mode], A.tones[tone], A.widths[size], A.shadow].join(" ")
    aura.appendChild(card)
    return aura
  },

  fromTemplate(d) {
    const tpl = document.getElementById(d.template)
    const src = tpl && tpl.content && tpl.content.firstElementChild
    const el = src ? src.cloneNode(true) : document.createElement("div")
    return el
  },

  // Paused while the pointer is over the stack OR focus is inside it.
  hold(kind, on) {
    this.holds[kind] = on
    this.pause(this.holds.hover || this.holds.focus || this.holds.expanded)
  },

  // True while a toast of this toaster is open (`data-lu-paused`): its timer, and the others', wait for it to close.
  holdOpen() {
    const open = Array.from(this.toasts.values()).some((t) => t.el.isConnected && (t.el.hasAttribute("data-lu-paused") || t.el.querySelector("[data-lu-paused]")))
    this.hold("expanded", open)
  },

  // The "Show more" button of a toast drawn here: hides if the text fits, opens the toast on click.
  mountMore(el) {
    const btn = el.querySelector("[data-part=toast-more]")
    if (!btn) return
    const off = bindMore(btn)
    this.mores.set(el, () => { off(); this.mores.delete(el) })
    syncMore(btn)
  },

  pause(on) {
    if (this.paused === on) return
    this.paused = on
    this.toasts.forEach((t) => {
      if (t.anim) on ? t.anim.pause() : t.anim.play()
      this.holdWater(t.el, on)
    })
  },

  // The water of the close button drains by CSS (`lu-drain`); `--lu-ps` (its `animation-play-state`) holds it with the clock.
  holdWater(el, on) {
    el.querySelectorAll("[data-water]").forEach((b) => b.style.setProperty("--lu-ps", on ? "paused" : "running"))
  },

  dismiss(id) {
    if (this.pending.delete(id)) return
    const t = this.toasts.get(id)
    if (!t) return
    this.toasts.delete(id)
    if (t.anim) t.anim.cancel()
    const el = t.el
    this.unfit(el)
    if (this.mores.has(el)) this.mores.get(el)()
    this.holdOpen()
    if (reduced()) el.remove()
    else {
      el.style.transition = "opacity .2s, transform .2s cubic-bezier(.2,.8,.2,1)"
      el.style.opacity = "0"
      el.style.transform = "translateY(8px) scale(.97)"
      setTimeout(() => el.remove(), 250)
    }
    this.drain(t.stack)
  },
}
