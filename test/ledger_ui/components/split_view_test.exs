defmodule LedgerUI.Components.SplitViewTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "list, 1px divider and detail in a three-column grid" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.split_view list_label="Notas">
        <:list>LISTA</:list>
        <:bar>Fixada</:bar>
        DETALHE
      </.split_view>
      """)

    assert html =~ "grid-cols-[420px_1px_minmax(0,1fr)]"
    assert html =~ ~r/<section[^>]*aria-label="Notas"[^>]*>\s*LISTA/
    assert html =~ ~r/split-view-divider[^>]*aria-hidden="true"[^>]*bg-line/

    assert html =~
             ~r/<article[^>]*>.*split-view-bar[^>]*h-12[^>]*border-b border-line[^>]*>\s*Fixada.*DETALHE/s

    assert html =~ "min-w-0"
  end

  test "list_width, no bar, detail_only" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.split_view list_width="360" detail_only><:list>L</:list>D</.split_view>
      """)

    assert html =~ "grid-cols-[360px_1px_minmax(0,1fr)]"
    refute html =~ "split-view-bar"
    assert html =~ "max-md:hidden"
    assert html =~ ~r/split-view-list[^>]*max-md:hidden/
    refute html =~ ~r/split-view-detail[^>]*max-md:hidden/
  end

  test "the detail is the one hidden on narrow screens when the list is shown" do
    assigns = %{}
    html = rendered_to_string(~H|<.split_view><:list>L</:list>D</.split_view>|)
    assert html =~ ~r/split-view-detail[^>]*max-md:hidden/
    refute html =~ ~r/split-view-list[^>]*max-md:hidden/
  end
end
