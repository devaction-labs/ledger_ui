defmodule LedgerUI.Components.ProfileCardTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "the mark with an icon is the accent box of 36px" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.profile_card name="Lumora, Inc" subtitle="Infraestrutura financeira" icon="building" />|
      )

    assert html =~ "size-9"
    assert html =~ "rounded-md bg-accent-500 text-white"
    assert html =~ ~s(data-icon="building")
    assert html =~ "text-[13.5px] leading-5 font-medium text-ink"
    assert html =~ "Lumora, Inc"
    assert html =~ "Infraestrutura financeira"
    assert html =~ "text-[12.5px]"
    refute html =~ "border-line-strong"
  end

  test "an avatar replaces the icon and the slot replaces both" do
    assigns = %{}

    avatar =
      rendered_to_string(
        ~H|<.profile_card name="Michael" avatar_name="Michael Ekström" icon="building" />|
      )

    assert avatar =~ ~s(data-part="avatar")
    refute avatar =~ "profile-card-mark"

    slot =
      rendered_to_string(~H"""
      <.profile_card name="X" icon="building" avatar_name="Y">
        <:mark>MARCA</:mark>
      </.profile_card>
      """)

    assert slot =~ "MARCA"
    refute slot =~ ~s(data-part="avatar")
  end

  test "bordered, actions and the paragraph" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.profile_card name="Equipe" bordered>
        <:actions>ABRIR</:actions>
        Fala com os clientes Enterprise.
      </.profile_card>
      """)

    assert html =~ "rounded-lg border border-line-strong bg-panel p-3"
    assert html =~ "ABRIR"
    assert html =~ "Fala com os clientes Enterprise."
    refute html =~ "profile-card-mark"
  end

  test "align center is the centred sheet with badge, actions row, corner and a free area" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.profile_card align="center" name="Elias Brandt" subtitle="@elias" avatar_name="Elias Brandt">
        <:corner>EDIT</:corner>
        <:badge>ONLINE</:badge>
        <:actions>MSG</:actions>
        <div>MINI</div>
      </.profile_card>
      """)

    assert html =~ ~s(data-align="center")
    assert html =~ "items-center"
    assert html =~ "rounded-lg border border-line-strong bg-panel p-4 pt-10"
    assert html =~ "text-[17px] leading-6 font-semibold"
    assert html =~ "profile-card-corner"
    assert html =~ "ONLINE"
    assert html =~ "profile-card-actions"
    assert html =~ "MINI"
    refute html =~ "<p"
  end
end
