defmodule LedgerUI.Components.ShellTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Shell
  import LedgerUI.DiffCase, only: [each_source: 3]

  test "renders sidebar, topbar slot and page" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.shell nav={[%{label: "Home", href: "/"}]} brand={%{name: "L"}}>
  <:topbar><header>top</header></:topbar>page
</.shell>|)

    assert html =~ "overflow-clip"
    assert html =~ ~s(data-part="sidebar")
    refute html =~ "lu-app"
    assert html =~ "<header>top</header>"
    assert html =~ "page"
  end

  test "format attr picks the sidebar format" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.shell format="rail" nav={[%{label: "Home", href: "/", icon: "home"}]}>x</.shell>|
      )

    assert html =~ ~s(data-lu-format="rail")
    assert html =~ ~s(data-part="rail-logo")
  end

  test "full drops the frame and fills the viewport" do
    assigns = %{}
    html = rendered_to_string(~H|<.shell full nav={[%{label: "Home", href: "/"}]}>x</.shell>|)

    assert html =~ "min-h-screen"
    assert html =~ ~s(data-full="true")
    refute html =~ "rounded-2xl"
    refute html =~ "min-h-[520px]"
  end

  test "default keeps the frame and min_height goes through a variable" do
    assigns = %{}
    html = rendered_to_string(~H|<.shell nav={[%{label: "Home", href: "/"}]}>x</.shell>|)
    assert html =~ "rounded-2xl"
    assert html =~ "min-h-[520px]"

    html =
      rendered_to_string(
        ~H|<.shell min_height="900px" style="color:red" nav={[%{label: "Home", href: "/"}]}>x</.shell>|
      )

    assert html =~ "min-h-(--lu-shell-min)"
    assert html =~ "--lu-shell-min:900px;color:red"
  end

  test "aside renders after the page" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.shell nav={[%{label: "Home", href: "/"}]}>
  page<:aside><i id="ov"></i></:aside>
</.shell>|)

    {a, _} = :binary.match(html, "</main>")
    {b, _} = :binary.match(html, ~s(id="ov"))
    assert b > a
  end

  test "preview draws the wireframe of each layout" do
    for layout <- ~w(sidebar minimal sideblock horizontal framed rail) do
      assigns = %{layout: layout}

      html =
        rendered_to_string(~H|<.shell variant="preview" layout={@layout} loop />|)

      assert html =~ "h-[190px]"
      assert html =~ "animate-[mo-sbw_6s" or layout == "minimal" or layout == "horizontal"
      assert html =~ "grid-cols-3"
    end

    assigns = %{}
    rail = rendered_to_string(~H|<.shell variant="preview" layout="rail" />|)
    assert rail =~ "w-[22px]"
    assert rail =~ "w-[26%]"

    assert rendered_to_string(~H|<.shell variant="preview" layout="horizontal" />|) =~
             "bg-accent-500"

    refute rendered_to_string(~H|<.shell variant="preview" layout="minimal" />|) =~
             "shell-wire-side"
  end

  describe "slot mode (the free-form :sidebar slot)" do
    test "classes, state and the hook" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.shell id="s" layout="minimal" header_sticky={false}><:sidebar>menu</:sidebar>x</.shell>|
        )

      assert html =~ "has-min-sidebar"
      assert html =~ "is-header-not-sticky"
      assert html =~ "is-header-blur"
      assert html =~ "group/shell"
      refute html =~ "is-sidebar-open"
      assert html =~ "menu"
      refute html =~ ~s(data-part="sidebar")

      open = rendered_to_string(~H|<.shell id="s"><:sidebar>menu</:sidebar>x</.shell>|)
      assert open =~ "is-sidebar-open"
      assert open =~ ~s(phx-hook="LedgerUI.Shell")
      assert open =~ ~s(data-lu-open="true")
      assert open =~ ~s(data-lu-persist="true")

      sb =
        rendered_to_string(~H|<.shell id="s" layout="sideblock"><:sidebar>m</:sidebar>x</.shell>|)

      assert sb =~ "navigation:sideblock"

      hz =
        rendered_to_string(
          ~H|<.shell id="s" layout="horizontal"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert hz =~ "navigation:horizontal"
      refute hz =~ "is-sidebar-open"
    end

    test "sidebar_open, on_toggle, target and persist reach the hook" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.shell id="s" sidebar_open={false} on_toggle="side" target="#t" persist={false}>
  <:sidebar>m</:sidebar>x
</.shell>|
        )

      refute html =~ "is-sidebar-open"
      assert html =~ ~s(data-lu-open="false")
      assert html =~ ~s(data-lu-on-toggle="side")
      assert html =~ ~s(data-lu-target="#t")
      assert html =~ ~s(data-lu-persist="false")

      js =
        rendered_to_string(
          ~H|<.shell id="s" on_toggle={Phoenix.LiveView.JS.push("side")}><:sidebar>m</:sidebar>x</.shell>|
        )

      assert js =~ "data-on-toggle-js"
      refute js =~ "data-lu-on-toggle"
    end

    test "full and the float column" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.shell id="s" full style="width:10px"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert html =~ "min-h-screen"
      assert html =~ ~s(style="width:10px")
      assert html =~ "overflow-clip"
      refute html =~ "overflow-hidden"
      refute html =~ "rounded-2xl"

      framed =
        rendered_to_string(~H|<.shell id="s" layout="framed"><:sidebar>m</:sidebar>x</.shell>|)

      assert framed =~ "rounded-2xl"
      assert framed =~ "py-2 pr-2"

      float = rendered_to_string(~H|<.shell id="s" float><:sidebar>m</:sidebar>x</.shell>|)
      assert float =~ "rounded-2xl"

      framed_full =
        rendered_to_string(
          ~H|<.shell id="s" layout="framed" full><:sidebar>m</:sidebar>x</.shell>|
        )

      assert framed_full =~ "rounded-2xl border border-line shadow-sm"
      refute framed_full =~ "border-l border-line"
    end

    test "full float is the rounded, bordered, shadowed card with the gap on the root" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.shell id="s" full float float_gap="md" main_border="full"><:sidebar>m</:sidebar>x</.shell>|
        )

      [main] = Regex.run(~r/<main [^>]*>/, html)
      assert main =~ "overflow-clip rounded-2xl border border-line shadow-xs"
      refute main =~ "border-l "
      assert html =~ "min-h-screen"
      assert html =~ "py-3 pr-3"

      plain =
        rendered_to_string(~H|<.shell id="s" full><:sidebar>m</:sidebar>x</.shell>|)

      [plain_main] = Regex.run(~r/<main [^>]*>/, plain)
      assert plain_main =~ "border-l border-line"
      refute plain_main =~ "rounded-2xl"
      refute plain_main =~ "shadow-sm"
      refute plain =~ "py-3 pr-3"

      only_float = rendered_to_string(~H|<.shell id="s" float><:sidebar>m</:sidebar>x</.shell>|)
      [float_main] = Regex.run(~r/<main [^>]*>/, only_float)
      assert float_main =~ "rounded-2xl border border-line shadow-sm"
      refute float_main =~ "overflow-clip"
    end

    test "full float is the floating page, edge to edge below md" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.shell id="s" full float float_gap="lg"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert html =~ "py-4 pr-4"
      assert html =~ "max-md:p-0"
      assert html =~ "overflow-clip rounded-2xl border border-line shadow-xs"
      assert html =~ "max-md:rounded-none max-md:border-0 max-md:shadow-none"
      refute html =~ "pl-"
      refute html =~ "border-l border-line"

      sm = rendered_to_string(~H|<.shell id="s" full float><:sidebar>m</:sidebar>x</.shell>|)
      assert sm =~ "py-5 pr-5"
      assert sm =~ "max-md:p-0"
    end

    test "full float defaults to the board: xl gap and xs shadow; overrides win" do
      assigns = %{}

      html = rendered_to_string(~H|<.shell id="s" full float><:sidebar>m</:sidebar>x</.shell>|)
      [main] = Regex.run(~r/<main [^>]*>/, html)
      assert html =~ "py-5 pr-5"
      assert main =~ "shadow-xs"
      refute main =~ "shadow-sm"

      lg_sm =
        rendered_to_string(
          ~H|<.shell id="s" full float float_gap="lg" float_shadow="sm"><:sidebar>m</:sidebar>x</.shell>|
        )

      [lg_main] = Regex.run(~r/<main [^>]*>/, lg_sm)
      assert lg_sm =~ "py-4 pr-4"
      refute lg_sm =~ "py-5 pr-5"
      assert lg_main =~ "shadow-sm"
      refute lg_main =~ "shadow-xs"

      none =
        rendered_to_string(
          ~H|<.shell id="s" full float float_shadow="none"><:sidebar>m</:sidebar>x</.shell>|
        )

      [none_main] = Regex.run(~r/<main [^>]*>/, none)
      assert none_main =~ "shadow-none"

      sm_gap =
        rendered_to_string(
          ~H|<.shell id="s" full float float_gap="sm"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert sm_gap =~ "py-2 pr-2"

      xl =
        rendered_to_string(
          ~H|<.shell id="s" float float_gap="xl"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert xl =~ "py-5 pr-5"
    end

    test "auto is the default behavior" do
      assigns = %{}

      for {a, b} <- [
            {rendered_to_string(~H|<.shell id="s" full float><:sidebar>m</:sidebar>x</.shell>|),
             rendered_to_string(
               ~H|<.shell id="s" full float float_gap="auto" float_shadow="auto"><:sidebar>m</:sidebar>x</.shell>|
             )},
            {rendered_to_string(~H|<.shell id="s" float><:sidebar>m</:sidebar>x</.shell>|),
             rendered_to_string(
               ~H|<.shell id="s" float float_gap="auto" float_shadow="auto"><:sidebar>m</:sidebar>x</.shell>|
             )},
            {rendered_to_string(
               ~H|<.shell id="s" layout="framed"><:sidebar>m</:sidebar>x</.shell>|
             ),
             rendered_to_string(
               ~H|<.shell id="s" layout="framed" float_gap="auto" float_shadow="auto">
  <:sidebar>m</:sidebar>x
</.shell>|
             )}
          ] do
        assert String.replace(a, ~r/\s+/, "") == String.replace(b, ~r/\s+/, "")
      end
    end

    test "float alone, framed, full alone and no attrs keep the default HTML" do
      assigns = %{}

      float = rendered_to_string(~H|<.shell id="s" float><:sidebar>m</:sidebar>x</.shell>|)
      assert float =~ "py-2 pr-2"
      assert float =~ "shadow-sm"
      refute float =~ "shadow-xs"

      framed =
        rendered_to_string(~H|<.shell id="s" layout="framed"><:sidebar>m</:sidebar>x</.shell>|)

      assert framed =~ "py-2 pr-2"
      assert framed =~ "shadow-sm"

      full = rendered_to_string(~H|<.shell id="s" full><:sidebar>m</:sidebar>x</.shell>|)
      refute full =~ "shadow-xs"
      refute full =~ "py-5 pr-5"

      plain = rendered_to_string(~H|<.shell id="s"><:sidebar>m</:sidebar>x</.shell>|)
      refute plain =~ "data-aside-mode"
      refute plain =~ "--lu-aside"
    end

    test "aside overlay is the default and renders the slot as it was" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell id="s">
  <:sidebar>m</:sidebar>x<:aside><i id="ov"></i></:aside>
</.shell>|)

      assert html =~ ~r/<\/main>\s*<i id="ov"><\/i>/
      refute html =~ "shell-aside"
      refute html =~ "data-aside-mode"
      refute html =~ "--lu-aside"
    end

    test "aside push is a column from lg that narrows the page" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell id="s" aside_mode="push">
  <:sidebar>m</:sidebar>x<:aside><i id="ov"></i></:aside>
</.shell>|)

      [col] = Regex.run(~r/<div data-part="shell-aside"[^>]*>/, html)
      assert col =~ ~s(data-aside-mode="push")
      assert col =~ "max-lg:contents"
      assert col =~ "lg:w-(--lu-aside-w)"
      assert col =~ "lg:flex-none"
      assert col =~ "motion-safe:lg:transition-[width]"
      assert col =~ "motion-reduce:transition-none"
      assert html =~ "lg:[--lu-aside-w:var(--lu-aside-size)]"
      assert html =~ "--lu-aside-size:440px"
      assert html =~ ~s(<i id="ov"></i>)
    end

    test "aside push with a custom width" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.shell id="s" aside_mode="push" aside_width="30rem" style="color:red">
  <:sidebar>m</:sidebar>x<:aside>a</:aside>
</.shell>|
        )

      assert html =~ "--lu-aside-size:30rem;color:red"
    end

    test "aside push with the slot empty reserves nothing" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell id="s" aside_mode="push"><:sidebar>m</:sidebar>x</.shell>|)

      refute html =~ "shell-aside"
      refute html =~ "--lu-aside"
    end

    test "aside push with full float keeps the card and the space" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell id="s" full float aside_mode="push">
  <:sidebar>m</:sidebar>x<:aside>a</:aside>
</.shell>|)

      [main] = Regex.run(~r/<main [^>]*>/, html)
      [col] = Regex.run(~r/<div data-part="shell-aside"[^>]*>/, html)
      assert main =~ "overflow-clip rounded-2xl border border-line shadow-xs"
      assert html =~ "py-5 pr-5"
      assert col =~ "lg:ml-4"
    end

    test "float without full and the default HTML do not change" do
      assigns = %{}

      float = rendered_to_string(~H|<.shell id="s" float><:sidebar>m</:sidebar>x</.shell>|)
      refute float =~ "max-md"
      assert float =~ "py-2 pr-2"
      assert float =~ ~s(bg-page p-0 dark:bg-panel rounded-2xl border border-line shadow-sm")

      full = rendered_to_string(~H|<.shell id="s" full><:sidebar>m</:sidebar>x</.shell>|)
      refute full =~ "max-md:p-0"
      refute full =~ "max-md:rounded-none"
      assert full =~ "border-l border-line"

      plain = rendered_to_string(~H|<.shell id="s"><:sidebar>m</:sidebar>x</.shell>|)
      refute plain =~ "max-md:p-0"
      refute plain =~ "py-4 pr-4"
    end

    test "aurora with full float drops the frame below md and the aside is a column" do
      assigns = %{}

      plain =
        rendered_to_string(~H"""
        <.shell layout="aurora"><:rail>r</:rail>x</.shell>
        """)

      edge =
        rendered_to_string(~H"""
        <.shell layout="aurora" full float>
          <:rail>r</:rail>
          <:aside>a</:aside>
          x
        </.shell>
        """)

      refute plain =~ "max-md:p-0"
      refute plain =~ "max-md:rounded-none"
      assert edge =~ "max-md:p-0 max-md:pb-24"
      assert edge =~ "max-md:rounded-none max-md:border-0 max-md:shadow-none"
      assert edge =~ "lg:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)_440px]"
      assert edge =~ ~s(data-part="shell-aside")
    end

    test "fill=parent fills the parent column instead of the viewport" do
      assigns = %{}

      screen =
        rendered_to_string(~H|<.shell id="s" full nav={[%{label: "A", navigate: "/a"}]} />|)

      parent =
        rendered_to_string(
          ~H|<.shell id="s" full fill="parent" nav={[%{label: "A", navigate: "/a"}]} />|
        )

      assert screen =~ "min-h-screen"
      refute screen =~ "min-h-0 flex-1"
      assert parent =~ "min-h-0 flex-1"
      refute parent =~ "min-h-screen"
    end

    test "collapsed_style=rail reaches the built-in menu" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.shell id="s" nav={[%{label: "A", navigate: "/a"}]} collapsed_style="rail" />|
        )

      assert html =~ "--lu-rail-collapsed: 68px"
    end

    test "float_gap, main_border, item_size and active_style" do
      assigns = %{}

      md =
        rendered_to_string(
          ~H|<.shell id="s" float float_gap="md"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert md =~ "py-3 pr-3"
      refute md =~ "py-2 pr-2"

      full =
        rendered_to_string(~H|<.shell id="s" main_border="full"><:sidebar>m</:sidebar>x</.shell>|)

      assert full =~
               ~s(class="flex min-w-0 flex-1 flex-col bg-page p-0 dark:bg-panel border border-line)

      refute full =~ "border-l border-line"

      built_in =
        rendered_to_string(
          ~H|<.shell id="s" nav={[%{label: "A", navigate: "/a"}]} item_size="md" active_style="flat" />|
        )

      assert built_in =~ "h-[38px]"
      assert built_in =~ "bg-selected"
    end

    test "min_height goes through a variable and keeps the caller's style" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.shell id="s" float min_height="900px" style="color:red"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert html =~ ~s(style="--lu-shell-min:900px;color:red")
    end

    test "the main column resets its padding and the preloader shows" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell id="s" preloader><:sidebar>m</:sidebar>x</.shell>|)

      assert html =~ ~r/<main [^>]*class="[^"]*\bp-0\b/
      assert html =~ "data-preloader"
    end

    test "topbar, aside and tab_bar slots" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.shell id="s">
          <:sidebar>m</:sidebar>
          <:topbar>
            <header>top</header>
          </:topbar>
          page
          <:aside><i id="ov"></i></:aside>
          <:tab_bar>
            <nav>tabs</nav>
          </:tab_bar>
        </.shell>
        """)

      assert html =~ "<header>top</header>"
      assert html =~ "max-md:pb-16"
      assert html =~ ~s(data-part="tab-bar-slot")
      {a, _} = :binary.match(html, "</main>")
      {b, _} = :binary.match(html, ~s(id="ov"))
      assert b > a
    end
  end

  test "data mode has no sticky header by default and carries the hook" do
    assigns = %{}
    html = rendered_to_string(~H|<.shell nav={[%{label: "Home", href: "/"}]}>x</.shell>|)
    assert html =~ "is-header-not-sticky"
    refute html =~ "is-header-blur"
    assert html =~ ~s(phx-hook="LedgerUI.Shell")
    assert html =~ ~s(data-part="sidebar")
    assert html =~ ~r/<main [^>]*class="[^"]*\bp-0\b/

    sticky =
      rendered_to_string(
        ~H|<.shell header_sticky header_blur nav={[%{label: "Home", href: "/"}]}>x</.shell>|
      )

    assert sticky =~ "is-header-blur"
    refute sticky =~ "is-header-not-sticky"
  end

  test "the app_shell constructs are gone" do
    refute function_exported?(LedgerUI.Components.Shell, :app_shell, 1)
    refute Code.ensure_loaded?(LedgerUI.Components.AppShell)
    assert function_exported?(LedgerUI.Components.Shell, :page_header, 1)
  end

  test "the root exposes --lu-sidebar-w for the open, closed and collapsed menu" do
    assigns = %{}
    html = rendered_to_string(~H|<.shell nav={[%{label: "Home", href: "/"}]}>page</.shell>|)
    assert html =~ "[--lu-sidebar-w:var(--lu-sidebar-open-w,248px)]"
    assert html =~ "not-[.open]:[--lu-sidebar-w:var(--lu-sidebar-closed-w,60px)]"

    assert html =~
             "has-[aside[data-collapsed]]:[--lu-sidebar-w:var(--lu-sidebar-collapsed-w,60px)]"
  end

  test "the root --lu-sidebar-w follows the aurora sidebar format" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.shell nav={[%{label: "Home", href: "/"}]} format="aurora">page</.shell>|
      )

    assert html =~ "[--lu-sidebar-w:calc(var(--lu-sidebar-open-w,248px)_+_16px)]"

    assert html =~
             "not-[.open]:[--lu-sidebar-w:var(--lu-sidebar-closed-w,var(--lu-rail-collapsed,64px))]"

    assert html =~
             "has-[aside[data-collapsed]]:[--lu-sidebar-w:var(--lu-sidebar-collapsed-w,var(--lu-rail-collapsed,64px))]"

    refute html =~ "[--lu-sidebar-w:var(--lu-sidebar-open-w,248px)]"
  end

  test "other formats keep the default --lu-sidebar-w" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.shell nav={[%{label: "Home", href: "/"}]} format="rail">page</.shell>|
      )

    assert html =~ "[--lu-sidebar-w:var(--lu-sidebar-open-w,248px)]"
    refute html =~ "248px)_+_16px"
  end

  describe ":banner slot" do
    test "is rendered above the topbar inside the page column" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell id="s">
  <:sidebar>m</:sidebar><:banner>BANNER</:banner><:topbar>TOP</:topbar>x
</.shell>|)

      {b, t} = {:binary.match(html, "BANNER"), :binary.match(html, "TOP")}
      assert elem(b, 0) < elem(t, 0)
      assert html =~ ~r/<main[^>]*>\s*BANNER/
    end

    test "works in the aurora layout" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell layout="aurora">
  <:rail>r</:rail><:banner>BANNER</:banner><:topbar>TOP</:topbar>x
</.shell>|)

      assert html =~ ~r/data-part="shell-column"[^>]*>\s*BANNER\s*TOP/
    end

    test "works in shell_main" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell_main id="p"><:banner>BANNER</:banner>x</.shell_main>|)

      assert html =~ ~r/data-part="shell-column"[^>]*>\s*BANNER/
    end

    test "without the slot nothing changes" do
      assigns = %{}
      html = rendered_to_string(~H|<.shell id="s"><:sidebar>m</:sidebar>x</.shell>|)
      refute html =~ "impersonation"
    end
  end

  describe ":panel_tab" do
    test "aurora and shell_main: a dock around the page, below the topbar" do
      assigns = %{}

      for html <- [
            rendered_to_string(~H|<.shell layout="aurora">
  <:rail>r</:rail><:topbar>TOP</:topbar><:panel_tab>TAB</:panel_tab>x
</.shell>|),
            rendered_to_string(~H|<.shell_main id="p">
  <:topbar>TOP</:topbar><:panel_tab>TAB</:panel_tab>x
</.shell_main>|)
          ] do
        assert html =~
                 ~r/TOP\s*<main[^>]*data-panel-tab="dock".*>\s*<div data-part="shell-panel-tab"[^>]*>\s*TAB\s*<\/div>/

        refute html =~ "contain:layout_paint"

        refute html =~ "xl:mt-9"
      end
    end

    test "with nothing above the page it leaves the room of the tab" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell layout="aurora">
  <:rail>r</:rail><:panel_tab>TAB</:panel_tab>x
</.shell>|)

      assert html =~ "xl:mt-9"

      floating = rendered_to_string(~H|<.shell layout="floating">
  <:rail>r</:rail><:topbar>TOP</:topbar><:panel_tab>TAB</:panel_tab>x
</.shell>|)

      assert floating =~ "xl:mt-9"
      assert floating =~ ~r/data-panel-tab="dock".*>\s*TAB\s*<main[^>]*>\s*TOP/
    end

    test "with folder tabs it is a card above them, with no dock" do
      assigns = %{}

      html = rendered_to_string(~H|<.shell layout="aurora">
  <:rail>r</:rail><:tabs>FOLDER</:tabs><:panel_tab>TAB</:panel_tab>x
</.shell>|)

      refute html =~ "data-panel-tab"

      assert html =~
               ~r/<main[^>]*>\s*<div data-part="shell-panel-tab"[^>]*>\s*TAB\s*<\/div><div data-part="shell-tabs"/
    end

    test "the other layouts draw it above the topbar" do
      assigns = %{}

      sidebar =
        rendered_to_string(~H|<.shell id="s">
  <:sidebar>m</:sidebar><:topbar>TOP</:topbar><:panel_tab>TAB</:panel_tab>x
</.shell>|)

      side =
        rendered_to_string(~H|<.shell layout="midone">
  <:sidebar>m</:sidebar><:topbar>TOP</:topbar><:panel_tab>TAB</:panel_tab>x
</.shell>|)

      top =
        rendered_to_string(~H|<.shell layout="midone" menu="top">
  <:topbar>TOP</:topbar><:panel_tab>TAB</:panel_tab>x
</.shell>|)

      for html <- [sidebar, side, top] do
        assert length(String.split(html, "TAB")) == 2
        refute html =~ "data-panel-tab"
      end
    end

    test "without the slot there is no element of its own" do
      assigns = %{}

      for html <- [
            rendered_to_string(~H|<.shell layout="aurora"><:rail>r</:rail>x</.shell>|),
            rendered_to_string(~H|<.shell layout="floating"><:rail>r</:rail>x</.shell>|),
            rendered_to_string(~H|<.shell_main id="p">x</.shell_main>|)
          ] do
        refute html =~ "panel-tab"
        refute html =~ "panel-dock"
      end
    end
  end

  describe "layout=\"midone\"" do
    test "menu side: the sidebar slot on bg-shell, the page a bg-page panel with a pop-up shadow" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell layout="midone" id="m">
  <:sidebar>
    <aside>menu</aside>
  </:sidebar>
  <:topbar>crumbs</:topbar>
  page
</.shell>|)

      assert html =~ ~s(data-layout="midone")
      assert html =~ ~s(data-menu="side")
      assert html =~ "bg-shell"
      assert html =~ "text-on-shell"
      assert html =~ "<aside>menu</aside>"
      assert html =~ "bg-page"
      assert html =~ "rounded-[1.5rem]"
      assert html =~ "md:rounded-[1.75rem]"
      assert html =~ "shadow-lg"
      assert html =~ "dark:shadow-none"
      assert html =~ "dark:ring-1 dark:ring-line dark:ring-inset"
      assert html =~ "overflow-y-auto"
      assert html =~ "h-(--lu-shell-min,640px)"
      assert html =~ "page"
    end

    test "the frame keeps the 0.42.7 shell color in the dark theme without a palette; other layouts do not" do
      assigns = %{}

      value =
        "[--lu-bg-shell:oklch(from_var(--color-gray-900)_0.1999_calc(c_*_1.164)_calc(h_+_5.502))]"

      guard = "not(:where([data-palette],[data-palette]_*))"
      # the theme on an ancestor: no important, so an inline `--lu-bg-shell` of the app still wins
      normal = "dark:[&amp;:#{guard}]:#{value}"

      # the theme on the frame itself: `!` so it beats the unlayered `[data-theme=dark]` rule on the same element
      own = "[&amp;[data-theme=dark]:not([style*=--lu-bg-shell]):#{guard}]:#{value}!"

      html = rendered_to_string(~H|<.shell layout="midone"><:sidebar>m</:sidebar>x</.shell>|)
      assert html =~ ~s(#{normal} )
      assert html =~ own
      refute html =~ "#{normal}!"

      html =
        rendered_to_string(
          ~H|<.shell layout="midone" data-theme="dark"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert html =~ ~s(data-theme="dark")
      assert html =~ normal
      assert html =~ own

      floating = rendered_to_string(~H|<.shell layout="floating"><:rail>r</:rail>x</.shell>|)
      aurora = rendered_to_string(~H|<.shell layout="aurora"><:rail>r</:rail>x</.shell>|)
      refute floating =~ "--lu-bg-shell:oklch"
      refute aurora =~ "--lu-bg-shell:oklch"
    end

    test "full is the viewport and min_height the height" do
      assigns = %{}

      html = rendered_to_string(~H|<.shell layout="midone" full><:sidebar>m</:sidebar>x</.shell>|)
      assert html =~ "h-dvh"
      assert html =~ ~s(data-full="true")

      html =
        rendered_to_string(
          ~H|<.shell layout="midone" min_height="720px"><:sidebar>m</:sidebar>x</.shell>|
        )

      assert html =~ "--lu-shell-min:720px"
    end

    test "the topbar is sticky and becomes a blurred card once scrolled (hook ScrollBar)" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell layout="midone" id="m">
  <:sidebar>m</:sidebar><:topbar>bar</:topbar>x
</.shell>|)

      assert html =~ ~s(data-part="shell-topbar")
      assert html =~ "sticky top-0"
      assert html =~ ~s(phx-hook="LedgerUI.ScrollBar")
      assert html =~ ~s(id="m-bar")
      assert html =~ "border-b border-line"
      assert html =~ "data-[scrolled]:rounded-2xl"
      assert html =~ "data-[scrolled]:backdrop-blur-lg"
      assert html =~ "data-[scrolled]:bg-page/90"
      refute html =~ "style="
    end

    test "no topbar, no bar and no hook" do
      assigns = %{}
      html = rendered_to_string(~H|<.shell layout="midone"><:sidebar>m</:sidebar>x</.shell>|)
      refute html =~ "ScrollBar"
      refute html =~ "shell-topbar"
    end

    test "without the slot the sidebar is the midone format of nav" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.shell
  layout="midone"
  nav={[%{label: "Home", icon: "home", navigate: "/"}]}
  current="/"
  brand={%{name: "Nexus"}}
  user={%{name: "Alex"}}
>
  x
</.shell>|)

      assert html =~ ~s(data-lu-format="midone")
      assert html =~ "sidebar-midone-layer"
      assert html =~ "Nexus"
    end

    test "menu top: brand, the entries in a row, the tab for the current one, the topbar at the right" do
      nav = [
        %{label: "Home", icon: "home", navigate: "/"},
        %{
          group: "Sales",
          icon: "kanban",
          items: [
            %{label: "Orders", navigate: "/orders", count: 3},
            %{label: "Quotes", navigate: "/q"}
          ]
        }
      ]

      assigns = %{nav: nav}

      html =
        rendered_to_string(
          ~H|<.shell layout="midone" menu="top" id="t" nav={@nav} current="/orders" brand={%{name: "Nexus"}}>
  <:topbar>actions</:topbar>
  page
</.shell>|
        )

      assert html =~ ~s(data-menu="top")
      assert html =~ ~s(data-part="shell-top")
      assert html =~ "Nexus"
      assert html =~ ~s(data-part="shell-top-link")
      assert html =~ ~s(data-part="shell-top-trigger")
      assert html =~ "Orders"
      refute html =~ "top-menu"
      assert html =~ "[--tab-radius:1.25rem]"
      assert html =~ "before:bg-[radial-gradient(circle_at_0_0"
      assert html =~ ~s(aria-current="page")
      assert html =~ "actions"
      refute html =~ "shell-topbar"
      refute html =~ "ScrollBar"
    end

    def t_midone(assigns) do
      ~H"""
      <.shell
        id="m"
        layout="midone"
        menu={@menu}
        full={@full}
        class={@class}
        main_class={@main_class}
        min_height={@min_height}
        nav={@nav}
        current={@current}
      >
        <:sidebar>side</:sidebar>
        <:topbar>bar</:topbar>
        {@body}
      </.shell>
      """
    end

    test "each source patches to the same page as a fresh render" do
      nav = [%{label: "Home", href: "/"}, %{label: "Orders", href: "/orders"}]

      base = %{
        menu: "side",
        full: false,
        class: nil,
        main_class: nil,
        min_height: nil,
        nav: nil,
        current: "/",
        body: "page"
      }

      each_source(&t_midone/1, base,
        menu: "top",
        full: true,
        class: "z",
        main_class: "y",
        min_height: "700px",
        body: "other"
      )

      each_source(&t_midone/1, %{base | menu: "top"}, nav: nav)
      each_source(&t_midone/1, %{base | menu: "top", nav: nav}, current: "/orders")
    end

    test "the preview is the rail wireframe and the other layouts are unchanged" do
      assigns = %{}
      html = rendered_to_string(~H|<.shell variant="preview" layout="midone" />|)
      assert html =~ "shell-wire-rail"

      plain = rendered_to_string(~H|<.shell nav={[%{label: "Home", href: "/"}]}>x</.shell>|)
      refute plain =~ "midone"
      refute plain =~ "ScrollBar"
    end
  end
end
