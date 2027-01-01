---
name: ledger-ui-sidebar
description: >-
  Working on the Ledger UI component sidebar (sidebar, upgrade_card, sidebar_script, sidebar_collapse) in the ledger_ui repo: The side menu of the shell, in seven formats that read the same data:
disable-model-invocation: true
---

# LedgerUI.Components.Sidebar

Components: `<.sidebar>`, `<.upgrade_card>`, `<.sidebar_script>`, `<.sidebar_collapse>`. Source: `lib/ledger_ui/components/sidebar.ex`.

## How it works

The side menu of the shell, in seven formats that read the same data:

- Source: `lib/ledger_ui/components/sidebar.ex`
- Hooks: `LedgerUI.RailPreview`, `LedgerUI.Sidebar`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Sidebar`).
- Hook `LedgerUI.RailPreview` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.Sidebar` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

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

## `<.sidebar>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"sidebar"` |  |
| `format` | `:any` | `nil` |  |
| `nav` | `:list` | `nil` |  |
| `current` | `:any` | `nil` | The current path, matched against the items' links; or, with `<:item>` slots, an item's `name`. |
| `brand` | `:map` | `nil` |  |
| `workspace` | `:map` | `nil` | The workspace the menu belongs to, `%{name:, context:}`: a `brand` (the chart mark, the name and the muted context line) when `brand` is not given. |
| `views_label` | `:string` | `nil` | The caption of the group of the `<:view>` items. |
| `user` | `:map` | `nil` |  |
| `footer` | `:any` | `nil` |  |
| `show_user` | `:boolean` | `nil` |  |
| `version` | `:any` | `nil` |  |
| `plan` | `:map` | `nil` |  |
| `trial` | `:map` | `nil` |  |
| `rail_extra` | `:list` | `[]` |  |
| `collapsible` | `:boolean` | `true` |  |
| `match` | `:string` | `"exact"` | `exact`, `prefix` |
| `active_link` | `:boolean` | `false` | Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match_path` of each item (or `<:item match_path>`), so the menu is not sent again when the route changes. Not for the `rail` format; the items of a `footer` group are left out. |
| `persist_groups` | `:boolean` | `false` |  |
| `collapsed` | `:boolean` | `false` | The initial state, for a browser with no saved choice. With `persist`, what the person chose (collapsed or expanded) wins on the next visit; a change of this value by the server still wins. |
| `search` | `:map` | `nil` | `format="aurora"` and `"card"`: the search button under the brand, `%{label:, kbd:, icon:, click:, navigate:}` (`click` a `%JS{}` or an event name; with `format="card"` the `icon` is `command`, the ⌘ of the canvas). None without it. |
| `peek` | `:boolean` | `false` | `format="aurora"`: collapsed, a pointer resting on the menu for `peek_delay` ms opens the full menu over the page (it does not push it) and it closes when the pointer leaves. |
| `peek_delay` | `:integer` | `300` | `format="aurora"` with `peek`: the milliseconds the pointer must rest. |
| `collapsed_width` | `:integer` | `nil` | The width of the collapsed menu in px (default 60; `format="aurora"`: 64, the Aurora board "Sidebar recolhível"). Sets `--lu-rail-collapsed` on the menu; the variable can also be set in CSS. With `aurora` the cards stay 56px wide and the side padding grows with the width (64 gives 4px), so the icons stay centred. |
| `persist` | `:boolean` | `true` | Keeps the person's choice in `localStorage["ledger-rail"]` and applies it on load, in both directions, over `collapsed`. `false`: `collapsed` always decides (and `sidebar_script/1` must not be used). |
| `on_collapse` | `:string` | `nil` | An event name pushed with `%{"id", "collapsed"}` (a `%JS{}` raises). |
| `target` | `:any` | `nil` |  |
| `shortcut` | `:string` | `"b"` |  |
| `variant` | `:string` | `"floating"` | `floating`, `sidebar`, `inset` |
| `label` | `:any` | `:default` |  |
| `collapse_label` | `:string` | `nil` |  |
| `mobile_label` | `:string` | `nil` |  |
| `nav_class` | `:any` | `nil` | Classes of the column that holds the items (an `animate-[…]` utility can highlight them in turn). |
| `flat` | `:boolean` | `false` | Draws the items straight in the menu, without the column that wraps a run of them. |
| `item_size` | `:string` | `"sm"` | `sm`, `md`, `lg` - Height of the menu items: `sm` is 36px, `md` is 38px, `lg` is 40px. The children and the collapsed rail keep their own. |
| `brand_radius` | `:string` | `"default"` | `default`, `lg` - The corners of the brand block: `lg` is 14px. |
| `active_style` | `:string` | `"raised"` | `raised`, `flat`, `brand` - The active item: `raised` is the panel with a hairline ring and a shadow; `flat` is the quiet `bg-selected` fill, no shadow and no ring; `brand` is the brand gradient (`--lu-fill-brand`) with the text in `on-fill-brand` (not for `midone`, whose active item is a tab). Works for the server's mark and for `active_link`. |
| `group_style` | `:string` | `"plain"` | `plain`, `card` - `card`: each group in a bordered card of its own (radius 14) on a sunken menu, its items along a vertical line with an accent mark beside the active one. For `sections`, `tree`, `nested` and `aurora`; the other formats raise. The menu is 288px wide (in `aurora` the width stays in `--lu-sidebar-open-w`). See "Groups in cards". |
| `collapsed_style` | `:string` | `"default"` | `default`, `rail` - The collapsed menu: `default` keeps the boxed brand and the wide items; `rail` is the slim rail of the DevAction board: 68px wide (unless `collapsed_width`), brand with no box, 40px square items, each count as a 7px accent dot at the corner of its item, each group title as a short line, and the `sidebar_collapse` button as a 40px square. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:brand_card>` - attrs: `name` (required), `tag`, `logo`, `icon`, `src`, `label`, `value` - A card in the brand gradient at the top, in place of the brand (`sections`, `tree`, `nested`, `aurora`); its content, if any, goes at the end of the card. Collapsed, it is the 40px tile of the logo.
- `<:brand_mark>` - Replaces the logo and the name of the brand.
- `<:item>` - attrs: `icon`, `name`, `navigate`, `patch`, `href`, `badge`, `count`, `count_style`, `match_path`, `tone`, `badge_tone`, `active`, `hotkey`, `label` - A link of the menu, its content the label, instead of `nav` (the same keys as an item of `nav`).
- `<:mobile_drawer>` - Content of the menu body shown only below 768px.
- `<:sidebar_footer>` - At the end of the foot of the menu.
- `<:view>` - attrs: `icon`, `name`, `navigate`, `patch`, `href`, `count`, `label`, `match_path`, `hotkey` - A saved view: an item of the group `views_label` after the `<:item>`s.

## `<.upgrade_card>`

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

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` (required) | `:string` |  |  |
| `icon` | `:string` | `"sparkles"` | The kit icon before the title. |
| `action` | `:string` | `nil` | The label of the button (`on_action`). |
| `on_action` | `:any` | `nil` |  |
| `action_color` | `:string` | `"accent"` | `accent`, `mono` - `accent`: the small blue button; `mono`: the black/white (inverse) button of the Panelo direction. |
| `action_disabled` | `:boolean` | `false` | The button is `disabled` (a feature that is not ready: "Em breve"). |
| `action_title` | `:string` | `nil` | `title` of the button (the reason it is disabled, "Em breve"). |
| `action_block` | `:boolean` | `false` | The button takes the whole width of the card instead of `w-fit`. |
| `variant` | `:string` | `"default"` | `default`, `assistant` - `default`: the dashed card with the button inside. `assistant`: the board layout: the icon centered in a small box, the title and the state centered, a footer line (`:meta` on the left, `time` on the right) inside the dashed box, and the button (with `action_icon`) outside it, right below. |
| `time` | `:string` | `nil` | `variant="assistant"`: the time on the right of the footer line ("agora"). |
| `action_icon` | `:string` | `"arrow-up-right"` | `variant="assistant"`: the kit icon inside the button. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - The text (or the state: "Nenhuma sugestão nova hoje").
- `<:meta>` - An optional line under the text (the agent: an avatar and "Agente Nexus · online"), in 12px `muted`.

## `<.sidebar_script>`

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

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `nonce` | `:string` | `nil` | The CSP nonce put on the `<script>` (`script-src 'nonce-...'`). Omitted when `nil`. |

Any other HTML/phx attribute goes to the root element.

## `<.sidebar_collapse>`

A button with a label that collapses and expands the menu (the `data-lu-sb-toggle` the `LedgerUI.Sidebar`
hook listens to). Put it **inside** the menu, in the `<:sidebar_footer>` slot or among the items; outside
it is the hamburger of the shell (`sidebar_toggle/1`). The label hides when the menu is collapsed (the
accessible name stays) and `aria-pressed` follows the state.

    <.sidebar id="menu" nav={@nav}>
      <:sidebar_footer><.sidebar_collapse label="Recolher" /></:sidebar_footer>
    </.sidebar>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` | The visible text (default: "Collapse", translated). It leaves while the menu is collapsed. |
| `icon` | `:string` | `"sidebar"` |  |
| `size` | `:string` | `"md"` | `md`, `sm` - `md` is a menu item (36px, 14.5px text, 19px icon); `sm` is the quiet footer button (32px, 12.5px text, 16px icon). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/sidebar.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/sidebar_card_test.exs`
  - `test/ledger_ui/components/sidebar_test.exs`
  - `test/ledger_ui/js_hidden_attr_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/rail_preview.js`
  - `priv/static/ledger_ui/hooks/sidebar.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
