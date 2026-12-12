// LedgerUI.Scrollspy: marks the link of the section in view.
//
// Watches the elements the links point at (#hash hrefs) and sets aria-current="true" on the link of
// the last section whose top is above `offset` pixels from the top of the view (data-offset, 120 by
// default). The sliding bar follows the marked link: `--spy-y` and `--spy-h` (its offset and height)
// are written on the nav, whose utilities read them. Clicks scroll to the section. data-target is the selector
// of the scrolling element when the sections scroll inside a container, not the page.

import {keep} from "../lib/keep.js"
import {reduced} from "../lib/motion.js"

export default {
  mounted() {
    // the sliding bar's `--spy-y`/`--spy-h` live in the nav's style: a patch leaves it alone
    keep(this, this.el, ["style"])
    this.ticking = false
    this.onScroll = () => {
      if (this.ticking) return
      this.ticking = true
      requestAnimationFrame(() => {
        this.ticking = false
        this.update()
      })
    }
    this.onClick = (e) => {
      const link = e.target.closest("a")
      const target = link && this.target(link)
      if (!target) return
      e.preventDefault()
      target.scrollIntoView({behavior: reduced() ? "auto" : "smooth", block: "start"})
      if (history.replaceState) history.replaceState(null, "", link.getAttribute("href"))
      this.mark(link)
    }
    window.addEventListener("scroll", this.onScroll, {passive: true, capture: true})
    window.addEventListener("resize", this.onScroll, {passive: true})
    this.el.addEventListener("click", this.onClick)
    this.update()
  },

  updated() {
    this.pairs = null
    this.marked = undefined // a patch may have rewritten the links' attributes
    this.update()
  },

  destroyed() {
    window.removeEventListener("scroll", this.onScroll, {capture: true})
    window.removeEventListener("resize", this.onScroll)
    this.el.removeEventListener("click", this.onClick)
  },

  offset() {
    const n = Number(this.el.getAttribute("data-offset"))
    return Number.isFinite(n) && n > 0 ? n : 120
  },

  target(link) {
    const href = link.getAttribute("href") || ""
    if (href.length < 2 || href[0] !== "#") return null
    return document.getElementById(decodeURIComponent(href.slice(1)))
  },

  // the link/section pairs, cached until the next patch (or until a section leaves the document)
  links() {
    if (!this.pairs || this.pairs.some((p) => !p.target.isConnected)) {
      this.all = Array.from(this.el.querySelectorAll("a"))
      this.pairs = []
      for (const link of this.all) {
        const target = this.target(link)
        if (target) this.pairs.push({link, target})
      }
    }
    return this.pairs
  },

  update() {
    const offset = this.offset()
    const pairs = this.links()
    let current = null
    for (const {link, target} of pairs) {
      if (target.getBoundingClientRect().top - offset <= 1) current = link
    }
    if (!current && pairs.length) current = pairs[0].link
    // At the very end of the page the last section may never reach the offset.
    // data-target: the scrolling container, when it is not the page
    const sel = this.el.getAttribute("data-target")
    const root = (sel && document.querySelector(sel)) || document.scrollingElement
    if (root && root.scrollTop + root.clientHeight >= root.scrollHeight - 2) {
      if (pairs.length) current = pairs[pairs.length - 1].link
    }
    this.mark(current)
  },

  mark(current) {
    if (current === this.marked) return
    this.marked = current
    for (const link of this.all || this.el.querySelectorAll("a")) {
      const on = link === current
      if (on) link.setAttribute("aria-current", "true")
      else link.removeAttribute("aria-current")
    }
    if (current) {
      this.el.style.setProperty("--spy-y", current.offsetTop + "px")
      this.el.style.setProperty("--spy-h", current.offsetHeight + "px")
    }
  },
}
