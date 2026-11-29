defmodule LedgerUI.Components.FolderTabsTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.FolderTabs
  alias Phoenix.LiveView.JS

  defp norm(rendered) do
    rendered
    |> rendered_to_string()
    |> String.replace(~r/\s+/, " ")
    |> String.replace(~r/>\s+/, ">")
    |> String.replace(~r/\s+</, "<")
  end

  # the opening tag of the n-th element with `data-part`
  defp tag(html, part, n \\ 0) do
    ~r/<[a-z0-9]+[^>]*data-part="#{part}"[^>]*>/ |> Regex.scan(html) |> Enum.at(n) |> hd()
  end

  defp tabs_of(html), do: Regex.scan(~r/<(?:button|a)[^>]*data-part="folder-tab"[^>]*>/, html)

  defp page(assigns) do
    ~H"""
    <.folder_tabs id="p" active={@active} size={@size} max={@max} on_change="tab">
      <:tab id="geral" label="Visão geral" count={12} icon="map" />
      <:tab id="receita" label="Receita" />
      <:tab id="insights" label="Insights" />
      <:tab id="metas" label="Metas" count="3" />
      <:tab id="logs" label="Logs" />
      <:content>conteúdo</:content>
    </.folder_tabs>
    """
  end

  defp render_page(extra \\ %{}) do
    assigns = Map.merge(%{active: "receita", size: "md", max: nil}, extra)
    norm(~H|<.page active={@active} size={@size} max={@max} />|)
  end

  test "the active tab: aria-selected, data-state, roving tabindex, panel fill" do
    html = render_page()
    [geral, receita | _] = tabs_of(html) |> Enum.map(&hd/1)

    assert receita =~ ~s(aria-selected="true")
    assert receita =~ ~s(data-state="on")
    assert receita =~ ~s(tabindex="0")
    assert geral =~ ~s(aria-selected="false")
    refute geral =~ "data-state"
    assert geral =~ ~s(tabindex="-1")
    assert html =~ ~s(class="pointer-events-none)
    assert html =~ "group-data-[state=on]/ft:fill-panel"
  end

  test "the first tab is active when active is nil or unknown" do
    for a <- [nil, "nope"] do
      [first | rest] = render_page(%{active: a}) |> tabs_of() |> Enum.map(&hd/1)
      assert first =~ ~s(aria-selected="true")
      assert Enum.all?(rest, &(&1 =~ ~s(aria-selected="false")))
    end
  end

  defp closed_paths(html),
    do: Regex.scan(~r/<path d="[^"]*Z" class="([^"]*)"/, html) |> Enum.map(&Enum.at(&1, 1))

  defp open_paths(html),
    do: Regex.scan(~r/<path d="[^"Z]*" class="([^"]*)"/, html) |> Enum.map(&Enum.at(&1, 1))

  test "inactive tabs: relative tones (1, 2, 3 from the 4th tab), mixed with bg-panel; z-index falls" do
    html = render_page(%{active: "receita"})
    paths = closed_paths(html)

    pct = fn c ->
      Regex.run(~r/(?<![:\w-])fill-\[color-mix\(in_oklab,var\(--lu-bg-panel\)_(\d+)%,/, c)
      |> Enum.at(1)
    end

    dark = fn c ->
      Regex.run(~r/dark:fill-\[color-mix\(in_oklab,var\(--lu-bg-panel\)_(\d+)%,/, c) |> Enum.at(1)
    end

    assert length(paths) == 5
    assert Enum.map([0, 2, 3, 4], &pct.(Enum.at(paths, &1))) == ~w(55 28 12 12)
    assert Enum.map([0, 2, 3, 4], &dark.(Enum.at(paths, &1))) == ~w(66 40 20 20)
    refute Enum.at(paths, 1) =~ "color-mix(in_oklab,var(--lu-bg-panel)_55%"
    assert Enum.at(paths, 1) =~ "fill-panel"

    for c <- paths -- [Enum.at(paths, 1)] do
      assert c =~ "color-mix(in_oklab,var(--lu-bg-panel)_"
      assert c =~ ",var(--lu-tab-base))"
      refute c =~ "fill-tab-"
    end

    assert html =~
             "group-[:not([data-state=on]):hover]/ft:fill-[color-mix(in_oklab,var(--lu-bg-panel)_82%"

    assert html =~
             "dark:group-[:not([data-state=on]):hover]/ft:fill-[color-mix(in_oklab,var(--lu-bg-panel)_86%"

    assert html =~ ~s(style="--z:5")
    assert html =~ ~s(style="--z:1")
  end

  test "the shadow is a drop-shadow on the fill and the svg is clipped" do
    html = render_page()
    assert html =~ "[filter:drop-shadow(3px_0_4px_var(--lu-tab-shade))]"
    assert html =~ "group-data-[state=on]/ft:[filter:drop-shadow(3px_0_5px_var(--lu-tab-shade))]"
    assert html =~ "[clip-path:inset(-12px_-24px_0_-12px)]"
    assert html =~ "overflow-visible"
  end

  test "an open edge path per tab; the focus ring is on it, not on the filled path" do
    html = render_page()
    edges = open_paths(html)
    closed = closed_paths(html)
    assert length(edges) == 5

    for e <- edges do
      assert e =~ "fill-none"
      assert e =~ "stroke-tab-edge"
      assert e =~ "stroke-1"
      assert e =~ "group-data-[state=on]/ft:stroke-tab-hi"
      assert e =~ "group-focus-visible/ft:stroke-focus-ring"
      assert e =~ "group-focus-visible/ft:stroke-2"
    end

    for c <- closed, do: refute(c =~ "stroke")

    assert html =~
             ~s(<path d="M0 54 L0 18 Q0 0 18 0 L192 0 C231 0 232.6 54 270 54" class="fill-none)
  end

  test "labels: muted, ink-2 on hover, ink when active; round counter" do
    html = render_page()
    t = tag(html, "folder-tab")
    assert t =~ "text-muted"
    assert t =~ "not-data-[state=on]:hover:text-ink-2"
    assert t =~ "data-[state=on]:text-ink"
    c = tag(html, "folder-tab-count")
    assert c =~ "h-5"
    assert c =~ "min-w-5"
    assert c =~ "px-1.5"
    assert c =~ "rounded-[10px]"
    assert c =~ "text-[11.5px]"
    assert c =~ "bg-[color-mix(in_oklab,var(--lu-ink)_7%,transparent)]"
    assert c =~ "text-ink-2"
  end

  test "the SVG is decorative and has the md path" do
    html = render_page()
    assert html =~ ~s(aria-hidden="true")

    assert html =~ ~s(d="M0 54 L0 18 Q0 0 18 0 L192 0 C231 0 232.6 54 270 54 Z")

    assert html =~ ~s(viewBox="0 0 270 54")
  end

  test "size sm: 220x44, overlap -38px, padding 40, the sm path" do
    html = render_page(%{size: "sm"})
    t = tag(html, "folder-tab")
    assert t =~ "h-11"
    assert t =~ "w-[220px]"
    assert t =~ "-mr-[38px]"
    assert t =~ "pl-10"
    assert html =~ ~s(viewBox="0 0 220 44")

    assert html =~
             ~s(d="M0 44 L0 14 Q0 0 14 0 L156 0 C188 0 189.3 44 220 44 Z")
  end

  test "size md: 270x54, overlap -46px, padding 52" do
    t = tag(render_page(), "folder-tab")
    assert t =~ "h-[54px]"
    assert t =~ "w-[270px]"
    assert t =~ "-mr-[46px]"
    assert t =~ "pl-[52px]"
  end

  test "count and icon" do
    html = render_page()
    assert html =~ ~r/data-part="folder-tab-count"[^>]*>12</
    assert html =~ ~r/data-part="folder-tab-count"[^>]*>3</
    assert html =~ "group-data-[state=on]/ft:bg-ink"
    assert html =~ "group-data-[state=on]/ft:text-panel"
    assert html =~ ~s(data-icon="map")
    assert length(Regex.scan(~r/data-part="folder-tab-count"/, html)) == 2
  end

  test "ARIA: tablist, tabs, tabpanel labelled by the active tab, aria-controls" do
    html = render_page()
    assert tag(html, "folder-tabs-list") =~ ~s(role="tablist")
    assert length(Regex.scan(~r/role="tab"/, html)) == 5
    panel = tag(html, "folder-tabs-panel")
    assert panel =~ ~s(role="tabpanel")
    assert panel =~ ~s(id="p-panel")
    assert panel =~ ~s(aria-labelledby="p-tab-receita")
    assert tabs_of(html) |> Enum.map(&hd/1) |> Enum.at(1) =~ ~s(aria-controls="p-panel")
    assert html =~ ~s(phx-hook="LedgerUI.Tabs")
  end

  test "without :content there is no panel and no aria-controls" do
    assigns = %{}

    html =
      norm(~H"""
      <.folder_tabs id="p" on_change="tab">
        <:tab id="a" label="A" />
        <:tab id="b" label="B" />
      </.folder_tabs>
      """)

    refute html =~ "tabpanel"
    refute html =~ "aria-controls"
  end

  test "on_change: buttons with phx-click and phx-value-tab (and phx-target)" do
    assigns = %{}

    html =
      norm(~H"""
      <.folder_tabs id="p" on_change="tab" target="#me">
        <:tab id="a" label="A" />
        <:tab id="b" label="B" />
      </.folder_tabs>
      """)

    assert [a, b] = tabs_of(html) |> Enum.map(&hd/1)
    assert a =~ ~s(phx-click="tab") and a =~ ~s(phx-value-tab="a") and a =~ ~s(phx-target="#me")
    assert b =~ ~s(phx-value-tab="b")
    assert a =~ "<button"
  end

  test "patch: links with data-phx-link, no phx-click" do
    assigns = %{}

    html =
      norm(~H"""
      <.folder_tabs id="p" active="b">
        <:tab id="a" label="A" patch="/x?tab=a" />
        <:tab id="b" label="B" patch="/x?tab=b" />
      </.folder_tabs>
      """)

    assert [a, b] = tabs_of(html) |> Enum.map(&hd/1)
    assert a =~ "<a "
    assert a =~ ~s(href="/x?tab=a")
    assert a =~ ~s(data-phx-link="patch")
    assert a =~ ~s(role="tab")
    refute a =~ "phx-click"
    assert b =~ ~s(aria-selected="true")
  end

  test "a %JS{} in on_change raises" do
    assigns = %{js: JS.push("x")}

    assert_raise ArgumentError, ~r/on_change/, fn ->
      rendered_to_string(~H"""
      <.folder_tabs id="p" on_change={@js}>
        <:tab id="a" label="A" />
      </.folder_tabs>
      """)
    end
  end

  describe "max (overflow)" do
    test "no overflow when the tabs fit" do
      html = render_page(%{max: 5})
      refute html =~ "folder-tabs-more"
      assert length(tabs_of(html)) == 5
    end

    test "+N button with the remaining tabs in a dropdown" do
      html = render_page(%{max: 3, active: "geral"})
      assert length(tabs_of(html)) == 3
      assert tag(html, "folder-tabs-more") =~ ~s(aria-label="More tabs")
      assert html =~ ~r/data-part="folder-tabs-more".*?\+2/
      assert tag(html, "folder-tabs-more") =~ ~s(aria-haspopup="menu")
      assert html =~ ~s(id="p-more")
      menu = html |> String.split(~s(id="p-more"), parts: 2) |> List.last()
      assert menu =~ "Metas"
      assert menu =~ "Logs"
      refute menu =~ "Receita"
      assert menu =~ ~s(phx-click="tab")
      assert menu =~ ~s(phx-value-tab="metas")
    end

    test "an active tab in the overflow takes the last visible place" do
      html = render_page(%{max: 3, active: "logs"})
      [a, b, c] = tabs_of(html) |> Enum.map(&hd/1)
      assert a =~ ~s(id="p-tab-geral")
      assert b =~ ~s(id="p-tab-receita")
      assert c =~ ~s(id="p-tab-logs") and c =~ ~s(aria-selected="true")
      menu = html |> String.split(~s(id="p-more"), parts: 2) |> List.last()
      assert menu =~ "Insights"
      assert menu =~ "Metas"
      assert html =~ ~r/data-part="folder-tabs-more".*?\+2/
      refute menu =~ "Logs"
    end

    test "overflow items with patch are links" do
      assigns = %{}

      html =
        norm(~H"""
        <.folder_tabs id="p" max={1} active="a">
          <:tab id="a" label="A" patch="/x?tab=a" />
          <:tab id="b" label="B" patch="/x?tab=b" />
        </.folder_tabs>
        """)

      assert html =~ ~s(href="/x?tab=b")
    end
  end

  test "pt_BR locale: the +N label" do
    assigns = %{}

    html =
      norm(~H"""
      <.folder_tabs id="p" max={1} locale="pt_BR">
        <:tab id="a" label="A" />
        <:tab id="b" label="B" />
      </.folder_tabs>
      """)

    assert html =~ ~s(aria-label="Mais abas")
  end

  describe "tracked changes" do
    import LedgerUI.DiffCase, only: [check: 3, each_source: 3]

    defp fun(assigns), do: page(assigns)

    test "switching the active tab patches like a fresh render" do
      base = %{active: "geral", size: "md", max: nil}
      check(&fun/1, base, active: "insights")
      check(&fun/1, %{base | active: "receita"}, active: nil)
    end

    test "switching the active tab with overflow patches like a fresh render" do
      base = %{active: "geral", size: "md", max: 3}
      check(&fun/1, base, active: "logs")
      check(&fun/1, %{base | active: "logs"}, active: "receita")
      check(&fun/1, base, max: 2)
    end

    test "size and max patch like a fresh render" do
      base = %{active: "geral", size: "md", max: nil}
      check(&fun/1, base, size: "sm")
      check(&fun/1, base, max: 2)
      each_source(&fun/1, base, active: "metas", size: "sm", max: 2)
    end
  end
end
