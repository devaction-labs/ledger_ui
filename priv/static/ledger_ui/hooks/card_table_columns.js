// LedgerUI.CardTableColumns: the "Colunas" menu of `card_table_columns/1` (on the element inside the popover).
//   data-lu-for     the id of the card_table (its <table>): the width of its container is measured
//   data-lu-bps     JSON of its `breakpoints`
//   data-lu-event   the event (`on_change`) pushed with `{order: [ids], hidden: [ids]}`; data-lu-target its target
//   data-lu-fit     the "Fits %{n} of %{m} at this width (%{w} px)" template of the header
//   li[data-col-id] one column (data-fixed: no switch, no handle); its `[role=switch]` is on/off
//   li[role=separator] the divider "does not fit at this width"
// Worked out here, with no round trip: how many columns fit (the table cuts the last `priority` column at
// each breakpoint the width is under, the last that is on first), the header, the place of the divider.
// A switch, a drag of the handle or Alt+Up/Down on a column push the whole new state and update the
// list at once (the app keeps the choice and sends the columns back). Fixed columns keep their place.
const ITEM = "[data-part=card-table-columns-item]"
const DIVIDER = "[data-part=card-table-columns-divider]"
const NUMBER = "[data-part=card-table-columns-number]"
const FIT = "[data-lu-fit-text]"
const THRESHOLD = 3

const parse = (text) => {
  try { const v = JSON.parse(text); return Array.isArray(v) ? v : [] } catch (_e) { return [] }
}

export default {
  mounted() {
    this.list = this.el.querySelector("[data-part=card-table-columns-list]")
    this.drag = null
    this.watching = null
    this.onClick = (e) => this.click(e)
    this.onKey = (e) => this.key(e)
    this.onDown = (e) => this.down(e)
    this.onMove = (e) => this.move(e)
    this.onUp = (e) => this.up(e)
    this.onWinKey = (e) => { if (e.key === "Escape" && this.drag) this.endDrag(false) }
    this.onResize = () => this.layout()
    this.el.addEventListener("click", this.onClick)
    this.el.addEventListener("keydown", this.onKey)
    this.el.addEventListener("pointerdown", this.onDown)
    // a switch flips its own `aria-checked` after this hook saw the click: follow the attribute
    if (typeof MutationObserver !== "undefined" && this.list) {
      this.mo = new MutationObserver(() => this.layout())
      this.mo.observe(this.list, {attributes: true, attributeFilter: ["aria-checked"], subtree: true})
    }
    this.watch()
    this.layout()
  },

  updated() {
    this.endDrag(false)
    this.watch()
    this.renumber()
    this.layout()
  },

  destroyed() {
    this.el.removeEventListener("click", this.onClick)
    this.el.removeEventListener("keydown", this.onKey)
    this.el.removeEventListener("pointerdown", this.onDown)
    this.endDrag(false)
    this.mo && this.mo.disconnect()
    this.unwatch()
  },

  // -- width ----------------------------------------------------------------------------------

  container() {
    const table = document.getElementById(this.el.dataset.luFor)
    return table && (table.closest("[data-part=table-wrap]") || table.parentElement)
  },

  watch() {
    const c = this.container()
    if (c === this.watching) return
    this.unwatch()
    this.watching = c
    if (c && typeof ResizeObserver !== "undefined") {
      this.ro = new ResizeObserver(() => this.layout())
      this.ro.observe(c)
    } else {
      window.addEventListener("resize", this.onResize)
      this.winResize = true
    }
  },

  unwatch() {
    this.ro && this.ro.disconnect()
    this.ro = null
    if (this.winResize) window.removeEventListener("resize", this.onResize)
    this.winResize = false
    this.watching = null
  },

  // -- list -----------------------------------------------------------------------------------

  items() { return Array.from(this.list.children).filter((c) => c.matches(ITEM)) },
  idOf(li) { return li.getAttribute("data-col-id") },
  fixed(li) { return li.hasAttribute("data-fixed") },

  isOn(li) {
    if (this.fixed(li)) return true
    const sw = li.querySelector("[role=switch]")
    return sw ? sw.getAttribute("aria-checked") === "true" : li.getAttribute("data-on") !== "false"
  },

  renumber() {
    this.items().forEach((li, i) => {
      const n = li.querySelector(NUMBER)
      if (n && n.textContent !== String(i + 1)) n.textContent = String(i + 1)
    })
  },

  // the header and the divider for the width of the table
  layout() {
    if (!this.list) return
    const items = this.items()
    items.forEach((li) => li.setAttribute("data-on", String(this.isOn(li))))
    const on = items.filter((li) => this.isOn(li))
    const movable = on.filter((li) => !this.fixed(li))
    const bps = parse(this.el.dataset.luBps)
    const levels = Math.max(0, Math.min(4, bps.length - 1))
    const c = this.container()
    const width = c ? Math.round(c.clientWidth || c.getBoundingClientRect().width || 0) : 0

    let cut = 0
    if (width > 0) {
      for (let p = 1; p <= Math.min(levels, movable.length); p++) if (width < bps[p - 1]) cut++
    }
    const leaving = movable.slice(movable.length - cut)

    const fit = this.el.querySelector(FIT)
    if (fit) {
      const text = (this.el.dataset.luFit || "")
        .replace("%{n}", String(on.length - cut))
        .replace("%{m}", String(on.length))
        .replace("%{w}", width > 0 ? String(width) : "…")
      if (fit.textContent !== text) fit.textContent = text
    }

    const divider = this.list.querySelector(DIVIDER)
    if (divider) {
      const before = leaving[0] || null
      if (before) {
        if (divider.nextElementSibling !== before) this.list.insertBefore(divider, before)
        divider.hidden = false
      } else {
        if (this.list.lastElementChild !== divider) this.list.appendChild(divider)
        divider.hidden = true
      }
    }
    items.forEach((li) => (leaving.includes(li) ? li.setAttribute("data-leaves", "") : li.removeAttribute("data-leaves")))
  },

  // -- state ----------------------------------------------------------------------------------

  // `on`: overrides {id: boolean} of what the DOM does not show yet
  state(on = {}) {
    const items = this.items()
    return {
      order: items.map((li) => this.idOf(li)),
      hidden: items.filter((li) => !this.fixed(li) && !(this.idOf(li) in on ? on[this.idOf(li)] : this.isOn(li))).map((li) => this.idOf(li)),
    }
  },

  push(payload) {
    const event = this.el.dataset.luEvent
    if (!event) return
    const target = this.el.dataset.luTarget
    if (target) this.pushEventTo(target, event, payload)
    else this.pushEvent(event, payload)
  },

  // the movable columns go, in `movable` order, to the places the movable ones had; the fixed ones stay
  merged(movable) {
    const rest = movable.slice()
    return this.items().map((li) => (this.fixed(li) ? this.idOf(li) : rest.shift()))
  },

  apply(order) {
    const by = new Map(this.items().map((li) => [this.idOf(li), li]))
    const divider = this.list.querySelector(DIVIDER)
    for (const id of order) {
      const li = by.get(id)
      if (li) this.list.insertBefore(li, divider)
    }
    this.renumber()
    this.layout()
  },

  // -- events ---------------------------------------------------------------------------------

  click(e) {
    const sw = e.target.closest ? e.target.closest("[role=switch]") : null
    if (!sw || !this.el.contains(sw)) return
    const li = sw.closest(ITEM)
    if (!li || this.fixed(li)) return
    // this runs before the switch flips itself: the new state is the opposite of the one it has now
    const next = sw.getAttribute("aria-checked") !== "true"
    this.push(this.state({[this.idOf(li)]: next}))
  },

  key(e) {
    if (!e.altKey || (e.key !== "ArrowUp" && e.key !== "ArrowDown")) return
    const li = e.target.closest ? e.target.closest(ITEM) : null
    if (!li || this.fixed(li)) return
    e.preventDefault()
    const movable = this.items().filter((x) => !this.fixed(x))
    const i = movable.indexOf(li)
    const j = i + (e.key === "ArrowUp" ? -1 : 1)
    if (j < 0 || j >= movable.length) return
    const ids = movable.map((x) => this.idOf(x))
    ids.splice(j, 0, ids.splice(i, 1)[0])
    this.commit(ids, li)
  },

  commit(movableIds, li) {
    this.apply(this.merged(movableIds))
    const handle = li && li.querySelector("[data-handle]")
    if (handle) handle.focus()
    this.push(this.state())
  },

  // -- drag of the handle ---------------------------------------------------------------------

  down(e) {
    const handle = e.target.closest ? e.target.closest("[data-handle]") : null
    if (!handle || (e.button != null && e.button > 0) || this.drag) return
    const li = handle.closest(ITEM)
    if (!li || this.fixed(li)) return
    this.drag = {li, handle, y0: e.clientY, pointer: e.pointerId, started: false, to: null}
    try { handle.setPointerCapture && handle.setPointerCapture(e.pointerId) } catch (_e) { /* no capture */ }
    window.addEventListener("pointermove", this.onMove)
    window.addEventListener("pointerup", this.onUp)
    window.addEventListener("pointercancel", this.onUp)
    window.addEventListener("keydown", this.onWinKey)
  },

  // where the dragged column would land: before the first other movable one whose middle is below the pointer
  target(y) {
    const d = this.drag
    const others = this.items().filter((x) => x !== d.li && !this.fixed(x))
    for (const x of others) {
      const r = x.getBoundingClientRect()
      if (y < r.top + r.height / 2) return {li: x, at: "before"}
    }
    const last = others[others.length - 1]
    return last ? {li: last, at: "after"} : null
  },

  mark(to) {
    this.items().forEach((x) => x.removeAttribute("data-drop"))
    if (to) to.li.setAttribute("data-drop", to.at)
  },

  move(e) {
    const d = this.drag
    if (!d || e.pointerId !== d.pointer) return
    if (!d.started) {
      if (Math.abs(e.clientY - d.y0) < THRESHOLD) return
      d.started = true
      d.li.setAttribute("data-dragging", "")
    }
    d.to = this.target(e.clientY)
    this.mark(d.to)
  },

  up(e) {
    const d = this.drag
    if (!d || e.pointerId !== d.pointer) return
    this.endDrag(e.type !== "pointercancel")
  },

  endDrag(commit) {
    const d = this.drag
    window.removeEventListener("pointermove", this.onMove)
    window.removeEventListener("pointerup", this.onUp)
    window.removeEventListener("pointercancel", this.onUp)
    window.removeEventListener("keydown", this.onWinKey)
    if (!d) return
    this.drag = null
    this.mark(null)
    d.li.removeAttribute("data-dragging")
    if (!(commit && d.started && d.to)) return
    const ids = this.items().filter((x) => x !== d.li && !this.fixed(x)).map((x) => this.idOf(x))
    const at = ids.indexOf(this.idOf(d.to.li)) + (d.to.at === "after" ? 1 : 0)
    ids.splice(at, 0, this.idOf(d.li))
    const before = this.items().filter((x) => !this.fixed(x)).map((x) => this.idOf(x))
    if (ids.join() === before.join()) return
    this.commit(ids, d.li)
  },
}
