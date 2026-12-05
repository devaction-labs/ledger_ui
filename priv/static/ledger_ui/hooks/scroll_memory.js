// LedgerUI.ScrollMemory: the scroll of a page per route, kept in sessionStorage by location.pathname.
// On the `<main>` of `shell_main/1` (`scroll_memory`), or on any element with an id:
//   data-lu-scroll   selector, inside the element, of what scrolls (default: [data-part="shell-panel"],
//                    else the element itself). The scroll of the window is always kept with it.
// Saves when the route is left (phx:page-loading-start for a link, phx:navigate for back/forward and
// a push_patch, `destroyed`, pagehide) and restores when it comes back (phx:page-loading-stop,
// phx:navigate of a patch, and once more in `updated`, when the patched content is there).
// A route with nothing saved is left where LiveView puts it, and so is a URL with an anchor.
// No scroll listener, no polling.
const PREFIX = "lu-scroll:"
const NAV = ["redirect", "patch"]

function storage() {
  try { return window.sessionStorage } catch (_e) { return null } // blocked cookies: the access itself throws
}

function pathOf(to) {
  try { return new URL(to, window.location.href).pathname } catch (_e) { return null }
}

export default {
  mounted() {
    this.path = null // the route this instance is on; null until LiveView says the page is the current one
    this.again = false
    this.onStart = (e) => { if (NAV.includes(e.detail && e.detail.kind)) this.save() }
    this.onStop = (e) => {
      const d = e.detail || {}
      // the stop of a view that joined while the URL is still the one of the page being left is not ours
      if ((d.kind === "initial" || NAV.includes(d.kind)) && pathOf(d.to) === window.location.pathname) this.enter()
    }
    this.onNavigate = (e) => {
      this.save()
      // a patch keeps this element: the route changed under it. A redirect replaces it (the new one restores).
      if (e.detail && e.detail.patch) { this.enter(); this.again = true } else this.path = null
    }
    this.onHide = () => this.save()
    window.addEventListener("phx:page-loading-start", this.onStart)
    window.addEventListener("phx:page-loading-stop", this.onStop)
    window.addEventListener("phx:navigate", this.onNavigate)
    window.addEventListener("pagehide", this.onHide)
  },

  updated() {
    if (!this.again) return
    this.again = false
    this.restore()
  },

  destroyed() {
    this.save()
    if (this.frame) window.cancelAnimationFrame(this.frame)
    window.removeEventListener("phx:page-loading-start", this.onStart)
    window.removeEventListener("phx:page-loading-stop", this.onStop)
    window.removeEventListener("phx:navigate", this.onNavigate)
    window.removeEventListener("pagehide", this.onHide)
  },

  scroller() {
    const sel = this.el.getAttribute("data-lu-scroll") || '[data-part="shell-panel"]'
    let node = null
    try { node = this.el.querySelector(sel) } catch (_e) { /* invalid selector: the element itself */ }
    return node || this.el
  },

  enter() {
    this.path = window.location.pathname
    this.restore()
  },

  save() {
    if (this.path == null) return
    const pos = [Math.round(window.scrollY || 0), Math.round(this.scroller().scrollTop || 0)]
    try {
      if (pos[0] || pos[1]) storage()?.setItem(PREFIX + this.path, pos.join(","))
      else storage()?.removeItem(PREFIX + this.path)
    } catch (_e) { /* blocked or full: the position just is not kept */ }
  },

  restore() {
    if (this.path == null) return
    let raw = null
    try { raw = storage()?.getItem(PREFIX + this.path) } catch (_e) { /* blocked */ }
    if (!raw) return
    const [win, top] = raw.split(",").map(Number)
    if (Number.isFinite(top)) this.scroller().scrollTop = top
    // an anchor in the URL decides the scroll of the window (LiveView scrolls to it)
    if (!Number.isFinite(win) || window.location.hash) return
    const path = this.path
    const go = () => { if (this.path === path && win !== window.scrollY) window.scrollTo(window.scrollX || 0, win) }
    go()
    // After a navigate LiveView scrolls the window to the top in the next animation frame (and to the
    // history's position after back/forward): ask for the same frame, after it, so ours is the last word
    // and nothing is painted in between.
    this.frame = window.requestAnimationFrame(go)
  },
}
