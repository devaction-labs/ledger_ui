defmodule LedgerUI.Components.ChartEngineTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Chart

  @opts %{chart: %{type: "area", height: 230}, series: [%{name: "A", data: [1, 2]}]}

  test "the default engine leaves the markup as it was" do
    assigns = %{opts: @opts}
    html = rendered_to_string(~H|<.chart id="c" options={@opts} />|)
    refute html =~ "data-engine"
    refute html =~ "chart-legend"
  end

  test "engine chartjs is a data attribute the hook reads" do
    assigns = %{opts: @opts}
    html = rendered_to_string(~H|<.chart id="c" options={@opts} engine="chartjs" />|)
    assert html =~ ~s(data-engine="chartjs")
  end

  test "the legend is rendered by the server with series tokens, tones and a dashed item" do
    assigns = %{opts: @opts}

    html =
      rendered_to_string(~H"""
      <.chart
        id="c"
        options={@opts}
        legend={[
          %{label: "This year"},
          %{label: "Last year", tone: "secondary", dashed: true},
          %{label: "Paid", tone: "success", value: "62%"},
          %{label: "Fifth", series: 5}
        ]}
      />
      """)

    assert html =~ ~s(data-part="chart-legend")
    assert html =~ "bg-series-1"
    assert html =~ "border-dashed border-neutral"
    assert html =~ "bg-pos"
    assert html =~ "bg-series-5"
    assert html =~ "62%"
    assert html =~ "This year"
  end
end
