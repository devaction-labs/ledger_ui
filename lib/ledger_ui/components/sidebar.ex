defmodule LedgerUI.Components.Sidebar do
  @moduledoc """
  The side menu of the shell, in seven formats that read the same data:

    * `sections` (default): the brand with a company switcher, groups with an uppercase mono
      label, "settings and help" at the foot and the plan card.
    * `rail`: a 64px rail of icons (logo, home, one icon per group, extra apps in coloured circles,
      the foot items) beside the panel of the active module (title, create button, items, "try"
      shortcuts, trial card).
    * `tree`: the brand with a collapse button, collapsible groups, children joined by a line,
      square coloured icons and the user card at the foot.
    * `nested`: the shadcn/ui sidebar: team switcher, quiet group labels, items with children and
      the user at the foot, both able to open a menu.
    * `aurora`: the collapsible navigation of the Aurora look (see "The aurora format").
    * `midone`: the side menu of the Midone template, on the frame (see "The midone format").
    * `card`: the Panelo sidebar, a card of radius 18 for the `:sidebar` slot of `shell layout="aurora"`
      (see "The card format").

          <.sidebar format="rail" nav={MyAppWeb.Nav.items(assigns)} current={@current_path}
            brand={%{name: "Ledger", logo: "S"}} user={%{name: "Marina Costa", email: "marina@ledger.com"}} />

  Changing `format` changes how the menu is drawn, never the items.

  ## `variant`

  `"floating"` (default) is the inset block with rounded corners, `"sidebar"` sits flush on the shell
  background, `"inset"` drops the margin too. None of them paints a background of its own: the
  page behind (`bg-app`) shows through.

  ## The menu data

  `nav` is a list of maps, in order. A map with `group` is a group, any other is an item.

  Item keys: `label`, `icon` (a short name of the table in the README, or any icon name), `navigate`
  / `patch` / `href`, `count`, `count_style` (`"dot"`: the count as a 7px accent dot at the end of the item in the expanded menu, the number kept as `sr-only` text; the default is the number), `badge`, `color`, `children`, `collapsible`, `open`, `active`,
  `kbd` (a shortcut at the right), `hotkey` (see "Shortcuts"), `caret` (`"down"` | `"right"`: a chevron at the end without children), `loose` (drawn outside the column of the items around it), `current`, `match` (`"exact"` | `"prefix"`), `disabled` (a "coming soon" item: a `span` with
  `aria-disabled="true"`), `title`, `formats`, `style`, and for `format="aurora"` and `"midone"` `preview` and `alert`.

  Group keys: `group`, `icon`, `items`, `collapsible`, `open`, `navigate` / `patch` / `href`,
  `footer: true` (the foot of the menu), `action` (`%{label, navigate, icon}`) and `try`
  (`%{label, items}`) for the rail panel.

  ## Shortcuts

  `hotkey: "g c"` on an item (of `nav`, of `children`, or `<:item hotkey="g c">`) opens it from the
  keyboard: the keys are pressed one after the other (each within a second of the one before), outside
  a field, and the `LedgerUI.Sidebar` hook clicks the link of the item, so a `navigate` / `patch` stays
  a live navigation. The value follows `hotkey/1` (`"g c"` a sequence, `"Mod+Shift+c"` a combination,
  `"g c, Alt+c"` either). It is written as `data-lu-hotkey` on the link, in every format; nothing is drawn in
  the item (`kbd` is the text at the right, when you want one) and an item without `hotkey` renders
  as before. The shortcut of the current page does nothing, a `disabled` item has none, and
  `page_trail/1` shows the keys in its Shortcuts menu when it gets the same `nav`.

      %{label: "Contacts", navigate: ~p"/contacts", icon: "users", hotkey: "g c"}

  ## The active item on the client (#105)

  `current` (or `active` in an item) marks the active item on the server, so a route change sends
  the menu again. For a menu in a sticky LiveView use `active_link` and give each item
  `match_path: "/items"` (the key of a map in `nav`, the attr of `<:item>` and `<:view>`, also in
  `children`): the `LedgerUI.ActiveLink` hook, put on one column that holds the items, marks the
  item whose `match_path` is the longest prefix of the path (on a segment: `/items` takes `/items/3`,
  not `/items-2`) on mount and on each navigation, and the server sends nothing on a route change.
  `match_path` is not `match` (`exact` | `prefix`), which is how `current` is compared on the server.
  Not for the `rail` format (it raises), and the items of a `footer: true` group stay with the server.

      <.sidebar id="menu" active_link nav={[%{label: "Items", navigate: ~p"/items", match_path: "/items"}]} />

  ## The aurora format

  Open, one glass card (radius 20, padding 10, 16px from the edge) with the brand, a collapse button and
  a search button, the navigation and the user, 248px wide (labels, group titles, counts, children with
  a guide line). Collapsed, a 64px rail of icons (padding 16px 4px) where the same three groups are
  three cards of their own (radius 18), the navigation 40px lower. The items of a `footer: true` group
  are in the last card, above the user. The toggle button, Ctrl/Cmd + `shortcut` (default `b`) and
  `rail_toggle/1` switch the two states on the client with no round trip, and the choice (and the
  open groups with `persist_groups`) is kept in the browser. Put it in the `:rail` slot of
  `<.shell layout="aurora">`: the grid column follows the width.

  The measures are the kit's (the board "Sidebar recolhível"): 248px open, 64px collapsed. An app
  with another menu sets `collapsed_width` (the collapsed width; the cards stay centred) and
  `--lu-sidebar-open-w` (for example `style="--lu-sidebar-open-w: 240px"` on the menu, or in CSS) for
  the open width. The peek body is 16px wider than the open width.

      <.sidebar id="app-nav" format="aurora" current={@current_path} peek persist_groups
        brand={%{name: "Orbit Cloud", subtitle: "Finance workspace", logo: "O"}}
        search={%{label: "Search", kbd: "⌘ K", click: JS.push("open-palette")}}
        user={%{name: "Alex Nogueira"}}
        nav={[
          %{group: "Main", items: [
            %{label: "Overview", icon: "home", navigate: ~p"/"},
            %{label: "Contacts", icon: "users", navigate: ~p"/contacts", count: 214,
              preview: %{title: "Contacts", description: "Clients and people"}}
          ]},
          %{group: "Sales", collapsible: true, items: [
            %{label: "Orders", icon: "box", children: [
              %{label: "Proposals", navigate: ~p"/proposals"},
              %{label: "Contracts", navigate: ~p"/contracts"}
            ]}
          ]}
        ]} />

  Nested slots do not exist in HEEx, so what the board calls `<:group>`, `<:item>`, `<:child>` and
  `<:preview>` is data in `nav`: a group is a map with `group` and `items`, an item with `children` is a
  parent, and `preview: %{title:, description:, image:}` is the card shown beside the item when the menu
  is collapsed (the `LedgerUI.RailPreview` hook; `image` is the URL of the thumbnail). Collapsed, an
  item with `children` opens a floating submenu on hover or focus (`role="menu"`) instead of the
  preview. Expanded, it is a disclosure with its children under a guide line, the active child
  painting the line. Group titles open and close their group (`collapsible: true`; `open` or the
  active item decides the start, except that when a group holds the active item only that group starts
  open: every other collapsible group, and every other item with `children`, starts closed even with
  `open: true`; with no active group `open` decides alone, and opening a group, by click or keyboard, closes the other open groups of the menu; the same for items with children). `alert: true` draws a red dot (also on the icon when collapsed).

  Keys of `brand`: `name`, `subtitle` (or `sub`), `logo` / `src` / `mark`. `search`: `label`, `kbd`,
  `click` (a `%JS{}` or an event name) or `navigate`. `peek` (with `peek_delay`, 300ms): collapsed, a
  pointer resting on the menu opens the full version over the page, without pushing it; it closes
  when the pointer leaves.

  Keyboard: Esc closes the submenu, the preview and the peek; Up / Down move the focus between the
  items (and inside a submenu), Home / End go to the first and the last; Right opens a group, a parent
  or, collapsed, the submenu (the focus goes to its first item); Left closes it (or goes back to the
  parent).

  The saved choice is applied before the first paint by the `data-collapsed` (saved collapsed) or
  `data-expanded` (saved expanded) attribute of `<html>`, written by `sidebar_script/1` in the `<head>`
  (like `theme_script/1`); without it the menu draws as `collapsed` says until the hook mounts. It is for `md` and up (below it the menu is the top bar with a hamburger).
  `active_link` does not work with this format (it raises, as with `rail`).

  With `persist` (the default) the collapsed state lives on `<html>` (`data-collapsed`), so use one
  `aurora` menu per page. With `persist={false}` the state stays on the menu's own `<aside>` and the
  hook never touches `<html>`: several menus can share a page (the showcase does), each toggled by
  its own button, `rail_toggle/1` or, for Ctrl/Cmd + `shortcut`, the one that holds the focus (or the
  first of them when none does).

  ## The card format

  The sidebar of the Panelo board: a 240px card (`rounded-xl`, `line-strong` border, `bg-panel`, no shadow) that fills the
  column of `shell layout="aurora"`. Never collapsed (the shortcut and the saved choice do not apply).

      <.shell layout="aurora">
        <:rail>...</:rail>
        <:sidebar>
          <.sidebar id="nav" format="card" current={@current_path}
            brand={%{name: "DevAction CRM", mark: true}}
            search={%{label: "Comando", kbd: "/", click: JS.exec("data-show", to: "#palette")}}
            plan={%{name: "Plano Pro", text: "62% do limite", value: 62}}
            nav={[
              %{label: "Visão geral", icon: "home", navigate: ~p"/"},
              %{label: "Notificações", icon: "bell", navigate: ~p"/avisos", count: 3},
              %{group: "Workspace", actions: [
                %{icon: "more-h", label: "Mais opções", click: "workspace_menu"},
                %{icon: "plus", label: "Adicionar", click: "workspace_add"}
              ], items: [
                %{label: "Analytics", icon: "chart", navigate: ~p"/analytics", children: [
                  %{label: "Vendas", navigate: ~p"/analytics/vendas"}]}
              ]},
              %{group: "Contas", items: [
                %{label: "Signetum", icon: "building", color: "blue", navigate: ~p"/contas/signetum",
                  children: [%{label: "Onboarding", meta: "R$ 24 mil", navigate: ~p"/contas/signetum/onboarding"}]}
              ]}
            ]} />
        </:sidebar>
      </.shell>

    * Item: 30px, radius 8, 13.5px / 500 in ink at 75% with a 16px `muted` icon; the active one is ink at 5% and `ink`.
      `count` is the 11.5px `muted/70` text at the end; `caret` or `children` draw the chevron.
    * Sub item (`children`): 28px, indented 34px, 400, ink at 60%; `meta` is the dotted subtle amount at its end.
    * Section label (a `group`): 11px / 500, uppercase, `.06em`, `muted/80`, with a chevron that opens and closes the
      group (`collapsible: false` takes it out). `actions` is a list of `%{icon:, label:}` plus `click` (`%JS{}` or an
      event name) or `navigate` / `patch` / `href`: icon buttons (`more-h`, `plus`) at the end of the label.
    * Account item: `color` (`blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray`) draws a 20px square (`entity_square/1`) of
      the tone with the icon inside, in place of the plain icon.
    * Brand: the `workspace_switcher/1` with `variant="card"` (22px logo, 14.5px name, `chevron-down`). `brand: %{click: "event"}`
      makes it the button of the workspaces menu; `brand: %{collapse: %{click: "event", label: "..."}}` draws the collapse
      button (ghost, 32px, `sidebar` icon) beside it; the `:brand_mark` slot replaces the whole mark.
    * Always open: `keep_open: true` on a group or an item keeps it open (it is open by default) when another group holds
      the active item, which closes the others; the chevron still closes it by hand.
    * Item `actions` (`%{icon:, label:, click:}`, as in a group) are the `+` beside the chevron, outside the link; `click`
      on an item is a `phx-click` on its link. `:separator` in `nav` is a hairline edge to edge. `upgrade_card/1` (the
      `:sidebar_footer` slot) is the same dashed card as `plan`, with a button; with `action_color="mono"` and a `:meta` line it is
      also the "Assistente" card.
    * Foot: `search` is the "Comando /" button (`label`, `kbd`, `click` or `navigate`) under the brand; `plan` is
      `%{name:, text:, value:}`, drawn as "Plano Pro · 62% do limite" over a 4px bar (`value` 0..100).

  ## Groups in cards

  `group_style="card"` puts each group in a card of its own, `active_style="brand"` fills the active item with the
  brand gradient (`--lu-fill-brand`) and the `:brand_card` slot draws the card of the brand on top. `badge_tone` (`pos`,
  `warn`, `neg`, `neutral`) makes a tag of the `count` or of the text of the `badge`:

      <.sidebar id="menu" group_style="card" active_style="brand" persist_groups current={@path} nav={[
        %{group: "Overview", collapsible: true, keep_open: true, items: [
          %{label: "Finance", icon: "home", navigate: ~p"/finance"},
          %{label: "Boards", icon: "grid", navigate: ~p"/boards", count: 6}]},
        %{group: "Money", collapsible: true, keep_open: true, items: [
          %{label: "Entries", icon: "invoice", navigate: ~p"/entries", count: 5, badge_tone: "warn"},
          %{label: "Investments", icon: "trend-up", navigate: ~p"/invest", badge: "+1.5%", badge_tone: "pos"}]}
      ]}>
        <:brand_card name="Casa Nativa" icon="home" tag="Finance" label="Available cash" value="$84,120.50" />
      </.sidebar>

  The collapse, the keyboard, `persist_groups`, `active_link` and the phone menu are the ones of the format.

  ## The midone format

  The menu of the Midone template (`<.shell layout="midone">`). It sits on the frame, `bg-shell` with the text in `on-shell`
  (it takes the colours of the tokens, so the `midone` palette is not needed), 275px wide (`--lu-sidebar-open-w`) and 64px
  collapsed (`--lu-rail-collapsed`). It reads the same `nav` as `aurora` and works the same way: the toggle button,
  Ctrl/Cmd + `shortcut` and `rail_toggle/1` collapse it on the client, `persist` and `persist_groups` keep the choice,
  `sidebar_script/1` applies it before the first paint, `peek` opens the full menu over the page while the pointer rests on
  the collapsed one, and a collapsed parent opens a floating submenu (the `LedgerUI.Sidebar` hook treats `midone` as `aurora`).

    * the brand (`brand`: `name`, `subtitle`, `logo` / `src` / `mark`, or the `:brand_mark` slot) with the collapse button;
    * the groups: a title in caps (`on-shell/50`; `collapsible: true` makes it a button, as in `aurora`) over its items;
    * the items are pills; the active top item (`active`, or a child that is the current page) is the tab: `bg-page`, a
      round left end and two curves that join it to the page, with a faint copy one step lower. The tab is drawn with
      arbitrary Tailwind utilities (a masked `::before`, `--tab-radius: 2em`; in the dark theme an SVG line round it,
      in the colour of the hairline of the page). The line is drawn for a 44px entry and the 14px text of the menu;
    * `count` is a pill (`on-shell/12`, in the tab `accent/15`); `alert` / `badge` a red dot;
    * the children of an item (`children`) are a block (`on-shell/10`) that opens under it;
    * the foot: the items of a `footer: true` group, then the account of `user` (`name`, `role` or `email`, `avatar`,
      `menu` with the items of its menu) as a pill. `footer: "none"` leaves it out.

  `search`, `workspace`, `plan`, `trial`, `rail_extra`, `active_link` and `flat` do not apply (`active_link` raises, as with
  `aurora`). Put it in the `:sidebar` slot of the shell:

      <.shell layout="midone">
        <:sidebar>
          <.sidebar id="nav" format="midone" current={@current_path} peek persist_groups
            brand={%{name: "Nexus Pro", logo: "N"}} user={%{name: "Alex", role: "Admin"}}
            nav={[
              %{group: "Overview", items: [
                %{label: "Dashboards", icon: "home", count: 4, children: [
                  %{label: "Analytics", navigate: ~p"/"}, %{label: "Sales", navigate: ~p"/sales"}
                ]}
              ]}
            ]} />
        </:sidebar>
        ...
      </.shell>

  ## Configuration

      config :ledger_ui, :shell, sidebar: :sections, nav: {MyAppWeb.Nav, :items}, footer: :version, version: "v1.4.2"

  What you pass always wins.

  ## The foot

  `footer`: `"user"` (the user card / the avatar of the rail), `"version"` (the version line:
  a status dot, `v1.4.2`, the build and a "What's new" link; `version` is a string or
  `%{version, build, navigate, label, title, status}`), `"none"`, or left out (each format's own).

  ## Collapsing

  Styled only with utilities: the menu is the `group/side` of its parts, which read `data-collapsed`.
  Every format collapses to icons (tooltips with the label, counts turn into dots) with the
  `LedgerUI.Sidebar` hook: `collapsed` is the start of a browser with no saved choice (with `persist`, a
  saved choice wins in both directions), `on_collapse` is pushed with
  `%{"id" => id, "collapsed" => boolean}`, the choice is kept in `localStorage["ledger-rail"]`
  (`persist`), `rail_toggle/1` collapses it from anywhere and so does Ctrl/Cmd + `shortcut`.
  Below 768px the menu is a top bar with a hamburger.
  """
  use LedgerUI.Component

  # #119: `on_collapse` is read by the `LedgerUI.Sidebar` hook as an event name (a `%JS{}` raises).
  @ledger_ui_event_guard true

  alias LedgerUI.Components.CommandPalette
  alias LedgerUI.Components.Dropdown
  alias LedgerUI.Components.WorkspaceSwitcher
  alias LedgerUI.Components.EntitySquare
  import LedgerUI.Components.Avatar, only: [avatar: 1]
  import LedgerUI.Components.Badge, only: [badge: 1]
  import LedgerUI.Components.Button, only: [button: 1]
  import LedgerUI.Components.Typography, only: [kbd: 1]

  import LedgerUI.Components.Shell,
    only: [
      nav_caret_classes: 0,
      nav_h_classes: 0,
      nav_h_classes: 1,
      nav_item_classes: 1,
      nav_dot_classes: 0,
      nav_r_classes: 0,
      nav_r_classes: 1,
      nav_sep_classes: 0,
      person_classes: 0,
      person_name_classes: 0,
      person_text_classes: 0,
      person_sub_classes: 0,
      rail_btn_classes: 1,
      rail_count_classes: 0,
      rail_logo_classes: 0,
      side_hidden: 0,
      subnav_classes: 0,
      subnav_title_classes: 0,
      tbtn_classes: 0,
      user_classes: 0,
      ws_classes: 0,
      ws_classes: 1,
      ws_logo_classes: 0,
      ws_name_classes: 0,
      ws_sub_classes: 0,
      ws_text_classes: 0
    ]

  @icon_map %{
    "add" => "plus",
    "bank" => "bank",
    "bell" => "bell",
    "box" => "package",
    "calendar" => "calendar",
    "cancel" => "x-circle",
    "card" => "card",
    "cart" => "cart",
    "chart" => "bar",
    "clock" => "clock",
    "doc" => "file",
    "filter" => "filter",
    "flash" => "zap",
    "globe" => "globe",
    "goal" => "target",
    "heart" => "star",
    "help" => "help",
    "home" => "home",
    "invoice" => "invoice",
    "kanban" => "kanban",
    "message" => "message",
    "money" => "cash",
    "pin" => "pin",
    "settings" => "settings",
    "sidebar" => "sidebar",
    "spark" => "sparkles",
    "tag" => "tag",
    "trend" => "trend-up",
    "truck" => "truck",
    "user" => "user",
    "users" => "users",
    "wallet" => "wallet"
  }

  @colors %{
    "blue" => "#3b82f6",
    "green" => "#22a06b",
    "rose" => "#e5484d",
    "violet" => "#8b5cf6",
    "orange" => "#f59e0b",
    "ink" => "var(--lu-ink)"
  }

  @statuses %{"ok" => "", "warning" => "warn", "down" => "bad"}

  attr :id, :string, default: "sidebar"
  attr :format, :any, default: nil
  attr :nav, :list, default: nil

  attr :current, :any,
    default: nil,
    doc:
      "The current path, matched against the items' links; or, with `<:item>` slots, an item's `name`."

  attr :brand, :map, default: nil

  attr :workspace, :map,
    default: nil,
    doc:
      "The workspace the menu belongs to, `%{name:, context:}`: a `brand` (the chart mark, the name and the muted context line) when `brand` is not given."

  attr :views_label, :string,
    default: nil,
    doc: "The caption of the group of the `<:view>` items."

  attr :user, :map, default: nil
  attr :footer, :any, default: nil
  attr :show_user, :boolean, default: nil
  attr :version, :any, default: nil
  attr :plan, :map, default: nil
  attr :trial, :map, default: nil
  attr :rail_extra, :list, default: []
  attr :collapsible, :boolean, default: true
  attr :match, :string, default: "exact", values: ~w(exact prefix)

  attr :active_link, :boolean,
    default: false,
    doc:
      "Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match_path` of each item (or `<:item match_path>`), so the menu is not sent again when the route changes. Not for the `rail` format; the items of a `footer` group are left out."

  attr :persist_groups, :boolean, default: false

  attr :collapsed, :boolean,
    default: false,
    doc:
      "The initial state, for a browser with no saved choice. With `persist`, what the person chose (collapsed or expanded) wins on the next visit; a change of this value by the server still wins."

  attr :search, :map,
    default: nil,
    doc:
      "`format=\"aurora\"` and `\"card\"`: the search button under the brand, `%{label:, kbd:, icon:, click:, navigate:}` (`click` a `%JS{}` or an event name; with `format=\"card\"` the `icon` is `command`, the ⌘ of the canvas). None without it."

  attr :peek, :boolean,
    default: false,
    doc:
      "`format=\"aurora\"`: collapsed, a pointer resting on the menu for `peek_delay` ms opens the full menu over the page (it does not push it) and it closes when the pointer leaves."

  attr :peek_delay, :integer,
    default: 300,
    doc: "`format=\"aurora\"` with `peek`: the milliseconds the pointer must rest."

  attr :collapsed_width, :integer,
    default: nil,
    doc:
      "The width of the collapsed menu in px (default 60; `format=\"aurora\"`: 64, the Aurora board \"Sidebar recolhível\"). Sets `--lu-rail-collapsed` on the menu; the variable can also be set in CSS. With `aurora` the cards stay 56px wide and the side padding grows with the width (64 gives 4px), so the icons stay centred."

  attr :persist, :boolean,
    default: true,
    doc:
      "Keeps the person's choice in `localStorage[\"ledger-rail\"]` and applies it on load, in both directions, over `collapsed`. `false`: `collapsed` always decides (and `sidebar_script/1` must not be used)."

  attr :on_collapse, :string,
    default: nil,
    doc: "An event name pushed with `%{\"id\", \"collapsed\"}` (a `%JS{}` raises)."

  attr :target, :any, default: nil
  attr :shortcut, :string, default: "b"
  attr :variant, :string, default: "floating", values: ~w(floating sidebar inset)
  attr :label, :any, default: :default
  attr :collapse_label, :string, default: nil
  attr :mobile_label, :string, default: nil

  attr :nav_class, :any,
    default: nil,
    doc:
      "Classes of the column that holds the items (an `animate-[…]` utility can highlight them in turn)."

  attr :flat, :boolean,
    default: false,
    doc: "Draws the items straight in the menu, without the column that wraps a run of them."

  attr :item_size, :string,
    default: "sm",
    values: ~w(sm md lg),
    doc:
      "Height of the menu items: `sm` is 36px, `md` is 38px, `lg` is 40px. The children and the collapsed rail keep their own."

  attr :brand_radius, :string,
    default: "default",
    values: ~w(default lg),
    doc: "The corners of the brand block: `lg` is 14px."

  attr :active_style, :string,
    default: "raised",
    values: ~w(raised flat brand),
    doc:
      "The active item: `raised` is the panel with a hairline ring and a shadow; `flat` is the quiet `bg-selected` fill, no shadow and no ring; `brand` is the brand gradient (`--lu-fill-brand`) with the text in `on-fill-brand` (not for `midone`, whose active item is a tab). Works for the server's mark and for `active_link`."

  attr :group_style, :string,
    default: "plain",
    values: ~w(plain card),
    doc:
      "`card`: each group in a bordered card of its own (radius 14) on a sunken menu, its items along a vertical line with an accent mark beside the active one. For `sections`, `tree`, `nested` and `aurora`; the other formats raise. The menu is 288px wide (in `aurora` the width stays in `--lu-sidebar-open-w`). See \"Groups in cards\"."

  attr :collapsed_style, :string,
    default: "default",
    values: ~w(default rail),
    doc:
      "The collapsed menu: `default` keeps the boxed brand and the wide items; `rail` is the slim rail of the DevAction board: 68px wide (unless `collapsed_width`), brand with no box, 40px square items, each count as a 7px accent dot at the corner of its item, each group title as a short line, and the `sidebar_collapse` button as a 40px square."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :item,
    doc:
      "A link of the menu, its content the label, instead of `nav` (the same keys as an item of `nav`)." do
    attr :icon, :string
    attr :name, :any, doc: "Marks the item active when `current` is this name."
    attr :navigate, :string
    attr :patch, :string
    attr :href, :string
    attr :badge, :any
    attr :count, :any

    attr :count_style, :string,
      values: ~w(number dot),
      doc: "`dot`: the count as a 7px accent dot (the number stays as `sr-only` text)."

    attr :match_path, :string,
      doc:
        "With `active_link`: the path of the client that marks the item (itself or a prefix on a segment: `/items` for `/items/3`)."

    attr :tone, :string,
      doc:
        "`neg`, `pos`, `warn`, `info`: the colour of the badge (`error`, `success` and `warning` are aliases)."

    attr :badge_tone, :string,
      values: ~w(pos warn neg neutral),
      doc:
        "Draws the `badge` text (or the `count`) as a tag of this tone; collapsed, it is a dot at the corner of the item."

    attr :active, :boolean

    attr :hotkey, :string,
      doc: "A shortcut that opens the item, as in `hotkey/1`: `\"g c\"` (see \"Shortcuts\")."

    attr :label, :string,
      doc:
        "The text, also the tooltip and the accessible name of the collapsed and rail menus; the content when not given."
  end

  slot :view, doc: "A saved view: an item of the group `views_label` after the `<:item>`s." do
    attr :icon, :string
    attr :name, :any
    attr :navigate, :string
    attr :patch, :string
    attr :href, :string
    attr :count, :any
    attr :label, :string
    attr :match_path, :string, doc: "As in `<:item>`."
    attr :hotkey, :string, doc: "As in `<:item>`."
  end

  slot :brand_mark, doc: "Replaces the logo and the name of the brand."

  slot :brand_card,
    doc:
      "A card in the brand gradient at the top, in place of the brand (`sections`, `tree`, `nested`, `aurora`); its content, if any, goes at the end of the card. Collapsed, it is the 40px tile of the logo." do
    attr :name, :string, required: true

    attr :tag, :string,
      doc:
        "A small tag at the end of the line of the name (a line under it in the formats with the collapse button: `tree` and `aurora`)."

    attr :logo, :string, doc: "The letters of the logo; default: the first of the name."
    attr :icon, :string, doc: "An icon of the kit in place of the letters."
    attr :src, :string, doc: "The URL of the logo image."
    attr :label, :string, doc: "The label of the line under the name (\"Available cash\")."
    attr :value, :string, doc: "Its value."
  end

  slot :mobile_drawer, doc: "Content of the menu body shown only below 768px."
  slot :sidebar_footer, doc: "At the end of the foot of the menu."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def sidebar(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, [label: "shell.main_menu"], :default)

    assigns =
      I18n.texts(assigns,
        views_label: "sidebar.views",
        collapse_label: "shell.collapse_menu",
        mobile_label: "landing_nav.menu"
      )

    cfg = Application.get_env(:ledger_ui, :shell, [])
    format = to_string(assigns.format || cfg[:sidebar] || "sections")

    if assigns.active_link and format == "rail" do
      raise ArgumentError,
            "LedgerUI.Components.Sidebar.sidebar/1: `active_link` does not work with " <>
              ~s|format="rail"; the rail menu is marked by the server (`current`)|
    end

    if assigns.active_link and format in ["aurora", "midone"] do
      raise ArgumentError,
            "LedgerUI.Components.Sidebar.sidebar/1: `active_link` does not work with " <>
              ~s|format="#{format}"; the menu is marked by the server (`current`)|
    end

    if assigns.group_style == "card" and format in ["rail", "card", "midone"] do
      raise ArgumentError,
            "LedgerUI.Components.Sidebar.sidebar/1: `group_style=\"card\"` does not work with " <>
              ~s|format="#{format}"; use `sections`, `tree`, `nested` or `aurora`|
    end

    # the card is a fixed 240px column: it neither collapses nor remembers a collapse
    assigns = if format == "card", do: assign(assigns, :collapsed, false), else: assigns

    assigns =
      assigns
      |> assign(:fmt, format)
      |> assign(
        :classes,
        root_classes(
          format,
          if(assigns.group_style == "card" and format != "aurora",
            do: {:cards, assigns.variant},
            else: assigns.variant
          ),
          cx([
            assigns.class,
            item_look(assigns.item_size, assigns.active_style),
            brand_look(assigns.brand_radius),
            collapsed_look(assigns.collapsed_style)
          ])
        )
      )
      |> assign(:burger_class, if(format == "card", do: "hidden", else: burger_class()))
      |> assign(
        :persist_attr,
        if(assigns.persist and format != "card", do: "true", else: "false")
      )
      |> assign(:shortcut_attr, if(format == "card", do: nil, else: assigns.shortcut))
      |> assign(
        :style_attrs,
        style_attrs(
          assigns.collapsed_width || (assigns.collapsed_style == "rail" && 68),
          assigns.rest[:style]
        )
      )
      |> assign(:peek_delay_attr, assigns.peek && assigns.peek_delay)

    # `fmt` reads the `:shell` config when `format` is not given. The config is read at boot and
    # does not move while a LiveView lives, so `fmt` hangs from `format` alone: otherwise the
    # classes of the root went again on any change of the call.
    assigns =
      settle(
        assigns,
        changed0,
        [fmt: [:format]] ++
          [
            classes: [
              :fmt,
              :variant,
              :class,
              :item_size,
              :active_style,
              :group_style,
              :brand_radius,
              :collapsed_style
            ],
            burger_class: [:fmt],
            persist_attr: [:persist, :fmt],
            shortcut_attr: [:shortcut, :fmt],
            style_attrs: [:collapsed_width, :collapsed_style, :rest],
            peek_delay_attr: [:peek, :peek_delay]
          ]
      )

    # The body takes the attributes one by one (raw, as the caller gave them) and works out the
    # entries itself: the menu is the heavy part and does not depend on the state of the root
    # (`collapsed`, `class`...), so a render that only changes those does not send it again.
    ~H"""
    <aside
      id={@id}
      data-part="sidebar"
      phx-hook="LedgerUI.Sidebar"
      data-lu-collapsed={to_string(@collapsed)}
      data-lu-persist={@persist_attr}
      data-lu-shortcut={@shortcut_attr}
      data-lu-on-collapse={@on_collapse}
      data-lu-target={is_binary(@target) && @target}
      data-lu-groups={@persist_groups && "true"}
      data-lu-peek={@peek && "true"}
      data-lu-peek-delay={@peek_delay_attr}
      data-lu-collapse-label={@collapse_label}
      data-lu-mobile-label={@mobile_label}
      aria-label={@label}
      data-lu-format={@fmt != "sections" && @fmt}
      data-lu-burger-class={@burger_class}
      data-collapsed={@collapsed && ""}
      class={@classes}
      {@style_attrs}
      {Map.delete(@rest, :style)}
    >
      <.sb_body
        id={@id}
        format={@format}
        nav={@nav}
        item={@item}
        view={@view}
        views_label={@views_label}
        current={@current}
        match={@match}
        active_link={@active_link}
        brand={@brand}
        workspace={@workspace}
        brand_mark={@brand_mark}
        brand_card={@brand_card}
        group_style={@group_style}
        user={@user}
        footer={@footer}
        show_user={@show_user}
        version={@version}
        plan={@plan}
        trial={@trial}
        rail_extra={@rail_extra}
        collapsible={@collapsible}
        collapse_label={@collapse_label}
        label={@label}
        locale={@locale}
        nav_class={@nav_class}
        flat={@flat}
        search={@search}
        mobile_drawer={@mobile_drawer}
        sidebar_footer={@sidebar_footer}
      />
    </aside>
    """
  end

  # The content of the menu. Called directly with the format function, so that the template of the
  # format tracks the changes of the attributes it got (no spread of all the assigns).
  defp sb_body(assigns) do
    changed0 = assigns.__changed__
    cfg = Application.get_env(:ledger_ui, :shell, [])
    format = to_string(assigns.format || cfg[:sidebar] || "sections")

    current = assigns.current && to_string(assigns.current)

    nav =
      assigns.nav || slot_nav(assigns, current) || config_nav(cfg[:nav], assigns) || []

    brand = assigns.brand || workspace_brand(assigns.workspace)

    version = assigns.version || cfg[:version]

    footer =
      footer_mode(assigns.footer || cfg[:footer], assigns.show_user, cfg[:show_user], version)

    entries = normalize(nav, format, current, assigns.match)

    assigns =
      assigns
      |> assign(:format, format)
      |> assign(:entries, entries)
      |> assign(:footer_mode, footer)
      |> assign(:version_map, version_map(version))
      |> assign(:brand_map, brand || %{})

    # What reads the `:shell` config or calls the `nav` function of the config is left out: it is
    # sent every time (and what lists it as a source with it).
    assigns = assign(assigns, :foot?, has_foot?(assigns))

    assigns =
      settle(
        assigns,
        changed0,
        opt(assigns.format, format: []) ++
          opt(assigns.nav && assigns.format, entries: [:nav, :format, :current, :match]) ++
          [brand_map: [:brand, :workspace]] ++
          opt(assigns.version, version_map: [:version]) ++
          [
            foot?: [:entries, :footer_mode, :plan, :user, :version_map, :sidebar_footer]
          ]
      )

    case format do
      "tree" -> sb_tree(assigns)
      "rail" -> sb_rail(assigns)
      "nested" -> sb_nested(assigns)
      "aurora" -> sb_aurora(assigns)
      "midone" -> sb_midone(assigns)
      "card" -> sb_card(assigns)
      _ -> sb_sections(assigns)
    end
  end

  defp style_attrs(width, style) do
    [width && "--lu-rail-collapsed: #{width}px", style]
    |> Enum.reject(&(&1 in [nil, false, ""]))
    |> Enum.join(";")
    |> then(&if(&1 == "", do: [], else: [style: &1]))
  end

  # The hook creates the burger (below 768px) with these utilities.
  defp burger_class do
    cx([
      tbtn_classes(),
      "hidden max-md:absolute max-md:top-2.5 max-md:right-3 max-md:inline-grid!"
    ])
  end

  ## Root look

  # The item height and the active look are set from the root, as descendant utilities (they have
  # more specificity than the item's own `h-9` / `bg-panel`), so every format and the `active_link`
  # hook share them without threading an attr through each private piece.
  @item_sizes %{
    "sm" => nil,
    "md" => "[&_[data-lu-sb-item]]:h-[38px]",
    "lg" => "[&_[data-lu-sb-item]]:h-10"
  }
  @active_styles %{
    "raised" => nil,
    "flat" =>
      "[&_a[aria-current=page]]:bg-selected [&_a[aria-current=page]]:shadow-none [&_a[aria-current=page]]:ring-0",
    "brand" =>
      "[&_a[aria-current=page]]:bg-fill-brand [&_a[aria-current=page]]:text-on-fill-brand [&_a[aria-current=page]]:ring-fill-brand " <>
        "[&_a[aria-current=page]_svg]:text-on-fill-brand [&_a[aria-current=page]_[data-part=sidebar-item-count]:not([data-tone])]:text-on-fill-brand"
  }

  @collapsed_looks %{
    "default" => nil,
    "rail" =>
      "data-[collapsed]:items-center " <>
        "data-[collapsed]:[&_[data-part=brand]]:mb-3 data-[collapsed]:[&_[data-part=brand]]:size-10 data-[collapsed]:[&_[data-part=brand]]:border-0 data-[collapsed]:[&_[data-part=brand]]:bg-transparent data-[collapsed]:[&_[data-part=brand]]:p-0 data-[collapsed]:[&_[data-part=brand]]:shadow-none " <>
        "data-[collapsed]:[&_[data-lu-sb-item]]:size-10 data-[collapsed]:[&_[data-lu-sb-item]]:rounded-[12px] " <>
        "data-[collapsed]:[&_[data-part=sidebar-collapse]]:size-10 data-[collapsed]:[&_[data-part=sidebar-collapse]]:rounded-[12px] " <>
        "data-[collapsed]:[&_[data-part=sidebar-item-count]]:absolute! data-[collapsed]:[&_[data-part=sidebar-item-count]]:top-1.5 data-[collapsed]:[&_[data-part=sidebar-item-count]]:right-1.5 data-[collapsed]:[&_[data-part=sidebar-item-count]]:block! data-[collapsed]:[&_[data-part=sidebar-item-count]]:size-[7px] data-[collapsed]:[&_[data-part=sidebar-item-count]]:rounded-full data-[collapsed]:[&_[data-part=sidebar-item-count]]:bg-accent-500 data-[collapsed]:[&_[data-part=sidebar-item-count]]:p-0 data-[collapsed]:[&_[data-part=sidebar-item-count]]:text-[0px] " <>
        "data-[collapsed]:[&_[data-part=sidebar-group-heading]]:my-1.5 data-[collapsed]:[&_[data-part=sidebar-group-heading]]:block! data-[collapsed]:[&_[data-part=sidebar-group-heading]]:h-px data-[collapsed]:[&_[data-part=sidebar-group-heading]]:w-6 data-[collapsed]:[&_[data-part=sidebar-group-heading]]:overflow-hidden data-[collapsed]:[&_[data-part=sidebar-group-heading]]:bg-line data-[collapsed]:[&_[data-part=sidebar-group-heading]]:p-0 data-[collapsed]:[&_[data-part=sidebar-group-heading]]:text-[0px]"
  }

  defp collapsed_look(style), do: @collapsed_looks[style]

  defp brand_look("lg"), do: "[&_[data-part=brand]]:rounded-[14px]"
  defp brand_look(_), do: nil

  defp item_look(size, style), do: cx([@item_sizes[size], @active_styles[style]])

  @root "group/side flex flex-none " <>
          "max-md:m-0 max-md:min-h-0! max-md:w-auto! max-md:flex-col max-md:rounded-none max-md:shadow-none " <>
          "max-md:[&:not([data-mobile-open])>*:not([data-lu-sb-burger]):not([data-part=brand]):not([data-part=team]):not(:first-child)]:hidden"
  @collapsible "data-[collapsed]:w-(--lu-rail-collapsed,60px) data-[collapsed]:overflow-visible data-[collapsed]:px-2"
  @looks %{
    "floating" => "m-2.5 rounded-2xl bg-transparent",
    "sidebar" => "bg-transparent",
    "inset" => "bg-transparent"
  }

  defp root_classes("rail", variant, class) do
    # the rail format is two boxes side by side: no width, padding or background of its own
    cx([@root, "w-auto flex-row p-0", rail_look(variant), class])
  end

  # the width goes 248 -> 64 (`data-collapsed` of the menu, or of `<html>` before the hook mounts); in
  # `data-peek` it stays 64 so the page does not move and the body floats over it
  defp root_classes("aurora", _variant, class) do
    cx([
      @root,
      "relative z-[var(--ledger-z-sidebar,30)] ml-4 h-full w-(--lu-sidebar-open-w,248px) flex-col transition-[width,padding,margin] duration-200 ease-out",
      "data-[collapsed]:not-in-data-[expanded]:ml-0 data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px) data-[collapsed]:not-in-data-[expanded]:px-[calc((var(--lu-rail-collapsed,64px)_-_56px)_/_2)] data-[collapsed]:not-in-data-[expanded]:py-4 in-data-[collapsed]:not-in-data-[expanded]:ml-0 in-data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px) in-data-[collapsed]:not-in-data-[expanded]:px-[calc((var(--lu-rail-collapsed,64px)_-_56px)_/_2)] in-data-[collapsed]:not-in-data-[expanded]:py-4 data-[peek]:ml-0 data-[peek]:w-(--lu-rail-collapsed,64px)",
      class
    ])
  end

  # the Panelo card: 240px by the column that holds it, radius 18, `line-strong` border, `bg-panel`, no shadow
  defp root_classes("card", _variant, class) do
    cx([
      "group/side flex h-full min-h-0 w-full min-w-0 flex-col overflow-hidden rounded-xl border border-line-card/70 bg-panel text-ink",
      class
    ])
  end

  defp root_classes("midone", _variant, class) do
    cx([
      @root,
      "relative z-[var(--ledger-z-sidebar,30)] h-full w-(--lu-sidebar-open-w,275px) flex-col pl-4 text-sm text-on-shell transition-[width,padding] duration-200 ease-out",
      "data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px) data-[collapsed]:not-in-data-[expanded]:pl-2 in-data-[collapsed]:not-in-data-[expanded]:w-(--lu-rail-collapsed,64px) in-data-[collapsed]:not-in-data-[expanded]:pl-2 data-[peek]:w-(--lu-rail-collapsed,64px) data-[peek]:pl-2",
      class
    ])
  end

  # `group_style="card"`: the menu is a sunken box and its groups are the cards
  # (`nested` does not scroll by itself, as without the cards: its menus open beside it)
  defp root_classes(format, {:cards, variant}, class) do
    cx([
      @root,
      "relative w-[288px] flex-col gap-2.5 rounded-[20px] border border-line-strong bg-sunken p-2.5",
      "data-[collapsed]:w-(--lu-rail-collapsed,62px) data-[collapsed]:overflow-visible data-[collapsed]:px-1.5",
      format != "nested" && "not-data-[collapsed]:overflow-y-auto",
      variant == "floating" && "m-2.5",
      class
    ])
  end

  defp root_classes(_, variant, class),
    do: cx([@root, "w-[260px] flex-col gap-0.5 p-3", @collapsible, @looks[variant], class])

  defp rail_look("floating"),
    do: "m-2.5 rounded-xl bg-transparent shadow-[0_0_0_1px_var(--lu-line),var(--lu-shadow-md)]"

  defp rail_look(_), do: "bg-transparent"

  ## Formats

  # `kw` when `cond` is truthy, else `[]`.
  defp opt(cond, kw), do: if(cond, do: kw, else: [])

  defp has_foot?(a) do
    foot_groups(a.entries) != [] or
      (a.footer_mode in ["plan", "user"] and (a.plan || a.user) != nil) or
      (a.footer_mode == "version" and a.version_map != nil) or a.sidebar_footer != []
  end

  defp grow(assigns) do
    ~H"""
    <div data-part="sidebar-spacer" class="min-w-0 flex-1"></div>
    """
  end

  attr :drawer, :list, required: true

  defp drawer(assigns) do
    ~H"""
    <div
      :if={@drawer != []}
      data-part="sidebar-drawer"
      class="hidden group-data-[mobile-open]/side:block!"
    >
      {LedgerUI.Helpers.render_slot_full(@drawer)}
    </div>
    """
  end

  defp sb_sections(assigns) do
    ~H"""
    <.sb_brand :if={@brand_card == []} brand={@brand_map} brand_mark={@brand_mark} />
    <.sb_brand_card :for={card <- @brand_card} card={card} />
    <.sb_entries
      entries={@entries}
      format="sections"
      group_style={@group_style}
      id={@id}
      nav_class={@nav_class}
      flat={@flat}
      active_link={@active_link}
    />
    <.grow :if={@foot?} />
    <.sb_plan :if={@footer_mode in ["plan", "user"] and @plan} plan={@plan} />
    <div :if={foot_groups(@entries) != []} data-part="sidebar-sections-footer" class="mt-2">
      <.sb_item :for={item <- foot_items(@entries)} item={item} format="sections" id={@id} />
    </div>
    <.sb_user :if={@footer_mode == "user" and @user} user={@user} />
    <.sb_version :if={@footer_mode == "version" and @version_map} version={@version_map} />
    {render_slot(@sidebar_footer)}
    <.drawer drawer={@mobile_drawer} />
    """
  end

  ## The card format

  # `format="card"`, the Panelo board: the brand row, the command button, the sections, then the plan
  # and the footer, all in the card the root draws (`root_classes("card", ...)`).
  defp sb_card(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assign(assigns,
        search_click: au_search_click(assigns.search),
        plan_on: assigns.plan != nil and assigns.footer_mode in ["plan", "user"]
      )

    assigns =
      settle(assigns, changed0,
        search_click: [:search],
        plan_on: [:plan, :footer_mode]
      )

    ~H"""
    <div
      :if={@brand_map != %{} or @brand_mark != []}
      data-part="sidebar-card-head"
      class="flex h-[52px] flex-none items-center gap-2 border-b border-line-card/70 pe-2 ps-3"
    >
      <%= if @brand_mark != [] do %>
        {render_slot(@brand_mark)}
      <% else %>
        <WorkspaceSwitcher.workspace_switcher
          variant="card"
          name={@brand_map[:name]}
          chevron={if @brand_map[:switch] == false, do: nil, else: "chevron-down"}
          label={@brand_map[:label]}
          phx-click={@brand_map[:click]}
        >
          <:logo>
            <img
              :if={@brand_map[:src]}
              src={@brand_map[:src]}
              alt=""
              class="absolute inset-0 size-full object-cover"
            />
            <.icon :if={!@brand_map[:src] and @brand_map[:mark]} name="sparkles" size="sm" />
            <%= if !@brand_map[:src] and !@brand_map[:mark] do %>
              <span class="text-[11px]">{@brand_map[:logo] || first_letter(@brand_map[:name])}</span>
            <% end %>
          </:logo>
        </WorkspaceSwitcher.workspace_switcher>
      <% end %>
      <span :if={@brand_map[:collapse]} data-part="sidebar-card-collapse" class="flex-none">
        <.button
          variant="ghost"
          size="sm"
          icon="sidebar"
          aria-label={@brand_map[:collapse][:label] || I18n.t("sidebar.collapse", @locale)}
          title={@brand_map[:collapse][:label] || I18n.t("sidebar.collapse", @locale)}
          phx-click={@brand_map[:collapse][:click]}
          class="text-muted"
        />
      </span>
    </div>
    <div :if={@search} data-part="sidebar-card-command" class="mx-3 mt-3 mb-2.5 flex-none">
      <CommandPalette.command_palette
        id={"#{@id}-command"}
        variant="trigger"
        icon={@search[:icon] || "command"}
        label={@search[:label] || I18n.t("sidebar.command", @locale)}
        kbd={if @search[:kbd] == false, do: false, else: @search[:kbd] || "/"}
        phx-click={@search_click}
      />
    </div>
    <nav
      data-part="sidebar-card-nav"
      aria-label={@label}
      class="flex min-h-0 flex-1 flex-col gap-0.5 overflow-y-auto px-3 pb-2"
    >
      <.sb_entries
        entries={@entries}
        format="card"
        id={@id}
        nav_class={@nav_class}
        flat={@flat}
        active_link={false}
      />
    </nav>
    <div
      :if={@foot?}
      data-part="sidebar-card-foot"
      class="mt-auto flex flex-none flex-col gap-1 px-3 pt-2.5 pb-3"
    >
      <.sb_card_plan :if={@plan_on} plan={@plan} />
      <div
        :if={foot_groups(@entries) != []}
        data-part="sidebar-sections-footer"
        class="flex flex-col gap-0.5"
      >
        <.sb_item :for={item <- foot_items(@entries)} item={item} format="card" id={@id} />
      </div>
      <.sb_user :if={@footer_mode == "user" and @user} user={@user} />
      <.sb_version :if={@footer_mode == "version" and @version_map} version={@version_map} />
      {render_slot(@sidebar_footer)}
    </div>
    """
  end

  attr :plan, :map, required: true

  # "Plano Pro · 62% do limite" over a 4px bar: `plan` is `%{name:, text:, value:}`.
  defp sb_card_plan(assigns) do
    ~H"""
    <div
      data-part="sidebar-card-plan"
      class={dashed_card()}
    >
      <span data-part="sidebar-plan-name" class="font-medium text-ink">{[@plan[:name], @plan[:text]]
      |> Enum.reject(&is_nil/1)
      |> Enum.join(" · ")}</span>
      <span
        :if={@plan[:value]}
        data-part="sidebar-plan-progress"
        role="progressbar"
        aria-label={@plan[:name]}
        aria-valuemin="0"
        aria-valuemax="100"
        aria-valuenow={@plan[:value]}
        class="block h-1 overflow-hidden rounded-xs bg-sunken"
      >
        <span
          data-part="sidebar-plan-bar"
          class="block h-full rounded-xs bg-accent-500"
          style={"width:#{@plan[:value]}%"}
        ></span>
      </span>
    </div>
    """
  end

  @dashed_card "flex flex-col gap-1.5 rounded-md border border-dashed border-line-strong p-2.5 text-[12.5px] text-muted"
  defp dashed_card, do: @dashed_card

  attr :title, :string, required: true
  attr :icon, :string, default: "sparkles", doc: "The kit icon before the title."
  attr :action, :string, default: nil, doc: "The label of the button (`on_action`)."
  attr :on_action, :any, default: nil

  attr :action_color, :string,
    default: "accent",
    values: ~w(accent mono),
    doc:
      "`accent`: the small blue button; `mono`: the black/white (inverse) button of the Panelo direction."

  attr :action_disabled, :boolean,
    default: false,
    doc: "The button is `disabled` (a feature that is not ready: \"Em breve\")."

  attr :action_title, :string,
    default: nil,
    doc: "`title` of the button (the reason it is disabled, \"Em breve\")."

  attr :action_block, :boolean,
    default: false,
    doc: "The button takes the whole width of the card instead of `w-fit`."

  attr :variant, :string,
    default: "default",
    values: ~w(default assistant),
    doc:
      "`default`: the dashed card with the button inside. `assistant`: the board layout: the icon centered in a small box, the title and the state centered, a footer line (`:meta` on the left, `time` on the right) inside the dashed box, and the button (with `action_icon`) outside it, right below."

  attr :time, :string,
    default: nil,
    doc: "`variant=\"assistant\"`: the time on the right of the footer line (\"agora\")."

  attr :action_icon, :string,
    default: "arrow-up-right",
    doc: "`variant=\"assistant\"`: the kit icon inside the button."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "The text (or the state: \"Nenhuma sugestão nova hoje\")."

  slot :meta,
    doc:
      "An optional line under the text (the agent: an avatar and \"Agente Nexus · online\"), in 12px `muted`."

  @doc """
  The dashed card at the foot of a sidebar: a title with an icon, a line of text, an optional line and a small button. It is the card of
  `plan` (`format="card"`) with an action: put it in the `:sidebar_footer` slot. It serves the upgrade ("Experimente a IA", a blue
  button) and the assistant card ("Assistente Nexus": `icon`, the state in the text, the agent in `:meta` and a black
  `action_color="mono"` button that can be `action_disabled` with an `action_title` "Em breve"):

      <.upgrade_card title="Assistente Nexus" icon="sparkles" action="Abrir assistente" action_color="mono" action_block
        action_disabled action_title="Em breve">
        Nenhuma sugestão nova hoje
        <:meta><.avatar size="xs" name="Nexus" /> Agente Nexus</:meta>
      </.upgrade_card>

  With `variant="assistant"` it takes the layout of the board: the icon centered in a small box, the title and the state
  centered, a footer line inside the dashed box (`:meta` on the left, `time` on the right, under a hairline) and the dark
  button, with an `action_icon`, outside the dashed box, right below it:

      <.upgrade_card variant="assistant" title="Assistente Nexus" action="Abrir assistente" action_disabled
        action_title="Em breve" time="agora">
        Nenhuma sugestão nova hoje
        <:meta><.avatar size="xs" name="Nexus" /> Agente Nexus</:meta>
      </.upgrade_card>

  With no new attr the HTML is the one of before.
  """
  def upgrade_card(%{variant: "assistant"} = assigns) do
    ~H"""
    <div
      data-part="upgrade-card"
      data-variant="assistant"
      class={["flex flex-col gap-1.5", @class]}
      {@rest}
    >
      <div data-part="upgrade-card-box" class={[dashed_card(), "gap-2 p-0 text-center"]}>
        <div class="flex flex-col items-center gap-1.5 px-2.5 pt-2.5">
          <span
            data-part="upgrade-card-icon"
            class="grid size-8 place-items-center rounded-sm bg-sunken text-ink-2"
          >
            <.icon name={@icon} size="sm" />
          </span>
          <b class="font-medium text-ink">{@title}</b>
          <span>{render_slot(@inner_block)}</span>
        </div>
        <div
          :if={@meta != [] or @time}
          data-part="upgrade-card-footer"
          class="flex items-center justify-between gap-2 border-t border-line px-2.5 py-2 text-[12px] text-muted"
        >
          <span
            :if={@meta != []}
            data-part="upgrade-card-meta"
            class="flex min-w-0 items-center gap-1.5"
          >{render_slot(@meta)}</span>
          <span :if={@time} data-part="upgrade-card-time" class="ml-auto shrink-0">{@time}</span>
        </div>
      </div>
      <.button
        :if={@action}
        color={@action_color}
        size="xs"
        disabled={@action_disabled}
        title={@action_title}
        phx-click={@on_action}
        class="w-full justify-center"
      >
        <.icon name={@action_icon} size="sm" />{@action}
      </.button>
    </div>
    """
  end

  def upgrade_card(assigns) do
    ~H"""
    <div data-part="upgrade-card" class={[dashed_card(), @class]} {@rest}>
      <b class="flex items-center gap-1.5 font-medium text-ink"><.icon name={@icon} size="sm" />{@title}</b>
      <span>{render_slot(@inner_block)}</span>
      <span
        :if={@meta != []}
        data-part="upgrade-card-meta"
        class="flex items-center gap-1.5 text-[12px] text-muted"
      >{render_slot(@meta)}</span>
      <.button
        :if={@action}
        color={@action_color}
        size="xs"
        disabled={@action_disabled}
        title={@action_title}
        phx-click={@on_action}
        class={if(@action_block, do: "w-full justify-center", else: "w-fit")}
      >{@action}</.button>
    </div>
    """
  end

  defp sb_tree(assigns) do
    ~H"""
    <div
      :if={@brand_card == [] and (@brand_map != %{} or @brand_mark != [] or @collapsible)}
      data-part="sidebar-tree-head"
      class="flex items-center gap-2"
    >
      <div data-part="sidebar-tree-brand" class="min-w-0 flex-1">
        <.sb_brand brand={@brand_map} brand_mark={@brand_mark} switch={false} />
      </div>
      <button
        :if={@collapsible}
        data-part="sidebar-tree-button"
        type="button"
        data-lu-sb-toggle
        aria-label={@collapse_label}
        class={[
          "relative mb-2.5 grid size-8 shrink-0 cursor-pointer place-items-center rounded-md border border-line bg-panel text-ink-2 transition-colors duration-150 hover:bg-hover"
        ]}
      >
        <.icon name="sidebar" />
      </button>
    </div>
    <.sb_brand_card :for={card <- @brand_card} card={card} toggle={@collapsible && @collapse_label} />
    <.sb_entries
      entries={@entries}
      format="tree"
      group_style={@group_style}
      id={@id}
      nav_class={@nav_class}
      flat={@flat}
      active_link={@active_link}
    />
    <.grow :if={@foot?} />
    <div :if={foot_groups(@entries) != []}>
      <.sb_item :for={item <- foot_items(@entries)} item={item} format="tree" id={@id} />
    </div>
    <.sb_user :if={@footer_mode in ["user", "plan"] and @user} user={@user} />
    <.sb_version :if={@footer_mode == "version" and @version_map} version={@version_map} />
    {render_slot(@sidebar_footer)}
    <.drawer drawer={@mobile_drawer} />
    """
  end

  defp sb_nested(assigns) do
    ~H"""
    <.sb_team :if={@brand_card == []} brand={@brand_map} id={@id} />
    <.sb_brand_card :for={card <- @brand_card} card={card} />
    <.sb_entries
      entries={@entries}
      format="nested"
      group_style={@group_style}
      id={@id}
      nav_class={@nav_class}
      flat={@flat}
      active_link={@active_link}
    />
    <.grow :if={@foot?} />
    <div :if={foot_groups(@entries) != []}>
      <.sb_item :for={item <- foot_items(@entries)} item={item} format="nested" id={@id} />
    </div>
    <.sb_version :if={@footer_mode == "version" and @version_map} version={@version_map} />
    <.sb_user_menu :if={@footer_mode in ["user", "plan"] and @user} user={@user} id={@id} />
    {render_slot(@sidebar_footer)}
    <.drawer drawer={@mobile_drawer} />
    """
  end

  # `data-palette="midone"`: the rail is on `bg-shell`, so its icons, fills and logo take `on-shell` (the same
  # choices as the floating layout's rail: rest 80%, hover and active `on-shell/10`; see MIGRATION.md).
  @rail_midone [
    "midone:[&_:is([data-part=rail-btn-link],[data-part=sidebar-rail-button]):not([aria-current=page])]:text-on-shell/80",
    "midone:[&_:is([data-part=rail-btn-link],[data-part=sidebar-rail-button]):not([aria-current=page]):hover]:bg-on-shell/10",
    "midone:[&_:is([data-part=rail-btn-link],[data-part=sidebar-rail-button]):not([aria-current=page]):hover]:text-on-shell",
    "midone:[&_[data-part=rail-btn-link][aria-current=page]]:bg-on-shell/10",
    "midone:[&_[data-part=rail-btn-link][aria-current=page]]:text-on-shell",
    "midone:[&_[data-part=rail-logo]]:bg-on-shell/15",
    "midone:[&_[data-part=rail-logo]]:text-on-shell"
  ]

  defp rail_midone, do: @rail_midone

  defp sb_rail(assigns) do
    changed0 = assigns.__changed__
    assigns = assign_new(assigns, :locale, fn -> nil end)

    entries = assigns.entries
    groups = for {:group, g} <- entries, !g[:footer], do: g

    home =
      Enum.find_value(entries, fn
        {:item, i} -> i
        _ -> nil
      end)

    others = for {:item, i} <- entries, i != home, do: i
    foots = for {:group, g} <- entries, g[:footer], item <- g.items, do: item
    active = Enum.find(groups, &group_active?/1) || List.first(groups)

    assigns =
      assign(assigns,
        groups: groups,
        home: home,
        others: others,
        foots: foots,
        active_group: active
      )

    assigns =
      settle(assigns, changed0,
        groups: [:entries],
        home: [:entries],
        others: [:entries, :home],
        foots: [:entries],
        active_group: [:groups]
      )

    ~H"""
    <nav
      data-part="sidebar-rail-nav"
      aria-label={@label}
      class={["flex w-16 flex-none flex-col items-center gap-1.5 bg-shell py-3", rail_midone()]}
    >
      <span data-part="rail-logo" class={rail_logo_classes()}>
        <img
          :if={@brand_map[:src]}
          data-part="sidebar-rail-img"
          src={@brand_map[:src]}
          alt=""
          class="absolute inset-0 size-full rounded-[inherit] object-cover"
        />
        <span :if={!@brand_map[:src]}>{@brand_map[:logo] || first_letter(@brand_map[:name])}</span>
      </span>
      <.rail_btn :if={@home} item={@home} />
      <.sb_avatar :if={@user && @footer_mode == "user"} user={@user} size={32} />
      <.rail_btn :for={g <- @groups} item={group_as_item(g)} on={g == @active_group} />
      <.rail_extra_btn :for={x <- @rail_extra} app={x} />
      <.rail_btn :for={i <- @others} item={i} />
      <.grow />
      <.rail_btn :for={i <- @foots} item={i} />
      <button
        :if={@collapsible}
        data-part="sidebar-rail-button"
        type="button"
        data-lu-sb-toggle
        class={rail_btn_classes(false)}
        aria-label={@collapse_label}
      >
        <.icon name="sidebar" />
      </button>
    </nav>
    <div
      :if={@active_group}
      data-part="rail-panel"
      data-lu-subnav
      class={[subnav_classes(), "rounded-r-xl bg-panel group-data-[collapsed]/side:hidden"]}
    >
      <h4 data-part="sidebar-rail-title" class={subnav_title_classes()}>{@active_group.group}</h4>
      <.button
        :if={@active_group[:action]}
        canvas
        appearance="primary"
        {dest(@active_group.action) || [href: "#"]}
        class="mb-2.5 w-full"
      >
        <.icon :if={@active_group.action[:icon]} name={sb_icon(@active_group.action[:icon])} />{@active_group.action[
          :label
        ]}
      </.button>
      <.sb_group_items items={@active_group.items} id={@id} />
      <div :if={@active_group[:try]} data-part="sidebar-rail-try-heading" class={nav_h_classes()}>
        {@active_group.try[:label] || I18n.t("sidebar.try", @locale)}
      </div>
      <.sb_item
        :for={i <- (@active_group[:try] || %{})[:items] || []}
        item={normalize_item(i, "rail", @current, @match)}
        format="rail"
        id={@id}
      />
      <.grow />
      <.sb_trial :if={@trial} trial={@trial} />
      <.sb_version :if={@footer_mode == "version" and @version_map} version={@version_map} />
      {render_slot(@sidebar_footer)}
      <.drawer drawer={@mobile_drawer} />
    </div>
    """
  end

  ## Aurora

  # Open, the three groups (brand and search, navigation, user) are one glass card (`@au_shell`, radius
  # 20, padding 10); collapsed, that card has no box (`contents`) and each group is a card of its own
  # (`@au_card`, radius 18, 56px wide with the rail padding).
  @au_card "flex flex-col gap-1 border border-transparent in-data-[collapsed]:not-in-data-[expanded]:rounded-[18px] in-data-[collapsed]:not-in-data-[expanded]:border-glass-line in-data-[collapsed]:not-in-data-[expanded]:bg-glass in-data-[collapsed]:not-in-data-[expanded]:p-[7px] in-data-[collapsed]:not-in-data-[expanded]:shadow-xs in-data-[collapsed]:not-in-data-[expanded]:backdrop-blur-[14px]"
  @au_shell "flex h-full min-h-0 flex-col gap-2 rounded-[20px] border border-glass-line bg-glass p-2.5 shadow-xs backdrop-blur-[14px] in-data-[collapsed]:not-in-data-[expanded]:contents"
  @au_shell_cards "flex h-full min-h-0 flex-col gap-2.5 rounded-[20px] border border-line-strong bg-sunken p-2.5 in-data-[collapsed]:not-in-data-[expanded]:contents"
  # The column of the icons: 10px from the edge of the item (the 20px icon centres in the 40px item).
  @au_col "pl-2.5"
  # What leaves in the first half of the change (100ms) and comes back in the second: with opacity and
  # a clip (`inset(0)` open, so the two ends interpolate), never `display: none` or a width, so the
  # labels are not laid out again and stay there for screen readers.
  @au_fade "transition-[opacity,clip-path] duration-100 delay-100 [clip-path:inset(0)] in-data-[collapsed]:not-in-data-[expanded]:opacity-0 in-data-[collapsed]:not-in-data-[expanded]:[clip-path:inset(0_100%_0_0)] in-data-[collapsed]:not-in-data-[expanded]:delay-0"
  @au_item "relative flex h-10 w-full flex-none cursor-pointer items-center gap-3 overflow-hidden rounded-[12px] pr-2.5 text-left text-[14px] font-medium no-underline outline-none transition-[padding,background-color,color] duration-200 in-data-[collapsed]:not-in-data-[expanded]:pr-0 focus-visible:shadow-focus-inset [&_svg:not([data-caret])]:size-5 [&_svg:not([data-caret])]:flex-none"
  @au_on "bg-panel text-ink shadow-[0_0_0_1px_var(--lu-line),var(--lu-shadow-xs)]"
  @au_off "bg-transparent text-ink-2 hover:bg-hover hover:text-ink"
  @au_child "relative flex h-[34px] w-full items-center rounded-md pr-2.5 pl-[42px] text-left text-[13.5px] no-underline outline-none transition-colors before:absolute before:-inset-y-0.5 before:left-[19px] before:w-[1.5px] before:content-[''] focus-visible:shadow-focus-inset"
  @au_child_on "bg-panel font-medium text-ink shadow-[0_0_0_1px_var(--lu-line),var(--lu-shadow-xs)] before:bg-ink"
  @au_child_off "text-ink-2 before:bg-line-strong hover:bg-hover hover:text-ink"
  @au_menu "fixed top-0 left-0 z-50 hidden w-60 flex-col gap-0.5 rounded-lg border border-line bg-panel p-1.5 text-ink shadow-popover before:absolute before:top-(--ay) before:-left-[7px] before:size-3 before:rotate-45 before:rounded-bl-[3px] before:border-b before:border-l before:border-line before:bg-panel before:content-[''] md:data-[open]:flex"
  @au_menu_item "flex h-[34px] w-full items-center rounded-[10px] px-2 text-[13.5px] no-underline outline-none hover:bg-hover hover:text-ink focus-visible:bg-hover focus-visible:shadow-focus-inset"

  # The entries with a `uid` in each item (the ids of its children, submenu and preview), the lists
  # of the previews and of the submenus (drawn outside the glass cards: a `fixed` box inside a
  # `backdrop-filter` one is placed by it) and the runs the nav card draws.
  defp au_prepare(entries, id, flat?) do
    {entries, _} =
      Enum.map_reduce(entries, 0, fn
        {:item, i}, n ->
          {{:item, au_uid(i, id, n)}, n + 1}

        {:group, g}, n ->
          {items, n} =
            Enum.map_reduce(g.items, n, fn
              %{group: _} = nested, n -> {nested, n}
              i, n -> {au_uid(i, id, n), n + 1}
            end)

          {{:group, %{g | items: items}}, n}

        other, n ->
          {other, n}
      end)

    all =
      Enum.flat_map(entries, fn
        {:item, i} -> [i]
        {:group, g} -> Enum.reject(g.items, &Map.has_key?(&1, :group))
        _ -> []
      end)

    previews = for i <- all, i[:pv_id], do: %{id: i.pv_id, preview: i.preview}

    menus =
      for i <- all, i.children != [], !i[:disabled] do
        %{id: i.menu_id, label: i[:label], icon: i[:icon], children: i.children}
      end

    {entries, previews, menus, au_runs(entries, flat?)}
  end

  defp au_uid(item, id, n) do
    uid = "#{id}-n#{n}"
    kids? = (item[:children] || []) != [] and !item[:disabled]
    pv? = !kids? and is_map(item[:preview]) and !item[:disabled]

    item
    |> Map.put(:uid, uid)
    |> Map.put(:kids_id, "#{uid}-kids")
    |> Map.put(:menu_id, "#{uid}-menu")
    |> Map.put(:pv_id, pv? && "#{uid}-pv")
  end

  # `[%{key:, kind: :items | :loose | :sep | :group, items:, group:}]` of the navigation card. The
  # footer groups are not in it: their items go to the user card (`au_foot_items/1`, #151).
  defp au_runs(entries, flat?) do
    {_foot, rest} = Enum.split_with(entries, &match?({:group, %{footer: true}}, &1))

    runs =
      rest
      |> runs(flat?)
      |> Enum.with_index()
      |> Enum.map(fn
        {{:items, items}, n} -> %{key: "r#{n}", kind: :items, items: items, group: nil}
        {{:loose, item}, n} -> %{key: "r#{n}", kind: :loose, items: [item], group: nil}
        {{:sep, _}, n} -> %{key: "r#{n}", kind: :sep, items: [], group: nil}
        {{:group, g}, n} -> %{key: "r#{n}", kind: :group, items: [], group: g}
      end)

    runs
  end

  defp au_foot_items(entries) do
    for {:group, %{footer: true} = g} <- entries, i <- g.items, !Map.has_key?(i, :group), do: i
  end

  defp sb_aurora(assigns) do
    changed0 = assigns.__changed__

    {entries, previews, menus, runs} =
      au_prepare(assigns.entries, assigns.id, assigns.flat)

    brand = assigns.brand_map

    assigns =
      assign(assigns,
        previews: previews,
        menus: menus,
        runs: runs,
        foot_items: au_foot_items(entries),
        subtitle: brand[:subtitle] || brand[:sub],
        search_click: au_search_click(assigns.search),
        user_on: assigns.user != nil and assigns.footer_mode in ["user", "plan"],
        has_nav: runs != []
      )

    assigns =
      settle(assigns, changed0,
        previews: [:entries, :id, :flat],
        menus: [:entries, :id, :flat],
        runs: [:entries, :id, :flat],
        foot_items: [:entries, :id, :flat],
        subtitle: [:brand_map],
        search_click: [:search],
        user_on: [:user, :footer_mode],
        has_nav: [:entries, :id, :flat]
      )

    ~H"""
    <div
      data-part="sidebar-aurora"
      class="group/aurora relative flex h-full min-h-0 flex-col gap-3 transition-[width,padding] duration-200 group-data-[peek]/side:absolute group-data-[peek]/side:inset-y-0 group-data-[peek]/side:-left-2 group-data-[peek]/side:z-40 group-data-[peek]/side:w-[calc(var(--lu-sidebar-open-w,248px)_+_16px)] group-data-[peek]/side:rounded-2xl group-data-[peek]/side:bg-app group-data-[peek]/side:p-2 group-data-[peek]/side:shadow-popover"
    >
      <div data-part="sidebar-aurora-card" class={au_shell(@group_style)}>
        <.sb_brand_card
          :for={card <- @brand_card}
          card={card}
          toggle={@collapsible && @collapse_label}
        />
        <div :if={@brand_card == [] or @search} data-part="sidebar-aurora-top" class={au_card()}>
          <div
            :if={@brand_card == []}
            data-part="sidebar-aurora-head"
            class="flex min-w-0 items-center in-data-[collapsed]:not-in-data-[expanded]:flex-col in-data-[collapsed]:not-in-data-[expanded]:items-start"
          >
            <div :if={@brand_mark != []} data-part="sidebar-aurora-brand" class="min-w-0 flex-1">
              {render_slot(@brand_mark)}
            </div>
            <div
              :if={@brand_mark == []}
              data-part="brand"
              class="flex min-w-0 flex-1 items-center"
            >
              <span
                data-part="sidebar-aurora-logo-cell"
                class="grid size-10 flex-none place-items-center"
              >
                <span
                  data-part="sidebar-brand-logo"
                  class="relative grid size-8 place-items-center overflow-hidden rounded-[10px] bg-inverse text-[12.5px] leading-4 text-on-inverse"
                >
                  <img
                    :if={@brand_map[:src]}
                    data-part="sidebar-brand-img"
                    src={@brand_map[:src]}
                    alt=""
                    class="absolute inset-0 size-full rounded-[inherit] object-cover"
                  />
                  <.chart_mark :if={!@brand_map[:src] and @brand_map[:mark]} />
                  <%= if !@brand_map[:src] and !@brand_map[:mark] do %>
                    {@brand_map[:logo] || first_letter(@brand_map[:name])}
                  <% end %>
                </span>
              </span>
              <span
                data-part="sidebar-aurora-brand-text"
                class={[
                  "ml-2 flex min-w-0 flex-1 flex-col transition-[opacity,display] transition-discrete duration-100 in-data-[collapsed]:not-in-data-[expanded]:hidden in-data-[collapsed]:not-in-data-[expanded]:opacity-0 starting:opacity-0"
                ]}
              >
                <b
                  data-part="sidebar-brand-name"
                  class="truncate text-[14.5px] leading-[19px] font-semibold text-ink"
                >{@brand_map[:name]}</b>
                <span
                  :if={@subtitle}
                  data-part="sidebar-brand-sub"
                  class="truncate text-[12px] leading-4 text-muted"
                >{@subtitle}</span>
              </span>
            </div>
            <button
              :if={@collapsible}
              data-part="sidebar-aurora-toggle"
              type="button"
              data-lu-sb-toggle
              aria-label={@collapse_label}
              aria-keyshortcuts="Control+B Meta+B"
              class="mr-0.5 grid size-10 flex-none cursor-pointer place-items-center rounded-md text-ink-2 outline-none transition-colors duration-150 hover:bg-hover hover:text-ink focus-visible:shadow-focus-inset in-data-[collapsed]:not-in-data-[expanded]:mr-0 [&_svg]:size-[18px]"
            >
              <.icon name="sidebar" />
            </button>
          </div>
          <button
            :if={@search}
            data-part="sidebar-aurora-search"
            type="button"
            phx-click={@search_click}
            data-lu-au-nav
            aria-label={@search[:label]}
            class="flex h-10 w-full cursor-pointer items-center gap-3 overflow-hidden rounded-md bg-panel pr-2 pl-2.5 text-left text-[13.5px] text-muted shadow-[0_0_0_1px_var(--lu-line)] outline-none transition-[padding,background-color,box-shadow] duration-200 in-data-[collapsed]:not-in-data-[expanded]:bg-transparent in-data-[collapsed]:not-in-data-[expanded]:pr-0 in-data-[collapsed]:not-in-data-[expanded]:shadow-none hover:text-ink focus-visible:shadow-focus-inset [&_svg]:size-5 [&_svg]:flex-none"
          >
            <.icon name="search" />
            <span class={["min-w-0 flex-1 truncate", au_fade()]}>{@search[:label]}</span>
            <span
              :if={@search[:kbd]}
              data-part="sidebar-aurora-search-kbd"
              class={[
                "rounded-[5px] border border-line px-1.5 py-px font-mono text-[11px] text-ink-2",
                au_fade()
              ]}
            >{@search[:kbd]}</span>
          </button>
        </div>
        <nav
          :if={@has_nav}
          id={"#{@id}-nav"}
          aria-label={@label}
          phx-hook="LedgerUI.RailPreview"
          data-lu-when="collapsed"
          data-lu-delay="80"
          class="flex min-h-0 flex-col in-data-[collapsed]:not-in-data-[expanded]:mt-10"
        >
          <div
            data-part="sidebar-aurora-nav"
            class={[
              au_card(),
              @group_style == "card" && "not-in-data-[collapsed]:gap-2.5 in-data-[expanded]:gap-2.5",
              "min-h-0 overflow-x-hidden overflow-y-auto [scrollbar-width:thin] [scrollbar-color:var(--lu-line-strong)_transparent]",
              "in-data-[collapsed]:not-in-data-[expanded]:[scrollbar-width:none] in-data-[collapsed]:not-in-data-[expanded]:[&::-webkit-scrollbar]:hidden",
              @nav_class
            ]}
          >
            <.au_run :for={r <- @runs} :key={r.key} run={r} id={@id} group_style={@group_style} />
          </div>
          <.au_preview :for={p <- @previews} :key={p.id} id={p.id} preview={p.preview} />
          <.au_menu :for={m <- @menus} :key={m.id} menu={m} />
        </nav>
        <div data-part="sidebar-spacer" class="min-h-0 flex-1"></div>
        <.au_user
          :if={@user_on or @foot_items != []}
          user={@user_on && @user}
          foot={@foot_items}
          id={@id}
        />
        {render_slot(@sidebar_footer)}
        <.drawer drawer={@mobile_drawer} />
      </div>
    </div>
    """
  end

  defp au_card, do: @au_card
  defp au_shell("card"), do: @au_shell_cards
  defp au_shell(_), do: @au_shell
  defp au_fade, do: @au_fade

  defp au_search_click(nil), do: nil
  defp au_search_click(%{click: c}) when c not in [nil, false], do: c
  defp au_search_click(%{navigate: to}) when is_binary(to), do: JS.navigate(to)
  defp au_search_click(_), do: nil

  # `group_style="card"`: the look of a group, set from its box as descendant utilities (they win over the ones of
  # the heading and of the items). Collapsed, the line and the mark go; `aurora` also drops the box.
  @group_card "rounded-[14px] border border-line-strong bg-panel p-2 [&>[data-part=sidebar-group-heading]]:mt-0 [&>[data-part=sidebar-group-heading]]:h-8 [&>[data-part=sidebar-group-heading]]:rounded-sm [&>[data-part=sidebar-group-heading]]:px-2 [&>[data-part=sidebar-group-heading]]:py-0 [&>[data-part=sidebar-group-heading]]:font-sans [&>[data-part=sidebar-group-heading]]:text-[13px] [&>[data-part=sidebar-group-heading]]:font-medium [&>[data-part=sidebar-group-heading]]:normal-case [&>[data-part=sidebar-group-heading]]:tracking-normal [&>[data-part=sidebar-group-heading]]:text-ink-2 " <>
                "[&>[aria-expanded]:hover]:bg-hover [&_[data-part=sidebar-group-items]]:mt-1 [&_[data-part=sidebar-group-items]]:ml-2 [&_[data-part=sidebar-group-items]]:border-l [&_[data-part=sidebar-group-items]]:border-line-strong [&_[data-part=sidebar-group-items]]:pl-2.5 " <>
                "[&_[data-part=sidebar-group-items]>a[aria-current=page]]:relative [&_[data-part=sidebar-group-items]>a[aria-current=page]]:overflow-visible [&_[data-part=sidebar-group-items]>a[aria-current=page]]:before:absolute [&_[data-part=sidebar-group-items]>a[aria-current=page]]:before:inset-y-2 [&_[data-part=sidebar-group-items]>a[aria-current=page]]:before:-left-3 [&_[data-part=sidebar-group-items]>a[aria-current=page]]:before:w-[3px] [&_[data-part=sidebar-group-items]>a[aria-current=page]]:before:rounded-[2px] [&_[data-part=sidebar-group-items]>a[aria-current=page]]:before:bg-accent-500 [&_[data-part=sidebar-group-items]>a[aria-current=page]]:before:content-[''] " <>
                "in-data-[collapsed]:not-in-data-[expanded]:[&_[data-part=sidebar-group-items]]:mt-0 in-data-[collapsed]:not-in-data-[expanded]:[&_[data-part=sidebar-group-items]]:ml-0 in-data-[collapsed]:not-in-data-[expanded]:[&_[data-part=sidebar-group-items]]:border-l-0 in-data-[collapsed]:not-in-data-[expanded]:[&_[data-part=sidebar-group-items]]:pl-0 in-data-[collapsed]:not-in-data-[expanded]:[&_[data-part=sidebar-group-items]>a[aria-current=page]]:before:hidden"
  # a closed group of a collapsed menu has nothing to show: no empty box
  @sb_group_card @group_card <>
                   " in-data-[collapsed]:not-in-data-[expanded]:rounded-[13px] in-data-[collapsed]:not-in-data-[expanded]:p-[3px] in-data-[collapsed]:not-in-data-[expanded]:has-[>[hidden]]:hidden"
  @au_group_card "flex flex-none flex-col " <>
                   @group_card <>
                   " in-data-[collapsed]:not-in-data-[expanded]:rounded-none in-data-[collapsed]:not-in-data-[expanded]:border-0 in-data-[collapsed]:not-in-data-[expanded]:bg-transparent in-data-[collapsed]:not-in-data-[expanded]:p-0 in-data-[collapsed]:not-in-data-[expanded]:[&>[data-part=sidebar-group-heading]]:h-0"

  defp au_group_card, do: @au_group_card
  defp sb_group_card, do: @sb_group_card

  attr :run, :map, required: true
  attr :id, :string, required: true
  attr :group_style, :string, default: "plain"

  defp au_run(%{run: %{kind: :items}} = assigns) do
    ~H"""
    <div data-part="sidebar-aurora-run" class="flex flex-col gap-1">
      <.au_item :for={i <- @run.items} :key={i.uid} item={i} id={@id} />
    </div>
    """
  end

  defp au_run(%{run: %{kind: :loose}} = assigns) do
    ~H"""
    <.au_item :for={i <- @run.items} :key={i.uid} item={i} id={@id} />
    """
  end

  defp au_run(%{run: %{kind: :sep}} = assigns) do
    ~H"""
    <div data-part="sidebar-aurora-separator" class="mx-2 my-1 h-px bg-line"></div>
    """
  end

  defp au_run(assigns) do
    ~H"""
    <.au_group group={@run.group} id={@id} group_style={@group_style} />
    """
  end

  attr :group, :map, required: true
  attr :id, :string, required: true
  attr :group_style, :string, default: "plain"

  defp au_group(assigns) do
    g = assigns.group
    collapsible = collapsible?(g, "aurora")
    open = !collapsible or group_open?(g)

    assigns =
      assign(assigns,
        items: Enum.reject(g.items, &Map.has_key?(&1, :group)),
        body_id: gid(assigns.id, g.group),
        heads: [%{label: g.group, collapsible: collapsible, open: open, key: g.group}],
        closed: !open
      )

    ~H"""
    <section
      data-part="sidebar-aurora-group"
      class={if(@group_style == "card", do: au_group_card(), else: "flex flex-col")}
    >
      <%= for h <- @heads do %>
        <button
          :if={h.collapsible}
          type="button"
          data-part="sidebar-group-heading"
          data-lu-sb-group={h.key}
          data-lu-au-nav
          aria-expanded={to_string(h.open)}
          aria-controls={@body_id}
          class={[
            "group/exp mt-1.5 flex h-7 w-full flex-none cursor-pointer items-center gap-1 overflow-hidden rounded-md pr-2.5 pl-2.5 text-left text-[12px] font-medium text-muted outline-none transition-[height,opacity,padding,margin,visibility] duration-200 hover:text-ink focus-visible:shadow-focus-inset",
            "in-data-[collapsed]:not-in-data-[expanded]:invisible in-data-[collapsed]:not-in-data-[expanded]:mt-0 in-data-[collapsed]:not-in-data-[expanded]:h-0 in-data-[collapsed]:not-in-data-[expanded]:opacity-0"
          ]}
        >
          <span class="min-w-0 flex-1 truncate">{h.label}</span>
          <.icon
            name="chevron-down"
            size="sm"
            data-caret
            class="flex-none transition-transform duration-200 group-aria-[expanded=false]/exp:-rotate-90"
          />
        </button>
        <div
          :if={!h.collapsible}
          data-part="sidebar-group-heading"
          class="mt-1.5 flex h-7 flex-none items-center overflow-hidden pr-2.5 pl-2.5 text-[12px] font-medium text-muted transition-[height,opacity,margin,visibility] duration-200 in-data-[collapsed]:not-in-data-[expanded]:invisible in-data-[collapsed]:not-in-data-[expanded]:mt-0 in-data-[collapsed]:not-in-data-[expanded]:h-0 in-data-[collapsed]:not-in-data-[expanded]:opacity-0"
        >
          <span class="truncate">{h.label}</span>
        </div>
      <% end %>
      <div
        id={@body_id}
        data-lu-au-body
        data-closed={@closed && ""}
        class="grid grid-rows-[1fr] transition-[grid-template-rows,visibility] duration-200 not-in-data-[collapsed]:data-[closed]:invisible not-in-data-[collapsed]:data-[closed]:grid-rows-[0fr] in-data-[expanded]:data-[closed]:invisible in-data-[expanded]:data-[closed]:grid-rows-[0fr]"
      >
        <div class="min-h-0 overflow-hidden">
          <div data-part="sidebar-group-items" class="flex flex-col gap-1">
            <.au_item :for={i <- @items} :key={i.uid} item={i} id={@id} />
          </div>
        </div>
      </div>
    </section>
    """
  end

  attr :item, :map, required: true
  attr :id, :string, required: true

  defp au_item(%{item: %{disabled: d}} = assigns) when d not in [nil, false] do
    ~H"""
    <span
      data-part="sidebar-item-disabled"
      aria-disabled="true"
      title={@item[:title] || (is_binary(@item[:disabled]) && @item[:disabled]) || nil}
      class={au_item_class(false, "cursor-not-allowed opacity-45")}
    >
      <.au_inner item={@item} />
    </span>
    """
  end

  defp au_item(%{item: %{children: [_ | _]}} = assigns) do
    item = assigns.item

    assigns =
      assign(assigns,
        dest: dest(item),
        key: item[:label] || item[:icon],
        open: item_open?(item),
        on: item[:active] == true or item[:child_active] == true
      )

    ~H"""
    <div data-part="sidebar-aurora-parent" class="flex flex-col gap-1">
      <a
        :if={@dest}
        data-part="sidebar-item-link"
        {anchor(@dest)}
        data-lu-au-item
        data-lu-au-nav
        data-lu-sb-parent={@key}
        data-lu-sb-dest="1"
        data-lu-au-kids={@item.kids_id}
        data-lu-au-menu={@item.menu_id}
        data-lu-hotkey={@item[:hotkey]}
        aria-expanded={to_string(@open)}
        aria-controls={@item.kids_id}
        aria-current={@item[:active] && "page"}
        class={au_item_class(@item[:active] == true, @item[:class])}
      >
        <.au_inner item={@item} caret />
      </a>
      <button
        :if={!@dest}
        data-part="sidebar-item-link"
        type="button"
        data-lu-au-item
        data-lu-au-nav
        data-lu-sb-parent={@key}
        data-lu-au-kids={@item.kids_id}
        data-lu-au-menu={@item.menu_id}
        aria-expanded={to_string(@open)}
        aria-controls={@item.kids_id}
        class={au_item_class(false, @item[:class])}
      >
        <.au_inner item={@item} caret />
      </button>
      <div
        id={@item.kids_id}
        data-lu-au-body
        data-closed={!@open && ""}
        class="grid grid-rows-[1fr] transition-[grid-template-rows,visibility] duration-200 in-data-[collapsed]:not-in-data-[expanded]:invisible in-data-[collapsed]:not-in-data-[expanded]:grid-rows-[0fr] data-[closed]:invisible data-[closed]:grid-rows-[0fr]"
      >
        <div class="min-h-0 overflow-hidden">
          <div data-part="sidebar-item-children" class="flex flex-col gap-1">
            <a
              :for={k <- @item.children}
              data-part="sidebar-item-child-link"
              {anchor(dest(k))}
              data-lu-au-nav
              data-lu-au-of={@key}
              data-lu-match={k[:match_path]}
              data-lu-hotkey={k[:hotkey]}
              aria-current={k[:active] && "page"}
              class={au_child_class(k[:active] == true)}
            >
              <span class="truncate">{k[:label]}</span>
            </a>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp au_item(assigns) do
    assigns = assign(assigns, dest: dest(assigns.item))

    ~H"""
    <a
      data-part="sidebar-item-link"
      {anchor(@dest)}
      data-lu-au-item
      data-lu-au-nav
      data-rail-item={@item.pv_id && ""}
      data-lu-match={@item[:match_path]}
      data-lu-hotkey={@item[:hotkey]}
      aria-describedby={@item.pv_id}
      aria-current={@item[:active] && "page"}
      class={au_item_class(@item[:active] == true, @item[:class])}
      {style_attr(@item[:style])}
    >
      <.au_inner item={@item} />
    </a>
    """
  end

  defp au_item_class(on, extra),
    do: cx(["group/it", @au_item, @au_col, if(on, do: @au_on, else: @au_off), extra])

  defp au_child_class(on), do: cx([@au_child, if(on, do: @au_child_on, else: @au_child_off)])

  attr :item, :map, required: true
  attr :caret, :boolean, default: false

  defp au_inner(assigns) do
    ~H"""
    <.icon :if={@item[:icon]} name={sb_icon(@item[:icon])} />
    <span
      data-part="sidebar-aurora-label"
      data-lu-au-label
      class={["min-w-0 flex-1 truncate", au_fade()]}
    >{@item[:label]}</span>
    <.sb_tone_badge :if={@item[:badge_tone]} item={@item} />
    <span
      :if={@item[:count] != nil and !tone_count?(@item)}
      data-part="sidebar-item-count"
      class={["text-[12px] font-normal text-muted tabular-nums", au_fade()]}
    >{@item[:count]}</span>
    <.icon
      :if={@caret}
      name="chevron-down"
      size="sm"
      data-caret
      class={[
        "flex-none text-muted transition-transform group-aria-[expanded=true]/it:rotate-180",
        au_fade()
      ]}
    />
    <span
      :if={@item[:alert] || (@item[:badge] && !@item[:badge_tone])}
      data-part="sidebar-aurora-alert"
      role={is_binary(@item[:badge]) && "img"}
      aria-label={is_binary(@item[:badge]) && @item[:badge]}
      class="size-[7px] flex-none rounded-full bg-neg ring-2 ring-panel in-data-[collapsed]:not-in-data-[expanded]:absolute in-data-[collapsed]:not-in-data-[expanded]:top-2 in-data-[collapsed]:not-in-data-[expanded]:right-2"
    ></span>
    """
  end

  attr :id, :string, required: true
  attr :preview, :map, required: true

  defp au_preview(assigns) do
    assigns =
      assign(assigns,
        title: assigns.preview[:title],
        description: assigns.preview[:description],
        image: assigns.preview[:image]
      )

    ~H"""
    <div
      id={@id}
      popover="manual"
      role="tooltip"
      data-part="rail-preview"
      data-lu-rail-preview
      class={LedgerUI.Components.Rail.preview_class()}
    >
      <div
        :if={@image}
        data-part="rail-preview-art"
        class="relative h-24 overflow-hidden rounded-md bg-white/8"
      >
        <img src={@image} alt="" class="size-full object-cover" />
      </div>
      <b :if={@title} class="px-1 text-[15px] leading-5 font-medium text-white">{@title}</b>
      <span
        :if={@description}
        class={["px-1 pb-1 text-[13px] leading-[18px] text-white/62", @title && "-mt-1.5"]}
      >{@description}</span>
    </div>
    """
  end

  attr :menu, :map, required: true

  # The submenu of a parent when the menu is collapsed: the hook (`LedgerUI.Sidebar`) shows and
  # places it on hover or focus.
  defp au_menu(assigns) do
    ~H"""
    <div
      id={@menu.id}
      role="menu"
      aria-label={@menu.label}
      data-part="sidebar-aurora-submenu"
      data-lu-au-menu-box
      class={au_menu()}
    >
      <div
        data-part="sidebar-aurora-submenu-title"
        class="flex items-center gap-2 px-2 pt-2 pb-1.5 text-[13.5px] font-semibold text-ink [&_svg]:size-4 [&_svg]:text-ink-2"
      >
        <.icon :if={@menu[:icon]} name={sb_icon(@menu[:icon])} />{@menu.label}
      </div>
      <a
        :for={k <- @menu.children}
        data-part="sidebar-aurora-submenu-item"
        {anchor(dest(k))}
        role="menuitem"
        tabindex="-1"
        aria-current={k[:active] && "page"}
        class={[
          au_menu_item(),
          if(k[:active], do: "bg-tray font-medium text-ink", else: "text-ink-2")
        ]}
      >
        {k[:label]}
      </a>
    </div>
    """
  end

  defp au_menu, do: @au_menu
  defp au_menu_item, do: @au_menu_item

  attr :user, :any, required: true
  attr :foot, :list, default: []
  attr :id, :string, required: true

  # The last card: the items of the `footer: true` groups, then the user (when there is one).
  defp au_user(assigns) do
    ~H"""
    <div data-part="sidebar-aurora-user-wrap" class="relative flex-none">
      <div data-part="sidebar-aurora-user" class={au_card()}>
        <.au_item :for={i <- @foot} :key={i.uid} item={i} id={@id} />
        <div
          :if={@user}
          data-part="user"
          role={@user[:menu] && "button"}
          tabindex={@user[:menu] && "0"}
          phx-click={@user[:menu] && JS.toggle_attribute({"hidden", "hidden"}, to: "##{@id}-user")}
          class={[
            "flex h-10 w-full items-center gap-3 overflow-hidden rounded-md pr-2 pl-1 outline-none transition-[padding] duration-200 focus-visible:shadow-focus-inset",
            @user[:menu] && "cursor-pointer"
          ]}
        >
          <span class="flex-none"><.sb_avatar user={@user} size={32} /></span>
          <span
            data-part="sidebar-aurora-user-name"
            class={["min-w-0 flex-1 truncate text-[14px] font-medium text-ink", au_fade()]}
          >{@user[:name]}</span>
          <.icon
            name="updown"
            size="md"
            class={["flex-none text-muted", au_fade()]}
          />
        </div>
      </div>
      <div
        :if={@user && @user[:menu]}
        data-part="sidebar-user-menu-popover"
        id={"#{@id}-user"}
        class={cx([Dropdown.pop_classes(), "absolute bottom-0 left-full z-50 ml-2"])}
        role="menu"
        hidden
        phx-click-away={JS.set_attribute({"hidden", ""}, to: "##{@id}-user")}
      >
        <div data-part="sidebar-user-menu-head" class={[person_classes(), "px-2.5 py-2"]}>
          <.sb_avatar user={@user} size={32} />
          <span data-part="sidebar-user-menu-head-text" class={person_text_classes()}>
            <b data-part="sidebar-user-menu-head-name" class={person_name_classes()}>{@user[:name]}</b>
            <span
              :if={@user[:role] || @user[:email]}
              data-part="sidebar-user-menu-head-sub"
              class={person_sub_classes()}
            >{@user[:role] || @user[:email]}</span>
          </span>
        </div>
        <div data-part="sidebar-user-menu-separator" class={Dropdown.separator_classes()}></div>
        <.sb_menu items={@user[:menu]} />
      </div>
    </div>
    """
  end

  ## Midone

  # The look of `format="midone"`: the menu is on the frame (`bg-shell`, text `on-shell`) and the active top entry is
  # Midone's tab into the page (`.side-menu-tab`). The curves of the tab are a masked `::before` (the radial gradient
  # repeats down the tab, one curve above and one below its right half); a faint copy of the tab (the layer) sits one
  # step lower. In the dark theme the content has a hairline, so the tab carries it on with an SVG outline
  # (`mi_line/1`). `--tab-radius` is `2em`: the entry is `text-sm`, so 28px.
  @mi_tab_vars "[--tab-radius:2em] [--tab-fill:var(--lu-bg-page)] [--layer-fill:var(--lu-bg-page)] [--layer-opacity:0.2] dark:[--layer-fill:color-mix(in_oklab,var(--lu-ink)_6%,var(--lu-bg-shell))] dark:[--layer-opacity:1]"
  @mi_tab "bg-page text-accent-600 dark:text-ink " <>
            "mb-3 w-[calc(100%+1rem)] rounded-l-full ps-6 pe-5 font-medium " <>
            "before:pointer-events-none before:absolute before:-z-1 before:[inset:0_0_0_50%] before:[margin:calc(var(--tab-radius)*-1)_0] before:[border-block:var(--tab-radius)_solid_#0000] before:[border-radius:var(--tab-radius)_0_0_var(--tab-radius)/calc(2*var(--tab-radius))] before:bg-(--tab-fill) before:content-[''] " <>
            "before:[mask:radial-gradient(var(--tab-radius)_at_0_var(--tab-radius),#0000_99%,#000_101%)_100%_calc(-1*var(--tab-radius))/var(--tab-radius)_100%_repeat-y,conic-gradient(#000_0_0)_padding-box] " <>
            "dark:before:[mask:radial-gradient(var(--tab-radius)_at_0_var(--tab-radius),#0000_99%,#000_101%)_calc(100%-1px)_calc(-1*var(--tab-radius))/var(--tab-radius)_100%_repeat-y,conic-gradient(#000_0_0)_padding-box,linear-gradient(#000_0_0)_100%_0/1px_100%_no-repeat]"
  @mi_layer "pointer-events-none absolute -z-2 [inset:0.5rem_1px_-0.5rem_0.5rem] rounded-l-full bg-(--layer-fill) opacity-(--layer-opacity) dark:right-0 " <>
              "before:pointer-events-none before:absolute before:[inset:0_0_0_50%] before:[margin:calc(var(--tab-radius)*-1)_0] before:[border-block:var(--tab-radius)_solid_#0000] before:[border-radius:var(--tab-radius)_0_0_var(--tab-radius)/calc(2*var(--tab-radius))] before:bg-(--layer-fill) before:content-[''] " <>
              "before:[mask:radial-gradient(var(--tab-radius)_at_0_var(--tab-radius),#0000_99%,#000_101%)_100%_calc(-1*var(--tab-radius))/var(--tab-radius)_100%_repeat-y,conic-gradient(#000_0_0)_padding-box] " <>
              "dark:before:[mask:radial-gradient(var(--tab-radius)_at_0_var(--tab-radius),#0000_99%,#000_101%)_calc(100%-1px)_calc(-1*var(--tab-radius))/var(--tab-radius)_100%_repeat-y,conic-gradient(#000_0_0)_padding-box,linear-gradient(#000_0_0)_100%_0/1px_100%_no-repeat]"
  @mi_item "group/it relative flex flex-none cursor-pointer items-center text-left text-sm no-underline outline-none transition-[padding,margin,background-color,color] duration-200 focus-visible:ring-3 focus-visible:ring-on-shell/30 [&_svg:not([data-caret])]:size-[1.15rem] [&_svg:not([data-caret])]:flex-none"
  @mi_top "h-11 "
  @mi_top_off "mb-1 ms-2 w-[calc(100%-0.5rem)] rounded-full px-4 text-on-shell/80 hover:bg-on-shell/8 hover:text-on-shell in-data-[collapsed]:not-in-data-[expanded]:ps-[7px] in-data-[collapsed]:not-in-data-[expanded]:pe-0"
  @mi_top_on "in-data-[collapsed]:not-in-data-[expanded]:ps-[15px]"
  @mi_sub_item "relative flex h-10 w-full flex-none cursor-pointer items-center ps-4 pe-6 text-left text-sm no-underline outline-none transition-colors focus-visible:ring-3 focus-visible:ring-on-shell/30 [&_svg:not([data-caret])]:size-[1.15rem] [&_svg:not([data-caret])]:flex-none"
  @mi_sub_off "text-on-shell/80 hover:text-on-shell"
  @mi_sub_on "font-medium text-on-shell"
  @mi_label "ms-3 block min-w-0 truncate whitespace-nowrap in-data-[collapsed]:not-in-data-[expanded]:sr-only"
  @mi_pill "ms-3.5 flex h-[1.2rem] min-w-[1.15rem] items-center justify-center rounded-lg border px-2 text-xs font-medium in-data-[collapsed]:not-in-data-[expanded]:hidden"
  @mi_pill_off "border-on-shell/15 bg-on-shell/12 text-on-shell/80"
  @mi_pill_on "border-accent-600/15 bg-accent-600/15 text-accent-600/80 dark:border-ink/15 dark:bg-ink/15 dark:text-ink/80"
  @mi_title "mt-6 mb-2.5 ms-5 whitespace-nowrap text-xs uppercase text-on-shell/50 in-data-[collapsed]:not-in-data-[expanded]:ms-2 in-data-[collapsed]:not-in-data-[expanded]:text-center"

  defp sb_midone(assigns) do
    changed0 = assigns.__changed__

    {entries, previews, menus, runs} =
      au_prepare(assigns.entries, assigns.id, assigns.flat)

    brand = assigns.brand_map

    assigns =
      assign(assigns,
        previews: previews,
        menus: menus,
        runs: runs,
        foot_items: au_foot_items(entries),
        subtitle: brand[:subtitle] || brand[:sub],
        user_on: assigns.user != nil and assigns.footer_mode in ["user", "plan"],
        has_nav: runs != []
      )

    assigns =
      settle(assigns, changed0,
        previews: [:entries, :id, :flat],
        menus: [:entries, :id, :flat],
        runs: [:entries, :id, :flat],
        foot_items: [:entries, :id, :flat],
        subtitle: [:brand_map],
        user_on: [:user, :footer_mode],
        has_nav: [:entries, :id, :flat]
      )

    ~H"""
    <div
      data-part="sidebar-midone"
      class="group/midone relative flex h-full min-h-0 flex-col transition-[width,padding] duration-200 group-data-[peek]/side:absolute group-data-[peek]/side:inset-y-0 group-data-[peek]/side:left-0 group-data-[peek]/side:z-40 group-data-[peek]/side:w-(--lu-sidebar-open-w,275px) group-data-[peek]/side:rounded-r-2xl group-data-[peek]/side:bg-shell group-data-[peek]/side:pl-4 group-data-[peek]/side:shadow-lg"
    >
      <div
        data-part="sidebar-midone-head"
        class="mt-1 flex h-[65px] shrink-0 items-center pe-6 ps-4 in-data-[collapsed]:not-in-data-[expanded]:h-auto in-data-[collapsed]:not-in-data-[expanded]:flex-col in-data-[collapsed]:not-in-data-[expanded]:gap-3 in-data-[collapsed]:not-in-data-[expanded]:px-0 in-data-[collapsed]:not-in-data-[expanded]:pt-4"
      >
        <div :if={@brand_mark != []} data-part="sidebar-midone-brand" class="min-w-0 flex-1">
          {render_slot(@brand_mark)}
        </div>
        <div
          :if={@brand_mark == []}
          data-part="brand"
          class="flex min-w-0 flex-1 items-center gap-3.5"
        >
          <span
            data-part="sidebar-brand-logo"
            class="relative grid size-8 flex-none place-items-center overflow-hidden rounded-[10px] bg-on-shell/15 text-sm font-semibold text-on-shell"
          >
            <img
              :if={@brand_map[:src]}
              data-part="sidebar-brand-img"
              src={@brand_map[:src]}
              alt=""
              class="absolute inset-0 size-full rounded-[inherit] object-cover"
            />
            <.chart_mark :if={!@brand_map[:src] and @brand_map[:mark]} />
            <%= if !@brand_map[:src] and !@brand_map[:mark] do %>
              {@brand_map[:logo] || first_letter(@brand_map[:name])}
            <% end %>
          </span>
          <span
            data-part="sidebar-midone-brand-text"
            class="min-w-0 truncate text-base whitespace-nowrap in-data-[collapsed]:not-in-data-[expanded]:sr-only"
          >
            <span data-part="sidebar-brand-name" class="font-medium">{@brand_map[:name]}</span>
            <span :if={@subtitle} data-part="sidebar-brand-sub" class="font-light">{@subtitle}</span>
          </span>
        </div>
        <button
          :if={@collapsible}
          data-part="sidebar-midone-toggle"
          type="button"
          data-lu-sb-toggle
          aria-label={@collapse_label}
          aria-keyshortcuts="Control+B Meta+B"
          class="ms-auto flex flex-none cursor-pointer items-center justify-center rounded-md border border-on-shell/20 bg-on-shell/10 py-0.5 ps-0.5 pe-1 text-on-shell opacity-70 outline-none transition-[opacity,transform] hover:opacity-100 focus-visible:ring-3 focus-visible:ring-on-shell/30 dark:border-line dark:bg-page in-data-[collapsed]:not-in-data-[expanded]:ms-0 in-data-[collapsed]:not-in-data-[expanded]:rotate-180 [&_svg]:size-4"
        >
          <.icon name="chevron-left" />
        </button>
      </div>
      <nav
        :if={@has_nav}
        id={"#{@id}-nav"}
        aria-label={@label}
        phx-hook="LedgerUI.RailPreview"
        data-lu-when="collapsed"
        data-lu-delay="80"
        class="-me-px flex min-h-0 flex-1 flex-col"
      >
        <div
          data-part="sidebar-midone-nav"
          class={[
            "min-h-0 flex-1 overflow-x-hidden overflow-y-auto [scrollbar-width:none] [&::-webkit-scrollbar]:hidden",
            @nav_class
          ]}
        >
          <div class="pe-4 pb-3">
            <.mi_run :for={r <- @runs} :key={r.key} run={r} id={@id} />
          </div>
        </div>
        <.au_preview :for={p <- @previews} :key={p.id} id={p.id} preview={p.preview} />
        <.au_menu :for={m <- @menus} :key={m.id} menu={m} />
      </nav>
      <div :if={!@has_nav} data-part="sidebar-spacer" class="min-h-0 flex-1"></div>
      <.mi_user
        :if={@user_on or @foot_items != []}
        user={@user_on && @user}
        foot={@foot_items}
        id={@id}
      />
      {render_slot(@sidebar_footer)}
      <.drawer drawer={@mobile_drawer} />
    </div>
    """
  end

  attr :run, :map, required: true
  attr :id, :string, required: true

  defp mi_run(%{run: %{kind: kind}} = assigns) when kind in [:items, :loose] do
    ~H"""
    <.mi_item :for={i <- @run.items} :key={i.uid} item={i} id={@id} />
    """
  end

  defp mi_run(%{run: %{kind: :sep}} = assigns) do
    ~H"""
    <div data-part="sidebar-midone-separator" class="mx-5 my-2 h-px bg-on-shell/15"></div>
    """
  end

  defp mi_run(assigns) do
    ~H"""
    <.mi_group group={@run.group} id={@id} />
    """
  end

  attr :group, :map, required: true
  attr :id, :string, required: true

  defp mi_group(assigns) do
    g = assigns.group
    collapsible = collapsible?(g, "midone")
    open = !collapsible or group_open?(g)

    assigns =
      assign(assigns,
        items: Enum.reject(g.items, &Map.has_key?(&1, :group)),
        body_id: gid(assigns.id, g.group),
        heads: [%{label: g.group, collapsible: collapsible, open: open, key: g.group}],
        closed: !open,
        title_class: @mi_title
      )

    ~H"""
    <section data-part="sidebar-midone-group" class="flex flex-col">
      <%= for h <- @heads do %>
        <button
          :if={h.collapsible}
          type="button"
          data-part="sidebar-group-heading"
          data-lu-sb-group={h.key}
          data-lu-au-nav
          aria-expanded={to_string(h.open)}
          aria-controls={@body_id}
          class={[
            "group/exp flex cursor-pointer items-center gap-1 text-left outline-none focus-visible:ring-3 focus-visible:ring-on-shell/30",
            @title_class
          ]}
        >
          <span class="min-w-0 truncate in-data-[collapsed]:not-in-data-[expanded]:sr-only">{h.label}</span>
          <span
            aria-hidden="true"
            class="hidden w-full in-data-[collapsed]:not-in-data-[expanded]:block"
          >…</span>
          <.icon
            name="chevron-down"
            size="sm"
            data-caret
            class="flex-none transition-transform duration-200 group-aria-[expanded=false]/exp:-rotate-90 in-data-[collapsed]:not-in-data-[expanded]:hidden"
          />
        </button>
        <div :if={!h.collapsible} data-part="sidebar-group-heading" class={@title_class}>
          <span class="in-data-[collapsed]:not-in-data-[expanded]:sr-only">{h.label}</span>
          <span
            aria-hidden="true"
            class="hidden in-data-[collapsed]:not-in-data-[expanded]:block"
          >…</span>
        </div>
      <% end %>
      <div
        id={@body_id}
        data-lu-au-body
        data-closed={@closed && ""}
        class="grid grid-rows-[1fr] transition-[grid-template-rows,visibility] duration-300 not-in-data-[collapsed]:data-[closed]:invisible not-in-data-[collapsed]:data-[closed]:grid-rows-[0fr] in-data-[expanded]:data-[closed]:invisible in-data-[expanded]:data-[closed]:grid-rows-[0fr]"
      >
        <div class="min-h-0">
          <div data-part="sidebar-group-items" class="flex flex-col">
            <.mi_item :for={i <- @items} :key={i.uid} item={i} id={@id} />
          </div>
        </div>
      </div>
    </section>
    """
  end

  attr :item, :map, required: true
  attr :id, :string, required: true

  defp mi_item(%{item: %{disabled: d}} = assigns) when d not in [nil, false] do
    ~H"""
    <span
      data-part="sidebar-item-disabled"
      aria-disabled="true"
      title={@item[:title] || (is_binary(@item[:disabled]) && @item[:disabled]) || nil}
      class={mi_item_class(false, @item[:class], "cursor-not-allowed opacity-45")}
    >
      <.mi_inner item={@item} on={false} />
    </span>
    """
  end

  defp mi_item(%{item: %{children: [_ | _]}} = assigns) do
    item = assigns.item

    assigns =
      assign(assigns,
        dest: dest(item),
        key: item[:label] || item[:icon],
        open: item_open?(item),
        on: item[:active] == true or item[:child_active] == true
      )

    ~H"""
    <div data-part="sidebar-midone-parent" class="flex flex-col">
      <a
        :if={@dest}
        data-part="sidebar-item-link"
        {anchor(@dest)}
        data-lu-au-item
        data-lu-au-nav
        data-lu-sb-parent={@key}
        data-lu-sb-dest="1"
        data-lu-au-kids={@item.kids_id}
        data-lu-au-menu={@item.menu_id}
        data-lu-hotkey={@item[:hotkey]}
        aria-expanded={to_string(@open)}
        aria-controls={@item.kids_id}
        aria-current={@item[:active] && "page"}
        class={mi_item_class(@on, @item[:class])}
      >
        <.mi_tab_parts :if={@on} />
        <.mi_inner item={@item} on={@on} caret />
      </a>
      <button
        :if={!@dest}
        data-part="sidebar-item-link"
        type="button"
        data-lu-au-item
        data-lu-au-nav
        data-lu-sb-parent={@key}
        data-lu-au-kids={@item.kids_id}
        data-lu-au-menu={@item.menu_id}
        aria-expanded={to_string(@open)}
        aria-controls={@item.kids_id}
        class={mi_item_class(@on, @item[:class])}
      >
        <.mi_tab_parts :if={@on} />
        <.mi_inner item={@item} on={@on} caret />
      </button>
      <div
        id={@item.kids_id}
        data-lu-au-body
        data-closed={!@open && ""}
        class="grid grid-rows-[1fr] transition-[grid-template-rows,visibility] duration-300 in-data-[collapsed]:not-in-data-[expanded]:invisible in-data-[collapsed]:not-in-data-[expanded]:grid-rows-[0fr] data-[closed]:invisible data-[closed]:grid-rows-[0fr]"
      >
        <div class="min-h-0 overflow-hidden">
          <div
            data-part="sidebar-item-children"
            class="mb-2 ms-2 flex flex-col rounded-2xl border border-on-shell/13 bg-on-shell/10 py-1 dark:border-line dark:bg-page"
          >
            <a
              :for={k <- @item.children}
              data-part="sidebar-item-child-link"
              {anchor(dest(k))}
              data-lu-au-nav
              data-lu-au-of={@key}
              data-lu-match={k[:match_path]}
              data-lu-hotkey={k[:hotkey]}
              aria-current={k[:active] && "page"}
              class={mi_child_class(k[:active] == true)}
            >
              <.icon :if={k[:icon]} name={sb_icon(k[:icon])} />
              <span class="ms-3 block min-w-0 truncate">{k[:label]}</span>
              <span
                :if={k[:count] != nil}
                data-part="sidebar-item-count"
                class="ms-3.5 flex h-[1.2rem] min-w-[1.15rem] items-center justify-center rounded-lg border border-on-shell/15 bg-on-shell/12 px-2 text-xs font-medium text-on-shell/80"
              >{k[:count]}</span>
            </a>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp mi_item(assigns) do
    assigns =
      assign(assigns,
        dest: dest(assigns.item),
        on: assigns.item[:active] == true
      )

    ~H"""
    <a
      data-part="sidebar-item-link"
      {anchor(@dest)}
      data-lu-au-item
      data-lu-au-nav
      data-rail-item={@item.pv_id && ""}
      data-lu-match={@item[:match_path]}
      data-lu-hotkey={@item[:hotkey]}
      aria-describedby={@item.pv_id}
      aria-current={@on && "page"}
      class={mi_item_class(@on, @item[:class])}
      {style_attr(@item[:style])}
    >
      <.mi_tab_parts :if={@on} />
      <.mi_inner item={@item} on={@on} caret={@item[:caret] not in [nil, false]} />
    </a>
    """
  end

  defp mi_item_class(on, extra, more \\ nil) do
    cx([
      "group/it",
      @mi_item,
      @mi_top,
      if(on, do: [@mi_tab_vars, @mi_tab, @mi_top_on], else: @mi_top_off),
      more,
      extra
    ])
  end

  defp mi_child_class(on),
    do: cx([@mi_sub_item, if(on, do: @mi_sub_on, else: @mi_sub_off)])

  # The faint copy of the tab (one step lower) and, in the dark theme, the line round both.
  defp mi_tab_parts(assigns) do
    ~H"""
    <span aria-hidden="true" data-part="sidebar-midone-layer" class={mi_layer()}></span>
    <.mi_line />
    """
  end

  defp mi_layer, do: @mi_layer

  # The outline of the tab in the dark theme (Midone's `tabLine`, which measures the tab and draws the path with
  # script): one `<svg>` for what stretches (the three lines and the round left end, as wide as the tab less the
  # curves) and one for the right end, which stays on the right edge. The numbers are those of a 44px tab with
  # `--tab-radius` 28px (`2em` of the 14px text) and a layer 8px lower.
  defp mi_line(assigns) do
    ~H"""
    <svg
      aria-hidden="true"
      data-part="sidebar-midone-line"
      class="pointer-events-none absolute top-0 left-0 hidden h-0 w-[calc(100%-29px)] overflow-visible fill-none stroke-[color-mix(in_oklab,var(--lu-ink)_12%,var(--lu-bg-page))] dark:block"
    >
      <path d="M22 .5 A21.5 21.5 0 0 0 11.33 40.67 A21.5 21.5 0 0 0 30 51.5 M11.33 40.67 A21.5 21.5 0 0 0 22 43.5" />
      <line x1="22" y1=".5" x2="100%" y2=".5" />
      <line x1="22" y1="43.5" x2="100%" y2="43.5" />
      <line x1="30" y1="51.5" x2="100%" y2="51.5" />
    </svg>
    <svg
      aria-hidden="true"
      data-part="sidebar-midone-line-end"
      class="pointer-events-none absolute top-0 right-0 hidden h-0 w-0 overflow-visible fill-none stroke-[color-mix(in_oklab,var(--lu-ink)_12%,var(--lu-bg-page))] dark:block"
    >
      <path d="M-.5 -28 A28.5 28.5 0 0 1 -29 .5 M-29 51.5 A28.5 28.5 0 0 1 -.5 80 M-29 43.5 A28.5 28.5 0 0 1 -.5 72 L-.5 80" />
    </svg>
    """
  end

  attr :item, :map, required: true
  attr :on, :boolean, default: false
  attr :caret, :boolean, default: false

  defp mi_inner(assigns) do
    ~H"""
    <.icon
      :if={@item[:icon]}
      name={sb_icon(@item[:icon])}
      class={["opacity-80", @on && "opacity-100"]}
    />
    <span data-part="sidebar-midone-label" data-lu-au-label class={mi_label()}>{@item[:label]}</span>
    <span
      :if={@item[:count] != nil}
      data-part="sidebar-item-count"
      class={[mi_pill(), if(@on, do: mi_pill_on(), else: mi_pill_off())]}
    >{@item[:count]}</span>
    <.icon
      :if={@caret}
      name={caret_icon(@item[:caret])}
      size="sm"
      data-caret
      class="me-4 ms-auto size-4 flex-none opacity-80 transition-transform duration-300 group-aria-[expanded=true]/it:rotate-180 in-data-[collapsed]:not-in-data-[expanded]:hidden"
    />
    <span
      :if={@item[:alert] || @item[:badge]}
      data-part="sidebar-midone-alert"
      role={is_binary(@item[:badge]) && "img"}
      aria-label={is_binary(@item[:badge]) && @item[:badge]}
      class="ms-auto me-4 size-[7px] flex-none rounded-full bg-neg in-data-[collapsed]:not-in-data-[expanded]:absolute in-data-[collapsed]:not-in-data-[expanded]:top-2 in-data-[collapsed]:not-in-data-[expanded]:right-2"
    ></span>
    """
  end

  defp mi_label, do: @mi_label
  defp mi_pill, do: @mi_pill
  defp mi_pill_on, do: @mi_pill_on
  defp mi_pill_off, do: @mi_pill_off

  attr :user, :any, required: true
  attr :foot, :list, default: []
  attr :id, :string, required: true

  # The foot: the items of the `footer: true` groups, then the account (a pill).
  defp mi_user(assigns) do
    ~H"""
    <div data-part="sidebar-midone-user-wrap" class="relative shrink-0 pt-3 pe-4 pb-3 ps-2">
      <div :if={@foot != []} data-part="sidebar-midone-foot" class="mb-2 flex flex-col">
        <.mi_item :for={i <- @foot} :key={i.uid} item={i} id={@id} />
      </div>
      <div
        :if={@user}
        data-part="user"
        role={@user[:menu] && "button"}
        tabindex={@user[:menu] && "0"}
        phx-click={@user[:menu] && JS.toggle_attribute({"hidden", "hidden"}, to: "##{@id}-user")}
        class={[
          "flex w-full items-center gap-3 rounded-full border border-on-shell/20 bg-on-shell/10 p-1.5 text-start text-on-shell opacity-80 outline-none backdrop-blur-2xl transition-opacity hover:opacity-100 focus-visible:ring-3 focus-visible:ring-on-shell/30 dark:border-line dark:bg-page dark:opacity-100 dark:backdrop-blur-none in-data-[collapsed]:not-in-data-[expanded]:mx-auto in-data-[collapsed]:not-in-data-[expanded]:w-fit in-data-[collapsed]:not-in-data-[expanded]:p-1",
          @user[:menu] && "cursor-pointer"
        ]}
      >
        <span class="flex-none"><.sb_avatar user={@user} size={32} /></span>
        <span
          data-part="sidebar-midone-user-text"
          class="min-w-0 flex-1 in-data-[collapsed]:not-in-data-[expanded]:sr-only"
        >
          <span
            data-part="sidebar-midone-user-name"
            class="block truncate text-[0.8125rem] leading-tight font-medium"
          >{@user[:name]}</span>
          <span
            :if={@user[:role] || @user[:email]}
            data-part="sidebar-midone-user-sub"
            class="block truncate text-xs leading-tight text-on-shell/60"
          >{@user[:role] || @user[:email]}</span>
        </span>
        <.icon
          name="updown"
          size="md"
          class="me-2 flex-none opacity-70 in-data-[collapsed]:not-in-data-[expanded]:hidden"
        />
      </div>
      <div
        :if={@user && @user[:menu]}
        data-part="sidebar-user-menu-popover"
        id={"#{@id}-user"}
        class={cx([Dropdown.pop_classes(), "absolute bottom-0 left-full z-50 ml-2"])}
        role="menu"
        hidden
        phx-click-away={JS.set_attribute({"hidden", ""}, to: "##{@id}-user")}
      >
        <div data-part="sidebar-user-menu-head" class={[person_classes(), "px-2.5 py-2"]}>
          <.sb_avatar user={@user} size={32} />
          <span data-part="sidebar-user-menu-head-text" class={person_text_classes()}>
            <b data-part="sidebar-user-menu-head-name" class={person_name_classes()}>{@user[:name]}</b>
            <span
              :if={@user[:role] || @user[:email]}
              data-part="sidebar-user-menu-head-sub"
              class={person_sub_classes()}
            >{@user[:role] || @user[:email]}</span>
          </span>
        </div>
        <div data-part="sidebar-user-menu-separator" class={Dropdown.separator_classes()}></div>
        <.sb_menu items={@user[:menu]} />
      </div>
    </div>
    """
  end

  @doc """
  The inline script that applies the saved choice of `format="aurora"` before the first paint, in both
  directions (the same `localStorage["ledger-rail"]` the `LedgerUI.Sidebar` hook writes): `"1"` puts
  `data-collapsed` on `<html>` (the menu is drawn at 64px from the first frame, no flash of 248px
  that shrinks) and `"0"` puts `data-expanded` (the collapsed look of the menu yields to it, so a menu
  rendered with `collapsed={true}` does not flash 64px and grow). With nothing saved it does nothing:
  `collapsed` is the start. The hook removes `data-expanded` when it mounts and takes over. Put it in the `<head>`, next to
  `theme_script/1`:

      <head>
        <.theme_script />
        <.sidebar_script />
      </head>

  It is plain and synchronous on purpose (it must block rendering). With a strict CSP pass the request
  nonce: `<.sidebar_script nonce={assigns[:csp_nonce]} />`. Do not use it when the menu has
  `persist={false}`.
  """
  attr :nonce, :string,
    default: nil,
    doc: "The CSP nonce put on the `<script>` (`script-src 'nonce-...'`). Omitted when `nil`."

  attr :rest, :global, doc: "Extra attributes for the `<script>` tag."

  def sidebar_script(assigns) do
    ~H"""
    <script nonce={@nonce} {@rest}>
      <%= Phoenix.HTML.raw(sidebar_script_body()) %>
    </script>
    """
  end

  @doc false
  def sidebar_script_body do
    ~S|(function(){try{var v=localStorage.getItem("ledger-rail"),r=document.documentElement;if(v==="1")r.setAttribute("data-collapsed","");else if(v==="0")r.setAttribute("data-expanded","")}catch(e){}})();|
  end

  ## Pieces

  attr :card, :map, required: true
  attr :toggle, :any, default: nil, doc: "The label of the collapse button, when there is one."

  # The brand card: the gradient, the logo on white, the name, the tag and the line of a figure. Collapsed, only the
  # logo, on the gradient, in a 40px tile; the button goes under it.
  defp sb_brand_card(assigns) do
    ~H"""
    <div
      data-part="sidebar-brand-card"
      class="relative flex-none max-md:mr-12 max-md:block! in-data-[collapsed]:not-in-data-[expanded]:flex in-data-[collapsed]:not-in-data-[expanded]:flex-col in-data-[collapsed]:not-in-data-[expanded]:items-center in-data-[collapsed]:not-in-data-[expanded]:gap-1"
    >
      <div class="flex flex-col gap-3.5 rounded-[14px] bg-fill-brand p-3.5 text-on-fill-brand ring-fill-brand in-data-[collapsed]:not-in-data-[expanded]:size-10 in-data-[collapsed]:not-in-data-[expanded]:rounded-[12px] in-data-[collapsed]:not-in-data-[expanded]:p-0">
        <div class={[
          "flex min-w-0 items-center gap-2.5",
          @toggle && "pr-8 in-data-[collapsed]:not-in-data-[expanded]:pr-0"
        ]}>
          <span
            data-part="sidebar-brand-card-logo"
            class="relative grid size-9 flex-none place-items-center overflow-hidden rounded-[10px] bg-white text-sm font-semibold text-[#17181a] in-data-[collapsed]:not-in-data-[expanded]:size-10 in-data-[collapsed]:not-in-data-[expanded]:rounded-[12px] in-data-[collapsed]:not-in-data-[expanded]:bg-transparent in-data-[collapsed]:not-in-data-[expanded]:text-on-fill-brand [&_svg]:size-[18px]"
          >
            <img
              :if={@card[:src]}
              src={@card[:src]}
              alt=""
              class="absolute inset-0 size-full object-cover"
            />
            <.icon :if={!@card[:src] && @card[:icon]} name={sb_icon(@card[:icon])} />
            <%= if !@card[:src] and !@card[:icon] do %>
              {@card[:logo] || first_letter(@card[:name])}
            <% end %>
          </span>
          <span class="flex min-w-0 flex-1 flex-col in-data-[collapsed]:not-in-data-[expanded]:sr-only">
            <b data-part="sidebar-brand-name" class="truncate text-base leading-5 font-semibold">
              {@card[:name]}
            </b>
            <span
              :if={@card[:tag] && @toggle}
              data-part="sidebar-brand-card-tag"
              class="truncate text-xs leading-4 opacity-80"
            >{@card[:tag]}</span>
          </span>
          <span
            :if={@card[:tag] && !@toggle}
            data-part="sidebar-brand-card-tag"
            class="flex-none rounded-[7px] bg-white/14 px-2 py-0.5 text-xs font-medium inset-ring inset-ring-white/22 in-data-[collapsed]:not-in-data-[expanded]:hidden"
          >{@card[:tag]}</span>
        </div>
        <div
          :if={@card[:label] || @card[:value]}
          data-part="sidebar-brand-card-line"
          class="flex items-center justify-between gap-2 rounded-[10px] bg-black/30 px-3 py-2.5 text-[13px] leading-5 whitespace-nowrap inset-ring inset-ring-white/12 in-data-[collapsed]:not-in-data-[expanded]:hidden"
        >
          <span class="min-w-0 truncate">{@card[:label]}</span>
          <b class="font-semibold tabular-nums">{@card[:value]}</b>
        </div>
        <div :if={@card[:inner_block]} class="in-data-[collapsed]:not-in-data-[expanded]:hidden">
          {LedgerUI.Helpers.render_slot_full([@card])}
        </div>
      </div>
      <button
        :if={@toggle}
        type="button"
        data-part="sidebar-brand-card-toggle"
        data-lu-sb-toggle
        aria-label={@toggle}
        aria-keyshortcuts="Control+B Meta+B"
        class="absolute top-4 right-2 grid size-8 cursor-pointer place-items-center rounded-md text-on-fill-brand outline-none transition-colors duration-150 hover:bg-white/14 focus-visible:ring-2 focus-visible:ring-white/70 max-md:hidden in-data-[collapsed]:not-in-data-[expanded]:static in-data-[collapsed]:not-in-data-[expanded]:size-10 in-data-[collapsed]:not-in-data-[expanded]:text-ink-2 in-data-[collapsed]:not-in-data-[expanded]:hover:bg-hover in-data-[collapsed]:not-in-data-[expanded]:focus-visible:ring-ink [&_svg]:size-[18px]"
      >
        <.icon name="sidebar" />
      </button>
    </div>
    """
  end

  @badge_tones %{
    "pos" => "bg-pos-soft text-pos",
    "neg" => "bg-neg-soft text-neg",
    "warn" => "bg-warn-soft text-warn",
    "neutral" => "bg-panel text-ink-2 inset-ring inset-ring-line-strong"
  }
  @badge_dots %{
    "pos" => "in-data-[collapsed]:not-in-data-[expanded]:bg-pos",
    "neg" => "in-data-[collapsed]:not-in-data-[expanded]:bg-neg",
    "warn" => "in-data-[collapsed]:not-in-data-[expanded]:bg-warn",
    "neutral" => "in-data-[collapsed]:not-in-data-[expanded]:bg-muted"
  }

  attr :item, :map, required: true

  # `badge_tone`: the text of the badge (or the count) as a tag; a dot at the corner of the collapsed item
  defp sb_tone_badge(assigns) do
    tone = to_string(assigns.item[:badge_tone])
    tone = if is_map_key(@badge_tones, tone), do: tone, else: "neutral"
    text = tone_text(assigns.item)

    assigns =
      assign(assigns, tone: tone, text: text, look: [@badge_tones[tone], @badge_dots[tone]])

    ~H"""
    <span
      :if={@text}
      data-part="sidebar-item-tag"
      data-tone={@tone}
      class={[
        "ml-auto inline-flex h-6 min-w-6 flex-none items-center justify-center rounded-[7px] px-1.5 text-xs leading-none font-semibold tabular-nums",
        "in-data-[collapsed]:not-in-data-[expanded]:absolute in-data-[collapsed]:not-in-data-[expanded]:top-1.5 in-data-[collapsed]:not-in-data-[expanded]:right-1.5 in-data-[collapsed]:not-in-data-[expanded]:size-[7px] in-data-[collapsed]:not-in-data-[expanded]:min-w-0 in-data-[collapsed]:not-in-data-[expanded]:overflow-hidden in-data-[collapsed]:not-in-data-[expanded]:rounded-full in-data-[collapsed]:not-in-data-[expanded]:p-0 in-data-[collapsed]:not-in-data-[expanded]:indent-[99px] in-data-[collapsed]:not-in-data-[expanded]:text-[0px] in-data-[collapsed]:not-in-data-[expanded]:inset-ring-0",
        @look
      ]}
    >{@text}</span>
    """
  end

  defp tone_text(%{badge: b}) when is_binary(b) or is_number(b), do: b
  defp tone_text(item), do: item[:count]

  # the count is the tag itself
  defp tone_count?(%{badge_tone: t} = item) when t not in [nil, false],
    do: not (is_binary(item[:badge]) or is_number(item[:badge]))

  defp tone_count?(_), do: false

  attr :brand, :map, required: true
  attr :brand_mark, :list, default: []
  attr :switch, :boolean, default: true

  defp sb_brand(assigns) do
    changed0 = assigns.__changed__
    brand = assigns.brand
    switch = Map.get(brand, :switch, true)
    click = is_map(switch) && switch[:click]

    assigns =
      assigns
      |> assign(:show_switch, assigns.switch and switch != false)
      |> assign(:click, click)
      |> assign(:switch_label, is_map(switch) && switch[:label])

    assigns =
      settle(assigns, changed0,
        show_switch: [:switch, :brand],
        click: [:brand],
        switch_label: [:brand]
      )

    ~H"""
    <div
      :if={@brand != %{} or @brand_mark != []}
      class={ws_classes()}
      data-part="brand"
      role={@click && "button"}
      phx-click={@click}
      aria-label={@switch_label}
    >
      <%= if @brand_mark != [] do %>
        {render_slot(@brand_mark)}
      <% else %>
        <span data-part="sidebar-brand-logo" class={ws_logo_classes()}>
          <img
            :if={@brand[:src]}
            data-part="sidebar-brand-img"
            src={@brand[:src]}
            alt=""
            class="absolute inset-0 size-full rounded-[inherit] object-cover"
          />
          <.chart_mark :if={!@brand[:src] and @brand[:mark]} />
          <%= if !@brand[:src] and !@brand[:mark] do %>
            {@brand[:logo] || first_letter(@brand[:name])}
          <% end %>
        </span>
        <span data-part="sidebar-brand-text" class={ws_text_classes()}>
          <b data-part="sidebar-brand-name" class={ws_name_classes()}>{@brand[:name]}</b>
          <span :if={@brand[:sub]} data-part="sidebar-brand-sub" class={ws_sub_classes()}>{@brand[
            :sub
          ]}</span>
        </span>
      <% end %>
      <.icon
        :if={@show_switch and @brand != %{} and @brand_mark == [] and Map.has_key?(@brand, :switch)}
        name="updown"
        size="md"
        class={["text-ink", side_hidden()]}
      />
    </div>
    """
  end

  defp chart_mark(assigns) do
    ~H"""
    <svg
      data-part="sidebar-chart-mark"
      aria-hidden="true"
      height="18"
      class="fill-none stroke-current stroke-2 [stroke-linecap:round] [stroke-linejoin:round]"
      viewBox="0 0 24 24"
      width="18"
    >
      <path d="M4 19V5"></path>
      <path d="M4 19h16"></path>
      <path d="m8 14 3.5-4 3 2.5L19 7"></path>
    </svg>
    """
  end

  attr :brand, :map, required: true
  attr :id, :string, required: true

  defp sb_team(assigns) do
    changed0 = assigns.__changed__
    menu = assigns.brand[:menu]
    assigns = assign(assigns, :menu, menu)
    assigns = settle(assigns, changed0, menu: [:brand])

    ~H"""
    <div data-part="sidebar-team-wrap" class="relative">
      <button
        type="button"
        class={[ws_classes(mb: "mb-1.5"), "w-full text-left"]}
        data-part="team"
        aria-haspopup={@menu && "menu"}
        phx-click={@menu && JS.toggle_attribute({"hidden", "hidden"}, to: "##{@id}-team")}
      >
        <span data-part="sidebar-team-logo" class={ws_logo_classes()}>
          <img
            :if={@brand[:src]}
            data-part="sidebar-team-img"
            src={@brand[:src]}
            alt=""
            class="absolute inset-0 size-full rounded-[inherit] object-cover"
          />
          <%= if !@brand[:src] do %>
            {@brand[:logo] || first_letter(@brand[:name])}
          <% end %>
        </span>
        <span data-part="sidebar-team-text" class={ws_text_classes()}>
          <b data-part="sidebar-team-name" class={ws_name_classes()}>{@brand[:name]}</b>
          <span :if={@brand[:plan]} data-part="sidebar-team-plan" class={ws_sub_classes()}>{@brand[
            :plan
          ]}</span>
        </span>
        <.icon name="updown" size="md" class={["text-ink", side_hidden()]} />
      </button>
      <div
        :if={@menu}
        data-part="sidebar-team-popover"
        id={"#{@id}-team"}
        class={cx([Dropdown.pop_classes(), "absolute left-full top-0 z-50 ml-2"])}
        role="menu"
        hidden
        phx-click-away={JS.set_attribute({"hidden", ""}, to: "##{@id}-team")}
      >
        <.sb_menu items={@menu} />
      </div>
    </div>
    """
  end

  attr :user, :map, required: true
  attr :id, :string, required: true

  defp sb_user_menu(assigns) do
    ~H"""
    <div data-part="sidebar-user-menu-wrap" class="relative">
      <div
        data-part="sidebar-user-menu-trigger"
        class={[user_classes(), "cursor-pointer"]}
        role={@user[:menu] && "button"}
        tabindex={@user[:menu] && "0"}
        phx-click={@user[:menu] && JS.toggle_attribute({"hidden", "hidden"}, to: "##{@id}-user")}
      >
        <.sb_avatar user={@user} size={36} />
        <span data-part="sidebar-user-menu-person" class={[person_classes(), "min-w-0 flex-1"]}>
          <span data-part="sidebar-user-menu-text" class={person_text_classes()}>
            <b data-part="sidebar-user-menu-name" class={person_name_classes()}>{@user[:name]}</b>
            <span
              :if={@user[:role] || @user[:email]}
              data-part="sidebar-user-menu-sub"
              class={person_sub_classes()}
            >{@user[:role] ||
              @user[:email]}</span>
          </span>
        </span>
        <.icon name="updown" size="md" class={["text-ink", side_hidden()]} />
      </div>
      <div
        :if={@user[:menu]}
        data-part="sidebar-user-menu-popover"
        id={"#{@id}-user"}
        class={cx([Dropdown.pop_classes(), "absolute bottom-0 left-full z-50 ml-2"])}
        role="menu"
        hidden
        phx-click-away={JS.set_attribute({"hidden", ""}, to: "##{@id}-user")}
      >
        <div data-part="sidebar-user-menu-head" class={[person_classes(), "px-2.5 py-2"]}>
          <.sb_avatar user={@user} size={32} />
          <span data-part="sidebar-user-menu-head-text" class={person_text_classes()}><b
            data-part="sidebar-user-menu-head-name"
            class={person_name_classes()}
          >{@user[:name]}</b><span
            :if={@user[:role] || @user[:email]}
            data-part="sidebar-user-menu-head-sub"
            class={person_sub_classes()}
          >{@user[:role] ||
            @user[:email]}</span></span>
        </div>
        <div data-part="sidebar-user-menu-separator" class={Dropdown.separator_classes()}></div>
        <.sb_menu items={@user[:menu]} />
      </div>
    </div>
    """
  end

  attr :items, :list, required: true

  defp sb_menu(assigns) do
    ~H"""
    <%= for m <- @items do %>
      <div
        :if={m == :separator}
        data-part="sidebar-menu-separator"
        class={Dropdown.separator_classes()}
      >
      </div>
      <div
        :if={is_map(m) and m[:heading]}
        data-part="sidebar-menu-heading"
        class={Dropdown.label_classes()}
      >
        {m[:label]}
      </div>
      <%= if is_map(m) and !m[:heading] do %>
        <a
          :if={dest(m)}
          data-part="sidebar-menu-link"
          {anchor(dest(m), method: m[:method])}
          role="menuitem"
          class={Dropdown.item_classes(tone: m[:danger] && "danger")}
        >
          <.icon :if={m[:icon]} name={sb_icon(m[:icon])} />{m[:label]}<span
            :if={m[:hint]}
            data-part="sidebar-menu-item-end"
            class={Dropdown.item_end_classes()}
          >{m[:hint]}</span>
        </a>
        <button
          :if={!dest(m)}
          data-part="sidebar-menu-button"
          type="button"
          role="menuitem"
          phx-click={m[:click]}
          class={Dropdown.item_classes(tone: m[:danger] && "danger")}
        >
          <.icon :if={m[:icon]} name={sb_icon(m[:icon])} />{m[:label]}<span
            :if={m[:hint]}
            data-part="sidebar-menu-item-end"
            class={Dropdown.item_end_classes()}
          >{m[:hint]}</span>
        </button>
      <% end %>
    <% end %>
    """
  end

  attr :entries, :list, required: true
  attr :format, :string, required: true
  attr :id, :string, required: true
  attr :nav_class, :any, default: nil
  attr :flat, :boolean, default: false
  attr :active_link, :boolean, default: false
  attr :group_style, :string, default: "plain"

  # With `active_link` the items sit in one column that is the `LedgerUI.ActiveLink` hook (#105); the
  # column holds the same entries that are drawn without it.
  defp sb_entries(%{active_link: true} = assigns) do
    ~H"""
    <div
      id={"#{@id}-active-link"}
      data-part="sidebar-active-link"
      class={["flex flex-col", if(@group_style == "card", do: "gap-2.5", else: "gap-0.5")]}
      {LedgerUI.Components.Shell.active_link_attrs(true, :nav)}
    >
      <.sb_entries
        entries={@entries}
        format={@format}
        id={@id}
        nav_class={@nav_class}
        flat={@flat}
        active_link={false}
        group_style={@group_style}
      />
    </div>
    """
  end

  # Items and groups in order; consecutive ungrouped items share one column.
  defp sb_entries(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :runs, runs(assigns.entries, assigns.flat))
    assigns = settle(assigns, changed0, runs: [:entries, :flat])

    ~H"""
    <%= for run <- @runs do %>
      <div
        :if={match?({:items, _}, run)}
        data-part="sidebar-entries-run"
        class={cx(["flex flex-col gap-0.5", @nav_class])}
      >
        <.sb_item :for={i <- elem(run, 1)} item={i} format={@format} id={@id} />
      </div>
      <div
        :if={match?({:sep, _}, run)}
        data-part="sidebar-entries-separator"
        class={if @format == "card", do: "-mx-3 my-2 h-px bg-line", else: nav_sep_classes()}
      >
      </div>
      <.sb_item :if={match?({:loose, _}, run)} item={elem(run, 1)} format={@format} id={@id} />
      <.sb_group
        :if={match?({:group, _}, run)}
        group={elem(run, 1)}
        format={@format}
        id={@id}
        group_style={@group_style}
      />
    <% end %>
    """
  end

  attr :group, :map, required: true
  attr :format, :string, required: true
  attr :id, :string, required: true
  attr :group_style, :string, default: "plain"

  defp sb_group(%{group: %{footer: true}} = assigns), do: ~H""

  defp sb_group(%{group_style: "card"} = assigns) do
    ~H"""
    <section data-part="sidebar-group-card" class={sb_group_card()}>
      <.sb_group group={@group} format={@format} id={@id} />
    </section>
    """
  end

  defp sb_group(%{format: "card"} = assigns) do
    g = assigns.group
    collapsible = collapsible?(g, "card")

    assigns =
      assign(assigns,
        collapsible: collapsible,
        open: !collapsible or group_open?(g),
        key: g.group,
        actions: g[:actions] || []
      )

    ~H"""
    <div
      data-part="sidebar-section-label"
      class="mt-2 flex h-7 items-center gap-1.5 px-2 text-[11px] font-medium tracking-[.06em] text-muted/80 uppercase"
    >
      <div
        data-part="sidebar-group-heading"
        class={[
          "group/exp flex min-w-0 flex-1 items-center gap-1.5",
          @collapsible && "cursor-pointer"
        ]}
        data-lu-sb-group={@collapsible && @key}
        aria-expanded={@collapsible && to_string(@open)}
        aria-controls={@collapsible && gid(@id, @key)}
      >
        <.icon
          :if={@collapsible}
          name="chevron-down"
          class="size-3 flex-none transition-transform duration-150 group-aria-[expanded=false]/exp:-rotate-90"
        />
        <span class="truncate">{@group.group}</span>
      </div>
      <span
        :if={@actions != []}
        data-part="sidebar-section-actions"
        class="ml-auto flex flex-none items-center gap-1 text-subtle"
      >
        <.sb_card_action :for={a <- @actions} action={a} />
      </span>
    </div>
    <div id={gid(@id, @key)} hidden={!@open}>
      <div data-part="sidebar-group-items" class="flex flex-col gap-0.5">
        <.sb_item :for={i <- @group.items} item={i} format={@format} id={@id} />
      </div>
    </div>
    """
  end

  defp sb_group(assigns) do
    g = assigns.group
    collapsible = collapsible?(g, assigns.format)

    assigns =
      assign(assigns,
        collapsible: collapsible,
        open: !collapsible or group_open?(g),
        key: g.group,
        clickable: collapsible or assigns.format == "tree"
      )

    # The heading is a `:for` over one map that holds only what it draws: the LiveView compares
    # the entries and does not send it again when a render changes only the items of the group
    # (a new current page).
    assigns =
      assign(assigns, :heads, [
        %{
          label: g.group,
          collapsible: assigns.collapsible,
          open: assigns.open,
          key: assigns.key,
          clickable: assigns.clickable,
          format: assigns.format,
          id: assigns.id
        }
      ])

    ~H"""
    <div
      :for={h <- @heads}
      phx-no-format
      data-part="sidebar-group-heading"
      class={["group/exp", nav_h_classes(!h.clickable), h.clickable && "cursor-pointer"]}
      data-lu-sb-group={h.collapsible && h.key}
      aria-expanded={h.collapsible && to_string(h.open)}
      aria-controls={h.collapsible && gid(h.id, h.key)}
    >
      <.icon
        :if={h.collapsible && h.format == "tree"}
        name="chevron-down"
        size="sm"
        class="transition-transform duration-150 group-aria-[expanded=false]/exp:-rotate-90"
      />
      {h.label}
      <.icon
        :if={h.collapsible && h.format != "tree"}
        name="chevron-down"
        size="sm"
        class="ml-auto transition-transform duration-150 group-aria-[expanded=false]/exp:-rotate-90"
      />
    </div>
    <div id={gid(@id, @key)} hidden={!@open}>
      <div data-part="sidebar-group-items" class="flex flex-col gap-0.5">
        <.sb_item :for={i <- @group.items} item={i} format={@format} id={@id} />
      </div>
    </div>
    """
  end

  attr :action, :map, required: true

  # An action of a section label (`···`, `+`): `%{icon:, label:}` and a `click` (`%JS{}` or an event name) or a destination.
  defp sb_card_action(assigns) do
    assigns = assign(assigns, :dest, dest(assigns.action))

    ~H"""
    <a
      :if={@dest}
      data-part="sidebar-section-action"
      {anchor(@dest)}
      aria-label={@action[:label]}
      title={@action[:label]}
      class={card_action_class()}
    >
      <.icon name={sb_icon(@action[:icon] || "plus")} size="sm" />
    </a>
    <button
      :if={!@dest}
      type="button"
      data-part="sidebar-section-action"
      aria-label={@action[:label]}
      title={@action[:label]}
      phx-click={@action[:click]}
      class={card_action_class()}
    >
      <.icon name={sb_icon(@action[:icon] || "plus")} size="sm" />
    </button>
    """
  end

  defp card_action_class,
    do:
      "relative before:absolute before:-inset-0.5 before:content-[''] inline-grid size-5 cursor-pointer place-items-center rounded-xs border-0 bg-transparent p-0 text-subtle outline-none transition-colors duration-150 hover:bg-hover hover:text-ink focus-visible:shadow-focus-control"

  attr :items, :list, required: true
  attr :id, :string, required: true

  # Rail panel: items and nested collapsible groups.
  defp sb_group_items(assigns) do
    ~H"""
    <%= for it <- @items do %>
      <.sb_item :if={it[:group] == nil} item={it} format="rail" id={@id} />
      <.sb_group :if={it[:group] != nil} group={it} format="rail" id={@id} />
    <% end %>
    """
  end

  attr :item, :map, required: true
  attr :format, :string, required: true
  attr :id, :string, required: true

  defp sb_item(%{item: %{disabled: d}} = assigns) when d not in [nil, false] do
    changed0 = assigns.__changed__
    title = assigns.item[:title] || (is_binary(d) && d) || nil
    assigns = assign(assigns, :title, title)
    assigns = settle(assigns, changed0, title: [:item])

    ~H"""
    <span
      data-part="sidebar-item-disabled"
      data-lu-sb-item
      class={nav_item_classes(disabled: true, card: @format == "card")}
      aria-disabled="true"
      title={@title}
    >
      <.sb_item_inner item={@item} format={@format} />
    </span>
    """
  end

  defp sb_item(assigns) do
    changed0 = assigns.__changed__
    item = assigns.item
    kids = item[:children] || []
    tree? = assigns.format in ["tree", "card"]
    parent? = kids != []
    key = item[:label] || item[:icon]
    collapsible = parent? and tree? and item[:collapsible] != false
    open = item_open?(item)

    assigns =
      assign(assigns,
        kids: kids,
        parent?: parent?,
        tree?: tree?,
        collapsible: collapsible,
        open: open,
        key: key,
        dest: dest(item),
        actions: if(assigns.format == "card", do: item[:actions] || [], else: [])
      )

    assigns =
      assign(assigns, :caret?, (parent? and tree?) or item[:caret] not in [nil, false])

    assigns =
      settle(assigns, changed0,
        kids: [:item],
        actions: [:item, :format],
        caret?: [:item, :kids, :format],
        parent?: [:kids],
        tree?: [:format],
        collapsible: [:item, :parent?, :tree?],
        open: [:item],
        key: [:item],
        dest: [:item]
      )

    ~H"""
    <div :if={@actions != []} data-part="sidebar-item-row" class="relative">
      <.sb_item_link
        item={@item}
        format={@format}
        id={@id}
        dest={@dest}
        collapsible={@collapsible}
        open={@open}
        key={@key}
        kids={@kids}
        caret?={@caret?}
        class={if @caret?, do: "pr-14", else: "pr-8"}
      />
      <span
        data-part="sidebar-item-actions"
        class={[
          "absolute inset-y-0 flex items-center gap-1.5 text-subtle",
          if(@caret?, do: "right-7", else: "right-2")
        ]}
      >
        <.sb_card_action :for={a <- @actions} action={a} />
      </span>
    </div>
    <.sb_item_link
      :if={@actions == []}
      item={@item}
      format={@format}
      id={@id}
      dest={@dest}
      collapsible={@collapsible}
      open={@open}
      key={@key}
      kids={@kids}
      caret?={@caret?}
    />
    <%= if @parent? do %>
      <%= if @tree? do %>
        <a
          :for={{k, n} <- Enum.with_index(@kids)}
          data-part="sidebar-item-child-link"
          {anchor(dest(k))}
          class={nav_item_classes(sub: true, on: k[:active], card: @format == "card")}
          aria-current={k[:active] && "page"}
          data-lu-match={k[:match_path]}
          data-lu-hotkey={k[:hotkey]}
          id={@collapsible && "#{kids_id(@id, @key)}-#{n}"}
          hidden={@collapsible && !@open}
          data-lu-sb-child={@collapsible && @key}
        >
          {k[:label]}<span
            :if={@format == "card" and k[:meta]}
            data-part="sidebar-item-meta"
            class="ml-auto text-[11.5px] text-muted/70 underline decoration-dotted underline-offset-[3px]"
          >{k[:meta]}</span>
        </a>
      <% else %>
        <div
          data-part="sidebar-item-children"
          class="ml-5 flex flex-col gap-0.5 border-l border-line pl-2"
        >
          <a
            :for={k <- @kids}
            data-part="sidebar-item-dotted-link"
            {anchor(dest(k))}
            class={nav_item_classes(sub: true, tight: true, on: k[:active])}
            aria-current={k[:active] && "page"}
            data-lu-match={k[:match_path]}
            data-lu-hotkey={k[:hotkey]}
          >
            <span
              :if={k[:color]}
              data-part="sidebar-item-dot"
              class="size-2 flex-none rounded-full"
              {style_attr(color_dot(k[:color]))}
            ></span>{k[:label]}
          </a>
        </div>
      <% end %>
    <% end %>
    """
  end

  attr :item, :map, required: true
  attr :format, :string, required: true
  attr :id, :string, required: true
  attr :dest, :any, default: nil
  attr :collapsible, :boolean, default: false
  attr :open, :boolean, default: false
  attr :key, :any, default: nil
  attr :kids, :list, default: []
  attr :caret?, :boolean, default: false
  attr :class, :any, default: nil

  # The `<a>` of an item (the actions of the item, when it has them, sit beside it, never inside). An item with a
  # `click` and no destination is a `<button type="button">`: it goes nowhere, so it is not a link.
  defp sb_item_link(assigns) do
    assigns =
      assign(assigns, :button?, is_nil(assigns.dest) and assigns.item[:click] not in [nil, false])

    ~H"""
    <.dynamic_tag
      tag_name={if @button?, do: "button", else: "a"}
      data-part="sidebar-item-link"
      {if @button?, do: [type: "button"], else: anchor(@dest)}
      data-lu-sb-item
      data-lu-match={@item[:match_path]}
      data-lu-hotkey={@item[:hotkey]}
      phx-click={@item[:click]}
      class={
        cx([
          "group/exp",
          nav_item_classes(
            on: @item[:active],
            card: @format == "card",
            account: @item[:color] != nil
          ),
          @item[:class],
          @class
        ])
      }
      aria-current={@item[:active] && "page"}
      aria-expanded={@collapsible && to_string(@open)}
      aria-controls={@collapsible && kids_ids(@id, @key, length(@kids))}
      data-lu-sb-parent={@collapsible && @key}
      data-lu-sb-dest={@collapsible && @dest && "1"}
      {style_attr(@item[:style])}
    >
      <.sb_item_inner item={@item} format={@format} />
      <.icon
        :if={@caret?}
        name={caret_icon(@item[:caret])}
        size="sm"
        data-part="nav-caret"
        class={nav_caret_classes()}
      />
    </.dynamic_tag>
    """
  end

  attr :item, :map, required: true
  attr :format, :string, required: true

  defp sb_item_inner(assigns) do
    changed0 = assigns.__changed__
    item = assigns.item
    chip? = assigns.format == "tree" and item[:color] != nil
    tone = assigns.format == "card" and item[:color] != nil
    assigns = assign(assigns, chip?: chip?, tone?: tone, tone_class: tone_bg(item[:color]))

    assigns =
      settle(assigns, changed0,
        chip?: [:item, :format],
        tone?: [:item, :format],
        tone_class: [:item]
      )

    ~H"""
    <EntitySquare.entity_square
      :if={@tone? and @tone_class != nil}
      data-part="sidebar-item-square"
      tone={to_string(@item[:color])}
      icon={@item[:icon] && sb_icon(@item[:icon])}
    />
    <span
      :if={@tone? and @tone_class == nil}
      data-part="sidebar-item-square"
      class="inline-grid size-5 flex-none place-items-center rounded-[5px] text-white [&>svg]:size-[11px]! [&>svg]:text-white!"
      style={chip_style(@item[:color])}
    ><.icon :if={@item[:icon]} name={sb_icon(@item[:icon])} /></span>
    <span
      :if={@chip? and @item[:icon]}
      data-part="sidebar-item-chip"
      class="inline-grid size-[22px] flex-none place-items-center rounded-sm text-white"
      {style_attr(chip_style(@item[:color]))}
    ><.icon name={sb_icon(@item[:icon])} /></span>
    <%= if !@chip? and !@tone? and @item[:icon] do %>
      <.icon name={sb_icon(@item[:icon])} />
    <% end %>
    {if @item[:content], do: LedgerUI.Helpers.render_slot_full(@item[:content]), else: @item[:label]}
    <.sb_tone_badge :if={@item[:badge_tone]} item={@item} />
    <span
      :if={@item[:count] != nil and @item[:count_style] != "dot" and !tone_count?(@item)}
      data-part="sidebar-item-count"
      class={if @format == "card", do: card_count_class(), else: nav_r_classes(@item[:alert])}
    >{@item[:count]}</span>
    <span
      :if={@item[:count] != nil and @item[:count_style] == "dot" and !tone_count?(@item)}
      data-part="sidebar-item-count"
      data-count-style="dot"
      class={nav_dot_classes()}
    ><span class="sr-only">{@item[:count]}</span></span>
    <span :if={@item[:kbd]} data-part="sidebar-item-kbd" class={nav_r_classes()}><.kbd>
      {@item[:kbd]}
    </.kbd></span>
    <span
      :if={@item[:badge] && !@item[:badge_tone]}
      data-part="sidebar-item-badge"
      class={nav_r_classes(true)}
      role={is_binary(@item[:badge]) && "img"}
      aria-label={is_binary(@item[:badge]) && @item[:badge]}
    ></span>
    """
  end

  defp rail_btn(assigns) do
    assigns = assign_new(assigns, :on, fn -> assigns.item[:active] end)

    ~H"""
    <a
      data-part="rail-btn-link"
      {anchor(dest(@item))}
      class={rail_btn_classes(!!@on)}
      aria-label={@item[:label]}
      aria-current={@on && "page"}
      title={@item[:label]}
      data-lu-hotkey={@item[:hotkey]}
    >
      <.icon name={sb_icon(@item[:icon] || "doc")} />
      <span :if={@item[:count] != nil} data-part="rail-btn-count" class={rail_count_classes()}>{@item[
        :count
      ]}</span>
      <span
        :if={@item[:badge]}
        data-part="rail-btn-dot"
        class="absolute right-px top-0.5 inline-grid size-2 min-w-2 place-items-center rounded-full bg-neg p-0"
      ></span>
    </a>
    """
  end

  defp rail_extra_btn(assigns) do
    ~H"""
    <a
      data-part="rail-extra-btn-link"
      {anchor(dest(@app))}
      class={rail_btn_classes(:extra)}
      aria-label={@app[:label]}
      title={@app[:label]}
      style={"background:#{chip_color(@app[:color])}"}
    >
      <.icon name={sb_icon(@app[:icon] || "spark")} />
    </a>
    """
  end

  attr :user, :map, required: true
  attr :size, :integer, default: 36

  defp sb_avatar(assigns) do
    ~H"""
    <.avatar
      src={@user[:avatar]}
      initials={user_initials(@user)}
      color={av_tone(@user)}
      background={av_background(@user)}
      size={to_string(@size)}
      status={@user[:status]}
    />
    """
  end

  attr :user, :map, required: true

  defp sb_user(assigns) do
    ~H"""
    <div class={user_classes()} data-part="user">
      <.sb_avatar user={@user} size={36} />
      <span data-part="sidebar-user-person" class={[person_classes(), "min-w-0 flex-1"]}>
        <span data-part="sidebar-user-text" class={person_text_classes()}>
          <b data-part="sidebar-user-name" class={person_name_classes()}>{@user[:name]}</b>
          <span
            :if={@user[:role] || @user[:email]}
            data-part="sidebar-user-sub"
            class={person_sub_classes()}
          >{@user[:role] ||
            @user[:email]}</span>
        </span>
      </span>
      <.icon name="updown" size="md" class={["text-ink", side_hidden()]} />
    </div>
    """
  end

  @promo "relative flex flex-col gap-2.5 overflow-hidden rounded-xl border border-line bg-panel p-3.5 " <>
           "before:pointer-events-none before:absolute before:-top-10 before:-right-10 before:size-[140px] before:rounded-full before:opacity-80 before:content-[''] " <>
           "before:bg-[radial-gradient(circle,var(--lu-accent-100),transparent_70%)] group-data-[collapsed]/side:hidden"

  attr :plan, :map, required: true

  defp sb_plan(assigns) do
    ~H"""
    <div class={promo()} data-part="plan">
      <div data-part="sidebar-plan-head" class="flex flex-nowrap items-center gap-2.5">
        <span
          data-part="sidebar-plan-icon"
          class="grid size-9 place-items-center rounded-md bg-lime-soft text-lime"
        >
          <.icon name="sparkles" size="md" />
        </span>
        <span data-part="sidebar-plan-text" class="flex flex-col gap-0">
          <b>{@plan[:name]}</b>
          <span
            :if={@plan[:text]}
            data-part="sidebar-plan-detail"
            class="text-[12px] leading-4 text-muted"
          >{@plan[:text]}</span>
        </span>
        <.badge :if={@plan[:badge]} canvas color="primary" class="ml-auto">{@plan[:badge]}</.badge>
      </div>
      <span
        :if={@plan[:description]}
        data-part="sidebar-plan-description"
        class="text-[13px] leading-[18px] text-ink-2"
      >{@plan[
        :description
      ]}</span>
      <.button
        :if={@plan[:action] && dest(@plan[:action])}
        canvas
        appearance="primary"
        {dest(@plan[:action])}
        class="w-full justify-between!"
      >
        <.plan_action action={@plan[:action]} />
      </.button>
      <.button
        :if={@plan[:action] && !dest(@plan[:action])}
        canvas
        appearance="primary"
        class="w-full justify-between!"
        phx-click={@plan[:action][:click]}
      >
        <.plan_action action={@plan[:action]} />
      </.button>
    </div>
    """
  end

  defp promo, do: @promo

  defp plan_action(assigns) do
    ~H"""
    <span data-part="plan-action-avatars" class="flex flex-wrap items-center gap-2"><span
      data-part="plan-action-icon"
      class="-ml-2 grid size-[26px] place-items-center rounded-[7px] bg-on-inverse text-inverse"
    ><.icon
          name={sb_icon(@action[:icon] || "spark")}
          size="sm"
        /></span>{@action[
      :label
    ]}</span><.icon name="arrow-right" size="sm" />
    """
  end

  attr :trial, :map, required: true

  defp sb_trial(assigns) do
    ~H"""
    <div class={promo()} data-part="trial">
      <b :if={@trial[:title]}>{@trial[:title]}</b>
      <span
        :if={@trial[:label]}
        data-part="sidebar-trial-label"
        class="text-[12px] leading-4 text-muted"
      >{@trial[:label]}</span>
      <span
        :if={@trial[:text]}
        data-part="sidebar-trial-text"
        class="text-[13px] leading-[18px] text-ink-2"
      >{@trial[:text]}</span>
      <span
        :if={@trial[:value]}
        data-part="sidebar-trial-progress"
        role="progressbar"
        aria-valuemin="0"
        aria-valuemax="100"
        aria-valuenow={@trial[:value]}
        class="block h-1.5 overflow-hidden rounded-[3px] bg-sunken"
      >
        <span
          data-part="sidebar-trial-bar"
          class="block h-full bg-accent-500"
          style={"width:#{@trial[:value]}%"}
        ></span>
      </span>
      <.button
        :if={@trial[:action]}
        canvas
        appearance="primary"
        {dest(@trial) || [href: "#"]}
        class="w-full"
      >{@trial[:action]}</.button>
    </div>
    """
  end

  attr :version, :map, required: true

  defp sb_version(assigns) do
    changed0 = assigns.__changed__
    v = assigns.version
    status = @statuses[to_string(v[:status] || "ok")] || ""
    full = if v[:build], do: "Version #{v.version} (#{v.build})", else: "Version #{v.version}"
    assigns = assign(assigns, status: status, full: full, link: dest(v))
    assigns = settle(assigns, changed0, status: [:version], full: [:version], link: [:version])

    ~H"""
    <div
      class="flex items-center gap-2 px-2.5 py-2 text-[12px] leading-4 text-muted group-data-[collapsed]/side:justify-center"
      data-part="version"
      title={@full}
      aria-label={@full}
    >
      <span
        data-part="sidebar-version-dot"
        class={[
          "size-2 flex-none rounded-full",
          if(@status == "warn",
            do: "bg-warn shadow-[0_0_0_3px_var(--lu-warn-soft)]",
            else: "bg-pos shadow-[0_0_0_3px_var(--lu-pos-soft)]"
          )
        ]}
      ></span>
      <span data-part="sidebar-version-text" class={["font-mono", side_hidden()]}>{@version.version}</span>
      <span
        :if={@version[:build]}
        data-part="sidebar-version-build"
        class={["font-mono", side_hidden()]}
      >{@version.build}</span>
      <a
        :if={@link}
        data-part="sidebar-version-link"
        {anchor(@link)}
        class={["ml-auto text-accent-content no-underline", side_hidden()]}
        title={@version[:title]}
      >
        {@version[:label] || "What's new"}
      </a>
    </div>
    """
  end

  ## Data

  defp workspace_brand(nil), do: nil

  defp workspace_brand(ws),
    do: %{name: ws[:name], sub: ws[:context] || ws[:sub], mark: true}

  defp slot_nav(%{item: [], view: []}, _current), do: nil

  defp slot_nav(%{item: items, view: views} = assigns, current) do
    entries = Enum.map(items, &slot_item(&1, current))

    if views == [],
      do: entries,
      else:
        entries ++
          [%{group: assigns.views_label, items: Enum.map(views, &slot_item(&1, current))}]
  end

  @tones LedgerUI.Helpers.tone_map(%{
           "neg" => "rose",
           "pos" => "green",
           "warn" => "orange",
           "info" => "blue"
         })

  defp slot_item(slot, current) do
    %{
      label: slot[:label],
      content: if(is_nil(slot[:label]), do: [slot]),
      icon: slot[:icon],
      navigate: slot[:navigate],
      patch: slot[:patch],
      href: slot[:href],
      count: slot[:count],
      badge: slot[:badge],
      badge_tone: slot[:badge_tone],
      match_path: slot[:match_path],
      hotkey: slot[:hotkey],
      color: @tones[slot[:tone]],
      active: slot[:active] == true or (slot[:name] != nil and to_string(slot[:name]) == current)
    }
    |> Map.reject(fn {_k, v} -> is_nil(v) end)
  end

  defp config_nav({mod, fun}, assigns), do: apply(mod, fun, [assigns])
  defp config_nav(_, _), do: nil

  defp footer_mode(footer, show_user, cfg_show_user, version) do
    case footer && to_string(footer) do
      mode when mode in ["user", "version", "none"] ->
        mode

      _ ->
        show_user = if is_nil(show_user), do: cfg_show_user, else: show_user

        cond do
          show_user == false and version -> "version"
          show_user == false -> "none"
          version -> "version"
          true -> "default"
        end
    end
    |> case do
      "default" -> "plan"
      other -> other
    end
  end

  defp version_map(nil), do: nil
  defp version_map(v) when is_binary(v), do: %{version: v}
  defp version_map(%{version: _} = v), do: v
  defp version_map(_), do: nil

  # {:item, item} | {:group, group_with_items} | {:sep, nil}
  defp normalize(nav, format, current, match) do
    nav
    |> normalize_entries(format, current, match)
    |> exclusive_open()
  end

  defp normalize_entries(nav, format, current, match) do
    for entry <- nav, entry == :separator or visible?(entry, format) do
      cond do
        entry == :separator ->
          {:sep, nil}

        entry[:group] ->
          items =
            for i <- entry[:items] || [],
                visible?(i, format),
                do: normalize_entry(i, format, current, match)

          {:group,
           entry |> Map.put(:items, items) |> Map.put(:active, Enum.any?(items, &active_any?/1))}

        true ->
          {:item, normalize_item(entry, format, current, match)}
      end
    end
  end

  defp normalize_entry(%{group: _} = g, format, current, match) do
    items =
      for i <- g[:items] || [], visible?(i, format), do: normalize_item(i, format, current, match)

    g |> Map.put(:items, items) |> Map.put(:active, Enum.any?(items, &active_any?/1))
  end

  defp normalize_entry(i, format, current, match), do: normalize_item(i, format, current, match)

  defp normalize_item(item, format, current, match) do
    kids =
      for k <- item[:children] || [],
          visible?(k, format),
          do: normalize_item(k, format, current, match)

    own = !item[:disabled] and active?(item, current, match)

    item
    |> Map.put(:children, kids)
    |> Map.put(:active, own)
    |> Map.put(:child_active, Enum.any?(kids, & &1.active))
  end

  # With an active group (it holds the active item) only that group is open and every other group is
  # closed, even one with `open: true`; the same for the parents with children. With no active group or
  # parent nothing changes: `open` (or the default) decides, as before.
  defp exclusive_open(entries) do
    entries
    |> then(fn es -> if any_active_group?(es), do: close_groups(es), else: es end)
    |> then(fn es -> if any_active_parent?(es), do: close_parents(es), else: es end)
  end

  defp any_active_group?(entries) do
    Enum.any?(entries, fn
      {:group, g} -> g.active == true or any_active_group?(g.items)
      %{items: _} = g -> g.active == true or any_active_group?(g.items)
      _ -> false
    end)
  end

  defp close_groups(entries) do
    Enum.map(entries, fn
      {:group, g} -> {:group, close_group(g)}
      %{items: _} = g -> close_group(g)
      other -> other
    end)
  end

  defp close_group(g) do
    g = Map.put(g, :open, g.active == true or g[:keep_open] == true)
    Map.put(g, :items, close_groups(g.items))
  end

  defp parent_entries(entries) do
    Enum.flat_map(entries, fn
      {:group, g} -> parent_entries(g.items)
      %{items: items} -> parent_entries(items)
      {:item, i} -> parent_entries([i])
      %{children: [_ | _]} = i -> [i]
      _ -> []
    end)
  end

  defp any_active_parent?(entries),
    do: Enum.any?(parent_entries(entries), &(&1.active or &1.child_active))

  defp close_parents(entries) do
    Enum.map(entries, fn
      {:group, g} -> {:group, Map.put(g, :items, close_parents(g.items))}
      %{items: items} = g -> Map.put(g, :items, close_parents(items))
      {:item, i} -> {:item, close_parent(i)}
      i -> close_parent(i)
    end)
  end

  defp close_parent(%{children: [_ | _]} = i),
    do: Map.put(i, :open, i.active or i.child_active or i[:keep_open] == true)

  defp close_parent(i), do: i

  defp active_any?(%{items: items}), do: Enum.any?(items, &active_any?/1)
  defp active_any?(%{active: a, child_active: c}), do: a or c
  defp active_any?(%{active: a}), do: a
  defp active_any?(_), do: false

  defp group_active?(%{active: a}), do: a
  defp group_active?(_), do: false

  defp visible?(%{formats: formats}, format) when is_list(formats),
    do: format in Enum.map(formats, &to_string/1)

  defp visible?(_, _), do: true

  defp active?(item, current, match) do
    cond do
      item[:active] == true or item[:current] == true ->
        true

      is_nil(current) ->
        false

      true ->
        case dest(item) do
          nil ->
            false

          d ->
            path_match?(
              d[:navigate] || d[:patch] || d[:href],
              current,
              to_string(item[:match] || match)
            )
        end
    end
  end

  defp path_match?(nil, _, _), do: false
  defp path_match?(dest, current, "exact"), do: dest == current

  defp path_match?(dest, current, "prefix") do
    dp = path_of(dest)
    cp = path_of(current)
    dp == cp or (dp != "/" and String.starts_with?(cp, dp <> "/"))
  end

  defp path_of(url), do: url |> String.split("?") |> hd()

  defp dest(%{navigate: to}) when is_binary(to), do: [navigate: to]
  defp dest(%{patch: to}) when is_binary(to), do: [patch: to]
  defp dest(%{href: to}) when is_binary(to), do: [href: to]
  defp dest(_), do: nil

  # The attributes of the `<a>` that `<.link>` would render for a destination (see `LedgerUI.LinkAttrs`).
  defp anchor(dest, extra \\ []),
    do: LedgerUI.LinkAttrs.resolve(Keyword.merge(dest || [href: "#"], extra))

  defp runs(entries, true) do
    Enum.map(entries, fn
      {:item, i} -> {:loose, i}
      {:sep, _} -> {:sep, nil}
      {:group, g} -> {:group, g}
    end)
  end

  defp runs(entries, false) do
    entries
    |> Enum.chunk_by(&elem(&1, 0))
    |> Enum.flat_map(fn
      [{:item, _} | _] = items -> item_runs(Enum.map(items, &elem(&1, 1)))
      [{:sep, _} | _] = seps -> Enum.map(seps, fn _ -> {:sep, nil} end)
      groups -> Enum.map(groups, fn {:group, g} -> {:group, g} end)
    end)
  end

  # An item with `loose: true` is drawn on its own, outside the column of the items around it.
  defp item_runs(items) do
    items
    |> Enum.chunk_by(&(&1[:loose] == true))
    |> Enum.flat_map(fn
      [%{loose: true} | _] = loose -> Enum.map(loose, &{:loose, &1})
      run -> [{:items, run}]
    end)
  end

  defp foot_groups(entries), do: for({:group, %{footer: true} = g} <- entries, do: g)
  defp foot_items(entries), do: Enum.flat_map(foot_groups(entries), & &1.items)

  defp group_as_item(g) do
    first = g.items |> List.first() || %{}

    g
    |> Map.take([:navigate, :patch, :href, :icon, :active])
    |> Map.put(:label, g.group)
    |> then(fn m ->
      if dest(m), do: m, else: Map.merge(m, Map.take(first, [:navigate, :patch, :href]))
    end)
  end

  defp collapsible?(g, "tree"), do: g[:collapsible] != false
  defp collapsible?(g, "card"), do: g[:collapsible] != false
  defp collapsible?(g, "rail"), do: g[:collapsible] != false and (g[:items] || []) != []
  defp collapsible?(g, "nested"), do: g[:collapsible] == true
  defp collapsible?(g, _), do: g[:collapsible] == true

  defp group_open?(g) do
    case g[:open] do
      nil -> g[:active] == true or g[:keep_open] == true
      v -> v
    end
  end

  defp item_open?(item) do
    case item[:open] do
      nil -> item[:active] == true or item[:child_active] == true or item[:keep_open] == true
      v -> v
    end
  end

  defp gid(id, key), do: "#{id}-g-#{slug(key)}"
  defp kids_id(id, key), do: "#{id}-k-#{slug(key)}"

  # the ids of the child links of a collapsible group (`aria-controls` takes the list of them)
  defp kids_ids(id, key, count),
    do: Enum.map_join(0..(count - 1)//1, " ", &"#{kids_id(id, key)}-#{&1}")

  defp slug(nil), do: "x"

  defp slug(s),
    do:
      s
      |> to_string()
      |> String.downcase()
      |> slugify()

  # Sem regex: cada trecho de bytes fora de [a-z0-9] vira um "-"; as pontas são aparadas.
  defp slugify(s), do: s |> slug_bytes(<<>>) |> String.trim("-")

  defp slug_bytes(<<c, rest::binary>>, acc) when c in ?a..?z or c in ?0..?9,
    do: slug_bytes(rest, <<acc::binary, c>>)

  defp slug_bytes(<<_, rest::binary>>, acc), do: slug_bytes(skip_other(rest), <<acc::binary, ?->>)
  defp slug_bytes(<<>>, acc), do: acc

  defp skip_other(<<c, _::binary>> = s) when c in ?a..?z or c in ?0..?9, do: s
  defp skip_other(<<_, rest::binary>>), do: skip_other(rest)
  defp skip_other(<<>>), do: <<>>

  defp caret_icon(c) when c in ["right", :right], do: "chevron-right"
  defp caret_icon(_), do: "chevron-down"

  defp sb_icon(name) when is_binary(name), do: Map.get(@icon_map, name, name)
  defp sb_icon(name), do: name

  defp chip_color(nil), do: "var(--lu-ink)"
  defp chip_color(c), do: Map.get(@colors, to_string(c), to_string(c))

  defp chip_style(color), do: "background:#{chip_color(color)}"

  # The squares of an account item (`format="card"`): the tone of the board, `blue` ... `gray`.
  @tone_bgs %{
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid"
  }

  defp card_count_class,
    do:
      "ml-auto inline-flex items-center gap-1.5 text-[11.5px] font-normal tabular-nums text-muted/70"

  defp tone_bg(nil), do: nil
  defp tone_bg(c), do: Map.get(@tone_bgs, to_string(c))
  defp color_dot(color), do: "background:#{chip_color(color)}"

  defp first_letter(nil), do: ""
  defp first_letter(name), do: name |> String.first() |> String.upcase()

  defp user_initials(%{initials: i}) when is_binary(i), do: i

  defp user_initials(%{name: n}) when is_binary(n),
    do:
      n
      |> String.split([" ", "\n", "\t", "\r"], trim: true)
      |> Enum.take(2)
      |> Enum.map_join(&String.first/1)
      |> String.upcase()

  defp user_initials(_), do: ""

  defp av_tone(%{tone: t}) when is_binary(t), do: t
  defp av_tone(%{color: c}) when is_binary(c), do: "none"
  defp av_tone(%{name: n}) when is_binary(n), do: "t#{rem(:erlang.phash2(n), 5) + 1}"
  defp av_tone(_), do: "t1"

  defp av_background(%{color: c}) when is_binary(c), do: c
  defp av_background(_), do: nil

  defp style_attr(nil), do: []
  defp style_attr(false), do: []
  defp style_attr(""), do: []
  defp style_attr(style), do: [style: style]

  defp collapse_size("sm"), do: "h-8 gap-2 text-[12.5px] [&_svg]:size-4"
  defp collapse_size(_), do: "h-9 gap-[11px] text-[14.5px] [&_svg]:size-[19px]"

  attr :label, :string,
    default: nil,
    doc:
      "The visible text (default: \"Collapse\", translated). It leaves while the menu is collapsed."

  attr :icon, :string, default: "sidebar"

  attr :size, :string,
    default: "md",
    values: ~w(md sm),
    doc:
      "`md` is a menu item (36px, 14.5px text, 19px icon); `sm` is the quiet footer button (32px, 12.5px text, 16px icon)."

  attr :class, :any, default: nil
  attr :rest, :global

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  @doc """
  A button with a label that collapses and expands the menu (the `data-lu-sb-toggle` the `LedgerUI.Sidebar`
  hook listens to). Put it **inside** the menu, in the `<:sidebar_footer>` slot or among the items; outside
  it is the hamburger of the shell (`sidebar_toggle/1`). The label hides when the menu is collapsed (the
  accessible name stays) and `aria-pressed` follows the state.

      <.sidebar id="menu" nav={@nav}>
        <:sidebar_footer><.sidebar_collapse label="Recolher" /></:sidebar_footer>
      </.sidebar>
  """
  def sidebar_collapse(assigns) do
    assigns = I18n.texts(assigns, label: "sidebar.collapse")

    ~H"""
    <button
      type="button"
      data-part="sidebar-collapse"
      data-lu-sb-toggle
      aria-label={@label}
      aria-pressed="false"
      class={
        cx([
          "flex w-full cursor-pointer items-center rounded-md border-0 bg-transparent pr-2.5 pl-2.5 text-left font-medium text-ink-2 hover:bg-hover hover:text-ink focus-visible:shadow-focus-control focus-visible:outline-none [&_svg]:flex-none",
          collapse_size(@size),
          "group-data-[collapsed]/side:justify-center group-data-[collapsed]/side:gap-0 group-data-[collapsed]/side:p-0",
          @class
        ])
      }
      {@rest}
    >
      <.icon name={@icon} /><span data-part="sidebar-collapse-label" class={side_hidden()}>{@label}</span>
    </button>
    """
  end
end
