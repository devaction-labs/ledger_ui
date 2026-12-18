defmodule LedgerUI.Components.PieChartTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @slices [
    %{label: "Direto", value: 56},
    %{label: "Busca orgânica", value: 24},
    %{label: "Indicação", value: 13},
    %{label: "Social", value: 7}
  ]

  test "a slice per value, rounded joins and a 4px gap in the colour of the panel" do
    assigns = %{slices: @slices}
    html = rendered_to_string(~H|<.pie_chart label="Fontes" slices={@slices} />|)

    assert length(Regex.scan(~r/data-part="pie-chart-slice"/, html)) == 4
    assert html =~ ~s(stroke-linejoin="round")
    assert html =~ ~s(stroke-width="4")
    assert html =~ "stroke-panel"
    assert html =~ ~s(role="img")
    assert html =~ ~s(aria-label="Fontes")
  end

  test "monochrome scale of the ink, light slice with ink text" do
    assigns = %{slices: @slices}
    html = rendered_to_string(~H|<.pie_chart label="x" slices={@slices} />|)

    assert html =~ "fill-ink"
    assert html =~ "fill-[color-mix(in_oklab,var(--lu-ink)_70%,var(--lu-bg-panel))]"
    assert html =~ "fill-[color-mix(in_oklab,var(--lu-ink)_45%,var(--lu-bg-panel))]"
    assert html =~ "fill-line-strong"
    refute html =~ ~r/#[0-9a-fA-F]{3,6}\b/
  end

  test "percentages inside the slices and in the legend" do
    assigns = %{slices: @slices}
    html = rendered_to_string(~H|<.pie_chart label="x" slices={@slices} />|)

    for p <- ["56%", "24%", "13%", "7%"], do: assert(html =~ p)
    assert length(Regex.scan(~r/data-part="pie-chart-percent"/, html)) == 4
    assert length(Regex.scan(~r/data-part="pie-chart-legend-item"/, html)) == 4
    assert html =~ "Busca orgânica"
  end

  test "labels, legend and value format can be turned off or changed" do
    assigns = %{slices: @slices}

    html =
      rendered_to_string(
        ~H|<.pie_chart label="x" slices={@slices} labels={false} legend={false} />|
      )

    refute html =~ "pie-chart-percent"
    refute html =~ "pie-chart-legend"

    by_value =
      rendered_to_string(~H|<.pie_chart label="x" slices={@slices} legend_value={:value} />|)

    assert by_value =~ ">56<"
  end

  test "the legend row lifts its slice (CSS only)" do
    assigns = %{slices: @slices}
    html = rendered_to_string(~H|<.pie_chart label="x" slices={@slices} />|)

    assert html =~
             "[&amp;:has([data-row=&#39;0&#39;]:hover)_[data-slice=&#39;0&#39;]]:[transform:translate(var(--lu-lift))]"

    assert html =~ "hover:[transform:translate(var(--lu-lift))]"
    assert html =~ ~s(data-row="2")
    assert html =~ ~s(data-slice="2")
    assert html =~ "--lu-lift:"
  end

  test "own colour for a slice, only from a token" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.pie_chart
        label="x"
        slices={[%{label: "A", value: 1, color: "var(--lu-chart-2)"}, %{label: "B", value: 1}]}
      />
      """)

    assert html =~ ~s[fill="var(--lu-chart-2)"]
    assert html =~ "background:var(--lu-chart-2)"
  end

  test "a single slice is a full circle; no data draws nothing" do
    assigns = %{}
    one = rendered_to_string(~H|<.pie_chart label="x" slices={[%{label: "A", value: 5}]} />|)
    assert one =~ "<circle"
    assert one =~ "100%"

    none = rendered_to_string(~H|<.pie_chart label="x" slices={[%{label: "A", value: 0}]} />|)
    refute none =~ "data-part=\"pie-chart-slice\""
  end

  test "the angles are those of the shares (first slice from the top, clockwise)" do
    assigns = %{slices: [%{label: "A", value: 1}, %{label: "B", value: 1}]}
    html = rendered_to_string(~H|<.pie_chart label="x" slices={@slices} />|)
    # two halves: both arcs are on the large-arc boundary (180deg, not above), radius 82
    assert length(Regex.scan(~r/A82,82 0 0 1/, html)) == 2
  end
end
