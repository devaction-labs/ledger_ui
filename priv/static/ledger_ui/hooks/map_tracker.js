// `map_tracker/1`: a Leaflet map with routes, markers and the card of the selected marker.
//
// Leaflet is loaded on mount, once per page: `window.L` when the app already has it, otherwise the
// stylesheet and the script of unpkg (pinned version, Subresource Integrity). The server sends the data as
// JSON in `data-lu-*` (markers, routes already as [lat, lng], tiles, the classes of what is drawn in
// `data-lu-config`, which the Elixir module owns) and the icons as `<template data-icon>`.
// The map lives in the `phx-update="ignore"` node; `updated()` only syncs markers, routes, the selection
// and the view when `center`/`zoom` changed, never recreating the map.
//
// A marker with `vehicle` is drawn from above (`<template data-vehicle>`): `pose()` finds its point and its heading on
// the route and `glide()` drives it there, one requestAnimationFrame loop for all of them.
import {keep, stickAttr} from "../lib/keep.js"
import {measure, pointAt, project, bearing, distance, before, turn} from "../lib/route_path.js"

const VERSION = "1.9.4"
const BASE = `https://unpkg.com/leaflet@${VERSION}/dist/`
const CSS = {href: BASE + "leaflet.css", integrity: "sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY="}
const JS = {src: BASE + "leaflet.js", integrity: "sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo="}
const DRAW_MS = 900
const SNAP_M = 50 // a reading farther than this from its route is drawn where it is
const GLIDE = [400, 5000] // ms, shortest and longest drive between two readings
const TRAIL_MS = 100 // how often the travelled stretch follows a moving vehicle
const now = () => performance.now()

let loading = null

function loadLeaflet() {
  if (window.L && window.L.map) return Promise.resolve(window.L)
  if (loading) return loading
  loading = new Promise((resolve, reject) => {
    const doc = document
    if (!doc.querySelector("link[data-lu-leaflet]")) {
      const link = doc.createElement("link")
      link.rel = "stylesheet"
      link.href = CSS.href
      link.integrity = CSS.integrity
      link.crossOrigin = ""
      link.setAttribute("data-lu-leaflet", "")
      doc.head.appendChild(link)
    }
    const script = doc.createElement("script")
    script.src = JS.src
    script.integrity = JS.integrity
    script.crossOrigin = ""
    script.async = true
    script.onload = () => (window.L ? resolve(window.L) : reject(new Error("Leaflet did not define window.L")))
    script.onerror = () => reject(new Error("could not load Leaflet"))
    doc.head.appendChild(script)
  }).catch((err) => {
    loading = null // a later map may try again
    throw err
  })
  return loading
}

const json = (raw, fallback) => {
  try { return raw ? JSON.parse(raw) : fallback } catch (_) { return fallback }
}

const reducedMotion = () =>
  typeof window.matchMedia === "function" && window.matchMedia("(prefers-reduced-motion: reduce)").matches

const isDark = (el) => {
  const holder = el.closest("[data-theme]") || document.documentElement
  return /dark/.test(holder.getAttribute("data-theme") || "")
}

export default {
  mounted() {
    this.dead = false
    this.map = null
    this.markers = new Map() // id -> {layer, sig}
    this.routes = new Map() // id -> {layer, sig, path, done}
    this.gliding = new Set() // the drawn vehicles on the move
    this.mapEl = this.el.querySelector('[data-part="map-tracker-map"]')
    this.zoomBox = this.el.querySelector('[data-part="map-tracker-zoom"]')
    this.pop = this.el.querySelector('[data-part="map-tracker-popover"]')
    keep(this, this.pop, ["style"])
    this.onClick = (e) => {
      const btn = e.target.closest && e.target.closest("[data-lu-zoom]")
      if (!btn || !this.map || !this.el.contains(btn)) return
      btn.getAttribute("data-lu-zoom") === "in" ? this.map.zoomIn() : this.map.zoomOut()
    }
    this.el.addEventListener("click", this.onClick)
    this.read()
    loadLeaflet()
      .then((L) => {
        if (!this.dead) this.build(L)
      })
      .catch((err) => console.error("[ledger_ui] map_tracker:", err.message || err))
  },

  updated() {
    const before = this.data
    this.read()
    if (!this.map) return
    this.syncTiles()
    this.syncRoutes()
    this.syncMarkers()
    this.trails()
    if (before.view !== this.data.view) this.setView(false)
    this.selection()
  },

  destroyed() {
    this.dead = true
    this.el.removeEventListener("click", this.onClick)
    this.theme && this.theme.disconnect()
    this.ro && this.ro.disconnect()
    clearTimeout(this.drawTimer)
    if (this.frame) cancelAnimationFrame(this.frame)
    if (this.map) this.map.remove()
    this.map = null
  },

  read() {
    const d = this.el.dataset
    this.data = {
      markers: json(d.luMarkers, []),
      routes: json(d.luRoutes, []),
      tiles: json(d.luTiles, {}),
      cfg: json(d.luConfig, {}),
      center: json(d.luCenter, null),
      zoom: d.luZoom ? Number(d.luZoom) : null,
      selected: d.luSelected || null,
      onSelect: d.luOnSelect || null,
      target: d.luTarget || null,
    }
    this.data.view = JSON.stringify([this.data.center, this.data.zoom])
    this.icons = this.templates("data-icon")
    this.vehicles = this.templates("data-vehicle")
  },

  templates(attr) {
    const out = {}
    this.el.querySelectorAll(`template[${attr}]`).forEach((t) => {
      const holder = document.createElement("div")
      holder.appendChild(t.content.cloneNode(true))
      out[t.getAttribute(attr)] = holder.innerHTML
    })
    return out
  },

  build(L) {
    this.L = L
    const d = this.data
    this.map = L.map(this.mapEl, {zoomControl: false, attributionControl: true})
    this.map.attributionControl.setPosition(d.cfg.attribution_position || "bottomright")
    this.dark = isDark(this.el)
    this.tile = L.tileLayer(this.tileUrl(), {
      attribution: d.tiles.attribution,
      subdomains: d.tiles.subdomains,
      maxZoom: d.tiles.max_zoom,
    }).addTo(this.map)
    this.tile.__lu = this.tileUrl()
    this.watchTheme()
    this.syncRoutes()
    this.syncMarkers()
    this.trails()
    this.setView(true)
    // Leaflet gives a layer its element only once the map has a view, so what needs the element waits for it
    for (const m of this.data.markers) {
      const have = this.markers.get(m.id)
      if (!have) continue
      this.decorate(have.layer, m)
      if (have.shown) this.face(have)
    }
    for (const [, have] of this.routes) if (!have.dashed) this.drawIn(have.layer)
    this.place = () => this.placePopover()
    this.map.on("move zoom viewreset resize", this.place)
    // Leaflet animates the markers itself while it zooms: a frame of ours in the middle would make them jump
    this.map.on("zoomstart", () => (this.zooming = true))
    this.map.on("zoomend", () => (this.zooming = false))
    if (typeof ResizeObserver === "function") {
      this.ro = new ResizeObserver(() => this.map && this.map.invalidateSize())
      this.ro.observe(this.el)
    }
    stickAttr(this, this.zoomBox, "hidden", false)
    this.selection()
  },

  tileUrl() {
    return this.dark ? this.data.tiles.dark : this.data.tiles.light
  },

  watchTheme() {
    if (typeof MutationObserver !== "function") return
    this.theme = new MutationObserver(() => this.syncTiles())
    const opts = {attributes: true, attributeFilter: ["data-theme"]}
    this.theme.observe(document.documentElement, opts)
    const holder = this.el.closest("[data-theme]")
    if (holder && holder !== document.documentElement) this.theme.observe(holder, opts)
  },

  syncTiles() {
    const dark = isDark(this.el)
    const url = dark ? this.data.tiles.dark : this.data.tiles.light
    if (dark === this.dark && this.tile.__lu === url) return
    this.dark = dark
    this.tile.__lu = url
    this.tile.setUrl(url)
  },

  setView(initial) {
    const {center, zoom} = this.data
    if (center) return void this.map.setView(center, zoom == null ? 13 : zoom)
    const pts = []
    for (const r of this.data.routes) pts.push(...flat(r.points))
    for (const m of this.data.markers) {
      const have = m.vehicle && this.markers.get(m.id)
      pts.push(have ? have.target.at : m.at)
    }
    if (pts.length) {
      this.map.fitBounds(pts, {padding: [40, 40]})
      if (zoom != null && !initial) this.map.setZoom(zoom)
    } else if (initial) this.map.setView([0, 0], zoom == null ? 2 : zoom)
  },

  // ── routes ──
  syncRoutes() {
    const L = this.L
    const seen = new Set()
    for (const r of this.data.routes) {
      seen.add(r.id)
      const sig = JSON.stringify([r.points, r.style, r.tone, r.travelled])
      const have = this.routes.get(r.id)
      if (have && have.sig === sig) continue
      // only the look of the route changed: its measured path stays, so a vehicle keeps following the curve
      const pts = JSON.stringify(r.points)
      const path = have && have.pts === pts ? have.path : null
      if (have) this.dropRoute(have)
      const dashed = r.style === "dashed"
      const line = (points, look, dash) => L.polyline(points, {
        color: "currentColor",
        weight: 4,
        opacity: 1,
        fill: false,
        lineCap: dash ? "butt" : "round",
        lineJoin: "round",
        dashArray: dash ? "6 6" : null,
        className: (this.data.cfg[look] || {})[r.tone] || "",
        interactive: false,
      }).addTo(this.map)
      const layer = line(r.points, r.travelled ? "ahead" : dashed ? "dashed" : "solid", dashed)
      const done = r.travelled ? line([], "solid", false) : null
      this.routes.set(r.id, {layer, sig, done, points: r.points, pts, path, dashed})
    }
    for (const [id, have] of this.routes) {
      if (seen.has(id)) continue
      this.dropRoute(have)
      this.routes.delete(id)
    }
  },

  dropRoute(have) {
    have.layer.remove()
    if (have.done) have.done.remove()
  },

  // the measured geometry of a route, made the first time a vehicle needs it
  pathOf(id) {
    const have = this.routes.get(id)
    if (!have) return null
    if (!have.path) have.path = measure(have.points)
    return have.path.total > 0 ? have.path : null
  },

  // the first point of a route: where a vehicle stays when the route has no length
  spot(id) {
    const have = id == null ? null : this.routes.get(id)
    return have ? flat(have.points)[0] || null : null
  },

  // the stretch already covered, up to the first vehicle of the route
  trails(only) {
    for (const [id, have] of this.routes) {
      if (!have.done || (only && !only.has(id))) continue
      const m = this.data.markers.find((x) => x.vehicle && x.route === id)
      const pose = m && this.markers.get(m.id) && this.markers.get(m.id).shown
      have.done.setLatLngs(pose && pose.path && pose.path === have.path ? before(pose.path, pose.d) : [])
    }
  },

  // the solid route is drawn from its start on mount (stroke-dashoffset)
  drawIn(layer) {
    if (reducedMotion()) return
    const path = layer.getElement && layer.getElement()
    if (!path || typeof path.getTotalLength !== "function") return
    const len = path.getTotalLength()
    if (!len) return
    path.style.transition = "none"
    path.style.strokeDasharray = String(len)
    path.style.strokeDashoffset = String(len)
    path.getBoundingClientRect()
    requestAnimationFrame(() => {
      path.style.transition = `stroke-dashoffset ${DRAW_MS}ms ease-out`
      path.style.strokeDashoffset = "0"
    })
    this.drawTimer = setTimeout(() => {
      path.style.transition = path.style.strokeDasharray = path.style.strokeDashoffset = ""
    }, DRAW_MS + 80)
  },

  // ── markers ──
  syncMarkers() {
    const L = this.L
    const seen = new Set()
    for (const m of this.data.markers) {
      seen.add(m.id)
      const sig = JSON.stringify([m.kind, m.label, m.icon, m.vehicle, m.tone, m.number, m.state, m.name])
      const have = this.markers.get(m.id)
      if (have) {
        if (m.vehicle) this.drive(have, m)
        else {
          this.gliding.delete(have)
          have.target = have.shown = null
          have.layer.setLatLng(m.at)
        }
        if (have.sig !== sig) {
          have.layer.setIcon(this.icon(m))
          have.layer.options.title = m.label || ""
          have.sig = sig
          this.decorate(have.layer, m)
          if (have.shown) this.face(have)
        }
        continue
      }
      const pose = m.vehicle ? this.pose(m, null) : null
      const layer = L.marker(pose ? pose.at : m.at, {icon: this.icon(m), title: m.label || "", keyboard: true, riseOnHover: true, zIndexOffset: pose ? 1000 : 0})
      layer.on("click", () => this.choose(m.id))
      layer.addTo(this.map)
      this.decorate(layer, m)
      const made = {layer, sig, target: pose, shown: pose, seen: now()}
      this.markers.set(m.id, made)
      if (pose) this.face(made)
    }
    for (const [id, have] of this.markers) {
      if (seen.has(id)) continue
      have.layer.remove()
      this.gliding.delete(have)
      this.markers.delete(id)
    }
  },

  // ── drawn vehicles ──
  // where the vehicle is and where it points: {at, heading, path, d}; `last` is the pose it had before
  pose(m, last) {
    const path = m.route == null ? null : this.pathOf(m.route)
    let d = null
    if (path) {
      if (m.at) {
        const near = project(path, m.at, last && last.path === path ? last.d : null)
        if (near.off <= SNAP_M) d = near.d
      } else if (typeof m.progress === "number") d = Math.min(1, Math.max(0, m.progress)) * path.total
    }
    if (d != null) {
      const p = pointAt(path, d)
      return {at: p.at, heading: m.heading == null ? p.heading : m.heading, path, d, explicit: m.heading != null}
    }
    // the route left the page before the marker did, and there is no reading: it stays where it was
    const at = m.at || this.spot(m.route) || (last ? last.at : [0, 0])
    const moved = last && distance(last.at, at) > 2
    const heading = m.heading != null ? m.heading : moved ? bearing(last.at, at) : last ? last.heading : 0
    return {at, heading, path: null, d: null, explicit: m.heading != null}
  },

  drive(have, m) {
    const to = this.pose(m, have.target)
    const was = have.target
    if (was && was.path === to.path && was.heading === to.heading && was.at[0] === to.at[0] && was.at[1] === to.at[1]) return
    const t = now()
    const ms = Math.min(GLIDE[1], Math.max(GLIDE[0], t - have.seen))
    have.seen = t
    have.target = to
    if (!have.shown || reducedMotion() || document.hidden) {
      have.shown = to
      this.gliding.delete(have)
      have.layer.setLatLng(to.at)
      this.face(have)
      return
    }
    have.from = have.shown
    have.t0 = t
    have.ms = ms
    have.route = m.route
    this.gliding.add(have)
    if (!this.frame) this.frame = requestAnimationFrame(() => this.glide())
  },

  glide() {
    this.frame = null
    if (this.dead || !this.map) return
    const t = now()
    const moving = new Set() // routes of the vehicles still on the move
    const ended = new Set() // routes of the ones that arrived in this frame
    if (!this.zooming) {
      for (const have of this.gliding) {
        const k = Math.min(1, (t - have.t0) / have.ms)
        const {from, target: to} = have
        if (k >= 1) {
          have.shown = to
          this.gliding.delete(have)
        } else if (to.path && from.path === to.path) {
          // along the road: the heading is the road's, plus what the readings add to it; an explicit heading
          // at the destination goes straight from one heading to the other, whatever the road does
          const d = from.d + (to.d - from.d) * k
          const p = pointAt(to.path, d)
          let heading = from.heading + turn(from.heading, to.heading) * k
          if (!to.explicit) {
            const start = pointAt(to.path, from.d).heading
            const end = pointAt(to.path, to.d).heading
            heading = p.heading + turn(start, from.heading) * (1 - k) + turn(end, to.heading) * k
          }
          have.shown = {at: p.at, heading, path: to.path, d, explicit: to.explicit}
        } else {
          have.shown = {
            at: [from.at[0] + (to.at[0] - from.at[0]) * k, from.at[1] + (to.at[1] - from.at[1]) * k],
            heading: from.heading + turn(from.heading, to.heading) * Math.min(1, k * 4),
            path: null,
            d: null,
            explicit: to.explicit,
          }
        }
        have.layer.setLatLng(have.shown.at)
        this.face(have)
        if (have.route != null) (k >= 1 ? ended : moving).add(have.route)
      }
      // the end of a drive always draws its last stretch; the limit is for the ones on the move, and an arrival
      // does not restart it
      const due = moving.size > 0 && t - (this.trailed || 0) > TRAIL_MS
      if (due) this.trailed = t
      if (due || ended.size) this.trails(due ? new Set([...moving, ...ended]) : ended)
      this.placePopover()
    }
    if (this.gliding.size) this.frame = requestAnimationFrame(() => this.glide())
  },

  face(have) {
    const el = have.layer.getElement && have.layer.getElement()
    const node = el && el.querySelector("[data-lu-turn]")
    if (node) node.style.transform = `rotate(${Math.round(have.shown.heading * 10) / 10}deg)`
  },

  icon(m) {
    const cls = this.data.cfg[m.kind] || ""
    const node = document.createElement("span")
    node.className = cls
    node.setAttribute("data-marker", m.id)
    if (m.vehicle) {
      node.className = this.data.cfg.drawn || ""
      const body = document.createElement("span")
      body.className = this.data.cfg.turn || ""
      body.setAttribute("data-lu-turn", "")
      body.innerHTML = this.vehicles[`${m.vehicle}:${m.tone}`] || ""
      node.appendChild(body)
    }
    if (m.number) {
      const {number, number_state, number_tone} = this.data.cfg
      node.className = [number, (number_state || {})[m.state], (number_tone || {})[m.tone]].filter(Boolean).join(" ")
      node.textContent = m.number
    }
    if (m.icon && this.icons[m.icon]) node.innerHTML = this.icons[m.icon]
    if (m.kind === "place" && m.label) {
      node.classList.add("relative")
      const label = document.createElement("span")
      label.className = this.data.cfg.label || ""
      label.textContent = m.label
      node.appendChild(label)
    }
    if (m.kind === "depot" && m.label) {
      const label = document.createElement("span")
      label.className = this.data.cfg.depot_label || ""
      label.textContent = m.label
      node.appendChild(label)
    }
    const size = m.kind === "vehicle" || m.kind === "depot" ? 40 : m.number ? 24 : m.kind === "place" ? 32 : 16
    return this.L.divIcon({html: node, className: this.data.cfg.wrap || "", iconSize: [size, size], iconAnchor: [size / 2, size / 2]})
  },

  decorate(layer, m) {
    const el = layer.getElement && layer.getElement()
    if (!el) return
    el.setAttribute("role", "button")
    if (m.name || m.label) el.setAttribute("aria-label", m.name || m.label)
  },

  choose(id) {
    const {onSelect, target} = this.data
    if (!onSelect) return
    // `@myself` arrives as the number of the component, which LiveView only takes as a number
    const to = /^\d+$/.test(target || "") ? Number(target) : target
    to ? this.pushEventTo(to, onSelect, {id}) : this.pushEvent(onSelect, {id})
  },

  selection() {
    const id = this.data.selected
    for (const [mid, have] of this.markers) {
      const el = have.layer.getElement && have.layer.getElement()
      const node = el && (el.firstElementChild || el)
      if (!node) continue
      node.toggleAttribute("data-selected", mid === id)
      el.setAttribute("aria-pressed", mid === id ? "true" : "false")
    }
    this.placePopover()
    requestAnimationFrame(() => this.placePopover())
  },

  // the card sits to the right of the selected marker (to the left when there is no room)
  placePopover() {
    const pop = this.pop
    if (!pop || !this.map) return
    const have = this.data.selected && this.markers.get(this.data.selected)
    stickAttr(this, pop, "hidden", !have)
    if (!have) return
    const pt = this.map.latLngToContainerPoint(have.layer.getLatLng())
    const w = pop.offsetWidth || 220
    const h = pop.offsetHeight || 0
    const room = this.el.clientWidth || 0
    const gap = have.shown ? 40 : 28 // a drawn vehicle can be 70px long
    let x = pt.x + gap
    if (room && x + w > room - 8) x = Math.max(8, pt.x - gap - w)
    let y = pt.y - 20
    const tall = this.el.clientHeight || 0
    if (tall) y = Math.min(Math.max(8, y), Math.max(8, tall - h - 8))
    pop.style.transform = `translate(${Math.round(x)}px, ${Math.round(y)}px)`
  },
}

// points of a route: a list of [lat, lng], or a list of lists (MultiLineString)
function flat(points) {
  return points.length && Array.isArray(points[0][0]) ? points.flat() : points
}
