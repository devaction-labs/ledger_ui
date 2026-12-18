defmodule LedgerUI.Components.LiveBadgeTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "red 24px tag with a pulsing 6px dot" do
    assigns = %{}
    html = rendered_to_string(~H|<.live_badge locale="en" />|)

    for c <- ["h-6", "rounded-sm", "bg-tone-red-bg", "text-tone-red-fg", "text-[12.5px]"],
        do: assert(html =~ c)

    assert html =~ "bg-tone-red-solid"
    assert html =~ "motion-safe:animate-pulse"
    assert html =~ "size-1.5"
    assert html =~ "Live"
  end

  test "pt_BR text, label, block, tone and no pulse" do
    assigns = %{}
    assert rendered_to_string(~H|<.live_badge locale="pt_BR" />|) =~ "Ao vivo"
    assert rendered_to_string(~H|<.live_badge label="No ar" />|) =~ "No ar"
    assert rendered_to_string(~H|<.live_badge>Gravando</.live_badge>|) =~ "Gravando"

    html = rendered_to_string(~H|<.live_badge tone="green" pulse={false} class="ml-2" id="l" />|)
    assert html =~ "bg-tone-green-bg"
    refute html =~ "animate-pulse"
    assert html =~ "ml-2"
    assert html =~ ~s(id="l")
  end
end
