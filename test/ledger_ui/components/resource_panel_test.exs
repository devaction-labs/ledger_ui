defmodule LedgerUI.Components.ResourcePanelTest do
  # `resource_panel/1` is a wrapper of `sidebar format="card"`: it draws no part of its own.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "items, children, sections and a coloured square are the parts of the sidebar card" do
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

    assert html =~ ~r/<div data-part="resource-panel"[^>]*w-\(--lu-panel-w,250px\)/
    assert html =~ ~r/<aside[^>]*aria-label="Painel de recursos"[^>]*data-lu-format="card"/
    assert html =~ "rounded-xl"
    assert html =~ ~r/aria-current="page"[^>]*h-\[30px\][^>]*/ or html =~ "bg-ink/5"
    assert html =~ "text-ink/75"
    assert html =~ ~r/<a [^>]*href="\/d"/
    assert html =~ ">12</span>"
    # the sub is the child of the item before it, always open
    assert html =~ ~r/data-part="sidebar-item-child-link"[^>]*>\s*Visão geral/
    assert html =~ "h-7 pl-[34px]"
    assert html =~ "uppercase"
    assert html =~ ~s(aria-label="Buscar")
    assert html =~ ~s(aria-label="Adicionar")
    assert html =~ ~r/<button[^>]*phx-click="s"/
    assert html =~ ~s(data-part="entity-square")
    assert html =~ "bg-tone-blue-solid"
    assert html =~ ~r/<button [^>]*phx-click="open"/
    assert html =~ ">/</span>"
    assert html =~ "border-dashed"
    assert html =~ "Experimente a IA"
    # no part of its own
    refute html =~ "resource-section"
    refute html =~ "resource-item"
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

  test "top slot under the head; an item with footer goes to the foot, before the footer slot" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.resource_panel title="R">
        <:top>CAMPO</:top>
        <:item label="Tudo" />
        <:item label="Importar arquivos" icon="upload" footer />
        <:footer>RODAPE</:footer>
      </.resource_panel>
      """)

    {top, _} = :binary.match(html, "CAMPO")
    {all, _} = :binary.match(html, "Tudo")
    {imp, _} = :binary.match(html, "Importar arquivos")
    {foot, _} = :binary.match(html, "RODAPE")
    assert top < all and all < imp and imp < foot
    assert html =~ "sidebar-card-foot"
  end
end
