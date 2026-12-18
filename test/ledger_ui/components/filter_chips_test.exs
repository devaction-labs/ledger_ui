defmodule LedgerUI.Components.FilterChipsTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp render_chips do
    assigns = %{}

    rendered_to_string(~H"""
    <.filter_chips id="f">
      <:chip icon="filter" label="Filtros" active />
      <:chip icon="tag" active on_click="toggle" value="label">Rótulo</:chip>
      <:chip icon="users" on_click="toggle" value="owner">Responsável</:chip>
    </.filter_chips>
    """)
  end

  test "a group with the 26px chips" do
    html = render_chips()
    assert html =~ ~s(role="group")
    assert html =~ ~s(aria-label="Filters")

    for c <- [
          "h-[26px]",
          "rounded-sm",
          "px-[9px]",
          "text-[12.5px]",
          "gap-1.5",
          "[&amp;_svg]:size-[13px]"
        ],
        do: assert(html =~ c)
  end

  test "active chip is bg-tray; the others are bordered" do
    html = render_chips()
    assert html =~ "bg-tray text-ink"
    assert html =~ "border-line-strong bg-panel text-ink-2"
    assert html =~ ~s(aria-pressed="true")
    assert html =~ ~s(aria-pressed="false")
  end

  test "on_click makes it a button with the value; otherwise a span" do
    html = render_chips()
    assert html =~ ~s(phx-click="toggle")
    assert html =~ ~s(phx-value-value="label")
    assert html =~ "<span"
    assert html =~ ~s(aria-label="Filtros")
  end

  test "locale pt_BR names the group" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.filter_chips locale="pt_BR">
  <:chip>Status</:chip>
</.filter_chips>|)

    assert html =~ ~s(aria-label="Filtros")
  end
end
