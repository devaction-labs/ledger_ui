defmodule LedgerUI.Components.MapTracker do
  @moduledoc """
  A map with routes, markers and a card for the selected item (`<.map_tracker>`), for tracking
  vehicles, deliveries and stops, or for showing places: stores, pickup points, delivery areas. `map_places/1` is
  the list beside the map and `map_legend/1` the key under it.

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

  `basemap="streets"` is the detailed street map of OpenStreetMap (buildings, street names, shops; max zoom 19). It has
  no dark version, so in the dark theme the same tiles are inverted and dimmed with a CSS filter. Their
  [usage policy](https://operations.osmfoundation.org/policies/tiles/) asks for the attribution to stay visible and for
  the page to send its `Referer`, and gives no guarantee of service: for a product with real traffic, point `tiles` to a
  provider you have a contract with. `tiles` wins over `basemap`, key by key.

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

  `kind: "pin"` is the drop-shaped pin, with its tip on the place. `icon` (the default is `"pin"`) and `tone` (the tones
  of a route) tell the types of place apart. Its card opens above it.

  ## Places

  Stores on a street map, with a list that leads to each of them:

      <.map_places
        items={[
          %{id: "centro", title: "Loja Centro", description: "Av. Sete, 210", icon: "store", status: "Aberta", status_color: "success"},
          %{id: "cd", title: "CD Norte", description: "BR-324, km 8", icon: "warehouse", tone: "info"}
        ]}
        selected={@place}
        on_select="select_place"
      />
      <.button phx-click={fit_map(JS.push("close_place"), "stores")}>Ver todas</.button>

      <.map_tracker
        id="stores"
        basemap="streets"
        scroll_zoom={false}
        focus_zoom={15}
        selected={@place}
        on_select="select_place"
        on_close="close_place"
        markers={[
          %{id: "centro", at: {-12.98, -38.51}, kind: "pin", icon: "store", label: "Loja Centro"},
          %{id: "cd", at: {-12.89, -38.44}, kind: "pin", icon: "warehouse", tone: "info", label: "CD Norte"}
        ]}
        areas={[
          %{id: "today", at: {-12.98, -38.51}, radius: 3_000},
          %{id: "tomorrow", at: {-12.98, -38.51}, radius: 7_000, style: "dashed", tone: "info"}
        ]}
      >
        <:popover :if={@place}>...</:popover>
      </.map_tracker>
      <.map_legend items={[
        %{label: "Entrega hoje · 3 km", shape: "area"},
        %{label: "Entrega amanhã · 7 km", shape: "dashed", tone: "info"}
      ]} />

    * `focus_zoom`: when `selected` changes the map flies to that marker, at this zoom or closer. Without it the
      selection does not move the map. With `prefers-reduced-motion` it goes there at once.
    * `on_close`: puts a close button on the card (Escape works too, in the map and in its `map_places/1`) and sends this event; the app answers with
      `selected={nil}`.
    * `fit_map/2`: shows all the routes, markers and areas again.
    * `areas`: circles of `radius` metres around `at`. `style` is `"solid"` (filled, the default) or `"dashed"` (only
      the line). The map has no text for them: name them in a `map_legend/1`.
    * `scroll_zoom={false}`: the wheel scrolls the page instead of zooming the map.

  ## Vehicles

  With `vehicle:` a marker (`kind: "vehicle"`, which may be left out) is the vehicle itself, seen from above and turned to the direction of the road:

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
  """
  use LedgerUI.Component
  import LedgerUI.Components.Badge, only: [badge: 1]
  import LedgerUI.Components.Button, only: [button: 1]
  import LedgerUI.Components.Vehicle, only: [vehicle: 1]

  alias LedgerUI.Components.Vehicle
  alias LedgerUI.I18n
  alias Phoenix.LiveView.JS

  @kinds ~w(vehicle stop place depot pin)
  @states ~w(done current pending)
  @state_texts %{
    "done" => "map_tracker.stop_done",
    "current" => "map_tracker.stop_current",
    "pending" => "map_tracker.stop_pending"
  }
  @tones ~w(accent pos neg warn info neutral chart-1 chart-2 chart-3 chart-4 chart-5)
  @vehicle_types Vehicle.types()
  @vehicle_tones Vehicle.tone_names()
  @default_tiles %{
    "light" =>
      "https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}",
    "dark" =>
      "https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}",
    "attribution" =>
      ~s(Tiles &copy; <a href="https://www.esri.com" target="_blank" rel="noopener">Esri</a> &mdash; Esri, HERE, Garmin, FAO, NOAA, USGS),
    "subdomains" => "",
    "max_zoom" => 16
  }

  @street_tiles "https://tile.openstreetmap.org/{z}/{x}/{y}.png"
  @basemaps %{
    "gray" => @default_tiles,
    "streets" => %{
      "light" => @street_tiles,
      "dark" => @street_tiles,
      "attribution" =>
        ~s(&copy; <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener">OpenStreetMap</a> contributors),
      "subdomains" => "",
      "max_zoom" => 19
    }
  }
  # one set of tiles for both themes: the dark one is the light one inverted, with the hues put back (on the root: the
  # node of the map is `phx-update="ignore"`, where a patch would not change it)
  @dim "dark:[&_.leaflet-tile-pane]:[filter:invert(1)_hue-rotate(180deg)_brightness(.92)_contrast(.88)_saturate(.65)]"

  # Classes the hook puts on what it draws: written here so Tailwind sees them.
  @config %{
    "vehicle" =>
      "flex size-10 cursor-pointer items-center justify-center rounded-[11px] border-[3px] border-panel bg-accent text-(--lu-on-accent) data-[selected]:shadow-md data-[selected]:scale-110 transition-transform motion-reduce:transition-none",
    "stop" =>
      "block size-4 cursor-pointer rounded-full border-[3px] border-accent bg-panel data-[selected]:shadow-md data-[selected]:scale-125 transition-transform motion-reduce:transition-none",
    "place" =>
      "flex size-8 cursor-pointer items-center justify-center rounded-full border border-line bg-panel text-ink shadow-xs data-[selected]:shadow-md data-[selected]:scale-110 transition-transform motion-reduce:transition-none",
    "label" =>
      "absolute left-full top-1/2 ml-2 -translate-y-1/2 whitespace-nowrap text-[11px] tracking-[2px] uppercase text-muted",
    "wrap" => "border-0 bg-transparent",
    "depot" =>
      "relative flex size-10 cursor-pointer items-center justify-center rounded-[11px] border-[3px] border-panel bg-inverse text-on-inverse data-[selected]:shadow-md data-[selected]:scale-110 transition-transform motion-reduce:transition-none",
    "depot_label" =>
      "absolute left-1/2 top-full mt-1.5 -translate-x-1/2 whitespace-nowrap rounded-xs bg-panel/85 px-1.5 py-0.5 text-[11px] leading-none font-semibold text-ink",
    # a vehicle drawn from above: the hook turns the inner element
    "drawn" =>
      "relative flex size-10 cursor-pointer items-center justify-center before:absolute before:-inset-1 before:rounded-full before:bg-accent/15 before:opacity-0 before:shadow-[inset_0_0_0_1.5px_var(--lu-accent-500)] before:transition-opacity before:duration-150 motion-reduce:before:transition-none data-[selected]:before:opacity-100",
    "turn" =>
      "relative block flex-none [filter:drop-shadow(0_1px_2px_rgb(0_0_0/.35))] dark:[filter:drop-shadow(0_0_1.5px_rgb(255_255_255/.35))]",
    # the drop: a square with three round corners, turned so the fourth is the tip
    "pin" =>
      "relative flex h-[39px] w-8 origin-bottom cursor-pointer justify-center pt-2 [&>svg]:relative [&>svg]:size-4 [filter:drop-shadow(0_2px_3px_rgb(0_0_0/.3))] before:absolute before:inset-x-0 before:top-0 before:size-8 before:-rotate-45 before:rounded-[50%_50%_50%_0] before:border-[2.5px] before:border-white before:bg-(--t) before:content-[''] data-[selected]:scale-115 transition-transform motion-reduce:transition-none",
    "pin_tone" => %{
      "accent" => "text-(--lu-on-accent) [--t:var(--lu-accent-500)]",
      "pos" => "text-panel [--t:var(--lu-pos)]",
      "neg" => "text-panel [--t:var(--lu-neg)]",
      "warn" => "text-panel [--t:var(--lu-warn)]",
      "info" => "text-panel [--t:var(--lu-info)]",
      "neutral" => "text-panel [--t:var(--lu-ink)]",
      "chart-1" => "text-panel [--t:var(--lu-chart-1)]",
      "chart-2" => "text-panel [--t:var(--lu-chart-2)]",
      "chart-3" => "text-panel [--t:var(--lu-chart-3)]",
      "chart-4" => "text-panel [--t:var(--lu-chart-4)]",
      "chart-5" => "text-panel [--t:var(--lu-chart-5)]"
    },
    "area" => %{
      "solid" => %{
        "accent" => "stroke-accent fill-accent/12",
        "pos" => "stroke-pos fill-pos/12",
        "neg" => "stroke-neg fill-neg/12",
        "warn" => "stroke-warn fill-warn/12",
        "info" => "stroke-info fill-info/12",
        "neutral" => "stroke-ink fill-ink/12",
        "chart-1" => "stroke-chart-1 fill-chart-1/12",
        "chart-2" => "stroke-chart-2 fill-chart-2/12",
        "chart-3" => "stroke-chart-3 fill-chart-3/12",
        "chart-4" => "stroke-chart-4 fill-chart-4/12",
        "chart-5" => "stroke-chart-5 fill-chart-5/12"
      },
      "dashed" => %{
        "accent" => "stroke-accent fill-none",
        "pos" => "stroke-pos fill-none",
        "neg" => "stroke-neg fill-none",
        "warn" => "stroke-warn fill-none",
        "info" => "stroke-info fill-none",
        "neutral" => "stroke-ink fill-none",
        "chart-1" => "stroke-chart-1 fill-none",
        "chart-2" => "stroke-chart-2 fill-none",
        "chart-3" => "stroke-chart-3 fill-none",
        "chart-4" => "stroke-chart-4 fill-none",
        "chart-5" => "stroke-chart-5 fill-none"
      }
    },
    "number" =>
      "relative flex size-6 cursor-pointer items-center justify-center rounded-[8px] border-2 border-(--t) text-[11.5px] leading-none font-semibold tabular-nums before:absolute before:-inset-2 before:content-[''] data-[selected]:scale-115 transition-transform motion-reduce:transition-none",
    "number_state" => %{
      "done" => "bg-(--t) text-(--lu-on-accent)",
      "current" =>
        "bg-inverse text-on-inverse border-inverse! shadow-[0_0_0_6px_color-mix(in_oklab,var(--t)_22%,transparent)]",
      "pending" => "bg-panel text-ink"
    },
    "number_tone" => %{
      "accent" => "[--t:var(--lu-accent-500)]",
      "pos" => "[--t:var(--lu-pos)]",
      "neg" => "[--t:var(--lu-neg)]",
      "warn" => "[--t:var(--lu-warn)]",
      "info" => "[--t:var(--lu-info)]",
      "neutral" => "[--t:var(--lu-ink)]",
      "chart-1" => "[--t:var(--lu-chart-1)]",
      "chart-2" => "[--t:var(--lu-chart-2)]",
      "chart-3" => "[--t:var(--lu-chart-3)]",
      "chart-4" => "[--t:var(--lu-chart-4)]",
      "chart-5" => "[--t:var(--lu-chart-5)]"
    },
    "solid" => %{
      "accent" => "stroke-accent",
      "pos" => "stroke-pos",
      "neg" => "stroke-neg",
      "warn" => "stroke-warn",
      "info" => "stroke-info",
      "neutral" => "stroke-ink",
      "chart-1" => "stroke-chart-1",
      "chart-2" => "stroke-chart-2",
      "chart-3" => "stroke-chart-3",
      "chart-4" => "stroke-chart-4",
      "chart-5" => "stroke-chart-5"
    },
    "dashed" => %{
      "accent" => "stroke-accent/55",
      "pos" => "stroke-pos/55",
      "neg" => "stroke-neg/55",
      "warn" => "stroke-warn/55",
      "info" => "stroke-info/55",
      "neutral" => "stroke-ink/55",
      "chart-1" => "stroke-chart-1/55",
      "chart-2" => "stroke-chart-2/55",
      "chart-3" => "stroke-chart-3/55",
      "chart-4" => "stroke-chart-4/55",
      "chart-5" => "stroke-chart-5/55"
    },
    # what is ahead of the vehicle on a `travelled` route
    "ahead" => %{
      "accent" => "stroke-accent/30",
      "pos" => "stroke-pos/30",
      "neg" => "stroke-neg/30",
      "warn" => "stroke-warn/30",
      "info" => "stroke-info/30",
      "neutral" => "stroke-ink/30",
      "chart-1" => "stroke-chart-1/30",
      "chart-2" => "stroke-chart-2/30",
      "chart-3" => "stroke-chart-3/30",
      "chart-4" => "stroke-chart-4/30",
      "chart-5" => "stroke-chart-5/30"
    }
  }

  attr :id, :string, required: true

  attr :center, :any,
    default: nil,
    doc: "`{lat, lng}`. Without it (or without `zoom`) the map fits routes and markers."

  attr :zoom, :integer, default: nil
  attr :routes, :list, default: [], doc: "See \"Routes\": `points`, `polyline` or `geojson`."

  attr :markers, :list,
    default: [],
    doc:
      "`%{id, at: {lat, lng}, kind: \"vehicle\" | \"stop\" | \"place\" | \"depot\" | \"pin\", label, icon}`; a vehicle also takes " <>
        "`vehicle, tone, route, progress, heading`, a stop `number, state, tone` and `kind: \"pin\"` a `tone`."

  attr :areas, :list,
    default: [],
    doc:
      "Circles: `%{id, at: {lat, lng}, radius, tone, style: \"solid\" | \"dashed\"}`, `radius` in metres. See \"Places\"."

  attr :selected, :string, default: nil, doc: "The `id` of the selected marker."
  attr :height, :integer, default: 560, doc: "In pixels."

  attr :on_select, :string,
    default: nil,
    doc: "Event sent with `%{\"id\" => id}` when a marker is clicked."

  attr :on_close, :string,
    default: nil,
    doc: "Puts a close button on the card (and Escape) that sends this event."

  attr :target, :any, default: nil, doc: "`phx-target` of `on_select` and `on_close`."

  attr :focus_zoom, :integer,
    default: nil,
    doc: "The map flies to the marker that becomes `selected`, at this zoom or closer."

  attr :scroll_zoom, :boolean,
    default: true,
    doc: "`false` leaves the mouse wheel to the page."

  attr :basemap, :string,
    default: "gray",
    values: ~w(gray streets),
    doc: "`\"streets\"` is the OpenStreetMap street map, dimmed in the dark theme."

  attr :tiles, :map,
    default: nil,
    doc:
      "`%{light, dark, attribution, subdomains, max_zoom}`; what is missing comes from `basemap`."

  attr :label, :string, default: nil, doc: "The accessible name of the map (default: \"Map\")."
  attr :popover_label, :string, default: nil, doc: "The accessible name of the card."
  attr :close_label, :string, default: nil
  attr :zoom_in_label, :string, default: nil
  attr :zoom_out_label, :string, default: nil
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :overlay, doc: "A header over the top of the map, to the right of the zoom buttons."
  slot :popover, doc: "The card anchored to the selected marker."
  slot :list, doc: "The list over the bottom of the map; the only content without JavaScript."

  def map_tracker(assigns) do
    assigns =
      I18n.texts(assigns,
        label: "map_tracker.label",
        popover_label: "map_tracker.popover",
        close_label: "common.close",
        zoom_in_label: "map_tracker.zoom_in",
        zoom_out_label: "map_tracker.zoom_out"
      )

    routes = Enum.map(assigns.routes, &normalize_route/1)
    route_ids = Map.new(routes, &{&1["id"], &1["points"]})
    markers = Enum.map(assigns.markers, &normalize_marker(&1, route_ids, assigns.locale))

    tiles = tiles(assigns.tiles, @basemaps[assigns.basemap])

    assigns =
      assigns
      |> assign(:areas_json, areas_json(assigns.areas))
      |> assign(
        :dim,
        if(tiles["dark"] == @street_tiles and assigns.basemap == "streets", do: @dim)
      )
      |> assign(:markers_json, Jason.encode!(markers))
      |> assign(:routes_json, Jason.encode!(routes))
      |> assign(:tiles_json, Jason.encode!(tiles))
      |> assign(
        :config_json,
        Jason.encode!(Map.put(@config, "attribution_position", position(assigns.list)))
      )
      |> assign(:center_json, assigns.center && Jason.encode!(point!(assigns.center)))
      |> assign(:icons, icon_names(markers))
      |> assign(:vehicles, vehicle_names(markers))
      |> assign(:style, "height:#{assigns.height}px")

    ~H"""
    <div
      id={@id}
      data-part="map-tracker"
      role="region"
      aria-label={@label}
      phx-hook="LedgerUI.MapTracker"
      data-lu-markers={@markers_json}
      data-lu-routes={@routes_json}
      data-lu-areas={@areas_json}
      data-lu-tiles={@tiles_json}
      data-lu-config={@config_json}
      data-lu-center={@center_json}
      data-lu-zoom={@zoom}
      data-lu-selected={@selected}
      data-lu-focus-zoom={@focus_zoom}
      data-lu-scroll-zoom={if(!@scroll_zoom, do: "false")}
      data-lu-on-select={@on_select}
      data-lu-target={@target}
      style={@style}
      class={["relative isolate overflow-hidden rounded-[14px] bg-sunken", @dim, @class]}
      {@rest}
    >
      <div
        id={@id <> "-map"}
        data-part="map-tracker-map"
        phx-update="ignore"
        class="absolute inset-0 isolate bg-sunken! font-sans [&_.leaflet-control-attribution]:bg-panel/80! [&_.leaflet-control-attribution]:text-muted! [&_.leaflet-control-attribution_a]:text-accent-content!"
      >
      </div>
      <template :for={name <- @icons} data-icon={name}><.icon name={name} size="lg" /></template>
      <template :for={{type, tone} <- @vehicles} data-vehicle={type <> ":" <> tone}><.vehicle
        type={type}
        view="top"
        tone={tone}
        width={20}
      /></template>
      <div
        :if={@overlay != []}
        data-part="map-tracker-overlay"
        class="pointer-events-none absolute top-3.5 right-3.5 left-[60px] z-10 [&>*]:pointer-events-auto"
      >
        {render_slot(@overlay)}
      </div>
      <div
        data-part="map-tracker-zoom"
        hidden
        class="absolute top-3.5 left-3.5 z-10 flex flex-col gap-1.5"
      >
        <.button icon="plus" size="sm" aria-label={@zoom_in_label} data-lu-zoom="in" />
        <.button icon="minus" size="sm" aria-label={@zoom_out_label} data-lu-zoom="out" />
      </div>
      <div
        :if={@popover != []}
        data-part="map-tracker-popover"
        role="dialog"
        aria-label={@popover_label}
        hidden
        class={
          cx([
            "absolute top-0 left-0 z-20 w-[220px] max-w-[90%] rounded-lg border border-line bg-panel p-3.5 text-sm text-ink shadow-popover",
            @on_close && "pr-10"
          ])
        }
      >
        <button
          :if={@on_close}
          type="button"
          data-part="map-tracker-close"
          aria-label={@close_label}
          phx-click={@on_close}
          phx-target={@target}
          class="absolute top-2 right-2 inline-flex size-7 cursor-pointer items-center justify-center rounded-sm border-0 bg-transparent p-0 text-muted outline-none transition-colors duration-150 hover:bg-hover hover:text-ink focus-visible:shadow-focus-control motion-reduce:transition-none"
        >
          <.icon name="x" size="sm" />
        </button>
        {render_slot(@popover)}
      </div>
      <div
        :if={@list != []}
        data-part="map-tracker-list"
        class="absolute right-3 bottom-3 left-3 z-10"
      >
        {render_slot(@list)}
      </div>
    </div>
    """
  end

  @place_tile %{
    "accent" => "bg-accent-soft text-accent-content",
    "pos" => "bg-pos-soft text-pos",
    "neg" => "bg-neg-soft text-neg",
    "warn" => "bg-warn-soft text-warn",
    "info" => "bg-info-soft text-info",
    "neutral" => "bg-sunken text-ink",
    "chart-1" => "bg-chart-1/15 text-chart-1",
    "chart-2" => "bg-chart-2/15 text-chart-2",
    "chart-3" => "bg-chart-3/15 text-chart-3",
    "chart-4" => "bg-chart-4/15 text-chart-4",
    "chart-5" => "bg-chart-5/15 text-chart-5"
  }

  attr :id, :string, default: nil

  attr :items, :list,
    required: true,
    doc:
      "`%{id, title, description, icon, tone, status, status_color}`: `id` is the one of the marker, `tone` the tones of a " <>
        "pin and `status_color` a `color` of `<.badge>`."

  attr :selected, :string, default: nil, doc: "The `id` of the selected place."

  attr :on_select, :string,
    default: nil,
    doc: "Event sent with `%{\"id\" => id}`, the same as the `on_select` of the map."

  attr :target, :any, default: nil, doc: "`phx-target` of `on_select`."
  attr :class, :any, default: nil
  attr :rest, :global

  @doc """
  The list of places beside a `map_tracker/1`: each one is a button that selects its marker. Give both the same
  `selected` and `on_select`, and the map a `focus_zoom` so it flies to the place. See "Places".
  """
  def map_places(assigns) do
    assigns = assign(assigns, :places, Enum.map(assigns.items, &place/1))

    ~H"""
    <ul
      id={@id}
      data-part="map-places"
      class={["m-0 flex list-none flex-col gap-2 p-0", @class]}
      {@rest}
    >
      <li :for={place <- @places} class="min-w-0">
        <button
          type="button"
          data-part="map-place"
          aria-pressed={to_string(@selected == place.id)}
          phx-click={@on_select}
          phx-value-id={place.id}
          phx-target={@target}
          class={
            cx([
              "flex w-full cursor-pointer items-start gap-3 rounded-lg border bg-panel p-3 text-left font-sans text-ink outline-none transition-[border-color,box-shadow] duration-150 motion-reduce:transition-none focus-visible:shadow-focus-control",
              if(@selected == place.id,
                do: "border-accent shadow-[0_0_0_1px_var(--lu-accent-500)]",
                else: "border-line hover:border-line-strong"
              )
            ])
          }
        >
          <span class={[
            "flex size-9 flex-none items-center justify-center rounded-[10px]",
            place.tile
          ]}><.icon name={place.icon} size="base" /></span>
          <span class="flex min-w-0 flex-1 flex-col items-start gap-0.5">
            <span class="max-w-full truncate text-sm font-semibold">{place.title}</span>
            <span :if={place.description} class="text-[13px] leading-[18px] text-muted">{place.description}</span>
            <.badge :if={place.status} canvas dot color={place.status_color} class="mt-1">
              {place.status}
            </.badge>
          </span>
        </button>
      </li>
    </ul>
    """
  end

  defp place(item) do
    tone = to_string(get(item, :tone) || "accent")
    one_of!(tone, @tones, "place tone")

    %{
      id: id!(item, "place"),
      title: get(item, :title),
      description: get(item, :description),
      icon: get(item, :icon) || "pin",
      tile: @place_tile[tone],
      status: get(item, :status),
      status_color: get(item, :status_color) || "neutral"
    }
  end

  @legend_tone %{
    "accent" => "text-accent",
    "pos" => "text-pos",
    "neg" => "text-neg",
    "warn" => "text-warn",
    "info" => "text-info",
    "neutral" => "text-ink",
    "chart-1" => "text-chart-1",
    "chart-2" => "text-chart-2",
    "chart-3" => "text-chart-3",
    "chart-4" => "text-chart-4",
    "chart-5" => "text-chart-5"
  }
  @legend_shape %{
    "dot" => "size-2 rounded-full bg-current",
    "area" => "size-2.5 rounded-full border-[1.5px] border-current bg-current/15",
    "dashed" => "size-2.5 rounded-full border-[1.5px] border-dashed border-current"
  }

  attr :items, :list,
    required: true,
    doc:
      "`%{label, tone, shape}`: `tone` is one of a pin and `shape` `\"dot\"` (the default), `\"area\"` or `\"dashed\"`, the two styles of `areas`."

  attr :class, :any, default: nil
  attr :rest, :global

  @doc "The key of a `map_tracker/1`: what the colours of the pins and the areas mean."
  def map_legend(assigns) do
    assigns = assign(assigns, :entries, Enum.map(assigns.items, &legend_entry/1))

    ~H"""
    <ul
      data-part="map-legend"
      class={[
        "m-0 flex list-none flex-wrap gap-x-4 gap-y-1.5 p-0 text-[13px] leading-[18px] text-muted",
        @class
      ]}
      {@rest}
    >
      <li :for={entry <- @entries} class="inline-flex items-center gap-2">
        <span aria-hidden="true" class={["flex-none", entry.shape, entry.tone]}></span>{entry.label}
      </li>
    </ul>
    """
  end

  defp legend_entry(item) do
    tone = to_string(get(item, :tone) || "accent")
    shape = to_string(get(item, :shape) || "dot")
    one_of!(tone, @tones, "legend tone")
    one_of!(shape, Map.keys(@legend_shape), "legend shape")
    %{label: get(item, :label), tone: @legend_tone[tone], shape: @legend_shape[shape]}
  end

  @doc """
  Shows everything on the map `id` again: all its routes, markers and areas.

      <.button phx-click={fit_map("stores")}>Ver todas</.button>
      <.button phx-click={fit_map(JS.push("close_place"), "stores")}>Ver todas</.button>
  """
  def fit_map(js \\ %JS{}, id) when is_binary(id),
    do: JS.dispatch(js, "lu:map-fit", to: "#" <> id, bubbles: false)

  defp position([]), do: "bottomright"
  defp position(_list), do: "topright"

  defp tiles(nil, base), do: base

  defp tiles(%{} = given, base) do
    Enum.reduce(given, base, fn {k, v}, acc ->
      key = to_string(k)
      if key in Map.keys(@default_tiles) and v != nil, do: Map.put(acc, key, v), else: acc
    end)
  end

  # ── areas ──

  defp areas_json([]), do: nil
  defp areas_json(areas), do: areas |> Enum.map(&normalize_area/1) |> Jason.encode!()

  defp normalize_area(area) do
    radius = get(area, :radius)
    tone = to_string(get(area, :tone) || "accent")
    style = to_string(get(area, :style) || "solid")
    one_of!(tone, @tones, "area tone")
    one_of!(style, ~w(solid dashed), "area style")

    (is_number(radius) and radius > 0) or
      raise ArgumentError,
            "map_tracker: area #{inspect(get(area, :id))} needs a `radius` in metres, got #{inspect(radius)}"

    %{
      "id" => id!(area, "area"),
      "at" => area |> get(:at) |> point!(),
      "radius" => radius,
      "tone" => tone,
      "style" => style
    }
  end

  # ── markers ──

  defp normalize_marker(marker, route_ids, locale) do
    # `vehicle:` is the vehicle itself: it needs no `kind`
    kind = to_string(get(marker, :kind) || if(get(marker, :vehicle), do: "vehicle", else: "stop"))
    one_of!(kind, @kinds, "marker kind")

    %{
      "id" => id!(marker, "marker"),
      "at" => marker |> get(:at) |> marker_point!(marker, kind, route_ids),
      "kind" => kind,
      "label" => get(marker, :label),
      "icon" => get(marker, :icon) || default_icon(kind)
    }
    |> put_vehicle(marker, kind)
    |> put_number(marker, kind, locale)
    |> put_pin(marker, kind)
  end

  # a vehicle on a route may come without `at`: its place is the `progress`
  defp marker_point!(nil, marker, kind, route_ids) do
    route = get(marker, :route)

    # a route without a single point has no place to give `progress`
    if kind == "vehicle" && get(marker, :vehicle) && is_number(get(marker, :progress)) &&
         route != nil && List.flatten(Map.get(route_ids, to_string(route), [])) != [] do
      nil
    else
      raise ArgumentError,
            "map_tracker: marker #{inspect(get(marker, :id))} needs `at: {lat, lng}`, or `vehicle` with the `route` " <>
              "(the id of one of the routes, with points) and the `progress`"
    end
  end

  defp marker_point!(at, _marker, _kind, _route_ids), do: point!(at)

  defp put_vehicle(out, marker, "vehicle") do
    case get(marker, :vehicle) do
      nil ->
        out

      type ->
        type = to_string(type)
        tone = to_string(get(marker, :tone) || "accent")
        one_of!(type, @vehicle_types, "vehicle")
        one_of!(tone, @vehicle_tones, "vehicle tone")

        out
        |> Map.merge(%{"vehicle" => type, "tone" => tone, "icon" => nil})
        |> put_some("route", marker |> get(:route) |> to_id())
        |> put_some("progress", marker |> get(:progress) |> number!("progress"))
        |> put_some("heading", marker |> get(:heading) |> number!("heading"))
    end
  end

  defp put_vehicle(out, _marker, _kind), do: out

  defp put_number(out, marker, "stop", locale) do
    case get(marker, :number) do
      nil ->
        out

      number ->
        state = to_string(get(marker, :state) || "pending")
        tone = to_string(get(marker, :tone) || "accent")
        one_of!(state, @states, "stop state")
        one_of!(tone, @tones, "stop tone")

        name =
          [to_string(number), out["label"], I18n.t(@state_texts[state], locale)]
          |> Enum.reject(&(&1 in [nil, ""]))
          |> Enum.join(", ")

        Map.merge(out, %{
          "number" => to_string(number),
          "state" => state,
          "tone" => tone,
          "name" => name
        })
    end
  end

  defp put_number(out, _marker, _kind, _locale), do: out

  defp put_pin(out, marker, "pin") do
    tone = to_string(get(marker, :tone) || "accent")
    one_of!(tone, @tones, "pin tone")
    Map.put(out, "tone", tone)
  end

  defp put_pin(out, _marker, _kind), do: out

  defp put_some(map, _key, nil), do: map
  defp put_some(map, key, value), do: Map.put(map, key, value)

  defp to_id(nil), do: nil
  defp to_id(id), do: to_string(id)

  defp number!(nil, _what), do: nil
  defp number!(value, _what) when is_number(value), do: value

  defp number!(value, what),
    do: raise(ArgumentError, "map_tracker: #{what} must be a number, got #{inspect(value)}")

  defp one_of!(value, allowed, what) do
    value in allowed or
      raise ArgumentError,
            "map_tracker: #{what} must be one of #{inspect(allowed)}, got #{inspect(value)}"
  end

  defp default_icon("vehicle"), do: "truck"
  defp default_icon(kind) when kind in ~w(place pin), do: "pin"
  defp default_icon("depot"), do: "building"
  defp default_icon(_), do: nil

  defp icon_names(markers) do
    markers |> Enum.map(& &1["icon"]) |> Enum.reject(&is_nil/1) |> Enum.uniq()
  end

  defp vehicle_names(markers) do
    for(%{"vehicle" => type, "tone" => tone} <- markers, do: {type, tone}) |> Enum.uniq()
  end

  # ── routes ──

  defp normalize_route(route) do
    style = to_string(get(route, :style) || "solid")
    tone = to_string(get(route, :tone) || "accent")

    style in ~w(solid dashed) or
      raise ArgumentError,
            "map_tracker: route style must be \"solid\" or \"dashed\", got #{inspect(style)}"

    one_of!(tone, @tones, "route tone")

    %{
      "id" => id!(route, "route"),
      "points" => route_points!(route),
      "style" => style,
      "tone" => tone,
      "label" => get(route, :label),
      "eta" => get(route, :eta),
      "distance" => get(route, :distance)
    }
    |> put_some("travelled", if(get(route, :travelled), do: true))
  end

  defp route_points!(route) do
    given = Enum.filter([:points, :polyline, :geojson], &(get(route, &1) != nil))

    case given do
      [:points] ->
        route |> get(:points) |> Enum.map(&point!/1)

      [:polyline] ->
        precision = get(route, :precision) || 5

        route
        |> get(:polyline)
        |> decode_polyline(precision)
        |> Enum.map(fn {lat, lng} -> [lat, lng] end)

      [:geojson] ->
        geojson_points!(get(route, :geojson))

      [] ->
        raise ArgumentError,
              "map_tracker: route #{inspect(get(route, :id))} needs one of :points, :polyline or :geojson"

      many ->
        raise ArgumentError,
              "map_tracker: route #{inspect(get(route, :id))} has #{inspect(many)}; give exactly one of :points, :polyline or :geojson"
    end
  end

  defp geojson_points!(geo) do
    case {get(geo, :type), get(geo, :coordinates)} do
      {"LineString", coords} when is_list(coords) ->
        Enum.map(coords, &lnglat!/1)

      {"MultiLineString", lines} when is_list(lines) ->
        Enum.map(lines, fn coords -> Enum.map(coords, &lnglat!/1) end)

      other ->
        raise ArgumentError,
              "map_tracker: geojson must be a LineString or a MultiLineString, got #{inspect(other)}"
    end
  end

  # GeoJSON is [lng, lat(, altitude)]
  defp lnglat!([lng, lat | _]) when is_number(lng) and is_number(lat), do: [lat, lng]

  defp lnglat!(other),
    do: raise(ArgumentError, "map_tracker: invalid GeoJSON position #{inspect(other)}")

  @doc """
  Decodes a Google Encoded Polyline into `[{lat, lng}]`.

  `precision` is `5` (Google, GraphHopper, OSRM default) or `6` (Mapbox `polyline6`, Valhalla, OSRM
  `geometries=polyline6`).

      iex> LedgerUI.Components.MapTracker.decode_polyline("_p~iF~ps|U_ulLnnqC_mqNvxq`@")
      [{38.5, -120.2}, {40.7, -120.95}, {43.252, -126.453}]
  """
  @spec decode_polyline(String.t(), 5 | 6) :: [{float(), float()}]
  def decode_polyline(encoded, precision \\ 5)

  def decode_polyline(encoded, precision)
      when is_binary(encoded) and precision in [5, 6] do
    factor = if precision == 5, do: 100_000, else: 1_000_000
    do_decode(encoded, 0, 0, factor, [])
  end

  def decode_polyline(encoded, precision) do
    raise ArgumentError,
          "decode_polyline/2 takes a string and a precision of 5 or 6, got #{inspect({encoded, precision})}"
  end

  defp do_decode(<<>>, _lat, _lng, _factor, acc), do: Enum.reverse(acc)

  defp do_decode(rest, lat, lng, factor, acc) do
    {dlat, rest} = next_value(rest)
    {dlng, rest} = next_value(rest)
    lat = lat + dlat
    lng = lng + dlng
    do_decode(rest, lat, lng, factor, [{lat / factor, lng / factor} | acc])
  end

  defp next_value(bin), do: next_chunk(bin, 0, 0)

  defp next_chunk(<<>>, _shift, _result),
    do: raise(ArgumentError, "decode_polyline: the polyline ends in the middle of a value")

  defp next_chunk(<<char, rest::binary>>, shift, result) when char >= 63 and char <= 126 do
    b = char - 63
    result = Bitwise.bor(result, Bitwise.bsl(Bitwise.band(b, 0x1F), shift))

    if b >= 0x20 do
      next_chunk(rest, shift + 5, result)
    else
      value =
        if Bitwise.band(result, 1) == 1,
          do: Bitwise.bnot(Bitwise.bsr(result, 1)),
          else: Bitwise.bsr(result, 1)

      {value, rest}
    end
  end

  defp next_chunk(<<char, _::binary>>, _shift, _result),
    do: raise(ArgumentError, "decode_polyline: invalid character #{inspect(<<char>>)}")

  # ── helpers ──

  defp get(%{} = map, key), do: Map.get(map, key) || Map.get(map, Atom.to_string(key))
  defp get(_other, _key), do: nil

  defp id!(map, what) do
    case get(map, :id) do
      nil -> raise ArgumentError, "map_tracker: every #{what} needs an :id"
      id -> to_string(id)
    end
  end

  defp point!({lat, lng}) when is_number(lat) and is_number(lng), do: [lat, lng]
  defp point!([lat, lng]) when is_number(lat) and is_number(lng), do: [lat, lng]

  defp point!(%{} = map) do
    lat = get(map, :lat)
    lng = get(map, :lng)
    if is_number(lat) and is_number(lng), do: [lat, lng], else: bad_point!(map)
  end

  defp point!(other), do: bad_point!(other)

  defp bad_point!(other),
    do: raise(ArgumentError, "map_tracker: expected {lat, lng}, got #{inspect(other)}")
end
