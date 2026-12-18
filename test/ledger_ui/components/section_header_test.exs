defmodule LedgerUI.Components.SectionHeaderTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]
  import LedgerUI.DiffCase

  test "title, counter, meta and the action link with an arrow" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.section_header title="Pipeline" count={7} action_label="Ver todos" navigate="/deals">
        <:meta><b>R$ 171 mil</b> em aberto</:meta>
      </.section_header>
      """)

    assert html =~ ~r/<h2[^>]*text-sm[^>]*font-medium[^>]*>Pipeline<\/h2>/
    assert html =~ ~s(data-part="counter")
    assert html =~ ">7</span>"
    assert html =~ "[&_b]:text-ink"
    assert html =~ "<b>R$ 171 mil</b> em aberto"
    assert html =~ ~r/<a [^>]*href="\/deals"[^>]*>Ver todos<svg/
    assert html =~ ~s(data-icon="arrow-right")
    assert html =~ "min-h-10"
    assert html =~ "ml-auto"
  end

  test "only the title renders no counter, meta or action" do
    assigns = %{}
    html = rendered_to_string(~H|<.section_header title="Atividade recente" />|)

    refute html =~ "counter"
    refute html =~ "section-header-meta"
    refute html =~ "section-header-action"
  end

  test "zero is a count; on_action makes a button; actions replaces the link" do
    assigns = %{}
    assert rendered_to_string(~H|<.section_header title="x" count={0} />|) =~ ">0</span>"

    btn =
      rendered_to_string(~H|<.section_header title="x" action_label="Ver" on_action="more" />|)

    assert btn =~ ~r/<button[^>]*phx-click="more"/
    refute btn =~ "<a "

    custom = rendered_to_string(~H|<.section_header title="x">
  <:actions>OK</:actions>
</.section_header>|)
    assert custom =~ "OK"
    refute custom =~ "<button"
  end

  test "level" do
    assigns = %{}
    assert rendered_to_string(~H|<.section_header title="x" level="h3" />|) =~ "<h3"
    assert rendered_to_string(~H|<.section_header title="x" level="h4" />|) =~ "<h4"
  end

  test "diffs: a new count or meta changes only itself" do
    each_source(
      &LedgerUI.Components.SectionHeader.section_header/1,
      %{title: "T", count: 1},
      count: 2,
      title: "U"
    )
  end
end
