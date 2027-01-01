// The chosen surface of a control (segmented, tabs, theme_switch) slides from the old choice to the new one.
//
// While it lasts, a temporary `<i>` (absolute, behind the labels) draws the surface on its way and the choices keep
// their own off. At rest there is no extra element. A new choice in the middle starts from where the surface is, and
// `prefers-reduced-motion` skips it. The state is changed by the hook before `run`: the slide only draws.
import {reduced} from "./motion.js"

const SLIDE = {duration: 220, easing: "cubic-bezier(.2,.8,.2,1)"} // the pace of the `lu-tab` view transition
const NO_FILL = {backgroundColor: ["transparent", "transparent"], backgroundImage: ["none", "none"], boxShadow: ["none", "none"]}

// What a chosen element looks like: its fill, or the line drawn by its `::after`. Read it while the element is still
// chosen (a transition would give the colours of the old state). null when it has neither, or when nothing will slide.
export function surfaceOf(el) {
  if (typeof el.animate !== "function" || reduced()) return null
  const own = getComputedStyle(el)
  if (own.backgroundColor !== "rgba(0, 0, 0, 0)" && own.backgroundColor !== "transparent") {
    return {background: own.backgroundColor, shadow: own.boxShadow, radius: own.borderRadius, text: own.color}
  }
  const line = getComputedStyle(el, "::after")
  if (!line.content || line.content === "none" || line.position !== "absolute") return null
  return {background: line.backgroundColor, shadow: "none", radius: line.borderRadius, line: true}
}

const rectOf = (el, line) => {
  const r = el.getBoundingClientRect()
  if (!line) return {left: r.left, top: r.top, width: r.width, height: r.height}
  const s = getComputedStyle(el, "::after")
  const px = (v) => parseFloat(v) || 0
  return {left: r.left + el.clientLeft + px(s.left), top: r.top + el.clientTop + px(s.top), width: px(s.width), height: px(s.height)}
}

export class Slide {
  // `surface`: {background, shadow, radius, line}, CSS values (the radius of `to` when missing). With `text` (the
  // colour of a chosen label) the labels of `was`, the element left, and `to` change colour with the surface. `from` is an element, or the rect measured (`rect()`)
  // before the change when the surface is a line, which only the chosen element has.
  run({host, items, from, to, was, surface}) {
    const at = this.active() ? rectOf(this.thumb) : null
    this.stop()
    if (!from || !to || from === to || !surface || typeof to.animate !== "function" || reduced()) return
    const a = at || (from.nodeType ? rectOf(from) : from)
    const b = rectOf(to, surface.line)
    if (!a.width || !b.width) return // hidden

    const thumb = document.createElement("i")
    thumb.setAttribute("aria-hidden", "true")
    thumb.style.cssText = "position:absolute;z-index:-1;pointer-events:none"
    thumb.style.background = surface.background
    thumb.style.boxShadow = surface.shadow
    thumb.style.borderRadius = surface.radius || getComputedStyle(to).borderRadius
    this.host = host
    this.surface = surface
    this.thumb = thumb
    this.hold()
    // Its static position (the host needs no `relative`) moves with its size in a centred or end-aligned host, so it is
    // measured at the size of each frame.
    const frame = (r) => {
      const size = {width: `${r.width}px`, height: `${r.height}px`}
      Object.assign(thumb.style, size)
      const o = thumb.getBoundingClientRect()
      return {translate: `${r.left - o.left}px ${r.top - o.top}px`, ...size}
    }

    this.anims = surface.line
      ? [to.animate({opacity: [0, 0]}, {duration: SLIDE.duration, pseudoElement: "::after"})]
      : items.map((el) => el.animate(NO_FILL, SLIDE.duration))
    if (surface.text && was) {
      const off = getComputedStyle(was).color
      this.anims.push(to.animate({color: [off, surface.text]}, SLIDE), was.animate({color: [surface.text, off]}, SLIDE))
    }
    const frames = [frame(a), frame(b)]
    const move = thumb.animate(frames, SLIDE)
    move.onfinish = () => this.stop()
    this.anims.push(move)
  }

  rect(el, surface) { return rectOf(el, surface && surface.line) }

  active() { return !!(this.thumb && this.thumb.isConnected) }

  // After a patch: it drops what the server does not know (the element, the inline style). Put it back, the slide goes on.
  hold() {
    if (!this.thumb) return
    this.host.style.isolation = "isolate" // the surface stays between the host's background and the labels
    if (!this.thumb.isConnected) this.host.append(this.thumb)
  }

  stop() {
    for (const a of this.anims || []) a.cancel()
    this.anims = null
    if (this.thumb) {
      this.thumb.remove()
      this.host.style.isolation = ""
    }
    this.thumb = this.host = this.surface = null
  }
}
