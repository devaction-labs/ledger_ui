---
name: ledger-ui-navbar
description: >-
  Working on the Ledger UI component navbar (navbar, navbar_brand, navbar_crumbs, navbar_workspace, navbar_chip, navbar_slash, navbar_links, navbar_tabs, navbar_title, navbar_search, navbar_cluster, navbar_bell, navbar_icon, navbar_fullscreen, navbar_lang, impersonation_banner, navbar_sep, navbar_env, navbar_sync, navbar_avatars, navbar_user, navbar_menu_head, navbar_menu_status, navbar_menu_row, navbar_menu_item) in the ledger_ui repo: The app top bar: a container (`navbar/1`) and small pieces to put in it.
disable-model-invocation: true
---

# LedgerUI.Components.Navbar

Components: `<.navbar>`, `<.navbar_brand>`, `<.navbar_crumbs>`, `<.navbar_workspace>`, `<.navbar_chip>`, `<.navbar_slash>`, `<.navbar_links>`, `<.navbar_tabs>`, `<.navbar_title>`, `<.navbar_search>`, `<.navbar_cluster>`, `<.navbar_bell>`, `<.navbar_icon>`, `<.navbar_fullscreen>`, `<.navbar_lang>`, `<.impersonation_banner>`, `<.navbar_sep>`, `<.navbar_env>`, `<.navbar_sync>`, `<.navbar_avatars>`, `<.navbar_user>`, `<.navbar_menu_head>`, `<.navbar_menu_status>`, `<.navbar_menu_row>`, `<.navbar_menu_item>`. Source: `lib/ledger_ui/components/navbar.ex`.

## How it works

The app top bar: a container (`navbar/1`) and small pieces to put in it. The right side keeps the same vocabulary (search, notifications, theme, language and the user); the variants change what goes on the left and the visual weight.

- Source: `lib/ledger_ui/components/navbar.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Navbar`).
- Hooks: none, nothing to import in JS.

## Use

The app top bar: a container (`navbar/1`) and small pieces to put in it. The right side keeps the
same vocabulary (search, notifications, theme, language and the user); the variants change what
goes on the left and the visual weight.

    <.navbar>
      <.navbar_crumbs items={[%{label: "Início", navigate: ~p"/"}, %{label: "Site novo"}]} />
      <:end>
        <.navbar_search placeholder="Buscar…" phx-click={JS.exec("data-show", to: "#palette")} />
        <.navbar_bell dot />
        <.theme_switch id="theme" variant="icons" size="sm" />
        <.navbar_user id="me" user={@user}>
          <:menu>
            <.navbar_menu_head user={@user} />
            <.navbar_menu_item icon="user" navigate={~p"/perfil"}>Perfil</.navbar_menu_item>
            <.navbar_menu_item icon="logout" danger href={~p"/sair"} method="delete">Sair</.navbar_menu_item>
          </:menu>
        </.navbar_user>
      </:end>
    </.navbar>

`variant`: `"default"` (the Panelo row: 72px, no background and no line, 18px at the sides, for the
top of the column of `shell layout="aurora"`: crumbs, an `avatar_group/1`, the bell with its dot and
the "Novo" button), `"bar"` (the older bar: 64px, a line under it, sticky), `"float"` (a detached raised bar), `"clear"`
(transparent, 72px, 18px at the sides, over a hero), `"dense"` (48px) or `"mobile"` (56px). `size="sm"` is 52px. Slots:
`inner_block` (the left side), `:center`, `:end` (the right side) and `:tabs`, which makes the bar
two rows (the tabs row under the content).

The slots are rendered straight inside the `<header>` (a flex row), so the items are its direct
children and the crumbs take the free space. Inside `Shell` the bar sticks to the top and
blurs what scrolls under it, like `Shell.header/1`.

## `<.navbar>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"default"` | `default`, `canvas`, `bar`, `float`, `clear`, `dense`, `mobile` - `default` is the Panelo row (72px, 18px at the sides, no background, no line); `canvas` is the same as `default`; `bar` is the older 64px sticky bar with a line under it. |
| `size` | `:string` | `"md"` | `md`, `sm` |
| `id` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:center>` - Between the left and the right: `navbar_links/1`, a wide `navbar_search/1`.
- `<:end>` - The right side.
- `<:inner_block>` - The left side.
- `<:tabs>` - `navbar_tabs/1`: makes the bar two rows.

## `<.navbar_brand>`

The logo and the name of the app.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` | `:string` | `nil` |  |
| `logo` | `:string` | `nil` | The letter in the logo (default: the first of `name`). |
| `src` | `:string` | `nil` | A picture for the logo instead of the letter. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_crumbs>`

The path to the page. Each item is `%{label: "...", navigate: path}` (or `href` / `patch`); the
last one, the page itself, is the current one, and an item with no link is plain text.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `items` (required) | `:list` |  |  |
| `label` | `:any` | `nil` | The `aria-label` of the `nav` (`nil` leaves it out). |
| `variant` | `:string` | `"canvas"` | `canvas`, `plain` - `plain` is the bare trail of the Panelo row (13px `muted`, the current one `ink` 500, `/` in `subtle`, no chips). Under `data-palette="midone"` a chevron separates the items in both variants. |
| `icon` | `:string` | `nil` | An icon before the trail (`grid`). |
| `link_padding` | `:string` | `"default"` | `default`, `flush` - `flush`: a linked crumb of the `canvas` variant has no side padding (the current one keeps it). |
| `radius` | `:string` | `"md"` | `md`, `compact` - The corners of the crumb pills of the `canvas` variant: `md` or `compact` (7px). |
| `max` | `:integer` | `nil` | A long path folds: it keeps the first crumb and the last `max - 2` (at least 3 in all), and the ones between become a "…" that opens a `dropdown/1` (id `"#{id}-more"`). `nil` shows them all. |
| `id` | `:string` | `nil` | Prefix of the id of the "…" menu (`max`). |
| `more_label` | `:string` | `nil` | The `aria-label` of the "…" button (`max`). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_workspace>`

The workspace switcher: logo, name, a line under it and a chevron. `phx-click` opens your menu.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  |  |
| `sub` | `:string` | `nil` |  |
| `logo` | `:string` | `nil` |  |
| `src` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_chip>`

A selector in a path of selectors (organization, project). `phx-click` opens the list.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `square` | `:string` | `nil` | The text in the square (2 or 3 letters). |
| `color` | `:string` | `nil` | The CSS color of the square (any CSS value, so it has no `values:`; for a semantic tone use `var(--lu-pos)` and the like). |
| `tag` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_slash>`

The `/` between two selectors.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_links>`

The main links, centered. Items are `%{label:, navigate:, active:}` (`href` / `patch` work too).
The active one is the item with `active: true` or the one whose link equals `current`.

With `active_link` (and an `id`) the client marks the active one instead (`LedgerUI.ActiveLink`):
give each item `match: "/path"` and the menu is not sent again when the route changes.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `items` (required) | `:list` |  |  |
| `current` | `:string` | `nil` |  |
| `active_link` | `:boolean` | `false` | Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match` of each item; needs an `id`. |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_tabs>`

The tabs of the page, for the `:tabs` slot of `navbar/1`. Items are those of `navbar_links/1` (with `match` and `active_link` too) plus an optional `count`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `items` (required) | `:list` |  |  |
| `current` | `:string` | `nil` |  |
| `active_link` | `:boolean` | `false` | Marks the active item on the client (`LedgerUI.ActiveLink`) from the `match` of each item; needs an `id`. |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_title>`

The centered title of the mobile bar.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.navbar_search>`

The search field of the bar. It is a trigger, not an input: with `phx-click` it becomes a button
(role and tabindex) that opens the command palette.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `placeholder` | `:string` | `nil` |  |
| `kbd` | `:string` | `"⌘K"` | The shortcut shown at the end; `nil` hides it. |
| `wide` | `:boolean` | `false` |  |
| `size` | `:string` | `"md"` | `md`, `sm`, `tall` - `md` is 36px tall; `sm` is the compact field: 32px (`h-8`), 8px radius, `px-2.5`; `tall` is 38px. |
| `icon_tone` | `:string` | `"ink"` | `ink`, `muted` - The color of the search icon. |
| `input` | `:boolean` | `false` | A real `<input>` with the placeholder, instead of the static text (a field of the bar). |
| `demo` | `:string` | `nil` | `nil`, `typing` - `typing`: the canvas loop. `value` is typed one letter after the other, with a blinking caret, and erased, forever. |
| `loop` | `:boolean` | `false` | Same as `demo="typing"`. |
| `icon_only` | `:boolean` | `false` | Only the search icon, as a button of the bar (the placeholder is its `aria-label`): the compact form of `navbar_cluster/1`. |
| `value` | `:string` | `nil` | The text typed by the `typing` demo. |
| `width` | `:string` | `nil` | A CSS width ("240px", "100%"). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `phx-click`.

## `<.navbar_cluster>`

The top-bar actions in one capsule: a single surface (panel, thin border, 12px corners, `shadow-xs`,
4px of padding and 2px between the pieces); the buttons inside have no border of their own (the
cluster takes it off, so the pieces keep their HTML outside it). The search field is on the tray
surface (32px tall, 8px corners, with its `kbd`), the icon buttons are 32x32 with 8px corners and
18px icons. The notification dot is 8px with a 2px ring in the panel colour; a `count` is a `bg-neg-count`
badge with 5px corners. `shape="pill"` makes everything fully round; `size="sm"` shrinks the
cells to 28px.

    <.navbar_cluster shape="rounded">
      <.navbar_search kbd="⌘ K" phx-click={JS.exec("data-show", to: "#palette")} />
      <.navbar_lang locales={["PT", "EN"]} current="PT" />
      <.navbar_fullscreen />
      <.theme_toggle />
      <.navbar_bell dot />
      <.navbar_user user={@user} />
    </.navbar_cluster>

For the compact form use `<.navbar_search icon_only />`. `lu:fullscreen` (dispatched on any
element, as `navbar_fullscreen/1` does with `JS.dispatch("lu:fullscreen")`) toggles the browser
fullscreen; it is handled by a listener of the kit's JS.

The "Shortcuts" button of `page_trail/1` (`variant="menu"`) goes in the `:end` slot of the
navbar BEFORE the cluster, with the same height and surface:

    <:end>
      <.page_trail id="trail" trail={@page_trail} variant="menu" label="Atalhos" />
      <.navbar_cluster>...</.navbar_cluster>
    </:end>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` - `rounded` (default): 12px corners; `pill`: fully round, and so are the buttons inside. |
| `size` | `:string` | `"md"` | `md`, `sm` - `md`: 32px buttons in 4px of padding; `sm`: 28px buttons in 3px. |
| `label` | `:string` | `nil` | The `aria-label` of the group (`nil` leaves it out). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - The pieces of the bar, in order.

## `<.navbar_bell>`

The notifications button; `dot` shows the dot of something unread.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `dot` | `:boolean` | `false` | There is something unread. |
| `tone` | `:string` | `nil` | `nil`, `neg`, `warn`, `pos`, `error`, `success`, `warning` - The color of the dot or of the count badge (default `neg`, red; the dot was `pos` before the Panelo): `neg`, `warn`, `pos`; `error`, `warning` and `success` are aliases. |
| `count` | `:integer` | `nil` | A count badge instead of the dot. |
| `label` | `:string` | `nil` |  |
| `size` | `:string` | `"md"` | `md`, `sm` |
| `radius` | `:string` | `"default"` | `default`, `lg` - `lg`: 12px corners. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`.

## `<.navbar_icon>`

An icon button of the bar (search on a small screen, help, the menu of the mobile bar).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  | A Hugeicons name. |
| `label` (required) | `:string` |  |  |
| `size` | `:string` | `"md"` | `md`, `sm` |
| `radius` | `:string` | `"default"` | `default`, `lg` - `lg`: 12px corners. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`.

## `<.navbar_fullscreen>`

The fullscreen button of the bar: it dispatches `lu:fullscreen` (the kit's JS toggles the browser
fullscreen of the page) and, while the page is fullscreen, shows the "exit" icon and
`aria-pressed="true"`. `detail.to` of the event (a selector) would fullscreen another element.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` | The `aria-label` (default "Fullscreen"). |
| `size` | `:string` | `"md"` | `md`, `sm` |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_lang>`

The language switcher: a small segmented group. `locales` is a list of codes (`["PT", "EN"]`,
with `current`) or of maps `%{code:, navigate:, active:, click:, label:}`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `locales` (required) | `:list` |  |  |
| `current` | `:string` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.impersonation_banner>`

The warning strip of an admin viewing the app as another user. Put it in the `:banner` slot of
`shell/1` (above the top bar) or at the top of any page.

    <.shell id="app">
      <:banner :if={@impersonating}>
        <.impersonation_banner name={@viewing_as.name} href={~p"/admin/impersonation"} method="delete" />
      </:banner>
      ...
    </.shell>

## A tab on the panel: `variant="tab"`

The notice as a tab that grows out of the panel of the page, with one amber outline around both. In the
`:panel_tab` slot of the shell it rises over the row of the `:topbar`, so it takes no height:

    <.shell layout="aurora">
      <:panel_tab :if={@impersonating}>
        <.impersonation_banner variant="tab" name={@viewing_as.name} href={~p"/admin/impersonation"} method="delete" />
      </:panel_tab>
      ...
    </.shell>

With a panel of your own, make it the first child of the panel and give the panel `data-panel-tab="dock"`,
`relative`, a 1px border and no `overflow-hidden` (the tab is drawn outside its box):

    <section data-panel-tab="dock" class="relative rounded-xl border border-line bg-page dark:bg-panel">
      <.impersonation_banner variant="tab" name="Ana" on_exit="stop" />
      ...
    </section>

The tab needs room beside the breadcrumb, so it rises from `xl`; below it is a row at the top of the panel,
inside the same outline. Outside a panel (no `data-panel-tab="dock"` above it) it is a card with the
outline. A long name is truncated.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  | Who is being viewed (the user the admin acts as). |
| `label` | `:string` | `nil` | Replaces the default "Viewing as <name>". |
| `variant` | `:string` | `"strip"` | `strip`, `tab` - `strip` is the amber strip. `tab` is a tab on top of the panel of the page, with an amber outline around the panel: put it in the `:panel_tab` slot of `shell/1` or `shell_main/1`. |
| `avatar` | `:string` | `nil` | `variant="tab"`: the picture (URL) of who is being viewed; without it, the initials of `name`. |
| `exit_label` | `:string` | `nil` | The text of the exit link (default "Back to my account"). |
| `href` | `:string` | `nil` | Where the exit link goes (with `method` for a `delete`). |
| `method` | `:string` | `nil` | `nil`, `get`, `post`, `put`, `patch`, `delete` |
| `on_exit` | `:any` | `nil` | Event name or `JS` command of the exit, instead of `href`. |
| `target` | `:any` | `nil` | The `phx-target` of an `on_exit` event. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_sep>`

The thin vertical line between the icons and the user.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_env>`

The environment pill (`Produção`, `Homologação`); `tone` is `ok` (green) or `warn` (amber).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `tone` | `:string` | `"ok"` | `ok`, `warn`, `success`, `warning` - `ok` (green) or `warn` (amber); `success` and `warning` are aliases. |
| `compact` | `:boolean` | `false` | Only the status dot, the label as its title. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_sync>`

The save state: a green check and a muted text (`Salvo há 2 min`).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `text` (required) | `:string` |  |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_avatars>`

The people on the page, as overlapping avatars; the rest is a `+N` bubble.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `users` (required) | `:list` |  |  |
| `max` | `:integer` | `3` |  |
| `total` | `:integer` | `nil` | How many people there are (default: the length of `users`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.navbar_user>`

The user of the bar: the avatar, with a status ring (`"ring"`) or with the name (`"named"`).
Without the `:menu` slot it is a plain avatar (a button when it has `phx-click`). With it, the
button opens a raised panel (`role="menu"`, hidden at first; `id` is required) toggled with
`Phoenix.LiveView.JS`: a click outside closes it.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `user` (required) | `:map` |  | `%{name, email, role, initials, avatar, color}`. |
| `variant` | `:string` | `"avatar"` | `avatar`, `ring`, `named` |
| `size` | `:integer` | `nil` | Avatar size in px (32; 26 for `named`). |
| `menu_width` | `:string` | `"md"` | `md`, `lg` - The width of the `:menu` panel: `md` 260px or `lg` 280px. |
| `id` | `:string` | `nil` | Required with a `:menu`. |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:menu>` - The content of the panel: `navbar_menu_*` pieces, links with `role="menuitem"`, `<hr />`.

## `<.navbar_menu_head>`

The head of the user menu: the avatar, the name and the email, and a `:badge` (the role) at the end.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `user` (required) | `:map` |  |  |
| `gap` | `:string` | `"md"` | `md`, `lg` - Space between the avatar and the text: `md` 10px or `lg` 12px. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:badge>`

## `<.navbar_menu_status>`

The status line of the menu: a green dot, the label and an `:action` at the end.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>`

## `<.navbar_menu_row>`

A row of the menu with a label and a control at the end (`theme_switch/1`, `navbar_lang/1`).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.navbar_menu_item>`

An item of the menu: a link (`navigate`, `href`, `patch`, with `method="delete"` for a sign-out)
or, with only `phx-click`, an action.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `icon` | `:string` | `nil` |  |
| `kbd` | `:string` | `nil` |  |
| `danger` | `:boolean` | `false` |  |
| `size` | `:string` | `"md"` | `md`, `lg` - The height: `md` 34px or `lg` 36px. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `download`, `target`, `rel`.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/navbar.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/midone_skin_test.exs`
  - `test/ledger_ui/components/navbar_test.exs`
  - `test/ledger_ui/focus_ring_test.exs`
  - `test/ledger_ui/js_hidden_attr_test.exs`
  - `test/ledger_ui/tone_leftovers_test.exs`
- Hook files: none
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
