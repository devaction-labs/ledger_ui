---
name: ledger-ui-map-tracker
description: >-
  Working on the Ledger UI component map_tracker (map_tracker) in the ledger_ui repo: A map with routes, markers and a card for the selected item (`<.map_tracker>`), for tracking vehicles, deliveries and stops.
disable-model-invocation: true
---

# LedgerUI.Components.MapTracker

Components: `<.map_tracker>`. Source: `lib/ledger_ui/components/map_tracker.ex`.

## How it works

A map with routes, markers and a card for the selected item (`<.map_tracker>`), for tracking vehicles, deliveries and stops.

- Source: `lib/ledger_ui/components/map_tracker.ex`
- Hooks: `LedgerUI.MapTracker`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.MapTracker`).
- Hook `LedgerUI.MapTracker` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A map with routes, markers and a card for the selected item (`<.map_tracker>`), for tracking
vehicles, deliveries and stops.

    <.map_tracker
      id="fleet"
      selected={@selected}
      on_select="select_marker"
      routes={[
        %{id: "r1", points: [{-23.55, -46.63}, {-23.52, -46.60}], style: "solid"},
        %{id: "r2", points: [{-23.52, -46.60}, {-23.48, -46.55}], style: "dashed"}
      ]}
      markers={[
        %{id: "FT-204", at: {-23.53, -46.61}, kind: "vehicle", label: "FT-204"},
        %{id: "dest", at: {-23.48, -46.55}, kind: "stop", label: "Terminal Norte"}
      ]}
    >
      <:overlay><.section_header title="Frota" /></:overlay>
      <:popover :if={@selected}>
        <b>{@selected}</b> · chega em 18 min
      </:popover>
      <:list>
        <.data_list>...</.data_list>
      </:list>
    </.map_tracker>

## The map

The `LedgerUI.MapTracker` hook draws the map with [Leaflet](https://leafletjs.com) (1.9.4). Nothing is
downloaded until a map is on the page: the hook uses `window.L` when the app already loaded Leaflet and
otherwise adds the stylesheet and the script from `unpkg.com` (version pinned, with a Subresource
Integrity hash) on mount, once for the whole page. An app with a strict CSP loads Leaflet itself
(`import L from "leaflet"; window.L = L` plus its CSS) and the hook uses it.

The tiles are free and need no key: Esri "World Light Gray Base" and "World Dark Gray Base" (the gray
canvas basemaps, with discreet labels; max zoom 16), swapped when `data-theme` of the page changes, with
the Esri attribution always visible. (CARTO's free basemaps were the default until they began answering
keyless requests with an "API KEY REQUIRED" watermark tile.) Another provider goes in `tiles`:

    tiles={%{
      light: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
      dark: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
      attribution: ~s(&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>),
      max_zoom: 19
    }}

(`light`, `dark`, `attribution`, `subdomains` and `max_zoom`; what is missing keeps the Esri value;
`attribution` is HTML, so it must come from you, never from a user.) Mind the terms of use of the
provider you pick.

Without JavaScript (or while Leaflet loads) the box is a `bg-sunken` placeholder and the `:list` is
visible. The map node is `phx-update="ignore"`; the overlay, the card and the list are drawn by
LiveView, outside of it, and a patch (another `selected`, new `markers`, new `routes`) updates the
same map without recreating it. `center` and `zoom` only move the view when they change.

## Routes

The kit never calls a routing API (no keys, no network): the app asks the one it prefers (Google
Routes, Mapbox Directions, OSRM, GraphHopper, Valhalla, HERE) and hands the geometry over as it came.
Each route has exactly one of three keys, otherwise `ArgumentError`:

  * `points`: `[{lat, lng}]` (also `%{lat:, lng:}` and `[lat, lng]`).
  * `polyline`: a Google Encoded Polyline, with `precision: 5` (the default: Google, GraphHopper, OSRM
    default) or `precision: 6` (Mapbox `polyline6`, Valhalla, OSRM `geometries=polyline6`). Decoded by
    `decode_polyline/2`.
  * `geojson`: `%{"type" => "LineString", "coordinates" => [[lng, lat], ...]}` or a `MultiLineString`
    (GeoJSON is longitude first; the kit swaps it).

Other keys: `id`, `style` (`"solid"`, the default, drawn on mount, or `"dashed"`), `tone`
(`"accent"`, the default, `"pos"`, `"neg"`, `"warn"`, `"info"`, `"neutral"`) and `label`, `eta` and
`distance`, which are only carried in the data (`data-lu-routes`) for your own use. `tone` also takes
`"chart-1"` to `"chart-5"`, for a map with several routes at once. `travelled: true` draws the stretch already
covered in the full colour and the rest faded, up to the first marker that names the route (see "Vehicles").

    # Google Routes API: routes[0].polyline.encodedPolyline
    %{id: "r1", polyline: route["polyline"]["encodedPolyline"]}

    # Mapbox Directions with geometries=polyline6, or OSRM with geometries=polyline6
    %{id: "r1", polyline: route["geometry"], precision: 6}

    # OSRM / Mapbox with geometries=geojson
    %{id: "r1", geojson: route["geometry"], style: "dashed"}

## Markers

`kind: "vehicle"` is a 40px rounded square in `accent` with the `truck` icon, `"stop"` a round `panel`
dot with an `accent` ring and `"place"` a round `panel` pin with a muted `label` next to it. `icon`
replaces the icon of a `vehicle` or `place` (any name of `<.icon>`). Clicking a marker (or Enter on
it) sends `on_select` with `%{"id" => id}`; the app answers with `selected`. The `:popover` card follows
the selected marker as the map moves and zooms. Without `center` and `zoom` the map fits routes and
markers. `height` is in pixels. Two icon buttons at the top left zoom in and out (Leaflet's own control
is off). With `prefers-reduced-motion` the solid route is not drawn in.

A `"stop"` with a `number` is a numbered square in the colour of its `tone`, filled when `state` is `"done"`,
dark with a halo when `"current"` and outlined when `"pending"` (the default). `kind: "depot"` is the dark square
with a building and its `label` under it, where the routes start.

## Vehicles

With `vehicle:` a marker is the vehicle itself, seen from above and turned to the direction of the road:

    routes={[
      %{id: "r1", polyline: @polyline, travelled: true},
      %{id: "r2", polyline: @other_route, tone: "chart-2"}
    ]}
    markers={[
      %{id: "FT-204", kind: "vehicle", vehicle: "semi", route: "r1", at: @position},
      %{id: "FT-307", kind: "vehicle", vehicle: "van", route: "r2", progress: 0.4, tone: "chart-2"},
      %{id: "FT-118", kind: "vehicle", vehicle: "motorcycle", at: @other, heading: 90}
    ]}

`vehicle` is a type of `<.vehicle>` (`semi truck van pickup car motorcycle bus`) and `tone` its colour (any of
`<.vehicle>`; the default is `"accent"`). Where it is and where it points:

  * `route` and `at` (a GPS reading): up to 50 m from the route the vehicle is put on it and follows its
    curves. Farther than that it is drawn where the reading says, so a driver off the route is seen off the route.
  * `route` and `progress` (`0.0` to `1.0`, by distance): the point of the route, with no GPS.
  * `at` alone: it points to where it last moved.
  * `heading` (degrees, clockwise, `0` is north) wins over the calculated direction.

When a patch moves the vehicle it drives there along the route instead of jumping, in the time between the last two
readings (at most 5 seconds). With `prefers-reduced-motion`, or in a hidden tab, it goes straight to the place.

## `<.map_tracker>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `center` | `:any` | `nil` | `{lat, lng}`. Without it (or without `zoom`) the map fits routes and markers. |
| `zoom` | `:integer` | `nil` |  |
| `routes` | `:list` | `[]` | See "Routes": `points`, `polyline` or `geojson`. |
| `markers` | `:list` | `[]` | `%{id, at: {lat, lng}, kind: "vehicle" \| "stop" \| "place" \| "depot", label, icon}`; a vehicle also takes `vehicle, tone, route, progress, heading` and a stop `number, state, tone`. |
| `selected` | `:string` | `nil` | The `id` of the selected marker. |
| `height` | `:integer` | `560` | In pixels. |
| `on_select` | `:string` | `nil` | Event sent with `%{"id" => id}` when a marker is clicked. |
| `target` | `:any` | `nil` | `phx-target` of `on_select`. |
| `tiles` | `:map` | `nil` | `%{light, dark, attribution, subdomains, max_zoom}`; the default is Esri. |
| `label` | `:string` | `nil` | The accessible name of the map (default: "Map"). |
| `popover_label` | `:string` | `nil` | The accessible name of the card. |
| `zoom_in_label` | `:string` | `nil` |  |
| `zoom_out_label` | `:string` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:list>` - The list over the bottom of the map; the only content without JavaScript.
- `<:overlay>` - A header over the top of the map, to the right of the zoom buttons.
- `<:popover>` - The card anchored to the selected marker.

## Implement / change

- Source: `lib/ledger_ui/components/map_tracker.ex`
- Tests:
  - `test/ledger_ui/components/map_tracker_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/map_tracker.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
