defmodule LedgerUI.Components.ShellAuroraTest do
  # Phase 6 of the Aurora look: `shell/1` with `layout="aurora"` (rail | main | aside on `bg-app`).
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import LedgerUI.DiffCase
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  def page(assigns),
    do: ~H"""
    <.shell layout="aurora" id="app" tabs_id={@tabs_id} tab={@tab} aside_label={@aside_label}>
      <:rail>
        <.rail id="rail" current="/contatos">
          <:item path="/contatos" icon="users" label="Contatos" />
          <:item path="/funil" icon="home" label="Funil" />
        </.rail>
      </:rail>
      <:tabs :if={@with_tabs}>
        <.folder_tabs id="painel" active={@tab} on_change="tab">
          <:tab id="geral" label="Visao geral" />
          <:tab id="receita" label="Receita" />
        </.folder_tabs>
      </:tabs>
      <:aside :if={@with_aside}>
        <p>assistente</p>
      </:aside>
      <:topbar :if={@with_top}>
        <header>topo</header>
      </:topbar>
      <p>{@body}</p>
    </.shell>
    """

  @base %{
    tabs_id: nil,
    tab: nil,
    aside_label: nil,
    with_tabs: false,
    with_aside: false,
    with_top: false,
    body: "conteudo"
  }

  defp render(changes \\ %{}), do: rendered_to_string(page(Map.merge(@base, changes)))

  test "renders the rail, the panel and the page on the Aurora grid" do
    html = render()

    assert html =~ ~s(data-layout="aurora")
    assert html =~ "bg-app"
    assert html =~ "min-h-dvh"
    assert html =~ "gap-2.5"
    assert html =~ "p-2.5"
    assert html =~ "md:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)]"
    refute html =~ "lg:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)_440px]"
    assert html =~ ~s(data-part="rail")
    assert html =~ ~s(data-part="shell-panel")
    assert html =~ "conteudo"
  end

  test "without tabs the panel is r14 on the four corners, with a border and no shadow" do
    html = render()
    [panel] = Regex.run(~r/<div[^>]*data-part="shell-panel"[^>]*>/, html)

    assert panel =~ "rounded-lg"
    assert panel =~ "bg-page"
    assert panel =~ "border-line-card"
    refute panel =~ "shadow"
    refute panel =~ "rounded-tl-none"
    refute panel =~ "role="
    refute html =~ ~s(data-part="shell-tabs")
  end

  test "with tabs the panel loses its top-left corner and is the tabpanel" do
    html = render(%{with_tabs: true, tabs_id: "painel", tab: "geral"})
    [panel] = Regex.run(~r/<div[^>]*data-part="shell-panel"[^>]*>/, html)

    assert html =~ ~s(data-part="shell-tabs")
    assert html =~ ~s(role="tablist")
    assert panel =~ "rounded-tl-none"
    refute panel =~ "border-line"
    assert panel =~ ~s(role="tabpanel")
    assert panel =~ ~s(id="painel-panel")
    assert panel =~ ~s(aria-labelledby="painel-tab-geral")
    # the tab list comes before the panel
    assert :binary.match(html, "shell-tabs") < :binary.match(html, "shell-panel")
  end

  test "the aside is a 440px card column from lg; without it the grid has two columns" do
    with = render(%{with_aside: true, aside_label: "Assistente"})
    [aside] = Regex.run(~r/<aside[^>]*>/, with)

    assert with =~ "lg:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)_440px]"
    assert aside =~ "rounded-xl"
    assert aside =~ "bg-panel"
    assert aside =~ "border-line-card"
    refute aside =~ "backdrop-blur"
    assert aside =~ ~s(aria-label="Assistente")
    assert with =~ "assistente"

    without = render()
    refute without =~ "<aside"
    refute without =~ "440px"
  end

  test "the topbar goes above the panel, inside the column" do
    html = render(%{with_top: true})
    assert :binary.match(html, "topo") < :binary.match(html, "<main")
  end

  test "has one main and one navigation landmark (the rail's)" do
    html = render(%{with_tabs: true, tabs_id: "painel", tab: "geral", with_aside: true})

    assert length(Regex.scan(~r/<main[\s>]/, html)) == 1
    assert length(Regex.scan(~r/<nav[\s>]/, html)) == 1
    assert length(Regex.scan(~r/role="navigation"/, html)) == 0
  end

  test "the rail slot is required in this layout" do
    assigns = %{}

    assert_raise ArgumentError, ~r/:rail/, fn ->
      rendered_to_string(~H|<.shell layout="aurora">x</.shell>|)
    end
  end

  test "the preview variant draws the rail wireframe for aurora" do
    assigns = %{}
    html = rendered_to_string(~H|<.shell variant="preview" layout="aurora" />|)
    assert html =~ ~s(data-part="shell-wire-rail")
  end

  describe "change tracking" do
    @full %{@base | tabs_id: "painel", tab: "geral", with_tabs: true, with_aside: true}

    test "changing only the content does not resend the panel, the grid or the aside" do
      json = check(&page/1, @full, body: "outro")

      assert json =~ "outro"
      refute json =~ "rounded-tl-none"
      refute json =~ "min-h-dvh"
      refute json =~ "backdrop-blur"
      refute json =~ "assistente"
      refute json =~ "painel-panel"
    end

    test "each source of the derived values patches right" do
      each_source(&page/1, @full,
        tab: "receita",
        aside_label: "Detalhe",
        body: "novo"
      )

      each_source(&page/1, @base, tabs_id: "x", with_tabs: true, with_aside: true)
    end
  end

  # #173 (`panel_padded`) and #174 (`:tabs_end`)
  def page2(assigns),
    do: ~H"""
    <.shell
      layout="aurora"
      id="app"
      tabs_id={@tabs_id}
      tab={@tab}
      main_class={@main_class}
      panel_padded={@padded}
    >
      <:rail>
        <.rail id="rail" current="/contatos">
          <:item path="/contatos" icon="users" label="Contatos" />
        </.rail>
      </:rail>
      <:tabs :if={@with_tabs}>
        <.folder_tabs id="painel" active={@tab} on_change="tab">
          <:tab id="geral" label="Visao geral" />
          <:tab id="receita" label="Receita" />
        </.folder_tabs>
      </:tabs>
      <:tabs_end :if={@with_end}>
        <button type="button">{@tool}</button>
      </:tabs_end>
      <p>{@body}</p>
    </.shell>
    """

  @base2 %{
    tabs_id: nil,
    tab: nil,
    main_class: nil,
    padded: true,
    with_tabs: false,
    with_end: false,
    tool: "busca",
    body: "conteudo"
  }

  defp render2(changes \\ %{}), do: rendered_to_string(page2(Map.merge(@base2, changes)))
  defp panel_tag(html), do: hd(Regex.run(~r/<div[^>]*data-part="shell-panel"[^>]*>/, html))
  defp main_to_panel(html), do: hd(Regex.run(~r/<main.*?data-part="shell-panel"[^>]*>/s, html))

  # the markup of 0.28.0, captured before `panel_padded` and `:tabs_end` existed
  @ref_main ~s(<main data-part="shell-main" class="flex min-h-0 min-w-0 flex-1 flex-col">)
  @ref_panel ~s(<div data-part="shell-panel" class="min-w-0 flex-1 rounded-lg bg-page px-4 py-5 md:px-6 md:py-7 dark:bg-panel border border-line-card/70">)
  @ref_tabs ~s(<div data-part="shell-tabs" class="relative min-w-0 max-md:overflow-x-auto">)
  @ref_panel_tabs ~s(<div data-part="shell-panel" class="min-w-0 flex-1 rounded-lg bg-page px-4 py-5 md:px-6 md:py-7 dark:bg-panel rounded-tl-none">)

  describe "without panel_padded and :tabs_end the markup is the one of 0.28.0" do
    test "no tabs: main and panel byte for byte" do
      assert main_to_panel(render()) == @ref_main <> "\n      \n      " <> @ref_panel
      assert render2() == render2(%{padded: true})
      assert main_to_panel(render2()) == main_to_panel(render())
    end

    test "with tabs: the tabs wrapper and the panel byte for byte, no row around them" do
      html = render(%{with_tabs: true})
      region = main_to_panel(html)

      assert String.starts_with?(region, @ref_main <> "\n      " <> @ref_tabs <> "\n")
      assert String.ends_with?(region, "\n      </div>\n      " <> @ref_panel_tabs)
      refute html =~ "shell-tabs-row"
      refute html =~ "shell-tabs-end"
    end
  end

  describe "panel_padded (#173)" do
    test "false takes the padding out of the panel and keeps the rest" do
      panel = panel_tag(render2(%{padded: false}))

      assert panel ==
               ~s(<div data-part="shell-panel" class="min-w-0 flex-1 rounded-lg bg-page dark:bg-panel border border-line-card/70">)

      refute panel =~ ~r/(^|[\s"])(md:)?p-\d/
    end

    test "with tabs and main_class: still no padding of the kit, main_class last" do
      panel =
        panel_tag(render2(%{padded: false, with_tabs: true, main_class: "overflow-hidden"}))

      assert panel =~
               ~s(class="min-w-0 flex-1 rounded-lg bg-page dark:bg-panel rounded-tl-none overflow-hidden")
    end

    test "only the panel changes" do
      on = render2()
      off = render2(%{padded: false})

      assert String.replace(on, "bg-page px-4 py-5 md:px-6 md:py-7", "bg-page") == off
    end

    test "it is a source of the panel class" do
      json = check(&page2/1, @base2, padded: false)
      assert json =~ "bg-page"

      each_source(&page2/1, %{@base2 | padded: false}, padded: true, main_class: "x")
    end
  end

  describe ":tabs_end (#174)" do
    test "the tabs and the tools share a row: tabs first (min-w-0), tools at the end (shrink-0)" do
      html = render2(%{with_tabs: true, with_end: true, tabs_id: "painel", tab: "geral"})

      [_, row, tabs] =
        Regex.run(
          ~r/<main[^>]*>\s*(<div[^>]*data-part="shell-tabs-row"[^>]*>)\s*(<div[^>]*data-part="shell-tabs"[^>]*>)/,
          html
        )

      [tools] = Regex.run(~r/<div[^>]*data-part="shell-tabs-end"[^>]*>/, html)

      assert row =~
               ~s(class="flex min-w-0 max-md:flex-col-reverse max-md:gap-2 md:items-end md:gap-3")

      assert tabs =~ ~s(class="relative min-w-0 overflow-x-auto md:flex-1")
      assert tools =~ "md:shrink-0"
      assert tools =~ "md:ms-auto"
      assert tools =~ "justify-end"

      # one tabs wrapper, and the order in the DOM is tabs, tools, panel
      assert length(Regex.scan(~r/data-part="shell-tabs"/, html)) == 1
      [{t, _}] = :binary.matches(html, ~s(data-part="shell-tabs"))
      [{e, _}] = :binary.matches(html, ~s(data-part="shell-tabs-end"))
      [{p, _}] = :binary.matches(html, ~s(data-part="shell-panel"))
      assert t < e and e < p
      assert html =~ ~s(<button type="button">busca</button>)
      assert panel_tag(html) =~ "rounded-tl-none"
      assert panel_tag(html) =~ ~s(role="tabpanel")
    end

    test "below md the tools are a row above the tabs and wrap: nothing wider than the screen" do
      html = render2(%{with_tabs: true, with_end: true})
      [row] = Regex.run(~r/<div[^>]*data-part="shell-tabs-row"[^>]*>/, html)
      [tools] = Regex.run(~r/<div[^>]*data-part="shell-tabs-end"[^>]*>/, html)

      assert row =~ "max-md:flex-col-reverse"
      assert tools =~ "max-md:flex-wrap"
      assert tools =~ "min-w-0"
      refute tools =~ ~r/(^|[\s"])shrink-0/
      refute tools =~ "overflow"
    end

    test "without :tabs the tools are a row above the panel, which keeps its four corners" do
      html = render2(%{with_end: true})

      assert html =~ ~s(data-part="shell-tabs-row")
      assert html =~ ~s(data-part="shell-tabs-end")
      refute html =~ ~s(data-part="shell-tabs")
      assert panel_tag(html) == @ref_panel
    end

    test "changing a tool sends only it; each source patches right" do
      full = %{@base2 | with_tabs: true, with_end: true, tabs_id: "painel", tab: "geral"}
      json = check(&page2/1, full, tool: "sino")

      assert json =~ "sino"
      refute json =~ "shell-tabs-row"
      refute json =~ "rounded-tl-none"

      each_source(&page2/1, full, tool: "tema", tab: "receita", body: "novo")
      each_source(&page2/1, @base2, with_end: true)
      each_source(&page2/1, %{@base2 | with_tabs: true}, with_end: true)
      each_source(&page2/1, full, with_end: false)
    end
  end

  describe ":sidebar, the card column" do
    def with_sidebar(assigns),
      do: ~H"""
      <.shell layout="aurora" id="app">
        <:rail>
          <.rail id="rail" current="/contatos">
            <:item path="/contatos" icon="users" label="Contatos" />
          </.rail>
        </:rail>
        <:sidebar>
          <.sidebar id="nav" format="card" nav={[%{label: "Visão geral", navigate: "/"}]} />
        </:sidebar>
        <:aside :if={@aside}>
          <p>assistente</p>
        </:aside>
        <p>conteudo</p>
      </.shell>
      """

    test "one card (rail 52 | sidebar 220) | main on a gap of 10" do
      html = rendered_to_string(with_sidebar(%{aside: false}))

      assert html =~ "md:grid-cols-[auto_minmax(0,1fr)]"
      refute html =~ "md:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)]"
      assert html =~ "gap-2.5"
      assert html =~ ~s(data-part="shell-nav")
      assert html =~ "md:rounded-[18px]"
      assert html =~ "md:w-[52px]"
      assert html =~ "md:w-[220px]"
      assert html =~ ~s(data-part="shell-sidebar")
      assert html =~ "max-md:hidden"
      assert html =~ ~s(data-part="sidebar")
      # the order of the columns: rail, sidebar, main
      assert :binary.match(html, "shell-rail") < :binary.match(html, "shell-sidebar")
      assert :binary.match(html, "shell-sidebar") < :binary.match(html, "shell-column")
    end

    test "with the aside the grid has four columns and the aside moves one column" do
      html = rendered_to_string(with_sidebar(%{aside: true}))
      [aside] = Regex.run(~r/<aside[^>]*data-part="shell-aside"[^>]*>/, html)

      assert html =~ "lg:grid-cols-[auto_minmax(0,1fr)_440px]"
      assert aside =~ "md:col-start-2 lg:col-start-3"
    end

    test "without the slot there is no sidebar column" do
      html = render()
      refute html =~ "shell-sidebar"
      refute html =~ "240px"
    end

    test "the rail is 48px" do
      html = render()
      assert html =~ "[--lu-rail-w:48px]"
      refute html =~ "[--lu-rail-w:64px]"
    end
  end
end
