// LedgerUI.Flow: redraws the connections of `<.flow>` from the real node boxes and drags nodes.
// With `data-branch` (the `steps` attr) it also branches in the browser: the `+` handles of a card
// open a menu, the chosen kind becomes a new card (cloned from the `<template data-flow-template>`s
// the component renders, so the hook holds no class names) joined by a connection; a condition
// also opens its "Sim"/"Não" ghost cards. It reads `data-part`/`data-*` only.
//
// The server lays the board out and renders the connection paths (no JavaScript needed to see
// it); this hook corrects the paths with the measured node heights and, when the board has
// `data-move-event`, lets a node be dragged with the pointer. A drop pushes
// `{id, x, y}` (the stage position of the node) to that event (to `phx-target` when set); the
// connections follow the node while it moves. Pointer events, clean-up in `destroyed`.
//
// A drag costs one update a frame: `pointermove` only keeps the last position, the frame writes it
// and redraws the connections of that node, and those it may cross or stop crossing, from boxes
// measured once (the other cards do not move). The drop applies the last position at once and
// redraws the whole board.
//
// Motion (all through `play`, which `prefers-reduced-motion` turns off): a new card rises in place while its connection is
// drawn, the cards of a branch follow it, the menu opens from the side of its handle and the zoom glides from the scale on
// screen. None of it is state: the board is already in its end state when an animation starts.
import {reduced} from "../lib/motion.js"

const RADIUS = 16
const GAP = 72
const INTERACTIVE = "a,button,input,select,textarea,label,[contenteditable],[data-no-drag]"
const EASE = "cubic-bezier(.2,.8,.2,1)" // --lu-enter-ease
const BRANCH_DELAY = 80 // ms: the cards of a branch come after the card they hang from
const SVGNS = "http://www.w3.org/2000/svg"

// The route of a connection added in the browser, from the box `a` to the box `b` on side `side`
// (`b` below, `r` right, `l` left); boxes are {x, y, w, h} in stage pixels.
const route = (a, b, side) => {
  if (side === "r" || side === "l") {
    const R = side === "r"
    const x1 = R ? a.x + a.w : a.x
    const y1 = a.y + a.h / 2
    let x2 = R ? b.x : b.x + b.w
    let y2 = b.y + b.h / 2
    if (R ? x2 < x1 + 12 : x2 > x1 - 12) {
      x2 = b.x + b.w / 2
      y2 = b.y
      return `M${x1} ${y1} C${x1 + (R ? 40 : -40)} ${y1} ${x2} ${y2 - 40} ${x2} ${y2}`
    }
    const k = Math.max(30, Math.abs(x2 - x1) / 2) * (R ? 1 : -1)
    return `M${x1} ${y1} C${x1 + k} ${y1} ${x2 - k} ${y2} ${x2} ${y2}`
  }
  const sx = a.x + a.w / 2
  const sy = a.y + a.h
  const tx = b.x + b.w / 2
  const ty = b.y
  if (ty - sy > 16) {
    if (Math.abs(tx - sx) < 3) return `M${sx} ${sy} V${ty}`
    const mid = sy + Math.min(28, (ty - sy) / 2)
    const r = Math.min(12, Math.abs(tx - sx) / 2, (ty - sy) / 2)
    const dir = tx > sx ? 1 : -1
    return `M${sx} ${sy} V${mid - r} Q${sx} ${mid} ${sx + dir * r} ${mid} H${tx - dir * r} Q${tx} ${mid} ${tx} ${mid + r} V${ty}`
  }
  const right = b.x > a.x + a.w / 2
  const x1 = right ? a.x + a.w : a.x
  const y1 = a.y + a.h / 2
  const x2 = right ? b.x : b.x + b.w
  const y2 = b.y + b.h / 2
  const k = Math.max(40, Math.abs(x2 - x1) / 2) * (right ? 1 : -1)
  return `M${x1} ${y1} C${x1 + k} ${y1} ${x2 - k} ${y2} ${x2} ${y2}`
}

// The curve of `variant="compact"`: both control points at the middle of the gap.
const bezier = (sx, sy, ex, ey) => {
  const mid = sy + Math.max(ey - sy, 2) / 2
  return `M${sx} ${sy} C${sx} ${mid} ${ex} ${mid} ${ex} ${ey}`
}

const ZOOM_MIN = 0.5
const ZOOM_MAX = 2
const ZOOM_STEP = 0.1

const box = (n) => ({x: n.offsetLeft, y: n.offsetTop, w: n.offsetWidth, h: n.offsetHeight})

// One update a frame; where there is no `requestAnimationFrame` the work runs at once.
const frame = (fn) => (typeof requestAnimationFrame === "function" ? requestAnimationFrame(fn) : (fn(), null))
const pair = (from, to) => from + "\u0000" + to

// The animation of `el`, or null when it must not move (or cannot: no Web Animations).
const play = (el, frames, opts) =>
  typeof el.animate !== "function" || reduced() ? null : el.animate(frames, {easing: EASE, fill: "backwards", ...opts})

const path = (sx, sy, ex, ey, mid = sy + Math.max(ey - sy, 2) / 2) => {
  const dx = ex - sx
  if (Math.abs(dx) < 1) return `M${sx} ${sy} V${ey}`
  const r = Math.max(0, Math.min(RADIUS, Math.abs(dx) / 2, mid - sy, ey - mid))
  const dir = dx > 0 ? 1 : -1
  return `M${sx} ${sy} V${mid - r} Q${sx} ${mid} ${sx + dir * r} ${mid} H${ex - dir * r} Q${ex} ${mid} ${ex} ${mid + r} V${ey}`
}

// Whether the card `c` stands on the way down from `sx` (from `top` to `sy`) of a connection.
const blocks = (c, sx, top, sy) => sx > c.x - 8 && sx < c.x + c.w + 8 && c.y < sy && c.y + c.h > top

// The path of a connection between the boxes `a` and `b`, and where its label goes (`lx`/`ly`; a
// connection added in the browser has `side` and its label is measured on the path instead).
// A gap taller than `GAP` (a card shorter than the row the server reserved, or an edge that skips
// rows) keeps the turn in the last `GAP` px above the target. The line still leaves the card
// `a`, unless one of the `cards` stands in the way: then only that last stretch is drawn.
const shape = (a, b, side, curve, cards) => {
  if (side) return {d: route(a, b, side)}
  const sx = a.x + a.w / 2
  const top = a.y + a.h
  let sy = top
  const ex = b.x + b.w / 2
  const ey = b.y
  let d
  if (curve === "bezier") d = bezier(sx, sy, ex, ey)
  else {
    if (ey - sy > GAP + 8) sy = ey - GAP
    const free = sy > top && !cards.some((c) => blocks(c, sx, top, sy))
    d = path(sx, free ? top : sy, ex, ey, sy + Math.max(ey - sy, 2) / 2)
  }
  return {d, lx: (sx + ex) / 2, ly: sy + Math.max(ey - sy, 2) / 2}
}

export default {
  mounted() {
    this.drag = null
    this.scale = 1
    this.count = 0
    this.menuCtx = null
    this.onDown = (e) => this.down(e)
    this.onMove = (e) => this.move(e)
    this.onUp = (e) => this.up(e)
    this.el.addEventListener("pointerdown", this.onDown)
    this.onZoom = (e) => {
      const b = e.target.closest("[data-flow-zoom]")
      if (b && this.el.contains(b)) this.zoom(b.dataset.flowZoom)
    }
    this.el.addEventListener("click", this.onZoom)
    if (this.branching()) {
      this.onClick = (e) => this.click(e)
      this.onKey = (e) => this.key(e)
      this.onOutside = (e) => { if (this.menu() && !this.menu().contains(e.target) && !e.target.closest("[data-part=flow-handle],[data-ghost]")) this.closeMenu() }
      this.el.addEventListener("click", this.onClick)
      document.addEventListener("click", this.onOutside)
      document.addEventListener("keydown", this.onKey)
    }
    this.redraw()
  },

  updated() {
    this.applyScale()
    this.redraw()
  },

  destroyed() {
    this.el.removeEventListener("pointerdown", this.onDown)
    this.el.removeEventListener("click", this.onZoom)
    if (this.onClick) {
      this.el.removeEventListener("click", this.onClick)
      document.removeEventListener("click", this.onOutside)
      document.removeEventListener("keydown", this.onKey)
    }
    this.stop()
  },

  // Zoom of the stage (`data-flow-zoom="in|out|fit"` buttons): a CSS scale from the top centre, so
  // the offsets of the cards stay in stage pixels and a drag divides the pointer movement by it.
  zoom(kind) {
    const next = kind === "fit" ? 1 : this.scale + (kind === "in" ? ZOOM_STEP : -ZOOM_STEP)
    const scale = Math.min(ZOOM_MAX, Math.max(ZOOM_MIN, Math.round(next * 100) / 100))
    if (scale === this.scale) return
    this.scale = scale
    const stage = this.stage()
    const from = stage && getComputedStyle(stage).transform // in the middle of a zoom: where it is now
    if (this.zooming) this.zooming.cancel()
    this.applyScale()
    this.zooming = stage && play(stage, [{transform: from || "none"}, {transform: `scale(${scale})`}], {duration: 180})
  },

  applyScale() {
    const stage = this.stage()
    if (!stage) return
    stage.style.transformOrigin = "top center"
    stage.style.transform = this.scale === 1 ? "" : `scale(${this.scale})`
    const value = this.el.querySelector("[data-flow-zoom-value]")
    if (value) value.textContent = Math.round(this.scale * 100) + "%"
  },

  branching() { return this.el.hasAttribute("data-branch") },
  stage() { return this.el.querySelector("[data-flow-stage]") },
  menu() { return this.el.querySelector("[data-part=flow-menu]") },

  nodes() {
    const map = new Map()
    this.el.querySelectorAll("[data-node]").forEach((n) => map.set(n.dataset.node, n))
    return map
  },

  // Paths and labels from the real boxes (offsets are relative to the stage): every box is read
  // first, then everything is written. It also indexes the connections (and their labels) by card,
  // which is what a drag redraws; every change of the board ends here, so the index is never stale.
  redraw() {
    const nodes = this.nodes()
    const labels = new Map()
    this.el.querySelectorAll("[data-edge-label]").forEach((l) => {
      if (l.dataset.from === undefined || l.dataset.to === undefined) return
      const k = pair(l.dataset.from, l.dataset.to)
      if (labels.has(k)) labels.get(k).push(l)
      else labels.set(k, [l])
    })
    const curve = this.el.dataset.luCurve
    const boxes = new Map()
    const boxOf = (n) => {
      if (!boxes.has(n)) boxes.set(n, box(n))
      return boxes.get(n)
    }
    const cards = Array.from(nodes.values(), boxOf)
    const index = new Map()
    const jobs = []
    const gone = []
    this.el.querySelectorAll("path[data-edge]").forEach((p) => {
      const side = p.dataset.side || ""
      const a = nodes.get(p.dataset.from)
      const b = nodes.get(p.dataset.to)
      const found = labels.get(pair(p.dataset.from, p.dataset.to))
      if (!a || !b) {
        // a connection added in the browser leaves with its card
        if (side) { gone.push(p); if (found && found.length) gone.push(found.shift()) }
        return
      }
      const e = {p, a, b, side, label: (found && found[0]) || null}
      for (const n of a === b ? [a] : [a, b]) {
        if (index.has(n)) index.get(n).push(e)
        else index.set(n, [e])
      }
      jobs.push({e, s: shape(boxOf(a), boxOf(b), side, curve, cards)})
    })
    this.edges = index
    this.boxes = boxes
    if (this.drag) this.drag.geo = null
    gone.forEach((el) => el.remove())
    this.write(jobs)
  },

  // Writes the paths and the labels of `jobs` (`{e, s}`: a connection and its `shape`). The labels
  // of the connections added in the browser sit on the path, so they are measured after every path
  // is written, in one pass.
  write(jobs) {
    const measured = []
    for (const {e, s} of jobs) {
      e.p.setAttribute("d", s.d)
      if (!e.label) continue
      if (s.lx === undefined) measured.push(e)
      else {
        e.label.style.left = s.lx + "px"
        e.label.style.top = s.ly + "px"
      }
    }
    if (!measured.length) return
    const points = measured.map((e) => e.p.getPointAtLength(e.p.getTotalLength() * 0.55))
    measured.forEach((e, i) => {
      e.label.style.left = points[i].x + "px"
      e.label.style.top = points[i].y + "px"
    })
  },

  // The stage grows with the cards so none is cut off.
  grow() {
    const stage = this.stage()
    let w = 0
    let h = 0
    this.nodes().forEach((n) => { w = Math.max(w, n.offsetLeft + n.offsetWidth + 24); h = Math.max(h, n.offsetTop + n.offsetHeight + 40) })
    if (w > stage.offsetWidth) stage.style.width = w + "px"
    if (h > stage.offsetHeight) stage.style.height = h + "px"
  },

  // What a drag reads once: the size of the dragged card, the boxes of the cards it is connected to,
  // the other connections the dragged card can block or free (`far`: free of every other card, so
  // only it decides) and, when the stage grows, how far the other cards reach. `redraw` clears it (`drag.geo`).
  measure(d) {
    const g = {w: d.node.offsetWidth, h: d.node.offsetHeight, boxes: new Map(), grow: this.branching(), stage: this.stage(), ow: 0, oh: 0, sw: null, sh: null}
    for (const e of this.edges.get(d.node) || []) {
      for (const n of [e.a, e.b]) if (n !== d.node && !g.boxes.has(n)) g.boxes.set(n, box(n))
    }
    g.cards = []
    this.boxes.forEach((b, n) => { if (n !== d.node) g.cards.push(b) }) // as the last `redraw` measured them
    g.far = []
    const curve = this.el.dataset.luCurve
    const seen = new Set()
    for (const list of this.edges.values()) {
      for (const e of list) {
        if (seen.has(e) || e.side || curve === "bezier" || e.a === d.node || e.b === d.node) continue
        seen.add(e)
        const a = this.boxes.get(e.a)
        const b = this.boxes.get(e.b)
        if (!a || !b) continue
        const sx = a.x + a.w / 2
        const top = a.y + a.h
        const sy = b.y - GAP
        if (b.y - top > GAP + 8 && !g.cards.some((c) => blocks(c, sx, top, sy))) g.far.push({e, a, b, d: e.p.getAttribute("d")})
      }
    }
    if (g.grow) {
      this.nodes().forEach((n) => {
        if (n === d.node) return
        g.ow = Math.max(g.ow, n.offsetLeft + n.offsetWidth + 24)
        g.oh = Math.max(g.oh, n.offsetTop + n.offsetHeight + 40)
      })
    }
    return g
  },

  // One step of a drag: the card goes to the last position of the pointer, the stage grows to the
  // farthest point the card reached and the connections of that card follow, and so do the ones it
  // may cross, written only when their path changed. Reads, then writes.
  step(d) {
    d.dirty = false
    if (!this.edges) this.redraw()
    if (!d.geo) d.geo = this.measure(d)
    const g = d.geo
    if (g.grow && g.stage && g.sw === null) {
      g.sw = g.stage.offsetWidth
      g.sh = g.stage.offsetHeight
    }
    const self = {x: Math.round(d.x), y: Math.round(d.y), w: g.w, h: g.h}
    const curve = this.el.dataset.luCurve
    const jobs = []
    for (const e of this.edges.get(d.node) || []) {
      const a = e.a === d.node ? self : g.boxes.get(e.a)
      const b = e.b === d.node ? self : g.boxes.get(e.b)
      if (a && b && e.p.isConnected) jobs.push({e, s: shape(a, b, e.side, curve, g.cards)})
    }

    for (const f of g.far) {
      if (!f.e.p.isConnected) continue
      const s = shape(f.a, f.b, f.e.side, curve, [self])
      if (s.d === f.d) continue
      f.d = s.d
      jobs.push({e: f.e, s})
    }

    d.node.style.left = d.x + "px"
    d.node.style.top = d.y + "px"
    if (g.grow && g.stage) {
      const w = Math.max(g.ow, Math.round(d.mx) + g.w + 24)
      const h = Math.max(g.oh, Math.round(d.my) + g.h + 40)
      const sw = g.sw
      const sh = g.sh
      if (w > sw) { g.stage.style.width = w + "px"; g.sw = null }
      if (h > sh) { g.stage.style.height = h + "px"; g.sw = null }
    }
    this.write(jobs)
  },

  down(e) {
    const event = this.el.dataset.luMoveEvent
    if ((!event && !this.branching()) || e.button > 0 || !e.isPrimary || this.drag) return
    const node = e.target.closest("[data-node]")
    if (!node || node.hasAttribute("data-ghost") || e.target.closest(INTERACTIVE)) return
    if (this.branching()) this.select(node)
    this.drag = {
      node, id: node.dataset.node, x0: e.clientX, y0: e.clientY, left: node.offsetLeft, top: node.offsetTop,
      pointer: e.pointerId, active: false,
    }
    window.addEventListener("pointermove", this.onMove)
    window.addEventListener("pointerup", this.onUp)
    window.addEventListener("pointercancel", this.onUp)
  },

  move(e) {
    const d = this.drag
    if (!d || e.pointerId !== d.pointer) return
    const dx = (e.clientX - d.x0) / this.scale
    const dy = (e.clientY - d.y0) / this.scale
    if (!d.active) {
      if (Math.hypot(dx, dy) < 4) return
      d.active = true
      d.node.style.cursor = "grabbing"
      d.node.setAttribute("data-grab", "")
      d.node.style.zIndex = "5"
      d.node.style.userSelect = "none"
    }
    d.x = Math.max(0, d.left + dx)
    d.y = Math.max(0, d.top + dy)
    // the stage grows to the farthest point, also one the frame never painted
    d.mx = d.mx === undefined ? d.x : Math.max(d.mx, d.x)
    d.my = d.my === undefined ? d.y : Math.max(d.my, d.y)
    d.dirty = true
    if (d.frame != null) return
    d.frame = frame(() => {
      d.frame = null
      if (this.drag === d && d.dirty) this.step(d)
    })
  },

  up(e) {
    const d = this.drag
    if (!d || e.pointerId !== d.pointer) return
    this.stop()
    if (!d.active) return
    // the last position did not wait for its frame; the whole board is drawn from the real boxes
    if (d.dirty) this.step(d)
    this.redraw()
    d.node.style.cursor = ""
    d.node.style.zIndex = ""
    d.node.style.userSelect = ""
    d.node.removeAttribute("data-grab")
    const payload = {id: d.id, x: Math.round(d.x), y: Math.round(d.y)}
    const event = this.el.dataset.luMoveEvent
    if (!event) return
    const target = this.el.getAttribute("phx-target")
    if (target) this.pushEventTo(target, event, payload)
    else this.pushEvent(event, payload)
  },

  stop() {
    window.removeEventListener("pointermove", this.onMove)
    window.removeEventListener("pointerup", this.onUp)
    window.removeEventListener("pointercancel", this.onUp)
    if (this.drag && this.drag.frame != null && typeof cancelAnimationFrame === "function") cancelAnimationFrame(this.drag.frame)
    if (this.drag) this.drag.frame = null
    this.drag = null
  },

  // ---- branching in the browser ----------------------------------------------------------

  select(node) {
    this.nodes().forEach((n) => { if (n !== node) n.removeAttribute("data-selected") })
    if (node) node.setAttribute("data-selected", "")
  },

  click(e) {
    const item = e.target.closest("[data-flow-type]")
    if (item && this.menu().contains(item)) return this.choose(item.dataset.flowType)
    const handle = e.target.closest("[data-part=flow-handle]")
    if (handle) {
      const node = handle.closest("[data-node]")
      this.select(node)
      return this.openMenu(handle, {from: node, side: handle.dataset.side})
    }
    const node = e.target.closest("[data-node]")
    if (node && node.hasAttribute("data-ghost")) return this.openMenu(node, {ghost: node})
    if (node) return this.select(node)
    if (e.target.closest("[data-flow-stage]")) this.select(null)
  },

  key(e) {
    if (e.key === "Escape") return this.closeMenu()
    if ((e.key !== "Delete" && e.key !== "Backspace") || e.target.closest("input,textarea,[contenteditable=true]")) return
    const node = this.el.querySelector("[data-node][data-selected]")
    if (!node || this.nodes().size <= 1) return
    e.preventDefault()
    node.remove()
    this.redraw()
  },

  openMenu(anchor, ctx) {
    const menu = this.menu()
    this.menuCtx = ctx
    menu.hidden = false
    const r = anchor.getBoundingClientRect()
    menu.style.left = Math.min(window.innerWidth - 252, Math.max(8, r.left + r.width / 2 - 120)) + "px"
    let top = r.bottom + 8
    if (top + menu.offsetHeight > window.innerHeight) top = Math.max(8, r.top - 8 - menu.offsetHeight)
    menu.style.top = top + "px"
    play(menu, [{opacity: 0, translate: `0 ${top < r.top ? 4 : -4}px`}, {opacity: 1, translate: "0 0"}], {duration: 140})
  },

  closeMenu() {
    const menu = this.menu()
    if (menu) menu.hidden = true
    this.menuCtx = null
  },

  template(kind, key) {
    const sel = key === undefined ? `template[data-flow-template=${kind}]` : `template[data-flow-template=${kind}][data-type="${key}"]`
    return this.el.querySelector(sel)
  },

  clone(kind, key) {
    const t = this.template(kind, key)
    return t && t.content.firstElementChild.cloneNode(true)
  },

  nextId() {
    let id
    do { id = `n-${++this.count}` } while (this.nodes().has(id))
    return id
  },

  // Puts `n` next to `from` on `side`, on a free spot (the stage width is the limit).
  place(from, n, side, index, pair) {
    const a = box(from)
    const w = n.offsetWidth
    const h = n.offsetHeight
    const stage = this.stage()
    const gap = 64
    const kids = [...this.el.querySelectorAll(`path[data-side="${side}"][data-from="${from.dataset.node}"]`)].length + (index || 0)
    let x, y
    if (side === "b") { y = a.y + a.h + gap; x = a.x + (pair ? (index === 0 ? -(w / 2 + 14) : w / 2 + 14) : kids * (w + 24)) }
    else if (side === "r") { x = a.x + a.w + gap; y = a.y + kids * (h + 28) }
    else { x = a.x - w - gap; y = a.y + kids * (h + 28) }
    x = Math.max(8, Math.min(stage.offsetWidth - w - 8, x))
    y = Math.max(8, y)
    const free = () => ![...this.nodes().values()].some((o) => {
      if (o === n) return false
      const b = box(o)
      return x < b.x + b.w + 16 && x + w + 16 > b.x && y < b.y + b.h + 16 && y + h + 16 > b.y
    })
    for (let tries = 0; !free() && tries < 12; tries++) {
      if (side === "b") { x += w + 24; if (x > stage.offsetWidth - w - 8) { x = 8; y += h + 40 } }
      else y += h + 28
    }
    n.style.left = Math.round(x) + "px"
    n.style.top = Math.round(y) + "px"
    n.dataset.x = Math.round(x)
    n.dataset.y = Math.round(y)
  },

  edge(from, to, side, label, delay = 0) {
    const svg = this.stage().querySelector("svg")
    const p = document.createElementNS(SVGNS, "path")
    p.setAttribute("data-edge", "")
    p.setAttribute("data-from", from.dataset.node)
    p.setAttribute("data-to", to.dataset.node)
    p.setAttribute("data-side", side)
    p.setAttribute("fill", "none")
    p.setAttribute("stroke", "var(--lu-line-strong)")
    p.setAttribute("stroke-width", "1.5")
    svg.appendChild(p)
    if (label) {
      const el = this.clone("label", label.tone)
      if (el) {
        el.textContent = label.label
        el.dataset.from = from.dataset.node
        el.dataset.to = to.dataset.node
        this.stage().appendChild(el)
        play(el, [{opacity: 0}, {opacity: 1}], {duration: 150, delay: delay + 120})
      }
    }
    return p
  },

  mount(node, delay = 0) {
    node.dataset.node = this.nextId()
    this.stage().appendChild(node)
    play(node, [{transform: "scale(.96)", opacity: 0}, {transform: "none", opacity: 1}], {duration: 220, delay})
    return node
  },

  choose(key) {
    const ctx = this.menuCtx
    this.closeMenu()
    if (!ctx) return
    const node = this.clone("node", key)
    if (!node) return
    const kind = this.template("node", key)
    const branches = kind.dataset.branches ? JSON.parse(kind.dataset.branches) : []
    let from, side
    if (ctx.ghost) {
      // the ghost card becomes the chosen one, in its place and on its connection
      const ghost = ctx.ghost
      this.mount(node)
      node.style.left = ghost.style.left
      node.style.top = ghost.style.top
      node.dataset.x = ghost.dataset.x
      node.dataset.y = ghost.dataset.y
      this.el.querySelectorAll(`[data-to="${ghost.dataset.node}"]`).forEach((el) => { el.dataset.to = node.dataset.node })
      ghost.remove()
      from = null
    } else {
      from = ctx.from
      side = ctx.side
      this.mount(node)
      this.place(from, node, side)
      const p = this.edge(from, node, side)
      this.drawIn(p)
    }
    branches.forEach((br, i) => {
      const ghost = this.clone("ghost")
      ghost.querySelector("[data-slot=sub]").textContent = `${this.el.dataset.luBranchLabel || "Path"} ${br.label}`
      this.mount(ghost, BRANCH_DELAY)
      ghost.setAttribute("data-ghost", "")
      this.place(node, ghost, "b", i, true)
      this.drawIn(this.edge(node, ghost, "b", br, BRANCH_DELAY), BRANCH_DELAY)
    })
    this.grow()
    this.redraw()
    this.select(node)
    this.el.dispatchEvent(new CustomEvent("ledger-ui:flow-add", {bubbles: true, detail: {id: node.dataset.node, kind: key, from: from && from.dataset.node, side}}))
    const event = this.el.dataset.luBranchEvent
    if (event) {
      const payload = {id: node.dataset.node, kind: key, from: from ? from.dataset.node : null, side: side || null}
      const target = this.el.getAttribute("phx-target")
      if (target) this.pushEventTo(target, event, payload)
      else this.pushEvent(event, payload)
    }
  },

  drawIn(p, delay = 0) {
    const anim = play(p, [{strokeDashoffset: 1}, {strokeDashoffset: 0}], {duration: 320, delay})
    if (!anim) return
    p.setAttribute("pathLength", "1")
    p.style.strokeDasharray = "1"
    anim.onfinish = () => { p.style.strokeDasharray = ""; p.removeAttribute("pathLength") }
  },
}
