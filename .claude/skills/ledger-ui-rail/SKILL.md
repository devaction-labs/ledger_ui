---
name: ledger-ui-rail
description: >-
  Working on the Ledger UI component rail (rail, rail_user_menu) in the ledger_ui repo: `rail/1`: the floating navigation rail of the Aurora look, with a preview card on each item, and `rail_user_menu/1`, the account menu for its bottom group.
disable-model-invocation: true
---

# LedgerUI.Components.Rail

Components: `<.rail>`, `<.rail_user_menu>`. Source: `lib/ledger_ui/components/rail.ex`.

## How it works

`rail/1`: the floating navigation rail of the Aurora look, with a preview card on each item, and `rail_user_menu/1`, the account menu for its bottom group.

- Source: `lib/ledger_ui/components/rail.ex`
- Hooks: `LedgerUI.RailPreview`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Rail`).
- Hook `LedgerUI.RailPreview` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

`rail/1`: the floating navigation rail of the Aurora look, with a preview card on each item, and
`rail_user_menu/1`, the account menu for its bottom group.

    <.rail id="rail" current={@current_path} variant="compact" shape="rounded">
      <:top><.logo /></:top>
      <:item path="/contatos" icon="users" label="Contatos" count={214} alert={true}
             preview_title="Contatos" preview_description="Clientes e pessoas">
        <div class="grid h-full place-items-center"><.icon name="users" size="xl" /></div>
      </:item>
      <:item path="/relatorios" icon="chart" label="Relatorios" disabled={true} />
      <:bottom>
        <.rail_user_menu id="rail-user" name="Ana Souza" email="ana@example.com"
                         profile_path="/perfil" settings_path="/config" sign_out_path="/sair" />
      </:bottom>
    </.rail>

## Why the preview is not a nested slot

HEEx has no slots inside slots, so `<:item><:preview>` cannot be written. The preview of an item is
described on the `:item` itself: the attrs `preview_title` and `preview_description` are its texts and
**the body of the `:item` is its thumbnail** (96px high, free drawing). An item with neither a title
nor a description has no preview.

## Look

The Panelo rail: three flat groups (top, navigation, bottom), no card, no border, 4px between the
buttons. `variant="compact"` is 48px wide (icons); `"expanded"` is 232px with the label
and the `count`. An item is 36x36, radius 9, icon 18px `ink-2`; the active one is ink at 8% (`bg-ink/8`) and
`ink`; `alert` draws a 6px red dot at the corner. The logo of the `:top` slot is a 22px black square of radius 7 (`bg-inverse text-on-inverse`,
black on the light theme) centred in a 36px button, with 10px under it; `disabled` is dimmed (`opacity-35`), not
navigable and `aria-disabled`. `shape="pill"` makes the items fully round (the groups draw no card, so only the items change).

## Collapsing `expanded` on the client

`variant="expanded"` reads `data-collapsed` of an ancestor (`<html>` by convention, the attribute
`sidebar_script/1` and the `LedgerUI.Sidebar` hook also use): with it, on `md` and up, the rail is
48px, the icons sit where `compact` has them, and the labels and counts leave with `opacity` and
`clip-path` (120ms; they are not removed, so the accessible names stay). No hook and no round trip:

    <.button phx-click={JS.toggle_attribute({"data-collapsed", ""}, to: "html")}>Collapse</.button>

Inside `shell layout="aurora"` the rail fills its column and the shell animates the column
(`grid-template-columns`, 200ms), so the page is not laid out by a `width` animation. `compact`
ignores `data-collapsed`. What you put in `:top` and `:bottom` must fit in 48px by itself.

Below `md` the rail becomes a floating bottom bar (`bg-panel` with a `line-strong` border, radius 20, 64px high): the `:top` group
and the labels go away, the previews are off.

## Groups of items

`group` on an `:item` names the block it belongs to. Neighbouring items with the same value form a
block, and a hairline (`data-part="rail-divider"`, `aria-hidden`) is drawn wherever the value
changes from one item to the next (an item without `group` is a block of its own kind: `nil` is a
value too). The value is only compared, never shown. The blocks stay inside the one navigation
group, so they scroll together. Without `group` on any item nothing is rendered for it.

    <:item path="/" icon="home" label="Início" group="overview" />
    <:item path="/painel" icon="chart" label="Painel" group="overview" />
    <:item path="/contratos" icon="file" label="Contratos" group="manage" />
    <:item path="/usuarios" icon="users" label="Usuários" group="admin" />

## Many items

When the items do not fit, the navigation group scrolls and `:top` and `:bottom` stay whole and
visible: vertically in the rail (give the rail a height, as `shell layout="aurora"` does),
horizontally in the bottom bar below `md`, where `:bottom` stays at the end of the bar. The
scrollbar is hidden (a compact item is 36px wide); wheel, touch and the keyboard focus scroll it.
The `LedgerUI.RailPreview` hook scrolls that group (never the page) to bring the active item into view on mount and when the active item changes.

## Active item

`current` (the path of the page, a query string is ignored) activates the item whose `path` equals it
or is a prefix of it on a segment boundary (`/contatos` is active on `/contatos/3`, not on
`/contatos-2`; `/` only on the root). With two matches the longest path wins. The item is a
`<.link navigate>` with `aria-current="page"`.

## Preview

Every preview is in the DOM, hidden (`popover="manual"`, 220px wide), and the item points at it with
`aria-describedby`. The hook `LedgerUI.RailPreview` (`priv/static/ledger_ui/hooks/rail_preview.js`)
only shows and positions it: it puts the card in the browser's top layer (above every stacking
context and `overflow`, so the page content never covers it) at the right edge of the rail plus 8px,
aligned to the item and kept inside the viewport. It opens after `preview_delay` ms (80) of hover
(never on touch) or keyboard focus, moves to the next item without delay and without animating
again, closes when the pointer leaves the item, when the focus leaves the rail, on a click and on Esc. It keeps no listener on `document` or `window` while closed. With reduced
motion there is no animation.

## Prefetch

With `prefetch`, 80 ms of hover or keyboard focus on an item pushes `"lu:prefetch"` with
`%{"to" => path}` to the LiveView that renders the rail, once per destination and per hover (not
for the current page, a disabled item, or with `navigator.connection.saveData`). The kit keeps
no cache: the LiveView **must** handle the event (an unhandled event crashes it) and only warm
what the page will read. The contract is in the guide "Cromo persistente", section "Prefetch no
hover do menu".

    <.rail id="rail" current={@current_path} prefetch>

    def handle_event("lu:prefetch", %{"to" => to}, socket) do
      MyApp.Prefetch.warm(to, socket.assigns.current_user)
      {:noreply, socket}
    end

Styled only with Tailwind utilities; elements carry `data-part` (`rail`, `rail-group`, `rail-item`,
`rail-alert`, `rail-preview`, `rail-user-menu`...).

## `<.rail>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Needed by the hook; the ids of the previews derive from it. |
| `current` | `:string` | `nil` | Path of the current page; picks the active item (see "Active item"). |
| `variant` | `:string` | `"compact"` | `compact`, `expanded`, `card` - `compact`: 48px, icons only. `expanded`: 232px with the label and the count. `card`: 44px in a card (`bg-panel`, `line-strong` border, radius 14, 32px buttons), the icon rail that sits beside `resource_panel/1`. |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` - `rounded`: radius 9 items (the Panelo board). `pill`: fully round. |
| `preview_delay` | `:integer` | `80` | Milliseconds of hover or focus before a preview opens. |
| `prefetch` | `:boolean` | `false` | Pushes `"lu:prefetch"` (`%{"to" => path}`) after 80 ms of hover or focus on an item; the LiveView must handle it (see "Prefetch"). |
| `label` | `:string` | `nil` | `aria-label` of the `nav` (default: "Main navigation"). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` | Layout only. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:bottom>` - Group below: sign out, `rail_user_menu/1`.
- `<:item>` - attrs: `path` (required), `icon` (required), `label` (required), `group`, `alert`, `disabled`, `count`, `preview_title`, `preview_description` - A navigation item. Its body is the thumbnail of the preview (96px high).
- `<:top>` - Group above the navigation: the brand, a search button.

## `<.rail_user_menu>`

The account menu of the rail: the avatar is the trigger of a 280px popover with the header (avatar,
name, e-mail), Profile, Settings, Theme (`theme_switch/1`) and Sign out. Put it in the `:bottom` slot of
`rail/1`.

The `:item` slot adds entries of the app before "Sign out" (same markup as the built-in ones:
a `<.link>` with `data-part="rail-user-item"`), and `:footer` a discreet last line
(`data-part="rail-user-footer"`):

    <.rail_user_menu id="rail-user" name="Ana Souza" sign_out_path="/sair">
      <:item icon="shield" label="Segurança" navigate="/seguranca" />
      <:item icon="eye" label="Ver como cliente" href="/portal" method="post" />
      <:footer>v1.42.0</:footer>
    </.rail_user_menu>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `name` (required) | `:string` |  | Shown in the header of the menu; gives the initials of the avatar. |
| `email` | `:string` | `nil` | Shown under the name. |
| `src` | `:string` | `nil` | Picture of the avatar. |
| `profile_path` | `:string` | `nil` | Destination of "Profile"; no item without it. |
| `settings_path` | `:string` | `nil` | Destination of "Settings"; no item without it. |
| `sign_out_path` | `:string` | `nil` | Destination of "Sign out"; no item without it. |
| `sign_out_method` | `:string` | `"delete"` | HTTP method of the sign out link (`<.link method>`). |
| `theme` | `:boolean` | `true` | The sun / moon / monitor choice (`theme_switch/1`, same hook and storage; its id is `<id>-theme`). |
| `placement` | `:string` | `"right-end"` | Where the menu opens (a `popover/1` placement); it flips when there is no room. |
| `label` | `:string` | `nil` | `aria-label` of the avatar button (default: "Account menu"). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>` - A discreet line at the end of the menu, after "Sign out" (the version of the system): 12px, muted, above a hairline.
- `<:item>` - attrs: `label` (required), `icon`, `navigate`, `patch`, `href`, `method` - An extra entry of the menu, after Theme and before "Sign out", with the look of the built-in ones.

## Implement / change

- Source: `lib/ledger_ui/components/rail.ex`
- Tests:
  - `test/ledger_ui/components/rail_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/rail_preview.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
