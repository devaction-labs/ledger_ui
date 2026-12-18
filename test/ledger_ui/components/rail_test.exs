defmodule LedgerUI.Components.RailTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Rail

  defp html(fun), do: fun.(%{}) |> rendered_to_string()

  defp basic(extra \\ []) do
    assigns = Map.new(extra)

    html(fn _ ->
      ~H"""
      <.rail
        id="rail"
        current={assigns[:current]}
        variant={assigns[:variant] || "compact"}
        shape={assigns[:shape] || "rounded"}
      >
        <:top><span id="brand">B</span></:top>
        <:item
          path="/contatos"
          icon="users"
          label="Contatos"
          alert={true}
          count={214}
          preview_title="Contatos"
          preview_description="Clientes e pessoas"
        >
          <i id="art">art</i>
        </:item>
        <:item path="/contratos" icon="huge-home-01" label="Contratos" />
        <:item
          path="/relatorios"
          icon="shield"
          label="Relatórios"
          disabled={true}
          preview_title="Relatórios"
        />
        <:bottom><span id="foot">F</span></:bottom>
      </.rail>
      """
    end)
  end

  test "default render: nav with hook, three groups, links with navigate" do
    html = basic()
    assert html =~ ~s(<nav id="rail")
    assert html =~ ~s(aria-label="Main navigation")
    assert html =~ ~s(phx-hook="LedgerUI.RailPreview")
    assert html =~ ~s(data-variant="compact")
    assert html =~ ~s(data-shape="rounded")
    assert html =~ ~s(data-lu-delay="80")
    assert html =~ "w-12"
    assert html =~ ~s(data-group="top")
    assert html =~ ~s(data-group="nav")
    assert html =~ ~s(data-group="bottom")
    assert html =~ ~s(id="brand")
    assert html =~ ~s(id="foot")
    assert html =~ ~s(href="/contatos")
    assert html =~ ~s(data-phx-link="redirect")
    # the Panelo rail: flat groups, 36px buttons of radius 9, no glass
    assert html =~ "size-9"
    assert html =~ "rounded-[9px]"
    refute html =~ "backdrop-blur"
    refute html =~ "bg-glass"
    refute html =~ "border-glass-line"
    refute html =~ "rounded-full border"
  end

  test "expanded: 232px, label visible and count" do
    html = basic(variant: "expanded")
    assert html =~ "w-[232px]"
    assert html =~ "w-full"
    assert html =~ ~r/<span data-part="rail-label" class="max-md:sr-only[^"]*">Contatos<\/span>/
    assert html =~ ~r/tabular-nums">214<\/span>/
  end

  describe "expanded collapses on the client (data-collapsed on an ancestor)" do
    test "the rail goes to 48px and fills the rail column of the aurora shell" do
      [nav] = Regex.run(~r/<nav[^>]*>/, basic(variant: "expanded"))

      assert nav =~ "md:in-data-[collapsed]:w-12"
      assert nav =~ "md:in-[[data-part=shell-rail]]:w-full"
      assert nav =~ "md:transition-[width]"
      assert nav =~ "md:ease-[cubic-bezier(.2,.8,.2,1)]"
      assert nav =~ "motion-reduce:transition-none"
    end

    test "labels and counts leave with opacity and a clip, and stay in the DOM" do
      html = basic(variant: "expanded")
      [label] = Regex.run(~r/<span[^>]*data-part="rail-label"[^>]*>/, html)
      [meta] = Regex.run(~r/<span[^>]*data-part="rail-meta"[^>]*>/, html)

      for part <- [label, meta] do
        assert part =~ "md:[clip-path:inset(0)]"
        assert part =~ "md:in-data-[collapsed]:opacity-0"
        assert part =~ "md:in-data-[collapsed]:[clip-path:inset(0_100%_0_0)]"
        assert part =~ "md:transition-[opacity,clip-path]"
        refute part =~ "in-data-[collapsed]:hidden"
      end
    end

    test "the icon of a collapsed item sits where compact has it" do
      [item] = Regex.run(~r/<a[^>]*href="\/contatos"[^>]*>/, basic(variant: "expanded"))
      assert item =~ "md:in-data-[collapsed]:px-[15px]"
      assert item =~ "md:in-data-[collapsed]:overflow-hidden"
    end

    test "compact ignores data-collapsed" do
      refute basic() =~ "in-data-[collapsed]"
    end
  end

  test "compact: the label is for screen readers, no visible count" do
    html = basic()
    assert html =~ ~r/<span class="sr-only">Contatos<span> \(214\)<\/span><\/span>/
    refute html =~ ~r/tabular-nums">214/
  end

  test "pill makes groups and items fully round" do
    html = basic(shape: "pill")
    assert html =~ ~s(data-shape="pill")
    assert html =~ ~r/data-group="nav" class="[^"]*rounded-\[27px\]/
    assert html =~ ~r/data-rail-item[^>]*class="[^"]*rounded-full/
    refute html =~ ~r/data-part="rail-group"[^>]*rounded-\[18px\]/
  end

  test "the active item follows current: exact, prefix on a segment boundary, longest wins" do
    html = basic(current: "/contatos")

    assert html =~
             ~r/aria-current="page"[^>]*href="\/contatos"|href="\/contatos"[^>]*aria-current="page"/

    assert length(Regex.scan(~r/aria-current="page"/, html)) == 1
    assert html =~ "bg-ink/8 text-ink"

    assert basic(current: "/contatos/3?tab=a") =~ ~r/aria-current="page"/
    refute basic(current: "/contatos-2") =~ "aria-current"
    refute basic(current: nil) =~ "aria-current"

    assigns = %{}

    html =
      html(fn _ ->
        ~H"""
        <.rail id="r" current="/a/b/c">
          <:item path="/a" icon="home" label="A" />
          <:item path="/a/b" icon="home" label="AB" />
          <:item path="/" icon="home" label="Root" />
        </.rail>
        """
      end)

    assert length(Regex.scan(~r/aria-current="page"/, html)) == 1
    assert html =~ ~r/aria-current="page"[^>]*href="\/a\/b"|href="\/a\/b"[^>]*aria-current="page"/
  end

  test "alert draws the dot with a ring and a text for screen readers" do
    html = basic()
    assert html =~ ~s(data-part="rail-alert")
    assert html =~ "size-1.5"
    assert html =~ "bg-neg"
    assert html =~ "Needs attention"
    assert length(Regex.scan(~r/data-part="rail-alert"/, html)) == 1
  end

  test "disabled is dimmed, not a link and aria-disabled" do
    html = basic()
    assert html =~ ~r/<span role="link" aria-disabled="true"[^>]*data-disabled/
    assert html =~ "opacity-35"
    refute html =~ ~s(href="/relatorios")
  end

  test "previews are in the DOM, hidden, and the items describe themselves with them" do
    html = basic()
    assert html =~ ~s(id="rail-pv-0")
    assert html =~ ~s(aria-describedby="rail-pv-0")
    assert html =~ ~s(id="rail-pv-2")
    assert html =~ ~s(aria-describedby="rail-pv-2")
    # the item without title and description has none
    refute html =~ "rail-pv-1"
    assert html =~ ~s(role="tooltip")
    assert html =~ ~s(data-part="rail-preview")
    # top layer: above every stacking context (the main column) and overflow
    assert html =~ ~r/<div[^>]*id="rail-pv-0"[^>]*popover="manual"/
    assert html =~ "w-[220px]"
    refute html =~ "w-[236px]"
    assert html =~ "bg-tip "
    refute html =~ "bg-tip-glass"
    assert html =~ "hidden"
    assert html =~ ~r/<i id="art">art<\/i>/
    assert html =~ ~r/text-\[15px\][^>]*>Contatos<\/b>/
    assert html =~ "Clientes e pessoas"
    assert html =~ "text-white/62"
    # a preview outside the groups: backdrop-filter would capture its `fixed`
    [_, after_nav] = String.split(html, ~s(data-group="bottom"), parts: 2)
    assert after_nav =~ "rail-pv-0"
  end

  test "without any preview there is no popover in the HTML" do
    html =
      html(fn _ ->
        assigns = %{}

        ~H"""
        <.rail id="rail">
          <:item path="/a" icon="users" label="A" />
        </.rail>
        """
      end)

    refute html =~ "popover"
    refute html =~ ~s(role="tooltip")
  end

  test "mobile: bottom bar classes and no top group" do
    html = basic()
    assert html =~ "max-md:fixed"
    assert html =~ "max-md:h-16"
    assert html =~ "max-md:rounded-xl"
    assert html =~ ~r/data-group="top" class="[^"]*max-md:hidden/
  end

  test "preview_delay goes to the hook and an empty rail renders" do
    assigns = %{}

    html =
      html(fn _ -> ~H|<.rail id="r" preview_delay={300} />| end)

    assert html =~ ~s(data-lu-delay="300")
    refute html =~ "data-group"
  end

  test "prefetch is opt-in: data-lu-prefetch on the nav only when asked" do
    assigns = %{}
    refute basic() =~ "data-lu-prefetch"

    on = html(fn _ -> ~H|<.rail id="r" prefetch />| end)
    assert on =~ ~r/<nav id="r"[^>]*data-lu-prefetch/

    off = html(fn _ -> ~H|<.rail id="r" prefetch={false} />| end)
    refute off =~ "data-lu-prefetch"
  end

  test "pt_BR texts" do
    assigns = %{}

    html =
      html(fn _ ->
        ~H|<.rail id="r" locale="pt_BR"><:item path="/a" icon="home" label="A" alert={true} /></.rail>|
      end)

    assert html =~ ~s(aria-label="Navegação principal")
    assert html =~ "Requer atenção"
  end

  # -- snapshots of the Panelo rail (no `group`: no divider, no extra markup) ----------------------------
  # Regenerate with `LU_REGEN_FIXTURES=1 mix test test/ledger_ui/components/rail_test.exs`.

  @fixtures Path.expand("../../fixtures", __DIR__)

  defp fixture(name) do
    @fixtures |> Path.join(name) |> File.read!() |> LedgerUI.HTMLNormalizer.normalize()
  end

  defp regen(html, name) do
    if System.get_env("LU_REGEN_FIXTURES") == "1",
      do: File.write!(Path.join(@fixtures, name), html)

    html
  end

  defp snapshot_rail(variant, shape) do
    assigns = %{variant: variant, shape: shape}

    html(fn _ ->
      ~H"""
      <.rail id="rail" current="/contatos" variant={@variant} shape={@shape}>
        <:top><span id="brand">B</span></:top>
        <:item
          path="/contatos"
          icon="users"
          label="Contatos"
          alert={true}
          count={214}
          preview_title="Contatos"
          preview_description="Clientes e pessoas"
        >
          <i id="art">art</i>
        </:item>
        <:item path="/contratos" icon="huge-home-01" label="Contratos" />
        <:item
          path="/relatorios"
          icon="shield"
          label="Relatórios"
          disabled={true}
          preview_title="Relatórios"
        />
        <:bottom><span id="foot">F</span></:bottom>
      </.rail>
      """
    end)
  end

  describe "without `group`, the markup is the snapshot" do
    test "compact / rounded" do
      html = snapshot_rail("compact", "rounded")
      refute html =~ "rail-divider"

      assert html |> LedgerUI.HTMLNormalizer.normalize() |> regen("rail_compact_panelo.html") ==
               fixture("rail_compact_panelo.html")
    end

    test "expanded / pill" do
      html = snapshot_rail("expanded", "pill")
      refute html =~ "rail-divider"

      assert html
             |> LedgerUI.HTMLNormalizer.normalize()
             |> regen("rail_expanded_pill_panelo.html") ==
               fixture("rail_expanded_pill_panelo.html")
    end
  end

  # -- #171: groups of items -------------------------------------------------------------------------

  describe "group on the :item" do
    defp grouped(groups, extra \\ []) do
      assigns = %{items: Enum.with_index(groups), variant: extra[:variant] || "compact"}

      html(fn _ ->
        ~H"""
        <.rail id="g" variant={@variant}>
          <:item :for={{g, i} <- @items} path={"/p#{i}"} icon="home" label={"P#{i}"} group={g} />
        </.rail>
        """
      end)
    end

    defp plain(n) do
      assigns = %{items: Enum.to_list(0..(n - 1))}

      html(fn _ ->
        ~H"""
        <.rail id="g">
          <:item :for={i <- @items} path={"/p#{i}"} icon="home" label={"P#{i}"} />
        </.rail>
        """
      end)
    end

    test "a divider where the value changes, none inside a block nor before the first item" do
      html = grouped(["a", "a", "b", "c", "c", "c"])
      assert length(Regex.scan(~r/data-part="rail-divider"/, html)) == 2

      # the order of the navigation group: P0 P1 | P2 | P3 P4 P5
      order =
        ~r/data-part="rail-divider"|href="\/p\d"/
        |> Regex.scan(html)
        |> Enum.map(fn
          [~s(data-part="rail-divider")] -> "|"
          [~s(href="/p) <> rest] -> String.first(rest)
        end)
        |> Enum.join()

      assert order == "01|2|345"
    end

    test "the divider is decorative, a hairline in the rail and upright in the bottom bar" do
      html = grouped(["a", "b"])
      [divider] = Regex.run(~r/<span[^>]*data-part="rail-divider"[^>]*>/, html)
      assert divider =~ ~s(aria-hidden="true")
      assert divider =~ "h-px"
      assert divider =~ "flex-none"
      assert divider =~ "bg-line-strong"
      assert divider =~ "max-md:h-5"
      assert divider =~ "max-md:w-px"
      refute divider =~ "lu-"
      # still one navigation group: the blocks scroll together
      assert length(Regex.scan(~r/data-group="nav"/, html)) == 1
    end

    test "the hairline has a width of its own in the compact rail (it was 0px wide: invisible)" do
      [divider] = Regex.run(~r/<span[^>]*data-part="rail-divider"[^>]*>/, grouped(["a", "b"]))
      assert divider =~ "w-6"
      assert divider =~ "self-center"
    end

    test "an item without group is a block of its own kind (nil is a value)" do
      assert length(Regex.scan(~r/rail-divider/, grouped(["a", nil, nil, "a"]))) == 2
    end

    test "a divider also comes before a disabled item and in expanded" do
      assigns = %{}

      html =
        html(fn _ ->
          ~H"""
          <.rail id="g" variant="expanded">
            <:item path="/a" icon="home" label="A" group="x" />
            <:item path="/b" icon="home" label="B" group="y" disabled={true} />
          </.rail>
          """
        end)

      assert html =~
               ~r/data-part="rail-divider"[^>]*><\/span><span role="link" aria-disabled="true"/
    end

    test "the same group on every item, or no group at all: byte for byte the same HTML" do
      assert grouped(["a", "a", "a"]) == plain(3)
      assert grouped([nil, nil, nil]) == plain(3)
      refute plain(3) =~ "rail-divider"
    end

    test "the group does not change the ids of the previews nor the active item" do
      assigns = %{}

      html =
        html(fn _ ->
          ~H"""
          <.rail id="g" current="/b">
            <:item path="/a" icon="home" label="A" group="x" preview_title="A" />
            <:item path="/b" icon="home" label="B" group="y" preview_title="B" />
          </.rail>
          """
        end)

      assert html =~ ~s(aria-describedby="g-pv-0")
      assert html =~ ~s(aria-describedby="g-pv-1")
      assert length(Regex.scan(~r/aria-current="page"/, html)) == 1
    end
  end

  # -- #175: many items ------------------------------------------------------------------------------

  describe "many items" do
    defp many(variant \\ "compact") do
      assigns = %{items: Enum.to_list(1..18), variant: variant}

      html(fn _ ->
        ~H"""
        <.rail id="m" variant={@variant}>
          <:top><span id="brand">B</span></:top>
          <:item :for={i <- @items} path={"/p#{i}"} icon="home" label={"P#{i}"} />
          <:bottom><span id="foot">F</span></:bottom>
        </.rail>
        """
      end)
    end

    defp tag(html, pattern), do: html |> then(&Regex.run(pattern, &1)) |> hd()

    test "the navigation group scrolls in the rail; the stack and the group can shrink" do
      html = many()
      nav = tag(html, ~r/<div[^>]*data-group="nav"[^>]*>/)
      stack = tag(html, ~r/<div[^>]*data-part="rail-stack"[^>]*>/)

      assert length(Regex.scan(~r/data-rail-item/, html)) == 18
      assert nav =~ "md:overflow-y-auto"
      assert nav =~ "min-h-0"
      assert nav =~ "overscroll-contain"
      assert nav =~ "[scrollbar-width:none]"
      assert nav =~ "[&amp;::-webkit-scrollbar]:hidden"
      assert stack =~ "min-h-0"
      # the items keep their 40px: they are what overflows
      assert tag(html, ~r/<a[^>]*href="\/p1"[^>]*>/) =~ "flex-none"
    end

    test ":top and :bottom do not shrink nor scroll, and keep a gap from the navigation" do
      html = many()

      for name <- ["top", "bottom"] do
        group = tag(html, ~r/<div[^>]*data-group="#{name}"[^>]*>/)
        assert group =~ "flex-none"
        refute group =~ "overflow"
      end

      assert tag(html, ~r/<nav[^>]*>/) =~ "md:gap-1"
      assert tag(many("expanded"), ~r/<nav[^>]*>/) =~ "md:gap-1 "
    end

    test "below md the navigation group is the scrolling part of the bar, :bottom stays at its end" do
      html = many()
      nav = tag(html, ~r/<div[^>]*data-group="nav"[^>]*>/)

      assert nav =~ "max-md:overflow-x-auto"
      assert nav =~ "max-md:overflow-y-hidden"
      assert nav =~ "max-md:flex-row"
      assert nav =~ "max-md:min-w-0"
      assert nav =~ "max-md:flex-1"

      # the bar has the background; the group inside it has none (and no `contents`, which cannot scroll)
      assert nav =~ "max-md:bg-transparent"
      refute nav =~ "max-md:contents"
      assert tag(html, ~r/<div[^>]*data-group="bottom"[^>]*>/) =~ "max-md:contents"
      # spread when they fit, start-aligned (reachable) when they overflow
      assert tag(html, ~r/<a[^>]*href="\/p1"[^>]*>/) =~ "max-md:mx-auto"
    end

    test "no smooth scrolling (nothing to turn off with reduced motion) and no lu-* class" do
      html = many()
      refute html =~ "scroll-smooth"
      refute html =~ ~r/class="[^"]*\blu-/
    end

    test "the previews stay outside the scrolling group (fixed, not clipped)" do
      assigns = %{}

      html =
        html(fn _ ->
          ~H"""
          <.rail id="m">
            <:item path="/a" icon="home" label="A" preview_title="A" />
            <:bottom><span id="foot">F</span></:bottom>
          </.rail>
          """
        end)

      [_, after_groups] = String.split(html, ~s(id="foot"), parts: 2)
      preview = tag(after_groups, ~r/<div[^>]*id="m-pv-0"[^>]*>/)
      assert preview =~ "fixed"
      [inside_nav, _] = String.split(html, ~s(data-group="bottom"), parts: 2)
      refute inside_nav =~ ~s(id="m-pv-0")
    end
  end

  describe "rail_user_menu/1" do
    defp menu(extra \\ []) do
      assigns = Map.new(extra)

      html(fn _ ->
        ~H"""
        <.rail_user_menu
          id="um"
          name="Ana Souza"
          email="ana@example.com"
          profile_path={assigns[:profile_path] || "/perfil"}
          settings_path="/config"
          sign_out_path="/sair"
          theme={Map.get(assigns, :theme, true)}
        />
        """
      end)
    end

    test "avatar trigger and a 280px popover with header, links, theme and sign out" do
      html = menu()
      assert html =~ ~s(data-part="rail-user-menu")
      assert html =~ ~s(aria-label="Account menu")
      assert html =~ ~s(aria-haspopup="dialog")
      assert html =~ "--w:280px"
      assert html =~ "Ana Souza"
      assert html =~ "ana@example.com"
      assert html =~ ~s(href="/perfil")
      assert html =~ "Profile"
      assert html =~ ~s(href="/config")
      assert html =~ "Settings"
      assert html =~ ~s(phx-hook="LedgerUI.ThemeSwitch")
      assert html =~ ~s(id="um-theme")
      assert html =~ ~s(data-icon="sun")
      assert html =~ ~s(data-icon="moon")
      assert html =~ ~s(data-icon="monitor") or html =~ "data-lu-system"
      assert html =~ ~s(href="/sair")
      assert html =~ ~s(data-method="delete")
      assert html =~ "Sign out"
    end

    test "theme can be left out" do
      refute menu(theme: false) =~ "LedgerUI.ThemeSwitch"
    end

    defp no_csrf(html), do: String.replace(html, ~r/data-csrf="[^"]*"/, ~s(data-csrf="T"))

    test "without :item and :footer the HTML is the snapshot" do
      # the `midone:` utilities (the popover card skin) are inert outside data-palette="midone": the snapshot
      # is compared without them.
      html =
        menu()
        |> no_csrf()
        |> LedgerUI.HTMLNormalizer.normalize()
        |> String.replace(~r/ midone:[^ "]+/, "")

      assert regen(html, "rail_user_menu_panelo.html") ==
               "rail_user_menu_panelo.html" |> fixture() |> no_csrf()

      refute html =~ "rail-user-footer"
    end

    defp menu_with_slots do
      assigns = %{}

      html(fn _ ->
        ~H"""
        <.rail_user_menu id="um" name="Ana Souza" profile_path="/perfil" sign_out_path="/sair">
          <:item icon="shield" label="Segurança" navigate="/seguranca" />
          <:item icon="eye" label="Portal do cliente" href="/portal" method="post" />
          <:item label="Ajuda" patch="/ajuda" />
          <:footer>v1.42.0</:footer>
        </.rail_user_menu>
        """
      end)
    end

    test ":item entries come after the built-in ones and before Sign out, in order" do
      html = menu_with_slots()

      order =
        ~r/>\s*(Profile|Segurança|Portal do cliente|Ajuda|Sign out)\s*<\/a>/
        |> Regex.scan(html, capture: :all_but_first)
        |> List.flatten()

      assert order == ["Profile", "Segurança", "Portal do cliente", "Ajuda", "Sign out"]
    end

    test ":item has the markup of the built-in entries (same link, classes and data-part)" do
      html = menu_with_slots()
      [profile] = Regex.run(~r/<a[^>]*href="\/perfil"[^>]*>/, html)
      [security] = Regex.run(~r/<a[^>]*href="\/seguranca"[^>]*>/, html)

      assert String.replace(security, "/seguranca", "/perfil") == profile
      assert security =~ ~s(data-part="rail-user-item")
      assert security =~ ~s(data-phx-link="redirect")
      assert html =~ ~r/<a[^>]*href="\/seguranca"[^>]*>\s*<svg[^>]*data-icon="shield"/
      # no role the built-in entries do not have (the popover is a dialog, not a menu)
      refute security =~ "role="
    end

    test ":item with href and method is a plain link with data-method; patch patches; icon is optional" do
      html = menu_with_slots()
      [portal] = Regex.run(~r/<a[^>]*href="\/portal"[^>]*>/, html)
      assert portal =~ ~s(data-method="post")
      assert portal =~ "data-csrf="
      refute portal =~ "data-phx-link"

      [help] = Regex.run(~r/<a[^>]*href="\/ajuda"[^>]*>/, html)
      assert help =~ ~s(data-phx-link="patch")
      assert html =~ ~r/<a[^>]*href="\/ajuda"[^>]*>\s*Ajuda\s*<\/a>/

      [security] = Regex.run(~r/<a[^>]*href="\/seguranca"[^>]*>/, html)
      refute security =~ "data-method"
    end

    test ":footer is a discreet last line of the menu" do
      html = menu_with_slots()
      [_, after_sign_out] = String.split(html, "Sign out", parts: 2)

      assert after_sign_out =~
               ~r/<div[^>]*data-part="rail-user-footer"[^>]*class="[^"]*border-t border-line[^"]*text-\[12px\] text-muted"[^>]*>\s*v1\.42\.0\s*<\/div>/
    end
  end

  describe "variant card (the 44px card of the rail + panel sidebar)" do
    defp card do
      html(fn _ ->
        assigns = %{}

        ~H"""
        <.rail id="rc" variant="card" current="/recursos">
          <:top><span>LG</span></:top>
          <:item path="/recursos" icon="grid" label="Recursos" group="a" />
          <:item path="/contatos" icon="users" label="Contatos" group="b" />
          <:bottom><span>BTM</span></:bottom>
        </.rail>
        """
      end)
    end

    test "a 44px card with the box of the panel and 32px buttons, the active one ink 8%" do
      html = card()

      assert html =~
               ~r/<nav[^>]*data-variant="card"[^>]*w-11[^>]*rounded-lg[^>]*border-line-strong[^>]*bg-panel/

      assert html =~ ~r/<a [^>]*size-8[^>]*rounded-sm[^>]*bg-ink\/8[^>]*aria-current="page"/
      assert html =~ "[&amp;_svg]:size-4"
      assert html =~ "LG" and html =~ "BTM"
    end

    test "the other variants have no card" do
      refute basic() =~ "border-line-strong bg-panel md:min-h-40"
    end

    test "the divider between groups is visible in the card too" do
      [divider] = Regex.run(~r/<span[^>]*data-part="rail-divider"[^>]*>/, card())
      assert divider =~ "w-6"
      assert divider =~ "bg-line-strong"
    end
  end
end
