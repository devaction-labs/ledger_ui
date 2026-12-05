defmodule LedgerUI.Components.ShellMainTest do
  # SPA phase: the persistent shell. `shell layout="aurora" sticky` is the chrome alone (a sticky
  # LiveView of the root layout) and `shell_main/1` is the page: the same grid without the chrome.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  def page(assigns),
    do: ~H"""
    <.shell_main
      id="page"
      rail={@rail}
      focus_on_patch={@focus}
      scroll_memory={@memory}
      contain={@contain}
      tabs_id={@tabs_id}
      tab={@tab}
      aside_label="Assistente"
      main_class={@main_class}
    >
      <:topbar :if={@with_top}>
        <header>topo</header>
      </:topbar>
      <:tabs :if={@tabs_id}>
        <.folder_tabs id="painel" active={@tab} on_change="tab">
          <:tab id="geral" label="Visao geral" />
          <:tab id="receita" label="Receita" />
        </.folder_tabs>
      </:tabs>
      <:aside :if={@with_aside}>
        <p>assistente</p>
      </:aside>
      <h1 data-lu-page-title>Contatos</h1>
    </.shell_main>
    """

  @base %{
    rail: "expanded",
    focus: false,
    memory: false,
    contain: true,
    tabs_id: nil,
    tab: nil,
    main_class: nil,
    with_top: false,
    with_aside: false
  }

  defp render(changes \\ %{}), do: rendered_to_string(page(Map.merge(@base, changes)))
  defp tag(html, re), do: Regex.run(re, html) |> hd()
  defp root(html), do: tag(html, ~r/<div[^>]*data-part="shell-page"[^>]*>/)
  defp main(html), do: tag(html, ~r/<main[^>]*>/)
  defp panel(html), do: tag(html, ~r/<div[^>]*data-part="shell-panel"[^>]*>/)

  describe "shell_main/1" do
    test "draws the Aurora grid without the chrome: an empty rail column, the main and the panel" do
      html = render()
      root = root(html)

      assert root =~ ~s(id="page")
      assert root =~ ~s(data-layout="aurora")
      for c <- ~w(grid min-h-dvh gap-4 bg-app p-3 md:p-5 max-md:pb-24), do: assert(root =~ c)

      assert html =~
               ~s(<div data-part="shell-rail-space" aria-hidden="true" class="max-md:hidden">)

      assert main(html) =~ ~s(data-part="shell-main")
      assert main(html) =~ ~s(id="page-main")
      assert panel(html) =~ ~s(id="page-panel")
      assert html =~ "Contatos"

      # no chrome: the rail and its navigation landmark live in the sticky shell
      refute html =~ ~s(data-part="rail")
      refute html =~ "<nav"
      refute html =~ ~s(data-part="shell")
      assert length(Regex.scan(~r/<main[\s>]/, html)) == 1
    end

    test "the panel is the one of the aurora shell (r24, border, shadow)" do
      panel = panel(render(%{main_class: "p-0"}))

      for c <- ~w(rounded-2xl bg-panel border-line shadow-xs p-0), do: assert(panel =~ c)
      refute panel =~ "role="
    end

    test "rail=expanded leaves 232px, and 64px while the rail is collapsed" do
      root = root(render())

      assert root =~ ~s(data-rail="expanded")
      assert root =~ "md:grid-cols-[var(--lu-rail-w,232px)_minmax(0,1fr)]"
      assert root =~ "in-data-[collapsed]:[--lu-rail-w:var(--lu-rail-collapsed-w,64px)]"
      refute root =~ " [--lu-rail-w:64px]"
    end

    test "rail=compact leaves 64px always" do
      root = root(render(%{rail: "compact"}))

      assert root =~ ~s(data-rail="compact")
      assert root =~ " [--lu-rail-w:64px]"
      refute root =~ "in-data-[collapsed]"
    end

    test "the change of the column is animated on the grid, not on a width; none with reduced motion" do
      root = root(render())

      assert root =~ "md:transition-[grid-template-columns]"
      assert root =~ "md:duration-200"
      assert root =~ "md:ease-[cubic-bezier(.2,.8,.2,1)]"
      assert root =~ "motion-reduce:transition-none"
      refute root =~ "transition-[width"
    end

    test "contain: layout paint on the main, with room for the shadow of the panel; off with contain={false}" do
      on = main(render())
      assert on =~ "[contain:layout_paint]"
      assert on =~ "-m-[3px]"
      assert on =~ "p-[3px]"
      assert on =~ "min-w-0"

      off = main(render(%{contain: false}))
      refute off =~ "contain"
      refute off =~ "-m-[3px]"
      assert off =~ "min-w-0"
    end

    test "focus_on_patch: the hook on the root and a focusable panel; nothing without it" do
      on = render(%{focus: true})
      assert root(on) =~ ~s(phx-hook="LedgerUI.FocusOnPatch")
      assert panel(on) =~ ~s(tabindex="-1")
      assert panel(on) =~ "outline-none"

      off = render()
      refute off =~ "FocusOnPatch"
      refute off =~ "tabindex"
      refute panel(off) =~ "outline-none"
    end

    test "scroll_memory: the hook on the main (it has an id); nothing without it" do
      on = main(render(%{memory: true}))
      assert on =~ ~s(phx-hook="LedgerUI.ScrollMemory")
      assert on =~ ~s(id="page-main")

      refute render() =~ "phx-hook"
    end

    test "with tabs the panel is their tabpanel and loses the top-left corner" do
      html = render(%{tabs_id: "painel", tab: "geral"})
      panel = panel(html)

      assert html =~ ~s(data-part="shell-tabs")
      assert panel =~ ~s(id="painel-panel")
      assert panel =~ ~s(role="tabpanel")
      assert panel =~ ~s(aria-labelledby="painel-tab-geral")
      assert panel =~ "rounded-tl-none"
      refute panel =~ "border-line"
      assert :binary.match(html, "shell-tabs") < :binary.match(html, "shell-panel")
    end

    test "the aside is the 440px glass column and the topbar goes above the main" do
      html = render(%{with_aside: true, with_top: true})

      assert root(html) =~ "lg:grid-cols-[var(--lu-rail-w,232px)_minmax(0,1fr)_440px]"
      assert tag(html, ~r/<aside[^>]*>/) =~ ~s(aria-label="Assistente")
      assert :binary.match(html, "topo") < :binary.match(html, "<main")

      refute render() =~ "<aside"
      refute render() =~ "440px"
    end

    test "the id defaults to shell-main" do
      assigns = %{}
      html = rendered_to_string(~H|<.shell_main>x</.shell_main>|)

      assert html =~ ~s(id="shell-main")
      assert html =~ ~s(id="shell-main-main")
      assert html =~ ~s(id="shell-main-panel")
    end
  end

  describe ~s(shell layout="aurora" sticky) do
    def chrome(assigns),
      do: ~H"""
      <.shell layout="aurora" sticky id="chrome">
        <:rail>
          <.rail id="rail" current="/contatos" variant={@variant}>
            <:item path="/contatos" icon="users" label="Contatos" />
          </.rail>
        </:rail>
        <:topbar>
          <header>topo</header>
        </:topbar>
        <p>pagina</p>
      </.shell>
      """

    test "draws only the rail, fixed where the grid has it, as wide as --lu-rail-w" do
      html = rendered_to_string(chrome(%{variant: "expanded"}))
      root = tag(html, ~r/<div[^>]*data-part="shell"[^>]*>/)

      assert root =~ ~s(id="chrome")
      assert root =~ ~s(data-layout="aurora")
      assert root =~ "data-sticky"

      for c <-
            ~w|max-md:contents md:fixed md:top-5 md:bottom-5 md:left-5 md:w-[var(--lu-rail-w,auto)]|,
          do: assert(root =~ c)

      refute root =~ "grid"
      assert html =~ ~s(data-part="shell-rail")
      assert html =~ ~s(data-part="rail")

      # the page is not here: no main, no panel, none of its slots
      refute html =~ "<main"
      refute html =~ "shell-panel"
      refute html =~ "topo"
      refute html =~ "pagina"
    end

    test "needs the :rail slot" do
      assigns = %{}

      assert_raise ArgumentError, ~r/needs the :rail slot/, fn ->
        rendered_to_string(~H|<.shell layout="aurora" sticky>x</.shell>|)
      end
    end
  end

  describe "--lu-rail-w of the aurora shell" do
    test "follows the rail it holds: 64px compact, 232px expanded, 64px collapsed; the cases exclude each other" do
      assigns = %{}

      for html <- [
            rendered_to_string(chrome(%{variant: "compact"})),
            rendered_to_string(~H"""
            <.shell layout="aurora" id="app">
              <:rail>
                <.rail id="rail"><:item path="/" icon="home" label="Home" /></.rail>
              </:rail>
              x
            </.shell>
            """)
          ] do
        root = tag(html, ~r/<div[^>]*data-part="shell"[^>]*>/) |> String.replace("&gt;", ">")
        rail = ">[data-part=shell-rail]_[data-part=rail]"

        assert root =~ "has-[#{rail}[data-variant=compact]]:[--lu-rail-w:64px]"

        assert root =~
                 "not-in-data-[collapsed]:has-[#{rail}[data-variant=expanded]]:[--lu-rail-w:232px]"

        assert root =~
                 "in-data-[collapsed]:has-[#{rail}[data-variant=expanded]]:[--lu-rail-w:var(--lu-rail-collapsed-w,64px)]"
      end
    end

    test "the grid animates grid-template-columns (200ms, the kit's ease), none with reduced motion" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.shell layout="aurora" id="app">
          <:rail>
            <.rail id="rail"><:item path="/" icon="home" label="Home" /></.rail>
          </:rail>
          x
        </.shell>
        """)

      root = tag(html, ~r/<div[^>]*data-part="shell"[^>]*>/)

      assert root =~ "md:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)]"
      assert root =~ "md:transition-[grid-template-columns]"
      assert root =~ "md:duration-200"
      assert root =~ "md:ease-[cubic-bezier(.2,.8,.2,1)]"
      assert root =~ "motion-reduce:transition-none"
    end
  end
end
