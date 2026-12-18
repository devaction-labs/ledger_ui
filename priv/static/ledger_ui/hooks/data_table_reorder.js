// LedgerUI.DataTableReorder: drag a row of a `data_table` (`reorder`) by its handle. The server's render is
// the new order: nothing is moved in the browser; a drop pushes `{id, before, index}` to `data-event`
// (`data-target` when there is one).
//
// The handle is the label of the row's checkbox (`[data-lu-grip]`; its dots are the label's `::before`, outside
// the box of the checkbox, so a press that lands on the label itself and not on the input is a press on the
// handle). Rows are the `<tr>` of the body that have `data-id`. While dragging, the row is `data-dragging`
// (dimmed by its own utilities) and the row under the pointer carries `data-drop="before"` or `"after"` (a
// line over or under it, also styled by utilities). Escape cancels. A press that does not move 4px is a
// click: it toggles the checkbox as it always did; one that moved does not.
const MOVE_THRESHOLD = 4
const GRIP = "[data-lu-grip]"

export default {
  mounted() {
    this.drag = null
    this.onDown = (e) => this.down(e)
    this.onMove = (e) => this.move(e)
    this.onUp = (e) => this.up(e)
    this.onKey = (e) => { if (e.key === "Escape" && this.drag) this.finish(false) }
    // After a drag the browser still sends a `click` to the label: it must not toggle the box.
    this.onClick = (e) => {
      if (!this.swallow) return
      this.swallow = false
      e.preventDefault()
      e.stopPropagation()
    }
    this.el.addEventListener("pointerdown", this.onDown)
    this.el.addEventListener("click", this.onClick, true)
  },

  destroyed() {
    this.el.removeEventListener("pointerdown", this.onDown)
    this.el.removeEventListener("click", this.onClick, true)
    this.teardown()
  },

  rows() { return Array.from(this.el.querySelectorAll("tbody > tr[data-id]")) },

  down(e) {
    if (e.button != null && e.button !== 0) return
    const grip = e.target.closest && e.target.closest(GRIP)
    // the box of the checkbox is the input: only the label around it is the handle
    if (!grip || e.target.tagName === "INPUT" || !this.el.contains(grip)) return
    const row = grip.closest("tr[data-id]")
    if (!row) return
    this.drag = {row, id: row.dataset.id, y: e.clientY, active: false, over: null, side: null}
    window.addEventListener("pointermove", this.onMove)
    window.addEventListener("pointerup", this.onUp)
    window.addEventListener("keydown", this.onKey)
  },

  move(e) {
    const d = this.drag
    if (!d) return
    if (!d.active) {
      if (Math.abs(e.clientY - d.y) < MOVE_THRESHOLD) return
      d.active = true
      this.swallow = true
      d.row.setAttribute("data-dragging", "")
      e.preventDefault && e.preventDefault()
    }
    this.mark(this.target(e.clientY))
  },

  // The row the pointer is on and the half of it: over the top half, before it; under, after it.
  target(y) {
    for (const row of this.rows()) {
      if (row === this.drag.row) continue
      const r = row.getBoundingClientRect()
      if (y >= r.top && y < r.bottom) return {row, side: y < r.top + r.height / 2 ? "before" : "after"}
    }
    return null
  },

  mark(t) {
    const d = this.drag
    if (d.over && (!t || d.over !== t.row)) d.over.removeAttribute("data-drop")
    d.over = t && t.row
    d.side = t && t.side
    if (t) t.row.setAttribute("data-drop", t.side)
  },

  up() { this.finish(true) },

  // The id of the row the dragged one lands before ("" at the end) and its index among the others.
  finish(commit) {
    const d = this.drag
    if (!d) return
    const moved = d.active && d.over
    let payload = null
    if (commit && moved) {
      const others = this.rows().filter((r) => r !== d.row)
      const at = others.indexOf(d.over) + (d.side === "after" ? 1 : 0)
      payload = {id: d.id, before: others[at] ? others[at].dataset.id : "", index: at}
    }
    this.teardown()
    if (payload) {
      const target = this.el.getAttribute("data-target")
      const event = this.el.getAttribute("data-event")
      if (!event) return
      if (target) this.pushEventTo(target, event, payload)
      else this.pushEvent(event, payload)
    }
  },

  teardown() {
    const d = this.drag
    this.drag = null
    window.removeEventListener("pointermove", this.onMove)
    window.removeEventListener("pointerup", this.onUp)
    window.removeEventListener("keydown", this.onKey)
    if (d) {
      d.row.removeAttribute("data-dragging")
      if (d.over) d.over.removeAttribute("data-drop")
      // the click that follows a press that did not move is a real click
      if (!d.active) this.swallow = false
      else setTimeout(() => { this.swallow = false }, 0)
    }
  }
}
