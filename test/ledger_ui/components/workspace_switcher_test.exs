defmodule LedgerUI.Components.WorkspaceSwitcherTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "button with the black logo, the name, the updown chevron and the avatar" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.workspace_switcher name="DevAction" initials="AN" phx-click="open" locale="pt_BR" />
      """)

    assert html =~ ~r/<button[^>]*aria-haspopup="menu"[^>]*font-semibold[^>]*text-sm/
    assert html =~ ~s(title="Trocar de workspace")

    assert html =~
             ~r/workspace-logo[^>]*rounded-\[7px\][^>]*bg-inverse[^>]*text-on-inverse[^>]*size-6/

    assert html =~ ~s(data-icon="layers")
    assert html =~ "DevAction"
    assert html =~ ~s(data-icon="updown")
    assert html =~ ~r/size-5[^>]*rounded-\[5px\][^>]*>AN</
    assert html =~ ~s(phx-click="open")
  end

  test "slots replace the logo and the avatar; no avatar without initials" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.workspace_switcher name="X">
        <:logo>LOGO</:logo><:avatar>AVA</:avatar>
      </.workspace_switcher>
      """)

    assert html =~ "LOGO" and html =~ "AVA"
    refute html =~ "data-icon=\"layers\""

    refute rendered_to_string(~H|<.workspace_switcher name="X" />|) =~ "workspace-avatar"
  end

  test "variant card is the head of the sidebar card: 22px logo, 14.5px name, chevron-down" do
    assigns = %{}

    html = rendered_to_string(~H|<.workspace_switcher name="X" variant="card" />|)
    assert html =~ "size-[22px]"
    assert html =~ "text-[14.5px]"
    assert html =~ ~s(data-icon="chevron-down")
    refute html =~ ~s(data-icon="updown")
    refute html =~ "pb-2.5"

    assert rendered_to_string(~H|<.workspace_switcher name="X" variant="card" chevron={nil} />|) =~
             ~r/^(?!.*data-icon="chevron-down")/s
  end
end
