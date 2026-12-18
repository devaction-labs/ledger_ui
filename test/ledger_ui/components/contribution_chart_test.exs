defmodule LedgerUI.Components.ContributionChartTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "weeks in columns of 7 rows, one cell per day, the scale from the tone" do
    assigns = %{levels: Enum.map(0..15, &rem(&1, 5))}
    html = rendered_to_string(~H|<.contribution_chart label="Ano" levels={@levels} />|)

    assert length(Regex.scan(~r/<i (title="[^"]*" )?class="bg-/, html)) == 16
    # 16 days = 3 week columns
    assert html =~ "repeat(3,minmax(0,1fr))"
    assert html =~ "grid-flow-col grid-rows-[repeat(7,minmax(0,1fr))]"
    assert html =~ "bg-tone-green-solid"
    assert html =~ "color-mix(in_oklab,var(--lu-tone-green-solid)_25%,var(--lu-line))"
    assert html =~ "[&>i]:rounded-[2px]"
    assert html =~ ~s(aria-label="Ano")
  end

  test "the scale text is translated and can be replaced" do
    assigns = %{}
    en = rendered_to_string(~H|<.contribution_chart label="x" levels={[0]} locale="en" />|)
    pt = rendered_to_string(~H|<.contribution_chart label="x" levels={[0]} locale="pt_BR" />|)
    assert en =~ "Less"
    assert en =~ "More"
    assert pt =~ "Menos"
    assert pt =~ "Mais"

    custom =
      rendered_to_string(
        ~H|<.contribution_chart label="x" levels={[0]} less="Pouco" more="Muito" />|
      )

    assert custom =~ "Pouco"
  end

  test "stats and the note" do
    assigns = %{
      stats: [
        %{
          label: "Total no ano",
          value: "1.036",
          unit: "contribuições",
          note: "16 nov 2025 — 20 nov 2026"
        },
        %{label: "Maior sequência", value: "16", unit: "dias"}
      ]
    }

    html =
      rendered_to_string(~H"""
      <.contribution_chart
        label="x"
        levels={[0, 1]}
        stats={@stats}
        note="Como as contribuições são contadas"
      />
      """)

    assert html =~ "Total no ano"
    assert html =~ "1.036"
    assert html =~ "contribuições"
    assert html =~ "16 nov 2025 — 20 nov 2026"
    assert html =~ "Como as contribuições são contadas"
    assert html =~ "text-2xl"
    assert html =~ "tabular-nums"
  end

  test "titles, other tones, levels out of range" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.contribution_chart label="x" levels={[9, -1]} titles={["3 em 2 jan", "0"]} tone="blue" />|
      )

    assert html =~ ~s(title="3 em 2 jan")
    assert html =~ "bg-tone-blue-solid"
    refute html =~ "green"
  end
end
