defmodule LedgerUI.Components.KpiStripTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.KpiStrip

  @items [
    %{
      icon: "wallet",
      label: "Item sales",
      value: "$724,091",
      delta: "12.4%",
      note: "vs last month"
    },
    %{icon: "clock", label: "Pending", value: "1,304", delta: "-4.1%", icon_tone: "pending"},
    %{label: "No delta", value: "9"}
  ]

  defp page(extra \\ []) do
    assigns = %{items: @items, extra: extra}
    rendered_to_string(~H|<.kpi_strip items={@items} {@extra} />|)
  end

  test "draws one cell per item with label, value, delta and note" do
    html = page()
    assert length(String.split(html, ~s(data-part="kpi-item"))) == 4
    assert html =~ "Item sales"
    assert html =~ "$724,091"
    assert html =~ "12.4%"
    assert html =~ "vs last month"
  end

  test "the delta is positive by default and negative with a minus sign or trend down" do
    html = page()
    assert html =~ "text-pos"
    assert html =~ "text-neg"
    assert html =~ "rotate-90"

    assigns = %{items: [%{label: "x", value: "1", delta: "3%", trend: "down"}]}
    down = rendered_to_string(~H|<.kpi_strip items={@items} />|)
    assert down =~ "text-neg"
    assert down =~ "rotate-90"
  end

  test "only kit tokens and midone variants, no hex" do
    html = page()
    refute html =~ ~r/#[0-9a-fA-F]{3,6}/
    assert html =~ "midone:rounded-[calc(var(--radius-lg)-0.25rem)]"
    assert html =~ "midone:bg-transparent"
    assert html =~ "text-warn"
  end

  test "icon_shape plain drops the circle" do
    refute page(icon_shape: "plain") =~ "rounded-full"
    assert page() =~ "rounded-full"
  end

  test "cols picks the grid" do
    assert page() =~ "xl:grid-cols-4"
    assert page(cols: "3") =~ "sm:grid-cols-3"
    refute page(cols: "3") =~ "xl:grid-cols-4"
  end

  test "class and rest reach the root" do
    html = page(class: "mt-4", id: "k")
    assert html =~ "mt-4"
    assert html =~ ~s(id="k")
  end
end
