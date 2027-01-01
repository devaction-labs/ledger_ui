defmodule LedgerUI.Components.ChartTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Chart

  test "line chart is server rendered with a pinned tooltip" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.line_chart
  id="l"
  labels={~w(a b c)}
  pin={1}
  head="+1"
  series={[%{name: "x", values: [1, 2, 3], area: true}]}
/>|)

    assert html =~ ~s(data-part="line-chart-line")
    assert html =~ "data-chart"
    assert html =~ ~s(data-part="line-chart-tip")
    assert html =~ "LedgerUI.LineChart"
    # utilities, never the legacy classes; the hook gets the classes of the nodes it builds
    assert html =~ "stroke-chart-grid"
    assert html =~ "fill-accent-500"
    assert html =~ "data-lu-config"
    refute html =~ "lu-line"
    refute html =~ "lu-tip"
  end

  test "empty line chart renders only the container" do
    assigns = %{}
    html = rendered_to_string(~H|<.line_chart id="l" />|)
    refute html =~ "<svg"
  end

  test "donut shares and rows" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.donut_chart id="d" segments={[%{name: "A", value: 3}, %{name: "B", value: 1}]} />|
      )

    assert html =~ "75%"
    assert html =~ ~s(data-part="donut-chart-row")
    # the ring pivot (transform-box/origin) of the 0.2.0 fix and the chart token colours
    assert html =~ "[transform-box:view-box]"
    assert html =~ "var(--lu-chart-1)"
    assert html =~ "var(--lu-chart-2)"
    refute html =~ "lu-plan-row"
  end

  test "waterfall_chart loop grows the bars with the mo-bar animation instead of a one-shot transition" do
    assigns = %{}

    once =
      rendered_to_string(
        ~H|<.waterfall_chart steps={[%{name: "a", value: 1000, label: "+1k"}]} />|
      )

    loop =
      rendered_to_string(
        ~H|<.waterfall_chart loop steps={[%{name: "a", value: 1000, label: "+1k"}]} />|
      )

    assert once =~ "starting:scale-y-0"
    refute loop =~ "starting:scale-y-0"
    assert loop =~ "animate-[mo-bar_6s_cubic-bezier(.2,.8,.2,1)_infinite]"
    assert loop =~ "animation-delay:"
  end

  test "waterfall, bars, cohort, bar_list and heatmap" do
    assigns = %{}

    assert rendered_to_string(
             ~H|<.waterfall_chart steps={[%{name: "a", value: 1000, label: "+1k"}]} />|
           ) =~ ~s(data-part="waterfall-chart-label")

    html = rendered_to_string(~H|<.bar_chart values={[10, 20]} />|)
    assert html =~ "bg-accent-500"
    assert html =~ "bg-line-strong"

    html =
      rendered_to_string(
        ~H|<.cohort_heatmap columns={~w(M0)} rows={[%{label: "J", values: [100, nil]}]} />|
      )

    assert html =~ "bg-accent-600"

    html = rendered_to_string(~H|<.bar_list>
  <:item label="a" value="1" amount={5} /><:item label="b" value="2" amount={10} />
</.bar_list>|)
    assert html =~ "width:50%"

    assert rendered_to_string(~H|<.heatmap levels={[0, 4]} label="x" less="a" more="b" />|) =~
             "role=\"img\""
  end

  describe "heatmap variant grid (hour x day)" do
    @rows [[49, 70, 15, 0], [52, 19, 73, 100]]

    test "cells 18px with a 4px corner, accent mixed into the empty colour, labels at the sides" do
      assigns = %{rows: @rows}

      html =
        rendered_to_string(~H"""
        <.heatmap
          variant="grid"
          label="Pedidos por hora"
          rows={@rows}
          row_labels={~w(19h 18h)}
          col_labels={~w(seg ter qua qui)}
        />
        """)

      assert length(Regex.scan(~r/data-part="heatmap-cell"/, html)) == 8
      assert html =~ "h-[18px] rounded-[4px]"
      assert html =~ "repeat(4,minmax(0,1fr))"
      assert html =~ "gap-[3px]"
      assert html =~ "background:color-mix(in oklab,var(--lu-accent-500) 49%,var(--lu-line))"
      assert html =~ "background:color-mix(in oklab,var(--lu-accent-500) 0%,var(--lu-line))"
      assert html =~ ">19h<"
      assert html =~ ">seg<"
      assert html =~ ~s(aria-label="Pedidos por hora")
      assert html =~ "text-[11px] text-muted"
    end

    test "the forecast columns are grey, not accent" do
      assigns = %{rows: @rows}

      html =
        rendered_to_string(
          ~H|<.heatmap variant="grid" label="x" rows={@rows} forecast_from={2} />|
        )

      assert length(Regex.scan(~r/data-forecast/, html)) == 4
      assert html =~ "color-mix(in oklab,var(--lu-chart-ghost) 73%,var(--lu-line))"
      refute html =~ "var(--lu-accent-500) 73%"
    end

    test "no data and out-of-range values are the empty cell; titles per cell; the scale" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.heatmap
          variant="grid"
          label="x"
          rows={[[nil, 250, -4]]}
          titles={~w(a b c)}
          less="Menos"
          more="Mais"
        />
        """)

      assert html =~ "var(--lu-accent-500) 0%,var(--lu-line))"
      assert html =~ "var(--lu-accent-500) 100%,var(--lu-line))"
      assert html =~ ~s(title="b")
      assert html =~ "Menos"
      assert length(Regex.scan(~r/data-part="heatmap-swatch"/, html)) == 5
    end

    test "the dots variant is the default and does not change" do
      assigns = %{}
      html = rendered_to_string(~H|<.heatmap levels={[0, 4]} label="x" />|)
      assert html =~ ~s(data-part="heatmap-grid")
      refute html =~ ~s(data-variant="grid")
    end
  end

  describe "bar_chart y axis" do
    alias LedgerUI.Components.Chart

    test "nice_ticks" do
      assert Chart.nice_ticks(95) == [0, 25, 50, 75, 100]
      assert Chart.nice_ticks(1.7) == [0, 0.5, 1, 1.5, 2]
      assert Chart.nice_ticks(2) == [0, 0.5, 1, 1.5, 2]
      assert Chart.nice_ticks(12_000) == [0, 5000, 10_000, 15_000]
      assert Chart.nice_ticks(0) == [0, 1]
    end

    test "without the attrs the HTML has no axis" do
      assigns = %{}
      html = rendered_to_string(~H|<.bar_chart values={[10, 50]} labels={~w(a b)} />|)
      refute html =~ "bar-chart-y-axis"
      refute html =~ "bar-chart-frame"
      assert html =~ "height:50%"
      assert html =~ ~s(data-part="bar-chart")
    end

    test "y_axis: ticks at their height, bars relative to the top tick" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.bar_chart y_axis values={[0.5, 1.7]} labels={~w(a b)} />|)

      assert html =~ ~s(data-part="bar-chart-y-axis")
      assert html =~ "bottom:100%"
      assert html =~ "bottom:50%"
      assert html =~ "0,5"
      assert html =~ "height:85%"
      assert html =~ "height:25%"
      refute html =~ "bar-chart-grid-line"
    end

    test "y_ticks, y_grid and y_format" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.bar_chart y_ticks={[0, 1, 2]} y_grid y_format={&"US$ #{&1}"} values={[1]} />|
        )

      assert html =~ "US$ 2"
      assert html =~ "height:50%"
      assert length(String.split(html, "bar-chart-grid-line")) == 4

      html =
        rendered_to_string(~H|<.bar_chart y_axis y_format="brl_thousands" values={[12_000]} />|)

      assert html =~ "R$ 5 mil"
    end
  end

  test "generic chart wraps options for the hook" do
    assigns = %{}
    html = rendered_to_string(~H|<.chart id="c" options={%{chart: %{type: "bar"}}} />|)
    assert html =~ "LedgerUI.Chart"
    assert html =~ "phx-update=\"ignore\""
  end

  test "line_chart sub_delta adds the colored change after the muted text" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.line_chart
  id="l"
  labels={~w(a b)}
  head="R$ 1"
  sub="no mês"
  sub_delta="+12%"
  series={[%{name: "x", values: [1, 2]}]}
/>|)

    assert html =~ "no mês"
    assert html =~ "text-pos"
    assert html =~ "+12%"
  end

  test "series colours given with the canvas names read the lu tokens" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.line_chart
  id="l"
  labels={~w(a b)}
  series={[
    %{values: [1, 2], dashed: true, color: "var(--chart-ghost)"},
    %{values: [2, 1], color: "var(--chart-3)"}
  ]}
/>|)

    assert html =~ "stroke:var(--lu-chart-ghost)"
    assert html =~ "stroke:var(--lu-chart-3)"
    refute html =~ "var(--chart-"
    assert LedgerUI.Components.Chart.tok("var(--lu-chart-2)") == "var(--lu-chart-2)"
    assert LedgerUI.Components.Chart.tok("#fff") == "#fff"
  end

  test "the line chart is drawn once, without a looping redraw" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.line_chart id="l" labels={~w(a b)} series={[%{values: [1, 2], area: true}]} />|
      )

    assert html =~ "starting:"
    refute html =~ "infinite"
    refute html =~ "mo-line"
  end

  test "the generic chart hands the hook its utility classes" do
    assigns = %{}
    html = rendered_to_string(~H|<.chart id="c" options={%{chart: %{type: "line"}}} />|)
    assert html =~ "data-lu-cls"
    assert html =~ "stroke-chart-grid"
  end

  test "generic chart serializes the stacked options for the hook" do
    assigns = %{
      opts: %{
        chart: %{type: "bar", stacked: true},
        plotOptions: %{bar: %{horizontal: true}},
        series: [%{name: "A", data: [1, 2]}, %{name: "B", data: [3, nil]}]
      }
    }

    html = rendered_to_string(~H|<.chart id="st" options={@opts} />|)

    assert html =~ "LedgerUI.Chart"
    assert [_, json] = Regex.run(~r/data-options="([^"]*)"/, html)
    opts = json |> unescape() |> Jason.decode!()
    assert opts["chart"]["stacked"] == true
    assert opts["plotOptions"]["bar"]["horizontal"] == true
    assert [%{"data" => [3, nil]} | _] = Enum.drop(opts["series"], 1)
  end

  test "generic chart serializes band, markers, curve and dash options, and ships the node classes" do
    assigns = %{
      opts: %{
        chart: %{type: "line"},
        series: [%{name: "A", data: [1, nil, 3]}],
        annotations: %{xaxis: [%{x: "a", x2: "b", tone: "neg", label: %{text: "Ruptura"}}]},
        markers: %{size: [4]},
        stroke: %{curve: "straight", dashArray: [6]}
      }
    }

    html = rendered_to_string(~H|<.chart id="bd" options={@opts} />|)

    assert [_, json] = Regex.run(~r/data-options="([^"]*)"/, html)
    opts = json |> unescape() |> Jason.decode!()
    assert [%{"tone" => "neg", "x2" => "b"}] = opts["annotations"]["xaxis"]
    assert opts["markers"] == %{"size" => [4]}
    assert opts["stroke"] == %{"curve" => "straight", "dashArray" => [6]}
    assert hd(opts["series"])["data"] == [1, nil, 3]

    assert [_, cls] = Regex.run(~r/data-lu-cls="([^"]*)"/, html)
    cls = cls |> unescape() |> Jason.decode!()
    assert cls["marker"] =~ "stroke-panel"
    assert Map.has_key?(cls, "band")
    # what the shared tooltip builds comes from the same classes as the line chart's tooltip
    for k <- ~w(tip tip_title tip_row tip_name tip_value tip_dot tip_total guide hit) do
      assert is_binary(cls[k]) and cls[k] != "", "missing class #{k}"
    end

    assert cls["tip"] =~ "pointer-events-none"
  end

  describe "pt-BR formatters" do
    test "thousands_br" do
      assert format_thousands_br(12_000) == "12 mil"
      assert format_thousands_br(1_500) == "1,5 mil"
      assert format_thousands_br(999) == "999"
      assert format_thousands_br(-12_000) == "-12 mil"
      assert format_thousands_br(0) == "0"
    end

    test "thousands_br above a million writes mi, like the hook" do
      assert format_thousands_br(40_000_000) == "40 mi"
      assert format_thousands_br(2_600_000) == "2,6 mi"
      assert format_thousands_br(1_000_000) == "1 mi"
      assert format_thousands_br(999_000) == "999 mil"
      assert format_thousands_br(-40_000_000) == "-40 mi"

      assert format_thousands_br(2_600_000) ==
               String.replace_prefix(format_brl_compact(2_600_000), "R$ ", "")
    end

    test "k" do
      assert format_k(12_000) == "12k"
      assert format_k(1_500) == "1,5k"
      assert format_k(1_500.0) == "1,5k"
      assert format_k(250) == "250"
    end

    test "brl_thousands" do
      assert format_brl_thousands(12_000) == "R$ 12 mil"
      assert format_brl_thousands(1_500) == "R$ 1,5 mil"
      assert format_brl_thousands(500) == "R$ 500"
    end

    test "brl_full" do
      assert format_brl_full(1234.56) == "R$ 1.234,56"
      assert format_brl_full(12_000) == "R$ 12.000,00"
      assert format_brl_full(5) == "R$ 5,00"
      assert format_brl_full(0.5) == "R$ 0,50"
      assert format_brl_full(-1234.5) == "-R$ 1.234,50"
      assert format_brl_full(1_234_567.891) == "R$ 1.234.567,89"
    end

    test "usable as line_chart axis and value formats" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.line_chart
  id="fm"
  labels={~w(a b)}
  series={[%{name: "x", values: [1500, 12000]}]}
  axis_format={&format_k/1}
  value_format={&format_brl_thousands/1}
/>|)

      assert html =~ "12k"
      assert html =~ "R$ 12 mil"
    end
  end

  describe "line_chart with nil points" do
    defp nil_chart(extra \\ []) do
      assigns = %{extra: extra}

      rendered_to_string(~H|<.line_chart
  id="ln"
  labels={~w(a b c d)}
  pin={2}
  series={[
    %{name: "Real", values: [10, 20, nil, 40], area: true},
    %{name: "Meta", values: [nil, nil, nil, nil]},
    %{name: "Proj", values: [5, 6, 7, 8], dashed: true}
  ]}
  {@extra}
/>|)
    end

    test "breaks the line and the area at the hole, never at zero" do
      html = nil_chart()

      [d] =
        Regex.run(~r/data-part="line-chart-line"[^>]*? d="([^"]*)"/, html,
          capture: :all_but_first
        )

      assert length(String.split(d, "M")) == 3
      assert [_, area] = Regex.run(~r/data-part="line-chart-area"[^>]*? d="([^"]*)"/, html)
      assert length(String.split(area, "Z")) == 3

      # the axis range ignores the holes: 5..40, not 0..40
      assert html =~ "&quot;min&quot;:5"
      assert html =~ "&quot;grid_labels&quot;:[&quot;$5&quot;"
    end

    test "tooltip shows an em dash and the pinned dots of empty series are hidden" do
      html = nil_chart()
      assert html =~ ~s(<em data-part="line-chart-tip-value")
      assert html =~ "\u2014"
      # chart data for the hook: null values and null ys
      assert [_, json] = Regex.run(~r/data-lu-chart-data="([^"]*)"/, html)
      data = json |> String.replace("&quot;", ~s(")) |> Jason.decode!()
      assert Enum.at(data["values"], 0) == [10, 20, nil, 40]
      assert Enum.at(data["ys"], 1) == [nil, nil, nil, nil]
      assert hd(Enum.at(data["tips"], 2)["rows"]) == ["Real", "\u2014", "acc"]
      assert html =~ ~s(style="display:none")
    end

    test "a series with only nils has a hidden endpoint" do
      html = nil_chart()

      assert html =~
               ~r/data-part="line-chart-endpoint"[^>]*style="display:none"|style="display:none"[^>]*data-part="line-chart-endpoint"/
    end

    test "without nil the markup keeps its endpoint visible" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.line_chart id="l2" labels={~w(a b)} series={[%{values: [1, 2]}]} />|
        )

      assert html =~ ~r/<circle[^>]*line-chart-endpoint[^>]*cx=/
    end
  end

  test "generic chart passes the tooltip formatter name and total flag" do
    assigns = %{opts: %{chart: %{type: "bar", stacked: true}, tooltip: %{total: true}}}

    html =
      rendered_to_string(
        ~H|<.chart id="tp" options={@opts} formatters={%{"tooltip.y.formatter" => "brl_thousands"}} />|
      )

    assert [_, json] = Regex.run(~r/data-options="([^"]*)"/, html)
    assert (json |> unescape() |> Jason.decode!())["tooltip"] == %{"total" => true}
    assert [_, f] = Regex.run(~r/data-formatters="([^"]*)"/, html)
    assert f |> unescape() |> Jason.decode!() == %{"tooltip.y.formatter" => "brl_thousands"}
  end

  defp unescape(s) do
    s
    |> String.replace("&quot;", ~s("))
    |> String.replace("&amp;", "&")
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
  end

  describe "format_brl_compact/1 (#63)" do
    test "thousands, millions and billions, one decimal only when needed" do
      assert format_brl_compact(500) == "R$ 500"
      assert format_brl_compact(850_000) == "R$ 850 mil"
      assert format_brl_compact(1500) == "R$ 1,5 mil"
      assert format_brl_compact(2_600_000) == "R$ 2,6 mi"
      assert format_brl_compact(10_414_000) == "R$ 10,4 mi"
      assert format_brl_compact(3_000_000) == "R$ 3 mi"
      assert format_brl_compact(1_200_000_000) == "R$ 1,2 bi"
    end

    test "the hook has the same named formatter" do
      js = File.read!("priv/static/ledger_ui/hooks/chart.js")
      assert js =~ "brl_compact"
    end

    test "the Y margin follows the longest label, axis_width overrides it" do
      pl = fn html ->
        [_, v] = Regex.run(~r/&quot;pl&quot;:(\d+)/, html)
        String.to_integer(v)
      end

      assigns = %{
        series: [%{name: "a", values: [850_000, 10_414_000]}],
        small: [%{name: "a", values: [10, 90]}]
      }

      wide =
        rendered_to_string(
          ~H|<.line_chart id="w" labels={~w(a b)} series={@series} axis_format={&format_brl_compact/1} />|
        )

      narrow = rendered_to_string(~H|<.line_chart id="n" labels={~w(a b)} series={@small} />|)

      forced =
        rendered_to_string(
          ~H|<.line_chart id="f" labels={~w(a b)} series={@series} axis_width={90} />|
        )

      assert pl.(wide) > 46
      assert pl.(narrow) == 46
      assert pl.(forced) == 90
      # the labels stay inside the margin: text-anchor end at pl - 8
      assert wide =~ ~s(x="#{pl.(wide) - 8}")
    end
  end

  describe "line_chart band, split, area, dashed and header (#55)" do
    @proj [
      %{name: "Real", values: [1, 2, 3, nil, nil]},
      %{
        name: "Projecao",
        values: [nil, nil, 3, 4, 5],
        dashed: true,
        dash_style: "report",
        color: "var(--chart-3)",
        band: %{lower: [nil, nil, 3, 3, 3.5], upper: [nil, nil, 3, 5, 6.5]}
      }
    ]

    test "legend: :auto hides it with a single series, :always shows it, :never hides it" do
      one = [%{name: "Real", values: [1, 2, 3]}]
      two = one ++ [%{name: "Meta", values: [2, 2, 2]}]
      assigns = %{one: one, two: two}

      html = rendered_to_string(~H|<.line_chart id="l1" labels={~w(a b c)} series={@one} />|)
      refute html =~ "line-chart-legend"

      html =
        rendered_to_string(
          ~H|<.line_chart id="l2" labels={~w(a b c)} series={@one} legend={:always} />|
        )

      assert html =~ ~s(data-part="line-chart-legend")
      assert html =~ "Real"

      html =
        rendered_to_string(
          ~H|<.line_chart id="l3" labels={~w(a b c)} series={@one} legend="always" />|
        )

      assert html =~ ~s(data-part="line-chart-legend")

      for v <- [:never, false, "never"] do
        assigns = %{two: two, v: v}

        html =
          rendered_to_string(
            ~H|<.line_chart id="l4" labels={~w(a b c)} series={@two} legend={@v} legend_note="x" />|
          )

        refute html =~ "line-chart-legend"
      end

      html = rendered_to_string(~H|<.line_chart id="l5" labels={~w(a b c)} series={@two} />|)
      assert html =~ "line-chart-legend-item"
      refute html =~ "line-chart-legend-note"
    end

    test "legend_note: muted text after the items, implies a legend in :auto" do
      assigns = %{series: [%{name: "Real", values: [1, 2, 3]}]}

      html =
        rendered_to_string(
          ~H|<.line_chart id="n1" labels={~w(a b c)} series={@series} legend_note="Sem projeção" />|
        )

      assert html =~ ~s(data-part="line-chart-legend-note")
      assert html =~ "Sem projeção"
      assert html =~ "line-chart-legend-item"
      assert html =~ ~r/legend-item.*legend-note/s
    end

    test "band: a path behind the lines, the colour and opacity of the series, legend item and tooltip row" do
      assigns = %{series: @proj}

      html =
        rendered_to_string(
          ~H|<.line_chart id="b" labels={~w(a b c d e)} series={@series} pin={3} />|
        )

      assert html =~ ~s(data-part="line-chart-band")
      assert html =~ ~s(fill-opacity="0.13")
      assert html =~ "var(--lu-chart-3)"
      assert html =~ ~s(data-part="line-chart-legend-band")
      assert html =~ "Uncertainty band"
      # the band starts at the last real point and is closed
      assert [_, d] = Regex.run(~r/data-part="line-chart-band"[^>]* d="([^"]+)"/, html)
      assert String.ends_with?(d, "Z")
      # drawn before the lines
      {band, _} = :binary.match(html, "line-chart-band")
      {line, _} = :binary.match(html, "line-chart-line")
      assert band < line
      # tooltip row with the translucent dot
      assert html =~ "color-mix(in srgb,var(--lu-chart-3) 30%,transparent)"
      assert html =~ "$3 \u2013 $5"
    end

    test "band_opacity and band_label" do
      assigns = %{
        series: [
          %{
            values: [1, 2, 3],
            band: %{lower: [1, 1, 1], upper: [1, 3, 5]},
            band_opacity: 0.2,
            band_label: "Faixa (80%)"
          }
        ]
      }

      html = rendered_to_string(~H|<.line_chart id="b" labels={~w(a b c)} series={@series} />|)
      assert html =~ ~s(fill-opacity="0.2")
      assert html =~ "Faixa (80%)"
      refute html =~ "Uncertainty band"
    end

    test "no band, no band markup (default HTML unchanged)" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.line_chart id="n" labels={~w(a b)} series={[%{name: "a", values: [1, 2]}]} />|
        )

      refute html =~ "line-chart-band"
      refute html =~ "line-chart-split"
      refute html =~ "line-chart-legend-band"
      refute html =~ "&quot;band&quot;"
    end

    test "split: dashed line between the points with a label on each side" do
      assigns = %{series: @proj}

      html =
        rendered_to_string(~H|<.line_chart
  id="s"
  labels={~w(a b c d e)}
  series={@series}
  split={%{at: 2, before: "realizado", after: "projeção"}}
/>|)

      assert html =~ ~s(data-part="line-chart-split")
      assert html =~ ~r/data-side="before"[^>]*>\s*realizado\s*</
      assert html =~ ~r/data-side="after"[^>]*>\s*projeção\s*</
      assert html =~ "[stroke-dasharray:3_3]"
      assert html =~ "&quot;split&quot;:{&quot;at&quot;:2}"
    end

    test "split default texts are translated" do
      assigns = %{series: @proj}

      en =
        rendered_to_string(
          ~H|<.line_chart id="s" labels={~w(a b c d e)} series={@series} split={%{at: 2}} />|
        )

      pt =
        rendered_to_string(
          ~H|<.line_chart id="s" locale="pt_BR" labels={~w(a b c d e)} series={@series} split={%{at: 2}} />|
        )

      assert en =~ ~r/>\s*actual\s*</
      assert en =~ ~r/>\s*projection\s*</
      assert pt =~ ~r/>\s*realizado\s*</
      assert pt =~ ~r/>\s*projeção\s*</
      assert pt =~ "Faixa de incerteza"
    end

    test "area map: flat fill in the series colour with its own opacity; area: true is a flat 12%" do
      assigns = %{}

      flat =
        rendered_to_string(~H|<.line_chart
  id="a"
  labels={~w(a b)}
  series={[%{values: [1, 2], area: %{opacity: 0.07}, color: "var(--chart-2)"}]}
/>|)

      assert flat =~ ~r/data-part="line-chart-area"[^>]*fill="var\(--lu-chart-2\)"/
      assert flat =~ ~s(fill-opacity="0.07")

      grad =
        rendered_to_string(~H|<.line_chart
  id="a"
  labels={~w(a b)}
  series={[%{values: [1, 2], area: true, color: "var(--chart-2)"}]}
/>|)

      assert grad =~ ~r/data-part="line-chart-area"[^>]*fill="var\(--lu-chart-2\)"/
      assert grad =~ ~s(fill-opacity="0.12")
      refute grad =~ "url(#a-fill)"
    end

    test "dash_style report: 2px, 5 5, legend dash and hover dot in the series colour" do
      assigns = %{series: @proj}

      html =
        rendered_to_string(
          ~H|<.line_chart id="d" labels={~w(a b c d e)} series={@series} pin={3} />|
        )

      assert html =~ "[stroke-dasharray:5_5]"
      assert html =~ "[stroke-width:2]"
      assert html =~ "border-color:var(--lu-chart-3)"
      assert html =~ "stroke:var(--lu-chart-3)"

      plain =
        rendered_to_string(~H|<.line_chart
  id="d"
  head="x"
  labels={~w(a b)}
  series={[%{name: "p", values: [1, 2], dashed: true}]}
/>|)

      assert plain =~ "[stroke-dasharray:4_4]"
      assert plain =~ "border-chart-ghost"
    end

    test "tooltip kind band" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.line_chart
  id="k"
  labels={~w(a b)}
  pin={0}
  series={[%{values: [1, 2]}]}
  tip={fn _ -> [["Faixa", "$1 – $2", "band"]] end}
/>|)

      assert html =~ "color-mix(in srgb,var(--lu-accent-500) 30%,transparent)"
    end

    test "head_size md and the sub_content slot" do
      assigns = %{}

      lg =
        rendered_to_string(
          ~H|<.line_chart id="h" head="R$ 2,9 mi" labels={~w(a)} series={[%{values: [1]}]} />|
        )

      md =
        rendered_to_string(~H"""
        <.line_chart id="h" head="R$ 2,9 mi" head_size="md" labels={~w(a)} series={[%{values: [1]}]}>
          <:sub_content><em>+14,1%</em></:sub_content>
        </.line_chart>
        """)

      assert lg =~ "text-[30px]"
      assert md =~ "text-[24px] leading-[30px]"
      assert md =~ "<em>+14,1%</em>"
    end
  end

  describe "donut_chart layout, size, precision and centre (#57)" do
    @segs [%{name: "A", value: 52.1}, %{name: "B", value: 33}, %{name: "C", value: 14.9}]

    test "defaults are the 0.7.0 ring and rows" do
      assigns = %{segs: @segs}
      html = rendered_to_string(~H|<.donut_chart id="d" segments={@segs} />|)
      assert html =~ "size-[180px]"
      assert html =~ ~s(viewBox="0 0 180 180")
      assert html =~ ~s(r="70")
      assert html =~ ~s(stroke-width="14")
      assert html =~ "52.1%"
      assert html =~ "w-[52px]"
      assert html =~ "px-1 py-[9px] text-sm"
      refute html =~ "donut-chart-side"
      refute html =~ "uppercase"
    end

    test "layout side wraps the ring and the rows, canvas rows" do
      assigns = %{segs: @segs}

      html =
        rendered_to_string(
          ~H|<.donut_chart id="d" segments={@segs} layout="side" size={170} thickness={16} />|
        )

      assert html =~ ~s(data-part="donut-chart-side")
      assert html =~ "gap-[22px]"
      assert html =~ "min-w-[250px]"
      assert html =~ ~s(viewBox="0 0 170 170")
      assert html =~ ~s(r="64")
      assert html =~ ~s(stroke-width="16")
      assert html =~ ~s(cx="85")
      assert html =~ "rotate(-90 85 85)"
      assert html =~ "width:170px;height:170px"
      assert html =~ "first:border-t-0"
      assert html =~ "py-[7px] text-[13px]"
      assert html =~ "w-11"
      refute html =~ "size-[180px]"
    end

    test "rows_style canvas without layout side" do
      assigns = %{segs: @segs}
      html = rendered_to_string(~H|<.donut_chart id="d" segments={@segs} rows_style="canvas" />|)
      assert html =~ "first:border-t-0"
      refute html =~ "donut-chart-side"
    end

    test "percent_precision 0 and the locale decimal separator" do
      assigns = %{segs: @segs}

      zero =
        rendered_to_string(~H|<.donut_chart id="d" segments={@segs} percent_precision={0} />|)

      assert zero =~ ">52%<"
      assert zero =~ ">33%<"
      assert zero =~ ">15%<"

      pt = rendered_to_string(~H|<.donut_chart id="d" locale="pt_BR" segments={@segs} />|)
      assert pt =~ ">52,1%<"
      en = rendered_to_string(~H|<.donut_chart id="d" locale="en" segments={@segs} />|)
      assert en =~ ">52.1%<"
    end

    test "centre label in capitals and a small value" do
      assigns = %{segs: @segs}

      html =
        rendered_to_string(~H|<.donut_chart
  id="d"
  segments={@segs}
  center_label="JAN–OUT/2026"
  center_value="R$ 2,14 mi"
  center_upcase
  center_size="sm"
/>|)

      assert html =~ "text-muted tracking-[.08em] uppercase"
      assert html =~ "text-[19px] leading-6"
      refute html =~ "text-[24px]"
    end
  end

  describe "chart/1 projection bars (#56)" do
    test "the options travel to the hook and the default texts are sent only outside English" do
      opts = %{
        chart: %{type: "bar"},
        plotOptions: %{bar: %{projectedFrom: 2}},
        annotations: %{xaxis: [%{x: 1, split: true}]},
        legend: %{projection: true, error: true},
        series: [
          %{name: "a", data: [1, 2, 3], error: %{lower: [nil, nil, 2], upper: [nil, nil, 4]}}
        ]
      }

      assigns = %{opts: opts}
      en = rendered_to_string(~H|<.chart id="c" options={@opts} />|)
      pt = rendered_to_string(~H|<.chart id="c" locale="pt_BR" options={@opts} />|)

      assert en =~ "projectedFrom"
      refute en =~ "data-lu-split-before"
      assert pt =~ ~s(data-lu-split-before="realizado")
      assert pt =~ ~s(data-lu-split-after="projeção")
      assert pt =~ ~s(data-lu-projection-label="Projeção")
      assert pt =~ ~s(data-lu-error-label="Faixa de incerteza")
    end

    test "the hook draws projected bars, whiskers and the split line" do
      js = File.read!("priv/static/ledger_ui/hooks/chart.js")

      for part <-
            ~w(projectedFrom projectedFillOpacity projectedStrokeDashArray chart-whisker chart-split-line
                     legend.projection legend.error) do
        assert js =~ part
      end
    end
  end

  describe "line_chart band domain (#68)" do
    defp line_data(html) do
      [_, raw] = Regex.run(~r/data-lu-chart-data="([^"]*)"/, html)

      raw
      |> String.replace("&quot;", "\"")
      |> String.replace("&amp;", "&")
      |> Jason.decode!()
    end

    test "the Y domain includes band.lower and band.upper, ignoring nils" do
      assigns = %{
        series: [
          %{name: "Real", values: [1_000_000, 4_000_000, 10_400_000, nil]},
          %{
            name: "Proj",
            values: [nil, nil, 10_400_000, 12_000_000],
            band: %{
              lower: [nil, nil, 10_400_000, 9_000_000],
              upper: [nil, nil, 10_400_000, 15_000_000]
            }
          }
        ]
      }

      html =
        rendered_to_string(~H|<.line_chart
  id="bd"
  labels={~w(a b c d)}
  series={@series}
  axis_format={&LedgerUI.Components.Chart.format_brl_compact/1}
/>|)

      d = line_data(html)
      assert d["max"] == 15_000_000
      assert d["min"] == 1_000_000
      assert List.last(d["grid_labels"]) == "R$ 15 mi"
      # the band stays inside the plot
      assert Enum.all?(
               (d["band"] |> Enum.at(1))["upper"] |> Enum.reject(&is_nil/1),
               &(&1 <= d["max"])
             )
    end

    test "a band lower below the series minimum lowers the axis" do
      assigns = %{
        series: [%{name: "a", values: [5, 6, 7], band: %{lower: [2, 3, nil], upper: [8, 9, 10]}}]
      }

      d =
        rendered_to_string(~H|<.line_chart id="bl" labels={~w(a b c)} series={@series} />|)
        |> line_data()

      assert d["min"] == 2
      assert d["max"] == 10
    end

    test "without a band the domain is still the values" do
      assigns = %{}

      d =
        rendered_to_string(
          ~H|<.line_chart id="nb" labels={~w(a b)} series={[%{name: "a", values: [1, 5]}]} />|
        )
        |> line_data()

      assert {d["min"], d["max"]} == {1, 5}
    end
  end

  describe "chart.js bar layout (#67)" do
    @chart_js File.read!(Path.expand("../../../priv/static/ledger_ui/hooks/chart.js", __DIR__))

    test "left margin follows the widest Y label, with a yaxis.width override" do
      assert @chart_js =~ "tickLabels"
      assert @chart_js =~ "Math.ceil(chars * 6.6) + 10"
      assert @chart_js =~ "o.yaxis?.width"
      assert @chart_js =~ "horizontal ? 70 : 46"
    end

    test "the legend height is reserved in pt and the series item comes first" do
      assert @chart_js =~ "LEGEND_H"
      assert @chart_js =~ "hasLegend ? LEGEND_H + 12 : 12"
      assert @chart_js =~ ~s(lg?.show === "always")

      {series, proj} =
        {:binary.match(@chart_js, "if (seriesItem)"), :binary.match(@chart_js, "if (lp) item")}

      assert elem(series, 0) < elem(proj, 0)
    end

    test "the error whiskers still widen the bar axis" do
      assert @chart_js =~ "series.forEach((s) => (s.error?.upper"
    end

    test "legend options and yaxis.width reach the hook as data-options" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.chart
  id="c"
  options={
    %{chart: %{type: "bar"}, yaxis: %{width: 90}, legend: %{show: "always", projection: true}}
  }
/>|)

      assert html =~ "&quot;width&quot;:90"
      assert html =~ "&quot;show&quot;:&quot;always&quot;"
    end
  end

  describe "issue 158" do
    test "bar_chart: tones per bar (list or tone key), value_labels, highlight still works" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.bar_chart
  values={[3, 5, 8]}
  tones={["warn", "muted", nil]}
  value_labels
  highlight={2}
/>|)

      assert html =~ "bg-warn"
      assert html =~ "bg-sunken border border-line"
      assert html =~ ~s(data-tone="warn")
      assert html =~ ~s(data-tone="muted")
      # the third bar keeps the highlight
      assert html =~ "bg-accent-500"
      assert length(String.split(html, ~s(data-part="bar-chart-value"))) == 4
      assert html =~ ">8<"

      html =
        rendered_to_string(~H|<.bar_chart
  data={[%{label: "a", value: 1, tone: "warn"}, %{label: "b", value: 2}]}
  highlight={nil}
/>|)

      assert html =~ "bg-warn"
      assert html =~ "bg-line-strong"
      refute html =~ ~s(data-part="bar-chart-value")
    end

    test "bar_chart: without tones/value_labels nothing changes" do
      assigns = %{}
      html = rendered_to_string(~H|<.bar_chart values={[10, 20]} />|)
      refute html =~ "data-tone"
      refute html =~ "bar-chart-value"
    end

    test "line_chart: bands draw a strip over the X axis" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.line_chart
  id="lb"
  labels={~w(a b c d e)}
  bands={[%{from: 1, to: 3, tone: "warn"}, %{from: 4, to: 4}]}
  series={[%{name: "x", values: [1, 2, 3, 2, 1]}]}
/>|)

      assert length(String.split(html, ~s(data-part="line-chart-range"))) == 3
      assert html =~ "var(--lu-warn)"
      assert html =~ "var(--lu-info)"
      assert html =~ "&quot;ranges&quot;:[{&quot;to&quot;:3,&quot;from&quot;:1}"

      plain =
        rendered_to_string(
          ~H|<.line_chart id="lp" labels={~w(a b)} series={[%{values: [1, 2]}]} />|
        )

      refute plain =~ "line-chart-range"
    end

    test "chart: docs and hook options are passed through as JSON" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.chart
  id="c1"
  options={
    %{
      chart: %{type: "bar", stacked: true},
      plotOptions: %{bar: %{columnWidth: "45%", maxColumnWidth: false}},
      series: [%{name: "a", data: [1], area: true}]
    }
  }
/>|)

      assert html =~ "columnWidth"
    end
  end

  describe "Panelo area chart" do
    @series [
      %{name: "Este mês", values: [3, 5, 4, 8], area: true},
      %{name: "Mês passado", values: [2, 4, 6, 5], dashed: true, dash_style: "ghost"}
    ]

    test "current series: area at 12%, ghost series dashed 5 5 in chart-ghost, dotted grid, 12px axes" do
      assigns = %{series: @series}

      html =
        rendered_to_string(~H|<.line_chart id="pa" labels={~w(1 2 3 4)} series={@series} />|)

      assert html =~ ~s(fill-opacity="0.12")
      assert html =~ "[stroke-dasharray:5_5]"
      assert html =~ "[stroke-width:1.5]"
      assert html =~ "stroke:var(--lu-chart-ghost)"
      assert html =~ "stroke-chart-grid [stroke-width:1] [stroke-dasharray:3_4]"
      assert html =~ "font-sans text-xs tabular-nums fill-muted"
      assert html =~ "[stroke-width:2]"
    end

    test "the ghost series ends in a hollow point; the current one in the solid point" do
      assigns = %{series: @series}

      html =
        rendered_to_string(~H|<.line_chart id="pa" labels={~w(1 2 3 4)} series={@series} />|)

      ends = Regex.scan(~r/<circle[^>]*data-part="line-chart-endpoint"[^>]*>/, html)
      assert length(ends) == 2
      [solid, hollow] = Enum.map(ends, &hd/1)
      assert solid =~ "fill-accent-500"
      assert solid =~ ~s(r="4")
      assert hollow =~ "fill-panel"
      assert hollow =~ "stroke-chart-ghost"
      assert hollow =~ ~s(r="3.5")
      assert hollow =~ "data-ghost"
      assert html =~ "&quot;ghost&quot;:[false,true]"
    end

    test "a dashed series that is not ghost still has no end point" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.line_chart
          id="pd"
          labels={~w(1 2)}
          series={[%{name: "a", values: [1, 2]}, %{name: "b", values: [1, 2], dashed: true}]}
        />
        """)

      assert length(Regex.scan(~r/data-part="line-chart-endpoint"/, html)) == 1
    end

    test "the SVG takes the keyboard and the tooltip is a live region" do
      assigns = %{series: @series}

      html =
        rendered_to_string(~H|<.line_chart id="pk" labels={~w(1 2 3 4)} series={@series} />|)

      assert html =~ ~r/<svg[^>]*data-part="line-chart-svg"[^>]*tabindex="0"/ or
               html =~ ~r/<svg[^>]*tabindex="0"[^>]*data-part="line-chart-svg"/

      assert html =~ "focus-visible:ring-focus-ring"
      assert html =~ ~r/data-part="line-chart-tip"[^>]*aria-live="polite"/
    end
  end

  describe "line_chart fluid width, title and X labels" do
    @labels ~w(19 22 25 28 1 4 7 10 13 16 Hoje)

    test "without width the chart is fluid from the first paint" do
      assigns = %{labels: @labels}

      html =
        rendered_to_string(~H"""
        <.line_chart
          id="lf"
          labels={@labels}
          height={200}
          series={[%{name: "a", values: Enum.to_list(1..11)}]}
        />
        """)

      assert html =~ ~s(preserveAspectRatio="none")
      assert html =~ "height:200px"
      assert html =~ "data-lu-fluid"
      assert html =~ "non-scaling-stroke"
    end

    test "with a width the SVG keeps the old geometry" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.line_chart id="lw" width={500} labels={~w(a b)} series={[%{name: "a", values: [1, 2]}]} />
        """)

      refute html =~ "preserveAspectRatio"
      refute html =~ "data-lu-fluid"
      assert html =~ ~s(viewBox="0 0 500 250")
    end

    test "the last X label does not touch the one before it" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.line_chart
          id="lx"
          width={300}
          label_every={3}
          labels={~w(jan fev mar abr mai jun jul ago set out nov)}
          series={[%{name: "a", values: Enum.to_list(1..11)}]}
        />
        """)

      drawn =
        Regex.scan(~r/data-i="(\d+)"/, html)
        |> Enum.map(&(&1 |> List.last() |> String.to_integer()))

      assert 10 in drawn
      refute 9 in drawn
      assert 6 in drawn
    end

    test "title and legend_position" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.line_chart
          id="lt"
          title="Receita"
          legend_position="start"
          labels={~w(a b)}
          series={[%{name: "Este mês", values: [1, 2]}, %{name: "Antes", values: [1, 2]}]}
        />
        """)

      assert html =~ ~s(data-part="line-chart-heading")
      assert html =~ "Receita"
      assert html =~ "Este mês"
      refute html =~ "min-w-0 flex-1"
    end

    test "legend: :never hides the legend even with a title" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.line_chart
          id="ln"
          title="Receita"
          legend={:never}
          labels={~w(a b)}
          series={[%{name: "a", values: [1, 2]}, %{name: "b", values: [1, 2]}]}
        />
        """)

      refute html =~ "line-chart-legend"
    end
  end

  describe "bar_chart stacked, hatched and today" do
    test "series stack in columns; only the highlighted column wears the tones" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.bar_chart
          labels={~w(jan fev)}
          highlight={1}
          legend
          series={[
            %{name: "Poupança", values: [10, 20], tone: "accent"},
            %{name: "Mercadorias", values: [5, 0], tone: "violet"}
          ]}
        />
        """)

      assert length(Regex.scan(~r/data-part="bar-chart-segment"/, html)) == 3
      assert html =~ "bg-tone-violet-solid"
      assert html =~ "bg-line-strong"
      assert html =~ "flex:20 1 0%"
      # the column totals set the heights: 15 and 20 of 100
      assert html =~ "height:15%"
      assert html =~ "data-part=\"bar-chart-legend-item\""
      assert html =~ "Mercadorias"
    end

    test "hatched, soft and today on a plain column" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.bar_chart values={[50, 60, 70]} highlight={nil} today={1} tones={["soft", nil, "hatched"]} />
        """)

      assert html =~ "bg-accent-500/55"
      assert html =~ "repeating-linear-gradient"
      assert html =~ "data-today"
      assert length(Regex.scan(~r/data-today/, html)) == 1
      assert html =~ "outline-ink"
    end

    test "soft corners, gap and labels in the grid of the bars" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.bar_chart values={[50, 60, 70]} labels={~w(a b c)} shape="soft" gap="2" labels_under />
        """)

      assert html =~ "rounded-[4px_4px_0_0]"
      assert html =~ ~r/items-end gap-2"/
      refute html =~ "gap-2.5"
      assert html =~ "grid-template-columns:repeat(3,minmax(0,1fr))"
      refute html =~ "justify-between"
    end

    test "the defaults keep the old strip" do
      assigns = %{}
      html = rendered_to_string(~H|<.bar_chart values={[50, 60]} labels={~w(a b)} />|)
      assert html =~ "gap-2.5"
      assert html =~ "justify-between"
      assert html =~ "rounded-[6px_6px_3px_3px]"
    end
  end

  describe "bar_chart: inner_labels, peak_tag and overlay (phase 11)" do
    defp squash(html), do: html |> String.replace(~r/\s+/, " ") |> String.replace("> <", "><")

    test "without the new attrs the HTML is the same as with their defaults" do
      assigns = %{}
      plain = rendered_to_string(~H|<.bar_chart values={[10, 20, 30]} labels={~w(a b c)} />|)

      explicit =
        rendered_to_string(~H|<.bar_chart
  values={[10, 20, 30]}
  labels={~w(a b c)}
  inner_labels={[]}
  peak_tag={nil}
  overlay={[]}
/>|)

      assert squash(plain) == squash(explicit)
      refute plain =~ "bar-chart-inner-label"
      refute plain =~ "bar-chart-peak-tag"
      refute plain =~ "bar-chart-overlay"
    end

    test "bars outside the highlight are line-strong" do
      assigns = %{}
      html = rendered_to_string(~H|<.bar_chart values={[10, 20]} />|)
      assert html =~ "bg-line-strong"
      refute html =~ "bg-chart-5"
    end

    test "an inner label is centred in the bar and disappears under 28px" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.bar_chart
  values={[100, 50, 10]}
  max={100}
  height="200px"
  inner_labels={["R$ 9k", "R$ 4k", "R$ 1k"]}
  highlight={0}
  tones={[nil, "hatched"]}
/>|)

      # 200px: 100% = 200px, 50% = 100px, 10% = 20px (< 28)
      assert html =~ "R$ 9k"
      assert html =~ "R$ 4k"
      refute html =~ "R$ 1k"
      assert html =~ "top-1/2"
      assert html =~ "-translate-y-1/2"
      assert html =~ "font-semibold"
      # highlight and hatched: panel tag with ink
      assert html =~ "bg-panel text-ink"
    end

    test "the exact threshold: 28px shows, less does not; nil entries show nothing" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.bar_chart
  values={[28, 27.9, 80]}
  max={100}
  height="100px"
  highlight={nil}
  inner_labels={["a28", "b27", nil]}
/>|)

      assert html =~ "a28"
      refute html =~ "b27"
      # a neutral bar gets the inverse tag
      assert html =~ "bg-inverse text-on-inverse"
      assert length(Regex.scan(~r/bar-chart-inner-label/, html)) == 1
    end

    test "with a height that is not in px the tag is always drawn" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.bar_chart values={[1, 100]} max={100} height="12rem" inner_labels={["tiny", "big"]} />|
        )

      assert html =~ "tiny"
      assert html =~ "big"
    end

    test "peak_tag goes over the highlight bar only" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.bar_chart values={[10, 24, 12]} highlight={1} peak_tag="R$ 24k" />|
        )

      assert length(Regex.scan(~r/data-part="bar-chart-peak-tag"/, html)) == 1
      assert html =~ "R$ 24k"
      assert html =~ "h-6"
      assert html =~ "rounded-lg"
      assert html =~ "text-[12.5px]"
      assert html =~ "text-accent-ink"
      assert html =~ "var(--lu-accent)_18%"

      none = rendered_to_string(~H|<.bar_chart values={[1, 2]} highlight={nil} peak_tag="x" />|)
      refute none =~ "bar-chart-peak-tag"
    end

    test "overlay draws a cubic path, wiped once, or looped with mo-draw" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.bar_chart values={[10, 20, 30]} max={40} overlay={[10, 30, 20]} />|
        )

      assert html =~ ~s(data-part="bar-chart-overlay")
      assert html =~ ~r/d="M0 75 C25 75 25 25 50 25 C75 25 75 50 100 50"/
      assert html =~ "stroke-ink/45"
      assert html =~ "[stroke-width:1.6]"
      assert html =~ "motion-reduce:transition-none"
      refute html =~ "mo-draw"
      # centred on the bars: half a bar in from each side (3 bars, gap of 10px)
      assert html =~ "left:calc((100% - 20px) / 6)"

      looped =
        rendered_to_string(
          ~H|<.bar_chart values={[10, 20, 30]} overlay={[10, 30, 20]} loop y_axis />|
        )

      assert looped =~ "mo-draw_6s"
      assert looped =~ "motion-reduce:animate-none"
    end

    test "the overlay has a width of its own, from the middle of the first bar to the middle of the last" do
      assigns = %{}
      html = rendered_to_string(~H|<.bar_chart values={[10, 20, 30]} overlay={[10, 30, 20]} />|)

      # two gaps of 10px; without the width an `svg` keeps the one of its viewBox
      assert html =~ "left:calc((100% - 20px) / 6);width:calc(100% - (100% - 20px) / 3)"
    end

    test "an overlay with less than two values draws nothing" do
      assigns = %{}
      refute rendered_to_string(~H|<.bar_chart values={[1, 2]} overlay={[5]} />|) =~ "overlay"
    end
  end

  describe "bar_list label_position" do
    test "above is the default and does not change" do
      assigns = %{}

      default = rendered_to_string(~H|<.bar_list>
  <:item label="a" value="1" amount={5} /><:item label="b" value="2" amount={10} />
</.bar_list>|)

      above = rendered_to_string(~H|<.bar_list label_position="above">
  <:item label="a" value="1" amount={5} /><:item label="b" value="2" amount={10} />
</.bar_list>|)

      assert squash(default) == squash(above)
      assert default =~ "h-1 overflow-hidden"
      refute default =~ "h-[38px]"
    end

    test "inside: 38px track, tinted bar, label and value inside, growing from the left" do
      assigns = %{}

      html = rendered_to_string(~H|<.bar_list label_position="inside">
  <:item label="Bahia" value="78%" amount={78} /><:item label="Sergipe" value="67%" amount={67} />
</.bar_list>|)

      assert html =~ "h-[38px]"
      assert html =~ "rounded-[10px]"
      assert html =~ "var(--lu-accent)_22%,var(--lu-bg-panel)"
      assert html =~ "text-[13.5px] font-medium"
      assert html =~ "font-semibold tabular-nums"
      assert html =~ "origin-left"
      assert html =~ "starting:scale-x-0"
      assert html =~ "motion-reduce:transition-none"
      assert html =~ "width:100.0%" or html =~ "width:100%"
      assert html =~ "transition-delay:0.0s"
      assert html =~ "transition-delay:0.08s"
      assert html =~ "Bahia"
      assert html =~ "78%"
      refute html =~ "h-1 overflow-hidden"
    end
  end
end
