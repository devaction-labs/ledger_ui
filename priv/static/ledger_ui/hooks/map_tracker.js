// `map_tracker/1`: a Leaflet map with routes, markers and the card of the selected marker.
//
// Leaflet is loaded on mount, once per page: `window.L` when the app already has it, otherwise the
// stylesheet and the script of unpkg (pinned version, Subresource Integrity). The server sends the data as
// JSON in `data-lu-*` (markers, routes already as [lat, lng], tiles, the classes of what is drawn in
// `data-lu-config`, which the Elixir module owns) and the icons as `<template data-icon>`.
// The map lives in the `phx-update="ignore"` node; `updated()` only syncs markers, routes, the selection
// and the view when `center`/`zoom` changed, never recreating the map.
import {keep, stickAttr} from "../lib/keep.js"

const VERSION = "1.9.4"
const BASE = `https://unpkg.com/leaflet@${VERSION}/dist/`
const CSS = {href: BASE + "leaflet.css", integrity: "sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY="}
const JS = {src: BASE + "leaflet.js", integrity: "sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo="}
const DRAW_MS = 900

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
    this.routes = new Map() // id -> {layer, sig}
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
    this.syncMarkers()
    this.syncRoutes()
    if (before.view !== this.data.view) this.setView(false)
    this.selection()
  },

  destroyed() {
    this.dead = true
    this.el.removeEventListener("click", this.onClick)
    this.theme && this.theme.disconnect()
    this.ro && this.ro.disconnect()
    clearTimeout(this.drawTimer)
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
    this.icons = {}
    this.el.querySelectorAll("template[data-icon]").forEach((t) => {
      const holder = document.createElement("div")
      holder.appendChild(t.content.cloneNode(true))
      this.icons[t.getAttribute("data-icon")] = holder.innerHTML
    })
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
    this.syncRoutes(true)
    this.syncMarkers()
    this.setView(true)
    this.place = () => this.placePopover()
    this.map.on("move zoom viewreset resize", this.place)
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
    for (const m of this.data.markers) pts.push(m.at)
    if (pts.length) {
      this.map.fitBounds(pts, {padding: [40, 40]})
      if (zoom != null && !initial) this.map.setZoom(zoom)
    } else if (initial) this.map.setView([0, 0], zoom == null ? 2 : zoom)
  },

  // ── routes ──
  syncRoutes(initial) {
    const L = this.L
    const seen = new Set()
    for (const r of this.data.routes) {
      seen.add(r.id)
      const sig = JSON.stringify([r.points, r.style, r.tone])
      const have = this.routes.get(r.id)
      if (have && have.sig === sig) continue
      if (have) have.layer.remove()
      const dashed = r.style === "dashed"
      const cls = (this.data.cfg[dashed ? "dashed" : "solid"] || {})[r.tone] || ""
      const layer = L.polyline(r.points, {
        color: "currentColor",
        weight: 4,
        opacity: 1,
        fill: false,
        lineCap: dashed ? "butt" : "round",
        lineJoin: "round",
        dashArray: dashed ? "6 6" : null,
        className: cls,
        interactive: false,
      }).addTo(this.map)
      this.routes.set(r.id, {layer, sig})
      if (initial && !dashed) this.drawIn(layer)
    }
    for (const [id, have] of this.routes) {
      if (seen.has(id)) continue
      have.layer.remove()
      this.routes.delete(id)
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
      const sig = JSON.stringify([m.kind, m.label, m.icon])
      const have = this.markers.get(m.id)
      if (have) {
        have.layer.setLatLng(m.at)
        if (have.sig !== sig) {
          have.layer.setIcon(this.icon(m))
          have.layer.options.title = m.label || ""
          have.sig = sig
          this.decorate(have.layer, m)
        }
        continue
      }
      const layer = L.marker(m.at, {icon: this.icon(m), title: m.label || "", keyboard: true, riseOnHover: true})
      layer.on("click", () => this.choose(m.id))
      layer.addTo(this.map)
      this.decorate(layer, m)
      this.markers.set(m.id, {layer, sig})
    }
    for (const [id, have] of this.markers) {
      if (seen.has(id)) continue
      have.layer.remove()
      this.markers.delete(id)
    }
  },

  icon(m) {
    const cls = this.data.cfg[m.kind] || ""
    const node = document.createElement("span")
    node.className = cls
    node.setAttribute("data-marker", m.id)
    if (m.icon && this.icons[m.icon]) node.innerHTML = this.icons[m.icon]
    if (m.kind === "place" && m.label) {
      node.classList.add("relative")
      const label = document.createElement("span")
      label.className = this.data.cfg.label || ""
      label.textContent = m.label
      node.appendChild(label)
    }
    const size = m.kind === "vehicle" ? 40 : m.kind === "place" ? 32 : 16
    return this.L.divIcon({html: node, className: this.data.cfg.wrap || "", iconSize: [size, size], iconAnchor: [size / 2, size / 2]})
  },

  decorate(layer, m) {
    const el = layer.getElement && layer.getElement()
    if (!el) return
    el.setAttribute("role", "button")
    if (m.label) el.setAttribute("aria-label", m.label)
  },

  choose(id) {
    const {onSelect, target} = this.data
    if (!onSelect) return
    target ? this.pushEventTo(target, onSelect, {id}) : this.pushEvent(onSelect, {id})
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
    let x = pt.x + 28
    if (room && x + w > room - 8) x = Math.max(8, pt.x - 28 - w)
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
