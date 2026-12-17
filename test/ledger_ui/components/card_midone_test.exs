defmodule LedgerUI.Components.CardMidoneTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Card
  import LedgerUI.Components.MiniCard
  import LedgerUI.Components.Stat

  test "the default card is the Midone box under the palette: rounded-lg and shadow-md, never the relief" do
    assigns = %{}
    html = rendered_to_string(~H|<.card title="A">x</.card>|)

    assert html =~ "midone:shadow-md"
    assert html =~ "midone:rounded-lg"
    refute html =~ "midone:shadow-raised"
    refute html =~ ~r/(?<!nest\]:)shadow-raised/
  end

  test "the composed card takes the box radius and shadow from the palette" do
    assigns = %{}
    html = rendered_to_string(~H|<.card body="inset"><:title>A</:title>x</.card>|)

    assert html =~ "midone:[--card-r:var(--radius-lg)]"
    assert html =~ "midone:shadow-md"
  end

  test "the nest surface of mini_card and stat use shadow-md under midone" do
    assigns = %{}
    mini = rendered_to_string(~H|<.mini_card label="A" value="1" />|)
    assert mini =~ "midone:shadow-md"
    group = rendered_to_string(~H|<.stat_group><.stat_item label="a" value="1" /></.stat_group>|)
    assert group =~ "midone:shadow-md"
  end

  describe "raised" do
    test "nil (default) draws no layer" do
      assigns = %{}
      html = rendered_to_string(~H|<.card title="A">x</.card>|)
      refute html =~ "before:"
      refute html =~ "after:"
      assert html =~ "overflow-hidden"
    end

    test "1 draws one layer and 2 draws two, and the card no longer clips" do
      assigns = %{}
      one = rendered_to_string(~H|<.card title="A" raised={1}>x</.card>|)
      two = rendered_to_string(~H|<.card title="A" raised={2}>x</.card>|)

      assert one =~ "before:absolute"
      refute one =~ "after:absolute"
      refute one =~ "overflow-hidden"
      assert two =~ "before:absolute"
      assert two =~ "after:absolute"
    end

    test "works on the composed card and on the surface variants" do
      assigns = %{}

      composed =
        rendered_to_string(~H|<.card body="inset" raised={1}><:title>A</:title>x</.card>|)

      surface = rendered_to_string(~H|<.card variant="default" raised={2}>x</.card>|)
      assert composed =~ "before:absolute"
      assert surface =~ "after:absolute"
    end
  end

  describe "panel slot" do
    test "tints the card and puts the content on a white panel with the box radius minus 0.25rem" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.card title="Orders">
          <:panel>dentro</:panel>
        </.card>
        """)

      assert html =~ "bg-tray"
      assert html =~ "rounded-[calc(var(--radius-lg)-0.25rem)]"
      assert html =~ "bg-panel"
      assert html =~ "dentro"
    end

    test "without the slot there is no panel" do
      assigns = %{}
      html = rendered_to_string(~H|<.card title="Orders">x</.card>|)
      refute html =~ "calc(var(--radius-lg)-0.25rem)"
      refute html =~ "bg-tray"
    end
  end
end
