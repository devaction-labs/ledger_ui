---
name: ledger-ui-page-trail
description: >-
  Working on the Ledger UI component page_trail (page_trail) in the ledger_ui repo: `page_trail/1`: the screen tabs of the navbar.
disable-model-invocation: true
---

# LedgerUI.Components.PageTrail

Components: `<.page_trail>`. Source: `lib/ledger_ui/components/page_trail.ex`.

## How it works

`page_trail/1`: the screen tabs of the navbar. Pinned screens first (pin icon), a divider, then the recent ones (clock icon, lighter text); the current screen gets the panel surface and an accent stroke. A recent item has a pin button, a pinned one an `x` to unpin (the space is always reserved; the button shows on hover, on focus and on touch screens). What does not fit goes into a `+N` button that opens a menu with everything ("Pinned (2 of 6)", "Recent" with "Clear").

- Source: `lib/ledger_ui/components/page_trail.ex`
- Hooks: `LedgerUI.PageTrail`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.PageTrail`).
- Hook `LedgerUI.PageTrail` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

`page_trail/1`: the screen tabs of the navbar. Pinned screens first (pin icon), a divider, then
the recent ones (clock icon, lighter text); the current screen gets the panel surface and an
accent stroke. A recent item has a pin button, a pinned one an `x` to unpin (the space is always reserved; the button shows on hover, on focus and on touch screens). What does
not fit goes into a `+N` button that opens a menu with everything ("Pinned (2 of 6)", "Recent"
with "Clear").

    <.page_trail id="trail" trail={@page_trail} max={4} max_pinned={6} />

Put `{LedgerUI.PageTrail, :default}` in the `on_mount` of the `live_session` of your router and,
in a LiveView, call `LedgerUI.PageTrail.put_page(socket, icon: "users")` after assigning the
`:page_title`.

The data and the events are handled by the `on_mount` of `LedgerUI.PageTrail`: pin, unpin, clear
and restore need no code in your LiveViews. Read that module for what is remembered (the last full
URL of each screen, so a pinned tab opens in its last state), the per-screen snapshot
(`put_state/2`), the scroll position, the validation of what comes back from the browser and
`on_change`.

The hook `LedgerUI.PageTrail` (`priv/static/ledger_ui/hooks/page_trail.js`) keeps the trail in
`localStorage` under `key` (default `"lu:trail"`), the snapshot and the scroll position of each
screen in `sessionStorage` (`state_storage="local"` for `localStorage`) and gives them back on mount.

> #### Not a place for secrets {: .warning}
> Paths, query strings, labels, snapshots and scroll positions stay in the browser (readable by any
> script of the page and by the user; in `localStorage` they outlive the tab). Never put tokens or
> personal data in the URL of a screen or in `put_state/2`, and on a shared machine scope `key` per
> user (`key={"lu:trail:#{@current_user.id}"}`). What comes back is user input and the server
> validates every item (relative path, a route of the router, capped lengths).

## Variants

  * `variant="menu"`: a "Shortcuts" button with the count of pinned pages (the same height and surface as
    `navbar_cluster/1`) that opens a 330px menu aligned to the end: the action "Pin / Unpin this page ·
    label", the pinned pages with their `⌘1` to `⌘6` shortcut (on hover it becomes the `x` that unpins),
    the recent ones with a pin and "Clear", and the footer "Saved in this browser". The count turns
    `warn` at `max_pinned` and the pins are disabled. With no pinned page the count is hidden; `show_zero` draws
    it with `0` in the same box. Put it in the `:end` slot of the navbar, BEFORE
    `navbar_cluster/1`:

        <:end>
          <.page_trail id="trail" trail={@page_trail} variant="menu" label="Atalhos" max_pinned={6} />
          <.navbar_cluster>...</.navbar_cluster>
        </:end>

    Give it the `nav` of `sidebar/1` and a page whose menu item has a `hotkey` shows its keys beside the
    label (`g` `c`), in the pinned and in the recent pages: the menu is where the shortcuts of the
    sidebar are listed. The page is found by its path (the query string is ignored). Without `nav`, or
    for a page with no `hotkey`, the row is the same as before.

        <.page_trail id="trail" trail={@page_trail} variant="menu" nav={MyAppWeb.Nav.items(assigns)} />

  * `variant="inline"` (the same as `"default"`, the bar this component always had): the pinned pages
    loose in the bar, a divider, the recent ones, the excess in `+N`.
  * `variant="compact"`: see below.

`⌘1` to `⌘6` (`Ctrl+1` to `Ctrl+6` outside macOS) open the pinned pages in order, in every variant
(`hotkeys={false}` turns it off).

## Look

  * `variant="compact"`: icons only (the icon of each page, `put_page(icon:)`), the label is the
    `title` and an `sr-only` text.
  * `recent={0}` hides (and does not store) the recents.
  * `max` is how many items the bar shows (the current one always among them); the rest is the `+N` menu.
  * `max_pinned` (default 6) is the limit of pins: at the limit the pin buttons disappear and the
    menu says "Unpin one to pin another".
  * With nothing pinned and at most one recent, the bar shows the current page and the hint "Pin the
    pages you use most"; with no page at all it shows "Home".

`demo` draws the same markup without the hook and without events, for documentation pages that are not
inside a LiveView with the `on_mount`.

Styled only with Tailwind utilities; elements carry `data-part` (`page-trail`, `page-trail-item`,
`page-trail-action`, `page-trail-sep`, `page-trail-hint`, `page-trail-more`, `page-trail-menu`...).

## `<.page_trail>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Needed by the hook. |
| `trail` | `:any` | `nil` | The `@page_trail` assign (`%{pinned: [item], recent: [item], current: path, state: map}`). |
| `max` | `:integer` | `4` | Items shown in the bar; the rest goes into `+N`. |
| `max_pinned` | `:integer` | `6` | Limit of pinned items (at most 20). |
| `recent` | `:integer` | `8` | How many recents to show and keep; `0` hides them. |
| `variant` | `:string` | `"default"` | `default`, `inline`, `menu`, `compact` - `menu`: the Shortcuts button with a menu (for the `:end` slot of the navbar, before the cluster). `default` and `inline`: the bar of pinned and recent pages. `compact`: the bar with icons only. |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` - Only for `variant="menu"`: the corners of the button (`pill`: fully round). |
| `show_zero` | `:boolean` | `false` | Only for `variant="menu"`: draws the count box with `0` when nothing is pinned (default: hidden, as before). |
| `hotkeys` | `:boolean` | `true` | `⌘1` to `⌘6` (`Ctrl+1` to `Ctrl+6`) open the pinned pages in order. |
| `nav` | `:list` | `nil` | Only for `variant="menu"`: the `nav` of `sidebar/1`. A page whose item has a `hotkey` (`"g c"`) shows the keys in the menu. |
| `key` | `:string` | `"lu:trail"` | `localStorage` key; scope it per user. |
| `state_storage` | `:string` | `"session"` | `session`, `local` |
| `scroll` | `:boolean` | `true` | Save and restore the scroll position. |
| `scroll_container` | `:string` | `nil` | CSS selector of the scrolling element. |
| `on_change` | `:string` | `nil` | Event pushed with `%{"trail" => trail}` on every change (sanitize it on arrival). |
| `demo` | `:boolean` | `false` | No hook and no events (documentation). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `label` | `:string` | `nil` | `aria-label` of the bar; with `variant="menu"` it is the text of the button (default "Shortcuts"). |
| `pin_page_label` | `:string` | `nil` | `variant="menu"`: the action "Pin this page" (the label of the page follows it). |
| `unpin_page_label` | `:string` | `nil` | `variant="menu"`: "Unpin this page". |
| `home_label` | `:string` | `nil` | Text of the empty bar. |
| `hint` | `:string` | `nil` | Hint of the empty bar. |
| `pinned_label` | `:string` | `nil` | Heading of the pinned group of the menu. |
| `recent_label` | `:string` | `nil` | Heading of the recent group of the menu. |
| `clear_label` | `:string` | `nil` | The "Clear" action. |
| `pin_label` | `:string` | `nil` | Pin button (`title` and start of the `aria-label`). |
| `unpin_label` | `:string` | `nil` | Unpin button. |
| `limit_hint` | `:string` | `nil` | Hint shown at `max_pinned` (with `variant="menu"`: the text of the disabled action, default "Limit of N shortcuts · unpin one to pin another"). |
| `saved_label` | `:string` | `nil` | Footer of the menu. |
| `more_label` | `:string` | `nil` | `aria-label` of the `+N` button. |
| `class` | `:any` | `nil` | Layout only. |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/page_trail.ex`
- Tests:
  - `test/ledger_ui/components/page_trail_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/page_trail.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
