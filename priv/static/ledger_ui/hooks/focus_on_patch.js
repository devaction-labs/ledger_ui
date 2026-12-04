// LedgerUI.FocusOnPatch: after a navigation or a patch the focus goes to the title of the page, so a
// screen reader starts at the new content and not at <body>. On the root of `shell_main/1` (`focus_on_patch`).
//   data-lu-focus   selector, inside the element, of what gets the focus
//                   (default: [data-lu-page-title], else the first h1, else [data-part="shell-panel"]).
// Never on the first load: only a hook mounted after another one of this document (a `navigate` put a
// new LiveView in place) and a `phx:navigate` of a patch to another pathname (the route changed under
// this element; a patch of the query alone moves nothing).
// The target gets a sticky tabindex="-1" when it has none; the scroll is not touched.
import {stickAttr} from "../lib/keep.js"

let mounts = 0

export default {
  mounted() {
    this.path = window.location.pathname
    this.onNavigate = (e) => {
      const from = this.path
      this.path = window.location.pathname
      // a patch that only changes the query (a filter, a page of a table) leaves the focus where the person has it
      if (e.detail && e.detail.patch && from !== this.path) this.focus()
    }
    window.addEventListener("phx:navigate", this.onNavigate)
    if (mounts++ > 0) this.focus()
  },

  destroyed() {
    window.removeEventListener("phx:navigate", this.onNavigate)
  },

  target() {
    const el = this.el
    const sel = el.getAttribute("data-lu-focus")
    if (sel) {
      try { return el.querySelector(sel) } catch (_e) { return null }
    }
    return el.querySelector("[data-lu-page-title]") || el.querySelector("h1") || el.querySelector('[data-part="shell-panel"]')
  },

  focus() {
    const node = this.target()
    if (!node) return
    // sticky: the patch that follows a back/forward must not take the tabindex (and the focus with it) away
    if (!node.hasAttribute("tabindex")) stickAttr(this, node, "tabindex", "-1")
    node.focus({preventScroll: true})
  },
}

// for the tests: the count of mounts belongs to the document
export function reset() { mounts = 0 }
