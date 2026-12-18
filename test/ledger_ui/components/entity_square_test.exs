defmodule LedgerUI.Components.EntitySquareTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "neutral: 20px, radius 5, ink 5.5% with 10px / 600 text in ink 70%" do
    assigns = %{}
    html = rendered_to_string(~H|<.entity_square>N</.entity_square>|)

    for c <- [
          "size-5",
          "rounded-[5px]",
          "bg-ink/[5.5%]",
          "text-ink/70",
          "text-[10px]",
          "font-semibold"
        ],
        do: assert(html =~ c)

    assert html =~ ~r/>\s*N\s*<\/span>/
  end

  test "tone: solid with white icon of 11px" do
    assigns = %{}
    html = rendered_to_string(~H|<.entity_square tone="blue" icon="building" />|)

    assert html =~ "bg-tone-blue-solid"
    assert html =~ "text-white"
    assert html =~ "[&amp;_svg]:size-[11px]"
    assert html =~ "<svg"
    refute html =~ "bg-ink"
  end

  test "class and rest" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.entity_square class="ml-2" id="sq" aria-hidden="true">SG</.entity_square>|
      )

    assert html =~ "ml-2"
    assert html =~ ~s(id="sq")
  end
end
