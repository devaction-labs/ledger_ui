defmodule LedgerUI.Components.ScrollAreaTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.ScrollArea

  test "orientation and scrollbar" do
    assigns = %{}

    html = rendered_to_string(~H|<.scroll_area orientation="horizontal">x</.scroll_area>|)
    assert html =~ ~s(data-orientation="horizontal")
    refute html =~ "style="

    assert rendered_to_string(~H|<.scroll_area scrollbar="hidden">x</.scroll_area>|) =~
             ~s(data-scrollbar="hidden")
  end

  test "panel variant is the canvas card with the inline scroll style" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.scroll_area variant="panel" orientation="both" style="height:240px">x</.scroll_area>|
      )

    assert html =~ "rounded-lg border border-line bg-panel"
    assert html =~ "overflow-auto"
    assert html =~ "height:240px"
    refute html =~ ~r{(?<!-)\blu-[a-z]}
  end

  test "preview variant draws the canvas frame and the thumb" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.scroll_area variant="preview" scrollbar="always" style="height:200px">x</.scroll_area>|
      )

    assert html =~ "relative overflow-hidden rounded-[12px] border border-line bg-panel"
    assert html =~ ~s(data-part="scroll-area-bar")
    refute html =~ "scroll-area-bar-x"

    horizontal =
      rendered_to_string(
        ~H|<.scroll_area variant="preview" orientation="horizontal" scrollbar="hidden">x</.scroll_area>|
      )

    assert horizontal =~ "scroll-area-bar-x"
    assert horizontal =~ "hidden"
  end

  test "focusable region" do
    assigns = %{}
    html = rendered_to_string(~H|<.scroll_area focusable label="Notes">x</.scroll_area>|)
    assert html =~ ~s(tabindex="0")
    assert html =~ ~s(role="region")
    assert html =~ ~s(aria-label="Notes")
  end

  test "stick_bottom needs an id and mounts the hook" do
    assigns = %{}

    assert rendered_to_string(~H|<.scroll_area id="m" stick_bottom>x</.scroll_area>|) =~
             "LedgerUI.ScrollBottom"

    assert_raise ArgumentError, fn ->
      rendered_to_string(~H|<.scroll_area stick_bottom>x</.scroll_area>|)
    end
  end

  describe "midone skin" do
    test "thin scrollbar with a 26% ink thumb on a hover track; hidden has none" do
      assigns = %{}
      html = rendered_to_string(~H|<.scroll_area>x</.scroll_area>|)

      assert html =~
               "midone:[scrollbar-color:color-mix(in_oklab,var(--lu-ink)_26%,transparent)_var(--lu-bg-hover)]"

      hidden = rendered_to_string(~H|<.scroll_area scrollbar="hidden">x</.scroll_area>|)
      refute hidden =~ "midone:[scrollbar-color"
    end

    test "the preview frame and thumb are box-radius and round" do
      assigns = %{}
      html = rendered_to_string(~H|<.scroll_area variant="preview">x</.scroll_area>|)
      assert html =~ "midone:rounded-lg"

      assert html =~
               "midone:rounded-full midone:bg-[color-mix(in_oklab,var(--lu-ink)_26%,transparent)]"
    end
  end
end
