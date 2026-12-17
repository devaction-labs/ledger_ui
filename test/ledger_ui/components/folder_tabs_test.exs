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

  defp svgs(html),
    do: Regex.scan(~r/<svg class="(pointer-events-none[^"]*)"/, html) |> Enum.map(&hd(tl(&1)))

  @md_clip "[clip-path:path(&#39;M-24_-20_L-24_0_C-6_0_0_5_7_16_L26_45_C32_52_37_54_46_54_L310_56_L310_-20_Z&#39;)]"
  @sm_clip "[clip-path:path(&#39;M-32_-20_L-32_0_C-14_0_-8_5_-1_16_L18_35_C24_42_29_44_38_44_L260_46_L260_-20_Z&#39;)]"

  test "inactive tabs: tab-1 mixed with bg-panel, then translucent ink; z-index falls" do
    html = render_page(%{active: "receita"})
    paths = closed_paths(html)
    assert length(paths) == 5

    tab1 = "fill-[color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_4%)]"
    tab1d = "dark:fill-[color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_4.5%)]"
    tab2 = "fill-[color-mix(in_oklab,var(--lu-ink)_5%,transparent)]"
    tab2d = "dark:fill-[color-mix(in_oklab,var(--lu-ink)_4%,transparent)]"

    # geral = tab-1, receita = active, insights/metas/logs = tab-2 (tab-3 = tab-2)
    assert Enum.at(paths, 0) =~ tab1 and Enum.at(paths, 0) =~ tab1d
    assert Enum.at(paths, 1) =~ "fill-panel"
    refute Enum.at(paths, 1) =~ "color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_4%)"

    for i <- [2, 3, 4] do
      assert Enum.at(paths, i) =~ tab2 and Enum.at(paths, i) =~ tab2d
      refute Enum.at(paths, i) =~ "var(--lu-bg-panel),var(--lu-ink)_4"
    end

    for c <- paths, do: refute(c =~ "tab-base" or c =~ "fill-tab-")

    assert html =~
             "group-[:not([data-state=on]):hover]/ft:fill-[color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_1.5%)]"

    assert html =~
             "dark:group-[:not([data-state=on]):hover]/ft:fill-[color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_8%)]"

    assert html =~ ~s(style="--z:5")
    assert html =~ ~s(style="--z:1")
  end

  test "the 2nd inactive tab onward is clipped by the curve of the previous one" do
    html = render_page(%{active: "geral"})
    # geral (active), receita (tab-1), insights, metas, logs (translucent)
    [s0, s1 | rest] = svgs(html)
    refute s0 =~ "clip-path"
    refute s1 =~ "clip-path"
    assert length(rest) == 3
    for s <- rest, do: assert(s =~ @md_clip)

    # active in the middle (insights): geral = tab-1 and the active one are not clipped;
    # receita (2nd inactive, left of the active one), metas and logs are
    html = render_page(%{active: "insights"})
    [a, b, c, d, e] = svgs(html)
    for s <- [a, c], do: refute(s =~ "clip-path")
    for s <- [b, d, e], do: assert(s =~ @md_clip)

    sm = render_page(%{size: "sm", active: "geral"})
    assert Enum.count(svgs(sm), &(&1 =~ @sm_clip)) == 3
    refute sm =~ @md_clip
  end

  test "the fill goes 1px below the base only on the opaque tabs (active, tab-1); translucent ones end at the base" do
    long =
      "M0 55 L0 18 Q0 0 18 0 L200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54 L270 55 Z"

    short = "M0 54 L0 18 Q0 0 18 0 L200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54 Z"

    # receita active: geral = tab-1, then 3 translucent
    ds = render_page(%{active: "receita"}) |> then(&Regex.scan(~r/<path d="(M0 [^"]*Z)"/, &1))
    assert Enum.map(ds, &Enum.at(&1, 1)) == [long, long, short, short, short]

    sm = render_page(%{size: "sm", active: "geral"})

    assert sm =~
             ~s(d="M0 45 L0 14 Q0 0 14 0 L150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44 L220 45 Z")

    assert sm =~
             ~s(d="M0 44 L0 14 Q0 0 14 0 L150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44 Z")
  end

  test "no drop-shadow, no svg clip inset, no edge stroke; the svg is overflow-visible" do
    html = render_page()
    refute html =~ "drop-shadow"
    refute html =~ "inset(-12px"
    refute html =~ "tab-edge"
    refute html =~ "tab-hi"
    refute html =~ "tab-shade"
    refute html =~ "tab-base"
    assert html =~ "overflow-visible"
  end

  test "an open path per tab: transparent stroke, focus-ring on focus-visible only" do
    html = render_page()
    edges = open_paths(html)
    closed = closed_paths(html)
    assert length(edges) == 5

    for e <- edges do
      assert e =~ "fill-none"
      assert e =~ "stroke-transparent"
      assert e =~ "stroke-2"
      assert e =~ "group-focus-visible/ft:stroke-focus-ring"
    end

    for c <- closed, do: refute(c =~ "stroke")

    assert html =~
             ~s(<path d="M0 54 L0 18 Q0 0 18 0 L200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54" class="fill-none)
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

    assert html =~
             ~s(d="M0 55 L0 18 Q0 0 18 0 L200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54 L270 55 Z")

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
             ~s(d="M0 45 L0 14 Q0 0 14 0 L150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44 L220 45 Z")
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

  describe "persist" do
    defp persisted(assigns) do
      ~H"""
      <.folder_tabs id="p" active={@active} on_change="tab" persist={@persist}>
        <:tab id="geral" label="Visão geral" />
        <:tab id="receita" label="Receita" />
      </.folder_tabs>
      """
    end

    test "off by default: the root has no data-lu-persist" do
      refute render_page() =~ "data-lu-persist"
    end

    test "persist marks the root for the hook" do
      assigns = %{}
      html = norm(~H|<.persisted active="geral" persist />|)
      assert tag(html, "folder-tabs") =~ ~s(phx-hook="LedgerUI.Tabs")
      assert tag(html, "folder-tabs") =~ "data-lu-persist"
    end

    test "persist is ignored when a tab is a link: the URL is the state" do
      assigns = %{}

      html =
        norm(~H"""
        <.folder_tabs id="p" active="geral" on_change="tab" persist>
          <:tab id="geral" label="Visão geral" />
          <:tab id="receita" label="Receita" patch="/painel?aba=receita" />
        </.folder_tabs>
        """)

      refute html =~ "data-lu-persist"
    end

    test "persist patches like a fresh render" do
      import LedgerUI.DiffCase, only: [check: 3, each_source: 3]
      base = %{active: "geral", persist: false}
      check(&persisted/1, base, persist: true)
      check(&persisted/1, %{base | persist: true}, persist: false)
      each_source(&persisted/1, base, active: "receita", persist: true)
    end
  end

  describe "view transition" do
    @name "data-[state=on]:[view-transition-name:lu-tab]"

    test "every tab carries the name for its active state, and only for it" do
      html = render_page()
      tabs = tabs_of(html)
      assert length(tabs) == 5
      for [t] <- tabs, do: assert(t =~ @name)
      # the utility is conditional on data-state, which only the active tab has
      assert Enum.count(tabs, fn [t] -> t =~ ~s(data-state="on") end) == 1
      refute html =~ ~r/(?<!:)\[view-transition-name:lu-tab\]/
    end

    test "view_transition={false} leaves the name out" do
      assigns = %{}

      html =
        norm(~H"""
        <.folder_tabs id="p" active="geral" on_change="tab" view_transition={false}>
          <:tab id="geral" label="Visão geral" />
          <:tab id="receita" label="Receita" />
        </.folder_tabs>
        """)

      refute html =~ "view-transition-name"
    end

    test "view_transition patches like a fresh render" do
      import LedgerUI.DiffCase, only: [check: 3]

      fun = fn assigns ->
        ~H"""
        <.folder_tabs id="p" active="geral" on_change="tab" view_transition={@vt}>
          <:tab id="geral" label="Visão geral" />
          <:tab id="receita" label="Receita" />
        </.folder_tabs>
        """
      end

      check(fun, %{vt: true}, vt: false)
      check(fun, %{vt: false}, vt: true)
    end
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

  describe "max={:auto}" do
    test "renders every tab, a hook on the bar and one hidden menu entry per tab" do
      html = render_page(%{max: :auto, size: "sm"})
      assert length(tabs_of(html)) == 5
      bar = tag(html, "folder-tabs-list", 0)
      refute bar =~ "hidden"
      assert html =~ ~s(id="p-bar")
      assert html =~ ~s(phx-hook="LedgerUI.FolderTabsFit")
      assert html =~ ~s(data-lu-fit="160 220 38")
      assert bar =~ "overflow-x-clip"
      assert bar =~ "min-w-0"

      # room inside the clip for the tail (slanted edge) of the last tab, which sticks out by its overlap (#187)
      assert bar =~ "pr-[38px]"
      assert tag(render_page(%{max: :auto, size: "md"}), "folder-tabs-list", 0) =~ "pr-[46px]"
      assert tag(html, "folder-tabs") =~ "min-w-0"
      assert Regex.scan(~r/data-fit-tab="[a-z]+"/, html) |> length() == 5
      assert html =~ ~s(<span data-part="folder-tabs-more-count">0</span>)
      # the menu anchor starts hidden (the hook shows it when a tab is hidden)
      assert Regex.match?(
               ~r/<[a-z]+[^>]*hidden[^>]*data-fit-more="1"|<[a-z]+[^>]*data-fit-more="1"[^>]*hidden/,
               html
             )
    end

    test "tabs get a width from --ft-w, the shape stretches and the label shrinks with it" do
      html = render_page(%{max: :auto, size: "md"})
      [first | _] = tabs_of(html) |> Enum.map(&hd/1)
      assert first =~ "w-[var(--ft-w,270px)]"
      assert html =~ "max-w-[calc(var(--ft-w,270px)-120px)]"
      assert html =~ ~s(data-lu-fit="210 270 46")
    end

    test "the outline is three pieces: fixed ends, only the middle stretches (#185)" do
      for {size, l, r} <- [{"md", "w-[18px]", "w-[70px]"}, {"sm", "w-[14px]", "w-[70px]"}] do
        html = render_page(%{max: :auto, size: size})
        [first | _] = tabs_of(html) |> Enum.map(&hd/1)
        assert first =~ "w-[var(--ft-w,"

        # per tab: left (fixed), middle (stretches between the ends), right (fixed, anchored right)
        assert html =~ "left-0 #{l}"
        assert html =~ "right-0 #{r}"
        assert html =~ "w-[calc(100%-"
        assert length(Regex.scan(~r/preserveAspectRatio="none"/, html)) == 15

        # the clip sits on the wrapper of the pieces, so it is relative to the left edge of the tab
        assert html =~ ~r/<span class="pointer-events-none absolute inset-0 \[clip-path:path\(/
      end
    end

    test "the active tab keeps data-state and the content" do
      html = render_page(%{max: :auto, active: "metas"})
      assert html =~ ~s(data-state="on")
      assert html =~ "conteúdo"
      assert html =~ ~s(aria-controls="p-panel")
    end

    test "without :auto nothing of it is rendered" do
      for max <- [nil, 3] do
        html = render_page(%{max: max})
        refute html =~ "FolderTabsFit"
        refute html =~ "data-lu-fit"
        refute html =~ "data-fit-"
        refute html =~ "preserveAspectRatio"
        refute html =~ "--ft-w"
        refute html =~ "overflow-x-clip"
        refute tag(html, "folder-tabs-list", 0) =~ "pr-["
      end
    end

    test "an integer max still splits on the server" do
      html = render_page(%{max: 3})
      assert length(tabs_of(html)) == 3
      assert html =~ "+2"
    end
  end
end
