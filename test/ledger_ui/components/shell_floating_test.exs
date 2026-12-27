defmodule LedgerUI.Components.ShellFloatingTest do
  # `shell/1` with `layout="floating"` (rail | submenu | floating page | aside).
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  def page(assigns),
    do: ~H"""
    <.shell layout="floating" id="app" aside_label="Detalhes">
      <:rail>
        <.main_sidebar current="/inbox">
          <:item navigate="/inbox" icon="mail" label="Entrada" count={3} count_tone="warn" />
        </.main_sidebar>
      </:rail>
      <:submenu :if={@with_submenu}>
        <.sub_nav title="Entrada">
          <p>itens</p>
        </.sub_nav>
      </:submenu>
      <:aside :if={@with_aside}>
        <p>detalhes</p>
      </:aside>
      <p>corpo</p>
    </.shell>
    """

  defp html(assigns),
    do: rendered_to_string(page(Map.merge(%{with_submenu: true, with_aside: true}, assigns)))

  test "draws the rail, the sub menu, the floating page and the aside" do
    h = html(%{})

    assert h =~ ~s(data-layout="floating")
    assert h =~ ~s(data-part="shell-rail")
    assert h =~ ~s(data-part="main-sidebar")
    assert h =~ "w-[236px]"
    assert h =~ ~s(data-part="shell-submenu")
    assert h =~ ~s(data-part="shell-main")
    assert h =~ "rounded-[18px]"
    assert h =~ "shadow-sm"
    assert h =~ "md:py-2 md:pr-2"
    assert h =~ ~s(<aside data-part="shell-aside" aria-label="Detalhes")
    assert h =~ "corpo"
    refute h =~ ~s(phx-hook="LedgerUI.Shell")
  end

  test "the canvas measures of the rail button and the sub menu item are only in the floating layout" do
    h = %{} |> html() |> String.replace("&amp;", "&")
    assert h =~ "[&_[data-part=main-sidebar-link]]:rounded-[11px]"
    assert h =~ "[&_[data-part=main-sidebar-link][aria-current=page]]:bg-selected"
    assert h =~ "[&_[data-part=sidebar-nav-link]]:h-9"
    assert h =~ "[&_[data-part=sidebar-nav-link]]:rounded-[10px]"
    assert h =~ "[&_[data-part=sidebar-nav-link][aria-current=page]]:shadow-sm"
    assert h =~ "[&_[data-part=sub-nav-title]]:leading-[22px]"

    assigns = %{}

    other =
      rendered_to_string(~H"""
      <.shell layout="aurora">
        <:rail>
          <.rail id="r"><:item path="/a" icon="home" label="A" /></.rail>
        </:rail>
        x
      </.shell>
      <.main_sidebar><:item navigate="/a" icon="home" label="A" /></.main_sidebar>
      <.sub_nav title="T"><.sidebar_nav_link navigate="/a">A</.sidebar_nav_link></.sub_nav>
      """)

    refute other =~ "rounded-[11px]"
    refute other =~ "-link]]:"
    refute other =~ "[&_[data-part=sidebar-nav-link]]"
  end

  test "without :submenu and :aside there is no column" do
    h = html(%{with_submenu: false, with_aside: false})

    refute h =~ ~s(data-part="shell-submenu")
    refute h =~ "<aside"
  end

  test "the :rail slot is required" do
    assert_raise ArgumentError, ~r/needs the :rail slot/, fn ->
      assigns = %{}
      rendered_to_string(~H|<.shell layout="floating">x</.shell>|)
    end
  end

  test "the preview is the rail wireframe" do
    assigns = %{}
    h = rendered_to_string(~H|<.shell variant="preview" layout="floating" />|)
    assert h =~ ~s(data-part="shell-wire-rail")
  end

  describe "gaps of the floating layout (#213)" do
    defp floating(assigns) do
      ~H"""
      <.shell layout="floating" id="app" {@opts}>
        <:rail>
          <.main_sidebar>
            <:item id="rail-inbox" navigate="/inbox" icon="mail" label="Entrada" tip="Entrada" />
            <:item navigate="/b" icon="home" label="B" />
          </.main_sidebar>
        </:rail>
        <:submenu>
          <.sidebar_panel title="Entrada">
            <:header_action><button id="collapse">x</button></:header_action>
            <.sidebar_nav><.sidebar_nav_link navigate="/a">A</.sidebar_nav_link></.sidebar_nav>
          </.sidebar_panel>
        </:submenu>
        <:status :if={@opts[:status]}>Nexus ao vivo</:status>
        <:overlay :if={@opts[:overlay]}><button id="agent">agente</button></:overlay>
        corpo
      </.shell>
      """
    end

    defp render_floating(opts),
      do: rendered_to_string(floating(%{opts: opts})) |> String.replace("&amp;", "&")

    test "rail items take an id and a tooltip; without them the item is unchanged" do
      h = render_floating([])
      assert h =~ ~s(id="rail-inbox")
      assert h =~ ~s(data-lu-tip="Entrada")
      assert h =~ ~s(data-lu-tip-placement="right")
      assert length(Regex.scan(~r/data-lu-tip=/, h)) == 1
      # the rail is its own host: the hook is on the <nav>
      [nav | _] = String.split(h, "</nav>")
      assert nav =~ ~s(phx-hook="LedgerUI.Tip")
      assert nav =~ "data-lu-tip-classes="

      assigns = %{}

      plain =
        rendered_to_string(
          ~H|<.main_sidebar><:item navigate="/b" icon="home" label="B" /></.main_sidebar>|
        )

      refute plain =~ "data-lu-tip"
      refute plain =~ "phx-hook"
      refute plain =~ ~s( id="rail)
    end

    test "status and overlay slots" do
      h = render_floating([])
      refute h =~ "shell-status"
      refute h =~ "shell-overlay"

      h = render_floating(status: true, overlay: true)
      assert h =~ ~r/data-part="shell-status"[^>]*>\s*Nexus ao vivo/
      assert h =~ "sticky bottom-0"
      assert h =~ ~r/data-part="shell-overlay" class="contents">\s*<button id="agent"/

      # the footer is inside <main>, the overlay is outside it
      [main | _] = String.split(h, "</main>")
      assert main =~ "shell-status"
      refute main =~ "shell-overlay"
    end

    test "sidebar_panel: optional title and header_action" do
      assigns = %{}
      bare = rendered_to_string(~H|<.sidebar_panel>corpo</.sidebar_panel>|)
      refute bare =~ "<h4"
      refute bare =~ "sidebar-panel-header"

      titled = rendered_to_string(~H|<.sidebar_panel title="T">corpo</.sidebar_panel>|)
      assert titled =~ ~r/<h4 data-part="sidebar-panel-title"[^>]*>\s*T\s*<\/h4>/
      refute titled =~ "sidebar-panel-header"

      h = render_floating([])
      assert h =~ ~s(data-part="sidebar-panel-header")
      assert h =~ ~s(data-part="sidebar-panel-header-action")
      assert h =~ ~s(<button id="collapse">x</button>)
      assert h =~ ~s(data-part="sidebar-panel-title")

      only_action =
        rendered_to_string(
          ~H|<.sidebar_panel><:header_action>A</:header_action>c</.sidebar_panel>|
        )

      refute only_action =~ "<h4"
      assert only_action =~ "sidebar-panel-header-action"
    end

    test "collapsed: data attribute on the root and the width transition on the column" do
      h = render_floating([])
      refute h =~ ~s( data-collapsed=)
      assert h =~ "transition-[width,visibility] duration-200 ease-[cubic-bezier(.2,.8,.2,1)]"
      assert h =~ "motion-reduce:transition-none"
      assert h =~ "[[data-layout=floating][data-collapsed]_&]:md:w-0"

      h = render_floating(collapsed: true)
      assert h =~ ~r/data-layout="floating"\s+data-collapsed=""/
    end

    test "mobile none hides the rail below md" do
      rail = ~r/data-part="shell-rail" class="[^"]*\bmax-md:hidden/

      refute render_floating([]) =~ rail
      refute render_floating(mobile: "rail") =~ rail
      assert render_floating(mobile: "none") =~ rail
    end

    test "height screen fits the viewport and scrolls inside" do
      h = render_floating([])
      assert h =~ "flex min-h-dvh bg-shell"
      assert h =~ "overflow-clip"
      refute h =~ "h-dvh overflow-hidden"

      h = render_floating(height: "screen")
      assert h =~ "flex h-dvh overflow-hidden bg-shell"
      assert h =~ "flex min-h-0 min-w-0 flex-1 flex-col overflow-y-auto rounded-[18px]"
      refute h =~ "min-h-dvh"
    end

    test "dark: the page, the status and the aside sit one step above the frame (bg-panel over bg-shell)" do
      for h <- [render_floating([]), render_floating(height: "screen")] do
        assert h =~ "border-line bg-page p-0 shadow-sm dark:bg-panel"
      end

      assigns = %{}

      h =
        rendered_to_string(~H"""
        <.shell layout="floating">
          <:rail>r</:rail>
          <:status>s</:status>
          <:aside>a</:aside>
          p
        </.shell>
        """)

      for part <- ~w(shell-main shell-status shell-aside) do
        [tag] = Regex.run(~r/<[a-z]+ [^>]*data-part="#{part}"[^>]*>/, h)
        assert tag =~ "bg-page", part
        assert tag =~ "dark:bg-panel", part
      end
    end

    test "dark: the current item of the sub menu is bg-selected" do
      assert render_floating([]) =~
               "dark:[&_[data-part=sidebar-nav-link][aria-current=page]]:bg-selected"
    end

    test "sidebar_nav is imported by use LedgerUI (and listed in the imports of Shell)" do
      assert {:sidebar_nav, 1} in LedgerUI.Components.__imports__(LedgerUI.Components.Shell)
      assigns = %{}
      h = rendered_to_string(~H|<.sidebar_nav class="x">
  <p>i</p>
</.sidebar_nav>|)
      assert h =~ ~s(data-part="sidebar-nav")
    end
  end

  describe "midone: what sits on bg-shell takes on-shell" do
    defp classes_of(html, part) do
      [tag] = Regex.run(~r/<[a-z]+ [^>]*data-part="#{part}"[^>]*>/, html)
      [_, c] = Regex.run(~r/class="([^"]*)"/, tag)
      String.split(c)
    end

    defp without_midone(html), do: Regex.replace(~r/\s?midone:\S+/, html, "")

    @prefix "midone:[[data-layout=floating]_&_"

    test "the rail: links at rest, hover and active, and the logo" do
      h = render_floating([])
      rail = classes_of(h, "shell-rail")

      assert "#{@prefix}[data-part=main-sidebar-link]:not([aria-current=page])]:text-on-shell/80" in rail

      assert "#{@prefix}[data-part=main-sidebar-link]:not([aria-current=page]):hover]:bg-on-shell/10" in rail

      assert "#{@prefix}[data-part=main-sidebar-link]:not([aria-current=page]):hover]:text-on-shell" in rail

      assert "#{@prefix}[data-part=main-sidebar-link][aria-current=page]]:bg-on-shell/10" in rail
      assert "#{@prefix}[data-part=main-sidebar-link][aria-current=page]]:text-on-shell" in rail
      assert "#{@prefix}[data-part=main-sidebar-logo]]:bg-on-shell/15" in rail
    end

    test "the sub menu: text, line, links, counts, headings, caret, divider and header action" do
      h = render_floating([])
      sub = classes_of(h, "shell-submenu")

      links =
        ":is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link])"

      assert "midone:[[data-layout=floating]_&]:text-on-shell" in sub
      assert "midone:[[data-layout=floating]_&]:border-on-shell/12" in sub
      assert "#{@prefix}#{links}:not([aria-current=page])]:text-on-shell/80" in sub
      assert "#{@prefix}#{links}:not([aria-current=page]):hover]:bg-on-shell/10" in sub
      assert "#{@prefix}#{links}[aria-current=page]]:bg-on-shell/10" in sub
      assert "#{@prefix}#{links}[aria-current=page]]:shadow-none" in sub
      assert "#{@prefix}#{links}[aria-current=page]_svg]:text-on-shell" in sub
      assert "#{@prefix}[data-part=nav-caret]]:text-on-shell/60" in sub

      assert "#{@prefix}:is([data-part=sidebar-nav-count],[data-part=sidebar-nav-heading],[data-part=sub-nav-button])]:text-on-shell/80" in sub

      assert "#{@prefix}[data-part=sidebar-nav-divider]]:bg-on-shell/12" in sub

      assert "#{@prefix}[data-part=sidebar-panel-header-action]_:is(button,a)]:text-on-shell/80" in sub

      assert "#{@prefix}[data-part=sidebar-panel-header-action]_:is(button,a):hover]:text-on-shell" in sub
    end

    test "the page and the root keep the ink: the page is not on the shell" do
      h = render_floating([])
      main = classes_of(h, "shell-main")
      refute Enum.any?(main, &String.contains?(&1, "on-shell"))
      assert "text-ink" in classes_of(h, "shell")
    end

    test "without the midone classes the visual HTML is the same as before" do
      h = [] |> render_floating() |> without_midone()

      refute h =~ "on-shell"
      assert h =~ "[&_[data-part=main-sidebar-link]]:text-muted"
      assert h =~ "[&_[data-part=sidebar-nav-link]:not([aria-current=page])]:text-ink-2"
      assert h =~ "[&_[data-part=sidebar-nav-link][aria-current=page]]:bg-panel"
      assert h =~ "md:border-l md:border-line"
      assert h =~ "bg-shell text-ink"
    end
  end
end
