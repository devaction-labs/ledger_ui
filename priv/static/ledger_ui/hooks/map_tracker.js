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
const FLY_S = 0.9
const PIN = [32, 39] // the pin's box: its tip is the middle of the bottom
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
    this.areas = new Map() // id -> {layer, sig}
    this.gliding = new Set() // the drawn vehicles on the move
    this.mapEl = this.el.querySelector('[data-part="map-tracker-map"]')
    this.zoomBox = this.el.querySelector('[data-part="map-tracker-zoom"]')
    this.findCard()
    this.onClick = (e) => {
      // the button goes away with the card: the focus goes back to the marker
      if (e.target.closest && e.target.closest('[data-part="map-tracker-close"]')) {
        const have = this.markers.get(this.data.selected)
        const marker = have && have.layer.getElement && have.layer.getElement()
        // closed with Escape from the list: the focus stays on the place
        if (marker && !inList(document.activeElement)) marker.focus({preventScroll: true})
        return
      }
      const btn = e.target.closest && e.target.closest("[data-lu-zoom]")
      if (!btn || !this.map || !this.el.contains(btn)) return
      btn.getAttribute("data-lu-zoom") === "in" ? this.map.zoomIn() : this.map.zoomOut()
    }
    this.el.addEventListener("click", this.onClick)
    this.onFit = (e) => { if (e.target === this.el && this.map) this.fit(true) }
    this.el.addEventListener("lu:map-fit", this.onFit)
    // Escape closes the card, through the same button (and event) as a click
    this.onKey = (e) => {
      if (e.key !== "Escape" || e.defaultPrevented || !this.pop || this.pop.hasAttribute("hidden")) return
      const close = this.pop.querySelector('[data-part="map-tracker-close"]')
      if (!close) return
      e.stopPropagation()
      close.click()
    }
    this.el.addEventListener("keydown", this.onKey)
    // and from the `map_places/1` that shows the same place as selected: it is outside the map
    this.onListKey = (e) => {
      const list = e.key === "Escape" && inList(e.target)
      if (!list || this.el.contains(list)) return
      const on = list.querySelector('[data-part="map-place"][aria-pressed="true"]')
      if (!on || on.getAttribute("phx-value-id") !== this.data.selected) return
      // the list of this map, and not of another one with the same id selected: both send the same event to the same place
      const {onSelect, target} = this.data
      if (onSelect && (on.getAttribute("phx-click") !== onSelect || (on.getAttribute("phx-target") || null) !== target)) return
      this.onKey(e)
    }
    document.addEventListener("keydown", this.onListKey, true)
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
    this.findCard()
    if (!this.map) return
    this.syncTiles()
    this.syncAreas()
    this.syncRoutes()
    this.syncMarkers()
    this.trails()
    const moved = before.view !== this.data.view
    if (moved) this.setView(false)
    this.selection()
    if (!moved && before.selected !== this.data.selected) this.focus()
  },

  destroyed() {
    this.dead = true
    this.el.removeEventListener("click", this.onClick)
    this.el.removeEventListener("lu:map-fit", this.onFit)
    this.el.removeEventListener("keydown", this.onKey)
    document.removeEventListener("keydown", this.onListKey, true)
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
      areas: json(d.luAreas, []),
      tiles: json(d.luTiles, {}),
      cfg: json(d.luConfig, {}),
      center: json(d.luCenter, null),
      zoom: d.luZoom ? Number(d.luZoom) : null,
      focusZoom: d.luFocusZoom ? Number(d.luFocusZoom) : null,
      selected: d.luSelected || null,
      onSelect: d.luOnSelect || null,
      target: d.luTarget || null,
    }
    this.data.view = JSON.stringify([this.data.center, this.data.zoom])
    this.icons = this.templates("data-icon")
    this.vehicles = this.templates("data-vehicle")
  },

  // the card comes and goes with the patches (`<:popover :if={@selected}>`)
  findCard() {
    const pop = this.el.querySelector('[data-part="map-tracker-popover"]')
    if (pop === this.pop) return
    this.pop = pop
    keep(this, pop, ["style"])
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
    this.map = L.map(this.mapEl, {zoomControl: false, attributionControl: true, scrollWheelZoom: this.el.dataset.luScrollZoom !== "false"})
    this.map.attributionControl.setPosition(d.cfg.attribution_position || "bottomright")
    this.dark = isDark(this.el)
    this.addTiles()
    this.watchTheme()
    this.syncAreas()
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
    // (`zoomanim`, not `zoomstart`: a flight moves the markers frame by frame, and one that the reader interrupts by
    // dragging the map never gets its `zoomend`)
    this.map.on("zoomanim", () => (this.zooming = true))
    this.map.on("zoomend", () => (this.zooming = false))
    if (typeof ResizeObserver === "function") {
      this.ro = new ResizeObserver(() => this.map && this.map.invalidateSize())
      this.ro.observe(this.el)
    }
    stickAttr(this, this.zoomBox, "hidden", false)
    this.selection()
  },

  addTiles() {
    const {attribution, subdomains, max_zoom: maxZoom} = this.data.tiles
    this.tile = this.L.tileLayer(this.tileUrl(), {attribution, subdomains, maxZoom}).addTo(this.map)
    this.tile.__lu = this.tileUrl()
    this.tile.__luOpts = JSON.stringify([attribution, subdomains, maxZoom])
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
    const {attribution, subdomains, max_zoom: maxZoom} = this.data.tiles
    // another map (`basemap`, `tiles`): its credit and its closest zoom come with it
    if (this.tile.__luOpts !== JSON.stringify([attribution, subdomains, maxZoom])) {
      this.dark = dark
      this.tile.remove()
      return this.addTiles()
    }
    const url = dark ? this.data.tiles.dark : this.data.tiles.light
    if (dark === this.dark && this.tile.__lu === url) return
    this.dark = dark
    this.tile.__lu = url
    this.tile.setUrl(url)
  },

  setView(initial) {
    const {center, zoom} = this.data
    if (center) return void this.map.setView(center, zoom == null ? 13 : zoom)
    const chosen = initial && this.data.focusZoom != null && this.markers.get(this.data.selected)
    if (chosen) return void this.map.setView(chosen.layer.getLatLng(), this.data.focusZoom)
    if (this.fit(false)) {
      if (zoom != null && !initial) this.map.setZoom(zoom)
    } else if (initial) this.map.setView([0, 0], zoom == null ? 2 : zoom)
  },

  // everything on the map in view; false when there is nothing
  fit(animate) {
    const pts = []
    for (const r of this.data.routes) pts.push(...flat(r.points))
    for (const m of this.data.markers) {
      const have = m.vehicle && this.markers.get(m.id)
      pts.push(have ? have.target.at : m.at)
    }
    for (const a of this.data.areas) pts.push(...around(a.at, a.radius))
    if (!pts.length) return false
    const opts = {padding: [40, 40]}
    // a pin stands above its point
    if (this.data.markers.some((m) => m.kind === "pin")) opts.paddingTopLeft = [40, 60]
    // one point alone has no size to fit: a street, not the closest zoom there is
    if (pts.every((p) => p[0] === pts[0][0] && p[1] === pts[0][1])) opts.maxZoom = 16
    if (!animate) this.map.fitBounds(pts, opts)
    else if (reducedMotion()) this.map.fitBounds(pts, {...opts, animate: false})
    else this.map.flyToBounds(pts, {...opts, duration: FLY_S})
    return true
  },

  // `focus_zoom`: the map goes to the marker that was just selected, never farther than it is now
  focus() {
    const have = this.data.focusZoom != null && this.markers.get(this.data.selected)
    if (!have) return
    const at = have.target ? have.target.at : have.layer.getLatLng()
    const zoom = Math.max(this.map.getZoom(), this.data.focusZoom)
    if (reducedMotion()) this.map.setView(at, zoom, {animate: false})
    else this.map.flyTo(at, zoom, {duration: FLY_S})
  },

  // ── areas ──
  syncAreas() {
    const seen = new Set()
    for (const a of this.data.areas) {
      seen.add(a.id)
      const sig = JSON.stringify(a)
      const have = this.areas.get(a.id)
      if (have && have.sig === sig) continue
      if (have) have.layer.remove()
      const dashed = a.style === "dashed"
      const layer = this.L.circle(a.at, {
        radius: a.radius,
        color: "currentColor",
        weight: 2,
        opacity: 1,
        fillOpacity: 1,
        dashArray: dashed ? "7 7" : null,
        className: (((this.data.cfg.area || {})[a.style]) || {})[a.tone] || "",
        interactive: false,
      }).addTo(this.map)
      // under the routes, also when it arrives after them
      if (this.routes.size) layer.bringToBack()
      this.areas.set(a.id, {layer, sig})
    }
    for (const [id, have] of this.areas) {
      if (seen.has(id)) continue
      have.layer.remove()
      this.areas.delete(id)
    }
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
          have.pin = m.kind === "pin"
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
      const made = {layer, sig, pin: m.kind === "pin", target: pose, shown: pose, seen: now()}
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
    if (m.kind === "pin") node.className = [cls, (this.data.cfg.pin_tone || {})[m.tone]].filter(Boolean).join(" ")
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
    const wrap = this.data.cfg.wrap || ""
    if (m.kind === "pin") return this.L.divIcon({html: node, className: wrap, iconSize: PIN, iconAnchor: [PIN[0] / 2, PIN[1]]})
    const size = m.kind === "vehicle" || m.kind === "depot" ? 40 : m.number ? 24 : m.kind === "place" ? 32 : 16
    return this.L.divIcon({html: node, className: wrap, iconSize: [size, size], iconAnchor: [size / 2, size / 2]})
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

  // the card sits to the right of the selected marker (to the left when there is no room); over a pin, or under it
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
    if (have.pin) {
      x = pt.x - w / 2
      if (room) x = Math.min(Math.max(8, x), Math.max(8, room - w - 8))
      y = pt.y - PIN[1] - 12 - h
      if (y < 8) y = pt.y + 12
    }
    if (tall) y = Math.min(Math.max(8, y), Math.max(8, tall - h - 8))
    pop.style.transform = `translate(${Math.round(x)}px, ${Math.round(y)}px)`
  },
}

// the `map_places/1` around an element, if any
const inList = (el) => (el && el.closest ? el.closest('[data-part="map-places"]') : null)

// the north, south, east and west ends of a circle of `radius` metres
function around([lat, lng], radius) {
  const up = radius / 111320
  const side = up / Math.max(0.01, Math.cos((lat * Math.PI) / 180))
  return [[lat + up, lng], [lat - up, lng], [lat, lng + side], [lat, lng - side]]
}

// points of a route: a list of [lat, lng], or a list of lists (MultiLineString)
function flat(points) {
  return points.length && Array.isArray(points[0][0]) ? points.flat() : points
}
