defmodule LedgerUI.Components.CounterTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "a 24px box with the Panelo face" do
    assigns = %{}
    html = rendered_to_string(~H|<.counter>248</.counter>|)

    for c <- [
          "h-6 min-w-6",
          "rounded-sm",
          "bg-sunken",
          "text-[12.5px]",
          "text-muted",
          "tabular-nums"
        ],
        do: assert(html =~ c)

    assert html =~ ">248</span>"
  end

  test "value attr; the block wins" do
    assigns = %{}
    assert rendered_to_string(~H|<.counter value={7} />|) =~ ">7</span>"
    assert rendered_to_string(~H|<.counter value={7}>9</.counter>|) =~ ">9</span>"
  end

  test "class and rest" do
    assigns = %{}
    html = rendered_to_string(~H|<.counter class="ml-2" id="c" aria-live="polite">1</.counter>|)
    assert html =~ "ml-2"
    assert html =~ ~s(id="c")
    assert html =~ ~s(aria-live="polite")
  end
end
