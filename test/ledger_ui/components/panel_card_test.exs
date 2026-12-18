defmodule LedgerUI.Components.PanelCardTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "a card of 14px with the title, the fields and the actions" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.panel_card title="Informações de contato">
        <:actions>2 itens</:actions>
        <.panel_field label="E-mail">michael@ekstrom.dev</.panel_field>
      </.panel_card>
      """)

    assert html =~ "rounded-lg border border-line-strong bg-panel p-4"
    assert html =~ "gap-3"
    assert html =~ ~r/<h3[^>]*>Informações de contato<\/h3>/
    assert html =~ "text-[15px] leading-5 font-semibold text-ink"
    assert html =~ "2 itens"
    assert html =~ "text-[12.5px] text-muted"
    assert html =~ "michael@ekstrom.dev"
    refute html =~ "panel-card-handle"
    refute html =~ "data-id"
  end

  test "handle draws the grip, named, and the id is the item of the sortable list" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.panel_card id="about" title="Sobre" handle locale="pt_BR">x</.panel_card>|
      )

    assert html =~ ~s(id="about")
    assert html =~ ~s(data-id="about")
    assert html =~ ~s(data-part="panel-card-handle")
    assert html =~ ~s|aria-label="Arraste para reordenar (ou use as setas)"|
    assert html =~ ~s(role="button")
    assert html =~ ~s(tabindex="0")
    assert html =~ "aria-keyshortcuts"
    assert html =~ "cursor-grab"
    assert html =~ ~s(data-icon="grip")
  end

  test "no title, handle or actions: no header" do
    assigns = %{}
    html = rendered_to_string(~H|<.panel_card>corpo</.panel_card>|)
    refute html =~ "<h3"
    refute html =~ "items-center gap-2"
    assert html =~ "corpo"
  end

  test "the column is a Sortable list whose handle is the grip" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.panel_column id="left" group="contact" event="reorder_cards" local>
        <.panel_card id="a" handle>a</.panel_card>
      </.panel_column>
      """)

    assert html =~ ~s(phx-hook="LedgerUI.Sortable")
    assert html =~ ~s(data-list="left")
    assert html =~ ~s(data-group="contact")
    assert html =~ ~s(data-event="reorder_cards")
    assert html =~ ~s(data-handle="[data-part=panel-card-handle]")
    assert html =~ ~s(data-lu-local="true")
    refute html =~ "data-disabled"
    assert html =~ "data-[over]:outline-dashed"
  end

  test "the column has a live region and the text it says after a keyboard move" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.panel_column id="left" locale="pt_BR">
        <.panel_card id="a" handle>a</.panel_card>
      </.panel_column>
      """)

    assert html =~ ~s(data-lu-moved="Movido para a posição %{n} de %{total}")
    assert html =~ ~r/id="left-live"[^>]*aria-live="polite"|aria-live="polite"[^>]*id="left-live"/
    assert html =~ ~s(phx-update="ignore")

    en = rendered_to_string(~H|<.panel_column id="l">
  <.panel_card id="a">a</.panel_card>
</.panel_column>|)
    assert en =~ "Moved to position %{n} of %{total}"
  end

  test "a disabled column does not drag and has no group or event" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.panel_column id="c" disabled>
  <.panel_card id="a">a</.panel_card>
</.panel_column>|)

    assert html =~ ~s(data-disabled="true")
    refute html =~ "data-group"
    refute html =~ "data-event"
    refute html =~ "data-lu-local"
  end
end
