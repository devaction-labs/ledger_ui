defmodule LedgerUI.Components.SidebarAuroraTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest
  import LedgerUI.DiffCase

  @nav [
    %{
      group: "Main",
      items: [
        %{label: "Overview", icon: "home", navigate: "/"},
        %{
          label: "Contacts",
          icon: "users",
          navigate: "/contacts",
          count: 214,
          preview: %{title: "Contacts", description: "Clients and people", image: "/c.png"}
        },
        %{label: "Alerts", icon: "bell", navigate: "/alerts", alert: true}
      ]
    },
    %{
      group: "Sales",
      collapsible: true,
      items: [
        %{
          label: "Orders",
          icon: "box",
          children: [
            %{label: "Proposals", navigate: "/proposals"},
            %{label: "Contracts", navigate: "/contracts"}
          ]
        },
        %{label: "Soon", icon: "clock", disabled: true}
      ]
    },
    %{
      group: "Admin",
      collapsible: true,
      open: false,
      items: [%{label: "Team", icon: "users", navigate: "/team"}]
    },
    %{group: "Help", footer: true, items: [%{label: "Docs", icon: "help", href: "/docs"}]}
  ]

  defp aurora(assigns) do
    assigns =
      assigns
      |> Map.put_new(:nav, @nav)
      |> Map.put_new(:current, "/contracts")
      |> Map.put_new(:collapsed, false)
      |> Map.put_new(:peek, false)
      |> Map.put_new(:persist, true)
      |> Map.put_new(:shortcut, "b")
      |> Map.put_new(:class, nil)
      |> Map.put_new(:collapsed_width, nil)

    ~H"""
    <.sidebar
      id="nav"
      format="aurora"
      nav={@nav}
      current={@current}
      collapsed={@collapsed}
      peek={@peek}
      persist={@persist}
      shortcut={@shortcut}
      class={@class}
      collapsed_width={@collapsed_width}
      persist_groups
      on_collapse="saved"
      brand={%{name: "Orbit Cloud", subtitle: "orbit.startkit.app", logo: "O"}}
      search={%{label: "Search", kbd: "⌘ K", click: "search"}}
      user={%{name: "Alex Nogueira", menu: [%{label: "Sign out", click: "out"}]}}
    />
    """
  end

  defp render_aurora(extra \\ %{}), do: rendered_to_string(aurora(extra))

  defp doc(html), do: LazyHTML.from_fragment(html)

  describe "open and collapsed" do
    test "the root is the hooked aside, 248px, with the format marked" do
      html = render_aurora()
      assert html =~ ~s(<aside id="nav")
      assert html =~ ~s(phx-hook="LedgerUI.Sidebar")
      assert html =~ ~s(data-lu-format="aurora")
      assert html =~ "w-(--lu-sidebar-open-w,248px)"
      assert html =~ "data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px)"
      assert html =~ "in-data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px)"
      assert html =~ ~s(data-lu-collapsed="false")
      refute html =~ ~s( data-collapsed)
    end

    test "the widths follow --lu-rail-collapsed (64px default) and --lu-sidebar-open-w (248px default)" do
      html = render_aurora()
      assert html =~ "data-[peek]:w-(--lu-rail-collapsed,64px)"
      # 64 -> 4px of side padding (and 16px above and below): the 56px cards stay centred
      assert html =~ "px-[calc((var(--lu-rail-collapsed,64px)_-_56px)_/_2)]"
      assert html =~ "py-4"
      assert html =~ "w-[calc(var(--lu-sidebar-open-w,248px)_+_16px)]"
      refute html =~ "--lu-rail-collapsed:"
    end

    test "open: 16px of margin on the left, none collapsed or peeking" do
      html = render_aurora()
      assert html =~ " ml-4 "
      assert html =~ "data-[collapsed]:not-in-data-[expanded]:ml-0"
      assert html =~ "in-data-[collapsed]:not-in-data-[expanded]:ml-0"
      assert html =~ "data-[peek]:ml-0"
    end

    test "open it is one glass card (radius 20, padding 10); collapsed it has no box" do
      doc = doc(render_aurora())
      card = LazyHTML.query(doc, ~s([data-part="sidebar-aurora-card"]))
      [cls] = LazyHTML.attribute(card, "class")
      assert cls =~ "rounded-[20px]"
      assert cls =~ "p-2.5"
      assert cls =~ "bg-glass"
      assert cls =~ "in-data-[collapsed]:not-in-data-[expanded]:contents"
    end

    test "collapsed the three groups are cards of radius 18, 7px of padding (56px wide)" do
      doc = doc(render_aurora())

      for part <- ~w(sidebar-aurora-top sidebar-aurora-nav sidebar-aurora-user) do
        [cls] = doc |> LazyHTML.query(~s([data-part="#{part}"])) |> LazyHTML.attribute("class")
        assert cls =~ "in-data-[collapsed]:not-in-data-[expanded]:rounded-[18px]", part
        assert cls =~ "in-data-[collapsed]:not-in-data-[expanded]:bg-glass", part
        assert cls =~ "in-data-[collapsed]:not-in-data-[expanded]:p-[7px]", part
        refute cls =~ "rounded-[20px]", part
      end
    end

    test "the nav card scrolls with a thin themed bar, hidden on the collapsed rail" do
      doc = doc(render_aurora())

      [cls] =
        doc |> LazyHTML.query(~s([data-part="sidebar-aurora-nav"])) |> LazyHTML.attribute("class")

      assert cls =~ "overflow-y-auto"
      assert cls =~ "[scrollbar-width:thin]"
      assert cls =~ "[scrollbar-color:var(--lu-line-strong)_transparent]"
      assert cls =~ "in-data-[collapsed]:not-in-data-[expanded]:[scrollbar-width:none]"
      assert cls =~ "in-data-[collapsed]:not-in-data-[expanded]:[&::-webkit-scrollbar]:hidden"

      [cls] =
        render_aurora(%{collapsed: true})
        |> doc()
        |> LazyHTML.query(~s([data-part="sidebar-aurora-nav"]))
        |> LazyHTML.attribute("class")

      assert cls =~ "in-data-[collapsed]:not-in-data-[expanded]:[scrollbar-width:none]"
    end

    test "collapsed the navigation is 40px below the brand group" do
      doc = doc(render_aurora())
      [cls] = doc |> LazyHTML.query("nav#nav-nav") |> LazyHTML.attribute("class")
      assert cls =~ "in-data-[collapsed]:not-in-data-[expanded]:mt-10"
    end

    test "the item has a radius of 12px" do
      html = render_aurora()
      assert html =~ "overflow-hidden rounded-[12px] pr-2.5"
    end

    test "the aurora root has its own layer above the page so the popovers receive clicks" do
      doc = render_aurora() |> LazyHTML.from_fragment()
      [class] = LazyHTML.attribute(LazyHTML.query(doc, ~s(aside[data-part="sidebar"])), "class")

      assert class =~ "relative"
      assert class =~ "z-[var(--ledger-z-sidebar,30)]"
    end

    test "collapsed_width sets --lu-rail-collapsed on the aurora menu" do
      html = render_aurora(%{collapsed_width: 72})
      assert html =~ ~s(style="--lu-rail-collapsed: 72px")
    end

    test "the cards are glass (token, dark rgba(40,38,42,.55)), not panel/50" do
      html = render_aurora()
      assert html =~ "border-glass-line bg-glass"
      refute html =~ "bg-panel/50"
    end

    test "collapsed: the root carries data-collapsed and the server state" do
      html = render_aurora(%{collapsed: true})
      assert html =~ ~s(data-lu-collapsed="true")
      assert html =~ ~r/<aside[^>]* data-collapsed/
    end

    test "brand with name and subtitle, search with the shortcut, toggle button, user" do
      html = render_aurora()
      assert html =~ "Orbit Cloud"
      assert html =~ "orbit.startkit.app"
      assert html =~ ~s(data-part="sidebar-aurora-search")
      assert html =~ "⌘ K"
      assert html =~ ~s(phx-click="search")
      assert html =~ ~s(data-lu-sb-toggle)
      assert html =~ ~s(aria-keyshortcuts="Control+B Meta+B")
      assert html =~ "Alex Nogueira"
      assert html =~ ~s(data-part="sidebar-aurora-user")
    end

    test "no search, no user: the cards are left out" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.sidebar format="aurora" nav={[%{label: "A", href: "/a"}]} />|)

      refute html =~ "sidebar-aurora-search"
      refute html =~ "sidebar-aurora-user"
      assert html =~ "sidebar-aurora-toggle"
    end

    test "the icons are 10px from the edge of the item, in both states" do
      html = render_aurora()
      assert html =~ "pl-2.5"
      refute html =~ "pl-[15px]"

      assert html =~
               "in-data-[collapsed]:not-in-data-[expanded]:px-[calc((var(--lu-rail-collapsed,64px)_-_56px)_/_2)]"
    end

    test "labels fade in the first half of the 200ms (100ms) and come back in the second" do
      html = render_aurora()

      assert html =~ "transition-[opacity,clip-path] duration-100 delay-100"

      assert html =~
               "in-data-[collapsed]:not-in-data-[expanded]:opacity-0 in-data-[collapsed]:not-in-data-[expanded]:[clip-path:inset(0_100%_0_0)] in-data-[collapsed]:not-in-data-[expanded]:delay-0"

      assert html =~ "duration-200"
    end

    test "labels leave with opacity and a clip, never display or width (#shell-spa)" do
      html = render_aurora()
      [label] = Regex.run(~r/<span[^>]*data-part="sidebar-aurora-label"[^>]*>/, html)

      # open: `inset(0)`, so the clip interpolates to `inset(0 100% 0 0)`
      assert label =~ "[clip-path:inset(0)]"
      assert label =~ "in-data-[collapsed]:not-in-data-[expanded]:opacity-0"
      refute label =~ "hidden"
      refute label =~ ":w-0"
    end

    test "the mobile top bar still works: the body is the only child below md" do
      assert render_aurora() =~ "max-md:"
    end

    test "active_link is refused, as with rail" do
      assigns = %{}

      assert_raise ArgumentError, ~r/active_link.*aurora/, fn ->
        rendered_to_string(~H|<.sidebar format="aurora" nav={[]} active_link />|)
      end
    end
  end

  describe "groups" do
    test "a group title opens and closes the group: button, aria-expanded and aria-controls" do
      doc = doc(render_aurora())
      sales = LazyHTML.query(doc, ~s(button[data-lu-sb-group="Sales"]))
      assert LazyHTML.attribute(sales, "aria-expanded") == ["true"]
      [body_id] = LazyHTML.attribute(sales, "aria-controls")
      body = LazyHTML.query(doc, "##{body_id}")
      assert LazyHTML.attribute(body, "data-lu-au-body") == [""]
      assert LazyHTML.attribute(body, "data-closed") == []
    end

    test "open: false closes a collapsible group (data-closed on the body, aria-expanded false)" do
      doc = doc(render_aurora())
      admin = LazyHTML.query(doc, ~s(button[data-lu-sb-group="Admin"]))
      assert LazyHTML.attribute(admin, "aria-expanded") == ["false"]
      [body_id] = LazyHTML.attribute(admin, "aria-controls")
      assert LazyHTML.attribute(LazyHTML.query(doc, "##{body_id}"), "data-closed") == [""]
    end

    test "a group that holds the active item starts open" do
      doc = doc(render_aurora(%{current: "/contracts"}))
      sales = LazyHTML.query(doc, ~s(button[data-lu-sb-group="Sales"]))
      assert LazyHTML.attribute(sales, "aria-expanded") == ["true"]
    end

    test "a non-collapsible group has a plain title (no button)" do
      doc = doc(render_aurora())
      assert LazyHTML.query(doc, ~s(button[data-lu-sb-group="Main"])) |> Enum.count() == 0
      assert render_aurora() =~ "Main"
    end

    test "a closed group is closed with a grid row and not with `hidden`, and stays shown when collapsed" do
      html = render_aurora()
      assert html =~ "grid-rows-[1fr]"
      assert html =~ "not-in-data-[collapsed]:data-[closed]:grid-rows-[0fr]"
      assert html =~ "not-in-data-[collapsed]:data-[closed]:invisible"
    end

    test "the titles go away when collapsed" do
      html = render_aurora()
      assert html =~ "in-data-[collapsed]:not-in-data-[expanded]:h-0"
      assert html =~ "in-data-[collapsed]:not-in-data-[expanded]:opacity-0"
    end

    test "persist_groups reaches the hook" do
      assert render_aurora() =~ ~s(data-lu-groups="true")
    end

    test "the footer group is in the user card, above the avatar, not in the navigation (#151)" do
      doc = doc(render_aurora())
      nav = doc |> LazyHTML.query(~s([data-part="sidebar-aurora-nav"])) |> LazyHTML.text()
      user = LazyHTML.query(doc, ~s([data-part="sidebar-aurora-user"]))
      refute nav =~ "Docs"
      assert LazyHTML.text(user) =~ "Docs"

      html = LazyHTML.to_html(user)
      {docs, _} = :binary.match(html, "Docs")
      {avatar, _} = :binary.match(html, ~s(data-part="user"))
      assert docs < avatar
    end

    test "the footer items still have their preview and submenu outside the cards" do
      nav = [
        %{group: "Main", items: [%{label: "Home", icon: "home", navigate: "/"}]},
        %{
          group: "Settings",
          footer: true,
          items: [
            %{
              label: "Config",
              icon: "settings",
              children: [%{label: "Billing", navigate: "/billing"}]
            }
          ]
        }
      ]

      html = render_aurora(%{nav: nav})
      assert html =~ ~s(data-part="sidebar-aurora-submenu")
      assert html =~ "Billing"
    end

    test "without a footer group the user card is only the user" do
      nav = [%{group: "Main", items: [%{label: "Home", icon: "home", navigate: "/"}]}]
      doc = doc(render_aurora(%{nav: nav}))
      user = LazyHTML.query(doc, ~s([data-part="sidebar-aurora-user"]))
      assert LazyHTML.text(user) =~ "Alex Nogueira"
      assert LazyHTML.query(user, ~s([data-part^="sidebar-item"])) |> Enum.count() == 0
      refute LazyHTML.to_html(doc) =~ ~s(data-part="sidebar-aurora-separator")
    end

    test "only footer groups: no navigation card, the footer in the user card" do
      nav = [%{group: "Help", footer: true, items: [%{label: "Docs", icon: "help", href: "/d"}]}]
      html = render_aurora(%{nav: nav})
      refute html =~ ~s(data-part="sidebar-aurora-nav")
      assert html =~ "Docs"
    end
  end

  describe "items" do
    test "count and alert dot" do
      html = render_aurora()
      assert html =~ ~s(data-part="sidebar-item-count")
      assert html =~ "214"
      assert html =~ ~s(data-part="sidebar-aurora-alert")
      assert html =~ "in-data-[collapsed]:not-in-data-[expanded]:absolute"
    end

    test "the active item is aria-current and painted" do
      doc = doc(render_aurora(%{current: "/contacts"}))
      on = LazyHTML.query(doc, ~s(a[aria-current="page"]))
      assert LazyHTML.text(on) =~ "Contacts"
      assert LazyHTML.attribute(on, "class") |> hd() =~ "bg-panel text-ink"
    end

    test "a disabled item is a span with aria-disabled" do
      html = render_aurora()
      assert html =~ ~s(<span data-part="sidebar-item-disabled" aria-disabled="true")
    end

    test "an item without a preview gets a native title from the hook only (none in the markup)" do
      html = render_aurora()
      refute html =~ ~r/data-lu-au-item[^>]*title=/
    end
  end

  describe "children" do
    test "a parent is a disclosure of its children, with the guide line" do
      doc = doc(render_aurora(%{current: "/proposals"}))
      parent = LazyHTML.query(doc, "[data-lu-au-menu]")
      assert LazyHTML.attribute(parent, "aria-expanded") == ["true"]
      assert LazyHTML.attribute(parent, "data-lu-sb-parent") == ["Orders"]
      [kids] = LazyHTML.attribute(parent, "aria-controls")
      assert LazyHTML.attribute(LazyHTML.query(doc, "##{kids}"), "data-lu-au-body") == [""]
      assert render_aurora() =~ "before:left-[19px] before:w-[1.5px]"
    end

    test "the active child paints the line and is aria-current" do
      doc = doc(render_aurora(%{current: "/contracts"}))
      on = LazyHTML.query(doc, ~s(a[data-part="sidebar-item-child-link"][aria-current="page"]))
      assert LazyHTML.text(on) =~ "Contracts"
      cls = LazyHTML.attribute(on, "class") |> hd()
      assert cls =~ "before:bg-ink"
      refute cls =~ "before:bg-line-strong"
      off = LazyHTML.query(doc, ~s|a[data-part="sidebar-item-child-link"]:not([aria-current])|)
      assert LazyHTML.attribute(off, "class") |> hd() =~ "before:bg-line-strong"
    end

    test "the parent is open when a child is active and closed otherwise" do
      open = doc(render_aurora(%{current: "/contracts"}))

      kids =
        LazyHTML.attribute(LazyHTML.query(open, "[data-lu-au-menu]"), "aria-controls") |> hd()

      assert LazyHTML.attribute(LazyHTML.query(open, "##{kids}"), "data-closed") == []

      closed = doc(render_aurora(%{current: "/overview"}))

      kids =
        LazyHTML.attribute(LazyHTML.query(closed, "[data-lu-au-menu]"), "aria-controls") |> hd()

      assert LazyHTML.attribute(LazyHTML.query(closed, "##{kids}"), "data-closed") == [""]
    end

    test "the children are hidden when collapsed (the grid row goes to 0)" do
      assert render_aurora() =~ "in-data-[collapsed]:not-in-data-[expanded]:grid-rows-[0fr]"
    end

    test "a parent with a destination is a link, without one a button" do
      nav = [
        %{
          group: "G",
          items: [
            %{label: "Link", navigate: "/l", children: [%{label: "k", navigate: "/k"}]},
            %{label: "Btn", children: [%{label: "j", navigate: "/j"}]}
          ]
        }
      ]

      doc = doc(render_aurora(%{nav: nav}))
      assert LazyHTML.query(doc, "a[data-lu-au-menu]") |> Enum.count() == 1
      assert LazyHTML.query(doc, "button[data-lu-au-menu]") |> Enum.count() == 1

      assert LazyHTML.attribute(LazyHTML.query(doc, "a[data-lu-au-menu]"), "data-lu-sb-dest") == [
               "1"
             ]
    end
  end

  describe "preview (collapsed)" do
    test "the item points at its card with aria-describedby; the card is a tooltip in the DOM" do
      doc = doc(render_aurora())
      item = LazyHTML.query(doc, ~s(a[data-rail-item]))
      [pv] = LazyHTML.attribute(item, "aria-describedby")
      card = LazyHTML.query(doc, "##{pv}")
      assert LazyHTML.attribute(card, "role") == ["tooltip"]
      assert LazyHTML.text(card) =~ "Contacts"
      assert LazyHTML.text(card) =~ "Clients and people"
      assert LazyHTML.attribute(LazyHTML.query(card, "img"), "src") == ["/c.png"]
    end

    test "only an item with a preview has a card and the marker" do
      html = render_aurora()
      assert html |> String.split("data-rail-item") |> length() == 2
      assert html |> String.split(~s(role="tooltip")) |> length() == 2
    end

    test "the preview card is the one of the rail (bg-tip-glass), outside the glass cards" do
      doc = doc(render_aurora())

      card = LazyHTML.query(doc, "[data-lu-rail-preview]")
      assert LazyHTML.attribute(card, "class") |> hd() =~ "bg-tip-glass"
      assert LazyHTML.attribute(card, "class") |> hd() =~ "w-[220px]"
      # top layer: above the main column's stacking context
      assert LazyHTML.attribute(card, "popover") == ["manual"]

      # the nav hosts the RailPreview hook that only works collapsed; the cards are its children
      nav = LazyHTML.query(doc, ~s(nav[phx-hook="LedgerUI.RailPreview"]))
      assert LazyHTML.attribute(nav, "data-lu-when") == ["collapsed"]
      assert LazyHTML.query(nav, "[data-lu-rail-preview]") |> Enum.count() == 1

      assert LazyHTML.query(
               doc,
               ~s(nav > div[data-part="sidebar-aurora-nav"] [data-lu-rail-preview])
             )
             |> Enum.count() == 0
    end
  end

  describe "submenu (collapsed)" do
    test "an item with children owns a floating menu: role=menu, labelled, with menuitems" do
      doc = doc(render_aurora())
      parent = LazyHTML.query(doc, "[data-lu-au-menu]")
      [menu_id] = LazyHTML.attribute(parent, "data-lu-au-menu")
      menu = LazyHTML.query(doc, "##{menu_id}")
      assert LazyHTML.attribute(menu, "role") == ["menu"]
      assert LazyHTML.attribute(menu, "aria-label") == ["Orders"]
      items = LazyHTML.query(menu, ~s([role="menuitem"]))
      assert Enum.count(items) == 2
      assert LazyHTML.attribute(items, "tabindex") == ["-1", "-1"]
    end

    test "the menu is hidden until the hook opens it (data-open), fixed, outside the glass cards" do
      doc = doc(render_aurora())
      menu = LazyHTML.query(doc, "[data-lu-au-menu-box]")
      cls = LazyHTML.attribute(menu, "class") |> hd()
      assert cls =~ "hidden"
      assert cls =~ "fixed"
      assert cls =~ "md:data-[open]:flex"

      assert LazyHTML.query(doc, ~s(div[data-part="sidebar-aurora-nav"] [data-lu-au-menu-box]))
             |> Enum.count() == 0
    end

    test "the expanded markup is a disclosure; the hook turns it into aria-haspopup when collapsed" do
      doc = doc(render_aurora())
      parent = LazyHTML.query(doc, "[data-lu-au-menu]")
      assert LazyHTML.attribute(parent, "aria-haspopup") == []
      assert LazyHTML.attribute(parent, "aria-controls") |> hd() =~ "-kids"
      assert LazyHTML.attribute(parent, "data-lu-au-menu") |> hd() =~ "-menu"
    end

    test "the active child is marked in the submenu too" do
      doc = doc(render_aurora(%{current: "/contracts"}))
      on = LazyHTML.query(doc, ~s([role="menuitem"][aria-current="page"]))
      assert LazyHTML.text(on) =~ "Contracts"
    end
  end

  describe "peek, shortcut, persist, callbacks" do
    test "peek reaches the hook with its delay" do
      html = render_aurora(%{peek: true})
      assert html =~ ~s(data-lu-peek="true")
      assert html =~ ~s(data-lu-peek-delay="300")
      assert html =~ "data-[peek]:w-(--lu-rail-collapsed,64px)"
      assert html =~ "group-data-[peek]/side:absolute"
      assert html =~ "group-data-[peek]/side:shadow-popover"
    end

    test "without peek there is no peek attribute" do
      html = render_aurora()
      refute html =~ "data-lu-peek="
    end

    test "peek_delay is configurable" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.sidebar format="aurora" nav={[]} peek peek_delay={450} />|)

      assert html =~ ~s(data-lu-peek-delay="450")
    end

    test "shortcut, persist and on_collapse" do
      html = render_aurora(%{shortcut: "j", persist: false})
      assert html =~ ~s(data-lu-shortcut="j")
      assert html =~ ~s(data-lu-persist="false")
      assert html =~ ~s(data-lu-on-collapse="saved")
      assert render_aurora() =~ ~s(data-lu-shortcut="b")
      assert render_aurora() =~ ~s(data-lu-persist="true")
    end
  end

  describe "sidebar_script/1" do
    test "marks <html> from the key the hook writes" do
      assigns = %{}
      html = rendered_to_string(~H|<.sidebar_script />|)
      assert html =~ "<script>"
      assert html =~ ~s|localStorage.getItem("ledger-rail")|
      assert html =~ ~s|v==="1")r.setAttribute("data-collapsed","")|
      assert html =~ ~s|v==="0")r.setAttribute("data-expanded","")|
      assert html =~ "try{"
      assert html =~ "catch(e){}"
    end

    test "the collapsed look of the aurora menu yields to data-expanded on <html>" do
      assigns = %{nav: @nav}

      html =
        rendered_to_string(
          ~H|<.sidebar id="nav" format="aurora" nav={@nav} current="/" collapsed />|
        )

      assert html =~ "data-collapsed"
      assert html =~ "data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px)"
      assert html =~ "in-data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px)"
      refute html =~ ~r/[" ]in-data-\[collapsed\]:(?!not-in-data)/
    end

    test "takes the CSP nonce" do
      assigns = %{}
      assert rendered_to_string(~H|<.sidebar_script nonce="abc" />|) =~ ~s(<script nonce="abc">)
    end
  end

  describe "in the aurora shell" do
    test "the :rail slot takes the sidebar and the grid column is auto, so the panel follows the width" do
      assigns = %{nav: @nav}

      html =
        rendered_to_string(~H"""
        <.shell layout="aurora" id="shell">
          <:rail><.sidebar id="nav" format="aurora" nav={@nav} current="/" /></:rail>
          page
        </.shell>
        """)

      assert html =~ ~s(data-layout="aurora")
      # `--lu-rail-w` is only set for a `rail/1`: with the sidebar the column stays `auto`
      assert html =~ "md:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)]"
      refute html =~ ~s(data-part="rail")
      assert html =~ ~r/data-part="shell-rail".*<aside id="nav"/s
    end
  end

  describe "change tracking" do
    defp t_aurora(assigns) do
      ~H"""
      <.sidebar
        id="nav"
        format="aurora"
        nav={@nav}
        current={@current}
        collapsed={@collapsed}
        class={@class}
        peek={@peek}
      />
      """
    end

    @big for i <- 1..8,
             do: %{
               label: "item-label-#{i}",
               href: "/i#{i}",
               icon: "home",
               preview: %{title: "pv-title-#{i}"}
             }
    @tnav [
      %{group: "Main", items: @big},
      %{
        group: "Kids",
        items: [
          %{label: "Parent", icon: "box", children: [%{label: "child-label", navigate: "/k"}]}
        ]
      }
    ]
    @base %{nav: @tnav, current: "/i3", collapsed: false, class: "a", peek: false}

    test "collapsing does not send the items again" do
      {first, _} = first(&t_aurora/1, @base)
      patch = patch(&t_aurora/1, @base, %{collapsed: true})
      assert first =~ "item-label-8"
      refute patch =~ "item-label"
      refute patch =~ "pv-title"
      refute patch =~ "child-label"
      assert byte_size(patch) * 10 < byte_size(first)
    end

    test "a new class does not send the items again" do
      {first, _} = first(&t_aurora/1, @base)
      patch = patch(&t_aurora/1, @base, %{class: "b"})
      refute patch =~ "item-label"
      assert byte_size(patch) * 10 < byte_size(first)
    end

    test "peek on or off does not send the items again" do
      {first, _} = first(&t_aurora/1, @base)
      patch = patch(&t_aurora/1, @base, %{peek: true})
      refute patch =~ "item-label"
      assert byte_size(patch) * 10 < byte_size(first)
    end

    test "only the active item changing does not send the whole menu again" do
      {first, _} = first(&t_aurora/1, @base)
      patch = patch(&t_aurora/1, @base, %{current: "/i5"})
      # the two items that changed are in the patch, the other six are not
      assert patch =~ "item-label-3" or patch =~ "bg-panel"

      for i <- [1, 2, 4, 6, 7, 8],
          do: refute(patch =~ "item-label-#{i}", "item #{i} was sent again")

      refute patch =~ "pv-title"
      refute patch =~ "child-label"
      assert byte_size(patch) * 3 < byte_size(first)
    end

    test "each source patches to the same page as a fresh render" do
      each_source(&t_aurora/1, @base, collapsed: true, class: "z", peek: true, current: "/i6")
    end
  end
end
