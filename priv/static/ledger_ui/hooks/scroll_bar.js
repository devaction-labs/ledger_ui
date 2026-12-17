// LedgerUI.ScrollBar: marks `data-scrolled` on its element while the container that scrolls it is scrolled past 0,
// and takes it off when it is back at the top. The element (the bar of the page of `layout="midone"`) draws the
// change with `data-scrolled:` utilities; the hook writes no style.
// The container is `data-lu-scroll` (a CSS selector, looked up in the document) or, without it, the nearest ancestor
// that scrolls on the y axis (`overflow-y` auto, scroll or overlay), or the window when there is none.
import {stickAttr} from "../lib/keep.js"

const SCROLLS = /(auto|scroll|overlay)/

function container(el) {
  const sel = el.getAttribute("data-lu-scroll")
  if (sel) return document.querySelector(sel) || window
  for (let n = el.parentElement; n && n !== document.body && n !== document.documentElement; n = n.parentElement) {
    if (SCROLLS.test(window.getComputedStyle(n).overflowY)) return n
  }
  return window
}

export default {
  mounted() {
    this.raf = null
    this.on = false
    this.target = container(this.el)
    this.onScroll = () => {
      if (this.raf) return
      this.raf = requestAnimationFrame(() => { this.raf = null; this.check() })
    }
    this.target.addEventListener("scroll", this.onScroll, {passive: true})
    this.check()
  },
  updated() { this.mark(this.on) },
  destroyed() {
    this.target && this.target.removeEventListener("scroll", this.onScroll)
    if (this.raf) cancelAnimationFrame(this.raf)
  },
  top() {
    const t = this.target
    return t === window ? window.scrollY || document.documentElement.scrollTop || 0 : t.scrollTop
  },
  check() {
    const on = this.top() > 0
    if (on !== this.on) { this.on = on; this.mark(on) }
  },
  mark(on) { stickAttr(this, this.el, "data-scrolled", on) },
}
