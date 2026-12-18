defmodule LedgerUI.Components.SidebarCardTest do
  # `sidebar format="card"`: the Panelo card of `shell layout="aurora"`.
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Sidebar

  @nav [
    %{label: "Visão geral", icon: "home", navigate: "/", active: true},
    %{label: "Notificações", icon: "bell", navigate: "/avisos", count: 3},
    %{
      group: "Workspace",
      actions: [
        %{icon: "more-h", label: "Mais opções", click: "workspace_menu"},
        %{icon: "plus", label: "Adicionar", navigate: "/novo"}
      ],
      items: [
        %{
          label: "Analytics",
          icon: "chart",
          navigate: "/analytics",
          children: [
            %{label: "Vendas", navigate: "/analytics/vendas", active: true},
            %{label: "Atividade", navigate: "/analytics/atividade"}
          ]
        }
      ]
    },
    %{
      group: "Contas",
      items: [
        %{
          label: "Signetum",
          icon: "building",
          color: "blue",
          navigate: "/contas/signetum",
          children: [
            %{label: "Onboarding", meta: "R$ 24 mil", navigate: "/contas/signetum/onboarding"}
          ]
        },
        %{label: "Bruna Modas", icon: "building", color: "green", navigate: "/contas/bruna"}
      ]
    }
  ]

  defp render_card(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          nav: @nav,
          search: %{label: "Comando", kbd: "/", click: "palette"},
          plan: %{name: "Plano Pro", text: "62% do limite", value: 62}
        },
        extra
      )

    rendered_to_string(~H|<.sidebar
  id="nav"
  format="card"
  nav={@nav}
  search={@search}
  plan={@plan}
  brand={%{name: "DevAction CRM", mark: true}}
/>|)
  end

  test "the root is the card: radius 18, line-strong border, bg-panel, no shadow, never collapsed" do
    html = render_card()
    [root] = Regex.run(~r/<aside[^>]*>/, html)

    assert root =~ ~s(data-lu-format="card")
    assert root =~ "rounded-xl border border-line-strong/70 bg-panel"
    refute root =~ "shadow"
    refute root =~ "data-lu-shortcut"
    assert root =~ ~s(data-lu-persist="false")
    refute root =~ "data-collapsed"
  end

  test "the item is 30px radius 8 13.5/500 ink 75%; the active one is ink 5%" do
    html = render_card()
    assert html =~ "h-[30px] font-medium"
    assert html =~ "rounded-sm"
    assert html =~ "text-[13.5px]"
    assert html =~ "text-ink/75"
    assert html =~ ~r/bg-ink\/5 text-ink[^"]*"[^>]*aria-current="page"|aria-current="page"/
  end

  test "the sub item is 28px, indented 34px and muted" do
    html = render_card()
    [sub] = Regex.run(~r/<a[^>]*data-part="sidebar-item-child-link"[^>]*>\s*Atividade/, html)
    assert sub =~ "h-7 pl-[34px] font-normal"
    assert sub =~ "text-ink/60"
  end

  test "the section label is 11px uppercase .06em muted, with the actions at the end" do
    html = render_card()
    assert html =~ ~s(data-part="sidebar-section-label")
    assert html =~ "text-[11px] font-medium tracking-[.06em] text-muted/80 uppercase"
    assert html =~ ~s(data-part="sidebar-section-actions")
    assert html =~ ~s(aria-label="Mais opções")
    assert html =~ ~s(aria-label="Adicionar")
    # a click is a button, a destination a link
    assert html =~
             ~r/<button[^>]*data-part="sidebar-section-action"[^>]*phx-click="workspace_menu"/

    assert html =~ ~r/<a[^>]*data-part="sidebar-section-action"[^>]*href="\/novo"/
    assert html =~ ~s(data-icon="more-h")
    assert html =~ ~s(data-icon="plus")
  end

  test "the actions are outside the element that toggles the group" do
    html = render_card()
    doc = LazyHTML.from_fragment(html)
    assert LazyHTML.query(doc, "[data-lu-sb-group]") |> Enum.count() == 2

    assert LazyHTML.query(doc, "[data-lu-sb-group] [data-part=sidebar-section-action]")
           |> Enum.count() == 0

    assert LazyHTML.query(
             doc,
             "[data-part=sidebar-section-label] [data-part=sidebar-section-action]"
           )
           |> Enum.count() == 2
  end

  test "a group without actions draws none" do
    html = render_card(%{nav: [%{group: "Contas", items: [%{label: "A", navigate: "/a"}]}]})
    refute html =~ "sidebar-section-actions"
  end

  test "an account item has the 20px tone square (entity_square)" do
    html = render_card()
    assert html =~ ~s(data-part="sidebar-item-square")
    assert html =~ "size-5"
    assert html =~ "rounded-[5px]"
    assert html =~ "bg-tone-blue-solid"
    assert html =~ "bg-tone-green-solid"
    refute html =~ "background:#"
  end

  test "the count is the 12.5px muted text at the end" do
    html = render_card()
    assert html =~ ~r/data-part="sidebar-item-count"[^>]*>3<\/span>/
    assert html =~ "text-[12.5px]"
  end

  test "the sub item meta is the dotted subtle amount" do
    html = render_card()
    assert html =~ ~s(data-part="sidebar-item-meta")
    assert html =~ "R$ 24 mil"
    assert html =~ "underline decoration-dotted"
  end

  test "the command button and the plan card at the foot" do
    html = render_card()
    assert html =~ ~s(data-part="sidebar-card-command")
    assert html =~ "Comando"
    assert html =~ ~s(phx-click="palette")
    assert html =~ "h-8"
    assert html =~ "rounded-[9px]"
    assert html =~ ~s(data-part="sidebar-card-plan")
    assert html =~ "Plano Pro · 62% do limite"
    assert html =~ ~s(aria-valuenow="62")
    assert html =~ "width:62%"
    assert html =~ "h-1 "
  end

  test "no search and no plan: neither is drawn" do
    html = render_card(%{search: nil, plan: nil})
    refute html =~ "sidebar-card-command"
    refute html =~ "sidebar-card-plan"
  end

  test "the command label follows the locale" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.sidebar format="card" nav={[]} search={%{click: "p"}} locale="pt_BR" />|
      )

    assert html =~ "Comando"

    html =
      rendered_to_string(
        ~H|<.sidebar format="card" nav={[]} search={%{click: "p"}} locale="en" />|
      )

    assert html =~ "Command"
  end

  test "the brand is a 22px inverse square with the name and a chevron" do
    html = render_card()
    assert html =~ "size-[22px]"
    assert html =~ "bg-inverse"
    assert html =~ "DevAction CRM"
    assert html =~ "text-[14.5px] font-semibold"
  end

  test "no glass, no hex" do
    html = render_card()
    refute html =~ "glass"
    refute html =~ ~r/#[0-9a-fA-F]{3,6}\b/
  end
end
