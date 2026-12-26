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

  defp two(assigns) do
    ~H"""
    <.kpi_card id="a" label="Margem" value="1" spark={[1, 2, 3]}>
      <:back>
        <.kpi_back_item label="x">y</.kpi_back_item>
      </:back>
    </.kpi_card>
    <.kpi_card id="b" label="Margem" value="1" spark={[1, 2, 3]}>
      <:back>
        <.kpi_back_item label="x">y</.kpi_back_item>
      </:back>
    </.kpi_card>
    """
  end

  test "every class of the flip parts is a literal token in the source (Tailwind reads the text)" do
    html = rendered_to_string(card(%{id: "m", locale: "en", __changed__: nil}))
    src = File.read!("lib/ledger_ui/components/kpi_card.ex")

    classes =
      for part <- ~w(kpi-flip kpi-flip-inner kpi-front kpi-back),
          [_, cls] <-
            (Regex.scan(~r/data-part="#{part}"[^>]*?class="([^"]*)"/, html) ++
               Regex.scan(~r/class="([^"]*)"[^>]*?data-part="#{part}"/, html))
            |> Enum.map(fn [a, b] -> [a, b] end),
          c <- String.split(cls),
          c != "extra",
          do: c

    assert classes != []
    assert "motion-reduce:group-hover/flip:opacity-0" in classes

    missing =
      Enum.reject(Enum.uniq(classes), fn c ->
        Regex.match?(~r/(?<![^\s"])#{Regex.escape(c)}(?![^\s"])/, src)
      end)

    assert missing == []
  end

  test "enter with :back puts the entrance attributes on the wrapper only" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.kpi_card id="m" enter={2} label="L" value="1" style="color:red">
        <:back>
          <.kpi_back_item label="x">y</.kpi_back_item>
        </:back>
      </.kpi_card>
      """)

    assert length(Regex.scan(~r/data-lu-enter/, html)) == 1
    assert length(Regex.scan(~r/phx-hook="LedgerUI.Enter"/, html)) == 1
    assert length(Regex.scan(~r/style="--i: 2; color:red"/, html)) == 1
    assert length(Regex.scan(~r/id="m"/, html)) == 1
    assert html =~ ~r/<div[^>]*id="m"[^>]*data-lu-enter|<div[^>]*data-lu-enter[^>]*id="m"/
  end

  test "enter without id still raises with :back" do
    assigns = %{}

    assert_raise ArgumentError, ~r/enter. needs an .id./, fn ->
      rendered_to_string(~H"""
      <.kpi_card enter={0} label="L" value="1">
        <:back>
          <.kpi_back_item label="x">y</.kpi_back_item>
        </:back>
      </.kpi_card>
      """)
    end
  end

  test "two cards with :back and the same label/value get distinct sparkline ids" do
    html = rendered_to_string(two(%{__changed__: nil}))
    assert html =~ ~s(id="a-spark")
    assert html =~ ~s(id="b-spark")

    ids = Regex.scan(~r/\sid="([^"]+)"/, html) |> Enum.map(&List.last/1)
    assert ids == Enum.uniq(ids)
  end
end
