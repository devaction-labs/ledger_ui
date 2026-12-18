defmodule LedgerUI.Components.ThemeCardsTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "190px radio cards with a thumbnail, the chosen one marked" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.theme_cards name="theme" value="light" label="Tema">
        <:option value="system" label="Preferência do sistema" />
        <:option value="light" label="Claro" theme="light" />
        <:option value="dark" label="Escuro" theme="dark" />
      </.theme_cards>
      """)

    assert html =~ ~s(role="radiogroup")
    assert length(Regex.scan(~r/type="radio"/, html)) == 3
    assert html =~ ~r/value="light"[^>]*checked/
    refute html =~ ~r/value="dark"[^>]*checked/
    assert html =~ "w-[190px]"
    assert html =~ "h-[104px]"
    assert html =~ "rounded-[12px]"
    assert html =~ "group-has-[:checked]/card:border-accent-500"
    assert html =~ ~s(data-theme="dark")
    assert html =~ "theme-card-check"
    assert html =~ ~s(data-icon="check")
    assert html =~ "Preferência do sistema"
  end

  test "an option without theme follows the page; disabled" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.theme_cards name="d">
        <:option value="a" label="Padrão" />
        <:option value="b" label="Compacta" disabled />
      </.theme_cards>
      """)

    refute html =~ "data-theme"
    assert html =~ ~r/disabled/
  end
end
