defmodule LedgerUI.Components.Shell do
  @moduledoc """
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
        ~H\"""
        <.shell layout="aurora" sticky>
          <:rail>
            <.rail id="rail" variant="expanded" current={@current_path}>
              <:item path="/" icon="home" label="Overview" />
              <:item path="/contatos" icon="users" label="Contacts" />
            </.rail>
          </:rail>
        </.shell>
        \"""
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
  """
  use LedgerUI.Component

  # #119: `on_collapse` (`framed_sidebar`) is read by the `LedgerUI.Sidebar` hook as an event name.
  @ledger_ui_event_guard true

  alias LedgerUI.Components.Dropdown
  alias LedgerUI.Components.Tooltip
  import LedgerUI.Components.Avatar, only: [avatar: 1]
  import LedgerUI.Components.ThemeSwitch, only: [theme_toggle: 1]
  import LedgerUI.Components.Tooltip, only: [tip: 1]

  ## The frame

  @layouts ~w(sidebar minimal sideblock horizontal framed rail aurora floating midone)

  # `layout="aurora"`: the width of the rail column. The shell knows it from the `rail/1` it holds:
  # 64px for `compact`, 232px for `expanded`, and 64px again while `expanded` is collapsed
  # (`data-collapsed` on an ancestor, `<html>` by convention). The three cases exclude each other,
  # so no rule depends on the order of the classes. Anything else in `:rail` leaves the variable
  # alone (`auto`, or what an ancestor sets).
  @aurora_rail_w "has-[>[data-part=shell-rail]_[data-part=rail][data-variant=compact]]:[--lu-rail-w:48px] " <>
                   "not-in-data-[collapsed]:has-[>[data-part=shell-rail]_[data-part=rail][data-variant=expanded]]:[--lu-rail-w:232px] " <>
                   "in-data-[collapsed]:has-[>[data-part=shell-rail]_[data-part=rail][data-variant=expanded]]:[--lu-rail-w:var(--lu-rail-collapsed-w,48px)]"
  # The navigation card of the Panelo site: ONE card (radius 18, `line-card` ring, `shadow-xs`) holding the 52px rail
  # (a `border-e`, ink at 2.5%) and the 220px panel of the `:sidebar`; 272px in all. Below `md` the rail is the
  # bottom bar and the card is gone (`contents`). The card of `sidebar format="card"` loses its own chrome inside.
  @aurora_nav "flex min-h-0 min-w-0 max-md:contents md:sticky md:top-2.5 md:h-[calc(100dvh-1.25rem)] md:overflow-hidden md:rounded-[18px] md:bg-panel md:shadow-xs md:ring-1 md:ring-line-card/70"
  @aurora_nav_rail "max-md:contents md:w-[52px] md:flex-none md:border-e md:border-line-card/70 md:bg-ink/[2.5%] md:[&_[data-part=rail]]:w-full"
  @aurora_nav_side "flex min-h-0 min-w-0 flex-col max-md:hidden md:w-[220px] md:flex-none md:[&_[data-lu-format=card]]:rounded-none! md:[&_[data-lu-format=card]]:border-0! md:[&_[data-lu-format=card]]:bg-transparent!"
  @aurora_panel "min-w-0 flex-1 rounded-lg bg-page px-4 py-5 md:px-6 md:py-7 dark:bg-panel"
  @aurora_panel_flush "min-w-0 flex-1 rounded-lg bg-page dark:bg-panel"

  @aurora_cols_motion "md:transition-[grid-template-columns] md:duration-200 md:ease-[cubic-bezier(.2,.8,.2,1)] motion-reduce:transition-none"

  attr :id, :string, default: "shell"
  attr :variant, :string, default: "app", values: ~w(app preview)

  attr :layout, :string,
    default: "sidebar",
    values: @layouts,
    doc:
      "The arrangement of the `:sidebar` slot (`rail` is only a wireframe, drawn as `sidebar`); with `preview`: the wireframe. `aurora`: the Aurora grid `rail | main | aside` (the `:rail`, `:tabs` and `:aside` slots; its preview is the `rail` wireframe). `floating`: the icon rail, the sub menu and a floating panel (the `:rail`, `:submenu` and `:aside` slots; its preview is the `rail` wireframe). `midone`: the Midone frame (see \"Midone layout\" and `menu`; its preview is the `rail` wireframe)."

  attr :menu, :string,
    default: "side",
    values: ~w(side top),
    doc:
      "`layout=\"midone\"`: where the menu is. `side` (default): the `:sidebar` slot (or the built-in `sidebar/1` of `nav`) beside the page. `top`: the entries of `nav` in one row above the page, with `brand` at the left and the `:topbar` slot at the right."

  attr :loop, :boolean,
    default: false,
    doc: "With `preview`: the menu collapses and expands on its own (the showcase demo)."

  attr :flat, :boolean,
    default: false,
    doc: "Data mode: the items of the menu without the column around them."

  attr :format, :any,
    default: nil,
    doc:
      "Data mode: how the menu is drawn, `sections`, `rail`, `tree` or `nested` (the `format` of `sidebar/1`; it was the `sidebar` attribute)."

  attr :nav, :list, default: nil
  attr :current, :string, default: nil
  attr :brand, :map, default: nil
  attr :user, :map, default: nil
  attr :footer, :any, default: nil
  attr :show_user, :boolean, default: nil
  attr :version, :any, default: nil
  attr :match, :string, default: "exact", values: ~w(exact prefix)
  attr :persist_groups, :boolean, default: false
  attr :plan, :map, default: nil
  attr :trial, :map, default: nil
  attr :rail_extra, :list, default: []
  attr :collapsible, :boolean, default: true

  attr :collapsed, :boolean,
    default: false,
    doc:
      "The sidebar starts collapsed (see `sidebar/1`). With `layout=\"floating\"`: the sub menu column (`:submenu`) starts collapsed. The shell carries `data-collapsed` (an empty attribute, absent when expanded) and the column animates its width (`transition-[width,visibility]`, 200ms, `cubic-bezier(.2,.8,.2,1)`, off with `motion-reduce`); collapsed it is `invisible` (out of the tab order) and, below `md`, hidden. The client can toggle it with no round trip: `JS.toggle_attribute({\"data-collapsed\", \"\"}, to: \"#app\")` (`#app` is the `id` of the shell)."

  attr :full, :boolean,
    default: false,
    doc:
      "Full-screen app: no border, radius or shadow, and a minimum height of the viewport (`100vh`) instead of 520px. With `float` the page is a floating card on the desktop and edge to edge below `md` (no space, radius, border or shadow). With `layout=\"aurora\"`, which already floats the page, `full float` only makes it edge to edge below `md`."

  attr :float, :boolean,
    default: false,
    doc:
      "The floating page (a bordered, rounded card beside the menu); `layout=\"framed\"` implies it. With `full`: the full-screen floating page (see `full` and `float_gap`)."

  attr :float_gap, :string,
    default: "auto",
    values: ~w(auto sm md lg xl),
    doc:
      "The space around the floating page: `sm` is 8px (`py-2 pr-2`), `md` is 12px (`py-3 pr-3`), `lg` is 16px (`py-4 pr-4`), `xl` is 20px (`py-5 pr-5`, the padding of the Aurora board). Default `auto`: `xl` with `full float` (the board) and `sm` with `float` alone or `layout=\"framed\"`. Only with `float`. There is never space on the left (the menu has its own), and with `full` there is none below `md`."

  attr :float_shadow, :string,
    default: "auto",
    values: ~w(auto xs sm none),
    doc:
      "The shadow of the floating page: `xs` (`shadow-xs`, the `0 1px 2px` of the Aurora board), `sm` (`shadow-sm`) or `none`. Default `auto`: `xs` with `full float` (the board) and `sm` with `float` alone or `layout=\"framed\"`. Only with `float`."

  attr :aside_mode, :string,
    default: "overlay",
    values: ~w(overlay push),
    doc:
      "The `:aside` slot with a sidebar (not `layout=\"aurora\"`, where it is always a column): `overlay` renders it after the page over the shell (a drawer, a modal), as always; `push` makes it a column on the right from `lg`, and the page gets narrower (below `lg` it is rendered as in `overlay`). With the slot empty nothing is reserved. See `aside_width`."

  attr :aside_width, :string,
    default: "440px",
    doc:
      "`aside_mode=\"push\"`: the width of the column, a CSS length (the 440px of the assistant of the Aurora board). It is `--lu-aside-w` on the shell from `lg`, which `bulk_bar` with `offset=\"auto\"` reads."

  attr :main_border, :string,
    default: "start",
    values: ~w(start full),
    doc:
      "The border of the page column when it is not a floating card: `start` is the line on its left side (`border-l`), `full` is all four sides."

  attr :item_size, :string,
    default: "sm",
    values: ~w(sm md),
    doc: "Height of the menu items (the built-in menu): `sm` is 36px, `md` is 38px."

  attr :brand_radius, :string,
    default: "default",
    values: ~w(default lg),
    doc: "The corners of the brand block of the built-in menu: `lg` is 14px."

  attr :active_style, :string,
    default: "raised",
    values: ~w(raised flat),
    doc:
      "The active item of the built-in menu: `raised` (panel, ring, shadow) or `flat` (`bg-selected`, no shadow, no ring)."

  attr :collapsed_style, :string,
    default: "default",
    values: ~w(default rail),
    doc:
      "The collapsed built-in menu: `default` or `rail` (68px, brand with no box, 40px items, counts as dots, group titles as lines; see `sidebar/1`)."

  attr :fill, :string,
    default: "screen",
    values: ~w(screen parent),
    doc:
      "How `full` takes its height: `screen` is the viewport (`min-h-screen`); `parent` fills what its parent flex column leaves (`min-h-0 flex-1`), for a page with a banner above the shell."

  attr :surface, :string,
    default: "shell",
    values: ~w(shell page),
    doc:
      "The color behind the menu and around a floating page: `shell` (the tinted `bg-shell`) or `page` (the same as the page: `bg-page`, `bg-panel` in the dark theme)."

  attr :phone, :string,
    default: "default",
    values: ~w(default topbar),
    doc:
      "Below `md`: `topbar` stacks the shell in a column and hides the built-in menu, so only the top bar and the page remain (the menu is then the top bar's)."

  attr :min_height, :string,
    default: nil,
    doc:
      ~s|The minimum height of the shell, a CSS length ("900px", "40rem"). Default: 520px, or the viewport with `full`.|

  attr :sidebar_open, :boolean,
    default: nil,
    doc:
      "The open state of the menu (the `open` / `is-sidebar-open` classes). Default: open for the `sidebar` and `sideblock` layouts."

  attr :persist, :boolean,
    default: true,
    doc: "Keep the open state the user chose (xl and up) in `localStorage[\"ledger-sidebar\"]`."

  attr :on_toggle, :any,
    default: nil,
    doc:
      "An event name pushed with `%{\"id\" => id, \"open\" => boolean}` when the menu opens or closes, or a `Phoenix.LiveView.JS` command."

  attr :target, :any, default: nil, doc: "The `phx-target` of the `on_toggle` event."
  attr :preloader, :boolean, default: false, doc: "A spinner over the shell until it mounts."

  attr :header_sticky, :boolean,
    default: nil,
    doc: "The top bar sticks to the top. Default: on in slot mode, off in data mode."

  attr :header_blur, :boolean,
    default: nil,
    doc: "The top bar blurs what scrolls under it. Default: on in slot mode, off in data mode."

  attr :tabs_id, :string,
    default: nil,
    doc:
      "`layout=\"aurora\"`: the `id` of the `folder_tabs/1` in `:tabs`. Makes the panel its `tabpanel` (`id` `<tabs_id>-panel`)."

  attr :tab, :string,
    default: nil,
    doc:
      "`layout=\"aurora\"`: the id of the active tab (the `active` of the `folder_tabs/1`); the panel is labelled by it."

  attr :aside_label, :string,
    default: nil,
    doc: "`layout=\"aurora\"`: the `aria-label` of the `<aside>` column."

  attr :sticky, :boolean,
    default: false,
    doc:
      "`layout=\"aurora\"`: only the chrome (the `:rail`, fixed beside the page), for a shell that lives in a sticky LiveView of the root layout; the page is a `shell_main/1`. See \"Persistent shell\"."

  attr :panel_padded, :boolean,
    default: true,
    doc:
      "`layout=\"aurora\"`: `false` drops the padding of the panel (`p-4 md:p-6`), for a page that draws its own (a page header with its padding, a table edge to edge). `main_class=\"p-0\"` cannot do it: the `md:p-6` of the panel wins in the generated CSS. The radius, the border and the shadow stay; the panel does not clip (add `overflow-hidden` in `main_class` when the content must follow the corners). With `sticky` the panel is the one of `shell_main/1`: set it there."

  attr :class, :any, default: nil
  attr :main_class, :any, default: nil
  attr :rest, :global

  slot :aside,
    doc:
      "Rendered after the page, over the whole shell: a drawer, a modal, a right sidebar (with `aside_mode=\"push\"`, a column from `lg` that narrows the page). With `layout=\"aurora\"`: the right column (440px, a card) with the assistant or the detail."

  slot :rail,
    doc:
      "`layout=\"aurora\"` (required there): the `rail/1` (48px, flat). `layout=\"floating\"` (required there): the 64px icon rail (`main_sidebar/1`)."

  slot :submenu,
    doc:
      "`layout=\"floating\"`: the 236px column beside the rail (a `sub_nav/1` or a `sidebar_panel/1`, with the user at the foot). Empty, no column."

  slot :tabs,
    doc:
      "`layout=\"aurora\"`: a `folder_tabs/1` without `:content`, at the top of the panel (which loses its top-left corner)."

  slot :tabs_end,
    doc:
      "`layout=\"aurora\"`: tools on the same row as `:tabs` (breadcrumb, search, bell, theme), against the right edge of the panel. From `md` the tabs take what is left (`min-w-0`, scrolling sideways when they do not fit) and the tools never shrink (`shrink-0`), centred on the height of the row. Below `md` the tools go to a row of their own above the tabs, right-aligned, and wrap (the tabs keep their horizontal scroll and stay on the panel); the DOM order is the tabs, then the tools. Without `:tabs` it is a right-aligned row above the panel. Without the slot the markup is the same as before."

  slot :brand_mark
  slot :inner_block
  slot :mobile_drawer

  slot :sidebar,
    doc:
      "Slot mode: your own menu (the main sidebar and its panel, the sideblock...). With it `nav` and `format` are ignored. With `layout=\"aurora\"`: the card column of 240px beside the rail, a `sidebar format=\"card\"` (from `md`; below it the rail bar is the navigation)."

  slot :sidebar_footer
  slot :tab_bar, doc: "A bottom bar of tabs for phones: a `tab_bar/1`."

  slot :topbar,
    doc:
      "The row at the top of the page: a `navbar/1` or `header/1`. With `layout=\"aurora\"`: above the tabs, in the column of the panel."

  slot :banner,
    doc:
      "A strip above the `:topbar`, in the column of the page (an `impersonation_banner/1`, a `connection_banner/1`). Empty, nothing is rendered."

  slot :panel_tab,
    doc:
      "A tab on top of the panel of the page: an `impersonation_banner variant=\"tab\"`. With `layout=\"aurora\"` it rises over the row of the `:topbar`; with `layout=\"floating\"` (where the `:topbar` is inside the page) the page leaves 36px for it. In the other layouts it is a card at the top of the page, and with `:tabs` or `:tabs_end` a card above them. Without the slot the markup is the same as before."

  slot :status,
    doc:
      "`layout=\"floating\"`: a footer of the page, inside `shell-main`: sticky at the bottom (`sticky bottom-0 mt-auto`) so it stays in view when the page scrolls (see `height`). A status bar, shortcuts. Without the slot nothing is rendered."

  slot :overlay,
    doc:
      "`layout=\"floating\"`: content over the shell, out of the flow (a wrapper with `contents`, so it has no box): a floating button of an assistant, a toast area. The app positions it (`fixed`, `absolute`). Without the slot nothing is rendered."

  attr :mobile, :string,
    default: "rail",
    values: ~w(rail none),
    doc:
      "`layout=\"floating\"`: below `md` the rail is a row on top (`rail`, as before) or is not drawn (`none`, for an app with its own drawer)."

  attr :height, :string,
    default: "content",
    values: ~w(content screen),
    doc:
      "`layout=\"floating\"`: `content` (`min-h-dvh`, the page grows with its content) or `screen` (`h-dvh`: the shell fits the viewport and the page, `<main>`, scrolls inside, with the `:status` footer sticky)."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def shell(%{variant: "preview", layout: layout} = assigns)
      when layout in ["aurora", "floating", "midone"],
      do: shell(assign(assigns, :layout, "rail"))

  def shell(%{variant: "preview"} = assigns) do
    ~H"""
    <div
      data-part="shell"
      class={
        cx([
          "relative flex h-[190px] overflow-hidden rounded-lg bg-shell text-[0px] shadow-[inset_0_0_0_1px_var(--lu-line)]",
          @layout in ["minimal", "horizontal"] && "flex-col",
          @layout == "framed" && "gap-2 p-2",
          @class
        ])
      }
      {@rest}
    >
      <div
        :if={@layout == "rail"}
        data-part="shell-wire-rail"
        class="flex w-[22px] flex-none flex-col items-center gap-1.5 pt-2.5"
      >
        <i data-part="shell-wire-rail-dot" class={wire_dot()}></i><i
          data-part="shell-wire-rail-dot-active"
          class={wire_dot(true)}
        ></i><i
          data-part="shell-wire-rail-dot"
          class={wire_dot()}
        ></i><i data-part="shell-wire-rail-dot" class={wire_dot()}></i>
      </div>
      <.wire_side :if={@layout in ~w(sidebar sideblock framed)} layout={@layout} loop={@loop} />
      <.wire_side :if={@layout == "rail"} layout="rail" loop={@loop} />
      <div
        :if={@layout in ~w(sidebar sideblock framed)}
        data-part="shell-wire-column"
        class="flex min-w-0 flex-1 flex-col"
      >
        <.wire_bar /><.wire_main framed={@layout == "framed"} />
      </div>
      <div :if={@layout == "rail"} data-part="shell-wire-rail-column" class="flex flex-1 flex-col">
        <.wire_bar /><.wire_main />
      </div>
      <.wire_bar :if={@layout == "minimal"} />
      <.wire_bar :if={@layout == "horizontal"} nav />
      <.wire_main :if={@layout in ~w(minimal horizontal)} />
    </div>
    """
  end

  def shell(%{layout: "aurora", sticky: true} = assigns) do
    if assigns.rail == [],
      do: raise(ArgumentError, ~s|shell layout="aurora" needs the :rail slot (a <.rail>)|)

    ~H"""
    <div
      id={@id}
      data-part="shell"
      data-layout="aurora"
      data-sticky
      class={[aurora_sticky_class(), @class]}
      {@rest}
    >
      <div data-part="shell-rail" class="max-md:contents md:h-full">
        {render_slot(@rail)}
      </div>
    </div>
    """
  end

  def shell(%{layout: "aurora"} = assigns) do
    changed0 = assigns.__changed__

    if assigns.rail == [],
      do: raise(ArgumentError, ~s|shell layout="aurora" needs the :rail slot (a <.rail>)|)

    edge? = assigns.full and assigns.float

    assigns =
      assigns
      |> assign(:tabs?, assigns.tabs != [])
      |> assign(:aside?, assigns.aside != [])
      |> assign(:side?, assigns.sidebar != [])

    assigns =
      assigns
      |> assign(:aurora_class, aurora_class(assigns.aside?, assigns.side?, assigns.class, edge?))
      |> assign(
        :panel_class,
        aurora_panel_class(assigns.tabs?, assigns.main_class, edge?, assigns.panel_padded)
      )
      |> assign(:dock?, panel_dock?(assigns.panel_tab, assigns.tabs, assigns.tabs_end))
      |> assign(:nav_class, @aurora_nav)
      |> assign(:nav_rail_class, @aurora_nav_rail)
      |> assign(:nav_side_class, @aurora_nav_side)
      |> assign(:panel_id, assigns.tabs_id && assigns.tabs_id <> "-panel")
      |> assign(
        :panel_labelledby,
        assigns.tabs_id && assigns.tab && "#{assigns.tabs_id}-tab-#{assigns.tab}"
      )

    assigns =
      settle(assigns, changed0,
        nav_class: [],
        nav_rail_class: [],
        nav_side_class: [],
        tabs?: [:tabs],
        dock?: [:panel_tab, :tabs, :tabs_end],
        aside?: [:aside],
        aurora_class: [:aside, :sidebar, :class, :full, :float],
        panel_class: [:tabs, :main_class, :full, :float, :panel_padded],
        panel_id: [:tabs_id],
        panel_labelledby: [:tabs_id, :tab]
      )

    ~H"""
    <div
      id={@id}
      data-part="shell"
      data-layout="aurora"
      data-lu-overlay
      class={@aurora_class}
      {@rest}
    >
      <div
        :if={!@side?}
        data-part="shell-rail"
        class="max-md:contents md:sticky md:top-2.5 md:h-[calc(100dvh-1.25rem)]"
      >
        {render_slot(@rail)}
      </div>
      <div :if={@side?} data-part="shell-nav" class={@nav_class}>
        <div data-part="shell-rail" class={@nav_rail_class}>
          {render_slot(@rail)}
        </div>
        <div data-part="shell-sidebar" class={@nav_side_class}>
          {render_slot(@sidebar)}
        </div>
      </div>
      <div data-part="shell-column" class="flex min-h-0 min-w-0 flex-col">
        {render_slot(@banner)}
        {render_slot(@topbar)}
        <main
          data-part="shell-main"
          data-panel-tab={@dock? && "dock"}
          class={aurora_main_class(@dock?, @topbar == [])}
        >
          <div :if={@panel_tab != []} data-part="shell-panel-tab" class="contents rounded-[inherit]">
            {render_slot(@panel_tab)}
          </div><div
            :if={@tabs? and @tabs_end == []}
            data-part="shell-tabs"
            class="relative min-w-0 max-md:overflow-x-auto"
          >
            {render_slot(@tabs)}
          </div><div
            :if={@tabs_end != []}
            data-part="shell-tabs-row"
            class="flex min-w-0 max-md:flex-col-reverse max-md:gap-2 md:items-end md:gap-3"
          >
            <div
              :if={@tabs?}
              data-part="shell-tabs"
              class="relative min-w-0 overflow-x-auto md:flex-1"
            >
              {render_slot(@tabs)}
            </div>
            <div
              data-part="shell-tabs-end"
              class="flex min-w-0 items-center justify-end gap-2 max-md:flex-wrap md:ms-auto md:shrink-0 md:self-center"
            >
              {render_slot(@tabs_end)}
            </div>
          </div>
          <div
            id={@panel_id}
            data-part="shell-panel"
            role={@tabs_id && "tabpanel"}
            aria-labelledby={@panel_labelledby}
            class={@panel_class}
          >
            {render_slot(@inner_block)}
          </div>
        </main>
      </div>
      <aside
        :if={@aside?}
        data-part="shell-aside"
        aria-label={@aside_label}
        class={[
          "flex min-h-0 min-w-0 flex-col overflow-hidden rounded-xl border border-line-card/70 bg-panel lg:row-start-1",
          "md:col-start-2 lg:col-start-3"
        ]}
      >
        {render_slot(@aside)}
      </aside>
    </div>
    """
  end

  def shell(%{layout: "midone"} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:midone_class, midone_class(assigns.full, assigns.menu, assigns.class))
      |> assign(:midone_main, midone_main(assigns.menu, assigns.main_class))
      |> assign(:style, shell_style(assigns))
      |> assign(:top_entries, midone_top(assigns))

    assigns =
      settle(assigns, changed0,
        midone_class: [:full, :menu, :class],
        midone_main: [:menu, :main_class],
        style: [:min_height, :aside, :aside_mode, :aside_width, :rest],
        top_entries: [:menu, :nav, :current]
      )

    ~H"""
    <div
      id={@id}
      data-part="shell"
      data-layout="midone"
      data-menu={@menu}
      data-full={@full && "true"}
      data-lu-overlay
      class={@midone_class}
      {style_attr(@style)}
      {Map.delete(@rest, :style)}
    >
      <%= if @menu == "top" do %>
        <header
          data-part="shell-top"
          class="flex h-[60px] shrink-0 items-end gap-2 px-2 md:px-3"
        >
          <div
            data-part="shell-top-brand"
            class="flex h-12 shrink-0 items-center gap-3.5 ps-2 lg:me-6"
          >
            <.midone_brand brand={@brand} brand_mark={@brand_mark} />
          </div>
          <nav
            :if={@top_entries != []}
            data-part="shell-top-nav"
            aria-label={I18n.t("shell.main_menu", @locale)}
            class="relative z-10 -mb-px hidden min-w-0 items-end gap-1 lg:flex"
          >
            <.midone_top_entry :for={e <- @top_entries} :key={e.key} id={"#{@id}-top"} entry={e} />
          </nav>
          <div data-part="shell-top-actions" class="ms-auto flex h-12 items-center gap-2">
            {render_slot(@topbar)}
          </div>
        </header>
        <main data-part="shell-main" id={"#{@id}-main"} class={@midone_main}>
          {render_slot(@banner)}
          {render_slot(@panel_tab)}
          <div data-part="shell-content" class="flex-1 px-4 pt-5 pb-6 md:px-6">
            {render_slot(@inner_block)}
          </div>
        </main>
      <% else %>
        <div
          data-part="shell-frame"
          class="flex min-h-0 flex-1 p-3 max-md:flex-col md:py-3 md:pe-3 md:ps-0 xl:py-4 xl:pe-4"
        >
          <%= if @sidebar != [] do %>
            {render_slot(@sidebar)}
          <% else %>
            <LedgerUI.Components.Sidebar.sidebar
              locale={@locale}
              id={"#{@id}-menu"}
              format="midone"
              nav={@nav}
              current={@current}
              brand={@brand}
              user={@user}
              footer={@footer}
              show_user={@show_user}
              match={@match}
              persist_groups={@persist_groups}
              collapsible={@collapsible}
              collapsed={@collapsed}
              variant="sidebar"
              flat={@flat}
            >
              <:brand_mark :if={@brand_mark != []}>{render_slot(@brand_mark)}</:brand_mark>
              <:mobile_drawer :if={@mobile_drawer != []}>
                {render_slot(@mobile_drawer)}
              </:mobile_drawer>
              <:sidebar_footer :if={@sidebar_footer != []}>
                {render_slot(@sidebar_footer)}
              </:sidebar_footer>
            </LedgerUI.Components.Sidebar.sidebar>
          <% end %>
          <div data-part="shell-column" class="relative flex min-w-0 flex-1 flex-col max-md:mt-3">
            <main data-part="shell-main" id={"#{@id}-main"} class={@midone_main}>
              {render_slot(@banner)}
              {render_slot(@panel_tab)}
              <header
                :if={@topbar != []}
                data-part="shell-topbar"
                class="sticky top-0 z-30 px-4 pt-1.5 md:px-6"
              >
                <div
                  id={"#{@id}-bar"}
                  data-part="shell-bar"
                  phx-hook="LedgerUI.ScrollBar"
                  class="flex h-14 items-center gap-2 border-b border-line transition-[padding,border-radius,box-shadow,background-color] duration-200 motion-reduce:transition-none data-[scrolled]:rounded-2xl data-[scrolled]:border data-[scrolled]:bg-page/90 data-[scrolled]:px-3 data-[scrolled]:shadow-md data-[scrolled]:backdrop-blur-lg md:data-[scrolled]:px-5"
                >
                  {render_slot(@topbar)}
                </div>
              </header>
              <div data-part="shell-content" class="flex-1 px-4 py-6 md:px-6">
                {render_slot(@inner_block)}
              </div>
            </main>
          </div>
        </div>
      <% end %>
      {render_slot(@aside)}
    </div>
    """
  end

  def shell(%{layout: "floating"} = assigns) do
    if assigns.rail == [],
      do:
        raise(ArgumentError, ~s|shell layout="floating" needs the :rail slot (a <.main_sidebar>)|)

    assigns =
      assigns
      |> assign(:submenu?, assigns.submenu != [])
      |> assign(:aside?, assigns.aside != [])
      |> assign(:status?, assigns.status != [])
      |> assign(:overlay?, assigns.overlay != [])

    ~H"""
    <div
      id={@id}
      data-part="shell"
      data-layout="floating"
      data-collapsed={@collapsed && ""}
      data-lu-overlay
      class={cx([floating_class(@height), @class])}
      {@rest}
    >
      <div data-part="shell-nav" class="flex flex-none max-md:flex-col md:self-stretch">
        <div data-part="shell-rail" class={floating_rail_class(@mobile)}>
          {render_slot(@rail)}
        </div>
        <div :if={@submenu?} data-part="shell-submenu" class={floating_submenu_class(@height)}>
          {render_slot(@submenu)}
        </div>
      </div>
      <div data-part="shell-column" class="flex min-h-0 min-w-0 flex-1 gap-2 max-lg:flex-col">
        <%= if @panel_tab == [] do %>
          {floating_main(assigns)}
        <% else %>
          <div
            data-part="shell-panel-dock"
            data-panel-tab="dock"
            class="relative flex min-h-0 min-w-0 flex-1 flex-col rounded-[18px] bg-page [--lu-panel-tab-inset:0px] xl:mt-9 dark:bg-panel max-xl:[&>[data-part=shell-main]]:rounded-t-none max-xl:[&>[data-part=shell-main]]:border-t-0"
          >
            {render_slot(@panel_tab)}{floating_main(assigns)}
          </div>
        <% end %>
        <aside
          :if={@aside?}
          data-part="shell-aside"
          aria-label={@aside_label}
          class="flex min-h-0 min-w-0 flex-none flex-col overflow-hidden rounded-[18px] border border-line bg-page shadow-sm lg:w-[440px] dark:bg-panel"
        >
          {render_slot(@aside)}
        </aside>
      </div>
      <div :if={@overlay?} data-part="shell-overlay" class="contents">
        {render_slot(@overlay)}
      </div>
    </div>
    """
  end

  @float_gaps %{
    "sm" => "py-2 pr-2",
    "md" => "py-3 pr-3",
    "lg" => "py-4 pr-4",
    "xl" => "py-5 pr-5"
  }
  @float_shadows %{"xs" => "shadow-xs", "sm" => "shadow-sm", "none" => "shadow-none"}
  @full_float_phone_main "max-md:rounded-none max-md:border-0 max-md:shadow-none"
  @phone_topbar "max-md:flex-col max-md:[&>[data-part=sidebar]]:hidden"

  def shell(assigns) do
    changed0 = assigns.__changed__
    slot? = assigns.sidebar != []
    layout = if slot? and assigns.layout != "rail", do: assigns.layout, else: "sidebar"

    open =
      if is_nil(assigns.sidebar_open),
        do: layout in ["sidebar", "sideblock"],
        else: assigns.sidebar_open

    float? = assigns.float or (slot? and layout == "framed")
    full? = assigns.full
    board? = assigns.float and full?
    push? = assigns.aside_mode == "push" and assigns.aside != []
    chrome? = slot?
    blur? = if is_nil(assigns.header_blur), do: chrome?, else: assigns.header_blur
    sticky? = if is_nil(assigns.header_sticky), do: chrome?, else: assigns.header_sticky

    assigns =
      assigns
      |> assign(:slot?, slot?)
      |> assign(:push?, push?)
      |> assign(:float?, float?)
      |> assign(:layout, layout)
      |> assign(:open, open)
      |> assign(
        :classes,
        cx([
          # `overflow-clip`, never `hidden`: the focus a page drawer takes must not scroll the app
          "group/shell flex overflow-clip",
          surface_class(assigns.surface),
          assigns.phone == "topbar" && @phone_topbar,
          min_height_class(full?, assigns.min_height, assigns.fill),
          assigns.tab_bar != [] && "max-md:pb-16",
          !full? &&
            "rounded-2xl border border-line shadow-[0_30px_80px_-30px_color-mix(in_oklab,var(--lu-accent-700)_25%,transparent)] dark:shadow-[0_30px_80px_-30px_color-mix(in_oklab,var(--lu-accent-300)_25%,transparent)]",
          float? && @float_gaps[float_gap(assigns.float_gap, board?)],
          push? && "lg:[--lu-aside-w:var(--lu-aside-size)]",
          (float? and full?) && "max-md:p-0",
          open && "open is-sidebar-open",
          side_width_classes(layout, assigns.format, slot?),
          layout == "minimal" && "has-min-sidebar",
          layout == "sideblock" && "navigation:sideblock",
          layout == "horizontal" && "navigation:horizontal",
          blur? && "is-header-blur",
          !sticky? && "is-header-not-sticky",
          assigns.class
        ])
      )
      |> assign(
        :main_classes,
        cx([
          # `p-0`: a page stylesheet that styles the bare `main` element must not pad the shell's column
          "flex min-w-0 flex-1 flex-col bg-page p-0 dark:bg-panel",
          cond do
            float? and full? ->
              [
                "overflow-clip rounded-2xl border border-line",
                @float_shadows[float_shadow(assigns.float_shadow, board?)],
                @full_float_phone_main
              ]

            float? ->
              [
                "rounded-2xl border border-line",
                @float_shadows[float_shadow(assigns.float_shadow, board?)]
              ]

            assigns.main_border == "full" ->
              "border border-line"

            true ->
              "border-l border-line"
          end,
          assigns.main_class
        ])
      )
      |> assign(:on_toggle_event, if(is_binary(assigns.on_toggle), do: assigns.on_toggle))
      |> assign(
        :on_toggle_js,
        if(match?(%Phoenix.LiveView.JS{}, assigns.on_toggle), do: assigns.on_toggle)
      )
      |> assign(:style, shell_style(assigns))

    assigns =
      settle(assigns, changed0,
        slot?: [:sidebar],
        push?: [:aside, :aside_mode],
        float?: [:float, :sidebar, :layout],
        layout: [:sidebar, :layout],
        open: [:sidebar_open, :layout],
        classes: [
          :min_height,
          :fill,
          :full,
          :tab_bar,
          :surface,
          :phone,
          :float,
          :float_gap,
          :aside,
          :aside_mode,
          :slot?,
          :layout,
          :open,
          :header_blur,
          :header_sticky,
          :class
        ],
        main_classes: [
          :float,
          :float_gap,
          :float_shadow,
          :slot?,
          :layout,
          :full,
          :main_class,
          :main_border
        ],
        on_toggle_event: [:on_toggle],
        on_toggle_js: [:on_toggle],
        style: [:min_height, :aside, :aside_mode, :aside_width, :rest]
      )

    ~H"""
    <div
      id={@id}
      data-part="shell"
      data-layout={@layout}
      data-full={@full && "true"}
      data-lu-overlay
      phx-hook="LedgerUI.Shell"
      data-lu-persist={to_string(@persist)}
      data-lu-open={to_string(@open)}
      data-lu-layout={@layout}
      data-lu-on-toggle={@on_toggle_event}
      data-lu-target={is_binary(@target) && @target}
      data-on-toggle-js={@on_toggle_js}
      class={@classes}
      {style_attr(@style)}
      {Map.delete(@rest, :style)}
    >
      <div
        :if={@preloader}
        data-part="shell-preloader"
        data-preloader
        class="fixed inset-0 z-[100] grid place-items-center bg-page"
      >
        <span data-part="shell-preloader-spinner" class={spinner_classes()}></span>
      </div>
      <%= if @slot? do %>
        {render_slot(@sidebar)}
      <% else %>
        <LedgerUI.Components.Sidebar.sidebar
          locale={@locale}
          id={"#{@id}-menu"}
          format={@format}
          nav={@nav}
          current={@current}
          brand={@brand}
          user={@user}
          footer={@footer}
          show_user={@show_user}
          version={@version}
          match={@match}
          persist_groups={@persist_groups}
          plan={@plan}
          trial={@trial}
          rail_extra={@rail_extra}
          collapsible={@collapsible}
          collapsed={@collapsed}
          variant="sidebar"
          flat={@flat}
          item_size={@item_size}
          brand_radius={@brand_radius}
          active_style={@active_style}
          collapsed_style={@collapsed_style}
        >
          <:brand_mark :if={@brand_mark != []}>{render_slot(@brand_mark)}</:brand_mark>
          <:mobile_drawer :if={@mobile_drawer != []}>{render_slot(@mobile_drawer)}</:mobile_drawer>
          <:sidebar_footer :if={@sidebar_footer != []}>
            {render_slot(@sidebar_footer)}
          </:sidebar_footer>
        </LedgerUI.Components.Sidebar.sidebar>
      <% end %>
      <main data-part="shell-main" class={@main_classes}>
        {render_slot(@banner)}
        {render_slot(@panel_tab)}
        {render_slot(@topbar)}
        {render_slot(@inner_block)}
      </main>
      <div
        :if={@push?}
        data-part="shell-aside"
        data-aside-mode="push"
        class={[
          "max-lg:contents lg:flex lg:w-(--lu-aside-w) lg:min-w-0 lg:flex-none lg:flex-col",
          "motion-safe:lg:transition-[width] motion-safe:lg:duration-200 motion-reduce:transition-none",
          @float? && "lg:ml-4"
        ]}
      >
        {render_slot(@aside)}
      </div>
      {if !@push?, do: render_slot(@aside)}
      <div
        :if={@tab_bar != []}
        data-part="tab-bar-slot"
        class="hidden pb-[env(safe-area-inset-bottom)] max-md:fixed max-md:inset-x-0 max-md:bottom-0 max-md:z-40 max-md:block"
      >
        {render_slot(@tab_bar)}
      </div>
    </div>
    """
  end

  # The frame: `bg-shell` with the text of the frame. `full` is the viewport, otherwise 640px (`min_height` is the height
  # here, through `--lu-shell-min`): the page scrolls inside the panel, so the shell needs a height of its own.
  # In the dark theme without a `data-palette` (on the frame or above it) the frame keeps the `bg-shell` of 0.42.7 (#151618,
  # derived from gray-900), because the token became #101113 in 0.42.8 and the frame would merge with the page. It redefines
  # `--lu-bg-shell` on the frame, so the tab layer of the menu follows. The palettes and the other layouts are not touched.
  # Two literal classes (Tailwind reads the source text); `_` stands for a space. The first has no `!`: the theme is on an
  # ancestor, and an app can still redefine `--lu-bg-shell` on the frame (inline style). The second, with `!` at the end,
  # only matches when the frame itself has `data-theme="dark"` (it arrives through `@rest`): there the unlayered rule
  # `[data-theme="dark"]{--lu-bg-shell:...}` of ledger_ui.css sits on the same element and would beat the utility layer. It skips a
  # frame whose inline `style` sets `--lu-bg-shell`, so the app still wins there too.
  @midone_shell_dark "dark:[&:not(:where([data-palette],[data-palette]_*))]:[--lu-bg-shell:oklch(from_var(--color-gray-900)_0.1999_calc(c_*_1.164)_calc(h_+_5.502))]"
  @midone_shell_dark_own "[&[data-theme=dark]:not([style*=--lu-bg-shell]):not(:where([data-palette],[data-palette]_*))]:[--lu-bg-shell:oklch(from_var(--color-gray-900)_0.1999_calc(c_*_1.164)_calc(h_+_5.502))]!"

  defp midone_class(full, menu, class) do
    cx([
      "relative isolate flex flex-col overflow-hidden bg-shell text-on-shell",
      @midone_shell_dark,
      @midone_shell_dark_own,
      if(full, do: "h-dvh", else: "h-(--lu-shell-min,640px)"),
      menu == "top" && "px-3 pb-3 xl:px-4 xl:pb-4",
      class
    ])
  end

  # The content panel: `bg-page`, the corners of 1.5rem (1.75rem from `md`) and the pop-up shadow; in the dark theme a
  # 1px ring (`line`) in place of the shadow.
  defp midone_main(menu, class) do
    cx([
      "relative flex min-h-0 min-w-0 flex-1 flex-col overflow-y-auto rounded-[1.5rem] bg-page text-ink shadow-lg [scrollbar-color:var(--lu-line-strong)_transparent] [scrollbar-width:thin] md:rounded-[1.75rem] dark:shadow-none dark:ring-1 dark:ring-line dark:ring-inset",
      menu == "top" && "max-lg:mt-2",
      class
    ])
  end

  attr :brand, :map, default: nil
  attr :brand_mark, :list, default: []

  defp midone_brand(assigns) do
    assigns = assign(assigns, :b, assigns.brand || %{})

    ~H"""
    <%= if @brand_mark != [] do %>
      {render_slot(@brand_mark)}
    <% else %>
      <span
        data-part="sidebar-brand-logo"
        class="relative grid size-8 flex-none place-items-center overflow-hidden rounded-[10px] bg-on-shell/15 text-sm font-semibold text-on-shell"
      >
        <img
          :if={@b[:src]}
          src={@b[:src]}
          alt=""
          class="absolute inset-0 size-full rounded-[inherit] object-cover"
        />
        <%= if !@b[:src] do %>
          {@b[:logo] || midone_letter(@b[:name])}
        <% end %>
      </span>
      <span class="truncate text-base whitespace-nowrap max-sm:sr-only">
        <span class="font-medium">{@b[:name]}</span>
        <span :if={@b[:subtitle] || @b[:sub]} class="font-light">{@b[:subtitle] || @b[:sub]}</span>
      </span>
    <% end %>
    """
  end

  defp midone_letter(nil), do: ""
  defp midone_letter(name), do: name |> to_string() |> String.first() |> String.upcase()

  # `menu="top"`: the entries of `nav` in one row. A group, or an item with `children`, is a button that opens a
  # panel with its items; any other item is a link. The entry that holds `current` (or an `active: true`) is the tab.
  defp midone_top(%{menu: "top", nav: nav, current: current}) when is_list(nav) do
    current = current && to_string(current)

    nav
    |> Enum.reject(&(&1 == :separator))
    |> Enum.with_index()
    |> Enum.map(fn {entry, n} -> top_entry(entry, n, current) end)
  end

  defp midone_top(_), do: []

  defp top_entry(%{group: label} = g, n, current),
    do: top_group(label, g[:icon], g[:items] || [], n, current, g)

  defp top_entry(%{children: [_ | _] = kids} = i, n, current),
    do: top_group(i[:label], i[:icon], kids, n, current, i)

  defp top_entry(i, n, current) do
    %{
      key: "e#{n}",
      label: i[:label],
      icon: i[:icon],
      dest: top_dest(i),
      items: [],
      active: top_active?(i, current)
    }
  end

  defp top_group(label, icon, items, n, current, own) do
    items =
      Enum.flat_map(items, fn
        %{children: [_ | _] = kids} = i -> Enum.filter([i | kids], &top_dest/1)
        i -> [i]
      end)

    items =
      for i <- items,
          do: %{
            label: i[:label],
            icon: i[:icon],
            count: i[:count],
            dest: top_dest(i),
            active: top_active?(i, current)
          }

    %{
      key: "e#{n}",
      label: label,
      icon: icon,
      dest: nil,
      items: items,
      active: own[:active] == true or Enum.any?(items, & &1.active)
    }
  end

  defp top_dest(%{navigate: to}) when is_binary(to), do: [navigate: to]
  defp top_dest(%{patch: to}) when is_binary(to), do: [patch: to]
  defp top_dest(%{href: to}) when is_binary(to), do: [href: to]
  defp top_dest(_), do: nil

  defp top_active?(%{active: true}, _), do: true

  defp top_active?(i, current) do
    case top_dest(i) do
      [{_, to}] -> current != nil and to == current
      _ -> false
    end
  end

  @top_tab_vars "[--tab-radius:1.25rem] [--tab-fill:var(--lu-bg-page)] [--tab-line:var(--lu-bg-page)] dark:[--tab-line:color-mix(in_oklab,var(--lu-ink)_12%,var(--lu-bg-page))]"
  @top_tab "relative rounded-t-[1.25rem] bg-page font-medium text-accent-600 dark:text-ink dark:shadow-[inset_1px_0_0_var(--tab-line),inset_-1px_0_0_var(--tab-line),inset_0_1px_0_var(--tab-line)] " <>
             "before:pointer-events-none before:absolute before:right-[calc(100%-1px)] before:bottom-0 before:size-(--tab-radius) before:bg-[radial-gradient(circle_at_0_0,#0000_calc(var(--tab-radius)-1.5px),var(--tab-line)_calc(var(--tab-radius)-1px),var(--tab-line)_calc(var(--tab-radius)-0.5px),var(--tab-fill)_var(--tab-radius))] before:content-[''] " <>
             "after:pointer-events-none after:absolute after:bottom-0 after:left-[calc(100%-1px)] after:size-(--tab-radius) after:bg-[radial-gradient(circle_at_100%_0,#0000_calc(var(--tab-radius)-1.5px),var(--tab-line)_calc(var(--tab-radius)-1px),var(--tab-line)_calc(var(--tab-radius)-0.5px),var(--tab-fill)_var(--tab-radius))] after:content-['']"
  @top_entry "group/top flex h-12 cursor-pointer items-center gap-2.5 px-4 text-sm whitespace-nowrap no-underline outline-none focus-visible:ring-3 focus-visible:ring-on-shell/30 min-[1440px]:px-5 [&_svg:not([data-caret])]:size-[1.1rem] [&_svg:not([data-caret])]:flex-none"
  @top_off "rounded-t-[1.25rem] text-on-shell/80 hover:text-on-shell"

  attr :id, :string, required: true
  attr :entry, :map, required: true

  defp midone_top_entry(%{entry: %{items: []}} = assigns) do
    ~H"""
    <a
      data-part="shell-top-link"
      {LedgerUI.LinkAttrs.resolve(@entry.dest || [href: "#"])}
      title={@entry.label}
      aria-current={@entry.active && "page"}
      class={midone_top_class(@entry.active)}
    >
      <.icon :if={@entry.icon} name={@entry.icon} />
      <span class="hidden min-[1440px]:inline">{@entry.label}</span>
    </a>
    """
  end

  defp midone_top_entry(assigns) do
    ~H"""
    <Dropdown.dropdown id={"#{@id}-#{@entry.key}"} placement="bottom-start">
      <:toggle :let={t}>
        <button
          type="button"
          data-part="shell-top-trigger"
          title={@entry.label}
          aria-label={@entry.label}
          aria-current={@entry.active && "page"}
          class={midone_top_class(@entry.active)}
          {t}
        >
          <.icon :if={@entry.icon} name={@entry.icon} />
          <span class="hidden min-[1440px]:inline">{@entry.label}</span>
          <.icon
            name="chevron-down"
            size="sm"
            data-caret
            class="hidden flex-none opacity-70 transition-transform duration-200 group-aria-expanded/top:rotate-180 min-[1440px]:block"
          />
        </button>
      </:toggle>
      <Dropdown.dropdown_item
        :for={i <- @entry.items}
        {i.dest || []}
        selected={i.active}
      >
        <:icon :if={i.icon}><.icon name={i.icon} /></:icon>
        {i.label}
        <:trailing :if={i.count != nil}>{i.count}</:trailing>
      </Dropdown.dropdown_item>
    </Dropdown.dropdown>
    """
  end

  defp midone_top_class(true), do: cx([@top_entry, @top_tab_vars, @top_tab])
  defp midone_top_class(_), do: cx([@top_entry, @top_off])

  defp surface_class("page"), do: "bg-page dark:bg-panel"
  defp surface_class(_), do: "bg-shell"

  @doc """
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
  """
  attr :id, :string,
    default: "shell-main",
    doc: "The `<main>` is `<id>-main` and the panel `<id>-panel` (or `<tabs_id>-panel`)."

  attr :rail, :string,
    default: "expanded",
    values: ~w(expanded compact),
    doc: "The `variant` of the `rail/1` of the shell: the width left for it (232px or 64px)."

  attr :focus_on_patch, :boolean,
    default: false,
    doc:
      "After a navigation or a patch, focus the page title (`[data-lu-page-title]`, the first `h1`, or the panel)."

  attr :scroll_memory, :boolean,
    default: false,
    doc: "Keep and restore the scroll per route (`LedgerUI.ScrollMemory`, `sessionStorage`)."

  attr :contain, :boolean,
    default: true,
    doc: "`contain: layout paint` on the `<main>`; fixed overlays written inside need `portal`."

  attr :tabs_id, :string,
    default: nil,
    doc: "The `id` of the `folder_tabs/1` in `:tabs`; makes the panel its `tabpanel`."

  attr :tab, :string, default: nil, doc: "The id of the active tab; the panel is labelled by it."
  attr :aside_label, :string, default: nil, doc: "The `aria-label` of the `<aside>` column."
  attr :class, :any, default: nil
  attr :main_class, :any, default: nil, doc: "Classes of the panel."

  attr :panel_padded, :boolean,
    default: true,
    doc:
      "`false` drops the padding of the panel (`p-4 md:p-6`), for a page that draws its own; as in `shell layout=\"aurora\"`."

  attr :rest, :global

  slot :topbar, doc: "A row above the tabs, in the column of the panel."
  slot :banner, doc: "A strip above the `:topbar` (an `impersonation_banner/1`)."

  slot :panel_tab,
    doc:
      "A tab on top of the panel of the page: an `impersonation_banner variant=\"tab\"`. As in `shell layout=\"aurora\"`; with it the `<main>` has no `contain`. Without the slot the markup is the same as before."

  slot :tabs, doc: "A `folder_tabs/1` without `:content`, at the top of the panel."

  slot :tabs_end,
    doc:
      "Tools on the same row as `:tabs`, against the right edge; below `md` a row of their own above the tabs. As in `shell layout=\"aurora\"`."

  slot :aside, doc: "The right column (440px, a card) from `lg`; below it, under the panel."
  slot :inner_block, required: true

  def shell_main(assigns) do
    ~H"""
    <div
      id={@id}
      data-part="shell-page"
      data-layout="aurora"
      data-rail={@rail}
      phx-hook={@focus_on_patch && "LedgerUI.FocusOnPatch"}
      class={shell_page_class(@rail, @aside != [], @class)}
      {@rest}
    >
      <div data-part="shell-rail-space" aria-hidden="true" class="max-md:hidden"></div>
      <div data-part="shell-column" class="flex min-h-0 min-w-0 flex-col">
        {render_slot(@banner)}
        {render_slot(@topbar)}
        <main
          id={"#{@id}-main"}
          data-part="shell-main"
          phx-hook={@scroll_memory && "LedgerUI.ScrollMemory"}
          data-panel-tab={panel_dock?(@panel_tab, @tabs, @tabs_end) && "dock"}
          class={
            shell_main_class(
              @contain and @panel_tab == [],
              panel_dock?(@panel_tab, @tabs, @tabs_end),
              @topbar == []
            )
          }
        >
          <div :if={@panel_tab != []} data-part="shell-panel-tab" class="contents rounded-[inherit]">
            {render_slot(@panel_tab)}
          </div><div
            :if={@tabs != [] and @tabs_end == []}
            data-part="shell-tabs"
            class="relative min-w-0 max-md:overflow-x-auto"
          >
            {render_slot(@tabs)}
          </div><div
            :if={@tabs_end != []}
            data-part="shell-tabs-row"
            class="flex min-w-0 max-md:flex-col-reverse max-md:gap-2 md:items-end md:gap-3"
          >
            <div
              :if={@tabs != []}
              data-part="shell-tabs"
              class="relative min-w-0 overflow-x-auto md:flex-1"
            >
              {render_slot(@tabs)}
            </div>
            <div
              data-part="shell-tabs-end"
              class="flex min-w-0 items-center justify-end gap-2 max-md:flex-wrap md:ms-auto md:shrink-0 md:self-center"
            >
              {render_slot(@tabs_end)}
            </div>
          </div>
          <div
            id={shell_main_panel_id(@id, @tabs_id)}
            data-part="shell-panel"
            role={@tabs_id && "tabpanel"}
            aria-labelledby={@tabs_id && @tab && "#{@tabs_id}-tab-#{@tab}"}
            tabindex={@focus_on_patch && "-1"}
            class={shell_main_panel_class(@tabs != [], @focus_on_patch, @main_class, @panel_padded)}
          >
            {render_slot(@inner_block)}
          </div>
        </main>
      </div>
      <aside
        :if={@aside != []}
        data-part="shell-aside"
        aria-label={@aside_label}
        class="flex min-h-0 min-w-0 flex-col overflow-hidden rounded-xl border border-line-card/70 bg-panel md:col-start-2 lg:col-start-3 lg:row-start-1"
      >
        {render_slot(@aside)}
      </aside>
    </div>
    """
  end

  # `:tabs_end` (`shell-tabs-row`, in both templates): the tabs and the tools on one row. From `md`
  # the tabs take what is left and sit on the panel (`items-end`), the tools keep their width and
  # are centred on the row. Below `md` the row is a reversed column: the tools above (right-aligned,
  # wrapping, so nothing is wider than the screen and nothing clips a dropdown of theirs), the tabs
  # under them, still on the panel. The tabs scroll sideways at any width when they do not fit.
  defp shell_main_panel_id(id, nil), do: id <> "-panel"
  defp shell_main_panel_id(_id, tabs_id), do: tabs_id <> "-panel"

  # `layout="floating"`: the frame on `bg-shell` with 8px of space above, below and to the right (the
  # left is the rail's); the rail (64px) and the sub menu (236px, `border-l`) are bare columns and the
  # page is a floating panel (`bg-page`, `bg-panel` in the dark theme so it sits one step above the frame,
  # radius 18, border, `shadow-sm`). Below `md` the rail is a row
  # on top (the `main_sidebar/1` lies down and scrolls sideways) and the sub menu goes under it.
  defp floating_class("screen"),
    do:
      "flex h-dvh overflow-hidden bg-shell text-ink max-md:flex-col max-md:gap-2 max-md:p-2 md:py-2 md:pr-2"

  defp floating_class(_),
    do: "flex min-h-dvh bg-shell text-ink max-md:flex-col max-md:gap-2 max-md:p-2 md:py-2 md:pr-2"

  # `data-palette="midone"`: the rail sits on `bg-shell` (the accent in the light theme), so its icons, the
  # active and hover fills and the logo take `on-shell` (rest 80%: 6.4:1 on the default accent, see MIGRATION.md).
  # The `[data-layout=floating]` prefix lifts the specificity above the base rules, whatever the CSS order.
  @floating_midone_rail [
    "midone:[[data-layout=floating]_&_[data-part=main-sidebar-link]:not([aria-current=page])]:text-on-shell/80",
    "midone:[[data-layout=floating]_&_[data-part=main-sidebar-link]:not([aria-current=page]):hover]:bg-on-shell/10",
    "midone:[[data-layout=floating]_&_[data-part=main-sidebar-link]:not([aria-current=page]):hover]:text-on-shell",
    "midone:[[data-layout=floating]_&_[data-part=main-sidebar-link][aria-current=page]]:bg-on-shell/10",
    "midone:[[data-layout=floating]_&_[data-part=main-sidebar-link][aria-current=page]]:text-on-shell",
    "midone:[[data-layout=floating]_&_[data-part=main-sidebar-logo]]:bg-on-shell/15",
    "midone:[[data-layout=floating]_&_[data-part=main-sidebar-logo]]:text-on-shell"
  ]

  # Same for the sub menu column (it has no background of its own): title, links (rest, hover, active),
  # counts, headings, caret, divider, the line of the column and the buttons of `:header_action`.
  @floating_midone_submenu [
    "midone:[[data-layout=floating]_&]:border-on-shell/12",
    "midone:[[data-layout=floating]_&]:text-on-shell",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link]):not([aria-current=page])]:text-on-shell/80",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link]):not([aria-current=page])_svg:not([data-part=nav-caret])]:text-on-shell/80",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link]):not([aria-current=page]):hover]:bg-on-shell/10",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link]):not([aria-current=page]):hover]:text-on-shell",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link]):not([aria-current=page]):hover_svg:not([data-part=nav-caret])]:text-on-shell",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link])[aria-current=page]]:bg-on-shell/10",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link])[aria-current=page]]:text-on-shell",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link])[aria-current=page]]:shadow-none",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link])[aria-current=page]]:ring-on-shell/15",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-link],[data-part=sidebar-nav-group-button],[data-part=sidebar-nav-group-link])[aria-current=page]_svg]:text-on-shell",
    "midone:[[data-layout=floating]_&_[data-part=nav-caret]]:text-on-shell/60",
    "midone:[[data-layout=floating]_&_:is([data-part=sidebar-nav-count],[data-part=sidebar-nav-heading],[data-part=sub-nav-button])]:text-on-shell/80",
    "midone:[[data-layout=floating]_&_[data-part=sidebar-nav-divider]]:bg-on-shell/12",
    "midone:[[data-layout=floating]_&_[data-part=sidebar-panel-header-action]_:is(button,a)]:text-on-shell/80",
    "midone:[[data-layout=floating]_&_[data-part=sidebar-panel-header-action]_:is(button,a):hover]:bg-on-shell/10",
    "midone:[[data-layout=floating]_&_[data-part=sidebar-panel-header-action]_:is(button,a):hover]:text-on-shell"
  ]

  defp floating_rail_class(mobile),
    do: [
      "flex flex-none max-md:overflow-x-auto max-md:[&>[data-part=main-sidebar]]:w-full max-md:[&>[data-part=main-sidebar]]:flex-row max-md:[&>[data-part=main-sidebar]]:py-0 max-md:[&_[data-part=main-sidebar-logo]]:mb-0",
      # the canvas button: 42x42, radius 11, icon 21 muted, active `bg-selected`; a 16px counter, radius 8
      "[&_[data-part=main-sidebar-link]]:size-[42px] [&_[data-part=main-sidebar-link]]:rounded-[11px] [&_[data-part=main-sidebar-link]]:text-muted [&_[data-part=main-sidebar-link]_svg]:size-[21px]",
      "[&_[data-part=main-sidebar-link][aria-current=page]]:bg-ink/8 [[data-palette=ledger]_&_[data-part=main-sidebar-link][aria-current=page]]:bg-selected [[data-palette=classic]_&_[data-part=main-sidebar-link][aria-current=page]]:bg-selected [[data-palette=crepusculo]_&_[data-part=main-sidebar-link][aria-current=page]]:bg-selected midone:[&_[data-part=main-sidebar-link][aria-current=page]]:bg-selected [&_[data-part=main-sidebar-link][aria-current=page]]:text-ink",
      "[&_[data-part=main-sidebar-link-count]]:h-4 [&_[data-part=main-sidebar-link-count]]:min-w-4 [&_[data-part=main-sidebar-link-count]]:rounded-lg [&_[data-part=main-sidebar-link-count]]:px-1 [&_[data-part=main-sidebar-link-count]]:text-[10px] [&_[data-part=main-sidebar-link-count]]:leading-4",
      @floating_midone_rail,
      mobile == "none" && "max-md:hidden"
    ]

  # The sub menu column animates its width when `data-collapsed` (an attribute of the shell root,
  # written by `collapsed` or by a JS command) comes or goes; `invisible` takes it out of the tab
  # order once closed and `overflow-hidden` applies only then (an open column lets its pop-ups out). The content keeps its 236px (`min-w`) so it does not rewrap while it shrinks.
  defp floating_submenu_class(height),
    do: [
      "flex w-[236px] flex-none flex-col text-[14px] max-md:w-full max-md:border-t max-md:border-line md:border-l md:border-line [&>[data-lu-subnav]]:w-full [&>[data-lu-subnav]]:flex-1 [&>[data-lu-subnav]]:border-l-0",
      "transition-[width,visibility] duration-200 ease-[cubic-bezier(.2,.8,.2,1)] motion-reduce:transition-none md:[&>*]:min-w-[235px]",
      "[[data-layout=floating][data-collapsed]_&]:invisible [[data-layout=floating][data-collapsed]_&]:overflow-hidden [[data-layout=floating][data-collapsed]_&]:md:w-0 [[data-layout=floating][data-collapsed]_&]:md:border-l-0 [[data-layout=floating][data-collapsed]_&]:max-md:hidden",
      height == "screen" && "min-h-0",
      # the canvas title: 16/22, 600
      "[&_[data-part=sub-nav-title]]:text-[16px] [&_[data-part=sub-nav-title]]:leading-[22px] [&_[data-part=sub-nav-title]]:font-semibold [&_[data-part=sidebar-panel-title]]:leading-[22px]",
      # the canvas item: 36px, 14px, radius 10, ink-2, icon 19 muted; active `bg-panel` (`bg-selected` in the dark theme) + 1px line + `shadow-sm`
      "[&_[data-part=sidebar-nav-link]]:h-9 [&_[data-part=sidebar-nav-link]]:gap-2.5 [&_[data-part=sidebar-nav-link]]:rounded-[10px] [&_[data-part=sidebar-nav-link]]:pl-2.5 [&_[data-part=sidebar-nav-link]]:text-[14px] [&_[data-part=sidebar-nav-link]]:font-normal [&_[data-part=sidebar-nav-link]_svg]:size-[19px]",
      "[&_[data-part=sidebar-nav-link]:not([aria-current=page])]:text-ink-2 [&_[data-part=sidebar-nav-link]:not([aria-current=page])_svg]:text-muted",
      "[&_[data-part=sidebar-nav-link][aria-current=page]]:bg-panel dark:[&_[data-part=sidebar-nav-link][aria-current=page]]:bg-selected [&_[data-part=sidebar-nav-link][aria-current=page]]:text-ink [&_[data-part=sidebar-nav-link][aria-current=page]]:shadow-sm [&_[data-part=sidebar-nav-link][aria-current=page]]:ring-1 [&_[data-part=sidebar-nav-link][aria-current=page]]:ring-line [&_[data-part=sidebar-nav-link][aria-current=page]_svg]:text-ink",
      # the group label: 12.5, muted, 16px above
      "[&_[data-part=sub-nav-button]]:pt-4 [&_[data-part=sidebar-nav-heading]]:pt-4",
      @floating_midone_submenu
    ]

  defp floating_main_class("screen"),
    do:
      "flex min-h-0 min-w-0 flex-1 flex-col overflow-y-auto rounded-[18px] border border-line bg-page p-0 shadow-sm dark:bg-panel"

  defp floating_main_class(_),
    do:
      "flex min-w-0 flex-1 flex-col overflow-clip rounded-[18px] border border-line bg-page p-0 shadow-sm dark:bg-panel"

  # the page: rail | main | aside on `bg-app`; below `md` one column with room under it for the
  # bottom bar of the rail (64px + 14px of margin + air); the aside docks as a column from `lg`
  #
  # The rail column is `--lu-rail-w` and the change of its width is animated on the grid
  # (`grid-template-columns`, 200ms): nothing animates `width`, so the page is laid out by the grid
  # and not by each frame of a growing box.
  defp aurora_class(aside?, side?, class, edge?) do
    cx([
      "grid min-h-dvh gap-2.5 bg-app p-2.5 text-ink max-md:pb-24",
      if(side?,
        do: "md:grid-cols-[auto_minmax(0,1fr)]",
        else: "md:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)]"
      ),
      aside? && side? && "lg:grid-cols-[auto_minmax(0,1fr)_440px]",
      aside? && !side? && "lg:grid-cols-[var(--lu-rail-w,auto)_minmax(0,1fr)_440px]",
      @aurora_cols_motion,
      @aurora_rail_w,
      edge? && "max-md:p-0 max-md:pb-24",
      class
    ])
  end

  # the chrome alone (`sticky`): the rail fixed where the grid has it (20px from the edges), as wide
  # as `--lu-rail-w`, over the empty first column of `shell_main/1`; below `md` the rail is the
  # bottom bar by itself
  defp aurora_sticky_class do
    [
      "text-ink max-md:contents md:fixed md:top-2.5 md:bottom-2.5 md:left-2.5 md:z-30 md:w-[var(--lu-rail-w,auto)]",
      "md:transition-[width] md:duration-200 md:ease-[cubic-bezier(.2,.8,.2,1)] motion-reduce:transition-none",
      @aurora_rail_w
    ]
  end

  # the page of a sticky shell: the same grid, with the first column left empty for the fixed rail
  defp shell_page_class(rail, aside?, class) do
    cx([
      "grid min-h-dvh gap-2.5 bg-app p-2.5 text-ink max-md:pb-24 md:grid-cols-[var(--lu-rail-w,232px)_minmax(0,1fr)]",
      aside? && "lg:grid-cols-[var(--lu-rail-w,232px)_minmax(0,1fr)_440px]",
      @aurora_cols_motion,
      if(rail == "compact",
        do: "[--lu-rail-w:48px]",
        else: "in-data-[collapsed]:[--lu-rail-w:var(--lu-rail-collapsed-w,48px)]"
      ),
      class
    ])
  end

  # `contain: layout paint`: what happens inside the panel (and the panel growing when the rail
  # collapses) is laid out and painted inside it. Paint containment clips at the padding box, so
  # 3px of padding with the same negative margin keep the panel where it was and its shadow whole.
  # A `:panel_tab` rises above the `<main>`, where the paint containment would clip it: with it there is none.
  defp shell_main_class(contain?, dock?, room?) do
    cx([
      aurora_main_class(dock?, room?),
      contain? && "-m-[3px] p-[3px] [contain:layout_paint]"
    ])
  end

  defp shell_main_panel_class(tabs?, focus?, main_class, padded?) do
    cx([aurora_panel_class(tabs?, nil, false, padded?), focus? && "outline-none", main_class])
  end

  # A `:panel_tab`: the box of the page carries the tab and its outline (`data-panel-tab="dock"`, read by
  # `impersonation_banner/1`), unless folder tabs are on the panel already (then it is a card above them).
  # `room?`: nothing above the page to rise over, so it leaves 36px. Below `xl` the tab is a row at the top of
  # the box, so the panel under it loses its top corners and line.
  @panel_dock "relative rounded-lg bg-page dark:bg-panel [--lu-panel-tab-inset:0px] max-xl:[&>[data-part=shell-panel]]:rounded-t-none max-xl:[&>[data-part=shell-panel]]:border-t-0"

  defp panel_dock?(panel_tab, tabs, tabs_end),
    do: panel_tab != [] and tabs == [] and tabs_end == []

  defp aurora_main_class(dock?, room?) do
    cx([
      "flex min-h-0 min-w-0 flex-1 flex-col",
      dock? && [@panel_dock, room? && "xl:mt-9"]
    ])
  end

  # The page of `layout="floating"`, apart because a `:panel_tab` needs a box around it: `<main>` clips
  # (or scrolls) what is inside.
  defp floating_main(assigns) do
    ~H"""
    <main data-part="shell-main" class={cx([floating_main_class(@height), @main_class])}>
      {render_slot(@banner)}
      {render_slot(@topbar)}
      {render_slot(@inner_block)}
      <div
        :if={@status?}
        data-part="shell-status"
        class="sticky bottom-0 z-10 mt-auto flex-none bg-page dark:bg-panel"
      >
        {render_slot(@status)}
      </div>
    </main>
    """
  end

  # the panel: radius 24 on the four corners; with tabs it loses the top-left corner and the
  # border, to merge with the active tab (which is `bg-panel` too)
  #
  # `panel_padded={false}`: the same panel without `p-4 md:p-6` (a class in `main_class` cannot take
  # `md:p-6` out: it comes later in the generated CSS)
  defp aurora_panel_class(tabs?, main_class, edge?, padded?) do
    cx([
      if(padded?, do: @aurora_panel, else: @aurora_panel_flush),
      if(tabs?, do: "rounded-tl-none", else: "border border-line-card/70"),
      edge? && "max-md:rounded-none max-md:border-0 max-md:shadow-none",
      main_class
    ])
  end

  # `--lu-sidebar-w`: the current width of the left menu, for whoever centres something on the
  # main area (`bulk_bar` with `offset="auto"`). It follows the root's `is-sidebar-open` class (the
  # hook toggles it) and a collapsed menu (`data-collapsed`). The widths are the kit's defaults per
  # layout; an app with a different menu overrides `--lu-sidebar-open-w`, `--lu-sidebar-closed-w`
  # and `--lu-sidebar-collapsed-w`.
  #
  # Data mode with `format="aurora"`: the card is `--lu-sidebar-open-w` (248px) plus its 16px left
  # margin when open, and `--lu-rail-collapsed` (64px) when collapsed, as `sidebar/1` draws it.
  defp side_width_classes(layout, format, slot?) do
    if not slot? and format in ["aurora", :aurora] do
      [
        "[--lu-sidebar-w:calc(var(--lu-sidebar-open-w,248px)_+_16px)]",
        "not-[.open]:[--lu-sidebar-w:var(--lu-sidebar-closed-w,var(--lu-rail-collapsed,64px))]",
        "has-[aside[data-collapsed]]:[--lu-sidebar-w:var(--lu-sidebar-collapsed-w,var(--lu-rail-collapsed,64px))]"
      ]
    else
      side_width_classes(layout)
    end
  end

  defp side_width_classes(layout) do
    {open, closed} = side_widths(layout)

    [
      "[--lu-sidebar-w:var(--lu-sidebar-open-w,#{open}px)]",
      "not-[.open]:[--lu-sidebar-w:var(--lu-sidebar-closed-w,#{closed}px)]",
      "has-[aside[data-collapsed]]:[--lu-sidebar-w:var(--lu-sidebar-collapsed-w,60px)]"
    ]
  end

  defp side_widths("sideblock"), do: {260, 0}
  defp side_widths("horizontal"), do: {0, 0}
  defp side_widths("minimal"), do: {60, 60}
  defp side_widths(_), do: {248, 60}

  defp min_height_class(_full, h, _fill) when is_binary(h), do: "min-h-(--lu-shell-min)"
  defp min_height_class(true, _, "parent"), do: "min-h-0 flex-1"
  defp min_height_class(true, _, _), do: "min-h-screen"
  defp min_height_class(false, _, _), do: "min-h-[520px]"

  # `min_height` goes through a variable; the caller's own `style` is kept
  defp shell_style(%{min_height: h, aside_mode: mode, aside: aside, aside_width: w, rest: rest}) do
    [
      h && "--lu-shell-min:#{h}",
      (mode == "push" and aside != []) && "--lu-aside-size:#{w}",
      rest[:style]
    ]
    |> Enum.filter(&is_binary/1)
    |> case do
      [] -> nil
      parts -> Enum.join(parts, ";")
    end
  end

  defp float_gap("auto", true), do: "xl"
  defp float_gap("auto", false), do: "sm"
  defp float_gap(gap, _full), do: gap

  defp float_shadow("auto", true), do: "xs"
  defp float_shadow("auto", false), do: "sm"
  defp float_shadow(shadow, _full), do: shadow

  defp wire_dot(on? \\ false),
    do: ["block size-2.5 rounded-[3px]", if(on?, do: "bg-accent-500", else: "bg-line-strong")]

  # one bar of the wireframe: width in `w`, `on` takes the accent
  attr :w, :string, default: nil
  attr :h, :string, default: "h-[7px]"
  attr :on, :boolean, default: false
  attr :class, :string, default: nil

  defp wi(assigns) do
    ~H"""
    <i
      data-part="wire-item"
      class={[
        "block rounded-[4px]",
        @h,
        if(@on, do: "bg-accent-500", else: "bg-line-strong"),
        @w,
        @class
      ]}
    ></i>
    """
  end

  attr :layout, :string, required: true
  attr :loop, :boolean, default: false

  defp wire_side(assigns) do
    ~H"""
    <div
      data-part="shell-wire-side"
      class={
        cx([
          "flex flex-none flex-col gap-1.5 px-2 py-2.5",
          side_look(@layout),
          @loop &&
            "animate-[mo-sbw_6s_cubic-bezier(.4,0,.2,1)_infinite] overflow-hidden [&_i]:min-w-2.5"
        ])
      }
    >
      <.wi w="w-[70%]" /><.wi on /><.wi /><.wi w="w-[80%]" /><.wi w="w-[60%]" />
    </div>
    """
  end

  defp side_look("sideblock"),
    do: "m-2 w-[26%] rounded-md bg-panel shadow-[0_0_0_1px_var(--lu-line)]"

  defp side_look("rail"), do: "w-[26%] border-l border-line"
  defp side_look(_), do: "w-[30%]"

  attr :nav, :boolean, default: false

  defp wire_bar(%{nav: true} = assigns) do
    ~H"""
    <div
      data-part="wire-bar"
      class="flex h-[22px] items-center gap-1.5 border-b border-line bg-page px-2.5 dark:bg-panel"
    >
      <.wi w="w-[8%]" /><.wi w="w-[8%]" on /><.wi w="w-[8%]" /><.wi w="w-[10%]" class="ml-auto" />
    </div>
    """
  end

  defp wire_bar(assigns) do
    ~H"""
    <div
      data-part="wire-bar-simple"
      class="flex h-[22px] items-center gap-1.5 border-b border-line bg-page px-2.5 dark:bg-panel"
    >
      <.wi w="w-[18%]" /><.wi w="w-[10%]" class="ml-auto" />
    </div>
    """
  end

  attr :framed, :boolean, default: false

  defp wire_main(assigns) do
    ~H"""
    <div
      data-part="wire-main"
      class={[
        "flex flex-1 flex-col gap-[7px] bg-page p-2.5 dark:bg-panel",
        @framed && "rounded-md shadow-[0_0_0_1px_var(--lu-line),var(--lu-shadow-sm)]"
      ]}
    >
      <.wi h="h-[9px]" w="w-[40%]" />
      <div data-part="wire-main-cards" class="grid grid-cols-3 gap-1.5">
        <b data-part="wire-main-card" class="block h-[34px] rounded-[6px] bg-sunken"></b><b
          data-part="wire-main-card"
          class="block h-[34px] rounded-[6px] bg-sunken"
        ></b><b data-part="wire-main-card" class="block h-[34px] rounded-[6px] bg-sunken"></b>
      </div>
      <.wi w="w-[80%]" /><.wi w="w-[60%]" />
    </div>
    """
  end

  ## Shared look (public for `Sidebar`, `Navbar` and the other shell parts; not part of the API)

  @tbtn "relative grid size-9 cursor-pointer place-items-center rounded-md border border-line-card/70 bg-panel text-ink transition-colors duration-150 hover:bg-hover [&_svg]:size-4"
  @tbtn_dot "after:absolute after:top-2 after:right-2 after:size-1.5 after:rounded-full after:shadow-[0_0_0_2px_var(--lu-bg-panel)] after:content-['']"
  # `warn` is the canvas's fixed amber (`.lu-tbtn.dot.warn`), the same as the warning counter
  @tbtn_dot_tone LedgerUI.Helpers.tone_map(%{
                   "neg" => "after:bg-neg",
                   "warn" => "after:bg-[#f59e0b]",
                   "pos" => "after:bg-pos"
                 })

  @doc false
  # The 36px bordered button of the top bar (32px with `size: :sm`, radius 8) (`dot`: something unread; `tone`: its color, `neg|warn|pos`).
  def tbtn_classes(opts \\ [])
  def tbtn_classes(dot?) when is_boolean(dot?) or is_nil(dot?), do: tbtn_classes(dot: dot?)

  def tbtn_classes(opts) do
    [
      tbtn_radius(
        if(opts[:size] == :sm,
          do:
            String.replace(@tbtn, "size-9 ", "size-8 ")
            |> String.replace("rounded-md", "rounded-sm"),
          else: @tbtn
        ),
        opts[:radius]
      ),
      opts[:dot] && [@tbtn_dot, Map.get(@tbtn_dot_tone, opts[:tone] || "neg", "after:bg-neg")]
    ]
  end

  defp tbtn_radius(classes, :lg),
    do: String.replace(classes, ~r/rounded-(lg|md)/, "rounded-[12px]")

  defp tbtn_radius(classes, _), do: classes

  # Everything under a collapsible menu (`group/side`) reads `data-collapsed`.
  @subnav "group/subnav flex w-[248px] flex-none flex-col gap-0.5 border-l border-line px-2.5 py-3.5"
  @subnav_title "mx-2.5 mb-3 mt-1 text-[16px] font-semibold"

  @doc false
  def subnav_classes, do: @subnav

  @doc false
  def subnav_title_classes, do: @subnav_title

  # Inside the shell the header sticks to the top (and blurs what scrolls under it).
  @topbar "flex shrink-0 items-center border-b border-line " <>
            "group-not-[.is-header-not-sticky]/shell:sticky group-not-[.is-header-not-sticky]/shell:top-0 group-not-[.is-header-not-sticky]/shell:z-30 group-not-[.is-header-not-sticky]/shell:bg-page dark:group-not-[.is-header-not-sticky]/shell:bg-panel " <>
            "group-[.is-header-blur:not(.is-header-not-sticky)]/shell:bg-[color-mix(in_srgb,var(--lu-bg-page)_82%,transparent)] dark:group-[.is-header-blur:not(.is-header-not-sticky)]/shell:bg-[color-mix(in_srgb,var(--lu-bg-panel)_82%,transparent)] group-[.is-header-blur:not(.is-header-not-sticky)]/shell:backdrop-blur-[8px]"

  @doc false
  def topbar_classes, do: @topbar

  @side_hidden "group-data-[collapsed]/side:hidden"

  @doc false
  def side_hidden, do: @side_hidden

  @nav_item "flex w-full items-center gap-[11px] rounded-md border-0 pr-2.5 text-left no-underline focus-visible:shadow-focus-control focus-visible:outline-none " <>
              "[&_svg:not([data-part=nav-caret])]:size-[19px] " <>
              "group-data-[collapsed]/side:relative group-data-[collapsed]/side:justify-center group-data-[collapsed]/side:gap-0 group-data-[collapsed]/side:p-0 group-data-[collapsed]/side:text-[0px]"
  @nav_on "bg-panel text-ink shadow-xs ring-1 ring-line [&_svg]:text-accent-content dark:bg-selected"
  # `color`: the active item takes the soft fill and the ink of the color (`LedgerUI.Color`); the icon keeps the accent ink, as in the canvas
  @nav_on_color "bg-(--c-soft) text-(--c-ink) shadow-xs ring-1 ring-line [&_svg]:text-accent-content"
  @nav_off "bg-transparent text-ink-2 hover:bg-hover hover:text-ink [&_svg:not([data-part=nav-caret])]:text-ink-2"
  @nav_r "ml-auto inline-flex items-center gap-1.5 text-[12.5px] font-normal tabular-nums text-muted group-data-[lu-subnav]/subnav:font-mono group-data-[lu-subnav]/subnav:text-[12px]"

  # The Panelo active button is `ink` at 8%; the older palettes (`ledger`, `classic`, `crepusculo`, `midone`) keep `bg-selected`.
  @rail_on "bg-ink/8 [[data-palette=ledger]_&]:bg-selected [[data-palette=classic]_&]:bg-selected [[data-palette=crepusculo]_&]:bg-selected midone:bg-selected"
  @on_rail @rail_on <> " text-ink"
  @off_rail "bg-transparent text-muted hover:bg-hover hover:text-ink"
  @on_tabs "text-ink shadow-[inset_0_-2px_0_var(--lu-ink)] after:absolute after:inset-x-0 after:-bottom-px after:h-0.5 after:rounded-[2px] after:bg-ink after:content-['']"
  @off_tabs "text-muted hover:text-ink"

  @doc false
  # The attributes that turn a menu container into a `LedgerUI.ActiveLink` (the active item is marked
  # on the client from `data-lu-match`). `kind` picks the classes of the active and of the other items:
  # `:nav` (`sidebar_nav_link`, `rail_link`, `navbar_links`), `:rail` (`main_sidebar_link`) or `:tabs`
  # (`navbar_tabs`). With `false` there is nothing to add.
  def active_link_attrs(false, _kind), do: %{}
  def active_link_attrs(nil, _kind), do: %{}

  def active_link_attrs(true, :nav),
    do: hook_attrs(@nav_on, @nav_off)

  def active_link_attrs(true, :rail),
    do: hook_attrs(@on_rail, @off_rail)

  def active_link_attrs(true, :tabs),
    do: hook_attrs(@on_tabs, @off_tabs)

  def active_link_attrs(true, :tab_bar),
    do: hook_attrs("text-accent-content", "text-muted")

  defp hook_attrs(on, off),
    do: %{
      "phx-hook" => "LedgerUI.ActiveLink",
      "data-lu-active-class" => on,
      "data-lu-inactive-class" => off
    }

  @doc false
  # A link/button of a menu. `sub`: a child item; `hnav`: the auto-width 34px item of the horizontal
  # navigation; `slim`: the 32px item of the top bar links.
  def nav_item_classes(opts \\ [])

  # `card: true` is the item of `sidebar format="card"` (the Panelo board): 30px, radius 8, 13.5px / 500
  # ink 75% (400; the active one and the account items are 500), the active one ink 5% and `ink`; a `sub` is 28px, indented 34px, `muted`, 400.
  def nav_item_classes(opts) when is_list(opts) and opts != [] do
    if opts[:card], do: card_item_classes(opts), else: base_item_classes(opts)
  end

  def nav_item_classes(opts), do: base_item_classes(opts)

  @card_item "flex w-full items-center gap-2.5 rounded-sm border-0 px-2 text-left text-[13.5px] no-underline focus-visible:shadow-focus-control focus-visible:outline-none [&_svg:not([data-part=nav-caret])]:size-4"
  @card_on "bg-ink/5 text-ink [&_svg:not([data-part=nav-caret])]:text-ink"
  @card_off "bg-transparent text-ink/75 hover:bg-hover hover:text-ink [&_svg:not([data-part=nav-caret])]:text-muted"
  @card_sub_off "bg-transparent text-ink/60 hover:bg-hover hover:text-ink"

  defp card_item_classes(opts) do
    sub = opts[:sub]

    [
      @card_item,
      cond do
        opts[:on] -> @card_on
        sub -> @card_sub_off
        true -> @card_off
      end,
      if(opts[:disabled], do: "cursor-not-allowed opacity-45", else: "cursor-pointer"),
      cond do
        sub -> "h-7 pl-[34px] font-normal"
        opts[:on] || opts[:account] -> "h-[30px] font-medium"
        true -> "h-[30px] font-normal"
      end
    ]
  end

  defp base_item_classes(opts) do
    sub = opts[:sub]

    [
      @nav_item,
      if(opts[:on], do: if(opts[:color], do: @nav_on_color, else: @nav_on), else: @nav_off),
      opts[:color] && LedgerUI.Color.vars(opts[:color]),
      if(opts[:disabled], do: "cursor-not-allowed opacity-45", else: "cursor-pointer"),
      cond do
        opts[:tight] ->
          "h-8 pl-2.5 text-[14px] font-normal"

        opts[:hnav] ->
          "!w-auto h-[34px] text-[14.5px] font-medium pl-2.5"

        opts[:slim] ->
          "!w-auto h-8 text-[14.5px] font-medium pl-2.5"

        sub ->
          "h-8 pl-10 text-[14px] font-normal group-data-[lu-subnav]/subnav:h-9"

        true ->
          "h-9 pl-2.5 text-[14.5px] font-medium group-data-[lu-subnav]/subnav:h-9 group-data-[lu-subnav]/subnav:text-[14px]"
      end,
      sub && @side_hidden
    ]
  end

  @doc false
  # The count of an item with `count_style: "dot"`: the 7px accent dot (hidden when the menu collapses, as a count is).
  def nav_dot_classes, do: ["ml-auto size-[7px] rounded-full bg-accent-500", @side_hidden]

  @doc false
  # The `r` of an item: a count, a mark, a keyboard hint (`alert`: the red dot before it).
  def nav_r_classes(alert? \\ false) do
    if alert? do
      # the red dot stays when the menu collapses: pinned to the item
      [
        @nav_r,
        "text-neg before:size-1.5 before:rounded-full before:bg-neg before:content-['']",
        "group-data-[collapsed]/side:absolute",
        "group-data-[collapsed]/side:m-0",
        "group-data-[collapsed]/side:inline-flex"
      ]
    else
      [@nav_r, @side_hidden]
    end
  end

  @doc false
  # An `r` that shows only as a dot when the menu collapses (`lu-sb-badge`).
  def nav_badge_classes do
    [
      @nav_r,
      "group-data-[collapsed]/side:absolute",
      "group-data-[collapsed]/side:top-1.5",
      "group-data-[collapsed]/side:right-2",
      "group-data-[collapsed]/side:block",
      "group-data-[collapsed]/side:size-2",
      "group-data-[collapsed]/side:rounded-full",
      "group-data-[collapsed]/side:bg-neg",
      "group-data-[collapsed]/side:p-0",
      "group-data-[collapsed]/side:text-[0px]"
    ]
  end

  @doc false
  def nav_caret_classes,
    do:
      "ml-auto size-3.5 text-subtle transition-transform duration-150 group-aria-[expanded=false]/exp:-rotate-90 " <>
        @side_hidden

  @doc false
  # The small title over a group of items.
  def nav_h_classes(upper? \\ false) do
    [
      "flex items-center gap-1 px-2.5 pb-1.5 pt-3.5 font-medium text-muted",
      if(upper?,
        do: "font-mono text-[11px] uppercase tracking-[.06em]",
        else: "text-[12.5px]"
      ),
      @side_hidden
    ]
  end

  @doc false
  def nav_sep_classes, do: "mx-1 my-2.5 h-px bg-line"

  @doc false
  # The workspace / brand box (`mb`: the margin under it).
  def ws_classes(opts \\ []) do
    [
      "flex items-center gap-2.5 overflow-hidden rounded-lg p-2",
      opts[:mb] || "mb-2.5",
      if(opts[:bare],
        do: "cursor-default",
        else: "cursor-pointer border border-line bg-panel shadow-xs"
      ),
      "group-data-[collapsed]/side:justify-center",
      "group-data-[collapsed]/side:p-1",
      opts[:collapsed_gap] && "group-data-[collapsed]/side:gap-[14px]"
    ]
  end

  @doc false
  def ws_logo_classes(tone \\ :inverse),
    do: [
      "relative grid size-9 flex-none place-items-center rounded-md text-[12.5px] leading-4",
      if(tone == :accent,
        do: "bg-accent-soft font-semibold text-accent-content",
        else: "bg-inverse text-on-inverse"
      )
    ]

  @doc false
  # (its `span` rule reaches the text box too: the name inherits the muted colour)
  def ws_text_classes,
    do: ["flex min-w-0 flex-1 flex-col text-[12.5px] leading-4 text-muted", @side_hidden]

  @doc false
  def ws_name_classes, do: "truncate text-[15px] font-semibold leading-[19px]"

  @doc false
  def ws_sub_classes, do: "truncate text-[12.5px] leading-4 text-muted"

  @doc false
  def person_classes, do: ["flex min-w-0 items-center gap-2.5", @side_hidden]

  @doc false
  # The `t` box of a person: its `span` rule (muted, 12.5px, clipped) reaches this box too, so the
  # name inherits the muted colour.
  def person_text_classes,
    do:
      "flex min-w-0 flex-col overflow-hidden text-ellipsis whitespace-nowrap text-[12.5px] leading-[17px] text-muted"

  @doc false
  def person_name_classes, do: "truncate text-[14px] font-semibold leading-[19px]"

  @doc false
  def person_sub_classes, do: "truncate text-[12.5px] leading-[17px] text-muted"

  @doc false
  def user_classes,
    do: [
      "mt-1.5 flex items-center gap-2.5 border-t border-line px-2 py-2.5",
      "group-data-[collapsed]/side:justify-center",
      "group-data-[collapsed]/side:p-1"
    ]

  @rail_btn "relative grid size-[42px] cursor-pointer place-items-center border-0 [&_svg]:size-[21px]"

  @doc false
  # `:on`, `:off`, `:accent` (the active link of the minimized panel) or `:extra` (a round app).
  def rail_btn_classes(state) when is_boolean(state),
    do: rail_btn_classes(if(state, do: :on, else: :off))

  def rail_btn_classes(:on), do: [@rail_btn, "rounded-md text-ink", @rail_on]

  def rail_btn_classes(:off),
    do: [@rail_btn, "rounded-md bg-transparent text-muted hover:bg-hover hover:text-ink"]

  def rail_btn_classes(:accent),
    do: [@rail_btn, "rounded-md bg-panel text-ink shadow-xs ring-1 ring-line"]

  def rail_btn_classes(:extra), do: [@rail_btn, "rounded-full text-white"]

  @doc false
  def rail_count_classes(tone \\ "neg"),
    do: [
      "absolute right-px top-0.5 inline-grid h-4 min-w-4 place-items-center rounded-[5px] px-[5px] text-[10px] font-semibold tabular-nums",
      if(tone_short(tone) == "warn",
        do: "bg-[#f59e0b] text-[#1b1300]",
        else: "bg-neg-count text-on-neg-count"
      )
    ]

  @doc false
  def rail_logo_classes,
    do: "relative mb-3.5 grid size-10 place-items-center rounded-md bg-inverse text-on-inverse"

  @doc false
  # The search field of the top bars: a box whose real `<input>` (or static text) fills it.
  def search_box_classes(size \\ :header, icon_tone \\ :ink) do
    [
      "flex min-w-0 items-center gap-2 border border-transparent bg-sunken",
      if(size == :sm, do: "px-2.5", else: "px-3"),
      "text-ink focus-within:border-focus-ring focus-within:bg-panel focus-within:shadow-focus-field",
      if(icon_tone == :muted, do: "[&>svg]:text-muted", else: "[&>svg]:text-ink"),
      case size do
        :header -> "h-10 rounded-[12px]"
        :tall -> "h-[38px] rounded-md"
        :sm -> "h-8 rounded-[8px]"
        _ -> "h-9 rounded-md"
      end
    ]
  end

  @doc false
  def search_input_classes,
    do:
      "h-full min-w-0 flex-1 appearance-none border-0 bg-transparent p-0 text-[14px] outline-0 [&::-webkit-search-cancel-button]:appearance-none"

  @doc false
  def spinner_classes,
    do:
      "inline-block size-5 flex-none animate-[lu-spin_.7s_linear_infinite] rounded-full border-2 border-selected border-t-accent-500"

  @doc false
  def media_icon_classes(tone) do
    [
      "inline-grid size-8 flex-none place-items-center rounded-md",
      case tone do
        "acc" -> "bg-accent-soft text-accent-content"
        "pos" -> "bg-pos-soft text-pos"
        "neg" -> "bg-neg-soft text-neg"
        "warn" -> "bg-warn-soft text-warn"
        "info" -> "bg-info-soft text-info"
        _ -> "bg-sunken text-ink-2"
      end
    ]
  end

  ## Main sidebar (icon rail)

  attr :id, :string, default: "main-sidebar"

  attr :current, :any,
    default: nil,
    doc: "The current path (matched against each item's link), or an item's `name`."

  attr :centered, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global

  attr :active_link, :boolean,
    default: false,
    doc:
      "Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match` of each item; needs an `id`."

  slot :bottom

  slot :item do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :match, :string, doc: "The path (prefix) that makes the item active on the client."
    attr :label, :string
    attr :icon, :string, doc: "The name of the icon the link shows (or put it in the slot)."
    attr :name, :any, doc: "Marks the item as active when `current` is this name."
    attr :active, :boolean
    attr :class, :any
    attr :style, :string
    attr :count, :any, doc: "A counter badge on the corner of the button."
    attr :count_tone, :string, doc: "`neg` (default) or `warn`."
    attr :id, :string, doc: "The `id` of the link (to target it from the app or a test)."

    attr :tip, :string,
      doc:
        "A tooltip (the name of the module) shown to the right of the button on hover or focus: the light mode of `tip/1`. When any item has it the rail is its own `tip_host/1` (the `LedgerUI.Tip` hook on the `<nav>`, so it needs its `id`): no setup in the app. Without it, no tooltip and the same HTML as before."
  end

  slot :logo do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :src, :string
    attr :alt, :string
  end

  @doc "The main sidebar: the icon rail with the logo, the section links and the bottom links."
  def main_sidebar(assigns) do
    assigns =
      assign(
        assigns,
        :host_attrs,
        if(Enum.any?(assigns.item, & &1[:tip]), do: Tooltip.host_attrs(), else: %{})
      )

    ~H"""
    <nav
      id={@id}
      data-part="main-sidebar"
      class={cx(["flex w-16 flex-none flex-col items-center gap-1.5 py-3", @class])}
      {active_link_attrs(@active_link, :rail)}
      {@host_attrs}
      {@rest}
    >
      <%= for l <- @logo do %>
        <a
          :if={link_to(l)}
          {anchor(link_to(l))}
          data-part="main-sidebar-logo"
          class={rail_logo_classes()}
        >
          <img
            :if={l[:src]}
            data-part="main-sidebar-img"
            src={l.src}
            alt={l[:alt] || ""}
            class="absolute inset-0 size-full rounded-[inherit] object-cover"
          />
          {render_slot(l)}
        </a>
        <span :if={!link_to(l)} data-part="main-sidebar-logo" class={rail_logo_classes()}>
          <img
            :if={l[:src]}
            data-part="main-sidebar-logo-image"
            src={l.src}
            alt={l[:alt] || ""}
            class="absolute inset-0 size-full rounded-[inherit] object-cover"
          />
          {render_slot(l)}
        </span>
      <% end %>
      <div :if={@centered} data-part="main-sidebar-spacer" class="min-w-0 flex-1"></div>
      <.rail_tip :for={item <- @item} tip={item[:tip]}>
        <.main_sidebar_link
          id={item[:id]}
          label={item[:label]}
          active={
            item[:active] || (item[:name] != nil and to_string(item[:name]) == to_string(@current))
          }
          current={@current && to_string(@current)}
          class={item[:class]}
          count={item[:count]}
          count_tone={item[:count_tone] || "neg"}
          match={item[:match]}
          {style_attr(item[:style])}
          href={item[:href]}
          navigate={item[:navigate]}
          patch={item[:patch]}
        >
          <.icon :if={item[:icon]} name={item[:icon]} />{item[:inner_block] && render_slot(item)}
        </.main_sidebar_link>
      </.rail_tip>
      <div :if={@bottom != [] or @centered} data-part="main-sidebar-spacer" class="min-w-0 flex-1">
      </div>
      {render_slot(@bottom)}
    </nav>
    """
  end

  attr :tip, :string, default: nil
  slot :inner_block, required: true

  # The light tooltip of a rail item (to its right); without `tip` it renders the link as it is.
  defp rail_tip(%{tip: nil} = assigns), do: ~H|{render_slot(@inner_block)}|

  defp rail_tip(assigns) do
    ~H"""
    <.tip text={@tip} placement="right">{render_slot(@inner_block)}</.tip>
    """
  end

  attr :label, :string, default: nil, doc: "The tooltip and the accessible name."
  attr :active, :boolean, default: false
  attr :current, :string, default: nil
  attr :count, :any, default: nil, doc: "A counter badge on the corner of the button."

  attr :count_tone, :string,
    default: "neg",
    values: ~w(neg warn),
    doc: "The color of the counter."

  attr :match, :string,
    default: nil,
    doc: "The path (prefix) that makes the link active on the client."

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(href navigate patch method replace)
  slot :inner_block, required: true

  @doc "One icon link of the main sidebar."
  def main_sidebar_link(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:on, assigns.active or current?(assigns.rest, assigns.current))
      |> assign(:to, link_to(assigns.rest))
      |> assign(
        :anchor,
        link_to(assigns.rest) &&
          LedgerUI.LinkAttrs.resolve(assigns.rest, [
            "data-part",
            "class",
            "aria-label",
            "aria-current",
            "data-lu-match"
          ])
      )

    assigns =
      settle(assigns, changed0, on: [:active, :rest, :current], to: [:rest], anchor: [:rest])

    ~H"""
    <a
      :if={@to}
      data-part="main-sidebar-link"
      class={cx([rail_btn_classes(@on), @class])}
      aria-label={@label}
      aria-current={@on && "page"}
      data-lu-match={@match}
      {@anchor}
    >
      {render_slot(@inner_block)}<span
        :if={@count not in [nil, false]}
        data-part="main-sidebar-link-count"
        class={rail_count_classes(@count_tone)}
      >{@count}</span>
    </a>
    <button
      :if={!@to}
      type="button"
      data-part="main-sidebar-link"
      class={cx([rail_btn_classes(@on), @class])}
      aria-label={@label}
      {@rest}
    >
      {render_slot(@inner_block)}<span
        :if={@count not in [nil, false]}
        data-part="main-sidebar-link-count"
        class={rail_count_classes(@count_tone)}
      >{@count}</span>
    </button>
    """
  end

  attr :id, :string, required: true
  attr :src, :string, required: true
  attr :alt, :string, default: nil
  attr :name, :string, required: true
  attr :subtitle, :string, default: nil

  attr :status, :string,
    default: "success",
    values: [nil, "", "success", "warning", "error", "info", "neutral"]

  attr :href, :string, default: nil
  attr :navigate, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :footer

  slot :item do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :method, :string
    attr :color, :string
    attr :title, :string
    attr :description, :string
  end

  @status_class %{
    "success" => "online",
    "warning" => "away",
    "error" => "busy",
    "info" => "info",
    "neutral" => "offline"
  }

  @doc "The avatar at the bottom of the main sidebar and the profile box it opens on its right."
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def sidebar_profile(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, alt: "shell.avatar")

    assigns = assign(assigns, :st, @status_class[assigns.status || ""])
    box = "#{assigns.id}-box"
    assigns = assign(assigns, :box, box)
    assigns = settle(assigns, changed0, st: [:status], box: [:id])

    ~H"""
    <div
      id={@id}
      data-part="sidebar-profile"
      class={cx(["relative", @class])}
      phx-click-away={JS.set_attribute({"hidden", ""}, to: "##{@box}")}
      {@rest}
    >
      <button
        data-part="sidebar-profile-button"
        type="button"
        aria-haspopup="menu"
        aria-controls={@box}
        aria-label={@name}
        class={rail_btn_classes(false)}
        phx-click={JS.toggle_attribute({"hidden", "hidden"}, to: "##{@box}")}
      >
        <.avatar src={@src} alt={@alt} size="36" status={@st} />
      </button>
      <div
        id={@box}
        data-part="sidebar-profile-box"
        class={
          cx([
            Dropdown.pop_classes(),
            "absolute bottom-0 left-[calc(100%+8px)] z-50 w-[260px] text-left"
          ])
        }
        role="menu"
        hidden
      >
        <div data-part="sidebar-profile-head" class={[person_classes(), "px-2.5 py-2"]}>
          <.avatar src={@src} alt={@alt} size="40" />
          <span data-part="sidebar-profile-text" class={person_text_classes()}>
            <b data-part="sidebar-profile-name" class={person_name_classes()}>{@name}</b>
            <span :if={@subtitle} data-part="sidebar-profile-sub" class={person_sub_classes()}>{@subtitle}</span>
          </span>
        </div>
        <div data-part="sidebar-profile-separator" class={Dropdown.separator_classes()}></div>
        <a
          :for={item <- @item}
          data-part="sidebar-profile-link"
          {anchor(link_to(item), method: item[:method])}
          role="menuitem"
          class={Dropdown.item_classes(media: true)}
          phx-click={JS.set_attribute({"hidden", ""}, to: "##{@box}")}
        >
          <span
            data-part="sidebar-profile-item-icon"
            class={media_icon_classes(item_tone(item[:color]))}
          >{render_slot(item)}</span>
          <span data-part="sidebar-profile-item-text" class="flex flex-col leading-[17px]">
            <span>{item[:title]}</span>
            <small
              :if={item[:description]}
              data-part="sidebar-profile-item-description"
              class="text-[12px] text-muted"
            >{item[:description]}</small>
          </span>
        </a>
        <div :if={@footer != []} data-part="sidebar-profile-footer" class="p-1.5">
          {render_slot(@footer)}
        </div>
      </div>
    </div>
    """
  end

  ## Sidebar panel

  attr :title, :string,
    default: nil,
    doc: "The heading. Without it (and without `:header_action`) there is no header at all."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  slot :header_action,
    doc:
      "A control beside the title (a button that collapses the sub menu). With it the header is a row (`data-part=\"sidebar-panel-header\"`) with the title at the start and the action at the end; without it the title is rendered as before."

  @doc "The sidebar panel next to the main sidebar: its title and the scrolling body."
  def sidebar_panel(assigns) do
    ~H"""
    <div data-part="sidebar-panel" data-lu-subnav class={cx([subnav_classes(), @class])} {@rest}>
      <.panel_title :if={bare?(@title, @header_action)} title={@title} />
      <div
        :if={@header_action != []}
        data-part="sidebar-panel-header"
        class="flex items-center justify-between gap-2"
      >
        <.panel_title :if={@title} title={@title} />
        <div data-part="sidebar-panel-header-action" class="ml-auto flex flex-none items-center">
          {render_slot(@header_action)}
        </div>
      </div>
      {render_slot(@inner_block)}
    </div>
    """
  end

  # the plain title (no header row) only when there is a title and no action beside it
  defp bare?(title, header_action), do: title != nil and header_action == []

  defp panel_title(assigns),
    do: ~H|<h4 data-part="sidebar-panel-title" class={subnav_title_classes()}>{@title}</h4>|

  attr :active_link, :boolean,
    default: false,
    doc:
      "Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match` of each link; needs an `id`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "A list of the sidebar panel (or the sideblock)."
  def sidebar_nav(assigns) do
    ~H"""
    <nav
      data-part="sidebar-nav"
      class={cx(["flex flex-col gap-0.5", @class])}
      {active_link_attrs(@active_link, :nav)}
      {@rest}
    >
      {render_slot(@inner_block)}
    </nav>
    """
  end

  attr :active, :boolean, default: false
  attr :current, :string, default: nil

  attr :color, :string,
    default: nil,
    values: [nil | ~w(neutral primary secondary info success warning error)],
    doc:
      "The active link takes the soft fill and the ink of this color (default: the selected look)."

  attr :match, :string,
    default: nil,
    doc: "The path (prefix) that makes the link active on the client."

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(href navigate patch method replace)
  slot :inner_block, required: true
  slot :count, doc: "The count (or the key hint) at the end of the link."

  @doc "A plain link of the sidebar panel, active with `active` or when its path is `current`."
  def sidebar_nav_link(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:on, assigns.active or current?(assigns.rest, assigns.current))
      |> assign(
        :to,
        LedgerUI.LinkAttrs.resolve(assigns.rest, ["data-part", "class", "aria-current"])
      )

    assigns = settle(assigns, changed0, on: [:active, :rest, :current], to: [:rest])

    ~H"""
    <a
      data-part="sidebar-nav-link"
      class={cx([nav_item_classes(on: @on, color: @color), @class])}
      aria-current={@on && "page"}
      data-lu-match={@match}
      {@to}
    >
      {render_slot(@inner_block)}
      <.sidebar_nav_count :for={c <- @count}>{render_slot(c)}</.sidebar_nav_count>
    </a>
    """
  end

  slot :inner_block, required: true
  attr :class, :any, default: nil
  attr :rest, :global

  @doc "The count (or the key hint) at the end of a link of the sidebar panel (`<:count>` of `sidebar_nav_link/1` renders it)."
  def sidebar_nav_count(assigns) do
    ~H"""
    <span data-part="sidebar-nav-count" class={cx([nav_r_classes(), @class])} {@rest}>
      {render_slot(@inner_block)}
    </span>
    """
  end

  attr :icon, :string,
    default: nil,
    doc: "A small icon before the title (`chevron-down`, as in a group)."

  attr :upper, :boolean, default: false, doc: "Mono caps, as the heading of the rail."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The title over a group of links of the sidebar panel, with no toggle (`sidebar_nav_group/1` is the collapsible one)."
  def sidebar_nav_heading(assigns) do
    ~H"""
    <div data-part="sidebar-nav-heading" class={cx([nav_h_classes(@upper), @class])} {@rest}>
      <.icon :if={@icon} name={@icon} size="sm" />{render_slot(@inner_block)}
    </div>
    """
  end

  attr :id, :string, default: nil, doc: "Defaults to `sidebar-group-<label>`."
  attr :label, :string, required: true
  attr :open, :boolean, default: nil

  attr :name, :string,
    default: "sidebar-nav",
    doc: "Groups with the same name open one at a time."

  attr :current, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :item, required: true do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :active, :boolean
  end

  @doc "A collapsible group of the sidebar panel. It opens when one of its items is active (or with `open`)."
  def sidebar_nav_group(assigns) do
    changed0 = assigns.__changed__
    id = assigns.id || "sidebar-group-" <> slug(assigns.label)

    items =
      Enum.map(assigns.item, fn i ->
        Map.put(i, :on, i[:active] || current?(i, assigns.current))
      end)

    open = if is_nil(assigns.open), do: Enum.any?(items, & &1.on), else: assigns.open
    name = assigns.name

    toggle =
      %JS{}
      |> JS.set_attribute({"hidden", ""}, to: ~s|[data-lu-sb-body="#{name}"]:not(##{id}-body)|)
      |> JS.set_attribute({"aria-expanded", "false"},
        to: ~s|[data-lu-sb-head="#{name}"]:not(##{id}-head)|
      )
      |> JS.toggle_attribute({"hidden", "hidden"}, to: "##{id}-body")
      |> JS.toggle_attribute({"aria-expanded", "true", "false"}, to: "##{id}-head")

    assigns =
      assigns |> assign(id: id, items: items, is_open: open, toggle: toggle)

    assigns =
      settle(assigns, changed0,
        id: [:id, :label],
        items: [:item, :current],
        is_open: [:open, :items],
        toggle: [:id, :name]
      )

    ~H"""
    <div id={@id} data-part="sidebar-nav-group" class={@class} {@rest}>
      <button
        data-part="sidebar-nav-group-button"
        id={"#{@id}-head"}
        type="button"
        class={["group/exp", nav_item_classes()]}
        data-lu-sb-head={@name}
        aria-expanded={to_string(@is_open)}
        aria-controls={"#{@id}-body"}
        phx-click={@toggle}
      >
        {@label}
        <.icon name="chevron-down" size="sm" data-part="nav-caret" class={nav_caret_classes()} />
      </button>
      <div id={"#{@id}-body"} data-lu-sb-body={@name} hidden={!@is_open}>
        <div data-part="sidebar-nav-group-items" class="flex flex-col gap-0.5">
          <a
            :for={i <- @items}
            data-part="sidebar-nav-group-link"
            {anchor(link_to(i))}
            class={nav_item_classes(sub: true, on: i.on)}
            aria-current={i.on && "page"}
            data-lu-match={i[:match]}
          >
            {render_slot(i)}
          </a>
        </div>
      </div>
    </div>
    """
  end

  attr :class, :any, default: nil

  @doc "The line between the lists of the sidebar panel."
  def sidebar_nav_divider(assigns) do
    ~H"""
    <div data-part="sidebar-nav-divider" class={cx([nav_sep_classes(), @class])}></div>
    """
  end

  ## Minimized panel

  attr :class, :any, default: nil
  attr :rest, :global
  slot :footer
  slot :header
  slot :inner_block, required: true

  @doc "The minimized sidebar panel (`layout=\"minimal\"`): a header, the icon links and a footer."
  def sidebar_panel_min(assigns) do
    ~H"""
    <div
      data-part="sidebar-panel-min"
      class={
        cx([
          "flex w-16 flex-none flex-col items-center gap-1.5 border-l border-line py-3",
          @class
        ])
      }
      {@rest}
    >
      <div :if={@header != []}>{render_slot(@header)}</div>
      {render_slot(@inner_block)}
      <div data-part="sidebar-panel-min-spacer" class="min-w-0 flex-1"></div>
      <div :if={@footer != []}>{render_slot(@footer)}</div>
    </div>
    """
  end

  attr :class, :any, default: nil
  slot :inner_block, required: true

  @doc "A list of icon links of the minimized panel."
  def sidebar_min_group(assigns) do
    ~H"""
    <div data-part="sidebar-min-group" class={cx(["flex flex-col items-center gap-1.5", @class])}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @tones ~w(neutral primary secondary info success warning error)

  attr :label, :string, default: nil
  attr :color, :string, default: "neutral", values: @tones
  attr :active, :boolean, default: false
  attr :current, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(href navigate patch method replace)
  slot :inner_block, required: true

  @doc "An icon link of the minimized panel. The active one is a panel with a line ring."
  def sidebar_min_link(assigns) do
    changed0 = assigns.__changed__
    on = assigns.active or current?(assigns.rest, assigns.current)

    assigns =
      assign(assigns,
        on: on,
        to:
          LedgerUI.LinkAttrs.resolve(assigns.rest, [
            "data-part",
            "aria-label",
            "aria-current",
            "class"
          ])
      )

    assigns = settle(assigns, changed0, on: [:active, :rest, :current], to: [:rest])

    ~H"""
    <a
      data-part="sidebar-min-link"
      aria-label={@label}
      aria-current={@on && "page"}
      class={
        cx([
          rail_btn_classes(if @on, do: :accent, else: :off),
          @class
        ])
      }
      {@to}
    >
      {render_slot(@inner_block)}
    </a>
    """
  end

  attr :class, :any, default: nil

  @doc "The line between the lists of the minimized panel."
  def sidebar_min_divider(assigns) do
    ~H"""
    <div data-part="sidebar-min-divider" class={cx(["my-1.5 h-px w-7 bg-line", @class])}></div>
    """
  end

  ## Sideblock

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  slot :logo do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :src, :string
    attr :alt, :string
  end

  @doc "The sideblock (`layout=\"sideblock\"`): one wide sidebar with the logo and the navigation."
  def sideblock(assigns) do
    ~H"""
    <aside
      data-part="sideblock"
      class={
        cx([
          "flex w-[260px] flex-none flex-col gap-0.5 bg-transparent p-3 group-not-[.open]/shell:hidden",
          @class
        ])
      }
      {@rest}
    >
      <%= for l <- @logo do %>
        <a data-part="sideblock-link" {anchor(link_to(l))} class={ws_classes(mb: "mb-2")}>
          <span data-part="sideblock-logo" class={ws_logo_classes()}>
            <img
              :if={l[:src]}
              data-part="sideblock-img"
              src={l.src}
              alt={l[:alt] || ""}
              class="absolute inset-0 size-full rounded-[inherit] object-cover"
            />
            {render_slot(l)}
          </span>
        </a>
      <% end %>
      {render_slot(@inner_block)}
    </aside>
    """
  end

  ## Header

  attr :id, :string, default: "app-header"
  attr :toggle, :boolean, default: true
  attr :search, :boolean, default: true
  attr :search_placeholder, :string, default: nil
  attr :search_input, :map, default: %{}
  attr :theme_toggle, :boolean, default: true
  attr :monochrome_toggle, :boolean, default: true
  attr :right_sidebar, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :actions
  slot :mobile_search

  slot :brand do
    attr :href, :string
    attr :navigate, :string
    attr :src, :string
    attr :label, :string
  end

  slot :nav

  slot :notifications do
    attr :dot, :boolean
    attr :label, :string
  end

  slot :profile
  slot :search_results
  slot :start

  @doc """
  The header: the animated sidebar toggle, the search bar, the dark mode and monochrome toggles, the
  notifications, the right sidebar toggle and a profile slot. With a `:nav` slot it is the
  horizontal navigation header: the `:brand` and the navigation row below.
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def header(%{nav: [_ | _]} = assigns) do
    assigns = I18n.texts(assigns, search_placeholder: "data_table.search")

    ~H"""
    <header
      id={@id}
      data-part="header"
      class={cx([topbar_classes(), "h-auto flex-wrap gap-x-4 gap-y-2.5 pl-6 pr-5", @class])}
      {@rest}
    >
      <.sidebar_toggle :if={@toggle} locale={@locale} />
      <a
        :for={b <- @brand}
        data-part="header-link"
        {anchor(link_to(b))}
        class="inline-flex items-center gap-2 font-semibold text-ink no-underline"
      >
        <img :if={b[:src]} data-part="header-img" src={b.src} alt="" class="size-7 rounded-lg" />{b[
          :label
        ]}
      </a>
      <div data-part="header-spacer" class="min-w-0 flex-1"></div>
      <.hdr_tools
        id={@id}
        search={@search}
        search_placeholder={@search_placeholder}
        search_input={@search_input}
        search_results={@search_results}
        mobile_search={@mobile_search}
        actions={@actions}
        theme_toggle={@theme_toggle}
        monochrome_toggle={@monochrome_toggle}
        notifications={@notifications}
        right_sidebar={@right_sidebar}
        profile={@profile}
        locale={@locale}
      />
      <nav data-part="header-nav" class="flex basis-full items-center gap-1 pb-2">
        {render_slot(@nav)}
      </nav>
    </header>
    """
  end

  def header(assigns) do
    assigns = I18n.texts(assigns, search_placeholder: "data_table.search")

    ~H"""
    <header
      id={@id}
      data-part="header"
      class={cx([topbar_classes(), "h-16 gap-2.5 pl-6 pr-5", @class])}
      {@rest}
    >
      <.sidebar_toggle :if={@toggle} locale={@locale} />
      {render_slot(@start)}
      <div data-part="header-spacer" class="min-w-0 flex-1"></div>
      <.hdr_tools
        id={@id}
        search={@search}
        search_placeholder={@search_placeholder}
        search_input={@search_input}
        search_results={@search_results}
        mobile_search={@mobile_search}
        actions={@actions}
        theme_toggle={@theme_toggle}
        monochrome_toggle={@monochrome_toggle}
        notifications={@notifications}
        right_sidebar={@right_sidebar}
        profile={@profile}
        locale={@locale}
      />
    </header>
    """
  end

  defp hdr_tools(assigns) do
    ~H"""
    <div
      :if={@search}
      data-part="header-search-wrap"
      class="relative"
      phx-click-away={JS.set_attribute({"hidden", ""}, to: "##{@id}-results")}
    >
      <span data-part="header-search" class={[search_box_classes(), "w-[280px]"]}>
        <.icon name="search" size="md" />
        <input
          data-part="header-tools-input"
          type="search"
          placeholder={@search_placeholder}
          phx-focus={JS.remove_attribute("hidden", to: "##{@id}-results")}
          autocomplete="off"
          class={search_input_classes()}
          {@search_input}
        />
      </span>
      <div
        :if={@search_results != [] or @mobile_search != []}
        id={"#{@id}-results"}
        data-part="header-search-results"
        class={cx([Dropdown.pop_classes(), "absolute inset-x-0 top-[calc(100%+6px)] z-50"])}
        hidden
      >
        {render_slot(@search_results)}
        {render_slot(@mobile_search)}
      </div>
    </div>
    {render_slot(@actions)}
    <.theme_toggle :if={@theme_toggle} id={"#{@id}-theme"} locale={@locale} />
    <.monochrome_toggle :if={@monochrome_toggle} id={"#{@id}-mono"} locale={@locale} />
    <div
      :for={n <- @notifications}
      data-part="header-notifications-wrap"
      class="relative"
      phx-click-away={JS.set_attribute({"hidden", ""}, to: "##{@id}-notifications")}
    >
      <button
        data-part="header-tools-button"
        type="button"
        class={tbtn_classes(n[:dot])}
        aria-label={n[:label] || I18n.t("navbar.notifications", @locale)}
        aria-controls={"#{@id}-notifications"}
        phx-click={JS.toggle_attribute({"hidden", "hidden"}, to: "##{@id}-notifications")}
      >
        <.icon name="bell" />
      </button>
      <div
        id={"#{@id}-notifications"}
        data-part="header-notifications"
        class={cx([Dropdown.pop_classes(), "absolute right-0 top-[calc(100%+8px)] z-50 w-[340px]"])}
        hidden
      >
        {render_slot(n)}
      </div>
    </div>
    <.right_sidebar_toggle :if={@right_sidebar} target={@right_sidebar} locale={@locale} />
    {render_slot(@profile)}
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  @doc "The animated hamburger: three bars that turn into an arrow while the sidebar is open."
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def sidebar_toggle(assigns) do
    ~H"""
    <button
      type="button"
      data-sidebar-toggle
      data-part="sidebar-toggle"
      aria-label={I18n.t("shell.toggle_sidebar", @locale)}
      class={
        cx([
          tbtn_classes(),
          "[&_svg]:transition-transform [&_svg]:duration-200 group-[.is-sidebar-open]/shell:[&_svg]:scale-x-[-1] motion-reduce:[&_svg]:transition-none",
          @class
        ])
      }
      {@rest}
    >
      <.icon name="menu" />
    </button>
    """
  end

  ## Horizontal navigation

  attr :id, :string, required: true
  attr :label, :string, required: true
  attr :active, :boolean, default: false
  attr :current, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :icon
  slot :inner_block

  slot :item do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :active, :boolean
  end

  @doc "A dropdown of the horizontal navigation: an icon and a label, and a box of links."
  def horizontal_nav_menu(assigns) do
    changed0 = assigns.__changed__

    items =
      Enum.map(assigns.item, &Map.put(&1, :on, &1[:active] || current?(&1, assigns.current)))

    on = assigns.active or Enum.any?(items, & &1.on)
    assigns = assign(assigns, items: items, on: on)
    assigns = settle(assigns, changed0, items: [:item, :current], on: [:active, :items])

    ~H"""
    <div
      id={@id}
      data-part="horizontal-nav-menu"
      class={cx(["relative", @class])}
      phx-click-away={JS.set_attribute({"hidden", ""}, to: "##{@id}-box")}
      {@rest}
    >
      <button
        data-part="horizontal-nav-menu-button"
        type="button"
        class={nav_item_classes(on: @on, hnav: true)}
        aria-haspopup="menu"
        aria-controls={"#{@id}-box"}
        aria-current={@on && "page"}
        phx-click={JS.toggle_attribute({"hidden", "hidden"}, to: "##{@id}-box")}
      >
        {render_slot(@icon)}{@label}<.icon name="chevron-down" size="sm" />
      </button>
      <div
        id={"#{@id}-box"}
        data-part="horizontal-nav-box"
        class={cx([Dropdown.pop_classes(), "absolute left-0 top-[calc(100%+6px)] z-50"])}
        role="menu"
        hidden
      >
        <a
          :for={i <- @items}
          data-part="horizontal-nav-menu-link"
          {anchor(link_to(i))}
          role="menuitem"
          class={Dropdown.item_classes(selected: i.on)}
          phx-click={JS.set_attribute({"hidden", ""}, to: {:closest, "[role=menu]"})}
        >
          {render_slot(i)}
        </a>
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end

  attr :active, :boolean, default: false
  attr :current, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(href navigate patch method replace)
  slot :inner_block, required: true

  @doc "A link of a horizontal navigation box. A click closes the box."
  def horizontal_nav_link(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:on, assigns.active or current?(assigns.rest, assigns.current))
      |> assign(
        :to,
        LedgerUI.LinkAttrs.resolve(assigns.rest, [
          "data-part",
          "role",
          "class",
          "aria-current",
          "phx-click"
        ])
      )

    assigns = settle(assigns, changed0, on: [:active, :rest, :current], to: [:rest])

    ~H"""
    <a
      data-part="horizontal-nav-link-link"
      role="menuitem"
      class={cx([Dropdown.item_classes(selected: @on), @class])}
      aria-current={@on && "page"}
      phx-click={JS.set_attribute({"hidden", ""}, to: {:closest, "[role=menu]"})}
      {@to}
    >
      {render_slot(@inner_block)}
    </a>
    """
  end

  attr :class, :any, default: nil

  @doc "The line between the links of a horizontal navigation box."
  def horizontal_nav_divider(assigns) do
    ~H"""
    <div data-part="horizontal-nav-divider" class={cx([Dropdown.separator_classes(), @class])}></div>
    """
  end

  ## Right sidebar

  attr :id, :string, required: true
  attr :open, :boolean, default: false
  attr :label, :string, default: nil
  attr :persist_tab, :boolean, default: false
  attr :on_open, :any, default: nil
  attr :on_close, :any, default: nil
  attr :target, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :footer
  slot :inner_block
  slot :title

  @doc """
  A drawer from the right with an overlay, a top row (`:title` and the close button), the content and
  a `:footer`. Opened with `open`, `right_sidebar_toggle/1` or `LedgerUI.open/close/toggle(id)`; Esc,
  the overlay and the close button close it.
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def right_sidebar(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, label: "shell.sidebar")

    assigns =
      assigns
      |> assign(:on_open_event, if(is_binary(assigns.on_open), do: assigns.on_open))
      |> assign(:on_close_event, if(is_binary(assigns.on_close), do: assigns.on_close))
      |> assign(:on_open_js, match?(%Phoenix.LiveView.JS{}, assigns.on_open) && assigns.on_open)
      |> assign(
        :on_close_js,
        match?(%Phoenix.LiveView.JS{}, assigns.on_close) && assigns.on_close
      )

    assigns =
      settle(assigns, changed0,
        on_open_event: [:on_open],
        on_close_event: [:on_close],
        on_open_js: [:on_open],
        on_close_js: [:on_close]
      )

    ~H"""
    <div
      id={@id}
      data-part="right-sidebar"
      data-lu-overlay
      phx-hook="LedgerUI.RightSidebar"
      data-lu-persist-tab={@persist_tab && "true"}
      data-lu-on-open={@on_open_event}
      data-lu-on-close={@on_close_event}
      data-lu-target={is_binary(@target) && @target}
      data-on-open-js={@on_open_js}
      data-on-close-js={@on_close_js}
      class={
        cx([
          "hidden [&.open]:fixed [&.open]:inset-0 [&.open]:z-50 [&.open]:block",
          @open && "open",
          @class
        ])
      }
      {@rest}
    >
      <div
        data-part="right-sidebar-scrim"
        class="absolute inset-0 flex items-center justify-center overflow-hidden bg-overlay"
        data-rs-close
        aria-hidden="true"
      >
      </div>
      <aside
        data-part="right-sidebar-panel"
        role="dialog"
        aria-label={@label}
        class="absolute inset-y-0 right-0 flex w-[min(360px,100vw)] flex-col border-l border-line bg-panel shadow-lg"
      >
        <div
          data-part="right-sidebar-head"
          class="flex items-center gap-2 border-b border-line px-4 py-3"
        >
          <div data-part="right-sidebar-title" class="min-w-0 flex-1">{render_slot(@title)}</div>
          <button
            data-part="right-sidebar-button"
            type="button"
            class={tbtn_classes()}
            data-rs-close
            aria-label={I18n.t("common.close", @locale)}
          >
            <.icon name="x" />
          </button>
        </div>
        <div data-part="right-sidebar-body" class="flex-1 overflow-auto py-3">
          {render_slot(@inner_block)}
        </div>
        <div
          :if={@footer != []}
          data-part="right-sidebar-footer"
          class="flex justify-center gap-1.5 border-t border-line p-2.5"
        >
          {render_slot(@footer)}
        </div>
      </aside>
    </div>
    """
  end

  attr :target, :string, required: true
  attr :class, :any, default: nil
  attr :rest, :global

  @doc "The header button that toggles a `right_sidebar/1`."
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def right_sidebar_toggle(assigns) do
    ~H"""
    <button
      data-part="right-sidebar-toggle-button"
      type="button"
      aria-label={I18n.t("shell.toggle_right_sidebar", @locale)}
      aria-controls={@target}
      class={cx([tbtn_classes(), @class])}
      phx-click={LedgerUI.toggle(@target)}
      {@rest}
    >
      <.icon name="grid" />
    </button>
    """
  end

  ## Framed shell

  attr :id, :string, required: true
  attr :collapsed, :boolean, default: false

  attr :collapsed_width, :integer,
    default: nil,
    doc:
      "The width of the collapsed rail in px (default 60). Sets `--lu-rail-collapsed` on the menu; the variable can also be set in CSS."

  attr :persist, :boolean, default: true

  attr :on_collapse, :string,
    default: nil,
    doc: "An event name pushed with `%{\"id\", \"collapsed\"}` (a `%JS{}` raises)."

  attr :shortcut, :string, default: "b"
  attr :target, :any, default: nil
  attr :label, :string, default: nil
  attr :mobile_label, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :bottom
  slot :brand
  slot :inner_block, required: true

  slot :search do
    attr :id, :string
    attr :class, :string
    attr :title, :string
    attr :"aria-label", :string
    attr :"phx-click", :any
    attr :"phx-target", :any
  end

  slot :wordmark
  slot :workspace

  @doc """
  The menu of the framed shell: the brand, an optional workspace and search, the navigation
  (`rail_link/1`, `rail_module/1`) and the bottom items. It collapses to a rail of icons (the
  names, headings and the workspace go away, badges become dots) and the choice is kept in
  `localStorage`. Below 768px it is a top bar with a hamburger.
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def framed_sidebar(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, label: "shell.main_menu", mobile_label: "landing_nav.menu")

    assigns =
      assign(
        assigns,
        :style,
        [
          assigns.collapsed_width && "--lu-rail-collapsed: #{assigns.collapsed_width}px",
          assigns.rest[:style]
        ]
        |> Enum.reject(&(&1 in [nil, false, ""]))
        |> Enum.join(";")
        |> then(&if(&1 == "", do: [], else: [style: &1]))
      )

    assigns = settle(assigns, changed0, style: [:collapsed_width, :rest])

    ~H"""
    <aside
      id={@id}
      data-part="framed-sidebar"
      phx-hook="LedgerUI.Sidebar"
      data-lu-collapsed={to_string(@collapsed)}
      data-lu-persist={to_string(@persist)}
      data-lu-shortcut={@shortcut}
      data-lu-on-collapse={@on_collapse}
      data-lu-target={is_binary(@target) && @target}
      aria-label={@label}
      class={
        cx([
          "group/side flex w-[248px] flex-none flex-col gap-0.5 bg-transparent p-3 data-[collapsed]:w-(--lu-rail-collapsed,60px) data-[collapsed]:overflow-visible data-[collapsed]:px-2",
          @class
        ])
      }
      {@style}
      {Map.delete(@rest, :style)}
    >
      <div
        :if={@brand != [] or @wordmark != []}
        data-part="framed-sidebar-brand"
        class={ws_classes(bare: true)}
      >
        <span :if={@brand != []} data-part="framed-sidebar-logo" class={ws_logo_classes()}>{render_slot(
          @brand
        )}</span>
        <span :if={@wordmark != []} data-part="framed-sidebar-wordmark" class={ws_text_classes()}><b
          data-part="framed-sidebar-wordmark-name"
          class={ws_name_classes()}
        >{render_slot(@wordmark)}</b></span>
        <button
          data-part="framed-sidebar-button"
          type="button"
          data-lu-sb-burger
          aria-label={@mobile_label}
          aria-expanded="false"
          class={[tbtn_classes(), "hidden"]}
        >
          <.icon name="menu" />
        </button>
      </div>
      <div :if={@workspace != []} data-part="framed-sidebar-workspace" class={side_hidden()}>
        {render_slot(@workspace)}
      </div>
      <%= for s <- @search do %>
        <button
          data-part="framed-sidebar-search"
          type="button"
          id={s[:id]}
          title={s[:title]}
          aria-label={s[:"aria-label"]}
          phx-click={s[:"phx-click"]}
          phx-target={s[:"phx-target"]}
          class={
            cx([search_box_classes(:navbar), "mb-2 mt-1 w-full cursor-pointer text-left", s[:class]])
          }
        >
          {render_slot(s)}
        </button>
      <% end %>
      <nav data-part="framed-sidebar-nav" class="flex flex-col gap-0.5">
        {render_slot(@inner_block)}
      </nav>
      <div data-part="framed-sidebar-spacer" class="min-w-0 flex-1"></div>
      <div :if={@bottom != []} data-part="framed-sidebar-bottom" class="flex flex-col gap-0.5">
        {render_slot(@bottom)}
      </div>
    </aside>
    """
  end

  defp tab_bar_class("lg"),
    do: "flex border-t border-line bg-panel/90 px-2 pb-5 backdrop-blur"

  defp tab_bar_class(_),
    do: "flex items-center justify-around gap-1 border-t border-line bg-panel px-2 py-1.5"

  defp tab_link_class("lg"),
    do: "flex flex-1 flex-col items-center gap-1 py-2 text-[11px] no-underline"

  defp tab_link_class(_),
    do: "flex flex-1 flex-col items-center gap-0.5 py-1.5 text-[11px] no-underline"

  defp tab_on_class(true, "ink"), do: "text-ink font-semibold"
  defp tab_on_class(true, _), do: "text-accent-content"
  defp tab_on_class(_, _), do: "text-muted"

  attr :label, :string, default: nil
  attr :current, :string, default: nil
  attr :variant, :string, default: "default", values: ~w(default canvas)

  attr :active_style, :string,
    default: "accent",
    values: ~w(accent ink),
    doc: "The current tab: in the `accent` color, or in `ink` and semibold."

  attr :size, :string,
    default: "md",
    values: ~w(md lg),
    doc:
      "`lg`: the bar of the phone boards, with the home-indicator room under it (`pb-5`), a translucent blurred panel and 8px of padding around each tab."

  attr :match, :string, default: "exact", values: ~w(exact prefix)

  attr :active_link, :boolean,
    default: false,
    doc:
      "Marks the active tab on the client (`LedgerUI.ActiveLink`) from the `match_path` of each tab: the bar is not sent again when the route changes. Needs an `id`; the server marking (`current`, `active`) is left as given."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :tab, required: true do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :label, :string
    attr :active, :boolean
    attr :class, :string

    attr :match, :string,
      doc: "`exact` or `prefix`: how `current` is compared with the link, on the server."

    attr :match_path, :string,
      doc:
        "With `active_link`: the path of the client, `/items` for `/items` and `/items/3` (the longest one wins)."
  end

  @doc """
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
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def tab_bar(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, label: "shell.sections")

    tabs =
      Enum.map(assigns.tab, fn t ->
        on = t[:active] || tab_match?(t, assigns.current, t[:match] || assigns.match)
        Map.put(t, :on, on)
      end)

    assigns = assign(assigns, :tabs, tabs)
    assigns = settle(assigns, changed0, tabs: [:tab, :current, :match])

    ~H"""
    <nav
      data-part="tab-bar"
      aria-label={@label}
      class={
        cx([
          tab_bar_class(@size),
          @class
        ])
      }
      {active_link_attrs(@active_link, :tab_bar)}
      {@rest}
    >
      <a
        :for={t <- @tabs}
        data-part="tab-bar-link"
        {anchor(link_to(t))}
        aria-label={t[:label]}
        aria-current={t.on && "page"}
        data-lu-match={t[:match_path]}
        class={
          cx([
            tab_link_class(@size),
            tab_on_class(t.on, @active_style),
            t[:class]
          ])
        }
      >
        {render_slot(t)}
        <span :if={@variant == "canvas"}>{t[:label]}</span>
      </a>
    </nav>
    """
  end

  attr :for, :string, required: true, doc: "The id of the `framed_sidebar/1`."
  attr :label, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  @doc "A button that collapses and expands the `framed_sidebar/1` with that id, from anywhere."
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def rail_toggle(assigns) do
    assigns = I18n.texts(assigns, label: "shell.collapse_menu")

    ~H"""
    <button
      data-part="rail-toggle-button"
      type="button"
      data-rail-toggle={@for}
      aria-label={@label}
      aria-pressed="false"
      class={cx([tbtn_classes(), @class])}
      {@rest}
    >
      <%= if @inner_block == [] do %>
        <.icon name="sidebar" />
      <% else %>
        {render_slot(@inner_block)}
      <% end %>
    </button>
    """
  end

  attr :label, :string, required: true
  attr :badge, :string, default: nil
  attr :variant, :string, default: "default", values: ~w(default sub)
  attr :active, :boolean, default: false
  attr :current, :string, default: nil

  attr :match, :string,
    default: nil,
    doc: "The path (prefix) that makes the link active on the client."

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(href navigate patch method replace)
  slot :inner_block, doc: "The icon (optional in the `sub` variant)."
  slot :trailing, doc: "Right-aligned content (a `kbd` hint...); hidden when the rail collapses."

  @doc "A page of the framed menu: the icon, the label, an optional badge and a tooltip for the rail."
  def rail_link(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:on, assigns.active or current?(assigns.rest, assigns.current))
      |> assign(
        :to,
        LedgerUI.LinkAttrs.resolve(assigns.rest, [
          "data-part",
          "data-lu-sb-item",
          "class",
          "aria-current",
          "data-lu-match"
        ])
      )

    assigns = settle(assigns, changed0, on: [:active, :rest, :current], to: [:rest])

    ~H"""
    <a
      data-part="rail-link"
      data-lu-sb-item
      class={cx([nav_item_classes(on: @on, sub: @variant == "sub"), @class])}
      aria-current={@on && "page"}
      data-lu-match={@match}
      {@to}
    >
      {render_slot(@inner_block)}<span
        data-part="rail-link-label"
        class="group-data-[collapsed]/side:hidden"
      >{@label}</span>
      <span :if={@trailing != []} data-part="rail-link-trailing" class={nav_r_classes()}>
        {render_slot(@trailing)}
      </span>
      <span :if={@badge} data-part="rail-link-badge" class={nav_badge_classes()}>{@badge}</span>
    </a>
    """
  end

  attr :variant, :string, default: "mono", values: ~w(mono sans)
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "A small uppercase title over a group of `rail_link/1`s; hidden in the rail. `mono` (default) or `sans`."
  def rail_heading(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :classes, rail_heading_classes(assigns.variant))
    assigns = settle(assigns, changed0, classes: [:variant])

    ~H"""
    <div data-part="rail-heading" class={cx([@classes, @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp rail_heading_classes("sans"),
    do: [
      "flex items-center gap-1 px-2.5 pb-1.5 pt-3.5 font-sans text-[11.5px] font-medium uppercase tracking-[.08em] text-muted",
      @side_hidden
    ]

  defp rail_heading_classes(_), do: nav_h_classes(true)

  attr :id, :string, required: true
  attr :label, :string, required: true
  attr :badge, :string, default: nil
  attr :open, :boolean, default: nil
  attr :current, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :icon, required: true

  slot :item, required: true do
    attr :navigate, :string
    attr :patch, :string
    attr :href, :string
    attr :active, :boolean
    attr :badge, :string
    attr :match, :string, doc: "The path (prefix) that makes the page active on the client."
  end

  @doc "A module of the framed menu: a button that opens the pages under it."
  def rail_module(assigns) do
    changed0 = assigns.__changed__

    items =
      Enum.map(assigns.item, &Map.put(&1, :on, &1[:active] || current?(&1, assigns.current)))

    any = Enum.any?(items, & &1.on)
    open = if is_nil(assigns.open), do: any, else: assigns.open
    id = assigns.id

    toggle =
      %JS{}
      |> JS.toggle_attribute({"hidden", "hidden"}, to: "##{id}-body")
      |> JS.toggle_attribute({"aria-expanded", "true", "false"}, to: "##{id}-head")

    # The head shows the active mark only when it stands for the page: with the group closed
    # (`aria-expanded=false`) or the menu collapsed. Open, only the active child carries it.
    head_on =
      "aria-[expanded=false]:bg-selected aria-[expanded=false]:text-ink " <>
        "aria-[expanded=false]:[&_svg:not([data-part=nav-caret])]:text-accent-content " <>
        "group-data-[collapsed]/side:bg-selected group-data-[collapsed]/side:text-ink " <>
        "group-data-[collapsed]/side:[&_svg:not([data-part=nav-caret])]:text-accent-content"

    assigns =
      assign(assigns, items: items, any: any, is_open: open, toggle: toggle, head_on: head_on)

    assigns =
      settle(assigns, changed0,
        items: [:item, :current],
        any: [:items],
        is_open: [:open, :any],
        toggle: [:id],
        head_on: []
      )

    ~H"""
    <div id={@id} data-part="rail-module" class={@class} {@rest}>
      <button
        data-part="rail-module-button"
        id={"#{@id}-head"}
        type="button"
        data-lu-sb-module
        data-lu-sb-item
        class={["group/exp", nav_item_classes(), @any && @head_on]}
        aria-expanded={to_string(@is_open)}
        aria-controls={"#{@id}-body"}
        phx-click={@toggle}
      >
        {render_slot(@icon)}<span
          data-part="rail-module-label"
          class="group-data-[collapsed]/side:hidden"
        >{@label}</span>
        <span :if={@badge} data-part="rail-module-badge" class={nav_badge_classes()}>{@badge}</span>
        <.icon name="chevron-down" size="sm" data-part="nav-caret" class={nav_caret_classes()} />
      </button>
      <div
        data-part="rail-module-body"
        id={"#{@id}-body"}
        hidden={!@is_open}
        class="group-data-[collapsed]/side:hidden"
      >
        <div data-part="rail-module-items" class="flex flex-col gap-0.5">
          <a
            :for={i <- @items}
            data-part="rail-module-link"
            {anchor(link_to(i))}
            class={nav_item_classes(sub: true, on: i.on)}
            aria-current={i.on && "page"}
          >
            {render_slot(i)}
            <span :if={i[:badge]} data-part="rail-module-link-badge" class={nav_badge_classes()}>
              {i[:badge]}
            </span>
          </a>
        </div>
      </div>
    </div>
    """
  end

  attr :name, :string, required: true
  attr :subtitle, :string, default: nil
  attr :initials, :string, default: nil

  attr :bare, :boolean,
    default: false,
    doc: "No margin under the box (for use outside of the menu)."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  @doc "The workspace switcher under the brand of the framed menu. It is a button: `phx-click` opens your list."
  def rail_workspace(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :ini, assigns.initials || initials(assigns.name))
    assigns = settle(assigns, changed0, ini: [:initials, :name])

    ~H"""
    <button
      type="button"
      data-part="rail-workspace"
      class={cx([ws_classes(mb: @bare && "mb-0"), "w-full text-left", side_hidden(), @class])}
      {@rest}
    >
      <span data-part="rail-workspace-logo" class={ws_logo_classes(:accent)}>
        <%= if @inner_block == [] do %>
          {@ini}
        <% else %>
          {render_slot(@inner_block)}
        <% end %>
      </span>
      <span data-part="rail-workspace-text" class={ws_text_classes()}>
        <b data-part="rail-workspace-name" class={ws_name_classes()}>{@name}</b>
        <span :if={@subtitle} data-part="rail-workspace-sub" class={ws_sub_classes()}>{@subtitle}</span>
      </span>
      <.icon name="updown" size="md" class={["text-ink", side_hidden()]} />
    </button>
    """
  end

  attr :name, :string, required: true
  attr :subtitle, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The person at the bottom of the framed menu: their picture and, outside the rail, their name."
  def rail_user(assigns) do
    ~H"""
    <div data-part="rail-user" class={cx([user_classes(), @class])} {@rest}>
      {render_slot(@inner_block)}
      <span data-part="rail-user-person" class={[person_classes(), "min-w-0 flex-1"]}>
        <span data-part="rail-user-text" class={person_text_classes()}>
          <b data-part="rail-user-name" class={person_name_classes()}>{@name}</b>
          <span :if={@subtitle} data-part="rail-user-sub" class={person_sub_classes()}>{@subtitle}</span>
        </span>
      </span>
    </div>
    """
  end

  ## Page header

  attr :title, :string, default: nil, doc: "The title text. Or give the `:title` slot."

  attr :title_class, :any,
    default: nil,
    doc: "Classes of the `h1` (e.g. an `animate-[…]` utility for the canvas)."

  attr :variant, :string, default: "inline", values: ~w(inline page)

  attr :eyebrow, :string,
    default: nil,
    doc:
      "A small mono caption above the title (e.g. `SISTEMAS · NXP`), with an optional state dot."

  attr :eyebrow_dot, :string,
    default: nil,
    values: [nil, "neutral", "success", "warning", "error", "info", "accent"],
    doc: "Colour of the dot before the `eyebrow`; `nil` draws no dot."

  attr :title_size, :string,
    default: "default",
    values: ~w(default display),
    doc:
      "`default` is the 22px / 600 title of the Panelo board (`-0.025em`); `display` is the 30px display title (`text-[30px] leading-9`)."

  attr :count, :any,
    default: nil,
    doc:
      "A number (or a short text) beside the title, 22px regular `muted` (`Tarefas 12`). Only with the heading (`show_heading`)."

  attr :padded, :boolean,
    default: false,
    doc:
      "The header draws its own side padding (`px-7`, and `density` sets the top one). The default is `false`: the header sits in the panel of `shell layout=\"aurora\"`, which already has the padding of the Panelo board."

  attr :show_heading, :boolean,
    default: true,
    doc:
      "`false` does not render the `h1` (the title, the `:heading` slot and the inline badge); the crumbs, description and actions stay."

  attr :density, :string,
    default: "default",
    values: ~w(default compact),
    doc:
      "With `padded`, the top padding: `default` is 26px (`pt-[26px]`), `compact` is 24px (`pt-6`)."

  attr :description, :string, default: nil
  attr :back, :string, default: nil
  attr :back_label, :string, default: nil
  attr :badge_position, :string, default: "above", values: ~w(above inline)
  attr :clock, :boolean, default: false
  attr :locale, :string, default: nil
  attr :bell, :boolean, default: false
  attr :bell_label, :string, default: nil
  attr :on_bell, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :actions
  slot :badge

  slot :crumb do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
  end

  slot :icon
  slot :inner_block
  slot :leading
  slot :notifications
  slot :subtitle, doc: "A description with markup, instead of `description`."
  slot :tabs
  slot :heading, doc: "The content of the `h1` with markup, instead of `title`."

  @ph "flex flex-wrap items-start justify-between gap-4"
  @ph_page "flex flex-col flex-wrap items-stretch gap-2.5"
  @ph_pad "px-7 pb-[18px] pt-[26px]"
  @ph_pad_compact "px-7 pb-[18px] pt-6"
  @ph_h1 "m-0 flex items-baseline gap-2 text-[22px] font-semibold leading-7 tracking-[-.025em] text-ink"
  @ph_h1_display "m-0 font-display text-[30px] font-semibold leading-9 tracking-[-.03em]"
  @eyebrow "mb-1.5 flex items-center gap-2 font-mono text-[11px] uppercase leading-4 tracking-[.08em] text-muted"
  @eyebrow_dots %{
    "neutral" => "bg-subtle",
    "success" => "bg-pos",
    "warning" => "bg-warn",
    "error" => "bg-neg",
    "info" => "bg-info",
    "accent" => "bg-accent"
  }
  @ph_p "mb-0 mt-1.5 text-[15px] leading-6 text-ink/70"
  @ph_count "text-[22px] leading-7 font-normal tracking-normal text-muted"
  @ph_act "ml-auto flex flex-wrap items-center gap-2"

  @doc """
  The title of a page. `variant="inline"` is the row: title (with the breadcrumb above it), a
  description and the `:actions` at the right, then the `:tabs`. `variant="page"` is the framed
  shell's title block: a top row (the `:leading` slot, the crumbs, the clock and the bell) or a
  `back` link, the badge, the title with a context line and the actions, and the tabs.
  """
  def page_header(%{variant: "inline"} = assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, bell_label: "navbar.notifications")

    assigns =
      assign(assigns,
        ph: ph_class(@ph, assigns.padded, assigns.density),
        h1: h1_classes(assigns.title_size),
        p: @ph_p,
        count_class: @ph_count,
        act: @ph_act
      )

    assigns =
      settle(assigns, changed0,
        ph: [:padded, :density],
        h1: [:title_size],
        p: [],
        count_class: [],
        act: []
      )

    ~H"""
    <div data-part="page-header" class={cx([@ph, @class])} {@rest}>
      <div>
        <.ph_crumbs :if={@crumb != []} crumb={@crumb} locale={@locale} />
        <.ph_eyebrow :if={@eyebrow} text={@eyebrow} dot={@eyebrow_dot} />
        <h1 :if={@show_heading} data-part="page-header-title" class={cx([@h1, @title_class])}>
          {if @heading != [], do: render_slot(@heading), else: @title}<span
            :if={@count != nil}
            data-part="page-header-count"
            class={@count_class}
          >{@count}</span>
        </h1>
        <p :if={@description} data-part="page-header-description" class={@p}>{@description}</p>
        <p :if={@subtitle != []} data-part="page-header-subtitle" class={@p}>
          {render_slot(@subtitle)}
        </p>
        {render_slot(@inner_block)}
      </div>
      <div :if={@actions != []} data-part="page-header-actions" class={@act}>
        {render_slot(@actions)}
      </div>
    </div>
    <div :if={@tabs != []} data-part="page-header-tabs" class={@padded && "px-7"}>
      {render_slot(@tabs)}
    </div>
    """
  end

  def page_header(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, bell_label: "navbar.notifications")

    assigns =
      assigns
      |> assign(
        top?: assigns.crumb != [] or assigns.clock or assigns.bell or assigns.leading != [],
        bell_click: bell_click(assigns.on_bell),
        ph: ph_class(@ph_page, assigns.padded, assigns.density),
        h1: h1_classes(assigns.title_size),
        p: @ph_p,
        count_class: @ph_count,
        act: @ph_act
      )

    assigns =
      settle(assigns, changed0,
        top?: [:crumb, :clock, :bell, :leading],
        bell_click: [:on_bell],
        ph: [:padded, :density],
        h1: [:title_size],
        p: [],
        count_class: [],
        act: []
      )

    ~H"""
    <div data-part="page-header" class={cx([@ph, @class])} {@rest}>
      <div
        :if={!@back and @top?}
        data-part="page-header-top"
        class="flex min-h-8 items-center gap-2.5"
      >
        {render_slot(@leading)}
        <.ph_crumbs :if={@crumb != []} crumb={@crumb} locale={@locale} />
        <span data-part="page-header-spacer" class="min-w-0 flex-1"></span>
        <span
          :if={@clock}
          data-part="page-header-clock"
          id={@rest[:id] && "#{@rest[:id]}-clock"}
          phx-hook="LedgerUI.Clock"
          data-lu-locale={@locale}
          class="font-mono text-[12px] leading-4 text-muted"
        ></span>
        <%= if @notifications != [] do %>
          {render_slot(@notifications)}
        <% else %>
          <button
            :if={@bell}
            data-part="page-header-button"
            type="button"
            class={tbtn_classes()}
            aria-label={@bell_label}
            phx-click={@bell_click}
          >
            <.icon name="bell" />
          </button>
        <% end %>
      </div>
      <a
        :if={@back}
        data-part="page-header-link"
        {anchor(navigate: @back)}
        class="inline-flex h-auto cursor-pointer items-center justify-center gap-1.5 self-start whitespace-nowrap border-0 bg-transparent px-2.5 text-[13px] font-medium leading-none text-accent-content no-underline hover:underline hover:underline-offset-[3px] [&_svg]:size-4"
      >
        <.icon name="chevron-left" size="sm" />{@back_label}
      </a>
      <div :if={@badge != [] and @badge_position == "above"}>{render_slot(@badge)}</div>
      <div data-part="page-header-row" class="flex flex-wrap items-end gap-4">
        <div data-part="page-header-heading" class="flex items-center gap-3.5">
          <div :if={@icon != []}>{render_slot(@icon)}</div>
          <div>
            <.ph_eyebrow :if={@eyebrow} text={@eyebrow} dot={@eyebrow_dot} />
            <h1 :if={@show_heading} data-part="page-header-title" class={cx([@h1, @title_class])}>
              {if @heading != [], do: render_slot(@heading), else: @title}<span
                :if={@count != nil}
                data-part="page-header-count"
                class={@count_class}
              >{@count}</span><span
                :if={@badge != [] and @badge_position == "inline"}
                data-part="page-header-badge"
                class="ml-2.5 align-middle text-[14px]"
              >{render_slot(@badge)}</span>
            </h1>
            <p :if={@description} data-part="page-header-description" class={@p}>{@description}</p>
            <p :if={@subtitle != []} data-part="page-header-subtitle" class={@p}>
              {render_slot(@subtitle)}
            </p>
            {render_slot(@inner_block)}
          </div>
        </div>
        <div :if={@actions != []} data-part="page-header-actions" class={@act}>
          {render_slot(@actions)}
        </div>
      </div>
      <div :if={@tabs != []} data-part="page-header-tabs" class={@padded && "px-7"}>
        {render_slot(@tabs)}
      </div>
    </div>
    """
  end

  attr :text, :string, required: true
  attr :dot, :string, default: nil

  defp ph_eyebrow(assigns) do
    assigns = assign(assigns, eyebrow: @eyebrow, dot_cls: @eyebrow_dots[assigns.dot])

    ~H"""
    <div data-part="page-header-eyebrow" class={@eyebrow}>
      <span
        :if={@dot_cls}
        data-part="page-header-eyebrow-dot"
        class={["inline-block size-1.5 flex-none rounded-full", @dot_cls]}
        aria-hidden="true"
      ></span>{@text}
    </div>
    """
  end

  defp ph_class(base, true, "compact"), do: cx([base, @ph_pad_compact])
  defp ph_class(base, true, _), do: cx([base, @ph_pad])
  defp ph_class(base, _, _), do: base

  defp h1_classes("display"), do: @ph_h1_display
  defp h1_classes(_), do: @ph_h1

  attr :crumb, :list, required: true

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  defp ph_crumbs(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :last, length(assigns.crumb) - 1)
    assigns = assign(assigns, :crumbs, Enum.with_index(assigns.crumb))
    assigns = settle(assigns, changed0, last: [:crumb], crumbs: [:crumb])

    ~H"""
    <nav
      data-part="page-header-crumbs"
      aria-label={I18n.t("navbar.breadcrumb", @locale)}
      class="mb-1 flex items-center gap-2 text-[13.5px] text-muted"
    >
      <%= for {c, i} <- @crumbs do %>
        <span :if={i > 0} data-part="page-header-crumbs-separator" class="text-line-strong"><.icon
          name="chevron-right"
          size="sm"
        /></span>
        <a
          :if={i != @last and link_to(c)}
          data-part="page-header-crumbs-link"
          {anchor(link_to(c))}
          class="text-muted no-underline hover:text-ink"
        >{render_slot(c)}</a>
        <span :if={i != @last and !link_to(c)}>{render_slot(c)}</span>
        <span
          :if={i == @last}
          data-part="page-header-crumbs-current"
          class="font-medium text-ink"
          aria-current="page"
        >{render_slot(c)}</span>
      <% end %>
    </nav>
    """
  end

  ## Monochrome

  attr :id, :string, default: "monochrome-toggle"
  attr :variant, :string, default: "button", values: ~w(button switch)
  attr :on_change, :any, default: nil
  attr :target, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  @doc "The monochrome mode: the palette button of the header or a switch. It toggles `is-monochrome` on `<body>`."
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def monochrome_toggle(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:on_change_event, if(is_binary(assigns.on_change), do: assigns.on_change))
      |> assign(
        :on_change_js,
        match?(%Phoenix.LiveView.JS{}, assigns.on_change) && assigns.on_change
      )

    assigns = settle(assigns, changed0, on_change_event: [:on_change], on_change_js: [:on_change])

    ~H"""
    <button
      :if={@variant == "button"}
      id={@id}
      type="button"
      phx-hook="LedgerUI.MonochromeToggle"
      data-lu-on-change={@on_change_event}
      data-lu-target={is_binary(@target) && @target}
      data-on-change-js={@on_change_js}
      data-part="monochrome-toggle"
      aria-label={I18n.t("shell.monochrome", @locale)}
      aria-pressed="false"
      class={cx([tbtn_classes(), @class])}
      {@rest}
    >
      <.icon name="palette" />
    </button>
    <span
      :if={@variant == "switch"}
      id={@id}
      phx-hook="LedgerUI.MonochromeToggle"
      data-lu-variant="switch"
      data-lu-on-change={@on_change_event}
      data-lu-target={is_binary(@target) && @target}
      data-on-change-js={@on_change_js}
      data-part="monochrome-toggle"
      role="switch"
      aria-checked="false"
      class={
        cx([
          "group inline-flex cursor-pointer items-center gap-2.5 text-[14px] text-ink [--in:3px] [--r:7px] [--th:22px] [--tw:36px]",
          @class
        ])
      }
      {@rest}
    >
      <i
        data-part="monochrome-toggle-track"
        class="relative block h-(--th) w-(--tw) flex-none rounded-(--r) bg-line-strong transition-[background-color] duration-150 after:absolute after:top-(--in) after:left-(--in) after:size-[calc(var(--th)-2*var(--in))] after:rounded-[calc(var(--r)-var(--in)+1px)] after:bg-white after:shadow-[0_1px_2px_rgba(0,0,0,.25)] after:transition-transform after:duration-[180ms] after:ease-[cubic-bezier(.2,.8,.2,1)] after:content-[''] group-aria-checked:bg-accent group-aria-checked:after:translate-x-[calc(var(--tw)-var(--th))]"
      ></i><span data-part="monochrome-toggle-label" class="flex flex-col gap-0.5">{render_slot(
        @inner_block
      )}</span>
    </span>
    """
  end

  ## Helpers

  defp link_to(%{navigate: to}) when is_binary(to), do: [navigate: to]
  defp link_to(%{patch: to}) when is_binary(to), do: [patch: to]
  defp link_to(%{href: to}) when is_binary(to), do: [href: to]
  defp link_to(_), do: nil

  # The attributes of the `<a>` that `<.link>` would render for a destination (see `LedgerUI.LinkAttrs`).
  defp anchor(dest, extra \\ []),
    do: LedgerUI.LinkAttrs.resolve(Keyword.merge(dest || [href: "#"], extra))

  defp current?(_, nil), do: false

  defp current?(item, current) do
    current in [item[:navigate], item[:patch], item[:href]]
  end

  defp tab_match?(_, nil, _), do: false

  defp tab_match?(tab, current, "prefix") do
    case link_to(tab) do
      [{_, "/"}] ->
        current == "/"

      [{_, to}] ->
        cp = current |> String.split("?") |> hd()
        tp = to |> String.split("?") |> hd()
        cp == tp or String.starts_with?(cp, tp <> "/")

      _ ->
        false
    end
  end

  defp tab_match?(tab, current, _), do: current?(tab, current)

  defp bell_click(nil), do: nil
  defp bell_click(event) when is_binary(event), do: event
  defp bell_click(%Phoenix.LiveView.JS{} = js), do: js

  defp slug(s),
    do: s |> String.downcase() |> slugify()

  # Sem regex: cada trecho de bytes fora de [a-z0-9] vira um "-"; as pontas são aparadas.
  defp slugify(s), do: s |> slug_bytes(<<>>) |> String.trim("-")

  defp slug_bytes(<<c, rest::binary>>, acc) when c in ?a..?z or c in ?0..?9,
    do: slug_bytes(rest, <<acc::binary, c>>)

  defp slug_bytes(<<_, rest::binary>>, acc), do: slug_bytes(skip_other(rest), <<acc::binary, ?->>)
  defp slug_bytes(<<>>, acc), do: acc

  defp skip_other(<<c, _::binary>> = s) when c in ?a..?z or c in ?0..?9, do: s
  defp skip_other(<<_, rest::binary>>), do: skip_other(rest)
  defp skip_other(<<>>), do: <<>>

  defp initials(name),
    do:
      name
      |> String.split([" ", "\n", "\t", "\r"], trim: true)
      |> Enum.take(2)
      |> Enum.map_join(&String.first/1)
      |> String.upcase()

  defp item_tone(nil), do: nil
  defp item_tone("primary"), do: "acc"
  defp item_tone("success"), do: "pos"
  defp item_tone("error"), do: "neg"
  defp item_tone("warning"), do: "warn"
  defp item_tone("info"), do: "info"
  defp item_tone(_), do: nil

  defp style_attr(nil), do: []
  defp style_attr(false), do: []
  defp style_attr(""), do: []
  defp style_attr(style), do: [style: style]

  ## Names of the design's cards

  attr :id, :string, default: "main-sidebar"

  attr :current, :any,
    default: nil,
    doc: "The current path (matched against each item's link), or an item's `name`."

  attr :centered, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global

  attr :active_link, :boolean,
    default: false,
    doc:
      "Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match` of each item; needs an `id`."

  slot :bottom

  slot :item do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :match, :string, doc: "The path (prefix) that makes the item active on the client."
    attr :label, :string
    attr :icon, :string, doc: "The name of the icon the link shows (or put it in the slot)."
    attr :name, :any, doc: "Marks the item as active when `current` is this name."
    attr :active, :boolean
    attr :class, :any
    attr :style, :string
  end

  slot :logo do
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :src, :string
    attr :alt, :string
  end

  @doc "Same as `main_sidebar/1` (same attributes and slots), under the name the design vitrine uses."
  def icon_rail(assigns), do: main_sidebar(assigns)

  attr :title, :string, required: true

  attr :loop, :boolean,
    default: false,
    doc: "The canvas loop: the first group closes and opens again, forever."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :group, doc: "A collapsible group under the title: a caption and the links." do
    attr :label, :string, required: true
    attr :open, :boolean, doc: "Open at first (the default)."
  end

  slot :inner_block, doc: "What goes before the groups."

  @doc """
  The sub navigation next to the icon rail: a title and groups of links that open and close.

      <.sub_nav title="Cases">
        <:group label="Status">
          <.sidebar_nav_link navigate={~p"/cases/open"}>Open</.sidebar_nav_link>
        </:group>
      </.sub_nav>
  """
  def sub_nav(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assign(assigns,
        groups:
          assigns.group
          |> Enum.with_index()
          |> Enum.map(fn {g, i} ->
            id = "subnav-#{slug(assigns.title)}-#{i}"

            Map.merge(Map.take(g, [:label]), %{
              slot: g,
              id: id,
              open: g[:open] != false,
              loop: assigns.loop and i == 0
            })
          end)
      )

    assigns = settle(assigns, changed0, groups: [:group, :title, :loop])

    ~H"""
    <div data-part="sub-nav" data-lu-subnav class={cx([subnav_classes(), @class])} {@rest}>
      <h4 data-part="sub-nav-title" class={subnav_title_classes()}>{@title}</h4>
      {render_slot(@inner_block)}
      <%= for g <- @groups do %>
        <button
          data-part="sub-nav-button"
          type="button"
          class={[
            "group/exp w-full cursor-pointer border-0 bg-transparent text-left [font:inherit]",
            nav_h_classes()
          ]}
          aria-expanded={to_string(g.open)}
          aria-controls={g.id}
          phx-click={
            JS.toggle_attribute({"hidden", "hidden"}, to: "#" <> g.id)
            |> JS.toggle_attribute({"aria-expanded", "true", "false"}, to: "[aria-controls=#{g.id}]")
          }
        >
          <.icon
            name="chevron-down"
            size="sm"
            class={[
              "transition-transform duration-150 group-aria-[expanded=false]/exp:-rotate-90",
              g.loop && "animate-[mo-rot_5s_ease-in-out_infinite]"
            ]}
          />{g.label}
        </button>
        <div
          id={g.id}
          hidden={!g.open}
          class={g.loop && "animate-[mo-expand_5s_ease-in-out_infinite] overflow-hidden [--mh:160px]"}
        >
          {render_slot(g.slot)}
        </div>
      <% end %>
    </div>
    """
  end
end
