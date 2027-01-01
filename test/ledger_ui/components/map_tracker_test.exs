defmodule LedgerUI.Components.MapTrackerTest do
  use ExUnit.Case, async: true
  doctest LedgerUI.Components.MapTracker
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.MapTracker

  alias LedgerUI.Components.MapTracker

  defp html(fun), do: fun.(%{}) |> rendered_to_string()

  defp data(html, name) do
    [_, raw] = Regex.run(~r/data-lu-#{name}="([^"]*)"/, html)
    raw |> unescape() |> Jason.decode!()
  end

  defp unescape(s),
    do:
      s
      |> String.replace("&quot;", "\"")
      |> String.replace("&amp;", "&")
      |> String.replace("&lt;", "<")
      |> String.replace("&gt;", ">")

  test "defaults: hook, region, height, container and the data attributes" do
    html = html(fn assigns -> ~H|<.map_tracker id="m" />| end)

    assert html =~ ~s(id="m")
    assert html =~ ~s(phx-hook="LedgerUI.MapTracker")
    assert html =~ ~s(role="region")
    assert html =~ ~s(aria-label="Map")
    assert html =~ "height:560px"
    assert html =~ "rounded-[14px]"
    assert html =~ "overflow-hidden"
    assert html =~ "bg-sunken"
    assert data(html, "markers") == []
    assert data(html, "routes") == []
    refute html =~ "data-lu-center"
    refute html =~ "data-lu-selected"
    refute html =~ "data-part=\"map-tracker-popover\""
    refute html =~ "data-part=\"map-tracker-list\""
    assert %{"light" => light, "dark" => dark, "attribution" => attr} = data(html, "tiles")
    assert light =~ "World_Light_Gray_Base" and light =~ "{z}/{y}/{x}"
    assert dark =~ "World_Dark_Gray_Base"
    assert attr =~ "Esri"
    refute light =~ "cartocdn"
    assert data(html, "config")["attribution_position"] == "bottomright"
  end

  test "the map node is the only phx-update=ignore; overlay, popover and list sit outside it" do
    html =
      html(fn assigns ->
        ~H"""
        <.map_tracker id="m" selected="a" markers={[%{id: "a", at: {1, 2}, kind: "vehicle"}]}>
          <:overlay>HEAD</:overlay>
          <:popover>CARD</:popover>
          <:list>LIST</:list>
        </.map_tracker>
        """
      end)

    assert length(Regex.scan(~r/phx-update="ignore"/, html)) == 1
    assert html =~ ~r/id="m-map"[^>]*phx-update="ignore"|phx-update="ignore"[^>]*>\s*<\/div>/
    assert html =~ "HEAD" and html =~ "CARD" and html =~ "LIST"
    # no JS: the list is visible, the card and the zoom buttons wait for the hook
    assert html =~ ~r/data-part="map-tracker-list"[^>]*>\s*LIST/
    assert html =~ ~r/data-part="map-tracker-popover"[^>]*hidden/
    assert html =~ ~r/data-part="map-tracker-zoom"[^>]*hidden/
    assert html =~ "rounded-lg border border-line bg-panel p-3.5"
    assert html =~ "shadow-popover"
    assert data(html, "config")["attribution_position"] == "topright"
  end

  test "markers: kind, icon and selected" do
    html =
      html(fn assigns ->
        ~H"""
        <.map_tracker
          id="m"
          selected="FT-204"
          on_select="pick"
          center={{-23.5, -46.6}}
          zoom={12}
          markers={[
            %{id: "FT-204", at: {-23.5, -46.6}, kind: "vehicle", label: "FT-204"},
            %{id: "s1", at: [-23.4, -46.5]},
            %{id: "p1", at: %{lat: -23.3, lng: -46.4}, kind: "place", label: "Terminal"}
          ]}
        />
        """
      end)

    assert [v, s, p] = data(html, "markers")
    assert %{"id" => "FT-204", "at" => [-23.5, -46.6], "kind" => "vehicle", "icon" => "truck"} = v
    assert %{"kind" => "stop", "icon" => nil} = s
    assert %{"kind" => "place", "icon" => "pin", "at" => [-23.3, -46.4]} = p
    assert html =~ ~s(data-lu-selected="FT-204")
    assert html =~ ~s(data-lu-on-select="pick")
    assert html =~ ~s(data-lu-zoom="12")
    assert data(html, "center") == [-23.5, -46.6]
    # the icons go as templates, drawn by the kit's own <.icon>
    assert html =~ ~s(<template data-icon="truck">)
    assert html =~ ~s(data-icon="pin")
    assert html =~ ~s(data-icon="truck")
    cfg = data(html, "config")
    assert cfg["vehicle"] =~ "size-10 " and cfg["vehicle"] =~ "rounded-[11px]"
    assert cfg["vehicle"] =~ "border-[3px] border-panel bg-accent"
    assert cfg["stop"] =~ "rounded-full border-[3px] border-accent bg-panel"
  end

  test "an invalid kind, a marker without id and a bad point raise" do
    assert_raise ArgumentError, ~r/kind/, fn ->
      html(fn assigns ->
        ~H|<.map_tracker id="m" markers={[%{id: "a", at: {1, 2}, kind: "boat"}]} />|
      end)
    end

    assert_raise ArgumentError, ~r/:id/, fn ->
      html(fn assigns -> ~H|<.map_tracker id="m" markers={[%{at: {1, 2}}]} />| end)
    end

    assert_raise ArgumentError, ~r/lat, lng/, fn ->
      html(fn assigns -> ~H|<.map_tracker id="m" markers={[%{id: "a", at: "x"}]} />| end)
    end
  end

  describe "routes" do
    defp route_html(route) do
      html(fn assigns ->
        assigns = Map.put(assigns, :route, route)
        ~H|<.map_tracker id="m" routes={[@route]} />|
      end)
    end

    test "points, style and tone" do
      html =
        route_html(%{
          id: "r",
          points: [{1, 2}, {3, 4}],
          style: "dashed",
          tone: "pos",
          eta: "18 min"
        })

      assert [
               %{
                 "id" => "r",
                 "points" => [[1, 2], [3, 4]],
                 "style" => "dashed",
                 "tone" => "pos",
                 "eta" => "18 min"
               }
             ] =
               data(html, "routes")

      assert data(html, "config")["dashed"]["accent"] == "stroke-accent/55"
      assert data(html, "config")["solid"]["accent"] == "stroke-accent"
    end

    test "a route defaults to solid and accent" do
      assert [%{"style" => "solid", "tone" => "accent"}] =
               data(route_html(%{id: "r", points: [{1, 2}]}), "routes")
    end

    test "polyline with precision 5 (default) and 6" do
      [%{"points" => p5}] =
        data(route_html(%{id: "r", polyline: "_p~iF~ps|U_ulLnnqC_mqNvxq`@"}), "routes")

      assert p5 == [[38.5, -120.2], [40.7, -120.95], [43.252, -126.453]]

      encoded6 = encode([{38.5, -120.2}, {40.7, -120.95}], 6)

      [%{"points" => p6}] =
        data(route_html(%{id: "r", polyline: encoded6, precision: 6}), "routes")

      assert p6 == [[38.5, -120.2], [40.7, -120.95]]
    end

    test "geojson LineString swaps [lng, lat] and MultiLineString keeps the segments" do
      line = %{"type" => "LineString", "coordinates" => [[-46.6, -23.5], [-46.5, -23.4, 760]]}
      [%{"points" => pts}] = data(route_html(%{id: "r", geojson: line}), "routes")
      assert pts == [[-23.5, -46.6], [-23.4, -46.5]]

      multi = %{"type" => "MultiLineString", "coordinates" => [[[1, 2], [3, 4]], [[5, 6]]]}
      [%{"points" => segs}] = data(route_html(%{id: "r", geojson: multi}), "routes")
      assert segs == [[[2, 1], [4, 3]], [[6, 5]]]
    end

    test "exactly one geometry key" do
      assert_raise ArgumentError, ~r/needs one of/, fn -> route_html(%{id: "r"}) end

      assert_raise ArgumentError, ~r/exactly one/, fn ->
        route_html(%{id: "r", points: [{1, 2}], polyline: "_p~iF~ps|U"})
      end

      assert_raise ArgumentError, ~r/LineString/, fn ->
        route_html(%{id: "r", geojson: %{"type" => "Point", "coordinates" => [1, 2]}})
      end

      assert_raise ArgumentError, ~r/style/, fn ->
        route_html(%{id: "r", points: [], style: "dotted"})
      end
    end
  end

  describe "decode_polyline/2" do
    test "the Google reference vector" do
      assert MapTracker.decode_polyline("_p~iF~ps|U_ulLnnqC_mqNvxq`@") ==
               [{38.5, -120.2}, {40.7, -120.95}, {43.252, -126.453}]
    end

    test "precision 6 and the empty string" do
      assert MapTracker.decode_polyline(encode([{-23.550520, -46.633308}], 6), 6) == [
               {-23.55052, -46.633308}
             ]

      assert MapTracker.decode_polyline("") == []
    end

    test "round trip with both precisions" do
      pts = [{-23.5505, -46.6333}, {-23.5601, -46.6402}, {-22.9068, -43.1729}, {0.0, 0.0}]

      for p <- [5, 6] do
        assert MapTracker.decode_polyline(encode(pts, p), p) == pts
      end
    end

    test "invalid input raises" do
      assert_raise ArgumentError, fn -> MapTracker.decode_polyline("_p~iF~ps|U", 7) end
      assert_raise ArgumentError, ~r/middle/, fn -> MapTracker.decode_polyline("_p~iF") end

      assert_raise ArgumentError, ~r/invalid character/, fn ->
        MapTracker.decode_polyline("  ")
      end
    end
  end

  test "custom tiles are merged over the Esri default" do
    html =
      html(fn assigns ->
        ~H|<.map_tracker id="m" tiles={%{light: "https://t/{z}/{x}/{y}.png", max_zoom: 19}} />|
      end)

    tiles = data(html, "tiles")
    assert tiles["light"] == "https://t/{z}/{x}/{y}.png"
    assert tiles["max_zoom"] == 19
    assert tiles["dark"] =~ "World_Dark_Gray_Base"
  end

  test "height, class, labels and pt_BR" do
    html =
      html(fn assigns -> ~H|<.map_tracker id="m" height={320} class="x" locale="pt_BR" />| end)

    assert html =~ "height:320px"
    assert html =~ ~s(aria-label="Mapa")
    assert html =~ ~s(aria-label="Aproximar")
    assert html =~ ~s(aria-label="Afastar")
    assert html =~ ~r/class="[^"]*\bx\b/
  end

  test "two icon buttons zoom in and out" do
    html = html(fn assigns -> ~H|<.map_tracker id="m" />| end)
    assert html =~ ~s(data-lu-zoom="in")
    assert html =~ ~s(data-lu-zoom="out")
    assert html =~ ~s(aria-label="Zoom in")
    assert html =~ ~s(aria-label="Zoom out")
    assert html =~ ~s(data-icon="plus")
    assert html =~ ~s(data-icon="minus")
  end

  # Google's encoder, only for the tests
  defp encode(points, precision) do
    f = if precision == 5, do: 100_000, else: 1_000_000

    {out, _} =
      Enum.reduce(points, {"", {0, 0}}, fn {lat, lng}, {acc, {plat, plng}} ->
        ilat = round(lat * f)
        ilng = round(lng * f)
        {acc <> enc(ilat - plat) <> enc(ilng - plng), {ilat, ilng}}
      end)

    out
  end

  defp enc(n) do
    v = if n < 0, do: Bitwise.bnot(Bitwise.bsl(n, 1)), else: Bitwise.bsl(n, 1)
    chunks(v, "")
  end

  defp chunks(v, acc) when v >= 0x20,
    do: chunks(Bitwise.bsr(v, 5), acc <> <<Bitwise.bor(0x20, Bitwise.band(v, 0x1F)) + 63>>)

  defp chunks(v, acc), do: acc <> <<v + 63>>

  describe "vehicles, numbered stops and depot" do
    defp mt(markers, routes \\ []) do
      assigns = %{markers: markers, routes: routes}

      rendered_to_string(
        ~H|<.map_tracker id="m" markers={@markers} routes={@routes} locale="pt_BR" />|
      )
    end

    @route %{id: "r1", points: [{0, 0}, {1, 1}], tone: "chart-2", travelled: true}

    test "a vehicle carries its type, its place on the route and the drawing seen from above" do
      html =
        mt(
          [
            %{
              id: "a",
              kind: "vehicle",
              vehicle: "semi",
              route: "r1",
              progress: 0.4,
              tone: "chart-2"
            },
            %{id: "b", kind: "vehicle", vehicle: "van", at: {1, 2}, heading: 90},
            %{id: "c", kind: "vehicle", vehicle: "van", at: {3, 4}}
          ],
          [@route]
        )

      assert [a, b, c] = data(html, "markers")
      assert %{"vehicle" => "semi", "route" => "r1", "progress" => 0.4, "at" => nil} = a
      assert %{"tone" => "accent", "heading" => 90, "at" => [1, 2]} = b
      refute Map.has_key?(c, "heading")
      assert [%{"travelled" => true, "tone" => "chart-2"}] = data(html, "routes")
      # one template per type and colour, not per marker
      assert Regex.scan(~r/<template data-vehicle="([^"]+)"/, html, capture: :all_but_first) ==
               [["semi:chart-2"], ["van:accent"]]
    end

    test "the example of the docs: a vehicle on a second route, by progress" do
      html =
        mt(
          [%{id: "FT-307", kind: "vehicle", vehicle: "van", route: "r2", progress: 0.4}],
          [@route, %{id: "r2", polyline: "_p~iF~ps|U_ulLnnqC_mqNvxq`@", tone: "chart-2"}]
        )

      assert [%{"route" => "r2", "at" => nil}] = data(html, "markers")
    end

    test "`vehicle:` needs no `kind`; with another kind a marker without `at` raises" do
      route = %{id: "r1", points: [{0, 0}, {0, 1}]}
      marker = %{id: "a", vehicle: "van", route: "r1", progress: 0.5}

      assert [%{"kind" => "vehicle", "vehicle" => "van", "progress" => 0.5}] =
               data(mt([marker], [route]), "markers")

      assert_raise ArgumentError, ~r/needs `at/, fn ->
        mt([Map.put(marker, :kind, "stop")], [route])
      end
    end

    test "a vehicle with `progress` on a route without points raises, with `at` it does not" do
      empty = %{id: "r1", points: []}
      vehicle = %{id: "a", kind: "vehicle", vehicle: "van", route: "r1", progress: 0.5}

      for route <- [
            empty,
            %{id: "r1", geojson: %{type: "MultiLineString", coordinates: [[]]}}
          ] do
        assert_raise ArgumentError, ~r/needs `at/, fn -> mt([vehicle], [route]) end
      end

      assert [%{"at" => [1, 2]}] = data(mt([Map.put(vehicle, :at, {1, 2})], [empty]), "markers")
    end

    test "a marker without the new keys keeps its data as it was" do
      [m] = data(mt([%{id: "a", at: {1, 2}, kind: "vehicle"}]), "markers")
      assert Map.keys(m) == ~w(at icon id kind label)
      assert m["icon"] == "truck"
    end

    test "numbered stops have an accessible name with the state; the depot has its icon" do
      html =
        mt([
          %{id: "s", at: {1, 2}, kind: "stop", number: 3, state: "done", label: "Padaria"},
          %{id: "d", at: {1, 2}, kind: "depot", label: "CD"}
        ])

      assert [%{"number" => "3", "name" => "3, Padaria, Concluída"}, %{"icon" => "building"}] =
               data(html, "markers")
    end

    test "bad data says what is wrong" do
      for {marker, message} <- [
            {%{id: "a", kind: "vehicle", vehicle: "boat", at: {1, 2}},
             ~r/vehicle must be one of/},
            {%{id: "a", kind: "vehicle", vehicle: "van", at: {1, 2}, tone: "pink"},
             ~r/vehicle tone/},
            {%{id: "a", kind: "vehicle", vehicle: "van", route: "x", progress: 0.1},
             ~r/needs `at/},
            {%{id: "a", kind: "vehicle", vehicle: "van", route: "r1"}, ~r/needs `at/},
            {%{id: "a", kind: "vehicle", vehicle: "van", at: {1, 2}, heading: "N"},
             ~r/heading must be a number/},
            {%{id: "a", kind: "stop", at: {1, 2}, number: 1, state: "late"}, ~r/stop state/}
          ] do
        assert_raise ArgumentError, message, fn -> mt([marker], [@route]) end
      end
    end
  end

  describe "places" do
    test "without the new attrs the element has none of their data" do
      html = html(fn assigns -> ~H|<.map_tracker id="m">
  <:popover>x</:popover>
</.map_tracker>| end)

      for name <- ~w(areas focus-zoom scroll-zoom), do: refute(html =~ "data-lu-#{name}=")
      refute html =~ "map-tracker-close"
      refute html =~ "leaflet-tile-pane"
    end

    test "a pin carries its icon and tone" do
      html =
        html(fn assigns ->
          ~H|<.map_tracker
  id="m"
  markers={[
    %{id: "a", at: {1, 2}, kind: "pin", icon: "store", tone: "info"},
    %{id: "b", at: {1, 2}, kind: "pin"}
  ]}
/>|
        end)

      assert [%{"icon" => "store", "tone" => "info"}, %{"icon" => "pin", "tone" => "accent"}] =
               data(html, "markers")

      assert html =~ ~s(data-icon="store")

      assert_raise ArgumentError, ~r/pin tone/, fn ->
        html(fn assigns ->
          ~H|<.map_tracker id="m" markers={[%{id: "a", at: {1, 2}, kind: "pin", tone: "x"}]} />|
        end)
      end
    end

    test "areas: defaults, and a radius is required" do
      html =
        html(fn assigns ->
          ~H|<.map_tracker id="m" areas={[%{id: "z", at: {1, 2}, radius: 800}]} />|
        end)

      assert data(html, "areas") == [
               %{
                 "id" => "z",
                 "at" => [1, 2],
                 "radius" => 800,
                 "tone" => "accent",
                 "style" => "solid"
               }
             ]

      assert_raise ArgumentError, ~r/radius/, fn ->
        html(fn assigns -> ~H|<.map_tracker id="m" areas={[%{id: "z", at: {1, 2}}]} />| end)
      end
    end

    test "basemap streets is OpenStreetMap, dimmed in the dark; own dark tiles are not dimmed" do
      html = html(fn assigns -> ~H|<.map_tracker id="m" basemap="streets" />| end)
      tiles = data(html, "tiles")
      assert tiles["light"] == "https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      assert tiles["dark"] == tiles["light"]
      assert tiles["max_zoom"] == 19
      assert tiles["attribution"] =~ "OpenStreetMap"
      # on the root, which a patch reaches: the node of the map is ignored
      [root, map] = String.split(html, ~s(phx-update="ignore"), parts: 2)
      assert root =~ "leaflet-tile-pane"
      refute map =~ "leaflet-tile-pane"

      html =
        html(fn assigns -> ~H|<.map_tracker id="m" basemap="streets" tiles={%{dark: "D"}} />| end)

      assert data(html, "tiles")["dark"] == "D"
      refute html =~ "leaflet-tile-pane"
    end

    test "on_close, focus_zoom and scroll_zoom" do
      html =
        html(fn assigns ->
          ~H|<.map_tracker id="m" on_close="bye" focus_zoom={15} scroll_zoom={false} locale="pt_BR">
  <:popover>x</:popover>
</.map_tracker>|
        end)

      assert html =~ ~s(data-part="map-tracker-close")
      assert html =~ ~s(phx-click="bye")
      assert html =~ ~s(aria-label="Fechar")
      assert html =~ ~s(data-lu-focus-zoom="15")
      assert html =~ ~s(data-lu-scroll-zoom="false")
    end

    test "map_places: a button per place, the selected one pressed" do
      html =
        html(fn assigns ->
          ~H|<.map_places
  selected="b"
  on_select="pick"
  items={[
    %{id: "a", title: "Loja A", description: "Rua 1", icon: "store"},
    %{id: "b", title: "CD", tone: "info", status: "Aberto", status_color: "success"}
  ]}
/>|
        end)

      assert length(Regex.scan(~r/data-part="map-place"/, html)) == 2
      assert html =~ ~r/aria-pressed="false"[^>]*phx-click="pick"[^>]*phx-value-id="a"/
      assert html =~ ~r/aria-pressed="true"[^>]*phx-click="pick"[^>]*phx-value-id="b"/
      assert html =~ "Rua 1" and html =~ "Aberto"
      assert html =~ "bg-info-soft"
    end

    test "map_legend: one entry per item, unknown shapes raise" do
      html =
        html(fn assigns ->
          ~H|<.map_legend items={[%{label: "Loja"}, %{label: "8 km", shape: "dashed", tone: "info"}]} />|
        end)

      assert html =~ "Loja" and html =~ "8 km"
      assert html =~ "border-dashed"
      assert html =~ "text-info"

      assert_raise ArgumentError, ~r/legend shape/, fn ->
        html(fn assigns -> ~H|<.map_legend items={[%{label: "x", shape: "star"}]} />| end)
      end
    end

    test "fit_map dispatches to the map, after the given commands" do
      assert %{ops: [["dispatch", %{event: "lu:map-fit", to: "#m"}]]} = fit_map("m")
      assert %{ops: [["push", _], ["dispatch", _]]} = fit_map(Phoenix.LiveView.JS.push("x"), "m")
    end
  end
end
