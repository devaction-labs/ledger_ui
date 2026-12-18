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

    assert html =~ ~r/<button[^>]*aria-haspopup="menu"[^>]*text-sm[^>]*font-semibold/
    assert html =~ ~s(title="Trocar de workspace")

    assert html =~
             ~r/workspace-logo[^>]*size-6[^>]*rounded-\[7px\][^>]*bg-inverse[^>]*text-on-inverse/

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
end
