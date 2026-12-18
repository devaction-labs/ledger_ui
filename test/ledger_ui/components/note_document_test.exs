defmodule LedgerUI.Components.NoteDocumentTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @items [
    %{id: "intro", label: "Introdução", done: true},
    %{id: "riscos", label: "Riscos do trimestre", done: false}
  ]

  test "28px title, facts grid of 120px and body" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.note_document title="Reunião do time de produto">
        <:meta label="Autor">Fernando Pinto</:meta>
        <:meta label="Atualizada">8 set, 16:25</:meta>
        Corpo da nota.
      </.note_document>
      """)

    assert html =~
             ~r/<h1[^>]*text-\[28px\][^>]*leading-\[34px\][^>]*font-semibold[^>]*>Reunião do time de produto<\/h1>/

    assert html =~ "px-16 pt-10"
    assert html =~ "grid-cols-[120px_1fr]"
    assert html =~ ~r/<dt[^>]*text-muted[^>]*>Autor<\/dt>\s*<dd[^>]*>Fernando Pinto<\/dd>/
    assert html =~ "Atualizada"
    assert html =~ "Corpo da nota."
    refute html =~ "note-document-checklist"
  end

  test "checklist with count, struck-through done items and the toggle event" do
    assigns = %{items: @items}

    html =
      rendered_to_string(~H"""
      <.note_document title="x" items={@items} on_toggle="toggle_item" locale="en" />
      """)

    assert html =~ "Checklist"
    assert html =~ ">1/2<"
    assert html =~ ~s(type="checkbox")
    assert html =~ ~s(phx-click="toggle_item")
    assert html =~ ~s(phx-value-id="intro")
    assert html =~ "line-through"
    assert html =~ "Riscos do trimestre"
    refute html =~ "disabled"
  end

  test "without on_toggle the boxes are read-only" do
    assigns = %{items: @items}
    html = rendered_to_string(~H|<.note_document title="x" items={@items} />|)

    assert html =~ ~r/<input[^>]*type="checkbox"[^>]*disabled/ or
             html =~ ~r/<input[^>]*disabled[^>]*type="checkbox"/
  end
end
