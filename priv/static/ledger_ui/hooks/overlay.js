// LedgerUI.Overlay: modal, drawer and command palette.
//
// The root element carries `data-lu-overlay`, `data-lu-kind` ("modal" | "drawer" | "palette") and the
// other `data-lu-*` settings rendered by the components. The state is the class `open` (what
// LedgerUI.open/close/toggle change); this hook reacts to it: mirrors it in `data-state`
// ("open" | "closing" | "closed", the utilities of the component show/hide from it, never an inline
// `display`), plays the open / close animation, traps the focus, closes on Esc / backdrop, returns
// the focus, locks the page's scroll and runs on_open / on_close.

import {stickAttr, stickClass} from "../lib/keep.js"
import {reduced} from "../lib/motion.js"
import {norm} from "../lib/text.js"

const stack = []
let locks = 0
let savedOverflow = ""
let listening = false

const FOCUSABLE =
  "a[href],button:not([disabled]),input:not([disabled]):not([type=hidden]),select:not([disabled])," +
  "textarea:not([disabled]),[tabindex]:not([tabindex='-1']),summary,[contenteditable='true']"

// what an Enter does not "press"
const FIELD =
  "input:not([type=button]):not([type=submit]):not([type=reset]):not([type=image]),select,textarea," +
  "[contenteditable='true'],[role=combobox]"


function lock() {
  if (locks++ === 0) {
    savedOverflow = document.documentElement.style.overflow
    document.documentElement.style.overflow = "hidden"
  }
}

function unlock() {
  if (locks > 0 && --locks === 0) document.documentElement.style.overflow = savedOverflow
}

function onKeydown(e) {
  const top = stack[stack.length - 1]
  if (!top) return
  if (e.key === "Escape") {
    if (!top.preventClose) {
      e.preventDefault()
      e.stopPropagation()
      top.close()
    }
  } else if (e.key === "Tab") {
    top.trap(e)
  }
}

function listen() {
  if (listening) return
  document.addEventListener("keydown", onKeydown, true)
  listening = true
}

const visible = (el) => el.offsetParent !== null || el === document.activeElement

// Motion tokens. Panels move with the individual `translate` / `scale` properties and opacity
// (compositor friendly, and they compose with the panel's own `transform`, e.g. the page modal's
// translate(-50%, -50%)); the backdrop fades.
// The values are the vitrine's (design/vitrine/assets/live.css): the backdrop fades in .22s; the
// drawer leaves in .32s; the modal's opacity takes .2s (ease) and its transform .28s, on the same
// curve in both directions (leaving mirrors entering).
const EASE_OUT = "cubic-bezier(.2,.8,.2,1)"
// A drawer coming in: EASE_OUT does two thirds of a 500px way in the first 60ms, so the panel seems to appear instead
// of sliding. This curve starts slower and lands as softly.
const EASE_DRAWER = "cubic-bezier(.35,.2,.1,1)"
const DRAWER_IN_MS = 420
const BACKDROP_MS = 220
const FADE_MS = 200
const REST = {translate: "0 0", scale: "1", opacity: 1}

// The modal card's start frame per `animation` (the end frame is the resting state). Mirrors the
// vitrine demos: fade (opacity only), scale (from .9, grows from `origin`), shift-down / shift-up
// (22px), sheet (slides up from below its own height).
const CARD_ANIM = {
  fade: () => ({from: {opacity: 0}}),
  scale: (o) => ({from: {opacity: 0, scale: ".9"}, origin: o}),
  "shift-down": () => ({from: {opacity: 0, translate: "0 -22px"}}),
  "shift-up": () => ({from: {opacity: 0, translate: "0 22px"}}),
  sheet: () => ({from: {translate: "0 105%"}}),
}

export default {
  mounted() {
    this.isOpen = false
    this.readConfig()
    this.serverOpen = this.attr("open")
    this.observer = new MutationObserver(() => this.sync())
    this.observer.observe(this.el, {attributes: true, attributeFilter: ["class"]})
    this.onClick = (e) => {
      if (e.target === this.el && !this.preventClose && this.overlay) this.close()
    }
    this.el.addEventListener("click", this.onClick)
    if (this.kind === "palette") this.paletteInit()
    // Open on mount: drawn in place when it came with the page, but one the server has just put on a page that was
    // already there (`:if={@order} open`) comes in like any other.
    this.enters = this.onLivePage()
    if (this.el.classList.contains("open")) {
      this.sync(true)
    } else if (this.attr("open") === "true" || this.state() === "open") {
      // open from the start: the class is sticky (LiveView puts it back after a patch)
      stickClass(this, this.el, "open", true)
      this.isOpen = true
      this.opened(true)
    } else {
      this.setState("closed")
    }
  },

  updated() {
    this.readConfig()
    const s = this.attr("open")
    if (s !== this.serverOpen) {
      this.serverOpen = s
      stickClass(this, this.el, "open", s === "true")
      this.sync()
    }
    if (this.kind === "palette") this.paletteUpdated()
  },

  destroyed() {
    this.cancelClose()
    this.cancelAnim(this.inAnims)
    this.observer && this.observer.disconnect()
    this.el.removeEventListener("click", this.onClick)
    if (this.isOpen) this.release()
    if (this.kind === "palette") this.paletteDestroyed()
  },

  // LiveView sets `phx-connected` on a view after its first patch, hooks included: a hook that mounts and finds it
  // there came later. An overlay in a portal is outside its view: the page's main view answers for it.
  onLivePage() {
    const view = this.el.closest("[data-phx-session]") || document.querySelector("[data-phx-main]")
    return !!view && view.classList.contains("phx-connected")
  },

  attr(name) {
    return this.el.getAttribute("data-lu-" + name)
  },

  state() {
    return this.el.getAttribute("data-state")
  },

  setState(v) {
    // sticky: a patch keeps what the hook decided ("closing" while the animation plays)
    if (this.state() !== v) stickAttr(this, this.el, "data-state", v)
  },

  readConfig() {
    this.kind = this.attr("kind")
    this.preventClose = this.attr("prevent-close") === "true"
    this.lockScroll = this.attr("lock-scroll") === "true"
    this.overlay = this.attr("overlay") !== "false"
    this.panel = this.el.firstElementChild
  },

  fire(name, payload = {}) {
    const v = this.attr(name)
    if (v == null || v === "") return
    if (v.startsWith("[")) {
      const ls = this.liveSocket || window.liveSocket
      ls && ls.execJS(this.el, v)
    } else {
      const data = {id: this.el.id, ...payload}
      const target = this.attr("target")
      if (target) this.pushEventTo(target, v, data)
      else this.pushEvent(v, data)
    }
  },

  controls(on) {
    for (const t of document.querySelectorAll(`[aria-controls="${CSS.escape(this.el.id)}"]`))
      t.setAttribute("aria-expanded", String(on))
  },

  close() {
    stickClass(this, this.el, "open", false)
    this.sync()
  },

  sync(initial = false) {
    const open = this.el.classList.contains("open")
    if (open === this.isOpen) return
    this.isOpen = open
    open ? this.opened(initial) : this.closed()
  },

  opened(initial) {
    const snap = this.closing ? this.snapshot() : null
    this.cancelClose()
    this.setState("open")
    this.returnTo = document.activeElement
    this.locked = this.lockScroll
    if (this.locked) lock()
    stack.push(this)
    listen()
    this.controls(true)
    if (!initial || this.enters) this.animate(snap)
    this.focusInitial()
    if (this.kind === "palette") this.paletteOpened()
    if (!initial) this.fire("on-open")
  },

  closed() {
    this.release()
    const snap = this.inAnims && this.inAnims.some((a) => a.playState === "running") ? this.snapshot() : null
    this.cancelAnim(this.inAnims)
    this.inAnims = null
    this.animateClose(snap)
    this.controls(false)
    const t = this.returnTo
    this.returnTo = null
    if (t && t.isConnected && typeof t.focus === "function") t.focus({preventScroll: true})
    this.fire("on-close")
  },

  release() {
    const i = stack.indexOf(this)
    if (i >= 0) stack.splice(i, 1)
    if (this.locked) unlock()
    this.locked = false
  },

  // Start frame of the panel (the resting state is the end frame; leaving plays it backwards) and
  // its timings. null = the panel itself does not move (the backdrop still fades).
  panelMotion() {
    if (this.kind === "drawer") {
      const side = this.panel.getAttribute("data-lu-side") || "right"
      const from = {left: "calc(-100% - 24px) 0", right: "calc(100% + 24px) 0", bottom: "0 105%"}[side]
      return {from: {translate: from}, enter: DRAWER_IN_MS, leave: 320, ease: EASE_DRAWER}
    }
    const spec = (CARD_ANIM[this.attr("animation")] || CARD_ANIM.fade)(this.attr("origin") || "center", this.panel)
    if (spec.origin) this.panel.style.transformOrigin = spec.origin
    const sheet = this.attr("animation") === "sheet"
    return {from: spec.from, enter: 280, leave: 280, fade: sheet ? 0 : FADE_MS}
  },

  // The frame an interrupted animation is at, so reversing (close during open, reopen during
  // close) continues from where the panel is instead of jumping.
  snapshot() {
    const anims = [...(this.inAnims || []), ...(this.outAnims || [])]
    if (!anims.length || !this.panel) return null
    const cs = getComputedStyle(this.panel)
    return {translate: cs.translate, scale: cs.scale, opacity: cs.opacity, bd: getComputedStyle(this.el).backgroundColor}
  },

  // Backdrop: the root's own background (and blur) fades; the panel is not affected.
  backdropKeyframes() {
    const cs = getComputedStyle(this.el)
    const bg = cs.backgroundColor
    const blur = cs.backdropFilter && cs.backdropFilter !== "none" ? cs.backdropFilter : null
    if (bg === "rgba(0, 0, 0, 0)" && !blur) return null
    const off = {backgroundColor: "rgba(0, 0, 0, 0)"}
    const on = {backgroundColor: bg}
    if (blur) {
      off.backdropFilter = "blur(0px)"
      on.backdropFilter = blur
    }
    return [off, on]
  },

  // The panel's frames: the opacity (`m.fade` ms, default ease) and the translate / scale (`ms`,
  // EASE_OUT) are separate animations, as the vitrine's `transition: opacity .2s, transform .28s`.
  movePanel(a, b, m, ms, fill, ease = EASE_OUT) {
    const opts = (duration, easing) => ({duration, easing, ...(fill ? {fill} : {})})
    const pick = (o, keys) => Object.fromEntries(keys.filter((k) => k in o).map((k) => [k, o[k]]))
    if (!m.fade || !("opacity" in a && "opacity" in b)) return [this.panel.animate([a, b], opts(ms, ease))]
    const out = [this.panel.animate([{opacity: a.opacity}, {opacity: b.opacity}], opts(m.fade, "ease"))]
    const [ta, tb] = [pick(a, ["translate", "scale"]), pick(b, ["translate", "scale"])]
    if (Object.keys(ta).length && Object.keys(tb).length) out.push(this.panel.animate([ta, tb], opts(ms, EASE_OUT)))
    return out
  },

  animate(snap) {
    this.cancelAnim(this.inAnims)
    this.inAnims = null
    if (reduced() || !this.panel || !this.el.animate) return
    const anims = []
    const bd = this.backdropKeyframes()
    if (bd) {
      if (snap) bd[0].backgroundColor = snap.bd
      anims.push(this.el.animate(bd, {duration: BACKDROP_MS, easing: "ease"}))
    }
    const m = this.panelMotion()
    if (m) {
      const from = snap ? {translate: snap.translate, scale: snap.scale, opacity: snap.opacity} : m.from
      anims.push(...this.movePanel(from, REST, m, m.enter, null, m.ease))
    }
    this.inAnims = anims
  },

  // Leaving: `data-state="closing"` keeps the element on screen while the reverse animation plays,
  // then "closed" hides it (CSS). Without animation (reduced motion) it hides at once. A timeout
  // backs up the animation events (hidden tab, cancelled animation).
  animateClose(snap) {
    this.cancelClose()
    if (reduced() || !this.panel || !this.el.animate || !this.el.isConnected) {
      this.setState("closed")
      return
    }
    this.closing = true
    this.setState("closing")
    const anims = []
    const m = this.panelMotion()
    const bd = this.backdropKeyframes()
    if (bd) {
      const frames = [...bd].reverse()
      if (snap) frames[0] = {...frames[0], backgroundColor: snap.bd}
      anims.push(this.el.animate(frames, {duration: BACKDROP_MS, easing: "ease", fill: "forwards"}))
    }
    if (m) {
      const to = m.from
      anims.push(...this.movePanel(snap ? {translate: snap.translate, scale: snap.scale, opacity: snap.opacity} : REST, to, m, m.leave, "forwards"))
    }
    this.outAnims = anims
    const ms = Math.max(BACKDROP_MS, m ? m.leave : 0)
    clearTimeout(this.closeTimer)
    this.closeTimer = setTimeout(() => this.finishClose(), ms + 80)
    Promise.all(anims.map((a) => a.finished)).then(
      () => this.finishClose(),
      () => {},
    )
  },

  finishClose() {
    if (!this.closing) return
    this.cancelClose()
    if (!this.isOpen) this.setState("closed")
  },

  cancelAnim(anims) {
    if (anims) for (const a of anims) a.cancel()
  },

  cancelClose() {
    this.closing = false
    clearTimeout(this.closeTimer)
    const anims = this.outAnims
    this.outAnims = null
    this.cancelAnim(anims)
  },

  focusables() {
    return Array.from(this.panel.querySelectorAll(FOCUSABLE)).filter(visible)
  },

  focusInitial() {
    let target = null
    if (this.kind === "palette") target = this.panel.querySelector("[data-part='palette-input']")
    if (this.kind === "drawer") target = this.drawerFocus()
    target = target || this.panel.querySelector("[autofocus]")
    if (!target) {
      const list = this.focusables()
      target = list.find((el) => !(el.getAttribute("data-part") || "").endsWith("close")) || list[0] || this.panel
    }
    target.focus({preventScroll: true})
    // the place asked for can be there and not take the focus (a disabled field): the dialog has to have it
    if (!this.panel.contains(document.activeElement)) this.panel.focus({preventScroll: true})
  },

  // A sheet must not open on an action of its header (an Enter would run it): the place asked for in
  // `initial_focus`, else `autofocus`, else the first field, else the panel. A bare drawer (a menu) has none of it
  // and goes on to its first link.
  drawerFocus() {
    const ask = this.el.getAttribute("data-lu-initial-focus")
    let el = null
    if (ask === "panel") return this.panel
    if (ask === "title") {
      el = document.getElementById(this.el.id + "-title")
      if (el && !el.hasAttribute("tabindex")) stickAttr(this, el, "tabindex", "-1")
    } else if (ask === "close") el = this.panel.querySelector("[data-part$='-close']")
    else if (ask) el = this.panel.querySelector(ask)
    if (el) return el
    if (!this.panel.querySelector("[data-part='drawer-header'],[data-part='drawer-body'],[data-part='drawer-footer']")) return null
    return this.panel.querySelector("[autofocus]") || this.focusables().find((f) => f.matches(FIELD)) || this.panel
  },

  trap(e) {
    const list = this.focusables()
    if (list.length === 0) {
      e.preventDefault()
      this.panel.focus()
      return
    }
    const first = list[0]
    const last = list[list.length - 1]
    const active = document.activeElement
    if (!this.panel.contains(active)) {
      e.preventDefault()
      first.focus()
    } else if (e.shiftKey && (active === first || active === this.panel)) {
      e.preventDefault()
      last.focus()
    } else if (!e.shiftKey && active === last) {
      e.preventDefault()
      first.focus()
    }
  },

  // ---------------------------------------------------------------- command palette

  paletteInit() {
    this.pActive = -1
    this.pScope = null
    this.pTimer = null
    this.pTyped = false
    this.onPInput = () => {
      this.pTyped = true
      this.pActive = -1
      this.paletteFilter()
      this.paletteSearch()
    }
    this.onPClick = (e) => {
      const chip = e.target.closest("[data-part='palette-scope']")
      if (chip && this.el.contains(chip)) {
        this.paletteScope(chip.getAttribute("data-lu-scope"))
        this.input && this.input.focus()
        return
      }
      const item = e.target.closest("[data-part='palette-item']")
      if (!item || !this.el.contains(item)) return
      if (item.hasAttribute("data-lu-assistant")) {
        this.fire("on-assistant", {query: this.input.value})
        this.close()
      } else {
        this.fire("on-select", {value: item.getAttribute("data-lu-value"), new_tab: e.ctrlKey || e.metaKey})
        this.close()
      }
    }
    this.onPMove = (e) => {
      const item = e.target.closest("[data-part='palette-item']")
      if (!item || !this.el.contains(item)) return
      const i = this.pItems().indexOf(item)
      if (i >= 0 && i !== this.pActive) {
        this.pTyped = true
        this.pSetActive(i)
      }
    }
    this.onPKey = (e) => {
      if (e.target !== this.input) return
      const n = this.pVisible().length
      if (e.key === "ArrowDown" || e.key === "ArrowUp") {
        e.preventDefault()
        this.pTyped = true
        if (n) {
          const down = e.key === "ArrowDown"
          this.pSetActive(down ? (this.pActive < 0 ? 0 : (this.pActive + 1) % n) : this.pActive <= 0 ? n - 1 : this.pActive - 1)
        }
      } else if (e.key === "Enter") {
        const row = this.pVisible()[this.pActive] || this.assistantRow()
        if (row && !row.hidden) {
          e.preventDefault()
          row.dispatchEvent(
            new MouseEvent("click", {bubbles: true, cancelable: true, ctrlKey: e.ctrlKey, metaKey: e.metaKey}),
          )
        }
      }
    }
    this.onShortcut = (e) => {
      const sc = this.attr("shortcut")
      if (!sc) return
      const parts = sc.split("+")
      const key = parts[parts.length - 1].toLowerCase()
      const mod = parts.includes("Mod") ? e.ctrlKey || e.metaKey : true
      if (mod && e.key.toLowerCase() === key && !e.altKey && !e.shiftKey) {
        e.preventDefault()
        stickClass(this, this.el, "open", !this.isOpen)
        this.sync()
      }
    }
    this.el.addEventListener("input", this.onPInput)
    this.el.addEventListener("click", this.onPClick)
    this.el.addEventListener("pointermove", this.onPMove)
    this.el.addEventListener("keydown", this.onPKey)
    document.addEventListener("keydown", this.onShortcut)
    this.paletteDecorate()
  },

  paletteDestroyed() {
    this.el.removeEventListener("input", this.onPInput)
    this.el.removeEventListener("click", this.onPClick)
    this.el.removeEventListener("pointermove", this.onPMove)
    this.el.removeEventListener("keydown", this.onPKey)
    document.removeEventListener("keydown", this.onShortcut)
    clearTimeout(this.pTimer)
  },

  paletteUpdated() {
    this.paletteDecorate()
    // `defer_items`: rebuild the rows only when the palette is open (otherwise on its next opening)
    if (this.isOpen) this.paletteBuild()
    this.paletteFilter()
  },

  paletteOpened() {
    this.pTyped = false
    this.paletteBuild()
    this.input.value = this.attr("query") || ""
    const first = this.el.querySelector("[data-part='palette-scope']")
    this.pScope = first ? first.getAttribute("data-lu-scope") : null
    this.paletteChips()
    this.paletteFilter()
    this.input.focus({preventScroll: true})
  },

  paletteDecorate() {
    this.input = this.el.querySelector("[data-part='palette-input']")
    this.list = this.el.querySelector("[data-part='palette-list']")
    if (!this.input || !this.list) return
    // The server renders the roles (dialog, combobox, listbox, option), ids and aria-controls.
    this.input.setAttribute("autocomplete", "off")
    this.input.setAttribute("spellcheck", "false")
    // Static previews (inline/bare) never get here; if a row has no id, give it one.
    this.pItems().forEach((el, i) => {
      if (!el.id) el.id = this.el.id + "-opt-" + i
    })
  },

  // `defer_items`: the server sends no rows. `[data-part=palette-data]` holds the items as compact
  // JSON (the `script[data-part=palette-items]`), the row classes (`data-lu-c-*`) and one <template data-lu-icon> (the shapes) per
  // distinct icon; the rows are built here, in the same markup the server renders, when the palette
  // opens (and again when the JSON changes, e.g. `on_search` results). The list is `phx-update="ignore"`.
  paletteBuild() {
    const data = this.el.querySelector("[data-part='palette-data']")
    if (!data || !this.list) return
    const src = data.querySelector("script[data-part='palette-items']")
    const json = src ? src.textContent : ""
    if (json === this.pBuilt) return
    let payload
    try {
      payload = JSON.parse(json)
    } catch (_) {
      return
    }
    this.pBuilt = json
    const cls = (k) => data.getAttribute("data-lu-c-" + k) || ""
    // an icon template holds only the shapes: the <svg> is a clone of the search field's (same class and viewBox)
    const proto = this.el.querySelector("[data-part='palette-search'] svg")
    const icon = (name) => {
      for (const t of data.querySelectorAll("template[data-lu-icon]")) {
        if (t.getAttribute("data-lu-icon") !== name) continue
        const svg = proto
          ? proto.cloneNode(false)
          : document.createElementNS("http://www.w3.org/2000/svg", "svg")
        if (!proto) svg.setAttribute("viewBox", "0 0 24 24")
        svg.setAttribute("data-icon", name)
        svg.innerHTML = t.innerHTML
        return svg
      }
      return null
    }
    const span = (part, className, text) => {
      const el = document.createElement("span")
      el.setAttribute("data-part", part)
      el.className = className
      if (text != null) el.textContent = text
      return el
    }
    const frag = document.createDocumentFragment()
    for (const it of payload.r || []) {
      if (it.g) {
        const h = document.createElement("div")
        h.setAttribute("data-part", "palette-label")
        h.className = cls("label")
        h.setAttribute("role", "presentation")
        h.textContent = it.g
        frag.appendChild(h)
      }
      const link = it.n != null || it.p != null || it.h != null
      const row = document.createElement(link ? "a" : "button")
      if (!link) row.setAttribute("type", "button")
      else {
        row.setAttribute("href", it.n != null ? it.n : it.p != null ? it.p : it.h)
        if (it.n != null) {
          row.setAttribute("data-phx-link", "redirect")
          row.setAttribute("data-phx-link-state", "push")
        } else if (it.p != null) {
          row.setAttribute("data-phx-link", "patch")
          row.setAttribute("data-phx-link-state", "push")
        }
      }
      row.setAttribute("data-part", "palette-item")
      row.className = cls("item")
      row.setAttribute("role", "option")
      row.setAttribute("data-lu-value", it.v != null ? it.v : it.l)
      if (it.sc != null) row.setAttribute("data-lu-scope", it.sc)
      if (it.kw != null) row.setAttribute("data-lu-keywords", it.kw)
      if (it.st) row.setAttribute("style", it.st)
      if (it.i) {
        const svg = icon(it.i)
        svg && row.appendChild(svg)
      } else if (it.a) {
        const av = span("palette-avatar", cls("avatar") + (it.a[1] ? "" : " bg-sunken"), it.a[0])
        if (it.a[1]) av.setAttribute("style", "background:" + it.a[1])
        row.appendChild(av)
      }
      row.appendChild(document.createTextNode(it.l))
      if (it.s) row.appendChild(span("palette-sub", cls("sub"), it.s))
      if (it.k || it.c != null) {
        const keys = span("palette-keys", cls("keys"))
        for (const k of it.k || []) {
          const kbd = document.createElement("kbd")
          kbd.setAttribute("data-part", "palette-kbd")
          kbd.className = cls("kbd")
          kbd.textContent = k
          keys.appendChild(kbd)
        }
        if (it.c != null) keys.appendChild(span("palette-count", cls("count"), String(it.c)))
        row.appendChild(keys)
      }
      frag.appendChild(row)
    }
    if (payload.a) {
      const a = payload.a
      const row = document.createElement("button")
      row.setAttribute("type", "button")
      row.setAttribute("data-part", "palette-item")
      row.className = cls("item")
      row.setAttribute("role", "option")
      row.hidden = true
      row.setAttribute("data-lu-assistant", "")
      row.setAttribute("data-lu-label", a.l || "")
      const svg = a.i && icon(a.i)
      svg && row.appendChild(svg)
      row.appendChild(document.createTextNode(a.l || ""))
      if (a.s) row.appendChild(span("palette-sub", cls("sub"), a.s))
      frag.appendChild(row)
    }
    this.list.replaceChildren(frag)
    this.pActive = -1
    this.paletteDecorate()
  },

  pItems() {
    return Array.from(this.list.querySelectorAll(":scope > [data-part='palette-item']:not([data-lu-assistant])"))
  },

  assistantRow() {
    return this.list.querySelector(":scope > [data-lu-assistant]")
  },

  pVisible() {
    return this.pItems().filter((el) => !el.hidden)
  },

  paletteScope(value) {
    this.pScope = value
    this.paletteChips()
    this.paletteFilter()
    this.paletteSearch()
  },

  paletteChips() {
    for (const chip of this.el.querySelectorAll("[data-part='palette-scope']")) {
      const on = chip.getAttribute("data-lu-scope") === this.pScope
      chip.classList.toggle("on", on)
      chip.setAttribute("aria-pressed", String(on))
    }
  },

  paletteSearch() {
    const ev = this.attr("on-search")
    if (!ev) return
    clearTimeout(this.pTimer)
    this.pTimer = setTimeout(
      () => this.fire("on-search", {query: this.input.value, scope: this.pScope}),
      parseInt(this.attr("debounce") || "200", 10),
    )
  },

  paletteFilter() {
    if (!this.list) return
    const q = norm(this.input.value.trim())
    const server = !!this.attr("on-search")
    const scope = this.pScope
    let anyVisible = false
    for (const item of this.pItems()) {
      const scopeOk = !scope || scope === "all" || item.getAttribute("data-lu-scope") === scope
      const textOk = server || !q || norm(item.textContent + " " + (item.getAttribute("data-lu-keywords") || "")).includes(q)
      const show = scopeOk && textOk
      item.hidden = !show
      anyVisible = anyVisible || show
    }
    // Group headings follow the rows under them.
    let label = null
    let shown = false
    const flush = () => label && (label.hidden = !shown)
    for (const el of this.list.children) {
      if (el.getAttribute("data-part") === "palette-label") {
        flush()
        label = el
        shown = false
      } else if (el.getAttribute("data-part") === "palette-item" && !el.hasAttribute("data-lu-assistant")) {
        shown = shown || !el.hidden
      }
    }
    flush()

    const assistant = this.assistantRow()
    const always = this.attr("assistant-mode") === "always"
    const showAssistant = assistant && q && (!anyVisible || always)
    if (assistant) {
      assistant.hidden = !showAssistant
      const tpl = assistant.getAttribute("data-lu-label") || ""
      for (const n of assistant.childNodes) {
        if (n.nodeType === 3 && n.textContent.trim()) n.textContent = tpl.replace("%{query}", this.input.value)
      }
    }
    let empty = this.list.querySelector(":scope > [data-lu-empty-el]")
    if (!empty) {
      empty = document.createElement("div")
      empty.setAttribute("data-lu-empty-el", "")
      empty.style.cssText = "padding:12px 14px;font-size:13px;line-height:18px;color:var(--lu-muted)"
      this.list.appendChild(empty)
    }
    empty.textContent = this.attr("empty") || ""
    empty.hidden = anyVisible || !!showAssistant

    const rows = this.pVisible()
    const highlight = this.attr("highlight") !== "typed" || this.pTyped
    this.pSetActive(rows.length && highlight ? Math.min(Math.max(this.pActive, 0), rows.length - 1) : -1, false)
    if (this.pActive >= 0 && this.pActive >= rows.length) this.pSetActive(0, false)
  },

  pSetActive(i, scroll = true) {
    const rows = this.pVisible()
    this.pActive = i
    for (const el of this.pItems()) {
      el.removeAttribute("data-lu-hl")
      el.removeAttribute("aria-selected")
    }
    const row = rows[i]
    if (row) {
      row.setAttribute("data-lu-hl", "")
      row.setAttribute("aria-selected", "true")
      this.input.setAttribute("aria-activedescendant", row.id)
      if (scroll) row.scrollIntoView({block: "nearest"})
    } else {
      this.input.removeAttribute("aria-activedescendant")
    }
  },
}
