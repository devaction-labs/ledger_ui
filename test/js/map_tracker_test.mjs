// `LedgerUI.MapTracker` with a mocked Leaflet: it builds the map once, swaps the tiles with data-theme, sends
// the marker click, and `updated()` syncs markers and the selection without recreating the map.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/map_tracker_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

let hook, w
const log = {maps: 0, tiles: [], views: [], bounds: [], removed: 0}

// A Leaflet with only what the hook calls; markers get a real element.
function fakeLeaflet() {
  const handlers = {}
  const layer = (extra = {}) => {
    const l = {
      handlers: {}, removed: false,
      on(ev, fn) { l.handlers[ev] = fn; return l },
      addTo() { return l },
      remove() { l.removed = true; return l },
      getElement() { return l.el },
      ...extra,
    }
    return l
  }
  return {
    map: (el, opts) => {
      log.maps++
      log.mapOpts = opts
      const m = {
        el, handlers,
        attributionControl: {setPosition(p) { log.attr = p }},
        setView(c, z) { log.views.push([c, z]) },
        fitBounds(b, o) { log.bounds.push([b, o]) },
        setZoom() {}, zoomIn() { log.zoom = "in" }, zoomOut() { log.zoom = "out" },
        on(ev, fn) { handlers[ev] = fn }, invalidateSize() {},
        latLngToContainerPoint: () => ({x: 100, y: 80}),
        remove() { log.removed++ },
      }
      return m
    },
    tileLayer: (url, o) => {
      const t = layer({url, o, setUrl(u) { log.tiles.push(u); t.url = u }})
      return t
    },
    polyline: (pts, o) => layer({pts, o, getElement: () => null}),
    divIcon: (o) => ({o}),
    marker: (at, o) => {
      const m = layer({at, o, latlng: at,
        setLatLng(a) { m.latlng = a }, getLatLng: () => m.latlng,
        setIcon(i) { m.o.icon = i }})
      m.el = w.document.createElement("div")
      m.el.appendChild(o.icon.o.html)
      return m
    },
  }
}

if (JSDOM) {
  const dom = new JSDOM("<!doctype html><html data-theme=\"light\"><body></body></html>", {pretendToBeVisual: true})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, MutationObserver: w.MutationObserver, requestAnimationFrame: (f) => f(), ResizeObserver: undefined})
  w.L = fakeLeaflet()
  hook = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/map_tracker.js")))).default
}

const TILES = {light: "L/{z}", dark: "D/{z}", attribution: "x", subdomains: "abcd", max_zoom: 20}
const CFG = {vehicle: "veh", stop: "stp", place: "plc", label: "lbl", wrap: "wrap", solid: {accent: "s-acc"}, dashed: {accent: "d-acc"}, attribution_position: "topright"}
const M = (id, at = [1, 2], kind = "vehicle") => ({id, at, kind, label: id, icon: "truck"})

function render({markers = [M("a"), M("b", [3, 4], "stop")], selected = null, center = null, zoom = null} = {}) {
  const attr = (n, v) => (v == null ? "" : `data-lu-${n}='${typeof v === "string" ? v : JSON.stringify(v)}'`)
  document.body.innerHTML = `<div id="mt" ${attr("markers", markers)} ${attr("routes", [{id: "r", points: [[1, 2], [3, 4]], style: "solid", tone: "accent"}])}
    ${attr("tiles", TILES)} ${attr("config", CFG)} ${attr("center", center)} ${attr("zoom", zoom == null ? null : String(zoom))}
    ${attr("selected", selected)} data-lu-on-select="pick">
    <div data-part="map-tracker-map"></div>
    <template data-icon="truck"><svg data-icon="truck"></svg></template>
    <div data-part="map-tracker-zoom" hidden><button data-lu-zoom="in"></button><button data-lu-zoom="out"></button></div>
    <div data-part="map-tracker-popover" hidden>card</div></div>`
  return document.getElementById("mt")
}

function mount(opts) {
  Object.assign(log, {maps: 0, tiles: [], views: [], bounds: [], removed: 0, zoom: null})
  const el = render(opts)
  const pushed = []
  const h = Object.assign(Object.create(hook), {el, pushEvent: (n, p) => pushed.push([n, p]), pushEventTo: (t, n, p) => pushed.push([t, n, p])})
  h.mounted()
  return {el, h, pushed}
}

const tick = () => new Promise((r) => setTimeout(r, 0))

test("builds one map without Leaflet's zoom control, fits the data and shows the zoom buttons", {skip}, async () => {
  const {el, h} = mount()
  await tick()
  assert.equal(log.maps, 1)
  assert.equal(log.mapOpts.zoomControl, false)
  assert.equal(log.attr, "topright")
  assert.equal(log.bounds.length, 1)
  assert.deepEqual(log.bounds[0][0], [[1, 2], [3, 4], [1, 2], [3, 4]])
  assert.equal(el.querySelector("[data-part=map-tracker-zoom]").hasAttribute("hidden"), false)
  assert.equal(h.markers.size, 2)
  assert.equal(h.routes.size, 1)
  assert.equal(h.routes.get("r").layer.o.className, "s-acc")
  assert.equal(h.routes.get("r").layer.o.color, "currentColor")
  // the marker has the kit's classes and the icon of the template
  const span = h.markers.get("a").layer.el.firstElementChild
  assert.equal(span.className, "veh")
  assert.ok(span.querySelector("svg"))
  h.destroyed()
})

test("center and zoom set the view; the zoom buttons zoom", {skip}, async () => {
  const {el, h} = mount({center: [5, 6], zoom: 12})
  await tick()
  assert.deepEqual(log.views[0], [[5, 6], 12])
  assert.equal(log.bounds.length, 0)
  el.querySelector("[data-lu-zoom=out]").click()
  assert.equal(log.zoom, "out")
  el.querySelector("[data-lu-zoom=in]").click()
  assert.equal(log.zoom, "in")
  h.destroyed()
})

test("data-theme swaps the tiles", {skip}, async () => {
  const {h} = mount()
  await tick()
  assert.equal(h.tile.url, "L/{z}")
  document.documentElement.setAttribute("data-theme", "dark")
  await tick()
  assert.deepEqual(log.tiles, ["D/{z}"])
  document.documentElement.setAttribute("data-theme", "light")
  await tick()
  assert.deepEqual(log.tiles, ["D/{z}", "L/{z}"])
  h.destroyed()
})

test("clicking a marker pushes on_select with its id", {skip}, async () => {
  const {h, pushed} = mount()
  await tick()
  h.markers.get("b").layer.handlers.click()
  assert.deepEqual(pushed, [["pick", {id: "b"}]])
  h.destroyed()
})

test("a selected marker shows and places the card; none hides it", {skip}, async () => {
  const {el, h} = mount({selected: "a"})
  await tick()
  const pop = el.querySelector("[data-part=map-tracker-popover]")
  assert.equal(pop.hasAttribute("hidden"), false)
  assert.match(pop.style.transform, /translate\(128px, 60px\)/)
  assert.equal(h.markers.get("a").layer.el.firstElementChild.hasAttribute("data-selected"), true)
  assert.equal(h.markers.get("b").layer.el.firstElementChild.hasAttribute("data-selected"), false)
  el.setAttribute("data-lu-selected", "b")
  h.updated()
  assert.equal(h.markers.get("a").layer.el.firstElementChild.hasAttribute("data-selected"), false)
  assert.equal(h.markers.get("b").layer.el.firstElementChild.hasAttribute("data-selected"), true)
  el.removeAttribute("data-lu-selected")
  h.updated()
  assert.equal(pop.hasAttribute("hidden"), true)
  h.destroyed()
})

test("updated() syncs markers and routes without recreating the map or moving the view", {skip}, async () => {
  const {el, h} = mount()
  await tick()
  const b = h.markers.get("b").layer
  el.setAttribute("data-lu-markers", JSON.stringify([M("a", [9, 9]), M("c", [7, 7], "place")]))
  el.setAttribute("data-lu-routes", "[]")
  h.updated()
  assert.equal(log.maps, 1)
  assert.equal(log.bounds.length, 1)
  assert.equal(log.views.length, 0)
  assert.equal(b.removed, true)
  assert.deepEqual([...h.markers.keys()], ["a", "c"])
  assert.deepEqual(h.markers.get("a").layer.latlng, [9, 9])
  assert.equal(h.routes.size, 0)
  // a new center/zoom does move the view
  el.setAttribute("data-lu-center", "[1,1]")
  el.setAttribute("data-lu-zoom", "8")
  h.updated()
  assert.deepEqual(log.views[0], [[1, 1], 8])
  assert.equal(log.maps, 1)
  h.destroyed()
  assert.equal(log.removed, 1)
})
