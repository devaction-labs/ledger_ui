defmodule LedgerUI.Components.KpiTabsTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.KpiTabs

  @tabs [
    %{name: "revenue", label: "Revenue", value: "$396,000", delta: "32.9%"},
    %{name: "orders", label: "Orders", value: "4,812", delta: "-1.2%"},
    %{name: "avg", label: "Avg. order", value: "$82.30", patch: "/dash?m=avg"}
  ]

  defp page(extra) do
    assigns = %{tabs: @tabs, extra: extra}

    rendered_to_string(~H"""
    <.kpi_tabs id="k" tabs={@tabs} {@extra}>
      <p>the chart</p>
    </.kpi_tabs>
    """)
  end

  test "a tablist with the selected tab marked and the first by default" do
    html = page(on_change: "pick")
    assert html =~ ~s(role="tablist")
    assert html =~ ~s(aria-label="Metrics")

    assert html =~
             ~r/data-tab="revenue"[^>]*aria-selected="true"|aria-selected="true"[^>]*data-tab="revenue"/

    assert html =~
             ~r/data-tab="orders"[^>]*aria-selected="false"|aria-selected="false"[^>]*data-tab="orders"/

    assert html =~ "the chart"
  end

  test "active picks the tab" do
    html = page(active: "orders", on_change: "pick")

    assert html =~
             ~r/data-tab="orders"[^>]*aria-selected="true"|aria-selected="true"[^>]*data-tab="orders"/
  end

  test "on_change is a click with the tab name" do
    html = page(on_change: "pick")
    assert html =~ ~s(phx-click="pick")
    assert html =~ ~s(phx-value-tab="orders")
    assert html =~ ~s(phx-value-id="k")
  end

  test "a tab with patch is a link" do
    html = page(on_change: "pick")
    assert html =~ ~s(href="/dash?m=avg")
    assert html =~ ~s(data-phx-link="patch")
  end

  test "the pt_BR label" do
    assert page(locale: "pt_BR") =~ ~s(aria-label="Métricas")
  end

  test "frame false leaves out the panel and the midone frame is a variant" do
    assert page([]) =~ "midone:rounded-[calc(var(--radius-lg)-0.25rem)]"
    refute page(frame: false) =~ "bg-panel p-4"
  end

  test "the delta is negative with a minus sign" do
    html = page([])
    assert html =~ "text-pos"
    assert html =~ "text-neg"
  end
end
