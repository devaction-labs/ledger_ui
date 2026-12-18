defmodule LedgerUI.Components.ResourcePanelTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "card with items, children, sections and a colored square" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.resource_panel title="Recursos" locale="pt_BR">
        <:item label="Tudo" icon="grid" active />
        <:item label="Domínios" icon="globe" navigate="/d" count={12} />
        <:item kind="sub" label="Visão geral" icon="list" />
        <:item kind="section" label="Espaços" on_search="s" on_add="a" />
        <:item label="Produto" icon="folder" tone="blue" on_click="open" />
        <:item label="Buscar" icon="search" kbd="/" />
        <:footer>
          <.upgrade_card title="Experimente a IA" action="Upgrade">Texto.</.upgrade_card>
        </:footer>
      </.resource_panel>
      """)

    assert html =~
             ~r/<nav[^>]*aria-label="Painel de recursos"[^>]*w-\(--lu-panel-w,250px\)[^>]*rounded-lg[^>]*border-line-strong[^>]*bg-panel[^>]*p-2/

    assert html =~ ~r/aria-current="page"[^>]*h-\[30px\][^>]*bg-ink\/5/ or html =~ "bg-ink/5"
    assert html =~ "text-ink/75"
    assert html =~ ~r/<a [^>]*href="\/d"/
    assert html =~ ">12</span>"
    assert html =~ "h-7 pl-[34px]"
    assert html =~ "text-ink/60"
    assert html =~ "uppercase"
    assert html =~ ~s(aria-label="Buscar")
    assert html =~ ~s(aria-label="Adicionar")
    assert html =~ "bg-tone-blue-solid"
    assert html =~ "size-5"
    assert html =~ ~r/<button[^>]*phx-click="open"/
    assert html =~ ">/</span>"
    assert html =~ "border-dashed"
    assert html =~ "Experimente a IA"
  end

  test "header slot and width" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.resource_panel width={230}>
        <:header>HEAD</:header><:item label="A" />
      </.resource_panel>
      """)

    assert html =~ "HEAD"
    assert html =~ ~s(style="--lu-panel-w:230px")
  end

  test "top slot under the head; an item with footer is pinned to the bottom" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.resource_panel title="R">
        <:top>CAMPO</:top>
        <:item label="Tudo" />
        <:item label="Importar arquivos" icon="upload" footer />
      </.resource_panel>
      """)

    assert html =~ "CAMPO"
    {top, _} = :binary.match(html, "CAMPO")
    {all, _} = :binary.match(html, "Tudo")
    {imp, _} = :binary.match(html, "Importar arquivos")
    {foot, _} = :binary.match(html, "resource-panel-footer")
    assert top < all and all < foot and foot < imp
    assert html =~ "mt-auto"
  end
end
