// LedgerUI.Tabs: switches tabs in the browser (click, arrows, Home/End), no round trip.
//
// The server renders the ARIA (`role="tablist"`/`tab`/`tabpanel`, aria-selected, aria-controls, the
// roving tabindex, aria-orientation) and the `data-state="on"` attribute on the selected tab (ids are
// "<id>-tab-<name>", panels "<id>-panel-<name>"); the hook only updates aria-selected/tabindex/`data-state`
// as the selection changes (the tab utilities read it), shows the matching panel and reports the choice (`data-on-change`,
// `data-on-change-js`, `data-target`) and the bubbling `ledger:change` event.
//
// A choice made in the browser survives patches; when the server changes the selected tab the
// server wins.
//
// `data-lu-persist` (tabs that are not links: no `patch`, no route per tab): the chosen tab is UI state, so
// it lives in the browser. It is kept with the storage of `LedgerUI.Persist` (sessionStorage, or localStorage
// with `data-lu-storage="local"`) under `lu:tabs:<location.pathname>:<id>` and, on mount, a saved tab that
// differs from the server's one is chosen again with a click on it: the hook selects it and LiveView pushes
// what the tab pushes (`phx-click` of `folder_tabs/1`, `data-on-change` of `tabs/1`). A saved tab that no
// longer exists or is disabled is ignored. Tabs that are links keep their state in the URL: nothing is stored.
//
// `data-lu-covers="b c"` on a tab (`covers` of the `:tab` slot): the app hides tab `b` by CSS (a media query) and shows the
// content of both. While the chosen tab is `display: none` and a visible tab covers it, that tab is painted as the chosen
// one (`data-state="on"`, `aria-selected="true"`, or `aria-current="page"` on a link, `tabindex="0"`, `data-lu-covering`)
// and the hidden one gets `tabindex="-1"`; the chosen name (`this.current`, the saved one, the server's) stays the hidden
// tab's, so a taller screen goes back to it. The panels of the group show together. Looked at again on mount, on every
// patch, on a selection and when the window or the list changes size. Without `covers` none of it runs.
//
// In `tabs/1` the chosen surface (the fill, or the line of `line`) slides to the tab the person picked (lib/slide.js);
// a link tab slides when its patch arrives. `folder_tabs/1` has its own movement (a view transition).

import {keep} from "../lib/keep.js"
import {Slide, surfaceOf} from "../lib/slide.js"
import {load, save} from "./persist.js"

const PAINTED = ["data-state", "aria-selected", "aria-current", "tabindex", "aria-controls"]

const snap = (el, names) => names.map((n) => [n, el.getAttribute(n)])

const restore = (el, saved) => {
  for (const [n, v] of saved) v === null ? el.removeAttribute(n) : el.setAttribute(n, v)
}

const shown = (el) => window.getComputedStyle(el).display !== "none"

export default {
  mounted() {
    this.sliding = new Slide()
    this.onClick = (e) => {
      if (e.target.closest('a[data-part="tab"]')) this.leaving = this.chosen()
      const tab = e.target.closest('[role="tab"]')
      if (!tab || !this.list.contains(tab) || tab.disabled) return
      this.select(tab, true)
    }
    this.onKey = (e) => this.key(e)
    this.list = this.findList()
    this.list.addEventListener("click", this.onClick)
    this.list.addEventListener("keydown", this.onKey)
    this.serverSel = this.selectedName()
    this.current = this.serverSel
    this.sync()
    this.watch()
    if (!this.restore()) this.remember()
  },

  updated() {
    const list = this.findList()
    if (list !== this.list) {
      this.list.removeEventListener("click", this.onClick)
      this.list.removeEventListener("keydown", this.onKey)
      this.list = list
      this.list.addEventListener("click", this.onClick)
      this.list.addEventListener("keydown", this.onKey)
      this.unwatch()
    }
    const fromServer = this.selectedName()
    if (fromServer !== this.serverSel) {
      this.serverSel = fromServer
      this.current = fromServer
    }
    this.sync()
    this.watch()
    this.sliding.hold()
    const left = this.leaving
    if (left && this.chosenTab() !== left.tab) {
      this.leaving = null
      this.slide(left)
    }
    this.remember()
  },

  destroyed() {
    this.unwatch()
    this.uncover()
    this.sliding.stop()
    this.list.removeEventListener("click", this.onClick)
    this.list.removeEventListener("keydown", this.onKey)
  },

  findList() {
    return this.el.matches('[role="tablist"]')
      ? this.el
      : this.el.querySelector('[role="tablist"]') || this.el
  },

  tabs() {
    return Array.from(this.list.querySelectorAll(':scope > [role="tab"]'))
  },

  linkOn() {
    return !!this.list.querySelector(':scope > [data-part="tab"][data-state="on"]:not([role="tab"])')
  },

  prefix() {
    return `${this.el.id}-tab-`
  },

  nameOf(tab) {
    const named = tab.getAttribute("data-lu-name") // a link tab has no id: the server names it when a tab covers another
    if (named !== null) return named
    return tab.id.startsWith(this.prefix()) ? tab.id.slice(this.prefix().length) : tab.id
  },

  selectedName() {
    const tab = this.tabs().find((t) => t.getAttribute("data-state") === "on" && !t.hasAttribute("data-lu-covering"))
    return tab ? this.nameOf(tab) : null
  },

  panel(name) {
    return document.getElementById(`${this.el.id}-panel-${name}`)
  },

  // Paints `this.current` into the DOM (classes, ARIA, panels).
  sync() {
    this.uncover()
    const tabs = this.tabs()
    let current = this.current
    // A link tab (no `role="tab"`) carries the selection in the URL: while one is `on`, no button tab
    // takes over as the first one (that showed two selected tabs next to a `soon` tab).
    if (!tabs.some((t) => this.nameOf(t) === current)) current = tabs.length && !this.linkOn() ? this.nameOf(tabs[0]) : null
    this.current = current
    for (const tab of tabs) {
      const name = this.nameOf(tab)
      const on = name === current
      if (on) tab.setAttribute("data-state", "on")
      else tab.removeAttribute("data-state")
      tab.setAttribute("aria-selected", String(on))
      tab.setAttribute("tabindex", on ? "0" : "-1")
      const panel = this.panel(name)
      if (panel) {
        tab.setAttribute("aria-controls", panel.id)
        keep(this, panel, ["hidden"])
        panel.hidden = !on
      }
    }
    if (this.hasCovers()) this.linkPanels()
    this.cover()
  },

  // A group shown together unhid the panels of its tabs, and the loop above only looks at the `role="tab"` ones.
  linkPanels() {
    for (const t of this.allTabs()) {
      const panel = t.getAttribute("role") !== "tab" && this.panel(this.nameOf(t))
      if (!panel) continue
      keep(this, panel, ["hidden"])
      panel.hidden = t.getAttribute("data-state") !== "on"
    }
  },

  // ---- a tab that stands for a hidden one (`data-lu-covers`)

  allTabs() {
    return Array.from(this.list.querySelectorAll(':scope > [data-part="tab"]'))
  },

  hasCovers() {
    return !!this.list.querySelector(':scope > [data-part="tab"][data-lu-covers]')
  },

  // Looks at the screen: the chosen tab is hidden and a visible one covers it -> that one is painted; the panels of the group show together.
  cover() {
    this.cov = null
    const all = this.allTabs()
    const covers = all.filter((t) => t.hasAttribute("data-lu-covers"))
    if (!covers.length) return
    const chosen = all.find((t) => t.getAttribute("data-state") === "on")
    if (!chosen) return
    for (const x of covers) {
      if (x.disabled || !shown(x)) continue
      const names = x.getAttribute("data-lu-covers").split(/\s+/).filter(Boolean)
      const hidden = all.filter((t) => t !== x && names.includes(this.nameOf(t)) && !shown(t))
      const group = [x, ...hidden]
      if (!hidden.length || !group.includes(chosen)) continue
      const cov = {cover: x, snap: null, covered: null, coveredSnap: null}
      if (chosen !== x) {
        cov.snap = snap(x, PAINTED)
        cov.covered = chosen
        cov.coveredSnap = snap(chosen, ["tabindex"])
        x.setAttribute("data-state", "on")
        x.setAttribute(x.getAttribute("role") === "tab" ? "aria-selected" : "aria-current", x.getAttribute("role") === "tab" ? "true" : "page")
        x.setAttribute("tabindex", "0")
        x.setAttribute("data-lu-covering", "")
        chosen.setAttribute("tabindex", "-1")
      }
      this.cov = cov
      this.showGroup(x, group)
      return
    }
  },

  // The panels of the group show together; the tab that covers controls all of them.
  showGroup(x, group) {
    const ids = []
    for (const t of group) {
      const panel = this.panel(this.nameOf(t))
      if (!panel) continue
      keep(this, panel, ["hidden"])
      panel.hidden = false
      ids.push(panel.id)
    }
    if (ids.length && x.getAttribute("role") === "tab") {
      if (!this.cov.snap) this.cov.snap = snap(x, ["aria-controls"])
      x.setAttribute("aria-controls", ids.join(" "))
    }
  },

  // Undoes what `cover()` painted (when a patch did not rewrite the tab already).
  uncover() {
    const cov = this.cov
    this.cov = null
    if (!cov || !cov.snap) return
    if (cov.covered && !cov.cover.hasAttribute("data-lu-covering")) return
    restore(cov.cover, cov.snap)
    cov.cover.removeAttribute("data-lu-covering")
    if (cov.covered) restore(cov.covered, cov.coveredSnap)
  },

  // The window and the list change size: a tab may have been hidden or shown by the app's CSS.
  watch() {
    if (!this.hasCovers()) return this.unwatch()
    if (this.onSize) return
    this.onSize = () => this.sync()
    window.addEventListener("resize", this.onSize)
    if (typeof ResizeObserver !== "undefined") {
      this.resizeObs = new ResizeObserver(this.onSize)
      this.resizeObs.observe(this.list)
    }
  },

  unwatch() {
    if (!this.onSize) return
    window.removeEventListener("resize", this.onSize)
    if (this.resizeObs) this.resizeObs.disconnect()
    this.resizeObs = null
    this.onSize = null
  },

  select(tab, report) {
    const name = this.nameOf(tab)
    const changed = name !== this.current
    const left = changed && report ? this.chosen() : null
    this.current = name
    this.sync()
    if (left) this.slide(left)
    this.remember()
    if (report && changed) this.report(name)
  },

  // ---- the slide of the chosen surface

  chosenTab() {
    const covering = this.list.querySelector(':scope > [data-part="tab"][data-lu-covering]')
    if (covering) return covering
    return this.list.querySelector(':scope > [data-part="tab"][data-state="on"]')
  },

  // The chosen tab, its surface and where it is, read before the choice changes. null when there is nothing to slide.
  chosen() {
    if (this.list.getAttribute("data-part") !== "tabs-list") return null
    const tab = this.chosenTab()
    const surface = tab && (this.sliding.active() ? this.sliding.surface : surfaceOf(tab)) // on its way, the tab has its own off
    return surface ? {tab, surface, rect: this.sliding.rect(tab, surface)} : null
  },

  slide({tab, surface, rect}) {
    const items = Array.from(this.list.querySelectorAll(':scope > [data-part="tab"]'))
    this.sliding.run({host: this.list, items, from: rect, to: this.chosenTab(), was: tab, surface})
  },

  // ---- the chosen tab per route (`data-lu-persist`)

  persists() {
    return this.el.hasAttribute("data-lu-persist") && !!this.el.id &&
      !this.tabs().some((t) => t.hasAttribute("data-phx-link"))
  },

  storeKey() {
    return `lu:tabs:${window.location.pathname}:${this.el.id}`
  },

  // Chooses the saved tab again; true when it asked for one (the answer writes the storage).
  restore() {
    if (!this.persists()) return false
    const saved = load(this.storeKey(), this.el.getAttribute("data-lu-storage"))
    if (!saved || typeof saved.value !== "string" || saved.value === this.current) return false
    const tab = this.tabs().find((t) => this.nameOf(t) === saved.value)
    if (tab) {
      if (tab.disabled) return false
      tab.click()
      return true
    }
    // folder_tabs: the tab is in the `+N` menu, where the item carries the same `phx-value-tab`
    const item = Array.from(this.el.querySelectorAll("[phx-value-tab]"))
      .find((n) => n.getAttribute("phx-value-tab") === saved.value)
    if (!item) return false
    item.click()
    return true
  },

  remember() {
    if (this.current == null || !this.persists()) return
    const key = this.storeKey()
    const raw = JSON.stringify(this.current)
    if (this.kept === key + raw) return
    if (save(key, raw, this.el.getAttribute("data-lu-storage"))) this.kept = key + raw
  },

  report(name) {
    const detail = {id: this.el.id, value: name, tab: name}
    this.el.dispatchEvent(new CustomEvent("ledger:change", {bubbles: true, detail}))
    const event = this.el.getAttribute("data-on-change")
    const js = this.el.getAttribute("data-on-change-js")
    const target = this.el.getAttribute("data-target")
    const payload = {id: detail.id, value: name, tab: name}
    if (event) target ? this.pushEventTo(target, event, payload) : this.pushEvent(event, payload)
    if (js) this.liveSocket.execJS(this.el, js)
  },

  key(e) {
    const vertical = this.list.getAttribute("aria-orientation") === "vertical"
    const prev = vertical ? "ArrowUp" : "ArrowLeft"
    const next = vertical ? "ArrowDown" : "ArrowRight"
    const covers = this.hasCovers()
    const tabs = this.tabs().filter((t) => !t.disabled && !t.hidden && (!covers || shown(t)))
    const i = tabs.indexOf(document.activeElement)
    let target = null
    if (e.key === next) target = tabs[(i + 1) % tabs.length]
    else if (e.key === prev) target = tabs[(i - 1 + tabs.length) % tabs.length]
    else if (e.key === "Home") target = tabs[0]
    else if (e.key === "End") target = tabs[tabs.length - 1]
    if (!target || i < 0) return
    e.preventDefault()
    target.focus()
    // A tab that asks the server (`phx-click`) or is a link (`<a data-phx-link>`, folder_tabs) is
    // activated by its own click, so the event is pushed / the patch is followed (the click selects it).
    if (target.hasAttribute("phx-click") || target.hasAttribute("data-phx-link")) target.click()
    else this.select(target, true)
  },
}
