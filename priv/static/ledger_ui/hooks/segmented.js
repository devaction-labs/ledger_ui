// LedgerUI.Segmented: the chosen segment slides without a round trip.
//
// Buttons carry `data-lu-value`; the choice is written to the hidden input (`[data-lu-v]`) or, for
// `radio_group variant="segmented"`, to the radio that precedes each button, and a bubbling
// `input` event runs the form's `phx-change`. A value rendered by the server wins; a patch that
// does not change it keeps the person's choice. The chosen look is drawn from `aria-pressed`
// (Tailwind `aria-pressed:`/`aria-selected:` utilities), so the hook only has to keep that attribute in step.
//
// The slide: while it lasts, a temporary element (absolute, behind the labels: the track is `isolate`) draws the chosen
// surface on its way from the old segment to the new one, and the buttons keep their own background off. At rest there
// is no extra element. A new choice in the middle starts from where the surface is; `prefers-reduced-motion` skips it.
import {reduced} from "../lib/motion.js"

const SLIDE = {duration: 220, easing: "cubic-bezier(.2,.8,.2,1)"} // the pace of the `lu-tab` view transition

export default {
  mounted() {
    this.srv = this.serverValue()
    this.value = this.srv
    this.onClick = (e) => {
      const b = e.target.closest("button[data-lu-value]")
      if (b && this.el.contains(b) && !b.disabled) this.choose(b.dataset.luValue, true)
    }
    this.onKey = (e) => this.key(e)
    this.el.addEventListener("click", this.onClick)
    this.el.addEventListener("keydown", this.onKey)
  },

  updated() {
    const before = this.value
    const sv = this.serverValue()
    if (sv !== this.srv) {
      this.srv = sv
      this.value = sv
    }
    this.apply()
    if (this.value !== before) this.slide(before)
    // a patch in the middle of the slide drops the element the server does not know: put it back, it goes on
    else if (this.thumb && !this.thumb.isConnected) this.el.append(this.thumb)
  },

  destroyed() {
    this.stopSlide()
    this.el.removeEventListener("click", this.onClick)
    this.el.removeEventListener("keydown", this.onKey)
  },

  buttons() { return [...this.el.querySelectorAll("button[data-lu-value]")] },
  radio(b) {
    const p = b.previousElementSibling
    return p && p.matches('input[type="radio"]') ? p : null
  },

  serverValue() {
    const r = this.buttons().map((b) => this.radio(b)).find((r) => r && r.checked)
    if (r) return r.value
    const h = this.el.querySelector("input[data-lu-v]")
    if (h) return h.value
    const on = this.buttons().find((b) => b.getAttribute("aria-pressed") === "true" || b.getAttribute("aria-selected") === "true")
    return on ? on.dataset.luValue : ""
  },

  apply() {
    const btns = this.buttons()
    const focus = btns.find((b) => b.dataset.luValue === this.value && !b.disabled) || btns.find((b) => !b.disabled)
    for (const b of btns) {
      const on = b.dataset.luValue === this.value
      // role="tab" buttons carry aria-selected instead of aria-pressed
      b.setAttribute(b.getAttribute("role") === "tab" ? "aria-selected" : "aria-pressed", String(on))
      b.setAttribute("role", this.radio(b) ? "radio" : b.getAttribute("role") || "")
      if (!b.getAttribute("role")) b.removeAttribute("role")
      b.tabIndex = b === focus ? 0 : -1
      const r = this.radio(b)
      if (r) r.checked = on
    }
    const h = this.el.querySelector("input[data-lu-v]")
    if (h && h.value !== this.value) h.value = this.value
  },

  choose(value, user) {
    if (value === this.value) return
    const before = this.value
    this.value = value
    this.apply()
    this.slide(before)
    if (!user) return
    const h = this.el.querySelector("input[data-lu-v]")
    const radio = this.buttons().map((b) => this.radio(b)).find((r) => r && r.checked)
    const src = radio || h || this.el
    src.dispatchEvent(new Event("input", { bubbles: true }))
    if (radio) radio.dispatchEvent(new Event("change", { bubbles: true }))
    const on = this.el.dataset.luOnChange
    if (on) {
      if (on.startsWith("[")) {
        this.js ? this.js().exec(on) : this.liveSocket.execJS(this.el, on)
      } else {
        let target = this.el.dataset.luTarget
        if (target && /^\d+$/.test(target)) target = parseInt(target, 10)
        const payload = { id: this.el.id, value }
        target ? this.pushEventTo(target, on, payload) : this.pushEvent(on, payload)
      }
    }
  },

  // slides the chosen surface from the segment of `before` (or from where it is now) to the chosen one
  slide(before) {
    const at = this.thumb && this.thumb.isConnected ? this.thumb.getBoundingClientRect() : null
    this.stopSlide()
    const btns = this.buttons()
    const from = btns.find((b) => b.dataset.luValue === before)
    const to = btns.find((b) => b.dataset.luValue === this.value)
    if (!from || !to || typeof to.animate !== "function" || reduced()) return
    const a = at || from.getBoundingClientRect()
    const b = to.getBoundingClientRect()
    if (!a.width || !b.width) return // hidden

    const thumb = document.createElement("span")
    thumb.setAttribute("aria-hidden", "true")
    thumb.style.cssText = "position:absolute;z-index:-1;pointer-events:none;background:var(--lu-bg-panel);box-shadow:var(--lu-shadow-xs)"
    thumb.style.borderRadius = getComputedStyle(to).borderRadius
    thumb.style.height = `${b.height}px`
    this.el.append(thumb)
    const o = thumb.getBoundingClientRect() // its static position: the track needs no `relative`
    const frame = (r) => ({translate: `${r.left - o.left}px ${r.top - o.top}px`, width: `${r.width}px`})

    this.thumb = thumb
    this.anims = btns.map((el) => el.animate({backgroundColor: ["transparent", "transparent"], boxShadow: ["none", "none"]}, SLIDE.duration))
    const move = thumb.animate([frame(a), frame(b)], SLIDE)
    move.onfinish = () => this.stopSlide()
    this.anims.push(move)
  },

  stopSlide() {
    for (const a of this.anims || []) a.cancel()
    this.anims = null
    if (this.thumb) this.thumb.remove()
    this.thumb = null
  },

  key(e) {
    const btns = this.buttons().filter((b) => !b.disabled)
    const i = btns.indexOf(document.activeElement)
    if (i < 0) return
    let next = null
    if (e.key === "ArrowRight" || e.key === "ArrowDown") next = btns[(i + 1) % btns.length]
    else if (e.key === "ArrowLeft" || e.key === "ArrowUp") next = btns[(i - 1 + btns.length) % btns.length]
    else if (e.key === "Home") next = btns[0]
    else if (e.key === "End") next = btns[btns.length - 1]
    if (next) {
      e.preventDefault()
      btns.forEach((b) => (b.tabIndex = b === next ? 0 : -1))
      next.focus()
    }
  },
}
