// LedgerUI.Sidebar: collapse to icons, collapsible groups / items with children, persisted groups,
// Ctrl/Cmd+<shortcut>, the mobile top bar with a hamburger.
// Config travels in data-lu-* attributes: collapsed, persist, shortcut, on-collapse, target, groups.
// Anything with data-rail-toggle="<id of the menu>" collapses it from anywhere.
// The burger button is created here (as before) with the utilities the component sends in `data-lu-burger-class`;
// the framed menu renders its own (`data-lu-sb-burger` already in the markup).
// The saved choice (localStorage "ledger-rail", `persist`) wins over `collapsed` in both directions; `collapsed` is the
// start of a browser with no saved choice.
// `format="aurora"` or `"midone"` (data-lu-format): with `persist` the state also goes to `data-collapsed` of <html> (the pre-paint script of
// `sidebar_script/1` writes it first, or `data-expanded` for a saved "expanded"); with `persist={false}` it stays on the menu
// itself and <html> is never touched (so several menus can live on one page; Ctrl/Cmd + key then toggles only the menu that
// holds the focus, or the first one when none does). A pointer resting on the collapsed menu opens it over the page (`peek`),
// an item with children opens a floating submenu on hover or focus, and the arrows move between the items.
// Everything it listens to is on the menu element; the only listeners outside it are the two of every format.
// An item with `data-lu-hotkey="g c"` (the `hotkey` of the item) is clicked by that shortcut from anywhere in
// the page, in every format (`linkHotkeys` of hotkey.js, on the `keydown` listener the menu already has).
// Cost of a patch (`updated`): the lists the hook walks (groups, parents, children by key, items, toggles) are
// queried once and kept (`index`); one MutationObserver on the menu says when they are stale (an element added /
// removed, one of the attributes in WATCHED rewritten) and when `aria-current` moved (`state`). What a patch may
// have undone (aria-pressed, the titles, the saved groups) is put back from those lists, reading before writing.
// The one thing asked of the document in every patch is the toggles outside the menu (`railToggles`): a patch
// may add one anywhere, and nothing the menu observes says so.
import {stickAttr} from "../lib/keep.js"
import {linkHotkeys} from "./hotkey.js"

const BURGER = '<svg viewBox="0 0 24 24" aria-hidden="true" class="size-[18px] flex-none fill-none stroke-current stroke-[1.75] [stroke-linecap:round] [stroke-linejoin:round]"><path d="M4 5L20 5"/><path d="M4 12L20 12"/><path d="M4 19L20 19"/></svg>'
const RAIL_KEY = "ledger-rail"
const MENU_GAP = 12
const MENU_MARGIN = 8
const MENU_ARROW = 6
const CLOSE_DELAY = 150
const CURRENT = '[aria-current="page"]'
// the attributes the lists of `index` and the active group of `state` are made of
const WATCHED = ["aria-current", "id", "aria-controls", "data-lu-sb-group", "data-lu-sb-parent", "data-lu-sb-child",
  "data-lu-au-kids", "data-lu-au-menu", "data-lu-sb-item", "data-lu-sb-toggle", "data-lu-au-item"]

const editable = (t) => t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)
const read = (k) => { try { return localStorage.getItem(k) } catch (_) { return null } }
const write = (k, v) => { try { localStorage.setItem(k, v) } catch (_) {} }
// the burger the hook makes is in none of the lists: a patch that takes it away (every one does) changes nothing
const counts = (n) => n.nodeType === 1 && !n.hasAttribute("data-lu-sb-burger")
const later = (f) => (typeof queueMicrotask === "function" ? queueMicrotask(f) : Promise.resolve().then(f))

export default {
  mounted() {
    const el = this.el
    const attr = (n) => el.getAttribute(`data-lu-${n}`)
    this.serverCollapsed = attr("collapsed") === "true"
    this.persist = attr("persist") !== "false"
    this.collapsed = this.serverCollapsed
    // `collapsed` is the start of a browser with no saved choice; a saved "1" / "0" wins in both directions
    if (this.persist) {
      const saved = read(RAIL_KEY)
      if (saved === "1") this.collapsed = true
      else if (saved === "0") this.collapsed = false
    }
    this.groupsKey = attr("groups") === "true" ? `ledger-sidebar-groups:${el.id}` : null
    this.groupState = this.groupsKey ? JSON.parse(read(this.groupsKey) || "{}") : {}

    // `midone` is the same menu drawn with the Midone look: the same data-lu-au-* markup and the same behaviour
    this.aurora = attr("format") === "aurora" || attr("format") === "midone"
    this.peeking = false
    this.menu = null
    this.menuOwner = null
    this.ensureBurger()
    this.onClick = (e) => {
      const t = e.target
      if (t.closest("[data-lu-sb-toggle]")) return this.setCollapsed(!this.collapsed)
      if (t.closest("[data-lu-sb-burger]")) return this.toggleMobile()
      const head = t.closest("[data-lu-sb-group]")
      if (head && el.contains(head)) return this.toggleGroup(head)
      const parent = t.closest("[data-lu-sb-parent]")
      if (parent && el.contains(parent)) {
        const hasDest = parent.hasAttribute("data-lu-sb-dest")
        const caret = t.closest("[data-part=nav-caret]")
        // a collapsed parent has no children to show in place: a click shows its submenu
        if (this.aurora && this.visual()) { if (!hasDest) this.openMenu(parent, false); return }
        if (!hasDest || caret) { e.preventDefault(); this.toggleParent(parent) }
        else this.toggleParent(parent, true)
        return
      }
      if (this.collapsed && t.closest("[data-lu-sb-module]")) this.setCollapsed(false)
    }
    this.onDoc = (e) => {
      const b = e.target.closest && e.target.closest("[data-rail-toggle]")
      if (b && b.getAttribute("data-rail-toggle") === el.id && !el.contains(b)) this.setCollapsed(!this.collapsed)
    }
    this.onHotkey = linkHotkeys(el)
    this.onKey = (e) => {
      this.onHotkey(e)
      const key = attr("shortcut")
      if (!key || editable(e.target)) return
      if ((e.ctrlKey || e.metaKey) && !e.altKey && e.key.toLowerCase() === key.toLowerCase()) {
        if (!this.persist && !this.ownsShortcut()) return
        e.preventDefault()
        if (window.matchMedia("(max-width: 767px)").matches) this.toggleMobile()
        else this.setCollapsed(!this.collapsed)
      }
    }
    el.addEventListener("click", this.onClick)
    document.addEventListener("click", this.onDoc)
    window.addEventListener("keydown", this.onKey)
    this.restoreGroups(true)
    if (this.aurora) this.mountAurora()
    this.apply()
  },
  updated() {
    this.ensureBurger()
    const now = this.el.getAttribute("data-lu-collapsed") === "true"
    // only a change of the server value wins over the person's choice (an app that drives it); a patch that
    // leaves `data-lu-collapsed` as it was keeps what the person chose
    if (now !== this.serverCollapsed) { this.serverCollapsed = now; this.collapsed = now }
    this.restoreGroups()
    this.apply()
    if (this.aurora && this.menu) {
      if (this.menu.isConnected && this.menuOwner && this.menuOwner.isConnected) {
        stickAttr(this, this.menu, "data-open", "")
        this.placeMenu(this.menuOwner, this.menu)
      } else this.closeMenu()
    }
  },
  destroyed() {
    document.removeEventListener("click", this.onDoc)
    window.removeEventListener("keydown", this.onKey)
    if (this.activeObserver) this.activeObserver.disconnect()
    this.activeObserver = this.watched = this.idx = this.st = this.burger = null
    this.owed = false
    if (this.aurora) this.unmountAurora()
  },
  // ---- what is kept between patches ------------------------------------------------------------------
  // Reads what the observer has seen since the last call (a patch runs `updated` before the observer's own
  // callback) and marks what it makes stale. Returns true when `aria-current` moved.
  note(records) {
    let moved = false
    for (const r of records) {
      if (r.type === "childList") {
        if (![...r.addedNodes, ...r.removedNodes].some(counts)) continue
        this.stale = true
      } else if (r.attributeName === "aria-current") moved = true
      // an aurora parent gets its `aria-controls` from the hook on every `apply`: only the one of a group counts
      else if (r.attributeName === "aria-controls" && !r.target.hasAttribute("data-lu-sb-group")) continue
      else this.stale = true
      this.activeStale = true
    }
    return moved
  },
  // The observer of the menu (made on the first call, and again if the element is another one); with no
  // MutationObserver everything is read again every time, as before.
  sync() {
    const el = this.el
    if (this.watched !== el) {
      if (this.activeObserver) this.activeObserver.disconnect()
      this.watched = el
      this.stale = this.activeStale = true
      const MO = (el.ownerDocument.defaultView || {}).MutationObserver
      // `active_link` moves `aria-current` on the client, with no patch: the callback sees it
      this.activeObserver = MO ? new MO((records) => { if (this.note(records)) this.syncActive() }) : null
      if (this.activeObserver) this.activeObserver.observe(el, {attributes: true, attributeFilter: WATCHED, childList: true, subtree: true})
    } else if (!this.activeObserver) this.stale = this.activeStale = true
    else if (this.note(this.activeObserver.takeRecords()) && this.groupsKey && !this.owed) {
      // taken here, the records never reach the callback: `syncActive` still runs, as it would have
      this.owed = true
      later(() => { if (this.owed) this.syncActive() })
    }
  },
  // The elements the hook walks, queried once: rebuilt only when the structure of the menu changed.
  index() {
    this.sync()
    if (this.idx && !this.stale) return this.idx
    const el = this.el
    const all = (sel) => [...el.querySelectorAll(sel)]
    const kids = new Map()
    for (const c of all("[data-lu-sb-child]")) {
      const key = c.getAttribute("data-lu-sb-child")
      const list = kids.get(key)
      list ? list.push(c) : kids.set(key, [c])
    }
    this.stale = false
    this.idx = {
      kids,
      groups: all("[data-lu-sb-group]").map((head) => ({el: head, key: head.getAttribute("data-lu-sb-group")})),
      parents: all("[data-lu-sb-parent]").map((p) => {
        const key = p.getAttribute("data-lu-sb-parent")
        return {el: p, key, children: kids.get(key) || []}
      }),
      toggles: all("[data-lu-sb-toggle]"),
      items: all("[data-lu-sb-item]"),
      auItems: this.aurora ? all("[data-lu-au-item]") : [],
      auMenus: this.aurora ? all("[data-lu-au-menu]") : [],
    }
    return this.idx
  },
  // The buttons outside the menu that collapse it (`data-rail-toggle`). They live anywhere in the document and a
  // patch may add one with the `aria-pressed` of the server, with nothing changed in the menu: no list of them is
  // kept, every `apply` asks the document (one query, by the id of this menu).
  railToggles() {
    return document.querySelectorAll(`[data-rail-toggle="${CSS.escape(this.el.id)}"]`)
  },
  // The button is made here, not by the server: a patch of the <aside> removes it, so `updated` puts it back.
  ensureBurger() {
    const el = this.el
    let b = this.burger && this.burger.isConnected && el.contains(this.burger) ? this.burger : el.querySelector("[data-lu-sb-burger]")
    if (!b) {
      b = document.createElement("button")
      b.type = "button"
      b.className = el.getAttribute("data-lu-burger-class") || "hidden"
      b.setAttribute("data-lu-sb-burger", "")
      b.setAttribute("aria-label", el.getAttribute("data-lu-mobile-label") || "Menu")
      b.innerHTML = BURGER
      el.insertBefore(b, el.firstChild)
    }
    this.burger = b
    b.setAttribute("aria-expanded", String(el.hasAttribute("data-mobile-open")))
  },
  // `persist={false}` menus do not share <html>: the shortcut belongs to the menu with the focus, else to the first
  ownsShortcut() {
    const menus = [...document.querySelectorAll("[phx-hook='LedgerUI.Sidebar']")].filter((m) => m.getAttribute("data-lu-persist") === "false")
    const focused = menus.find((m) => m.contains(document.activeElement))
    return (focused || menus[0] || this.el) === this.el
  },
  setCollapsed(v) {
    this.collapsed = v
    this.peeking = false
    if (this.persist) write(RAIL_KEY, v ? "1" : "0")
    this.apply()
    const evt = this.el.getAttribute("data-lu-on-collapse")
    if (evt) {
      const payload = {id: this.el.id, collapsed: v}
      const target = this.el.getAttribute("data-lu-target")
      target ? this.pushEventTo(target, evt, payload) : this.pushEvent(evt, payload)
    }
  },
  // drawn collapsed: collapsed and not showing the whole menu over the page
  visual() { return this.collapsed && !this.peeking },
  apply() {
    const el = this.el
    const visual = this.visual()
    const idx = this.index()
    const pressed = String(this.collapsed)
    stickAttr(this, el, "data-collapsed", visual ? "" : null)
    for (const b of this.railToggles()) if (b.getAttribute("aria-pressed") !== pressed) b.setAttribute("aria-pressed", pressed)
    for (const b of idx.toggles) if (b.getAttribute("aria-pressed") !== pressed) b.setAttribute("aria-pressed", pressed)
    for (const a of idx.items) {
      if (this.collapsed) {
        if (!a.hasAttribute("title")) { a.setAttribute("title", a.textContent.trim()); a.setAttribute("data-lu-sb-t", "") }
      } else if (a.hasAttribute("data-lu-sb-t")) { a.removeAttribute("title"); a.removeAttribute("data-lu-sb-t") }
    }
    if (this.aurora) this.applyAurora(visual, idx)
  },
  toggleMobile() {
    const open = !this.el.hasAttribute("data-mobile-open")
    stickAttr(this, this.el, "data-mobile-open", open ? "" : null)
    const b = this.el.querySelector("[data-lu-sb-burger]")
    if (b) b.setAttribute("aria-expanded", String(open))
  },
  toggleGroup(head, force, silent) {
    const body = document.getElementById(head.getAttribute("aria-controls"))
    if (!body) return
    const open = force !== undefined ? force : head.getAttribute("aria-expanded") !== "true"
    // sticky: a patch gives the group back the state the person chose (the server draws its own)
    stickAttr(this, head, "aria-expanded", String(open))
    this.setBody(body, open)
    if (!silent) {
      this.remember(head.getAttribute("data-lu-sb-group"), open)
      if (open) this.closeSiblings(head, true)
    }
  },
  // Ancestor / descendant: one sits inside the body of the other (a group inside another group).
  related(a, b) {
    const body = (n) => n.hasAttribute("data-lu-sb-group") ? document.getElementById(n.getAttribute("aria-controls")) : null
    const ba = body(a)
    const bb = body(b)
    return !!((ba && ba.contains(b)) || (bb && bb.contains(a)))
  },
  isOpen(node, group) {
    if (group) return node.getAttribute("aria-expanded") === "true"
    const kidsId = node.getAttribute("data-lu-au-kids")
    if (kidsId) { const kids = document.getElementById(kidsId); return !!kids && !kids.hasAttribute("data-closed") }
    return node.getAttribute("aria-expanded") === "true"
  },
  // the others of its kind in the whole menu (any section), except its ancestors / descendants
  siblings(node, group) {
    const sel = group ? "[data-lu-sb-group]" : "[data-lu-sb-parent]"
    return [...this.el.querySelectorAll(sel)].filter((n) => n !== node && !this.related(node, n))
  },
  // Accordion: opening a group / parent closes the other open ones of its kind in the menu (saved as closed too). Nothing opens.
  // Aurora collapsed (floating submenus) is not a disclosure: nothing changes.
  closeSiblings(node, group) {
    if (this.aurora && this.visual()) return
    for (const sib of this.siblings(node, group)) {
      if (!this.isOpen(sib, group)) continue
      group ? this.toggleGroup(sib, false, true) : this.toggleParent(sib, false, true)
      this.remember(sib.getAttribute(group ? "data-lu-sb-group" : "data-lu-sb-parent"), false)
    }
  },
  // aurora: the body is closed by `data-closed` (a grid row that goes to 0), the others by `hidden`
  setBody(body, open) {
    if (body.hasAttribute("data-lu-au-body")) stickAttr(this, body, "data-closed", open ? null : "")
    else stickAttr(this, body, "hidden", !open)
  },
  toggleParent(parent, force, silent) {
    const key = parent.getAttribute("data-lu-sb-parent")
    const kidsId = parent.getAttribute("data-lu-au-kids")
    if (kidsId) {
      // aurora: the truth is the `data-closed` of the children; `aria-expanded` is theirs only while expanded
      const kids = document.getElementById(kidsId)
      if (!kids) return
      const open = force !== undefined ? force : kids.hasAttribute("data-closed")
      this.setBody(kids, open)
      if (!this.visual()) stickAttr(this, parent, "aria-expanded", String(open))
      if (!silent) { this.remember(key, open); if (open) this.closeSiblings(parent, false) }
      return
    }
    const open = force !== undefined ? force : parent.getAttribute("aria-expanded") !== "true"
    stickAttr(this, parent, "aria-expanded", String(open))
    for (const c of this.index().kids.get(key) || []) stickAttr(this, c, "hidden", !open)
    if (!silent) { this.remember(key, open); if (open) this.closeSiblings(parent, false) }
  },
  remember(key, open) {
    if (!this.groupsKey) return
    delete this.groupState[key] // the order of the keys is the order of the last choice
    this.groupState[key] = open
    write(this.groupsKey, JSON.stringify(this.groupState))
  },
  // ---- format="aurora" ------------------------------------------------------------------------------
  mountAurora() {
    const el = this.el
    this.peekOn = el.getAttribute("data-lu-peek") === "true"
    this.timers = {close: null, peek: null}
    this.onOver = (e) => {
      if (this.peekable()) this.armPeek()
      if (!this.visual()) return
      const box = e.target.closest && e.target.closest("[data-lu-au-menu-box]")
      if (box && el.contains(box)) return this.cancelClose()
      const parent = e.target.closest && e.target.closest("[data-lu-au-menu]")
      if (parent && el.contains(parent)) { this.dropPreview(); return this.openMenu(parent, false) }
      // a preview card is for an item with one: on any other target (an item with none) it closes
      const item = e.target.closest && e.target.closest("[data-lu-au-nav]")
      if (item && !item.hasAttribute("data-rail-item")) this.dropPreview()
      if (this.menu) this.scheduleClose()
    }
    this.onMove = () => { if (this.peekable()) this.armPeek() }
    this.onLeave = () => {
      this.clearTimer("peek")
      if (this.peeking) { this.peeking = false; this.suspendPreviews(); this.apply() }
      if (this.menu) this.scheduleClose()
    }
    this.onFocusIn = (e) => {
      if (!this.visual() || this.refocusing) return
      const t = e.target
      const parent = t.closest && t.closest("[data-lu-au-menu]")
      if (parent && el.contains(parent)) return this.openMenu(parent, false)
      const inMenu = t.closest && t.closest("[data-lu-au-menu-box]")
      if (!inMenu && this.menu) this.closeMenu()
    }
    this.onFocusOut = (e) => {
      if (!this.menu) return
      const to = e.relatedTarget
      if (to && (this.menu.contains(to) || (this.menuOwner && this.menuOwner.contains(to)))) return
      this.closeMenu()
    }
    this.onKeyDown = (e) => this.keydown(e)
    for (const [t, f] of this.auraEvents()) el.addEventListener(t, f)
  },
  auraEvents() {
    return [["mouseover", this.onOver], ["mousemove", this.onMove], ["mouseleave", this.onLeave],
      ["focusin", this.onFocusIn], ["focusout", this.onFocusOut], ["keydown", this.onKeyDown]]
  },
  unmountAurora() {
    for (const [t, f] of this.auraEvents()) this.el.removeEventListener(t, f)
    this.clearTimer("close")
    this.clearTimer("peek")
    this.closeMenu()
    if (this.persist) {
      document.documentElement.removeAttribute("data-collapsed")
      document.documentElement.removeAttribute("data-expanded")
    }
  },
  clearTimer(name) {
    if (this.timers && this.timers[name]) clearTimeout(this.timers[name])
    if (this.timers) this.timers[name] = null
  },
  peekable() { return this.peekOn && this.collapsed && !this.peeking },
  armPeek() {
    this.clearTimer("peek")
    const n = parseInt(this.el.getAttribute("data-lu-peek-delay"), 10)
    this.timers.peek = setTimeout(() => {
      this.timers.peek = null
      if (!this.peekable()) return
      this.closeMenu()
      this.suspendPreviews()
      this.peeking = true
      this.apply()
    }, Number.isFinite(n) && n >= 0 ? n : 300)
  },
  dropPreview() {
    if (this.el.querySelector("[data-lu-rail-preview][data-open]")) this.suspendPreviews()
  },
  // the preview cards (`LedgerUI.RailPreview` on the nav) close when the menu changes how it is drawn
  suspendPreviews() {
    for (const nav of this.el.querySelectorAll("[phx-hook='LedgerUI.RailPreview']")) nav.dispatchEvent(new CustomEvent("ledger:preview-off"))
  },
  applyAurora(visual, idx) {
    if (this.persist) {
      const root = document.documentElement
      if (visual) root.setAttribute("data-collapsed", "")
      else root.removeAttribute("data-collapsed")
      // the hook owns the state now: the pre-paint "expanded" mark of the script is no longer needed
      root.removeAttribute("data-expanded")
    }
    stickAttr(this, this.el, "data-peek", this.peeking ? "" : null)
    for (const a of idx.auItems) {
      if (a.hasAttribute("aria-describedby")) continue
      const lab = a.querySelector("[data-lu-au-label]")
      if (visual) {
        if (!a.hasAttribute("title")) { a.setAttribute("title", (lab || a).textContent.trim()); a.setAttribute("data-lu-sb-t", "") }
      } else if (a.hasAttribute("data-lu-sb-t")) { a.removeAttribute("title"); a.removeAttribute("data-lu-sb-t") }
    }
    // a parent is a disclosure of its children while expanded and the owner of a submenu while collapsed
    for (const p of idx.auMenus) {
      if (visual) {
        stickAttr(this, p, "aria-haspopup", "menu")
        stickAttr(this, p, "aria-controls", p.getAttribute("data-lu-au-menu"))
        stickAttr(this, p, "aria-expanded", String(!!this.menu && this.menuOwner === p))
      } else {
        const kids = document.getElementById(p.getAttribute("data-lu-au-kids"))
        stickAttr(this, p, "aria-haspopup", null)
        stickAttr(this, p, "aria-controls", p.getAttribute("data-lu-au-kids"))
        if (kids) stickAttr(this, p, "aria-expanded", String(!kids.hasAttribute("data-closed")))
      }
    }
    if (!visual) this.closeMenu()
  },
  menuOf(parent) { return document.getElementById(parent.getAttribute("data-lu-au-menu")) },
  openMenu(parent, focusFirst) {
    this.cancelClose()
    const menu = this.menuOf(parent)
    if (!menu) return
    if (this.menu && this.menu !== menu) this.closeMenu()
    this.menu = menu
    this.menuOwner = parent
    stickAttr(this, menu, "data-open", "")
    stickAttr(this, parent, "aria-expanded", "true")
    this.placeMenu(parent, menu)
    if (focusFirst) { const first = menu.querySelector("[role=menuitem]"); if (first) first.focus() }
  },
  closeMenu(refocus) {
    this.cancelClose()
    const menu = this.menu
    const owner = this.menuOwner
    if (!menu) return
    this.menu = null
    this.menuOwner = null
    stickAttr(this, menu, "data-open", null)
    if (owner && owner.isConnected) {
      if (this.visual()) stickAttr(this, owner, "aria-expanded", "false")
      if (refocus) {
        // giving the focus back must not open the menu again (focus opens it)
        this.refocusing = true
        owner.focus()
        this.refocusing = false
      }
    }
  },
  cancelClose() { this.clearTimer("close") },
  scheduleClose() {
    this.cancelClose()
    this.timers.close = setTimeout(() => { this.timers.close = null; this.closeMenu() }, CLOSE_DELAY)
  },
  placeMenu(owner, menu) {
    const r = owner.getBoundingClientRect()
    const vw = document.documentElement.clientWidth || window.innerWidth
    const vh = document.documentElement.clientHeight || window.innerHeight
    const w = menu.offsetWidth || 240
    const h = menu.offsetHeight || 0
    const x = Math.min(r.right + MENU_GAP, Math.max(MENU_MARGIN, vw - w - MENU_MARGIN))
    const cy = r.top + r.height / 2
    let y = cy - 22
    y = Math.max(MENU_MARGIN, Math.min(y, vh - h - MENU_MARGIN))
    const ay = Math.max(10, Math.min(cy - y - MENU_ARROW, Math.max(10, h - 22)))
    menu.style.left = `${Math.round(x)}px`
    menu.style.top = `${Math.round(y)}px`
    menu.style.setProperty("--ay", `${Math.round(ay)}px`)
  },
  // the items the arrows walk: in the order of the page, the ones that are drawn
  navItems() {
    const visual = this.visual()
    return [...this.el.querySelectorAll("[data-lu-au-nav]")].filter((n) => {
      if (n.closest("[data-lu-au-menu-box]")) return false
      if (visual && (n.hasAttribute("data-lu-sb-group") || n.hasAttribute("data-lu-au-of"))) return false
      const closed = n.closest("[data-closed]")
      return !(closed && !visual)
    })
  },
  keydown(e) {
    if (e.ctrlKey || e.metaKey || e.altKey) return
    const t = e.target
    const k = e.key
    const box = t.closest && t.closest("[data-lu-au-menu-box]")
    if (k === "Escape") {
      const had = !!this.menu || this.peeking
      if (this.peeking) { this.peeking = false; this.suspendPreviews(); this.apply() }
      if (this.menu) this.closeMenu(!!box)
      this.suspendPreviews()
      if (had) e.stopPropagation()
      return
    }
    const edge = k === "Home" || k === "End"
    if (k !== "ArrowDown" && k !== "ArrowUp" && k !== "ArrowRight" && k !== "ArrowLeft" && !edge) return
    const down = k === "ArrowDown"
    if (k === "ArrowDown" || k === "ArrowUp" || edge) {
      const list = box ? [...box.querySelectorAll("[role=menuitem]")] : this.navItems()
      if (!list.length) return
      const at = list.indexOf(t.closest ? (box ? t.closest("[role=menuitem]") : t.closest("[data-lu-au-nav]")) : t)
      let next
      // Home / End: the first and the last item, only from an item (elsewhere the page scrolls as usual)
      if (edge) { if (at < 0) return; next = k === "Home" ? 0 : list.length - 1 }
      else if (at < 0) next = down ? 0 : list.length - 1
      else next = (at + (down ? 1 : -1) + list.length) % list.length
      e.preventDefault()
      list[next].focus()
      return
    }
    const right = k === "ArrowRight"
    if (box) {
      if (!right) { e.preventDefault(); this.closeMenu(true) }
      return
    }
    const node = t.closest && t.closest("[data-lu-au-nav]")
    if (!node) return
    const parent = node.hasAttribute("data-lu-au-menu") ? node : null
    const head = node.hasAttribute("data-lu-sb-group") ? node : null
    if (parent && this.visual()) {
      if (right) { e.preventDefault(); this.openMenu(parent, true) }
      return
    }
    if (parent || head) {
      const open = parent ? !document.getElementById(parent.getAttribute("data-lu-au-kids")).hasAttribute("data-closed") : head.getAttribute("aria-expanded") === "true"
      if (right === open) return
      e.preventDefault()
      parent ? this.toggleParent(parent, right) : this.toggleGroup(head, right)
      return
    }
    // a child: Left goes back to its parent
    if (!right && node.hasAttribute("data-lu-au-of")) {
      const key = node.getAttribute("data-lu-au-of")
      const owner = [...this.el.querySelectorAll("[data-lu-sb-parent]")].find((p) => p.getAttribute("data-lu-sb-parent") === key)
      if (owner) { e.preventDefault(); owner.focus() }
    }
  },
  // The group / parent that holds the active item (`aria-current="page"`, drawn by the server or marked by
  // `active_link`): [{el, active}] for the groups and for the parents. One query for the active items, then a
  // walk of the lists of `index` (the children of a parent come by key).
  activeState() {
    const el = this.el
    const idx = this.index()
    const current = [...el.querySelectorAll(CURRENT)]
    let outside = false
    // does `box` hold an active item? (a box outside the menu is not watched: it is asked every time)
    const holds = (box) => {
      if (!box) return false
      if (el.contains(box)) return current.some((c) => c !== box && box.contains(c))
      outside = true
      return !!box.querySelector(CURRENT)
    }
    const groups = idx.groups.map((g) => ({el: g.el, key: g.key, active: holds(document.getElementById(g.el.getAttribute("aria-controls")))}))
    const parents = idx.parents.map((p) => {
      const kidsId = p.el.getAttribute("data-lu-au-kids")
      const kids = kidsId ? document.getElementById(kidsId) : null
      const own = p.el.getAttribute("aria-current") === "page"
      const child = kids ? holds(kids) : p.children.some((c) => c.getAttribute("aria-current") === "page")
      return {el: p.el, key: p.key, children: p.children, active: own || child}
    })
    this.outside = outside
    return {groups, parents}
  },
  // `activeState`, worked out again only when `aria-current` or the structure changed since the last time
  state() {
    this.index()
    if (!this.st || this.activeStale || this.outside) {
      this.st = this.activeState()
      this.activeStale = false
    }
    this.owed = false
    return this.st
  },
  // With an active group / parent only it is open; the others are closed (not remembered: it is not a choice)
  enforceActive(st) {
    if (st.groups.some((g) => g.active)) for (const g of st.groups) this.toggleGroup(g.el, g.active, true)
    if (st.parents.some((p) => p.active)) for (const p of st.parents) this.toggleParent(p.el, p.active, true)
  },
  signature(st) {
    const k = (l) => l.filter((x) => x.active).map((x) => x.key).join("|")
    return `${k(st.groups)}#${k(st.parents)}`
  },
  // The route changed (the active item is in another group): the new group opens and the others close, and
  // what the client had made sticky for the old one is replaced.
  syncActive() {
    if (!this.groupsKey) return
    const st = this.state()
    const sig = this.signature(st)
    if (sig === this.activeSig) return false
    this.activeSig = sig
    if (sig !== "#") this.enforceActive(st)
    return true
  },
  // Is the group / parent already drawn as asked? (a patch that left it alone needs nothing put back)
  bodyIs(body, open) {
    return body.hasAttribute(body.hasAttribute("data-lu-au-body") ? "data-closed" : "hidden") === !open
  },
  groupIs(head, open) {
    const body = document.getElementById(head.getAttribute("aria-controls"))
    return !body || (head.getAttribute("aria-expanded") === String(open) && this.bodyIs(body, open))
  },
  parentIs(p, open) {
    const kidsId = p.el.getAttribute("data-lu-au-kids")
    if (kidsId) {
      const kids = document.getElementById(kidsId)
      return !kids || (this.bodyIs(kids, open) && (this.visual() || p.el.getAttribute("aria-expanded") === String(open)))
    }
    return p.el.getAttribute("aria-expanded") === String(open) && p.children.every((c) => c.hasAttribute("hidden") === !open)
  },
  restoreGroups(initial) {
    if (!this.groupsKey) return
    const st = this.state()
    const sig = this.signature(st)
    const hasGroup = st.groups.some((g) => g.active)
    const hasParent = st.parents.some((p) => p.active)
    const changed = sig !== this.activeSig
    this.activeSig = sig
    // an active group / parent decides on mount and when the route changes; after that the person's clicks
    // (sticky) stand, so no saved state reopens a group that is not the active one
    if (initial || changed) this.enforceActive(st)
    // the saved state is put back after every patch; a group / parent the patch left as saved is not written again
    if (!hasGroup && (initial || !changed)) {
      for (const g of st.groups) {
        if (g.key in this.groupState && (initial || !this.groupIs(g.el, this.groupState[g.key]))) this.toggleGroup(g.el, this.groupState[g.key], true)
      }
    }
    if (!hasParent && (initial || !changed)) {
      for (const p of st.parents) {
        if (p.key in this.groupState && (initial || !this.parentIs(p, this.groupState[p.key]))) this.toggleParent(p.el, this.groupState[p.key], true)
      }
    }
    if (initial) {
      if (!hasGroup) this.dedupe(st.groups.map((g) => g.el), true)
      if (!hasParent) this.dedupe(st.parents.map((p) => p.el), false)
    }
  },
  // Old saved data may leave two open: keep one per kind in the menu (the last one chosen, else the first in the
  // page), plus the ancestors / descendants of the kept one
  dedupe(nodes, group) {
    const order = Object.keys(this.groupState)
    const attr = group ? "data-lu-sb-group" : "data-lu-sb-parent"
    const rank = (n) => order.indexOf(n.getAttribute(attr))
    const open = nodes.filter((n) => this.isOpen(n, group))
    const pref = open.map((n, i) => [n, i]).sort((x, y) => rank(y[0]) - rank(x[0]) || x[1] - y[1]).map((x) => x[0])
    const kept = []
    for (const n of pref) {
      if (kept.every((k) => this.related(k, n))) kept.push(n)
      else group ? this.toggleGroup(n, false, true) : this.toggleParent(n, false, true)
    }  },
}
