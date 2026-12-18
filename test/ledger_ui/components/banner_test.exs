defmodule LedgerUI.Components.BannerTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "card of 14px with the chip, the text, the example and the action" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.banner id="b" locale="pt_BR">
        <b>Assistente</b>
        responde sobre pipeline.
        <:example>“Quais negociações travaram?”</:example>
        <:action>PERGUNTAR</:action>
      </.banner>
      """)

    for c <- [
          "rounded-lg",
          "border-line-strong/70",
          "bg-panel",
          "min-h-12",
          "p-2",
          "[&amp;_b]:text-ink"
        ],
        do: assert(html =~ c)

    assert html =~
             ~r/banner-badge[^>]*bg-tone-violet-bg[^>]*>\s*<svg[^>]*data-icon="sparkles"[^>]*>.*Novo/s

    assert html =~ "<b>Assistente</b>"
    assert html =~ ~r/banner-example[^>]*bg-ink\/5[^>]*>“Quais/
    assert html =~ "PERGUNTAR"
    refute html =~ "banner-close"
  end

  test "badge and icon are optional; the chip text is localized" do
    assigns = %{}
    assert rendered_to_string(~H|<.banner badge="Beta" icon={nil}>x</.banner>|) =~ "Beta"
    refute rendered_to_string(~H|<.banner badge="Beta" icon={nil}>x</.banner>|) =~ "data-icon"
    refute rendered_to_string(~H|<.banner badge={nil}>x</.banner>|) =~ "banner-badge"
    assert rendered_to_string(~H|<.banner locale="en">x</.banner>|) =~ "New"
  end

  test "dismissible: hides in the browser with an id, runs on_dismiss otherwise" do
    assigns = %{}
    html = rendered_to_string(~H|<.banner id="nb" dismissible locale="pt_BR">x</.banner>|)
    assert html =~ ~s(aria-label="Fechar")
    assert html =~ ~r/phx-click="\[\[&quot;hide&quot;,[^"]*#nb/

    html =
      rendered_to_string(
        ~H|<.banner dismissible on_dismiss="close_banner" target="#x">x</.banner>|
      )

    assert html =~ ~s(phx-click="close_banner")
    assert html =~ ~s(phx-target="#x")
  end
end
