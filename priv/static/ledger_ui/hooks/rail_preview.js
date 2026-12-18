// LedgerUI.RailPreview: the preview cards of `rail/1`.
// Every item (`[data-rail-item]`) points at its card with `aria-describedby`; the cards are in the DOM, hidden.
// This hook only shows and places them:
//   * opens after `data-lu-delay` ms (default 80) of hover (the pointer still) or focus on an item, never on touch;
//   * with a card already open, the next item swaps it at once and without the enter animation;
//   * closes when the pointer leaves the item, when the focus leaves the rail, on a click and on Esc;
//   * with `data-lu-when="collapsed"` it only works while the menu is collapsed (the aurora sidebar), and closes on `ledger:preview-off`;
//   * the card (`popover="manual"`) goes in the browser's top layer, so no stacking context nor `overflow`
//     of the page covers it. It sits 8px beside the rail (right, or left when there is no room), aligned to
//     the item and inside the viewport, and its arrow points at the icon (`--ay`). Without the Popover API
//     the card keeps its `fixed` CSS placement.
// Nothing listens on `document` or `window` while no card is open: the Esc listener is added on open and
// removed on close. Cards are off below `md` (CSS) and with reduced motion they do not animate.
//
// Prefetch (opt-in: `data-lu-prefetch` on the element or on an ancestor): after 80ms of hover or focus on a
// link of the rail (`a[href]` with a path of this site, not the current page), the hook pushes
// `lu:prefetch` with `{to: href}` so the app can warm what the page needs (the kit keeps no cache).
// Once per destination and per hover: leaving before the 80ms cancels it, and nothing is pushed again
// while the same destination stays hovered. Off with `navigator.connection.saveData` and while the
// socket is down. It does not depend on the cards (`data-lu-when`, an item without a preview).
//
// Active item in view: the navigation group (`[data-group="nav"]`) scrolls when the items do not fit. On
// mount, and when the active item (`aria-current="page"`) changes (a patch, or a client update of `aria-current`), the
// hook scrolls that group, and only it, never the page, so the active item is visible (8px margin). One
// layout read, at most one write, instant (no smooth scroll); nothing happens when the group does not
// overflow, when the item is already visible, or when the active item is the same as the last time.
import {reduced} from "../lib/motion.js"
import {topShow, topHide} from "../lib/toplayer.js"

const GAP = 8
const MARGIN = 8
const ARROW = 6 // half the 12px arrow
const PREFETCH_MS = 80
const saveData = () => {
  const c = typeof navigator !== "undefined" ? navigator.connection : null
  return !!(c && c.saveData)
}

export default {
  mounted() {
    this.cur = null // {item, card}
    this.timer = null
    this.target = null
    this.pf = null // {to, link, timer}: the destination under the pointer or the focus
    this.onKey = (e) => { if (e.key === "Escape") this.close() }
    this.touch = false // the last pointer was a finger: no preview (a tap navigates)
    this.onPointer = (e) => { this.touch = e.pointerType === "touch" }
    this.onKeyEl = () => { this.touch = false }
    this.onOver = (e) => {
      this.warm(e.target)
      if (this.touch) return
      const item = this.item(e.target)
      if (item) this.want(item)
    }
    // the pointer moving over an item whose card is not open yet: the 80ms count from the last movement
    this.onMove = (e) => {
      if (this.touch || !this.timer) return
      const item = this.item(e.target)
      if (item && item === this.target) this.want(item, true)
    }
    this.onOut = (e) => {
      this.cool(e.relatedTarget)
      // the pointer left an item for a gap or the outside: the card goes (the next item swaps it, see `want`)
      if (this.item(e.target) && !this.item(e.relatedTarget)) this.close()
    }
    this.onClick = () => this.close()
    this.onFocusIn = (e) => {
      this.warm(e.target)
      if (this.touch) return
      const item = this.item(e.target)
      if (item) this.want(item)
    }
    this.onFocusOut = (e) => {
      this.cool(e.relatedTarget)
      if (!e.relatedTarget || !this.el.contains(e.relatedTarget)) this.close()
    }
    this.onLeave = () => this.close()
    // `data-lu-when="collapsed"` (the aurora sidebar): the cards are for the collapsed menu only (`data-collapsed` on it or on <html>)
    this.when = this.el.getAttribute("data-lu-when")
    this.enabled = () => this.when !== "collapsed" || !!this.el.closest("[data-collapsed]")
    this.el.addEventListener("pointerover", this.onPointer)
    this.el.addEventListener("pointerdown", this.onPointer)
    this.el.addEventListener("keydown", this.onKeyEl)
    this.el.addEventListener("mouseover", this.onOver)
    this.el.addEventListener("mousemove", this.onMove)
    this.el.addEventListener("click", this.onClick)
    this.el.addEventListener("mouseout", this.onOut)
    this.el.addEventListener("focusin", this.onFocusIn)
    this.el.addEventListener("focusout", this.onFocusOut)
    this.el.addEventListener("mouseleave", this.onLeave)
    this.el.addEventListener("ledger:preview-off", this.onLeave)
    // the active item of the navigation group: bring it into view. A patch is caught by updated(); an
    // `aria-current` the client moves (an `ActiveLink` menu of a sticky layout) by this observer (no window listener).
    this.active = null
    this.mo = null
    const nav = this.el.querySelector('[data-group="nav"]')
    if (nav && typeof MutationObserver !== "undefined") {
      this.mo = new MutationObserver(() => this.reveal())
      this.mo.observe(nav, {attributes: true, attributeFilter: ["aria-current"], subtree: true})
    }
    this.reveal()
  },

  // A patch drops the attributes the client set on the open card: set them again.
  updated() {
    this.reveal()
    if (!this.cur) return
    if (!this.cur.item.isConnected || !this.cur.card.isConnected) return this.close()
    this.cur.card.setAttribute("data-open", "")
    topShow(this.cur.card)
    this.place(this.cur.item, this.cur.card)
  },

  destroyed() {
    if (this.mo) this.mo.disconnect()
    this.mo = null
    this.active = null
    this.cool()
    this.close()
    this.el.removeEventListener("pointerover", this.onPointer)
    this.el.removeEventListener("pointerdown", this.onPointer)
    this.el.removeEventListener("keydown", this.onKeyEl)
    this.el.removeEventListener("mouseover", this.onOver)
    this.el.removeEventListener("mousemove", this.onMove)
    this.el.removeEventListener("click", this.onClick)
    this.el.removeEventListener("mouseout", this.onOut)
    this.el.removeEventListener("focusin", this.onFocusIn)
    this.el.removeEventListener("focusout", this.onFocusOut)
    this.el.removeEventListener("mouseleave", this.onLeave)
    this.el.removeEventListener("ledger:preview-off", this.onLeave)
  },

  // ---- active item in view

  // Only acts when the active item is another one than last time (no layout read otherwise).
  reveal() {
    const nav = this.el.querySelector('[data-group="nav"]')
    const act = nav ? nav.querySelector('[aria-current="page"]') : null
    if (act === this.active) return
    this.active = act
    if (!act) return
    const oy = nav.scrollHeight > nav.clientHeight
    const ox = nav.scrollWidth > nav.clientWidth
    if (!oy && !ox) return
    const n = nav.getBoundingClientRect()
    const r = act.getBoundingClientRect()
    const d = (lo, hi, a, b) => (a < lo + MARGIN ? a - lo - MARGIN : b > hi - MARGIN ? b - hi + MARGIN : 0)
    const dy = oy ? d(n.top, n.bottom, r.top, r.bottom) : 0
    const dx = ox ? d(n.left, n.right, r.left, r.right) : 0
    // the browser clamps to the scroll range; clamp here too so an item at the very start writes nothing
    const ty = Math.max(0, Math.min(nav.scrollTop + dy, nav.scrollHeight - nav.clientHeight))
    const tx = Math.max(0, Math.min(nav.scrollLeft + dx, nav.scrollWidth - nav.clientWidth))
    if (dy && ty !== nav.scrollTop) nav.scrollTop = ty
    if (dx && tx !== nav.scrollLeft) nav.scrollLeft = tx
  },

  // ---- prefetch

  prefetches() {
    if (!this.el.closest("[data-lu-prefetch]") || saveData()) return false
    const ls = this.liveSocket
    return !(ls && typeof ls.isConnected === "function" && !ls.isConnected())
  },

  link(node) {
    const a = node && node.closest ? node.closest("a[href]") : null
    return a && this.el.contains(a) ? a : null
  },

  // The path to warm, or null: the current page, a disabled item, a download, another window, another site.
  dest(link) {
    if (link.getAttribute("aria-current") === "page" || link.getAttribute("aria-disabled") === "true") return null
    if (link.hasAttribute("download")) return null
    const target = link.getAttribute("target")
    if (target && target !== "_self") return null
    const href = link.getAttribute("href")
    return href && href[0] === "/" && href[1] !== "/" ? href : null
  },

  warm(node) {
    const link = this.link(node)
    const to = link && this.dest(link)
    if (!to) return
    if (this.pf && this.pf.to === to) return // still on the same destination: asked (or about to) already
    this.cool()
    if (!this.prefetches()) return
    const pf = {to, link, timer: null}
    pf.timer = setTimeout(() => {
      pf.timer = null
      if (this.pf === pf && link.isConnected && this.prefetches()) this.pushEvent("lu:prefetch", {to})
    }, PREFETCH_MS)
    this.pf = pf
  },

  // The pointer or the focus went to `next` (null: nowhere): forget the destination unless it is still inside its link.
  cool(next) {
    if (!this.pf) return
    if (next && this.pf.link.contains(next)) return
    if (this.pf.timer) clearTimeout(this.pf.timer)
    this.pf = null
  },

  // ---- preview cards

  item(node) {
    const el = node && node.closest ? node.closest("[data-rail-item]") : null
    return el && this.el.contains(el) ? el : null
  },

  card(item) {
    const id = item.getAttribute("aria-describedby")
    return id ? document.getElementById(id) : null
  },

  delay() {
    const n = parseInt(this.el.getAttribute("data-lu-delay"), 10)
    return Number.isFinite(n) && n >= 0 ? n : 80
  },

  cancel() {
    if (this.timer) clearTimeout(this.timer)
    this.timer = null
    this.target = null
  },

  want(item, restart) {
    if (!this.enabled()) return
    if (this.cur && this.cur.item === item) return this.cancel()
    if (restart) this.cancel()
    this.cancel()
    // a card is open: swap without waiting and without animating
    if (this.cur) return this.show(item, false)
    this.target = item
    this.timer = setTimeout(() => {
      this.timer = null
      const t = this.target
      this.target = null
      if (t && t.isConnected) this.show(t, true)
    }, this.delay())
  },

  show(item, animate) {
    const card = this.card(item)
    const first = !this.cur
    if (this.cur) this.hide()
    if (!card) return this.close()
    card.setAttribute("data-open", "")
    topShow(card)
    this.cur = {item, card}
    this.place(item, card)
    if (first) document.addEventListener("keydown", this.onKey)
    if (animate && !reduced() && card.animate) {
      const side = card.getAttribute("data-side") === "left" ? 4 : -4
      card.animate(
        [{opacity: 0, transform: `translateX(${side}px)`}, {opacity: 1, transform: "none"}],
        {duration: 140, easing: "cubic-bezier(.2,.8,.2,1)"}
      )
    }
  },

  hide() {
    if (!this.cur) return
    topHide(this.cur.card)
    this.cur.card.removeAttribute("data-open")
    this.cur.card.removeAttribute("data-side")
    this.cur = null
  },

  close() {
    this.cancel()
    this.hide()
    document.removeEventListener("keydown", this.onKey)
  },

  place(item, card) {
    const r = item.getBoundingClientRect()
    const rail = this.el.getBoundingClientRect()
    const vw = document.documentElement.clientWidth || window.innerWidth
    const vh = document.documentElement.clientHeight || window.innerHeight
    const w = card.offsetWidth || 220
    const h = card.offsetHeight || 0
    const left = rail.right + GAP + w + MARGIN <= vw || rail.left - GAP - w < MARGIN
    const x = left ? rail.right + GAP : rail.left - GAP - w
    const cy = r.top + r.height / 2
    let y = r.top
    y = Math.max(MARGIN, Math.min(y, vh - h - MARGIN))
    const ay = Math.max(10, Math.min(cy - y - ARROW, Math.max(10, h - 22)))
    if (left) card.removeAttribute("data-side")
    else card.setAttribute("data-side", "left")
    card.style.position = "fixed"
    card.style.left = `${Math.round(x)}px`
    card.style.top = `${Math.round(y)}px`
    card.style.setProperty("--ay", `${Math.round(ay)}px`)
  },
}
