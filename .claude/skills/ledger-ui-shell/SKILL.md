---
name: ledger-ui-shell
description: >-
  Working on the Ledger UI component shell (shell, shell_main, main_sidebar, main_sidebar_link, sidebar_profile, sidebar_panel, sidebar_nav, sidebar_nav_link, sidebar_nav_count, sidebar_nav_heading, sidebar_nav_group, sidebar_nav_divider, sidebar_panel_min, sidebar_min_group, sidebar_min_link, sidebar_min_divider, sideblock, header, sidebar_toggle, horizontal_nav_menu, horizontal_nav_link, horizontal_nav_divider, right_sidebar, right_sidebar_toggle, framed_sidebar, tab_bar, rail_toggle, rail_link, rail_heading, rail_module, rail_workspace, rail_user, page_header, monochrome_toggle, icon_rail, sub_nav) in the ledger_ui repo: The one frame of the app: the side menu, the top bar, the page and the parts that lie over them.
disable-model-invocation: true
---

# LedgerUI.Components.Shell

Components: `<.shell>`, `<.shell_main>`, `<.main_sidebar>`, `<.main_sidebar_link>`, `<.sidebar_profile>`, `<.sidebar_panel>`, `<.sidebar_nav>`, `<.sidebar_nav_link>`, `<.sidebar_nav_count>`, `<.sidebar_nav_heading>`, `<.sidebar_nav_group>`, `<.sidebar_nav_divider>`, `<.sidebar_panel_min>`, `<.sidebar_min_group>`, `<.sidebar_min_link>`, `<.sidebar_min_divider>`, `<.sideblock>`, `<.header>`, `<.sidebar_toggle>`, `<.horizontal_nav_menu>`, `<.horizontal_nav_link>`, `<.horizontal_nav_divider>`, `<.right_sidebar>`, `<.right_sidebar_toggle>`, `<.framed_sidebar>`, `<.tab_bar>`, `<.rail_toggle>`, `<.rail_link>`, `<.rail_heading>`, `<.rail_module>`, `<.rail_workspace>`, `<.rail_user>`, `<.page_header>`, `<.monochrome_toggle>`, `<.icon_rail>`, `<.sub_nav>`. Source: `lib/ledger_ui/components/shell.ex`.

## How it works

The one frame of the app: the side menu, the top bar, the page and the parts that lie over them. `shell/1` draws the menu in one of two ways and keeps the same frame around it.

- Source: `lib/ledger_ui/components/shell.ex`
- Hooks: `LedgerUI.ActiveLink`, `LedgerUI.Clock`, `LedgerUI.FocusOnPatch`, `LedgerUI.MonochromeToggle`, `LedgerUI.RightSidebar`, `LedgerUI.ScrollBar`, `LedgerUI.ScrollMemory`, `LedgerUI.Shell`, `LedgerUI.Sidebar`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Shell`).
- Hook `LedgerUI.ActiveLink` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.Clock` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.FocusOnPatch` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.MonochromeToggle` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.RightSidebar` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.ScrollBar` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.ScrollMemory` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.Shell` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.Sidebar` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

The one frame of the app: the side menu, the top bar, the page and the parts that lie over them.
`shell/1` draws the menu in one of two ways and keeps the same frame around it.

## Data mode: `nav`

The menu is fed by one list of items (`LedgerUI.Components.Sidebar.sidebar/1`), so changing
`format` changes how the menu is drawn and not the items.

    <.shell nav={MyAppWeb.Nav.items(assigns)} format="rail" current={@current_path}
      brand={%{name: "Ledger", logo: "S"}} user={@user}>
      <:topbar><.navbar>...</.navbar></:topbar>
      ...the page...
    </.shell>

`nav`, `brand`, `user`, `plan`, `trial`, `rail_extra`, `footer`, `version`, `match`,
`persist_groups`, `collapsible` and `collapsed` are those of `LedgerUI.Components.Sidebar.sidebar/1`,
which documents the data of the items. `format` is how it is drawn (`sections`, `rail`, `tree` or
`nested`).

## Slot mode: `<:sidebar>`

When the `:sidebar` slot is given, the menu is your markup (the building blocks below: the icon
rail, a panel, the sideblock, the horizontal navigation...) and `nav` and `format` are ignored.
`layout` says which arrangement it is (`sidebar`, `minimal`, `sideblock`, `horizontal` or `framed`).

    <.shell id="shell" full sidebar_open={@sidebar_open} on_toggle="sidebar">
      <:sidebar>
        <.main_sidebar current={@current_path}>
          <:logo navigate={~p"/"}><.icon name="grid" /></:logo>
          <:item navigate={~p"/dashboards"} label="Dashboards"><.icon name="home" /></:item>
        </.main_sidebar>
        <.sidebar_panel title="Layouts">
          <.sidebar_nav>
            <.sidebar_nav_link navigate={~p"/orders"} current={@current_path}>Orders</.sidebar_nav_link>
          </.sidebar_nav>
        </.sidebar_panel>
      </:sidebar>
      <:topbar><.header /></:topbar>
      <.page_header title="Avatar">
        <:crumb navigate={~p"/elements"}>Elements</:crumb>
        <:crumb>Avatar</:crumb>
      </.page_header>
    </.shell>

## The frame (both modes)

The `:topbar` slot is the row at the top of the page (a `navbar/1` or `header/1`), the `:tab_bar`
slot is the phone's bottom bar of tabs (a `tab_bar/1`, shown only below 768px), the `:aside` slot is
rendered after the page, over the whole shell (a drawer, a right sidebar, a modal).

The `:banner` slot is a strip above the top bar, in the column of the page (in every layout and in
`shell_main/1`): the place of the warning of an admin viewing the app as another user
(`impersonation_banner/1` of `LedgerUI.Components.Navbar`) or of a `connection_banner/1`. The AI
suggestions pill (`ai_insights_button/1`), the search with its `⌘K` hint (`navbar_search/1`) and
the bell (`navbar_bell/1`) go in the `:topbar` (`:end` of the `navbar/1`) or in `:tabs_end` of the
aurora layout. With no `:banner` the markup is the same as before.

    <.shell id="app" full float>
      <:banner :if={@impersonating}>
        <.impersonation_banner name={@viewing_as.name} href={~p"/admin/impersonation"} method="delete" />
      </:banner>
      <:topbar>
        <.navbar>
          <:end>
            <.ai_insights_button count={3} on_click="open_assistant" />
            <.navbar_search kbd="⌘K" phx-click={JS.exec("data-show", to: "#palette")} />
            <.navbar_bell dot />
          </:end>
        </.navbar>
      </:topbar>
      ...
    </.shell>

`full` makes it a full-screen app (no border, radius or shadow, viewport height) and `min_height`
sets the minimum height. `float` makes the page a bordered, rounded card beside the menu (`layout="framed"`
implies it). `preloader` covers the shell with a spinner until the hook mounts.

`full` and `float` together are the full-screen app with a floating page, as the Aurora board draws
it: the page is a card (`rounded-2xl border border-line`, corners clipped) over the
background of the shell, with the space of `float_gap` above, below and to the right (the left side
is the menu's own, so a collapsed menu leaves no space there). The `auto` default (`float_gap` and `float_shadow`) of `full float` is the
measures of the board: `float_gap="xl"` (20px, the padding of the board) and `float_shadow="xs"`
(`0 1px 2px`); `float` alone and `layout="framed"` keep `sm` (8px) and `shadow-sm`. Pass
`float_gap="lg"` (16px) or `float_shadow="sm"` or `"none"` to adjust. Below `md` there is no space,
radius, border or shadow: the page goes edge to edge.

    <.shell id="app" full float surface="page">...</.shell>

## A side panel that pushes the page: `aside_mode="push"`

By default the `:aside` slot is rendered over the shell (a drawer, a modal). With `aside_mode="push"`
it is a column on the right from `lg` (`aside_width`, 440px by default, the assistant of the Aurora
board; it is `--lu-aside-w` on the shell) and the page gets narrower, beside it inside the space of
`float`. Below `lg` the slot is rendered as in `overlay`; with the slot empty nothing is reserved.

    <.shell id="app" full float aside_mode="push" aside_width="420px">
      <:sidebar>...</:sidebar>
      page
      <:aside><.assistant /></:aside>
    </.shell>

`header_sticky` and `header_blur` (the top bar sticks and blurs what scrolls under it) default to
on in slot mode and off in data mode (the `navbar/1` scrolls with the page there).

## Floating layout: `layout="floating"`

The icon rail, a sub menu and a floating page on the `bg-shell` background (8px of space above,
below and to the right). It is one more `layout` of `shell/1`, with the slots `:rail` (required),
`:submenu`, `:aside` and `:topbar`; the content is the page (`bg-page`, `bg-panel`
in the dark theme, radius 18, border, `shadow-sm`). The rail is the 64px `main_sidebar/1`, the sub menu a 236px column with a left border
(a `sub_nav/1` or `sidebar_panel/1` fills it), and the `:aside` a 440px panel from `lg` (below it,
under the page). Below `md` the rail is a row on top and the sub menu goes under it. As in `aurora`,
`nav`, `format` and the open state of the sidebar do not apply.

    <.shell layout="floating">
      <:rail>
        <.main_sidebar current={@current_path}>
          <:logo href="/">N</:logo>
          <:item navigate="/inbox" icon="mail" label="Inbox" count={3} count_tone="warn" />
        </.main_sidebar>
      </:rail>
      <:submenu><.sub_nav title="Inbox">...</.sub_nav></:submenu>
      ...the page...
    </.shell>

Options of the floating layout (all keep the markup as it was when they are not used):

  * `:status`: a footer of the page, sticky at the bottom of `<main>` (a status bar, shortcuts).
  * `:overlay`: content over the shell, out of the flow, that the app positions (a floating button).
  * `collapsed`: the sub menu column starts collapsed. The root carries `data-collapsed` (empty,
    absent when expanded) and the column animates its width (200ms, `cubic-bezier(.2,.8,.2,1)`,
    off with `motion-reduce`). The client toggles it without the server:
    `JS.toggle_attribute({"data-collapsed", ""}, to: "#app")`. A `sidebar_panel/1` can carry the
    button in its `:header_action` slot.
  * `mobile`: `"rail"` (default) keeps the rail as a row on top below `md`; `"none"` hides it.
  * `height`: `"content"` (default, `min-h-dvh`) or `"screen"` (`h-dvh`; `<main>` scrolls inside).
  * the rail items of `main_sidebar/1` take `id` and `tip` (a tooltip with the name of the module;
    the rail becomes its own `tip_host/1`).

## Aurora layout: `layout="aurora"`

The Aurora page already floats (10px of space, a card of radius 18). `full float` on this layout only
takes the frame off below `md` (no padding on the root, no radius, border or shadow on the panel;
the rail stays as the bottom bar). The `:aside` slot is a grid column from `lg`, so an open
assistant narrows the page by itself, with no selector of the app.

The Aurora arrangement of the app, as the Panelo board draws it: a grid `rail | sidebar | main | aside`
on the flat `bg-app` background of the whole page (`min-h-dvh`), gap 10 and padding 10. The rail is
48px, the sidebar a card of 240px (radius 18, `line-strong` border) and the main a card of radius 18, with no shadow. It is not a second component: it is one more
`layout` of `shell/1`, with its own slots (`:rail`, `:sidebar`, `:tabs`, `:aside`, `:topbar`) and none of the
`:sidebar` machinery of the other layouts (`nav`, `format`, the `LedgerUI.Shell` hook and the open state do not apply).

    <.shell layout="aurora" tabs_id="painel" tab={@tab} aside_label="Assistant">
      <:rail><.rail id="rail" current={@current_path}>...</.rail></:rail>
      <:sidebar><.sidebar id="nav" format="card" nav={@nav} current={@current_path} /></:sidebar>
      <:tabs>
        <.folder_tabs id="painel" active={@tab} on_change="tab">
          <:tab id="geral" label="Overview" />
          <:tab id="receita" label="Revenue" />
        </.folder_tabs>
      </:tabs>
      <:aside><.assistant /></:aside>
      ...the content of the panel...
    </.shell>

  * `:rail` (required): the `rail/1`. Its column hugs the rail (48px compact, 232px expanded) and
    sticks to the viewport on `md` and up; below `md` the rail is the floating bottom bar and the
    page leaves 96px under the content for it.
  * `inner_block`: the content of the main panel (`bg-page`, `bg-panel` in the dark theme, radius 14, a `line-card` border,
    no shadow), inside the `<main>`. The panel has `p-4 md:p-6`; `panel_padded={false}` takes
    it out, for a page that draws its own padding (a class in `main_class` cannot: `md:p-6` wins
    in the generated CSS).
  * `:sidebar` (optional): the card column of 240px between the rail and the main
    (`sidebar format="card"`; it sticks to the viewport with the rail, from `md`; below `md` it is
    not drawn and the bottom bar of the rail is the navigation). Without it the grid is the same as before.
    A sticky shell (`sticky`) does not draw it yet.
  * `:tabs` (optional): a `folder_tabs/1` **without** its `:content`, drawn at the top of the panel.
    The shell is the panel: with tabs it loses the top-left corner and the border (the active tab,
    also `bg-panel`, merges with it, as the panel of `folder_tabs/1` does itself). The panel is
    the `tabpanel` of the tabs when `tabs_id` (the `id` of the `folder_tabs`) is given: with `tab`
    (the id of the active tab) it is labelled by that tab. Pass `tab` as the same value you give the
    `active` of the `folder_tabs`. Why not `folder_tabs/1` with `:content` as the panel: it has no
    border, no shadow and no height, and the shell would lose its own tracking of what changes.
  * `:tabs_end` (optional): tools on the same row as `:tabs` (the breadcrumb, the search, the
    bell, the theme), against the right edge of the panel; put only the `folder_tabs/1` in
    `:tabs`. From `md` the tabs take what is left and the tools keep their width. Below `md` the
    tools are a row of their own above the tabs, right-aligned and wrapping, so a 360px screen
    is never wider than its content (one tool wider than the screen is the app's to shorten).
  * `:aside` (optional, in this layout it is a column and not a layer over the shell): the
    assistant or the detail, a `<aside>` of 440px on `lg` and up (`bg-panel`, `line-strong` border, radius 18). Below `lg` it goes under the main panel (it is not hidden: it can be what
    the page is for). `aside_label` is its accessible name.
  * `:topbar` (optional): a row above the tabs, in the column of the main panel (the capsule
    `navbar/1`). The Aurora board has none; it is there for the apps that need it.

The one navigation landmark is the one of `rail/1`; the shell adds none.

The rail column is the variable `--lu-rail-w`: 48px with a `compact` rail, 232px with an
`expanded` one and 48px (`--lu-rail-collapsed-w`) while that one is collapsed (`data-collapsed`
on `<html>`, see `LedgerUI.Components.Rail`). The grid animates the change
(`grid-template-columns`, 200ms `cubic-bezier(.2,.8,.2,1)`; none with reduced motion). With
something else in `:rail` the column is `auto`, or the `--lu-rail-w` an ancestor sets.

## Midone layout: `layout="midone"`

The frame of the Midone template: the menu on `bg-shell`, the page a panel of `bg-page` with rounded corners (1.5rem,
1.75rem from `md`) and the `shadow-lg` of a pop-up (in the dark theme a 1px ring of `line` and no shadow), and what scrolls
is the content inside the panel. It uses the tokens, so it needs no palette, but it is drawn for `data-palette="midone"`.
The shell has a height of its own (the panel scrolls): the viewport with `full`, otherwise 640px, or `min_height`.

    <.shell layout="midone" full>
      <:sidebar>
        <.sidebar id="nav" format="midone" current={@current_path} nav={@nav}
          brand={%{name: "Nexus Pro", logo: "N"}} user={%{name: "Alex", role: "Admin"}} />
      </:sidebar>
      <:topbar>
        <.navbar_crumbs items={@crumbs} max={3} />
      </:topbar>
      {@inner_content}
    </.shell>

  * `menu="side"` (default): the `:sidebar` slot, or, without it, the `sidebar/1` of `format="midone"` built from `nav`,
    `current`, `brand`, `user`, `footer`, `persist_groups`, `collapsible` and `collapsed`. The `:topbar` is the bar of the
    page, sticky at the top of the panel: a line under it; once the content scrolls, a card with a blur (the hook
    `LedgerUI.ScrollBar` writes `data-scrolled`, nothing else). With no `:topbar` there is no bar.
  * `menu="top"`: `brand`, the entries of `nav` in a row (a group, or an item with `children`, opens a menu of its items;
    the entry that holds `current` is the tab into the page) and the `:topbar` slot at the right of that row (search,
    theme, bell, account). From `lg`: below it the row has no entries (put a menu button in `:topbar`). The `:sidebar`
    slot is not used.
  * The `:banner` goes at the top of the panel, `:aside` after the frame (a drawer, a modal), `class` on the shell and
    `main_class` on the panel. The other layouts do not change.

## Persistent shell: `sticky` and `shell_main/1`

A `push_navigate` mounts a new LiveView, and a shell drawn by each page is mounted again with it:
the hooks of the rail start over, an open preview closes, the scroll of the menu is lost. Put the
shell in a LiveView of its own, rendered once by the root layout with `sticky: true`, and leave
only the panel to the pages. A navigation then swaps the page and the chrome stays as it is.

    # root.html.heex
    <body>
      {live_render(@conn, AppWeb.ShellLive, sticky: true, id: "app-shell", session: %{"nav" => "main"})}
      {@inner_content}
    </body>

    # router.ex
    live_session :app, on_mount: [AppWeb.Nav] do   # on_mount only assigns current_path (handle_params)
      live "/", DashboardLive
      live "/contatos", ContactsLive
    end

    # AppWeb.ShellLive: the chrome, nothing else
    def render(assigns) do
      ~H"""
      <.shell layout="aurora" sticky>
        <:rail>
          <.rail id="rail" variant="expanded" current={@current_path}>
            <:item path="/" icon="home" label="Overview" />
            <:item path="/contatos" icon="users" label="Contacts" />
          </.rail>
        </:rail>
      </.shell>
      """
    end

    # every page: the panel, on the same grid, without the chrome
    <.shell_main id="page" focus_on_patch scroll_memory>
      <h1 data-lu-page-title>Contacts</h1>
      ...
    </.shell_main>

With `sticky` the shell draws only the `:rail`, fixed where the grid has it on `md` and up (below
it the rail is the bottom bar already); `:topbar`, `:tabs`, `:aside` and the content belong to the
page and are slots of `shell_main/1`, which leaves the first column of the same grid empty for the
rail (`rail="expanded"` or `"compact"`, the `variant` of the rail).

Rendered with `@conn` in the root layout, the shell is a LiveView of its own beside the main one:
LiveView ignores `id` and `sticky` there (the container gets a generated id) and a navigation only
replaces the main LiveView, so the shell stays. In a live layout, render it with `@socket`: there
`sticky: true` and the `id` are what keep it, and the `id` must not be the one of the shell
(`"shell"` by default).

The shell LiveView gets no `handle_params`: it does not know the path of the page. Tell it from
the pages (the `on_mount` of the `live_session` broadcasts the path of `handle_params` on a
`Phoenix.PubSub` topic of the session and the shell subscribes when `connected?/1`). That
`on_mount` also runs for the shell LiveView, where `attach_hook(socket, ..., :handle_params, ...)`
raises: skip it there by `socket.view`.

## State and the hook

The root is the `group/shell` of its parts and carries the state other kits keep in `<body>`
classes: `open` and `is-sidebar-open` (so `LedgerUI.open/close/toggle(socket_or_js, "shell")` drive
it), `has-min-sidebar`, `navigation:sideblock`, `navigation:horizontal`, `is-header-blur` and
`is-header-not-sticky`. The `LedgerUI.Shell` hook keeps the open state (`sidebar_open`; by default
open for `sidebar` and `sideblock`), persists the user's choice at xl and up (`persist`,
`localStorage["ledger-sidebar"]`), closes it below xl, and tells the server through `on_toggle`
(an event name, pushed to `target` when given, or a `JS` command). `[data-sidebar-toggle]` inside
the shell toggles it (`sidebar_toggle/1`).

The root also exposes `--lu-sidebar-w`, the current width of the left menu (open, closed or
collapsed, switched by CSS, so it follows the hook). Defaults: 248px open and 60px closed or
collapsed (`sideblock`: 260px and 0; `minimal`: 60px; `horizontal`: 0; data mode with
`format="aurora"`: 264px open, the 248px card plus its 16px margin, and 64px closed or collapsed,
which follow `--lu-sidebar-open-w` (+16px) and `--lu-rail-collapsed`). Override
`--lu-sidebar-open-w`, `--lu-sidebar-closed-w` and `--lu-sidebar-collapsed-w` for another menu.
`--lu-aside-w` (not set by the shell, 0 by default) is the width of a panel an app docks on the
right; set it on the shell or any ancestor. `bulk_bar` with `offset="auto"` reads both.

Hooks used: `LedgerUI.Shell`, `LedgerUI.Sidebar` (collapsing menus), `LedgerUI.RightSidebar`,
`LedgerUI.Clock` and `LedgerUI.MonochromeToggle`; dark mode is `theme_toggle/1` and
`theme_script/1` of `LedgerUI.Components.ThemeSwitch`.

## Building blocks

The slot mode is made of the parts of this module, all public function components: the icon rail
(`main_sidebar/1`, `main_sidebar_link/1`, `sidebar_profile/1`, `icon_rail/1`), the panel
(`sidebar_panel/1`, `sidebar_nav/1`, `sidebar_nav_link/1`, `sidebar_nav_group/1`, ...), the minimized
panel (`sidebar_panel_min/1`), `sideblock/1`, `header/1`, the horizontal navigation
(`horizontal_nav_menu/1`), `right_sidebar/1`, the framed menu (`framed_sidebar/1`, `rail_link/1`,
`rail_module/1`, `rail_heading/1`, `rail_workspace/1`, `rail_user/1`, `rail_toggle/1`), `tab_bar/1`,
`page_header/1` (it was `AppShell.page_header/1`) and `monochrome_toggle/1`.

Styled only with Tailwind utilities (no stylesheet of its own). The root keeps `overflow: clip`: a
drawer that slides in over it is clipped, and `clip` (unlike `hidden`) cannot be scrolled by the
focus the drawer takes. The collapsible menus (`framed_sidebar/1`, `Sidebar`) are the `group/side`
of their parts and read `data-collapsed`, which the `LedgerUI.Sidebar` hook sets.

## Preview

`variant="preview"` draws the canvas wireframe of a `layout` instead of the app (the docs and the
showcase use it): `sidebar`, `minimal`, `sideblock`, `horizontal`, `framed` or `rail`. A box with
grey bars for the menu, the top bar and the cards; `loop` animates the menu collapsing.

    <.shell variant="preview" layout="framed" loop />

## Configuration

    config :ledger_ui, :shell, sidebar: :sections, nav: {MyAppWeb.Nav, :items}, footer: :version, version: "v1.4.2"

Attributes always win over the config.

## `<.shell>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"shell"` |  |
| `variant` | `:string` | `"app"` | `app`, `preview` |
| `layout` | `:string` | `"sidebar"` | `sidebar`, `minimal`, `sideblock`, `horizontal`, `framed`, `rail`, `aurora`, `floating`, `midone` - The arrangement of the `:sidebar` slot (`rail` is only a wireframe, drawn as `sidebar`); with `preview`: the wireframe. `aurora`: the Aurora grid `rail \| main \| aside` (the `:rail`, `:tabs` and `:aside` slots; its preview is the `rail` wireframe). `floating`: the icon rail, the sub menu and a floating panel (the `:rail`, `:submenu` and `:aside` slots; its preview is the `rail` wireframe). `midone`: the Midone frame (see "Midone layout" and `menu`; its preview is the `rail` wireframe). |
| `menu` | `:string` | `"side"` | `side`, `top` - `layout="midone"`: where the menu is. `side` (default): the `:sidebar` slot (or the built-in `sidebar/1` of `nav`) beside the page. `top`: the entries of `nav` in one row above the page, with `brand` at the left and the `:topbar` slot at the right. |
| `loop` | `:boolean` | `false` | With `preview`: the menu collapses and expands on its own (the showcase demo). |
| `flat` | `:boolean` | `false` | Data mode: the items of the menu without the column around them. |
| `format` | `:any` | `nil` | Data mode: how the menu is drawn, `sections`, `rail`, `tree` or `nested` (the `format` of `sidebar/1`; it was the `sidebar` attribute). |
| `nav` | `:list` | `nil` |  |
| `current` | `:string` | `nil` |  |
| `brand` | `:map` | `nil` |  |
| `user` | `:map` | `nil` |  |
| `footer` | `:any` | `nil` |  |
| `show_user` | `:boolean` | `nil` |  |
| `version` | `:any` | `nil` |  |
| `match` | `:string` | `"exact"` | `exact`, `prefix` |
| `persist_groups` | `:boolean` | `false` |  |
| `plan` | `:map` | `nil` |  |
| `trial` | `:map` | `nil` |  |
| `rail_extra` | `:list` | `[]` |  |
| `collapsible` | `:boolean` | `true` |  |
| `collapsed` | `:boolean` | `false` | The sidebar starts collapsed (see `sidebar/1`). With `layout="floating"`: the sub menu column (`:submenu`) starts collapsed. The shell carries `data-collapsed` (an empty attribute, absent when expanded) and the column animates its width (`transition-[width,visibility]`, 200ms, `cubic-bezier(.2,.8,.2,1)`, off with `motion-reduce`); collapsed it is `invisible` (out of the tab order) and, below `md`, hidden. The client can toggle it with no round trip: `JS.toggle_attribute({"data-collapsed", ""}, to: "#app")` (`#app` is the `id` of the shell). |
| `full` | `:boolean` | `false` | Full-screen app: no border, radius or shadow, and a minimum height of the viewport (`100vh`) instead of 520px. With `float` the page is a floating card on the desktop and edge to edge below `md` (no space, radius, border or shadow). With `layout="aurora"`, which already floats the page, `full float` only makes it edge to edge below `md`. |
| `float` | `:boolean` | `false` | The floating page (a bordered, rounded card beside the menu); `layout="framed"` implies it. With `full`: the full-screen floating page (see `full` and `float_gap`). |
| `float_gap` | `:string` | `"auto"` | `auto`, `sm`, `md`, `lg`, `xl` - The space around the floating page: `sm` is 8px (`py-2 pr-2`), `md` is 12px (`py-3 pr-3`), `lg` is 16px (`py-4 pr-4`), `xl` is 20px (`py-5 pr-5`, the padding of the Aurora board). Default `auto`: `xl` with `full float` (the board) and `sm` with `float` alone or `layout="framed"`. Only with `float`. There is never space on the left (the menu has its own), and with `full` there is none below `md`. |
| `float_shadow` | `:string` | `"auto"` | `auto`, `xs`, `sm`, `none` - The shadow of the floating page: `xs` (`shadow-xs`, the `0 1px 2px` of the Aurora board), `sm` (`shadow-sm`) or `none`. Default `auto`: `xs` with `full float` (the board) and `sm` with `float` alone or `layout="framed"`. Only with `float`. |
| `aside_mode` | `:string` | `"overlay"` | `overlay`, `push` - The `:aside` slot with a sidebar (not `layout="aurora"`, where it is always a column): `overlay` renders it after the page over the shell (a drawer, a modal), as always; `push` makes it a column on the right from `lg`, and the page gets narrower (below `lg` it is rendered as in `overlay`). With the slot empty nothing is reserved. See `aside_width`. |
| `aside_width` | `:string` | `"440px"` | `aside_mode="push"`: the width of the column, a CSS length (the 440px of the assistant of the Aurora board). It is `--lu-aside-w` on the shell from `lg`, which `bulk_bar` with `offset="auto"` reads. |
| `main_border` | `:string` | `"start"` | `start`, `full` - The border of the page column when it is not a floating card: `start` is the line on its left side (`border-l`), `full` is all four sides. |
| `item_size` | `:string` | `"sm"` | `sm`, `md` - Height of the menu items (the built-in menu): `sm` is 36px, `md` is 38px. |
| `brand_radius` | `:string` | `"default"` | `default`, `lg` - The corners of the brand block of the built-in menu: `lg` is 14px. |
| `active_style` | `:string` | `"raised"` | `raised`, `flat` - The active item of the built-in menu: `raised` (panel, ring, shadow) or `flat` (`bg-selected`, no shadow, no ring). |
| `collapsed_style` | `:string` | `"default"` | `default`, `rail` - The collapsed built-in menu: `default` or `rail` (68px, brand with no box, 40px items, counts as dots, group titles as lines; see `sidebar/1`). |
| `fill` | `:string` | `"screen"` | `screen`, `parent` - How `full` takes its height: `screen` is the viewport (`min-h-screen`); `parent` fills what its parent flex column leaves (`min-h-0 flex-1`), for a page with a banner above the shell. |
| `surface` | `:string` | `"shell"` | `shell`, `page` - The color behind the menu and around a floating page: `shell` (the tinted `bg-shell`) or `page` (the same as the page: `bg-page`, `bg-panel` in the dark theme). |
| `phone` | `:string` | `"default"` | `default`, `topbar` - Below `md`: `topbar` stacks the shell in a column and hides the built-in menu, so only the top bar and the page remain (the menu is then the top bar's). |
| `min_height` | `:string` | `nil` | The minimum height of the shell, a CSS length ("900px", "40rem"). Default: 520px, or the viewport with `full`. |
| `sidebar_open` | `:boolean` | `nil` | The open state of the menu (the `open` / `is-sidebar-open` classes). Default: open for the `sidebar` and `sideblock` layouts. |
| `persist` | `:boolean` | `true` | Keep the open state the user chose (xl and up) in `localStorage["ledger-sidebar"]`. |
| `on_toggle` | `:any` | `nil` | An event name pushed with `%{"id" => id, "open" => boolean}` when the menu opens or closes, or a `Phoenix.LiveView.JS` command. |
| `target` | `:any` | `nil` | The `phx-target` of the `on_toggle` event. |
| `preloader` | `:boolean` | `false` | A spinner over the shell until it mounts. |
| `header_sticky` | `:boolean` | `nil` | The top bar sticks to the top. Default: on in slot mode, off in data mode. |
| `header_blur` | `:boolean` | `nil` | The top bar blurs what scrolls under it. Default: on in slot mode, off in data mode. |
| `tabs_id` | `:string` | `nil` | `layout="aurora"`: the `id` of the `folder_tabs/1` in `:tabs`. Makes the panel its `tabpanel` (`id` `<tabs_id>-panel`). |
| `tab` | `:string` | `nil` | `layout="aurora"`: the id of the active tab (the `active` of the `folder_tabs/1`); the panel is labelled by it. |
| `aside_label` | `:string` | `nil` | `layout="aurora"`: the `aria-label` of the `<aside>` column. |
| `sticky` | `:boolean` | `false` | `layout="aurora"`: only the chrome (the `:rail`, fixed beside the page), for a shell that lives in a sticky LiveView of the root layout; the page is a `shell_main/1`. See "Persistent shell". |
| `panel_padded` | `:boolean` | `true` | `layout="aurora"`: `false` drops the padding of the panel (`p-4 md:p-6`), for a page that draws its own (a page header with its padding, a table edge to edge). `main_class="p-0"` cannot do it: the `md:p-6` of the panel wins in the generated CSS. The radius, the border and the shadow stay; the panel does not clip (add `overflow-hidden` in `main_class` when the content must follow the corners). With `sticky` the panel is the one of `shell_main/1`: set it there. |
| `class` | `:any` | `nil` |  |
| `main_class` | `:any` | `nil` |  |
| `mobile` | `:string` | `"rail"` | `rail`, `none` - `layout="floating"`: below `md` the rail is a row on top (`rail`, as before) or is not drawn (`none`, for an app with its own drawer). |
| `height` | `:string` | `"content"` | `content`, `screen` - `layout="floating"`: `content` (`min-h-dvh`, the page grows with its content) or `screen` (`h-dvh`: the shell fits the viewport and the page, `<main>`, scrolls inside, with the `:status` footer sticky). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:aside>` - Rendered after the page, over the whole shell: a drawer, a modal, a right sidebar (with `aside_mode="push"`, a column from `lg` that narrows the page). With `layout="aurora"`: the right column (440px, a card) with the assistant or the detail.
- `<:banner>` - A strip above the `:topbar`, in the column of the page (an `impersonation_banner/1`, a `connection_banner/1`). Empty, nothing is rendered.
- `<:brand_mark>`
- `<:inner_block>`
- `<:mobile_drawer>`
- `<:overlay>` - `layout="floating"`: content over the shell, out of the flow (a wrapper with `contents`, so it has no box): a floating button of an assistant, a toast area. The app positions it (`fixed`, `absolute`). Without the slot nothing is rendered.
- `<:panel_tab>` - A tab on top of the panel of the page: an `impersonation_banner variant="tab"`. With `layout="aurora"` it rises over the row of the `:topbar`; with `layout="floating"` (where the `:topbar` is inside the page) the page leaves 36px for it. In the other layouts it is a card at the top of the page, and with `:tabs` or `:tabs_end` a card above them. Without the slot the markup is the same as before.
- `<:rail>` - `layout="aurora"` (required there): the `rail/1` (48px, flat). `layout="floating"` (required there): the 64px icon rail (`main_sidebar/1`).
- `<:sidebar>` - Slot mode: your own menu (the main sidebar and its panel, the sideblock...). With it `nav` and `format` are ignored. With `layout="aurora"`: the card column of 240px beside the rail, a `sidebar format="card"` (from `md`; below it the rail bar is the navigation).
- `<:sidebar_footer>`
- `<:status>` - `layout="floating"`: a footer of the page, inside `shell-main`: sticky at the bottom (`sticky bottom-0 mt-auto`) so it stays in view when the page scrolls (see `height`). A status bar, shortcuts. Without the slot nothing is rendered.
- `<:submenu>` - `layout="floating"`: the 236px column beside the rail (a `sub_nav/1` or a `sidebar_panel/1`, with the user at the foot). Empty, no column.
- `<:tab_bar>` - A bottom bar of tabs for phones: a `tab_bar/1`.
- `<:tabs>` - `layout="aurora"`: a `folder_tabs/1` without `:content`, at the top of the panel (which loses its top-left corner).
- `<:tabs_end>` - `layout="aurora"`: tools on the same row as `:tabs` (breadcrumb, search, bell, theme), against the right edge of the panel. From `md` the tabs take what is left (`min-w-0`, scrolling sideways when they do not fit) and the tools never shrink (`shrink-0`), centred on the height of the row. Below `md` the tools go to a row of their own above the tabs, right-aligned, and wrap (the tabs keep their horizontal scroll and stay on the panel); the DOM order is the tabs, then the tools. Without `:tabs` it is a right-aligned row above the panel. Without the slot the markup is the same as before.
- `<:topbar>` - The row at the top of the page: a `navbar/1` or `header/1`. With `layout="aurora"`: above the tabs, in the column of the panel.

## `<.shell_main>`

The page of a persistent shell: the panel of `layout="aurora"` without the chrome.

With the shell in a sticky LiveView (`shell layout="aurora" sticky`, see "Persistent shell" in the
module doc) every page renders only this. It draws the same grid as the Aurora shell (`bg-app`,
gap 16, padding 20) with the first column left empty for the fixed rail, and the same `<main>`
(`data-part="shell-main"`), tabs, panel and `:aside`.

    <.shell_main id="page" rail="compact" focus_on_patch scroll_memory>
      <h1 data-lu-page-title>Contacts</h1>
      ...
    </.shell_main>

  * `rail`: the `variant` of the `rail/1` of the shell. `expanded` (the default) leaves 232px, and
    64px while the rail is collapsed (`data-collapsed` on `<html>`); `compact` leaves 64px. The
    column is `--lu-rail-w`: for another menu set it on an ancestor (and `--lu-rail-collapsed-w`).
    The change is animated on the grid (`grid-template-columns`, 200ms), never on a `width`.
  * `focus_on_patch`: after a navigation or a patch (never on the first load) the hook
    `LedgerUI.FocusOnPatch` moves the focus to the title of the page, `[data-lu-page-title]` (or
    the first `h1`), and without one to the panel, so a screen reader starts at the new content
    and not at the `<body>`. The panel gets `tabindex="-1"`.
  * `scroll_memory`: the hook `LedgerUI.ScrollMemory` keeps the scroll of the page and of the
    panel per `location.pathname` in `sessionStorage` and gives it back when the route comes
    back (link, back and forward, reload).
  * `contain` (on by default): `contain: layout paint` on the `<main>`. What is `position: fixed`
    inside it is placed and clipped by it, so a `modal/1` or a `drawer/1` written inside goes with
    `portal` (or after `</.shell_main>`). `contain={false}` turns it off.
  * `:topbar`, `:tabs` (with `tabs_id` and `tab`), `:tabs_end`, `:aside` (with `aside_label`),
    `class`, `main_class` and `panel_padded`: as in `shell layout="aurora"`. With a sticky shell
    the panel is drawn here, so `panel_padded={false}` goes on each `shell_main/1` (per page),
    not on the `shell sticky`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"shell-main"` | The `<main>` is `<id>-main` and the panel `<id>-panel` (or `<tabs_id>-panel`). |
| `rail` | `:string` | `"expanded"` | `expanded`, `compact` - The `variant` of the `rail/1` of the shell: the width left for it (232px or 64px). |
| `focus_on_patch` | `:boolean` | `false` | After a navigation or a patch, focus the page title (`[data-lu-page-title]`, the first `h1`, or the panel). |
| `scroll_memory` | `:boolean` | `false` | Keep and restore the scroll per route (`LedgerUI.ScrollMemory`, `sessionStorage`). |
| `contain` | `:boolean` | `true` | `contain: layout paint` on the `<main>`; fixed overlays written inside need `portal`. |
| `tabs_id` | `:string` | `nil` | The `id` of the `folder_tabs/1` in `:tabs`; makes the panel its `tabpanel`. |
| `tab` | `:string` | `nil` | The id of the active tab; the panel is labelled by it. |
| `aside_label` | `:string` | `nil` | The `aria-label` of the `<aside>` column. |
| `class` | `:any` | `nil` |  |
| `main_class` | `:any` | `nil` | Classes of the panel. |
| `panel_padded` | `:boolean` | `true` | `false` drops the padding of the panel (`p-4 md:p-6`), for a page that draws its own; as in `shell layout="aurora"`. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:aside>` - The right column (440px, a card) from `lg`; below it, under the panel.
- `<:banner>` - A strip above the `:topbar` (an `impersonation_banner/1`).
- `<:inner_block>` (required)
- `<:panel_tab>` - A tab on top of the panel of the page: an `impersonation_banner variant="tab"`. As in `shell layout="aurora"`; with it the `<main>` has no `contain`. Without the slot the markup is the same as before.
- `<:tabs>` - A `folder_tabs/1` without `:content`, at the top of the panel.
- `<:tabs_end>` - Tools on the same row as `:tabs`, against the right edge; below `md` a row of their own above the tabs. As in `shell layout="aurora"`.
- `<:topbar>` - A row above the tabs, in the column of the panel.

## `<.main_sidebar>`

The main sidebar: the icon rail with the logo, the section links and the bottom links.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"main-sidebar"` |  |
| `current` | `:any` | `nil` | The current path (matched against each item's link), or an item's `name`. |
| `centered` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |
| `active_link` | `:boolean` | `false` | Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match` of each item; needs an `id`. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:bottom>`
- `<:item>` - attrs: `href`, `navigate`, `patch`, `match`, `label`, `icon`, `name`, `active`, `class`, `style`, `count`, `count_tone`, `id`, `tip`
- `<:logo>` - attrs: `href`, `navigate`, `patch`, `src`, `alt`

## `<.main_sidebar_link>`

One icon link of the main sidebar.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` | The tooltip and the accessible name. |
| `active` | `:boolean` | `false` |  |
| `current` | `:string` | `nil` |  |
| `count` | `:any` | `nil` | A counter badge on the corner of the button. |
| `count_tone` | `:string` | `"neg"` | `neg`, `warn` - The color of the counter. |
| `match` | `:string` | `nil` | The path (prefix) that makes the link active on the client. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `replace`.

Slots:

- `<:inner_block>` (required)

## `<.sidebar_profile>`

The avatar at the bottom of the main sidebar and the profile box it opens on its right.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `src` (required) | `:string` |  |  |
| `alt` | `:string` | `nil` |  |
| `name` (required) | `:string` |  |  |
| `subtitle` | `:string` | `nil` |  |
| `status` | `:string` | `"success"` | `nil`, ``, `success`, `warning`, `error`, `info`, `neutral` |
| `href` | `:string` | `nil` |  |
| `navigate` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>`
- `<:item>` - attrs: `href`, `navigate`, `patch`, `method`, `color`, `title`, `description`

## `<.sidebar_panel>`

The sidebar panel next to the main sidebar: its title and the scrolling body.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` | The heading. Without it (and without `:header_action`) there is no header at all. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:header_action>` - A control beside the title (a button that collapses the sub menu). With it the header is a row (`data-part="sidebar-panel-header"`) with the title at the start and the action at the end; without it the title is rendered as before.
- `<:inner_block>` (required)

## `<.sidebar_nav>`

A list of the sidebar panel (or the sideblock).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `active_link` | `:boolean` | `false` | Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match` of each link; needs an `id`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.sidebar_nav_link>`

A plain link of the sidebar panel, active with `active` or when its path is `current`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `active` | `:boolean` | `false` |  |
| `current` | `:string` | `nil` |  |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` - The active link takes the soft fill and the ink of this color (default: the selected look). |
| `match` | `:string` | `nil` | The path (prefix) that makes the link active on the client. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `replace`.

Slots:

- `<:count>` - The count (or the key hint) at the end of the link.
- `<:inner_block>` (required)

## `<.sidebar_nav_count>`

The count (or the key hint) at the end of a link of the sidebar panel (`<:count>` of `sidebar_nav_link/1` renders it).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.sidebar_nav_heading>`

The title over a group of links of the sidebar panel, with no toggle (`sidebar_nav_group/1` is the collapsible one).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `icon` | `:string` | `nil` | A small icon before the title (`chevron-down`, as in a group). |
| `upper` | `:boolean` | `false` | Mono caps, as the heading of the rail. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.sidebar_nav_group>`

A collapsible group of the sidebar panel. It opens when one of its items is active (or with `open`).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` | Defaults to `sidebar-group-<label>`. |
| `label` (required) | `:string` |  |  |
| `open` | `:boolean` | `nil` |  |
| `name` | `:string` | `"sidebar-nav"` | Groups with the same name open one at a time. |
| `current` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:item>` (required) - attrs: `href`, `navigate`, `patch`, `active`

## `<.sidebar_nav_divider>`

The line between the lists of the sidebar panel.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

## `<.sidebar_panel_min>`

The minimized sidebar panel (`layout="minimal"`): a header, the icon links and a footer.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>`
- `<:header>`
- `<:inner_block>` (required)

## `<.sidebar_min_group>`

A list of icon links of the minimized panel.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Slots:

- `<:inner_block>` (required)

## `<.sidebar_min_link>`

An icon link of the minimized panel. The active one is a panel with a line ring.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` |  |
| `color` | `:string` | `"neutral"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `active` | `:boolean` | `false` |  |
| `current` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `replace`.

Slots:

- `<:inner_block>` (required)

## `<.sidebar_min_divider>`

The line between the lists of the minimized panel.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

## `<.sideblock>`

The sideblock (`layout="sideblock"`): one wide sidebar with the logo and the navigation.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)
- `<:logo>` - attrs: `href`, `navigate`, `patch`, `src`, `alt`

## `<.header>`

The header: the animated sidebar toggle, the search bar, the dark mode and monochrome toggles, the
notifications, the right sidebar toggle and a profile slot. With a `:nav` slot it is the
horizontal navigation header: the `:brand` and the navigation row below.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"app-header"` |  |
| `toggle` | `:boolean` | `true` |  |
| `search` | `:boolean` | `true` |  |
| `search_placeholder` | `:string` | `nil` |  |
| `search_input` | `:map` | `%{}` |  |
| `theme_toggle` | `:boolean` | `true` |  |
| `monochrome_toggle` | `:boolean` | `true` |  |
| `right_sidebar` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:brand>` - attrs: `href`, `navigate`, `src`, `label`
- `<:mobile_search>`
- `<:nav>`
- `<:notifications>` - attrs: `dot`, `label`
- `<:profile>`
- `<:search_results>`
- `<:start>`

## `<.sidebar_toggle>`

The animated hamburger: three bars that turn into an arrow while the sidebar is open.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.horizontal_nav_menu>`

A dropdown of the horizontal navigation: an icon and a label, and a box of links.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `label` (required) | `:string` |  |  |
| `active` | `:boolean` | `false` |  |
| `current` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:icon>`
- `<:inner_block>`
- `<:item>` - attrs: `href`, `navigate`, `patch`, `active`

## `<.horizontal_nav_link>`

A link of a horizontal navigation box. A click closes the box.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `active` | `:boolean` | `false` |  |
| `current` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `replace`.

Slots:

- `<:inner_block>` (required)

## `<.horizontal_nav_divider>`

The line between the links of a horizontal navigation box.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

## `<.right_sidebar>`

A drawer from the right with an overlay, a top row (`:title` and the close button), the content and
a `:footer`. Opened with `open`, `right_sidebar_toggle/1` or `LedgerUI.open/close/toggle(id)`; Esc,
the overlay and the close button close it.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `persist_tab` | `:boolean` | `false` |  |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>`
- `<:inner_block>`
- `<:title>`

## `<.right_sidebar_toggle>`

The header button that toggles a `right_sidebar/1`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `target` (required) | `:string` |  |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.framed_sidebar>`

The menu of the framed shell: the brand, an optional workspace and search, the navigation
(`rail_link/1`, `rail_module/1`) and the bottom items. It collapses to a rail of icons (the
names, headings and the workspace go away, badges become dots) and the choice is kept in
`localStorage`. Below 768px it is a top bar with a hamburger.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `collapsed` | `:boolean` | `false` |  |
| `collapsed_width` | `:integer` | `nil` | The width of the collapsed rail in px (default 60). Sets `--lu-rail-collapsed` on the menu; the variable can also be set in CSS. |
| `persist` | `:boolean` | `true` |  |
| `on_collapse` | `:string` | `nil` | An event name pushed with `%{"id", "collapsed"}` (a `%JS{}` raises). |
| `shortcut` | `:string` | `"b"` |  |
| `target` | `:any` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `mobile_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:bottom>`
- `<:brand>`
- `<:inner_block>` (required)
- `<:search>` - attrs: `id`, `class`, `title`, `aria-label`, `phx-click`, `phx-target`
- `<:wordmark>`
- `<:workspace>`

## `<.tab_bar>`

A phone's bottom bar of tabs: one icon per section, the current one in the accent color.

The current tab is marked by the server (`current` against the link, or `active`). In a bar that
lives in a sticky LiveView use `active_link` and give each tab a `match_path` (#105): the client
(`LedgerUI.ActiveLink`) marks the tab of the path and the bar is not sent again when the route
changes. `match_path` is not `match`, which is how `current` is compared on the server
(`exact` or `prefix`).

    <.tab_bar id="bar" active_link>
      <:tab navigate={~p"/items"} match_path="/items" label="Items"><.icon name="box" /></:tab>
      <:tab navigate={~p"/orders"} match_path="/orders" label="Orders"><.icon name="cart" /></:tab>
    </.tab_bar>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` |  |
| `current` | `:string` | `nil` |  |
| `variant` | `:string` | `"default"` | `default`, `canvas` |
| `active_style` | `:string` | `"accent"` | `accent`, `ink` - The current tab: in the `accent` color, or in `ink` and semibold. |
| `size` | `:string` | `"md"` | `md`, `lg` - `lg`: the bar of the phone boards, with the home-indicator room under it (`pb-5`), a translucent blurred panel and 8px of padding around each tab. |
| `match` | `:string` | `"exact"` | `exact`, `prefix` |
| `active_link` | `:boolean` | `false` | Marks the active tab on the client (`LedgerUI.ActiveLink`) from the `match_path` of each tab: the bar is not sent again when the route changes. Needs an `id`; the server marking (`current`, `active`) is left as given. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:tab>` (required) - attrs: `href`, `navigate`, `patch`, `label`, `active`, `class`, `match`, `match_path`

## `<.rail_toggle>`

A button that collapses and expands the `framed_sidebar/1` with that id, from anywhere.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `for` (required) | `:string` |  | The id of the `framed_sidebar/1`. |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## `<.rail_link>`

A page of the framed menu: the icon, the label, an optional badge and a tooltip for the rail.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `badge` | `:string` | `nil` |  |
| `variant` | `:string` | `"default"` | `default`, `sub` |
| `active` | `:boolean` | `false` |  |
| `current` | `:string` | `nil` |  |
| `match` | `:string` | `nil` | The path (prefix) that makes the link active on the client. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `replace`.

Slots:

- `<:inner_block>` - The icon (optional in the `sub` variant).
- `<:trailing>` - Right-aligned content (a `kbd` hint...); hidden when the rail collapses.

## `<.rail_heading>`

A small uppercase title over a group of `rail_link/1`s; hidden in the rail. `mono` (default) or `sans`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"mono"` | `mono`, `sans` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.rail_module>`

A module of the framed menu: a button that opens the pages under it.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `label` (required) | `:string` |  |  |
| `badge` | `:string` | `nil` |  |
| `open` | `:boolean` | `nil` |  |
| `current` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:icon>` (required)
- `<:item>` (required) - attrs: `navigate`, `patch`, `href`, `active`, `badge`, `match`

## `<.rail_workspace>`

The workspace switcher under the brand of the framed menu. It is a button: `phx-click` opens your list.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  |  |
| `subtitle` | `:string` | `nil` |  |
| `initials` | `:string` | `nil` |  |
| `bare` | `:boolean` | `false` | No margin under the box (for use outside of the menu). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## `<.rail_user>`

The person at the bottom of the framed menu: their picture and, outside the rail, their name.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  |  |
| `subtitle` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.page_header>`

The title of a page. `variant="inline"` is the row: title (with the breadcrumb above it), a
description and the `:actions` at the right, then the `:tabs`. `variant="page"` is the framed
shell's title block: a top row (the `:leading` slot, the crumbs, the clock and the bell) or a
`back` link, the badge, the title with a context line and the actions, and the tabs.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` | The title text. Or give the `:title` slot. |
| `title_class` | `:any` | `nil` | Classes of the `h1` (e.g. an `animate-[…]` utility for the canvas). |
| `variant` | `:string` | `"inline"` | `inline`, `page` |
| `eyebrow` | `:string` | `nil` | A small mono caption above the title (e.g. `SISTEMAS · NXP`), with an optional state dot. |
| `eyebrow_dot` | `:string` | `nil` | `nil`, `neutral`, `success`, `warning`, `error`, `info`, `accent` - Colour of the dot before the `eyebrow`; `nil` draws no dot. |
| `title_size` | `:string` | `"default"` | `default`, `display` - `default` is the 22px / 600 title of the Panelo board (`-0.025em`); `display` is the 30px display title (`text-[30px] leading-9`). |
| `count` | `:any` | `nil` | A number (or a short text) beside the title, 22px regular `muted` (`Tarefas 12`). Only with the heading (`show_heading`). |
| `padded` | `:boolean` | `false` | The header draws its own side padding (`px-7`, and `density` sets the top one). The default is `false`: the header sits in the panel of `shell layout="aurora"`, which already has the padding of the Panelo board. |
| `show_heading` | `:boolean` | `true` | `false` does not render the `h1` (the title, the `:heading` slot and the inline badge); the crumbs, description and actions stay. |
| `density` | `:string` | `"default"` | `default`, `compact` - With `padded`, the top padding: `default` is 26px (`pt-[26px]`), `compact` is 24px (`pt-6`). |
| `description` | `:string` | `nil` |  |
| `back` | `:string` | `nil` |  |
| `back_label` | `:string` | `nil` |  |
| `badge_position` | `:string` | `"above"` | `above`, `inline` |
| `clock` | `:boolean` | `false` |  |
| `locale` | `:string` | `nil` |  |
| `bell` | `:boolean` | `false` |  |
| `bell_label` | `:string` | `nil` |  |
| `on_bell` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:badge>`
- `<:crumb>` - attrs: `href`, `navigate`, `patch`
- `<:heading>` - The content of the `h1` with markup, instead of `title`.
- `<:icon>`
- `<:inner_block>`
- `<:leading>`
- `<:notifications>`
- `<:subtitle>` - A description with markup, instead of `description`.
- `<:tabs>`

## `<.monochrome_toggle>`

The monochrome mode: the palette button of the header or a switch. It toggles `is-monochrome` on `<body>`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"monochrome-toggle"` |  |
| `variant` | `:string` | `"button"` | `button`, `switch` |
| `on_change` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## `<.icon_rail>`

Same as `main_sidebar/1` (same attributes and slots), under the name the design vitrine uses.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"main-sidebar"` |  |
| `current` | `:any` | `nil` | The current path (matched against each item's link), or an item's `name`. |
| `centered` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |
| `active_link` | `:boolean` | `false` | Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match` of each item; needs an `id`. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:bottom>`
- `<:item>` - attrs: `href`, `navigate`, `patch`, `match`, `label`, `icon`, `name`, `active`, `class`, `style`
- `<:logo>` - attrs: `href`, `navigate`, `patch`, `src`, `alt`

## `<.sub_nav>`

The sub navigation next to the icon rail: a title and groups of links that open and close.

    <.sub_nav title="Cases">
      <:group label="Status">
        <.sidebar_nav_link navigate={~p"/cases/open"}>Open</.sidebar_nav_link>
      </:group>
    </.sub_nav>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` (required) | `:string` |  |  |
| `loop` | `:boolean` | `false` | The canvas loop: the first group closes and opens again, forever. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:group>` - attrs: `label` (required), `open` - A collapsible group under the title: a caption and the links.
- `<:inner_block>` - What goes before the groups.

## Implement / change

- Source: `lib/ledger_ui/components/shell.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/shell_floating_test.exs`
  - `test/ledger_ui/components/shell_parts_test.exs`
  - `test/ledger_ui/components/shell_test.exs`
  - `test/ledger_ui/components/sidebar_test.exs`
  - `test/ledger_ui/js_hidden_attr_test.exs`
  - `test/ledger_ui/vitrine_api_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/active_link.js`
  - `priv/static/ledger_ui/hooks/clock.js`
  - `priv/static/ledger_ui/hooks/focus_on_patch.js`
  - `priv/static/ledger_ui/hooks/monochrome_toggle.js`
  - `priv/static/ledger_ui/hooks/right_sidebar.js`
  - `priv/static/ledger_ui/hooks/scroll_bar.js`
  - `priv/static/ledger_ui/hooks/scroll_memory.js`
  - `priv/static/ledger_ui/hooks/shell.js`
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
