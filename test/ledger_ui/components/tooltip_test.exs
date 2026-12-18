defmodule LedgerUI.Components.TooltipTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Tooltip

  defp html(fun), do: fun.(%{}) |> rendered_to_string()

  test "renders trigger and a hidden hint" do
    html =
      html(fn assigns -> ~H|<.tooltip id="t" text="Save"><button>Save</button></.tooltip>| end)

    assert html =~ ~s(data-part="tooltip")
    assert html =~ "relative inline-flex"
    assert html =~ ~s(phx-hook="LedgerUI.Float")
    assert html =~ ~s(data-lu-placement="top")
    assert html =~ "data-lu-fl"
    assert html =~ "bg-tip text-white"
    assert html =~ "hidden"
    assert html =~ "<button>Save</button>"
    assert html =~ "Save"
  end

  defp tooltip_for(color) do
    assigns = %{color: color}
    rendered_to_string(~H|<.tooltip id="t" text="x" color={@color}>b</.tooltip>|)
  end

  test "neutral and dark tooltips use the tip token, r8, no loose hex" do
    for color <- ~w(neutral dark) do
      html =
        tooltip_for(color)

      assert html =~ "bg-tip text-white"
      assert html =~ "rounded-sm"
      refute html =~ "backdrop-blur"
      refute html =~ ~r/#[0-9a-fA-F]{3,8}/
    end
  end

  test "color, placement and open" do
    html =
      html(fn assigns ->
        ~H|<.tooltip id="t" text="x" color="success" placement="bottom-end" open>b</.tooltip>|
      end)

    assert html =~ "bg-(--c) text-(--c-on)"
    assert html =~ "[--c:var(--lu-pos)]"
    assert html =~ ~s(data-lu-placement="bottom-end")
    refute html =~ " hidden"
    assert html =~ ~s(data-lu-open="true")
  end

  test "trigger, delay, follow_cursor, arrow settings go to the hook" do
    html =
      html(fn assigns ->
        ~H|<.tooltip id="t" text="x" trigger="click" delay={300} follow_cursor="both" arrow={false}>
  b
</.tooltip>|
      end)

    assert html =~ ~s(data-lu-trigger="click")
    assert html =~ ~s(data-lu-delay="300")
    assert html =~ ~s(data-lu-follow="both")
    assert html =~ ~s(data-lu-arrow="false")
  end

  test ":content replaces the text, without padding, and is interactive" do
    html =
      html(fn assigns ->
        ~H"""
        <.tooltip id="t" text="ignored">
          b
          <:content>
            <p>rich</p>
          </:content>
        </.tooltip>
        """
      end)

    assert html =~ "<p>rich</p>"
    refute html =~ "ignored"
    assert html =~ " p-0"
    assert html =~ ~s(data-lu-interactive="true")
  end

  test "events and tip_class" do
    html =
      html(fn assigns ->
        ~H|<.tooltip id="t" text="x" on_open="shown" on_close="hidden" target="#lv" tip_class="big">
  b
</.tooltip>|
      end)

    assert html =~ ~s(data-lu-on-open="shown")
    assert html =~ ~s(data-lu-on-close="hidden")
    assert html =~ ~s(data-lu-target="#lv")
    assert html =~ "big"
  end

  describe "midone skin" do
    test "the neutral bubble becomes a bordered popover bubble, same markup otherwise" do
      html =
        html(fn assigns -> ~H|<.tooltip id="t" text="Save"><button>Save</button></.tooltip>| end)

      assert html =~ "bg-tip text-white"
      assert html =~ "midone:bg-popover"
      assert html =~ "midone:border-line"
      assert html =~ "midone:shadow-lg"
      assert html =~ "midone:px-3 midone:py-1.5"
    end

    test "the light-mode bubble classes carry it too" do
      html = html(fn assigns -> ~H|<.tip_host id="h">
  <.tip text="x"><b>a</b></.tip>
</.tip_host>| end)
      assert html =~ "midone:bg-popover"
    end
  end

  test "the Panelo tip is 26px high (12.5px text, 5px padding), 8px corners, no blur" do
    html =
      html(fn assigns ->
        ~H|<.tooltip id="t" text="Notificações"><button>N</button></.tooltip>|
      end)

    assert html =~ "rounded-sm"
    assert html =~ "px-2 py-[5px]"
    assert html =~ "text-[12.5px]/4"
    assert html =~ "bg-tip"
    refute html =~ "blur"
  end
end
