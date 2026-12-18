defmodule LedgerUI.Components.ActivityFeedTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "a named ul of items with a divider and 10px of padding" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.activity_feed locale="pt_BR">
        <.activity_item avatar_name="Fernando Pinto" time="12 min">
          <b>Fernando Pinto</b> comentou em <b>Revisão do pipeline Q4</b>
        </.activity_item>
      </.activity_feed>
      """)

    assert html =~ ~r/<ul[^>]*aria-label="Atividade recente"/
    assert html =~ ~r/<li[^>]*gap-2.5 py-2.5 border-b border-line/
    assert html =~ "[&_b]:font-medium [&_b]:text-ink"
    assert html =~ "text-[12.5px] leading-[18px] text-muted"
    assert html =~ "<b>Fernando Pinto</b>"
    assert html =~ "· 12 min"
  end

  test "quote and tags" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.activity_item avatar_name="Carlos André">
        moveu para Proposta
        <:quote>Podemos fechar juntos?</:quote>
        <:tags>TAGS</:tags>
      </.activity_item>
      """)

    assert html =~
             ~r/activity-item-quote[^>]*rounded-md bg-tray\/60[^>]*inset-ring-line-strong\/50[^>]*>\s*Podemos fechar juntos\?/

    assert html =~ ~r/activity-item-tags[^>]*flex-wrap[^>]*>\s*TAGS/
    refute html =~ "· "
  end

  test "no quote, tags or time: none of their parts; divider={false}; avatar slot" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.activity_item divider={false}><:avatar>AV</:avatar>x</.activity_item>|
      )

    refute html =~ "activity-item-quote"
    refute html =~ "activity-item-tags"
    refute html =~ "border-b"
    assert html =~ "AV"
  end
end
