defmodule LedgerUI.Components.DonutListTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.DonutList

  @items [
    %{label: "Paid", value: 812, pct: 62, tone: "success"},
    %{label: "Waiting", value: 364, pct: 28, tone: "pending"},
    %{label: "Refunded", value: 128, pct: 10, tone: "danger"}
  ]

  defp page(extra \\ []) do
    assigns = %{items: @items, extra: extra}

    rendered_to_string(~H"""
    <.donut_list id="d" items={@items} unit="orders" {@extra}>
      <:footer>
        <.donut_alert href="/orders" action="Review">12 waiting</.donut_alert>
      </:footer>
    </.donut_list>
    """)
  end

  test "one arc and one row per item, the total in the middle and the percentages" do
    html = page()
    assert length(String.split(html, ~s(data-part="donut-arc"))) == 4
    assert length(String.split(html, ~s(data-part="donut-row"))) == 4
    assert html =~ "1,304"
    assert html =~ "Total"
    assert html =~ "812 orders"
    assert html =~ "62%"
    assert html =~ "stroke-pos"
    assert html =~ "stroke-warn"
    assert html =~ "stroke-neg"
  end

  test "total and total_label can be given" do
    html = page(total: "1.3k", total_label: "Total orders")
    assert html =~ "1.3k"
    assert html =~ "Total orders"
  end

  test "without pct the share comes from the values" do
    assigns = %{items: [%{label: "A", value: 1}, %{label: "B", value: 3}]}
    html = rendered_to_string(~H|<.donut_list items={@items} />|)
    assert html =~ "25%"
    assert html =~ "75%"
  end

  test "the dots take the midone look through variants" do
    html = page()
    assert html =~ "bg-pos"
    assert html =~ "midone:border-pos/90"
    assert html =~ "midone:bg-pos/40"
    refute html =~ ~r/#[0-9a-fA-F]{3,6}/
  end

  test "the footer slot and the alert row" do
    html = page()
    assert html =~ ~s(data-part="donut-footer")
    assert html =~ ~s(href="/orders")
    assert html =~ "Review"
    assert html =~ "bg-warn-soft"
  end

  test "the ring has an accessible label and the pt_BR total" do
    assert page() =~ "Paid 812 orders, Waiting 364 orders, Refunded 128 orders"
    assert page(locale: "pt_BR") =~ "Total"
  end

  test "an empty list draws only the track" do
    assigns = %{}
    html = rendered_to_string(~H|<.donut_list items={[]} />|)
    refute html =~ "donut-arc"
  end
end
