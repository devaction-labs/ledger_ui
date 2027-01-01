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
const log = {ready: false, maps: 0, tiles: [], views: [], bounds: [], removed: 0}

// A Leaflet with only what the hook calls; markers get a real element.
function fakeLeaflet() {
  const handlers = {}
  const layer = (extra = {}) => {
    const l = {
      handlers: {}, removed: false,
      on(ev, fn) { l.handlers[ev] = fn; return l },
      addTo() { return l },
      remove() { l.removed = true; return l },
      // like Leaflet: a layer only has its element once the map has a view
      getElement() { return log.ready ? l.el : undefined },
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
        setView(c, z) { log.ready = true; log.views.push([c, z]) },
        fitBounds(b, o) { log.ready = true; log.bounds.push([b, o]) },
        getZoom: () => log.at || 12,
        flyTo(c, z, o) { log.flights.push([c, z, o]) },
        flyToBounds(b, o) { log.flights.push([b, o]) },
        setZoom() {}, zoomIn() { log.zoom = "in" }, zoomOut() { log.zoom = "out" },
        on(ev, fn) { handlers[ev] = fn }, invalidateSize() {},
        latLngToContainerPoint: () => ({x: 100, y: 80}),
        remove() { log.removed++ },
      }
      return m
    },
    tileLayer: (url, o) => {
      const t = layer({url, o, setUrl(u) { log.tiles.push(u); t.url = u }})
      log.layers.push(t)
      return t
    },
    polyline: (pts, o) => {
      const l = layer({pts, o, setLatLngs(p) { l.pts = p }})
      l.el = w.document.createElement("div")
      l.el.getTotalLength = () => 100
      return l
    },
    circle: (at, o) => layer({at, o, bringToBack() { log.back++ }}),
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

function render({markers = [M("a"), M("b", [3, 4], "stop")], selected = null, center = null, zoom = null, routes = [{id: "r", points: [[1, 2], [3, 4]], style: "solid", tone: "accent"}]} = {}) {
  const attr = (n, v) => (v == null ? "" : `data-lu-${n}='${typeof v === "string" ? v : JSON.stringify(v)}'`)
  document.body.innerHTML = `<div id="mt" ${attr("markers", markers)} ${attr("routes", routes)}
    ${attr("tiles", TILES)} ${attr("config", CFG)} ${attr("center", center)} ${attr("zoom", zoom == null ? null : String(zoom))}
    ${attr("selected", selected)} data-lu-on-select="pick">
    <div data-part="map-tracker-map"></div>
    <template data-icon="truck"><svg data-icon="truck"></svg></template>
    <div data-part="map-tracker-zoom" hidden><button data-lu-zoom="in"></button><button data-lu-zoom="out"></button></div>
    <div data-part="map-tracker-popover" hidden>card</div></div>`
  return document.getElementById("mt")
}

function mount(opts, prepare) {
  Object.assign(log, {ready: false, maps: 0, tiles: [], views: [], bounds: [], flights: [], back: 0, at: null, layers: [], removed: 0, zoom: null})
  const el = render(opts)
  if (prepare) prepare(el)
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

// ── vehicles drawn from above ──
const ROAD = [[0, 0], [0.01, 0], [0.01, 0.01]] // north, then east
const V = (extra) => ({id: "v", kind: "vehicle", vehicle: "van", tone: "accent", label: "Van", ...extra})
const drawn = (el) => {
  const t = document.createElement("template")
  t.setAttribute("data-vehicle", "van:accent")
  t.innerHTML = "<svg data-type=van></svg>"
  el.appendChild(t)
}
const mountVehicle = async (marker, route = {}) => {
  // the frames are run by hand
  globalThis.requestAnimationFrame = () => 1
  globalThis.cancelAnimationFrame = () => {}
  const made = mount({markers: [marker], routes: [{id: "r", points: ROAD, style: "solid", tone: "accent", ...route}]}, drawn)
  await tick()
  const set = (m) => { made.el.setAttribute("data-lu-markers", JSON.stringify([m])); made.h.updated() }
  const deg = () => Number(made.h.markers.get("v").layer.el.querySelector("[data-lu-turn]").style.transform.match(/rotate\((.*)deg\)/)[1])
  return {...made, set, deg, at: () => made.h.markers.get("v").layer.latlng}
}
const settle = (h) => { for (const have of h.gliding) have.t0 = -1e9; h.glide() }

test("a vehicle on a route is drawn on the road, turned to its direction", {skip}, async () => {
  const {h, deg, at} = await mountVehicle(V({route: "r", progress: 0.25}))
  assert.ok(h.markers.get("v").layer.el.querySelector("svg[data-type=van]"))
  assert.equal(deg(), 0)
  assert.ok(Math.abs(at()[0] - 0.005) < 1e-4)
  h.destroyed()
})

test("a new position drives along the route and through the corner, not straight to the place", {skip}, async () => {
  const {h, set, deg, at} = await mountVehicle(V({route: "r", progress: 0.25}))
  set(V({route: "r", progress: 0.75}))
  assert.equal(h.gliding.size, 1)
  const have = h.markers.get("v")
  have.ms = 1000
  have.t0 = performance.now() - 500 // half way: the corner
  h.glide()
  assert.ok(Math.abs(at()[0] - 0.01) < 5e-4 && at()[1] < 5e-4, String(at()))
  assert.ok(deg() > 0 && deg() <= 90)
  settle(h)
  assert.equal(deg(), 90)
  assert.equal(h.gliding.size, 0)
  h.destroyed()
})

test("a GPS reading near the route is put on it; a far one is drawn where it is", {skip}, async () => {
  const {h, set, deg, at} = await mountVehicle(V({route: "r", at: [0.004, 0.0002]}))
  assert.ok(Math.abs(at()[1]) < 1e-9)
  set(V({route: "r", at: [0.004, 0.004]}))
  settle(h)
  assert.deepEqual(at(), [0.004, 0.004])
  assert.ok(Math.abs(deg() - 90) < 1) // it moved east
  h.destroyed()
})

test("without a route it points to where it moved; `heading` wins", {skip}, async () => {
  const {h, set, deg} = await mountVehicle(V({at: [0, 0]}))
  assert.equal(deg(), 0)
  set(V({at: [-0.01, 0]}))
  settle(h)
  assert.equal(deg(), 180)
  set(V({at: [-0.01, 0], heading: 45}))
  settle(h)
  assert.equal(((deg() % 360) + 360) % 360, 45)
  h.destroyed()
})

test("a patch that does not move the vehicle does not start a drive", {skip}, async () => {
  const {h, el} = await mountVehicle(V({route: "r", progress: 0.25}))
  el.setAttribute("data-lu-selected", "v")
  h.updated()
  assert.equal(h.gliding.size, 0)
  h.destroyed()
})

test("`travelled` draws the covered stretch up to the vehicle and fades the rest", {skip}, async () => {
  const {h} = await mountVehicle(V({route: "r", progress: 0.25}), {travelled: true})
  const {done} = h.routes.get("r")
  assert.equal(done.pts.length, 2)
  assert.ok(Math.abs(done.pts[1][0] - 0.005) < 1e-4)
  h.destroyed()
})

test("a numbered stop carries its number, state and accessible name", {skip}, async () => {
  const stop = {id: "s", at: [1, 1], kind: "stop", number: "3", state: "done", tone: "accent", label: "Padaria", name: "3, Padaria, Done"}
  const {h} = mount({markers: [stop], routes: []})
  await tick()
  const el = h.markers.get("s").layer.el
  assert.equal(el.textContent, "3")
  assert.equal(el.getAttribute("aria-label"), "3, Padaria, Done")
  h.destroyed()
})

test("on the first load the vehicles are already turned, before any updated()", {skip}, async () => {
  const {h} = await mountVehicle(V({heading: 90}))
  const turn = (id) => h.markers.get(id).layer.el.querySelector("[data-lu-turn]").style.transform
  assert.equal(turn("v"), "rotate(90deg)")
  h.destroyed()
  const east = await mountVehicle(V({route: "r", progress: 0.75}))
  assert.equal(east.deg(), 90)
  east.h.destroyed()
})

test("on the first load the markers have their accessible name", {skip}, async () => {
  const stop = {id: "s", at: [1, 1], kind: "stop", number: "3", state: "done", tone: "accent", label: "Padaria", name: "3, Padaria, Done"}
  const {h} = mount({markers: [stop, M("a", [2, 2], "place")], routes: []})
  await tick()
  const label = (id) => h.markers.get(id).layer.el
  assert.equal(label("s").getAttribute("aria-label"), "3, Padaria, Done")
  assert.equal(label("s").getAttribute("role"), "button")
  assert.equal(label("a").getAttribute("aria-label"), "a")
  h.destroyed()
})

test("the solid route is drawn in on mount, the dashed one is not, nor with reduced motion", {skip}, async () => {
  const routes = [
    {id: "s", points: [[1, 2], [3, 4]], style: "solid", tone: "accent"},
    {id: "d", points: [[1, 2], [3, 4]], style: "dashed", tone: "accent"},
  ]
  const run = async () => { const m = mount({routes}); await tick(); return m }
  const a = await run()
  assert.equal(a.h.routes.get("s").layer.el.style.strokeDasharray, "100")
  assert.equal(a.h.routes.get("s").layer.el.style.strokeDashoffset, "100") // starts undrawn; the frame is ours to run
  assert.equal(a.h.routes.get("d").layer.el.style.strokeDasharray, "")
  a.h.destroyed()
  w.matchMedia = () => ({matches: true})
  try {
    const b = await run()
    assert.equal(b.h.routes.get("s").layer.el.style.strokeDasharray, "")
    b.h.destroyed()
  } finally { delete w.matchMedia }
})

test("`@myself` as target reaches LiveView as a number", {skip}, async () => {
  const {el, h, pushed} = mount()
  await tick()
  el.setAttribute("data-lu-target", "7")
  h.updated()
  h.markers.get("a").layer.handlers.click()
  assert.deepEqual(pushed, [[7, "pick", {id: "a"}]])
  h.destroyed()
})

// ── fixes of the drawn vehicles ──
test("a route with one point, or only equal ones, keeps a vehicle with `progress` on that point", {skip}, async () => {
  for (const points of [[[5, 6]], [[5, 6], [5, 6]]]) {
    const {h, at} = await mountVehicle(V({route: "r", progress: 0.5}), {points})
    assert.deepEqual(at(), [5, 6])
    h.destroyed()
  }
})

test("the measured path stays when only the look of the route changes", {skip}, async () => {
  const {el, h} = await mountVehicle(V({route: "r", progress: 0.25}), {travelled: true})
  const path = h.routes.get("r").path
  assert.ok(path)
  const route = (extra) => JSON.stringify([{id: "r", points: ROAD, style: "solid", tone: "accent", travelled: true, ...extra}])
  el.setAttribute("data-lu-routes", route({tone: "chart-2", style: "dashed"}))
  h.updated()
  assert.equal(h.routes.get("r").path, path)
  assert.equal(h.markers.get("v").shown.path, path)
  assert.equal(h.routes.get("r").done.pts.length, 2) // the covered stretch is still drawn
  // other points: measured again
  el.setAttribute("data-lu-routes", route({points: [[0, 0], [0.02, 0]]}))
  h.updated()
  assert.notEqual(h.routes.get("r").path, path)
  h.destroyed()
})

test("a MultiLineString keeps its parts: the jump is no road and the covered stretch has no line across it", {skip}, async () => {
  const parts = [[[0, 0], [0.01, 0]], [[0, 0.02], [0.01, 0.02]]]
  const {h, at} = await mountVehicle(V({route: "r", progress: 0.75}), {points: parts, travelled: true})
  assert.ok(Math.abs(at()[0] - 0.005) < 1e-4 && Math.abs(at()[1] - 0.02) < 1e-9, String(at()))
  const {done} = h.routes.get("r")
  assert.equal(done.pts.length, 2)
  assert.deepEqual(done.pts[0], parts[0])
  assert.equal(h.markers.get("v").shown.path.total < 2300, true)
  h.destroyed()
})

test("an explicit `heading` is kept while it drives, whatever the road does", {skip}, async () => {
  const {h, set, deg} = await mountVehicle(V({route: "r", progress: 0.25, heading: 90}))
  set(V({route: "r", progress: 0.75, heading: 90}))
  const have = h.markers.get("v")
  have.ms = 1000
  for (const k of [0.2, 0.5, 0.8]) {
    have.t0 = performance.now() - 1000 * k
    h.glide()
    assert.ok(Math.abs(deg() - 90) < 1, `${k}: ${deg()}`)
  }
  // a drive that starts in the middle of another one
  have.t0 = performance.now() - 500
  h.glide()
  set(V({route: "r", progress: 0.9, heading: 90}))
  have.ms = 1000
  have.t0 = performance.now() - 300
  h.glide()
  assert.ok(Math.abs(deg() - 90) < 1, String(deg()))
  h.destroyed()
})

test("from an explicit heading to the road's, the turn is smooth", {skip}, async () => {
  const {h, set, deg} = await mountVehicle(V({route: "r", progress: 0.25, heading: 90}))
  set(V({route: "r", progress: 0.1}))
  const have = h.markers.get("v")
  have.ms = 1000
  have.t0 = performance.now() - 500
  h.glide()
  assert.ok(deg() > 10 && deg() < 80, String(deg()))
  settle(h)
  assert.equal(deg(), 0)
  h.destroyed()
})

test("the vehicle that arrives always gets its last stretch, even inside the limit of the others", {skip}, async () => {
  globalThis.requestAnimationFrame = () => 1
  globalThis.cancelAnimationFrame = () => {}
  const routes = ["r", "s"].map((id) => ({id, points: ROAD, style: "solid", tone: "accent", travelled: true}))
  const W = (extra) => V({id: "w", route: "s", ...extra})
  const {el, h} = mount({markers: [V({route: "r", progress: 0.1}), W({progress: 0.1})], routes}, drawn)
  await tick()
  el.setAttribute("data-lu-markers", JSON.stringify([V({route: "r", progress: 0.9}), W({progress: 0.9})]))
  h.updated()
  const [v, w] = [h.markers.get("v"), h.markers.get("w")]
  h.trailed = performance.now() + 10000 // the limit of the ones on the move is on
  v.ms = w.ms = 1000
  v.t0 = performance.now() - 2000 // v arrives, w goes on
  w.t0 = performance.now() - 100
  const before = h.routes.get("s").done.pts
  h.glide()
  const end = h.routes.get("r").done.pts
  assert.equal(end.length, 3, JSON.stringify(end)) // the corner and the point it arrived at
  assert.ok(Math.abs(end[2][1] - 0.008) < 1e-4)
  assert.equal(h.routes.get("s").done.pts, before) // w stays inside the limit
  assert.equal(h.trailed > performance.now() + 5000, true) // and the arrival did not restart it
  h.destroyed()
})

// ── places: pins, areas, flying to the selected one ──
const PINS = [
  {id: "a", at: [1, 2], kind: "pin", label: "a", icon: "truck", tone: "info"},
  {id: "b", at: [3, 4], kind: "pin", label: "b", icon: "truck", tone: "accent"},
]
const extra = (values) => (el) => {
  for (const [k, v] of Object.entries(values)) el.dataset[k] = typeof v === "string" ? v : JSON.stringify(v)
}

test("a pin has its tone, its icon and its tip on the place", {skip}, async () => {
  const cfg = {...CFG, pin: "pin", pin_tone: {info: "t-info", accent: "t-acc"}}
  const {h} = mount({markers: PINS, routes: []}, extra({luConfig: cfg}))
  await tick()
  const {layer} = h.markers.get("a")
  assert.equal(layer.el.firstElementChild.className, "pin t-info")
  assert.ok(layer.el.querySelector("svg"))
  assert.deepEqual(layer.o.icon.o.iconAnchor, [16, 39])
  h.destroyed()
})

test("the card of a pin opens above it", {skip}, async () => {
  const {el, h} = mount({markers: PINS, routes: [], selected: "a"})
  await tick()
  const pop = el.querySelector("[data-part=map-tracker-popover]")
  Object.defineProperty(pop, "offsetHeight", {value: 20})
  h.placePopover()
  // the fake map puts every marker at 100, 80: 80 - 39 (the pin) - 12 - 20
  assert.equal(pop.style.transform, "translate(-10px, 9px)")
  h.destroyed()
})

test("areas are circles in metres, updated, removed and part of what the map fits", {skip}, async () => {
  const area = {id: "z", at: [0, 0], radius: 111320, tone: "accent", style: "dashed"}
  const cfg = {...CFG, area: {dashed: {accent: "a-dash"}, solid: {accent: "a-solid"}}}
  const {el, h} = mount({markers: [], routes: []}, extra({luAreas: [area], luConfig: cfg}))
  await tick()
  const first = h.areas.get("z").layer
  assert.equal(first.o.radius, 111320)
  assert.equal(first.o.className, "a-dash")
  assert.deepEqual(log.bounds[0][0].map((p) => p.map((n) => Math.round(n) + 0)), [[1, 0], [-1, 0], [0, 1], [0, -1]])
  h.updated()
  assert.equal(h.areas.get("z").layer, first)
  el.dataset.luAreas = JSON.stringify([{...area, style: "solid"}])
  h.updated()
  assert.ok(first.removed)
  assert.equal(h.areas.get("z").layer.o.className, "a-solid")
  el.dataset.luAreas = "[]"
  h.updated()
  assert.equal(h.areas.size, 0)
  h.destroyed()
})

test("focus_zoom flies to the marker that becomes selected, and only then", {skip}, async () => {
  const {el, h} = mount({markers: PINS, routes: []}, extra({luFocusZoom: "15"}))
  await tick()
  el.dataset.luSelected = "b"
  h.updated()
  assert.deepEqual(log.flights.map((f) => f.slice(0, 2)), [[[3, 4], 15]])
  h.updated()
  assert.equal(log.flights.length, 1)
  log.at = 17 // closer already: it does not move away
  el.dataset.luSelected = "a"
  h.updated()
  assert.equal(log.flights[1][1], 17)
  delete el.dataset.luSelected
  h.updated()
  assert.equal(log.flights.length, 2)
  h.destroyed()
})

test("without focus_zoom the selection does not move the map", {skip}, async () => {
  const {el, h} = mount({markers: PINS, routes: []})
  await tick()
  el.dataset.luSelected = "b"
  h.updated()
  assert.equal(log.flights.length, 0)
  h.destroyed()
})

test("focus_zoom opens the map on the marker that is already selected", {skip}, async () => {
  const {h} = mount({markers: PINS, routes: [], selected: "b"}, extra({luFocusZoom: "15"}))
  await tick()
  assert.deepEqual(log.views[0], [[3, 4], 15])
  h.destroyed()
})

test("lu:map-fit shows everything again, and stops with the hook", {skip}, async () => {
  const {el, h} = mount({markers: PINS, routes: []})
  await tick()
  const fit = () => el.dispatchEvent(new w.CustomEvent("lu:map-fit"))
  fit()
  assert.deepEqual(log.flights[0][0], [[1, 2], [3, 4]])
  h.destroyed()
  fit()
  assert.equal(log.flights.length, 1)
})

test("Escape presses the close button of an open card", {skip}, async () => {
  const {el, h} = mount({markers: PINS, routes: [], selected: "a"})
  await tick()
  let closed = 0
  const btn = document.createElement("button")
  btn.dataset.part = "map-tracker-close"
  btn.addEventListener("click", () => closed++)
  el.querySelector("[data-part=map-tracker-popover]").appendChild(btn)
  const esc = () => el.dispatchEvent(new w.KeyboardEvent("keydown", {key: "Escape", bubbles: true}))
  esc()
  assert.equal(closed, 1)
  delete el.dataset.luSelected
  h.updated()
  esc()
  assert.equal(closed, 1)
  h.destroyed()
})

test("scroll_zoom=false leaves the wheel to the page", {skip}, async () => {
  const one = mount()
  await tick()
  assert.equal(log.mapOpts.scrollWheelZoom, true)
  one.h.destroyed()
  const two = mount({}, extra({luScrollZoom: "false"}))
  await tick()
  assert.equal(log.mapOpts.scrollWheelZoom, false)
  two.h.destroyed()
})

test("a card that is only rendered with the selection is found after the patch", {skip}, async () => {
  const {el, h} = mount({markers: PINS, routes: []}, (el) => el.querySelector("[data-part=map-tracker-popover]").remove())
  await tick()
  const card = document.createElement("div")
  card.dataset.part = "map-tracker-popover"
  card.hidden = true
  el.appendChild(card)
  el.dataset.luSelected = "a"
  h.updated()
  assert.equal(card.hasAttribute("hidden"), false)
  assert.match(card.style.transform, /translate/)
  h.destroyed()
})

test("another basemap on an open map brings its credit and its closest zoom", {skip}, async () => {
  const {el, h} = mount({markers: PINS, routes: []})
  await tick()
  h.updated()
  assert.equal(log.layers.length, 1)
  el.dataset.luTiles = JSON.stringify({light: "S/{z}", dark: "S/{z}", attribution: "osm", subdomains: "", max_zoom: 19})
  h.updated()
  assert.equal(log.layers.length, 2)
  assert.ok(log.layers[0].removed)
  assert.equal(log.layers[1].url, "S/{z}")
  assert.deepEqual(log.layers[1].o, {attribution: "osm", subdomains: "", maxZoom: 19})
  h.updated()
  assert.equal(log.layers.length, 2)
  h.destroyed()
})

test("a flight does not hold the vehicles: only an animated zoom does", {skip}, async () => {
  const {h} = mount()
  await tick()
  // a flight that is interrupted fires `zoomstart` and never `zoomend`
  if (h.map.handlers.zoomstart) h.map.handlers.zoomstart()
  assert.ok(!h.zooming)
  h.map.handlers.zoomanim()
  assert.equal(h.zooming, true)
  h.map.handlers.zoomend()
  assert.equal(h.zooming, false)
  h.destroyed()
})

test("Escape in the list of places closes the card of its place, and the focus stays there", {skip}, async () => {
  const {el, h} = mount({markers: PINS, routes: [], selected: "a"})
  await tick()
  const list = (id, target = "") => {
    const ul = document.createElement("ul")
    ul.dataset.part = "map-places"
    ul.innerHTML = `<button data-part="map-place" aria-pressed="true" phx-click="pick" phx-value-id="${id}" ${target}></button>`
    document.body.appendChild(ul)
    return ul.firstElementChild
  }
  const [mine, other, twin] = [list("a"), list("z"), list("a", 'phx-target="7"')]
  let closed = 0
  const btn = document.createElement("button")
  btn.dataset.part = "map-tracker-close"
  btn.addEventListener("click", () => closed++)
  el.querySelector("[data-part=map-tracker-popover]").appendChild(btn)
  const esc = (at) => at.dispatchEvent(new w.KeyboardEvent("keydown", {key: "Escape", bubbles: true}))
  esc(document.body)
  esc(other) // the list of another map
  esc(twin) // and of one in another component, with the same id selected
  assert.equal(closed, 0)
  mine.focus()
  esc(mine)
  assert.equal(closed, 1)
  assert.equal(document.activeElement, mine)
  h.destroyed()
  esc(mine)
  assert.equal(closed, 1)
})
