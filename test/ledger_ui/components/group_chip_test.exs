defmodule LedgerUI.Components.GroupChipTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "32px chip with a 9px corner, 15px icon, tone fill, counter and action" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.group_chip tone="blue" icon="check-circle" count={4}>
        Em revisão
        <:action><.icon name="plus" size="sm" /></:action>
      </.group_chip>
      """)

    for c <- [
          "h-8",
          "rounded-[9px]",
          "[&amp;_svg]:size-[15px]",
          "bg-tone-blue-solid/25 text-tone-blue-fg",
          "pr-3.5 pl-2",
          "text-sm"
        ],
        do: assert(html =~ c)

    assert html =~ ~s(data-icon="check-circle")
    assert html =~ "Em revisão"
    assert html =~ ">4</span>"
    assert html =~ ~s(data-part="group-chip-action")
    assert html =~ "mt-3.5 mb-1"
  end

  test "every tone has its own classes; default is gray" do
    assigns = %{}

    for t <- ~w(blue green yellow orange violet cyan red gray) do
      assigns = %{t: t}
      html = rendered_to_string(~H|<.group_chip tone={@t}>x</.group_chip>|)
      assert html =~ "bg-tone-#{t}-solid/25 text-tone-#{t}-fg"
    end

    assert rendered_to_string(~H|<.group_chip>x</.group_chip>|) =~ "bg-tone-gray-solid/25"
  end

  test "without icon, count, action; spaced={false} drops the margin" do
    assigns = %{}
    html = rendered_to_string(~H|<.group_chip spaced={false}>Fixadas</.group_chip>|)

    refute html =~ "data-icon"
    refute html =~ ~s(data-part="counter")
    refute html =~ "group-chip-action"
    refute html =~ "mt-3.5"
  end
end
