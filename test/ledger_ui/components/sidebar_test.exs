defmodule LedgerUI.Components.SidebarTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Sidebar
  import LedgerUI.DiffCase, only: [each_source: 3]

  @nav [
    %{label: "Home", icon: "home", navigate: "/", count: 3},
    %{
      group: "Work",
      items: [
        %{
          label: "Tasks",
          icon: "kanban",
          navigate: "/t",
          children: [%{label: "Mine", navigate: "/t/m"}]
        },
        %{label: "Soon", disabled: true}
      ]
    },
    %{group: "Help", footer: true, items: [%{label: "Docs", icon: "help", href: "/d"}]}
  ]

  defp render_sidebar(format, extra \\ %{}) do
    assigns = Map.merge(%{format: format, nav: @nav, current: "/t/m"}, extra)
    rendered_to_string(~H|<.sidebar
  format={@format}
  nav={@nav}
  current={@current}
  brand={%{name: "Ledger"}}
  user={%{name: "Ana B", email: "a@b"}}
/>|)
  end

  test "all four formats render the same items" do
    for f <- ~w(sections tree rail nested) do
      html = render_sidebar(f)
      assert html =~ "Home" or html =~ ~s(aria-label="Home")
      assert html =~ ~s(<aside id="sidebar")
    end
  end

  test "sections: brand, grow, user" do
    html = render_sidebar("sections", %{})
    assert html =~ ~s(data-part="brand")
    assert html =~ "border border-line bg-panel"
    assert html =~ "uppercase tracking-[.06em]"
  end

  test "variant classes" do
    assigns = %{}
    assert rendered_to_string(~H|<.sidebar nav={[]} />|) =~ "rounded-2xl bg-transparent"
    assert rendered_to_string(~H|<.sidebar nav={[]} variant="inset" />|) =~ "bg-transparent"
    refute rendered_to_string(~H|<.sidebar nav={[]} variant="sidebar" />|) =~ "floating"
  end

  test "tree: active child opens its parent, disabled item is a span" do
    html = render_sidebar("tree")
    assert html =~ ~s(aria-expanded="true")
    assert html =~ ~s(aria-disabled="true")
    assert html =~ "pl-10"
    assert html =~ "bg-panel text-ink shadow-xs ring-1 ring-line"
  end

  test "prefix match lights a parent" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.sidebar nav={[%{label: "T", navigate: "/app/tasks"}]} current="/app/tasks/1" match="prefix" />|
      )

    assert html =~ "bg-panel text-ink shadow-xs ring-1 ring-line"
  end

  test "version line" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.sidebar nav={[]} footer="version" version={%{version: "v1.2", build: "abc"}} />|
      )

    assert html =~ "v1.2"
    assert html =~ "Version v1.2 (abc)"
  end

  test "collapse config goes to the hook" do
    assigns = %{}
    html = rendered_to_string(~H|<.sidebar nav={[]} collapsed on_collapse="c" />|)
    assert html =~ ~s(phx-hook="LedgerUI.Sidebar")
    assert html =~ ~s(data-lu-collapsed="true")
    assert html =~ ~s(data-lu-on-collapse="c")
  end

  test "flat items, separators, kbd, loose items and carets follow the canvas" do
    nav = [
      %{label: "Search", icon: "search", href: "#", kbd: "⌘K"},
      :separator,
      %{label: "Folder", icon: "folder", href: "#", class: "folder", caret: "right"},
      %{label: "Alone", href: "#", loose: true}
    ]

    assigns = %{nav: nav}

    html =
      rendered_to_string(
        ~H|<.sidebar flat variant="sidebar" nav={@nav} brand={%{name: "X", mark: true}} />|
      )

    assert html =~ "⌘K"
    assert html =~ ~s(data-part="kbd")
    assert html =~ "mx-1 my-2.5 h-px bg-line"
    assert html =~ ~s(data-icon="chevron-right")
    # flat: no column around the items
    refute html =~ ~r{<div[^>]*class="flex flex-col gap-0.5"}
    # the chart glyph of the brand
    assert html =~ "M4 19V5"

    columns =
      rendered_to_string(~H|<.sidebar nav={@nav} />|)

    assert columns =~ "flex flex-col gap-0.5"
  end

  test "plan card with description and action, user with role and status" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.sidebar
  footer="user"
  plan={
    %{
      name: "AI",
      text: "3 new",
      description: "Ask why.",
      action: %{label: "Run", icon: "sparkles"}
    }
  }
  user={%{name: "Ana", role: "Head", initials: "AN", tone: "t1", status: "on"}}
/>|)

    assert html =~ ~s(data-part="plan")
    assert html =~ "Ask why."
    assert html =~ "justify-between!"
    assert html =~ ~s(data-part="avatar")
    assert html =~ "Head"
    assert html =~ "bg-accent-100 text-accent-800"
  end

  describe "panel links (shell parts)" do
    import LedgerUI.Components.Shell

    test "sidebar_nav_link color: the active link takes the soft fill and the ink of the color" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.sidebar_nav_link active color="info">Item</.sidebar_nav_link>|)

      assert html =~ "bg-(--c-soft)"
      assert html =~ "text-(--c-ink)"
      assert html =~ "[--c:var(--lu-info)]"
      refute html =~ "bg-panel text-ink"

      plain = rendered_to_string(~H|<.sidebar_nav_link active>Item</.sidebar_nav_link>|)
      assert plain =~ "ring-1 ring-line"
      assert plain =~ "shadow-xs"
      assert plain =~ "rounded-md"
      assert plain =~ "bg-panel text-ink"
      refute plain =~ "--c-soft"

      idle = rendered_to_string(~H|<.sidebar_nav_link color="info">Item</.sidebar_nav_link>|)
      refute idle =~ "bg-(--c-soft)"
    end

    test "sidebar_nav_link count slot, standalone count and heading" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.sidebar_nav_link>Vendas<:count>1.096</:count></.sidebar_nav_link>
        """)

      assert html =~ ~s(data-part="sidebar-nav-count")
      assert html =~ "ml-auto"
      assert html =~ "1.096"

      assert rendered_to_string(~H|<.sidebar_nav_count>N</.sidebar_nav_count>|) =~ ~r/>\s*N\s*</

      h =
        rendered_to_string(
          ~H|<.sidebar_nav_heading icon="chevron-down">Status</.sidebar_nav_heading>|
        )

      assert h =~ ~s(data-part="sidebar-nav-heading")
      assert h =~ "chevron-down"
      assert h =~ "Status"
      refute h =~ "<button"

      assert rendered_to_string(~H|<.sidebar_nav_heading upper>X</.sidebar_nav_heading>|) =~
               "uppercase"
    end

    test "main_sidebar_link counter and tone" do
      assigns = %{}

      warn =
        rendered_to_string(
          ~H|<.main_sidebar_link label="n" count={3} count_tone="warn">i</.main_sidebar_link>|
        )

      assert warn =~ ~s(data-part="main-sidebar-link-count")
      assert warn =~ "bg-[#f59e0b]"

      assert rendered_to_string(
               ~H|<.main_sidebar_link label="n" count={12}>i</.main_sidebar_link>|
             ) =~ "bg-neg"

      refute rendered_to_string(~H|<.main_sidebar_link label="n">i</.main_sidebar_link>|) =~
               "main-sidebar-link-count"

      refute rendered_to_string(
               ~H|<.main_sidebar_link label="n" count={false}>i</.main_sidebar_link>|
             ) =~ "main-sidebar-link-count"
    end
  end

  test "brand photos are taken out of grid flow (#1)" do
    assigns = %{}

    for {fmt, part} <- [
          {"rail", "sidebar-rail-img"},
          {"sections", "sidebar-brand-img"},
          {"nested", "sidebar-team-img"}
        ] do
      assigns = Map.put(assigns, :format, fmt)

      html =
        rendered_to_string(~H|<.sidebar
  format={@format}
  nav={[%{label: "Home", icon: "home", navigate: "/"}]}
  current="/"
  brand={%{name: "L", src: "/b.png"}}
/>|)

      assert html =~ ~r/<img[^>]*#{part}[^>]*class="[^"]*\babsolute inset-0\b/, fmt
    end
  end

  test "collapsed width: variable with a 60px fallback, style only when given" do
    assigns = %{}

    default = rendered_to_string(~H|<.sidebar nav={[]} />|)
    assert default =~ "data-[collapsed]:w-(--lu-rail-collapsed,60px)"
    refute default =~ "style="

    wide =
      rendered_to_string(~H|<.sidebar nav={[]} collapsed_width={72} style="color:red" />|)

    assert wide =~ "--lu-rail-collapsed: 72px;color:red"
  end

  describe "only the active group is open" do
    defp two_groups(extra) do
      [
        %{group: "A", collapsible: true, open: true, items: [%{label: "A1", navigate: "/a"}]},
        %{
          group: "B",
          collapsible: true,
          open: true,
          items: [
            %{label: "B1", navigate: "/b"},
            %{
              label: "P",
              navigate: "/p",
              open: true,
              children: [%{label: "P1", navigate: "/p/1"}]
            },
            %{
              label: "Q",
              navigate: "/q",
              open: true,
              children: [%{label: "Q1", navigate: "/q/1"}]
            }
          ]
        }
      ] ++ extra
    end

    defp expanded_any(html, key), do: attr_of(html, "data-lu-sb-group", key)
    defp parent_expanded(html, key), do: attr_of(html, "data-lu-sb-parent", key)

    defp attr_of(html, name, key) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(~s([#{name}="#{key}"]))
      |> LazyHTML.attribute("aria-expanded")
      |> List.first()
    end

    test "sections, tree and nested: the group with the active item is open, the others closed" do
      for f <- ~w(sections tree nested) do
        html = render_sidebar(f, %{nav: two_groups([]), current: "/b"})
        assert expanded_any(html, "A") == "false", f
        assert expanded_any(html, "B") == "true", f
      end
    end

    test "aurora: the other group is closed despite open: true" do
      html = render_sidebar("aurora", %{nav: two_groups([]), current: "/a"})
      assert expanded_any(html, "A") == "true"
      assert expanded_any(html, "B") == "false"
    end

    test "parents: only the active branch is open" do
      html = render_sidebar("tree", %{nav: two_groups([]), current: "/p/1"})
      assert parent_expanded(html, "P") == "true"
      assert parent_expanded(html, "Q") == "false"
    end

    test "no active group: open decides as before" do
      html = render_sidebar("sections", %{nav: two_groups([]), current: "/nowhere"})
      assert expanded_any(html, "A") == "true"
      assert expanded_any(html, "B") == "true"
    end
  end

  describe "hotkey" do
    @hot [
      %{label: "Home", icon: "home", navigate: "/", hotkey: "g d"},
      %{
        group: "Work",
        items: [
          %{
            label: "Tasks",
            icon: "kanban",
            navigate: "/t",
            hotkey: "g t",
            children: [%{label: "Mine", navigate: "/t/m", hotkey: "g m"}]
          },
          %{label: "Soon", disabled: true, hotkey: "g s"}
        ]
      },
      %{
        group: "Help",
        footer: true,
        items: [%{label: "Docs", icon: "help", href: "/d", hotkey: "g h"}]
      }
    ]

    defp hot_link(html, hotkey) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(~s([data-lu-hotkey="#{hotkey}"]))
    end

    defp strip_hotkeys(nav) when is_list(nav), do: Enum.map(nav, &strip_hotkeys/1)

    defp strip_hotkeys(%{} = entry) do
      entry
      |> Map.delete(:hotkey)
      |> Map.new(fn {k, v} ->
        {k, if(k in [:items, :children], do: strip_hotkeys(v), else: v)}
      end)
    end

    test "every format writes data-lu-hotkey on the link of the item, once" do
      for f <- ~w(sections tree nested aurora) do
        html = render_sidebar(f, %{nav: @hot, current: "/x"})

        for {keys, href} <- [{"g d", "/"}, {"g t", "/t"}, {"g m", "/t/m"}, {"g h", "/d"}] do
          link = hot_link(html, keys)
          assert LazyHTML.tag(link) == ["a"], "#{f}: #{keys}"
          assert LazyHTML.attribute(link, "href") == [href], "#{f}: #{keys}"
        end
      end
    end

    test "rail: on the shell the midone palette gives the rail on-shell (and nothing else changes)" do
      html = "rail" |> render_sidebar() |> String.replace("&amp;", "&")
      [nav] = Regex.run(~r/<nav[^>]*data-part="sidebar-rail-nav"[^>]*>/, html)
      classes = nav |> then(&Regex.run(~r/class="([^"]*)"/, &1)) |> List.last() |> String.split()

      o =
        ":is([data-part=rail-btn-link],[data-part=sidebar-rail-button]):not([aria-current=page])"

      assert "midone:[&_#{o}]:text-on-shell/80" in classes
      assert "midone:[&_#{o}:hover]:bg-on-shell/10" in classes
      assert "midone:[&_#{o}:hover]:text-on-shell" in classes
      assert "midone:[&_[data-part=rail-btn-link][aria-current=page]]:bg-on-shell/10" in classes
      assert "midone:[&_[data-part=rail-btn-link][aria-current=page]]:text-on-shell" in classes
      assert "midone:[&_[data-part=rail-logo]]:bg-on-shell/15" in classes

      # the visual classes of the rail are the same without the midone ones
      base = Enum.reject(classes, &String.starts_with?(&1, "midone:"))
      assert base == ~w(flex w-16 flex-none flex-col items-center gap-1.5 bg-shell py-3)

      # the panel next to it is on bg-panel: no on-shell there
      [_, panel] = String.split(html, ~s(data-part="rail-panel"), parts: 2)
      refute panel =~ "on-shell"
    end

    test "rail: the icon of an item carries its shortcut" do
      html = render_sidebar("rail", %{nav: @hot, current: "/x"})
      assert LazyHTML.attribute(hot_link(html, "g d"), "href") == ["/"]
      assert LazyHTML.attribute(hot_link(html, "g h"), "href") == ["/d"]
    end

    test "a disabled item has no shortcut and nothing is drawn in the item" do
      for f <- ~w(sections tree nested aurora rail) do
        html = render_sidebar(f, %{nav: @hot, current: "/x"})
        refute html =~ ~s(data-lu-hotkey="g s")
        refute html =~ "sidebar-item-kbd"
      end
    end

    test "without hotkey the HTML is the same as before" do
      for f <- ~w(sections tree nested aurora rail) do
        plain = render_sidebar(f, %{nav: strip_hotkeys(@hot), current: "/x"})
        refute plain =~ "data-lu-hotkey"

        with_keys =
          render_sidebar(f, %{nav: @hot, current: "/x"})
          |> String.replace(~r/ data-lu-hotkey="[^"]*"/, "")

        assert LedgerUI.HTMLNormalizer.normalize(with_keys) ==
                 LedgerUI.HTMLNormalizer.normalize(plain)
      end
    end

    test "<:item hotkey> and <:view hotkey>" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.sidebar id="m">
          <:item navigate="/a" hotkey="g a">A</:item>
          <:item navigate="/b">B</:item>
          <:view navigate="/v" hotkey="g v" label="V" />
        </.sidebar>
        """)

      assert LazyHTML.attribute(hot_link(html, "g a"), "href") == ["/a"]
      assert LazyHTML.attribute(hot_link(html, "g v"), "href") == ["/v"]
      assert length(Regex.scan(~r/data-lu-hotkey=/, html)) == 2
    end
  end

  test "item_size=md and active_style=flat are descendant utilities on the root" do
    plain = render_sidebar("sections")
    refute plain =~ "h-[38px]"
    refute plain =~ "[&amp;_a[aria-current=page]]:bg-selected"

    html = render_sidebar("sections", %{})
    assert html =~ ~s(data-lu-sb-item)

    assigns = %{nav: @nav}

    custom =
      rendered_to_string(~H|<.sidebar nav={@nav} item_size="md" active_style="flat" />|)

    assert custom =~ "[&amp;_[data-lu-sb-item]]:h-[38px]"
    assert custom =~ "[&amp;_a[aria-current=page]]:bg-selected"
    assert custom =~ "[&amp;_a[aria-current=page]]:shadow-none"
    assert custom =~ "[&amp;_a[aria-current=page]]:ring-0"
  end

  test "count_style=dot: the count becomes a 7px accent dot with the number as sr-only text" do
    assigns = %{
      plain: [%{label: "Inbox", icon: "users", navigate: "/inbox", count: 3}],
      dot: [%{label: "Inbox", icon: "users", navigate: "/inbox", count: 3, count_style: "dot"}],
      none: [%{label: "Inbox", icon: "users", navigate: "/inbox", count_style: "dot"}]
    }

    plain = rendered_to_string(~H|<.sidebar nav={@plain} />|)
    assert plain =~ ">3</span>"
    refute plain =~ "data-count-style"
    refute plain =~ "bg-accent-500\"><span"

    html = rendered_to_string(~H|<.sidebar nav={@dot} />|)
    assert html =~ ~s(data-part="sidebar-item-count")
    assert html =~ ~s(data-count-style="dot")
    assert html =~ "ml-auto size-[7px] rounded-full bg-accent-500"
    assert html =~ ~s(<span class="sr-only">3</span>)

    refute rendered_to_string(~H|<.sidebar nav={@none} />|) =~ "sidebar-item-count"
  end

  test "collapsed_style=rail: 68px, brand with no box, 40px items, count dots, group lines" do
    assigns = %{nav: @nav}

    plain = rendered_to_string(~H|<.sidebar nav={@nav} />|)
    refute plain =~ "sidebar-item-count]]:absolute!"
    refute plain =~ "--lu-rail-collapsed:"

    html = rendered_to_string(~H|<.sidebar nav={@nav} collapsed_style="rail" />|)
    assert html =~ "--lu-rail-collapsed: 68px"
    assert html =~ "data-[collapsed]:[&amp;_[data-part=brand]]:border-0"
    assert html =~ "data-[collapsed]:[&amp;_[data-lu-sb-item]]:size-10"
    assert html =~ "[data-part=sidebar-item-count]]:absolute!"
    assert html =~ "[data-part=sidebar-group-heading]]:h-px"

    wide =
      rendered_to_string(~H|<.sidebar nav={@nav} collapsed_style="rail" collapsed_width={72} />|)

    assert wide =~ "--lu-rail-collapsed: 72px"
  end

  test "sidebar_collapse size=sm is the quiet footer button" do
    assigns = %{}
    sm = rendered_to_string(~H|<.sidebar_collapse size="sm" />|)
    assert sm =~ "h-8"
    assert sm =~ "text-[12.5px]"
    assert sm =~ "[&amp;_svg]:size-4"
    md = rendered_to_string(~H|<.sidebar_collapse />|)
    assert md =~ "h-9"
    assert md =~ "[&amp;_svg]:size-[19px]"
  end

  test "sidebar_collapse is a labelled data-lu-sb-toggle button that hides its text when collapsed" do
    assigns = %{}
    html = rendered_to_string(~H|<.sidebar_collapse />|)
    assert html =~ "data-lu-sb-toggle"
    assert html =~ ~s(aria-label="Collapse")
    assert html =~ "group-data-[collapsed]/side:hidden"
    assert html =~ ">Collapse</span>"

    pt = rendered_to_string(~H|<.sidebar_collapse locale="pt_BR" />|)
    assert pt =~ "Recolher"

    custom = rendered_to_string(~H|<.sidebar_collapse label="Fechar" icon="x" />|)
    assert custom =~ "Fechar"
  end

  describe "format=\"midone\"" do
    @midone_nav [
      %{
        group: "Overview",
        items: [
          %{
            label: "Dashboards",
            icon: "home",
            count: 4,
            children: [
              %{label: "Analytics", navigate: "/", icon: "chart"},
              %{label: "Sales", navigate: "/sales"}
            ]
          },
          %{label: "Orders", icon: "kanban", navigate: "/orders", count: 12}
        ]
      },
      %{group: "Help", footer: true, items: [%{label: "Docs", icon: "help", href: "/d"}]}
    ]

    defp midone(extra \\ %{}) do
      assigns = Map.merge(%{nav: @midone_nav, current: "/orders"}, extra)

      rendered_to_string(~H|<.sidebar
  id="nav"
  format="midone"
  nav={@nav}
  current={@current}
  brand={%{name: "Nexus Pro", subtitle: "Admin", logo: "N"}}
  user={%{name: "Alex Nogueira", role: "Admin", menu: [%{label: "Log out", href: "/out"}]}}
/>|)
    end

    test "sits on the frame, 275px open and 64px collapsed, with the hook's attributes" do
      html = midone()
      assert html =~ ~s(data-lu-format="midone")
      assert html =~ ~s(data-part="sidebar-midone")
      assert html =~ "w-(--lu-sidebar-open-w,275px)"
      assert html =~ "text-on-shell"
      assert html =~ "in-data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px)"
      assert html =~ "data-[peek]:w-(--lu-rail-collapsed,64px)"
      assert html =~ "data-lu-sb-toggle"
      assert html =~ ~s(aria-keyshortcuts="Control+B Meta+B")
      assert html =~ "data-lu-au-item"
    end

    test "the group title is in caps over on-shell/50 and the count is a pill on-shell/12" do
      html = midone()
      assert html =~ "uppercase"
      assert html =~ "text-on-shell/50"
      assert html =~ "Overview"
      assert html =~ "bg-on-shell/12"
      assert html =~ ">12</span>"
    end

    test "the active top item is the curved tab: radius 2em, masked ::before, layer one step lower" do
      html = midone()
      [orders] = Regex.run(~r/<a[^>]*aria-current="page"[^>]*>.*?<\/a>/s, html)
      assert orders =~ "[--tab-radius:2em]"
      assert orders =~ "bg-page"
      assert orders =~ "rounded-l-full"
      assert orders =~ "before:[mask:radial-gradient(var(--tab-radius)_at_0_var(--tab-radius)"
      assert orders =~ "before:[border-block:var(--tab-radius)_solid_#0000]"
      assert orders =~ ~s(data-part="sidebar-midone-layer")
      assert orders =~ "opacity-(--layer-opacity)"
      assert orders =~ "[--layer-opacity:0.2]"
      assert orders =~ "dark:[--layer-opacity:1]"
    end

    test "the outline of the tab is an SVG shown only in the dark theme" do
      html = midone()
      assert html =~ ~s(data-part="sidebar-midone-line")
      assert html =~ ~s(data-part="sidebar-midone-line-end")
      assert html =~ "hidden"
      assert html =~ "dark:block"
      assert html =~ "dark:before:[mask:"
    end

    test "only the active entry is a tab" do
      html = midone(%{current: "/nowhere"})
      refute html =~ "sidebar-midone-layer"
      refute html =~ "sidebar-midone-line"
      refute html =~ "[--tab-radius:2em]"
    end

    test "a child that is the current page makes its parent the tab and opens the block on-shell/10" do
      html = midone(%{current: "/sales"})
      assert html =~ "sidebar-midone-layer"
      assert html =~ "bg-on-shell/10"
      assert html =~ "border-on-shell/13"
      assert html =~ ~s(data-lu-au-body)
      refute html =~ ~s(data-closed)
      assert html =~ ">Sales<"
      assert html =~ ~s(aria-current="page")
    end

    test "the foot has the account pill and the menu of the user; footer items too" do
      html = midone()
      assert html =~ "Alex Nogueira"
      assert html =~ "rounded-full border border-on-shell/20 bg-on-shell/10"
      assert html =~ ~s(data-part="sidebar-user-menu-popover")
      assert html =~ "Log out"
      assert html =~ "Docs"
    end

    test "the brand: logo, name and subtitle" do
      html = midone()
      assert html =~ "Nexus Pro"
      assert html =~ "Admin"
      assert html =~ ~s(data-part="sidebar-brand-logo")
    end

    test "a collapsed menu keeps the labels for screen readers" do
      html = midone()
      assert html =~ "in-data-[collapsed]:not-in-data-[expanded]:sr-only"
      assert html =~ ~s(data-lu-au-label)
    end

    test "collapsible: false drops the toggle; collapsed starts collapsed" do
      assigns = %{nav: @midone_nav}

      html =
        rendered_to_string(
          ~H|<.sidebar id="n" format="midone" nav={@nav} collapsible={false} collapsed />|
        )

      refute html =~ "data-lu-sb-toggle"
      assert html =~ ~s(data-lu-collapsed="true")
      assert html =~ ~s(data-collapsed)
    end

    test "active_link raises" do
      assigns = %{nav: @midone_nav}

      assert_raise ArgumentError, ~r/active_link/, fn ->
        rendered_to_string(~H|<.sidebar id="n" format="midone" nav={@nav} active_link />|)
      end
    end

    def t_midone(assigns) do
      ~H"""
      <.sidebar
        id="nav"
        format="midone"
        nav={@nav}
        current={@current}
        collapsed={@collapsed}
        class={@class}
        peek={@peek}
        user={@user}
      />
      """
    end

    test "each source patches to the same page as a fresh render" do
      base = %{
        nav: @midone_nav,
        current: "/orders",
        collapsed: false,
        class: nil,
        peek: false,
        user: nil
      }

      each_source(&t_midone/1, base,
        current: "/sales",
        collapsed: true,
        class: "z",
        peek: true,
        user: %{name: "Ana", role: "Dev"}
      )
    end

    test "the other formats do not change" do
      for f <- ~w(sections tree nested aurora) do
        html = render_sidebar(f)
        refute html =~ "sidebar-midone"
        refute html =~ "--tab-radius"
      end
    end
  end
end
