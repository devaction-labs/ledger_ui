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
    assert root =~ "rounded-xl border border-line-card/70 bg-panel"
    refute root =~ "shadow"
    refute root =~ "data-lu-shortcut"
    assert root =~ ~s(data-lu-persist="false")
    refute root =~ "data-collapsed"
  end

  test "the item is 30px radius 8 13.5/500 ink 75%; the active one is ink 5%" do
    html = render_card()
    assert html =~ "h-[30px] font-medium"
    assert html =~ "h-[30px] font-normal"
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
    assert html =~ "text-[14.5px]"
    assert html =~ "font-semibold"
    # the mark is the `workspace_switcher` (variant card), not a part of its own
    assert html =~ ~s(data-part="workspace-switcher")
    assert html =~ ~s(data-icon="chevron-down")
  end

  test "the brand is a button when it has a click; the collapse button is beside it" do
    assigns = %{brand: %{name: "DevAction", click: "workspaces", collapse: %{click: "fold"}}}

    html =
      rendered_to_string(~H|<.sidebar id="nav" format="card" nav={[]} brand={@brand} />|)

    assert html =~ ~r/<button[^>]*data-part="workspace-switcher"[^>]*phx-click="workspaces"/
    assert html =~ ~r/data-part="sidebar-card-collapse"[^>]*>\s*<button[^>]*phx-click="fold"/
    assert html =~ ~s(data-icon="sidebar")
    assert html =~ ~s(aria-label="Collapse")
  end

  test "the head accepts a brand_mark slot in place of the switcher" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.sidebar format="card" nav={[]}>
        <:brand_mark>MINHA MARCA</:brand_mark>
      </.sidebar>
      """)

    assert html =~ "MINHA MARCA"
    refute html =~ "workspace-switcher"
  end

  test "keep_open: a group and a parent stay open when another group holds the active item" do
    nav = [
      %{
        group: "Workspace",
        items: [%{label: "Analytics", navigate: "/a", active: true, icon: "chart"}]
      },
      %{
        group: "Contas",
        keep_open: true,
        items: [
          %{
            label: "Signetum",
            navigate: "/s",
            keep_open: true,
            children: [%{label: "Onboarding", navigate: "/s/o"}]
          }
        ]
      },
      %{group: "Outros", open: true, items: [%{label: "Z", navigate: "/z"}]}
    ]

    doc = LazyHTML.from_fragment(render_card(%{nav: nav}))

    open = fn key ->
      LazyHTML.query(doc, ~s([data-lu-sb-group="#{key}"])) |> LazyHTML.attribute("aria-expanded")
    end

    assert open.("Workspace") == ["true"]
    assert open.("Contas") == ["true"]
    # without keep_open the exclusive opening closes it
    assert open.("Outros") == ["false"]

    assert LazyHTML.query(doc, ~s([data-lu-sb-parent="Signetum"]))
           |> LazyHTML.attribute("aria-expanded") == ["true"]
  end

  test "an item can have actions beside its chevron (outside the link)" do
    nav = [
      %{
        label: "Tarefas",
        icon: "list",
        navigate: "/t",
        actions: [%{icon: "plus", label: "Nova tarefa", click: "new_task"}],
        children: [%{label: "Kanban", navigate: "/t/k"}]
      },
      %{
        label: "Minhas tarefas",
        icon: "check-circle",
        navigate: "/m",
        actions: [%{icon: "plus", label: "Nova", click: "new"}]
      },
      %{label: "Notas", icon: "file", navigate: "/n"}
    ]

    doc = LazyHTML.from_fragment(render_card(%{nav: nav}))
    assert LazyHTML.query(doc, "[data-part=sidebar-item-row]") |> Enum.count() == 2
    assert LazyHTML.query(doc, "[data-part=sidebar-item-row] a button") |> Enum.count() == 0

    assert LazyHTML.query(doc, "[data-part=sidebar-item-actions] button[phx-click=new_task]")
           |> Enum.count() == 1

    html = LazyHTML.to_html(doc)
    # the item with the chevron makes room for it
    assert html =~ "pr-14"
    assert html =~ "right-7"
    assert html =~ "right-2"
  end

  test "a separator in the nav is a hairline edge to edge" do
    html =
      render_card(%{
        nav: [%{label: "A", navigate: "/a"}, :separator, %{label: "B", navigate: "/b"}]
      })

    assert html =~ ~r/data-part="sidebar-entries-separator"[^>]*-mx-3[^>]*h-px[^>]*bg-line/
  end

  test "an item with click and no destination is a button, not a link" do
    html = render_card(%{nav: [%{label: "A", click: "go_a"}]})

    [tag] = Regex.run(~r/<button [^>]*data-part="sidebar-item-link"[^>]*>/, html)
    assert tag =~ ~s(type="button")
    assert tag =~ ~s(phx-click="go_a")

    refute html =~ ~r/<a [^>]*data-part="sidebar-item-link"/
  end

  test "an item with a destination stays a link, even with click" do
    html = render_card(%{nav: [%{label: "A", navigate: "/a", click: "go_a"}]})
    assert html =~ ~r/<a [^>]*data-part="sidebar-item-link"/
  end

  test "the command button of the card carries the command icon (the cmd of the canvas)" do
    html = render_card(%{search: %{label: "Comando", kbd: "/", click: "open"}})
    assert html =~ ~r/data-part="command-trigger".*?data-icon="command"/s
  end

  test "upgrade_card and the plan card share the dashed card" do
    assigns = %{}

    card =
      rendered_to_string(~H|<.upgrade_card title="IA" action="Upgrade">Texto</.upgrade_card>|)

    assert card =~ "border-dashed"
    assert card =~ "Upgrade"
    plan = render_card()
    assert plan =~ "border-dashed"
    assert plan =~ "rounded-md"
  end

  test "no glass, no hex" do
    html = render_card()
    refute html =~ "glass"
    refute html =~ ~r/#[0-9a-fA-F]{3,6}\b/
  end

  describe "upgrade_card as the assistant card" do
    test "default HTML keeps the sparkles icon, the accent button, w-fit and no meta line" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.upgrade_card title="IA" action="Upgrade">Texto</.upgrade_card>|)

      assert html =~ ~s(data-icon="sparkles")
      assert html =~ "w-fit"
      refute html =~ "upgrade-card-meta"
      refute html =~ ~r/<button[^>]*\sdisabled[\s>=]/
      refute html =~ ~r/<button[^>]*\stitle=/
    end

    test "icon, meta line, mono button, disabled and title" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.upgrade_card
          title="Assistente Nexus"
          icon="bell"
          action="Abrir assistente"
          action_color="mono"
          action_block
          action_disabled
          action_title="Em breve"
        >
          Nenhuma sugestão nova hoje
          <:meta>Agente Nexus</:meta>
        </.upgrade_card>
        """)

      assert html =~ ~s(data-icon="bell")
      refute html =~ ~s(data-icon="sparkles")
      assert html =~ "Nenhuma sugestão nova hoje"
      assert html =~ ~r/data-part="upgrade-card-meta"[^>]*>Agente Nexus</
      assert html =~ "text-muted"
      # the dark (inverse) button, disabled, with the title, full width
      assert html =~ "bg-inverse text-on-inverse"
      assert html =~ ~r/<button[^>]*\sdisabled[\s>=]/
      assert html =~ ~s(title="Em breve")
      assert html =~ "w-full"
      refute html =~ "w-fit"
      refute html =~ "bg-accent"
    end

    test "only tokens" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.upgrade_card title="A" action="Abrir" action_color="mono">
  x<:meta>y</:meta>
</.upgrade_card>|)

      refute html =~ ~r/#[0-9a-fA-F]{3,6}\b/
      refute html =~ ~r/[\s"]lu-/
    end
  end

  describe "upgrade_card variant=assistant" do
    defp assistant do
      assigns = %{}

      rendered_to_string(~H"""
      <.upgrade_card
        variant="assistant"
        title="Assistente Nexus"
        action="Abrir assistente"
        action_color="mono"
        action_disabled
        action_title="Em breve"
        time="agora"
      >
        Nenhuma sugestão nova hoje
        <:meta>Agente Nexus</:meta>
      </.upgrade_card>
      """)
    end

    test "centered icon box, title and text, footer with meta and time inside the dashed box" do
      html = assistant()
      assert html =~ "border-dashed"
      assert html =~ ~r/data-part="upgrade-card-icon"[^>]*class="[^"]*bg-sunken/
      assert html =~ "text-center"
      assert html =~ "Assistente Nexus"
      assert html =~ ~r/data-part="upgrade-card-footer"[^>]*border-t border-line/
      assert html =~ ~r/data-part="upgrade-card-meta"[^>]*>Agente Nexus</
      assert html =~ ~r/data-part="upgrade-card-time"[^>]*>agora</
      assert html =~ "Nenhuma sugestão nova hoje"
    end

    test "the button is outside the dashed box, with icon, disabled and title" do
      html = assistant()
      [inside, outside] = String.split(html, "<button", parts: 2)
      assert inside =~ "border-dashed"

      # the dashed box (and the outer wrapper still open) before the button: one div more than closings
      assert length(String.split(inside, "<div")) - length(String.split(inside, "</div>")) == 1
      assert outside =~ ~s(data-icon="arrow-up-right")
      assert outside =~ "bg-inverse text-on-inverse"
      assert outside =~ " disabled"
      assert outside =~ ~s(title="Em breve")
      assert outside =~ "w-full"
    end

    test "default variant is unchanged and only tokens" do
      html = assistant()
      refute html =~ ~r/#[0-9a-fA-F]{3,6}\b/
      assigns = %{}

      default =
        rendered_to_string(~H|<.upgrade_card title="IA" action="Upgrade">Texto</.upgrade_card>|)

      refute default =~ "upgrade-card-box"
      refute default =~ "arrow-up-right"
    end
  end
end
