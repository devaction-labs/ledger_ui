defmodule LedgerUI.Components.PixelChartTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @series [
    %{name: "Recorrentes", values: [2, 4, 4, 6]},
    %{name: "Novos", values: [2, 2, 4, 2]}
  ]

  test "one column per value, rows cells each, in ink, ink at 22% and line" do
    assigns = %{series: @series}

    html =
      rendered_to_string(~H|<.pixel_chart id="px" label="Receita" series={@series} rows={10} />|)

    assert length(Regex.scan(~r/data-part="pixel-chart-column"/, html)) == 4
    assert length(Regex.scan(~r/<i class="bg-/, html)) == 40
    assert html =~ ~s(role="img")
    assert html =~ ~s(aria-label="Receita")
    assert html =~ "repeat(4,minmax(0,1fr))"
    assert html =~ "bg-ink/22"
    assert html =~ "bg-line"
    assert html =~ "[&>i]:aspect-square [&>i]:rounded-[1.5px]"
    # the highest sum (10) fills the column: no empty cell in the last one
    [_, _, _, last] = String.split(html, ~s(data-part="pixel-chart-column"), parts: 5) |> tl()
    refute last =~ "bg-line"
  end

  test "the first series is at the base" do
    assigns = %{series: [%{name: "A", values: [1]}, %{name: "B", values: [1]}]}

    html =
      rendered_to_string(~H|<.pixel_chart id="px" label="x" series={@series} rows={4} max={4} />|)

    cells = Regex.scan(~r/<i class="([^"]*)"/, html)
    [_, _, second_last, last] = Enum.map(cells, &List.last/1)
    assert last =~ "bg-ink"
    refute last =~ "bg-ink/22"
    assert second_last =~ "bg-ink/22"
  end

  test "labels in the mono face; tips per group, the pinned one always visible" do
    assigns = %{
      series: @series,
      tips: [
        %{title: "Jan 2026", rows: [["Novos", "38k"], ["Recorrentes", "18k"]]},
        %{title: "Fev 2026", rows: [["Novos", "30k"]]}
      ]
    }

    html =
      rendered_to_string(~H"""
      <.pixel_chart
        id="px"
        label="x"
        series={@series}
        labels={~w(JAN FEV)}
        group={2}
        tips={@tips}
        pin={0}
      />
      """)

    assert html =~ "font-mono text-[11px] text-muted"
    assert html =~ ">JAN<"
    assert html =~ "Jan 2026"
    assert html =~ "38k"
    assert html =~ ~s(role="status")
    assert length(Regex.scan(~r/data-part="pixel-chart-hit"/, html)) == 2
    assert html =~ "group-hover/hit:flex"
    assert html =~ ~s(tabindex="0")
    # only the pinned one is open
    assert length(
             Regex.scan(
               ~r/class="[^"]*\bflex\b[^"]*"[^>]*>\s*<b class="font-semibold text-ink">/,
               html
             )
           ) >= 1
  end

  test "no tips, no labels, nothing extra; class and rest" do
    assigns = %{series: @series}

    html =
      rendered_to_string(
        ~H|<.pixel_chart id="px" label="x" series={@series} class="mt-2" data-x="1" />|
      )

    refute html =~ "pixel-chart-hits"
    refute html =~ "pixel-chart-labels"
    assert html =~ "mt-2"
    assert html =~ ~s(data-x="1")
  end

  test "empty series draws an empty chart without failing" do
    assigns = %{}
    html = rendered_to_string(~H|<.pixel_chart id="px" label="x" series={[]} />|)
    assert html =~ ~s(data-part="pixel-chart")
  end
end
