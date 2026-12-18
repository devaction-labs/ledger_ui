defmodule LedgerUI.Components.ComposerTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "a 44px form with a 12px corner, avatar and the input with the localized placeholder" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.composer name="update" avatar_name="Alex Nogueira" on_submit="post" locale="pt_BR" />
      """)

    for c <- [
          "<form",
          "h-11",
          "rounded-[12px]",
          "border-line-strong",
          "focus-within:border-focus-ring",
          ~s(phx-submit="post")
        ],
        do: assert(html =~ c)

    assert html =~ ~s(placeholder="Publicar uma atualização…")
    assert html =~ ~s(aria-label="Escrever uma atualização")
    assert html =~ ~s(name="update")
    assert html =~ "data-part=\"avatar\"" or html =~ "AN"
  end

  test "english, custom placeholder, value and actions" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.composer value="Olá" placeholder="Diga algo" on_change="draft">
        <:actions>PUBLICAR</:actions>
      </.composer>
      """)

    assert html =~ ~s(placeholder="Diga algo")
    assert html =~ ~s(value="Olá")
    assert html =~ ~s(phx-change="draft")
    assert html =~ "PUBLICAR"
    assert rendered_to_string(~H|<.composer locale="en" />|) =~ ~s(placeholder="Post an update…")
  end

  test "the avatar slot replaces the avatar attrs; no avatar without either" do
    assigns = %{}
    html = rendered_to_string(~H|<.composer avatar_name="X Y">
  <:avatar>MY-AVATAR</:avatar>
</.composer>|)
    assert html =~ "MY-AVATAR"
    refute html =~ ">XY<"
    refute rendered_to_string(~H|<.composer />|) =~ "avatar"
  end
end
