// The row tooltip of `card_table/1` (`peek`): ONE element for the whole table, used by the
// `LedgerUI.CardTable` hook. Markup it reads (see `Table`):
//   <table data-lu-peek="cursor" data-lu-peek-classes='{"box","item","key","value","extra"}'>
//   <tr data-part="table-row"> cells; a cell of a column that may leave carries `data-peek-col="i"`;
//     the first cell holds `<div data-part="table-peek-data" hidden>` with one
//     `<div data-peek-col="i"><span data-peek-key/><span data-peek-value/></div>` per such column and
//     one `<div data-peek-extra>` per `peek_extra` slot.
// What it shows is the columns whose cell is `display: none` at the current width (the container
// queries decide, `getComputedStyle` reads it) and the extras. The tooltip follows the cursor
// (no delay: the first `mousemove` over a row shows it) and moves from row to row without hiding;
// it hides when the pointer leaves the table, on Esc and on a click; a focused row shows it under
// the row. `role="tooltip"`, the row gets `aria-describedby` while it is shown. Read only.
import {tableOf} from "./table_select.js"

const ROW = "tr[data-part=table-row]"
const GAP = 14

const kids = (el) => Array.from(el.children)
const gone = (cell) => {
  try { return getComputedStyle(cell).display === "none" } catch (_e) { return false }
}

export function rowPeek(root) {
  const table = tableOf(root)
  if (table.dataset.luPeek == null) return null

  let classes = null
  let box = null
  let cur = null // {row, had, w, h}
  let globals = false

  const cls = () => {
    if (!classes) {
      try { classes = JSON.parse(table.dataset.luPeekClasses || "{}") } catch (_e) { classes = {} }
    }
    return classes
  }

  const rowOf = (node) => {
    const row = node && node.closest ? node.closest(ROW) : null
    return row && root.contains(row) ? row : null
  }

  const make = () => {
    if (box) return box
    box = document.createElement("div")
    box.id = (table.id || "table") + "-peek"
    box.setAttribute("data-part", "row-peek")
    box.setAttribute("role", "tooltip")
    box.className = cls().box || ""
    box.hidden = true
    document.body.appendChild(box)
    return box
  }

  const el = (tag, className) => {
    const n = document.createElement(tag)
    if (className) n.className = className
    return n
  }

  const copy = (src, className) => {
    const n = src.cloneNode(true)
    n.removeAttribute("id")
    n.querySelectorAll("[id]").forEach((x) => x.removeAttribute("id"))
    n.className = className || ""
    for (const a of ["data-peek-key", "data-peek-value", "data-peek-extra"]) n.removeAttribute(a)
    return n
  }

  // Fills the box with what left in `row`; false when there is nothing to show.
  const fill = (row) => {
    const data = row.querySelector("[data-part=table-peek-data]")
    if (!data) return false
    const left = new Set(kids(row).filter((c) => c.hasAttribute("data-peek-col") && gone(c)).map((c) => c.getAttribute("data-peek-col")))
    const c = cls()
    const nodes = []
    for (const part of kids(data)) {
      if (part.hasAttribute("data-peek-extra")) {
        nodes.push(copy(part, c.extra))
      } else if (left.has(part.getAttribute("data-peek-col"))) {
        const item = el("div", c.item)
        const k = part.querySelector("[data-peek-key]")
        const v = part.querySelector("[data-peek-value]")
        const key = el("span", c.key)
        key.textContent = k ? k.textContent.trim() : ""
        item.appendChild(key)
        if (v) item.appendChild(copy(v, c.value))
        nodes.push(item)
      }
    }
    if (nodes.length === 0) return false
    make().replaceChildren(...nodes)
    return true
  }

  const place = (x, y, below) => {
    const r = cur
    let left = x + GAP
    let top = y + GAP
    if (left + r.w > window.innerWidth - 8) left = Math.max(8, x - r.w - GAP)
    if (top + r.h > window.innerHeight - 8) top = Math.max(8, below != null ? below : y - r.h - GAP)
    box.style.transform = `translate3d(${Math.round(left)}px, ${Math.round(top)}px, 0)`
  }

  const describe = (row, on) => {
    if (on) {
      cur.had = row.getAttribute("aria-describedby")
      row.setAttribute("aria-describedby", cur.had ? cur.had + " " + box.id : box.id)
    } else if (cur.had == null) row.removeAttribute("aria-describedby")
    else row.setAttribute("aria-describedby", cur.had)
  }

  const keys = (e) => { if (e.key === "Escape" && cur) hide() }
  const reflow = () => refresh()
  const listen = (on) => {
    if (on === globals) return
    globals = on
    const f = on ? "addEventListener" : "removeEventListener"
    document[f]("keydown", keys)
    window[f]("resize", reflow)
  }

  const hide = () => {
    if (box) box.hidden = true
    if (!cur) return
    describe(cur.row, false)
    cur = null
    listen(false)
  }

  // Shows the tooltip of `row`; from one row to the next the box stays where it is (nothing hides).
  const open = (row) => {
    if (row.hasAttribute("data-open")) return hide() || false
    if (cur && cur.row === row) return true
    if (cur) {
      describe(cur.row, false)
      cur = null
    }
    if (!fill(row)) return hide() || false
    box.hidden = false
    cur = {row, had: null, w: box.offsetWidth, h: box.offsetHeight, at: null}
    describe(row, true)
    listen(true)
    return true
  }

  // the width or the content changed: rebuild what is shown
  const refresh = () => {
    if (!cur) return
    if (!cur.row.isConnected) return hide()
    if (!fill(cur.row)) return hide()
    cur.w = box.offsetWidth
    cur.h = box.offsetHeight
    if (cur.at) place(cur.at.x, cur.at.y, cur.at.below)
  }

  const onMove = (e) => {
    const row = rowOf(e.target)
    if (!row) return hide()
    if (!open(row)) return
    cur.at = {x: e.clientX, y: e.clientY}
    place(e.clientX, e.clientY)
  }

  const onLeave = () => hide()
  const onClick = () => hide()
  const onFocusIn = (e) => {
    if (e.target.matches && e.target.matches(ROW) && rowOf(e.target) && open(e.target)) {
      const r = e.target.getBoundingClientRect()
      cur.at = {x: r.left + 16, y: r.bottom - GAP + 4, below: r.top - cur.h - 4}
      place(cur.at.x, cur.at.y, cur.at.below)
    }
  }
  const onFocusOut = (e) => { if (cur && e.target === cur.row) hide() }

  root.addEventListener("mousemove", onMove)
  root.addEventListener("mouseleave", onLeave)
  root.addEventListener("click", onClick)
  root.addEventListener("focusin", onFocusIn)
  root.addEventListener("focusout", onFocusOut)

  return {
    sync: refresh,
    shown: () => cur != null,
    box: () => box,
    destroy() {
      hide()
      root.removeEventListener("mousemove", onMove)
      root.removeEventListener("mouseleave", onLeave)
      root.removeEventListener("click", onClick)
      root.removeEventListener("focusin", onFocusIn)
      root.removeEventListener("focusout", onFocusOut)
      if (box) box.remove()
      box = null
    },
  }
}
