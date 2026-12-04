// LedgerUI.ActiveLink: marks the active item of a menu on the client, so that a menu living in a
// sticky LiveView (or any menu that should not be re-sent on a route change) follows the URL
// without the server touching it.
//   data-lu-active-class    classes the active item gets (space separated)
//   data-lu-inactive-class  classes of the other items that the active one drops (optional)
//   items: [data-lu-match="/path"] inside the element; the longest match of location.pathname wins.
// A match is the path itself or a prefix on a segment boundary ("/items" matches "/items/3", not
// "/items-2"); "/" matches only the root. The active item gets aria-current="page" and
// data-state="on"; the others lose them.
// Runs on mount, after every server update of the element, on `phx:page-loading-stop` (LiveView
// navigation) and on `popstate`.
//
// Optimistic mark: on `pointerdown` (and on `click`, for the keyboard) over a LiveView link
// (`a[data-phx-link]`) that is, holds or sits in an item, that item is marked at once and stays marked
// (a patch of the menu does not undo it) until the navigation ends. It goes back to the item of the URL
// when: the pointer is released outside the link; LiveView reports an error (`phx:page-loading-start`
// with `kind: "error"`, or a `phx:error` event); a `lu:revert` event arrives (global, or with a target
// inside the menu; see base.js); or REVERT_MS pass with no answer. In that last case the hook itself
// dispatches `lu:revert` on the item (`detail: {reason: "timeout", href}`), so the app can tell the user.
//
// Progress: a navigation (`phx:page-loading-start` with `kind` "redirect" or "patch") that takes more
// than PROGRESS_MS gets a 2px line at the top of `[data-part=shell-main]`: the hook adds a
// `<div data-part="shell-progress" data-state="loading">` there (styled by ledger_ui.css), turns it to
// `data-state="done"` when the navigation ends and removes it. One line for the page, whatever the
// number of menus; no `[data-part=shell-main]`, no line.
import {stickAttr} from "../lib/keep.js"

export const REVERT_MS = 8000
export const PROGRESS_MS = 150
const DONE_MS = 400

const tokens = (el, name) => (el.getAttribute(name) || "").split(/\s+/).filter(Boolean)

export const matchLength = (path, match) => {
  if (!match) return -1
  if (match === "/") return path === "/" ? 1 : -1
  const m = match.length > 1 && match.endsWith("/") ? match.slice(0, -1) : match
  return path === m || path.startsWith(m + "/") ? m.length : -1
}

// The line of the page: shared by every ActiveLink.
const bar = {el: null, wait: null, gone: null}
const shellMain = () => document.querySelector('[data-part="shell-main"]')

const place = (el, main) => {
  el.style.top = main.scrollTop + "px"
  main.prepend(el)
  void el.offsetWidth // the next state starts from this one (a transition, not a jump)
}

function progressStart() {
  if (bar.wait != null || (bar.el && bar.el.getAttribute("data-state") === "loading")) return
  bar.wait = setTimeout(() => {
    bar.wait = null
    const main = shellMain()
    if (!main) return
    clearTimeout(bar.gone)
    if (bar.el) bar.el.remove()
    bar.el = document.createElement("div")
    bar.el.setAttribute("data-part", "shell-progress")
    place(bar.el, main)
    bar.el.setAttribute("data-state", "loading")
  }, PROGRESS_MS)
}

function progressStop(ok) {
  clearTimeout(bar.wait)
  bar.wait = null
  const el = bar.el
  if (!el || el.getAttribute("data-state") !== "loading") return
  const main = shellMain()
  // the navigation may have replaced the panel, and the line with it
  if (ok && main && !el.isConnected) place(el, main)
  if (!ok || !el.isConnected) {
    el.remove()
    bar.el = null
    return
  }
  el.setAttribute("data-state", "done")
  bar.gone = setTimeout(() => {
    el.remove()
    if (bar.el === el) bar.el = null
  }, DONE_MS)
}

export default {
  mounted() {
    this.pending = null
    this.pendingLink = null
    this.navigating = false
    this.revertTimer = null

    this.onNav = () => this.mark()
    this.onStart = (e) => {
      const kind = e.detail && e.detail.kind
      if (kind === "error") return this.revert()
      if (kind !== "redirect" && kind !== "patch") return
      this.navigating = true
      progressStart()
    }
    this.onStop = (e) => {
      // "element": the page loading of a form or button (`phx-page-loading`), not a navigation
      if (!(e.detail && e.detail.kind === "element")) {
        this.settle()
        progressStop(true)
      }
      this.mark()
    }
    this.onDown = (e) => {
      if (e.button > 0 || e.ctrlKey || e.metaKey || e.shiftKey || e.altKey) return
      const link = e.target.closest && e.target.closest("a[data-phx-link]")
      if (!link || !this.el.contains(link) || link.target === "_blank") return
      const item = link.closest("[data-lu-match]") || link.querySelector("[data-lu-match]")
      if (!item || !this.el.contains(item)) return
      this.pending = item
      this.pendingLink = link
      clearTimeout(this.revertTimer)
      this.revertTimer = setTimeout(() => this.revert("timeout"), REVERT_MS)
      this.mark()
    }
    // released somewhere else: no click, no navigation
    this.onUp = (e) => {
      if (!this.pending || this.navigating) return
      if (e.type === "pointerup" && this.pendingLink.contains(e.target)) return
      this.revert()
    }
    this.onRevert = (e) => {
      const t = e.target
      if (t && t.nodeType === 1 && !this.el.contains(t)) return
      this.revert()
    }
    this.onError = () => this.revert()

    this.el.addEventListener("pointerdown", this.onDown)
    this.el.addEventListener("click", this.onDown)
    window.addEventListener("pointerup", this.onUp)
    window.addEventListener("pointercancel", this.onUp)
    window.addEventListener("phx:page-loading-start", this.onStart)
    window.addEventListener("phx:page-loading-stop", this.onStop)
    window.addEventListener("phx:error", this.onError)
    window.addEventListener("lu:revert", this.onRevert)
    window.addEventListener("popstate", this.onNav)
    this.mark()
  },

  updated() {
    this.mark()
  },

  destroyed() {
    this.settle()
    this.el.removeEventListener("pointerdown", this.onDown)
    this.el.removeEventListener("click", this.onDown)
    window.removeEventListener("pointerup", this.onUp)
    window.removeEventListener("pointercancel", this.onUp)
    window.removeEventListener("phx:page-loading-start", this.onStart)
    window.removeEventListener("phx:page-loading-stop", this.onStop)
    window.removeEventListener("phx:error", this.onError)
    window.removeEventListener("lu:revert", this.onRevert)
    window.removeEventListener("popstate", this.onNav)
  },

  // The navigation is over (or given up): nothing is pending.
  settle() {
    clearTimeout(this.revertTimer)
    this.revertTimer = null
    this.pending = null
    this.pendingLink = null
    this.navigating = false
  },

  // Back to the item of the URL. `reason` "timeout": the hook gave up by itself, and says so.
  revert(reason) {
    const item = this.pending
    const link = this.pendingLink
    this.settle()
    progressStop(false)
    this.mark()
    if (item && reason === "timeout") {
      const detail = {reason, href: link.getAttribute("href")}
      item.dispatchEvent(new window.CustomEvent("lu:revert", {bubbles: true, detail}))
    }
  },

  mark() {
    const el = this.el
    const path = window.location.pathname
    const on = tokens(el, "data-lu-active-class")
    const off = tokens(el, "data-lu-inactive-class")
    const items = [...el.querySelectorAll("[data-lu-match]")]
    let best = this.pending && el.contains(this.pending) ? this.pending : null
    let bestLen = -1
    if (!best) {
      for (const item of items) {
        const len = matchLength(path, item.getAttribute("data-lu-match"))
        if (len > bestLen) { best = item; bestLen = len }
      }
    }
    for (const item of items) {
      const state = item.getAttribute("data-state")
      if (item === best) {
        item.setAttribute("aria-current", "page")
        item.classList.remove(...off)
        item.classList.add(...on)
        if (state !== "on") stickAttr(this, item, "data-state", "on")
      } else {
        item.removeAttribute("aria-current")
        item.classList.remove(...on)
        item.classList.add(...off)
        if (state === "on") stickAttr(this, item, "data-state", null)
      }
    }
  },
}
