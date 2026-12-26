defmodule LedgerUI.Components.KpiCardBackTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.KpiCard

  defp card(assigns) do
    ~H"""
    <.kpi_card id={@id} label="Margem média" value="21,4" unit="%" locale={@locale} class="extra">
      <:back source="Preço de venda − custo" updated_at="atualizado 09:40">
        <.kpi_back_item label="Por que está assim">Desconto acima da tabela.</.kpi_back_item>
        <.kpi_back_item label="O que fazer">Revisar a regra.</.kpi_back_item>
      </:back>
    </.kpi_card>
    """
  end

  test "without :back the card is the same as before" do
    assigns = %{}
    html = rendered_to_string(~H|<.kpi_card label="MRR" value="1" />|)
    refute html =~ "kpi-flip"
    refute html =~ "kpi-back"
  end

  test "with :back it wraps the card and draws the back" do
    html = rendered_to_string(card(%{id: "m", locale: "pt_BR", __changed__: nil}))

    assert html =~ ~s(data-part="kpi-flip")
    assert html =~ ~s(tabindex="0")
    assert html =~ ~s(aria-describedby="m-back")
    assert html =~ ~s(id="m-back")
    assert html =~ ~s(data-part="kpi-card")
    assert html =~ "Leitura do indicador"
    assert html =~ "Desconto acima da tabela."
    assert html =~ "Preço de venda − custo"
    assert html =~ "atualizado 09:40"
    assert html =~ "rotate-y-180"
    assert html =~ "motion-reduce:transform-none!"
    assert html =~ "extra"
    # the id and the class stay on the wrapper, not on the card inside it
    assert length(Regex.scan(~r/id="m"/, html)) == 1
  end

  test "keyboard, tap and Escape are JS commands, no round trip" do
    html = rendered_to_string(card(%{id: "m", locale: "en", __changed__: nil}))
    assert html =~ "data-flipped"
    assert html =~ ~s(phx-key="Escape")
    assert html =~ "data-front"
    assert html =~ "Reading"
  end

  test "derives a stable id for the back when the card has none" do
    a = rendered_to_string(card(%{id: nil, locale: "en", __changed__: nil}))
    b = rendered_to_string(card(%{id: nil, locale: "en", __changed__: nil}))
    [id] = Regex.run(~r/aria-describedby="(lu-kpi-back-\d+)"/, a, capture: :all_but_first)
    assert b =~ id
    assert a =~ ~s(id="#{id}")
  end
end
