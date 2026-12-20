defmodule LedgerUI.Components.MapTracker do
  @moduledoc """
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
  `distance`, which are only carried in the data (`data-lu-routes`) for your own use.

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
  """
  use LedgerUI.Component
  import LedgerUI.Components.Button, only: [button: 1]

  alias LedgerUI.I18n

  @kinds ~w(vehicle stop place)
  @tones ~w(accent pos neg warn info neutral)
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
    "solid" => %{
      "accent" => "stroke-accent",
      "pos" => "stroke-pos",
      "neg" => "stroke-neg",
      "warn" => "stroke-warn",
      "info" => "stroke-info",
      "neutral" => "stroke-ink"
    },
    "dashed" => %{
      "accent" => "stroke-accent/55",
      "pos" => "stroke-pos/55",
      "neg" => "stroke-neg/55",
      "warn" => "stroke-warn/55",
      "info" => "stroke-info/55",
      "neutral" => "stroke-ink/55"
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
    doc: "`%{id, at: {lat, lng}, kind: \"vehicle\" | \"stop\" | \"place\", label, icon}`."

  attr :selected, :string, default: nil, doc: "The `id` of the selected marker."
  attr :height, :integer, default: 560, doc: "In pixels."

  attr :on_select, :string,
    default: nil,
    doc: "Event sent with `%{\"id\" => id}` when a marker is clicked."

  attr :target, :any, default: nil, doc: "`phx-target` of `on_select`."

  attr :tiles, :map,
    default: nil,
    doc: "`%{light, dark, attribution, subdomains, max_zoom}`; the default is Esri."

  attr :label, :string, default: nil, doc: "The accessible name of the map (default: \"Map\")."
  attr :popover_label, :string, default: nil, doc: "The accessible name of the card."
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
        zoom_in_label: "map_tracker.zoom_in",
        zoom_out_label: "map_tracker.zoom_out"
      )

    markers = Enum.map(assigns.markers, &normalize_marker/1)
    routes = Enum.map(assigns.routes, &normalize_route/1)

    assigns =
      assigns
      |> assign(:markers_json, Jason.encode!(markers))
      |> assign(:routes_json, Jason.encode!(routes))
      |> assign(:tiles_json, Jason.encode!(tiles(assigns.tiles)))
      |> assign(
        :config_json,
        Jason.encode!(Map.put(@config, "attribution_position", position(assigns.list)))
      )
      |> assign(:center_json, assigns.center && Jason.encode!(point!(assigns.center)))
      |> assign(:icons, icon_names(markers))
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
      data-lu-tiles={@tiles_json}
      data-lu-config={@config_json}
      data-lu-center={@center_json}
      data-lu-zoom={@zoom}
      data-lu-selected={@selected}
      data-lu-on-select={@on_select}
      data-lu-target={@target}
      style={@style}
      class={["relative isolate overflow-hidden rounded-[14px] bg-sunken", @class]}
      {@rest}
    >
      <div
        id={@id <> "-map"}
        data-part="map-tracker-map"
        phx-update="ignore"
        class="absolute inset-0 isolate bg-sunken! font-sans [&_.leaflet-control-attribution]:bg-panel/80 [&_.leaflet-control-attribution]:text-muted [&_.leaflet-control-attribution_a]:text-accent-ink"
      >
      </div>
      <template :for={name <- @icons} data-icon={name}><.icon name={name} size="lg" /></template>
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
        class="absolute top-0 left-0 z-20 w-[220px] max-w-[90%] rounded-lg border border-line bg-panel p-3.5 text-sm text-ink shadow-popover"
      >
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

  defp position([]), do: "bottomright"
  defp position(_list), do: "topright"

  defp tiles(nil), do: @default_tiles

  defp tiles(%{} = given) do
    Enum.reduce(given, @default_tiles, fn {k, v}, acc ->
      key = to_string(k)
      if key in Map.keys(@default_tiles) and v != nil, do: Map.put(acc, key, v), else: acc
    end)
  end

  # ── markers ──

  defp normalize_marker(marker) do
    kind = to_string(get(marker, :kind) || "stop")

    kind in @kinds or
      raise ArgumentError,
            "map_tracker: marker kind must be one of #{inspect(@kinds)}, got #{inspect(kind)}"

    %{
      "id" => id!(marker, "marker"),
      "at" => marker |> get(:at) |> point!(),
      "kind" => kind,
      "label" => get(marker, :label),
      "icon" => get(marker, :icon) || default_icon(kind)
    }
  end

  defp default_icon("vehicle"), do: "truck"
  defp default_icon("place"), do: "pin"
  defp default_icon(_), do: nil

  defp icon_names(markers) do
    markers |> Enum.map(& &1["icon"]) |> Enum.reject(&is_nil/1) |> Enum.uniq()
  end

  # ── routes ──

  defp normalize_route(route) do
    style = to_string(get(route, :style) || "solid")
    tone = to_string(get(route, :tone) || "accent")

    style in ~w(solid dashed) or
      raise ArgumentError,
            "map_tracker: route style must be \"solid\" or \"dashed\", got #{inspect(style)}"

    tone in @tones or
      raise ArgumentError,
            "map_tracker: route tone must be one of #{inspect(@tones)}, got #{inspect(tone)}"

    %{
      "id" => id!(route, "route"),
      "points" => route_points!(route),
      "style" => style,
      "tone" => tone,
      "label" => get(route, :label),
      "eta" => get(route, :eta),
      "distance" => get(route, :distance)
    }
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
