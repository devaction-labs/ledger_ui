// Shared by the "ledger_ui" and "ledger_ui/core" entries: `DOM` plus the global listeners (error page,
// fullscreen, `phx:ledger:*` events). A bundle that imports both entries loads this module once.
import {scrollToSelector} from "./hooks/scroll_target.js"
import {reduced} from "./lib/motion.js"


// Delegated listeners of error_page/1 (back link, copy request id): work with no LiveSocket.
import "./error_page.js"

// Global listener of `lu:fullscreen` (the fullscreen button of navbar_cluster/1).
import "./fullscreen.js"

// Global listener of `lu:insert` (`LedgerUI.JS.insert_at_cursor/1`: text at the cursor of a textarea/input).
import "./insert.js"

export const DOM = {
  // Legacy, kept so an `app.js` that still installs it (`dom: {onBeforeElUpdated}`) keeps working.
  // Both are no-ops: the hooks keep what the client decided with the LiveView 1.2 API (`ignoreAttributes`
  // and the sticky `setAttribute`/`addClass`, see lib/keep.js) and resync their own `updated()`, so the old
  // `keep-*` attributes, `data-lu-overlay` and the `lu:sync` event are gone: with or without the callback,
  // nothing is lost and nothing is notified twice.
  copyDataAttributes() {},

  onBeforeElUpdated() {},

  // LiveView 1.2 `dom.onDocumentPatch`: with `dom: DOM` in the LiveSocket, the patch of a navigation runs
  // inside the view transition (see "View Transitions" below). Any other patch runs at once, in order.
  onDocumentPatch(start) {
    vt.patched = true
    if (vt.queue) return void vt.queue.push(start)
    if (!vt.armed || !canTransition()) return start()
    vt.armed = false
    const queue = (vt.queue = [start])
    let ran = false
    const run = () => {
      if (ran) return
      ran = true
      clearTimeout(timer)
      vt.queue = null
      for (const s of queue) s()
    }
    // the browser always calls the update callback; the timer is for one that does not
    const timer = setTimeout(run, VT_PATCH_TIMEOUT)
    try { quiet(document.startViewTransition(run)) } catch (_) { run() }
  },
}

// ---------------------------------------------------------------------------------------------------
// View Transitions, opt-in with `<html data-lu-transitions>` (the CSS is in ledger_ui.css: `lu-main` on
// `[data-part=shell-main]`; `lu-tab` comes from a class `folder_tabs/1` puts on its active tab).
// A LiveView navigation (`phx:page-loading-start` with `kind` "redirect" or "patch") is animated:
//   - with `dom: DOM` in the LiveSocket, `DOM.onDocumentPatch` opens `document.startViewTransition` when
//     the answer arrives and LiveView patches inside it: the page stays alive while the server works;
//   - without it, the transition opens at `phx:page-loading-start` and ends at `phx:page-loading-stop`
//     (or after VT_TIMEOUT ms): the browser holds the old frame until then.
// Nothing is animated with `prefers-reduced-motion: reduce` or in a browser with no View Transitions API.
export const VT_TIMEOUT = 2000
const VT_PATCH_TIMEOUT = 500
const vt = {armed: false, patched: false, queue: null, done: null, timer: null}

const canTransition = () =>
  document.documentElement.hasAttribute("data-lu-transitions") &&
  typeof document.startViewTransition === "function" &&
  !reduced()

// a skipped transition (hidden tab, a repeated view-transition-name) rejects its promises: not an error here
const quiet = (t) => {
  for (const p of [t && t.ready, t && t.finished, t && t.updateCallbackDone])
    if (p && typeof p.catch === "function") p.catch(() => {})
}

const endTransition = () => {
  vt.armed = false
  clearTimeout(vt.timer)
  vt.timer = null
  const done = vt.done
  vt.done = null
  if (done) done()
}

const startTransition = () => {
  if (!canTransition()) return
  if (vt.patched) return void (vt.armed = true)
  if (vt.done) return
  const wait = new Promise((resolve) => { vt.done = resolve })
  vt.timer = setTimeout(endTransition, VT_TIMEOUT)
  try { quiet(document.startViewTransition(() => wait)) } catch (_) { endTransition() }
}

// ---------------------------------------------------------------------------------------------------
// `lu:revert`: undo what the client did before the server answered (an optimistic state).
//   server   push_event(socket, "lu:revert", %{id: "pin-7"})   (no `id`: everything that is pending)
//   client   window.dispatchEvent(new CustomEvent("phx:lu:revert", {detail: {id: "pin-7"}}))
//            (or `revert(idOrElement, detail)`, exported by this module)
// Both dispatch a bubbling, cancelable `lu:revert` CustomEvent on the element (on `window` with no
// target; nothing when the `id` is not on the page), with the payload in `detail`. Then, unless a
// listener called `preventDefault()`, the element's `data-lu-revert` (a `Phoenix.LiveView.JS` command,
// the inverse of the optimistic one) is run with `liveSocket.execJS`.
// Who keeps an optimistic state listens on `window`: an event whose target is `window` is for all, one
// whose target is an element is for whoever owns it (`el.contains(e.target)`). `LedgerUI.ActiveLink`
// does it for its mark. A lost connection or a crashed view (`phx:page-loading-start` with `kind`
// "error", or a `phx:error` event) dispatches the global one with `detail.reason = "error"`.
export function revert(target, detail = {}) {
  const el = typeof target === "string" ? document.getElementById(target) : target
  if (target != null && !el) return false
  const node = el || window
  const ev = new window.CustomEvent("lu:revert", {bubbles: true, cancelable: true, detail})
  if (!node.dispatchEvent(ev)) return false
  const js = el && el.getAttribute && el.getAttribute("data-lu-revert")
  const ls = window.liveSocket
  if (js && ls && typeof ls.execJS === "function") ls.execJS(el, js)
  return true
}

// ---------------------------------------------------------------------------------------------------
// Silent reconnection: `<html data-lu-offline>` only after OFFLINE_GRACE ms without the server, so a
// short drop shows nothing. "re" while reconnecting; "on" for ONLINE_HOLD ms when it is back, then the
// attribute goes away (`connection_banner variant="banner"` reads it; any CSS can).
// Down: `phx:page-loading-start` with `kind` "error" (what LiveView dispatches when the socket closes or
// the view crashes) or a `phx:disconnected` event. Back: any `phx:page-loading-stop` or a `phx:connected`
// event (the banner dispatches both names from its `phx-disconnected` / `phx-connected` bindings).
export const OFFLINE_GRACE = 3000
export const ONLINE_HOLD = 1500
const OFFLINE = "data-lu-offline"
const conn = {grace: null, hold: null}

const wentOffline = () => {
  const root = document.documentElement
  if (conn.grace != null || root.getAttribute(OFFLINE) === "re") return
  conn.grace = setTimeout(() => {
    conn.grace = null
    clearTimeout(conn.hold)
    conn.hold = null
    root.setAttribute(OFFLINE, "re")
  }, OFFLINE_GRACE)
}

const cameOnline = () => {
  const root = document.documentElement
  clearTimeout(conn.grace)
  conn.grace = null
  if (root.getAttribute(OFFLINE) !== "re") return
  root.setAttribute(OFFLINE, "on")
  conn.hold = setTimeout(() => {
    conn.hold = null
    if (root.getAttribute(OFFLINE) === "on") root.removeAttribute(OFFLINE)
  }, ONLINE_HOLD)
}

// Server-side LedgerUI.open(socket, id) / close(socket, id): the event carries the JS command
// (`Phoenix.LiveView.JS.to_encodable/1`), run with `liveSocket.execJS`, so the class `open` and the
// triggers' `aria-expanded` are sticky like any `JS.*` command (a patch leaves them).
if (typeof window !== "undefined") {
  const toggleOpen = (id, on) => {
    const el = document.getElementById(id)
    if (!el) return
    el.classList.toggle("open", on)
    for (const t of document.querySelectorAll(`[aria-controls="${CSS.escape(id)}"]`))
      t.setAttribute("aria-expanded", String(on))
  }
  window.addEventListener("phx:ledger:js", (e) => {
    const {id, js, open} = e.detail || {}
    const el = document.getElementById(id)
    if (!el) return
    const ls = window.liveSocket
    if (ls && typeof ls.execJS === "function" && js) ls.execJS(el, js)
    else toggleOpen(id, open !== false)
  })
  // The events of the earlier versions (a server that is not updated yet).
  window.addEventListener("phx:ledger:open", (e) => toggleOpen(e.detail.id, true))
  window.addEventListener("phx:ledger:close", (e) => toggleOpen(e.detail.id, false))
  // LedgerUI.scroll_to(socket, selector, opts)
  window.addEventListener("phx:ledger:scroll", (e) => scrollToSelector(e.detail.selector, e.detail))

  window.addEventListener("phx:page-loading-start", (e) => {
    const kind = e.detail && e.detail.kind
    if (kind === "redirect" || kind === "patch") startTransition()
    else if (kind === "error") {
      endTransition()
      wentOffline()
      revert(null, {reason: "error"})
    }
  })
  window.addEventListener("phx:page-loading-stop", () => {
    endTransition()
    cameOnline()
  })
  window.addEventListener("phx:disconnected", wentOffline)
  window.addEventListener("phx:connected", cameOnline)
  window.addEventListener("phx:error", () => revert(null, {reason: "error"}))
  // push_event(socket, "lu:revert", %{id: id})
  window.addEventListener("phx:lu:revert", (e) => {
    const detail = e.detail || {}
    revert(detail.id == null ? null : String(detail.id), detail)
  })
}
