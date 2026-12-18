defmodule LedgerUI.Components.NoteCardTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "title, date, excerpt, tags, checklist count, comments and owner" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.note_card
        title="Reunião do time de produto"
        date="8 set"
        excerpt="Esta pauta mensal."
        done={2}
        total={4}
        comments={1}
      >
        <:tags>TAGS</:tags>
        <:owner>OWNER</:owner>
      </.note_card>
      """)

    assert html =~ "<div"

    for c <- [
          "rounded-md",
          "px-3 py-2.5",
          "gap-1.5",
          "Reunião do time de produto",
          "8 set",
          "Esta pauta mensal.",
          "TAGS",
          "OWNER",
          "2/4"
        ],
        do: assert(html =~ c)

    assert html =~ ~s(data-icon="check-circle")
    assert html =~ ~s(data-icon="message")
    assert html =~ ~s(data-icon="file")
    refute html =~ "aria-current"
  end

  test "selected is bg-selected and aria-current; otherwise hover" do
    assigns = %{}
    sel = rendered_to_string(~H|<.note_card title="x" selected />|)
    assert sel =~ "bg-selected"
    assert sel =~ ~s(aria-current="true")
    refute sel =~ "hover:bg-hover"
    assert rendered_to_string(~H|<.note_card title="x" />|) =~ "hover:bg-hover"
  end

  test "a link when it has a destination; the icon can be a pin" do
    assigns = %{}
    html = rendered_to_string(~H|<.note_card title="x" href="/notes/1" icon="pin" />|)
    assert html =~ ~r/<a [^>]*href="\/notes\/1"/
    assert html =~ ~s(data-icon="pin")
    assert html =~ "focus-visible:shadow-focus-control"
  end

  test "the footer is only drawn when it has something" do
    assigns = %{}
    refute rendered_to_string(~H|<.note_card title="x" excerpt="y" />|) =~ "note-card-footer"
    refute rendered_to_string(~H|<.note_card title="x" />|) =~ "note-card-excerpt"
    assert rendered_to_string(~H|<.note_card title="x" total={3} />|) =~ "0/3"
  end
end
