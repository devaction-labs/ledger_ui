defmodule LedgerUI.Components.WaitlistTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @tabs [
    %{id: "waiting", label: "Esperando", count: 4},
    %{id: "expired", label: "Expirados", count: 2},
    %{id: "booked", label: "Reservados"}
  ]
  @items [
    %{
      id: 1,
      name: "Zara Malik",
      contact: "(75) 98822-3123 · zara@fikri.studio",
      window: "19 sáb · 12:45 → 13:45",
      detail: "Zumba · 1 h"
    }
  ]

  test "tabs with counts, cards and the book button" do
    assigns = %{tabs: @tabs, items: @items}

    html =
      rendered_to_string(~H"""
      <.waitlist
        id="wl"
        tabs={@tabs}
        active="waiting"
        items={@items}
        on_tab="tab"
        on_book="book"
        locale="pt_BR"
      >
        <:action><button>Adicionar</button></:action>
        <:item_actions :let={i}><i data-x>{i.name}</i></:item_actions>
      </.waitlist>
      """)

    assert html =~ "Lista de espera"
    assert html =~ "Adicionar"
    assert html =~ ~s(role="tablist")
    assert html =~ ~s(aria-selected="true")
    assert html =~ ~s(phx-value-tab="expired")
    assert html =~ "bg-inverse"
    assert html =~ "after:bg-ink"
    assert html =~ "rounded-[12px]"
    assert html =~ "border-line-strong"
    assert html =~ "Zara Malik"
    assert html =~ "ZM"
    assert html =~ "19 sáb · 12:45 → 13:45"
    assert html =~ "Zumba · 1 h"
    assert html =~ ~s(phx-click="book")
    assert html =~ ~s(phx-value-id="1")
    assert html =~ "Reservar"
    assert html =~ "<i data-x>Zara Malik</i>"
  end

  test "english texts and the empty state" do
    assigns = %{}
    html = rendered_to_string(~H|<.waitlist id="wl" locale="en" />|)
    assert html =~ "Waitlist"
    assert html =~ "Nobody on the list"
    refute html =~ "tablist"
  end
end
