defmodule LedgerUI.Components.ResourceRailTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "44px card of 32px buttons, the active one marked" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.resource_rail label="Navegação">
        <:logo>LG</:logo>
        <:item icon="grid" label="Recursos" active navigate="/r" />
        <:item icon="users" label="Contatos" on_click="go" />
        <:bottom>BTM</:bottom>
      </.resource_rail>
      """)

    assert html =~
             ~r/<nav[^>]*aria-label="Navegação"[^>]*w-11[^>]*rounded-lg[^>]*border-line-strong[^>]*bg-panel[^>]*p-1.5/

    assert html =~ ~r/<a [^>]*aria-current="page"[^>]*size-8[^>]*bg-ink\/8/ or
             html =~ ~r/<a [^>]*size-8[^>]*bg-ink\/8[^>]*>/

    assert html =~ ~r/<button[^>]*phx-click="go"/
    assert html =~ ~s(aria-label="Contatos")
    assert html =~ "LG" and html =~ "BTM"
    assert html =~ "mt-auto"
  end

  test "default label is translated" do
    assigns = %{}

    assert rendered_to_string(
             ~H|<.resource_rail locale="pt_BR"><:item icon="grid" label="A" /></.resource_rail>|
           ) =~
             "Navegação por ícones"
  end
end
