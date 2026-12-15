---
name: ledger-ui-notification-center
description: >-
  Working on the Ledger UI component notification_center (notification_center) in the ledger_ui repo: A bell with a count when something is unread and, under it, a panel with the notifications (`<.notification_center>`).
disable-model-invocation: true
---

# LedgerUI.Components.NotificationCenter

Components: `<.notification_center>`. Source: `lib/ledger_ui/components/notification_center.ex`.

## How it works

A bell with a count when something is unread and, under it, a panel with the notifications (`<.notification_center>`).

- Source: `lib/ledger_ui/components/notification_center.ex`
- Hooks: `LedgerUI.Float`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.NotificationCenter`).
- Hook `LedgerUI.Float` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A bell with a count when something is unread and, under it, a panel with the notifications
(`<.notification_center>`).

    <.notification_center
      id="notifications"
      items={@notifications}
      on_read="read"
      on_read_all="read_all"
    />

    <.notification_center id="inbox" variant="classic" items={@notifications}
      tabs={[%{id: "all", label: "All"}, %{id: "unread", label: "Unread"}, %{id: "orders", label: "Orders"}]}
      all_href={~p"/notifications"} />

Each item is a map: `title` (required), `body`, `text`, `at`, `group` (day heading shared by consecutive
items), `type` (`info success warning error primary`), `tone` (`lime`...), `icon`, `avatar`
(`%{initials: "FP", tint: "t2"}`), `category` (a tab id), `read`, `id`, and `navigate`, `patch` or `href`.

`body` may be rich (a `Phoenix.HTML.raw/1` string or a rendered `~H` template); in the canvas
rows `text` replaces the whole sentence (bold title, then body) with your own, so a part in the
middle can be bold: `text: raw("Payment received from <b>Acme</b> · $ 3,120.50")`. Only pass
trusted markup there.

The panel is a popover (`LedgerUI.Float` hook, `priv/static/ledger_ui/hooks/float.js`): it closes on a click
outside and on Esc, opens with `LedgerUI.open(socket, id)` and the tabs filter in the browser. Marking as
read is up to the server: change `read` and the dot, the count and the bell follow. `on_read`
pushes `%{"id" => id, "item" => item_id}`, `on_read_all` `%{"id" => id}`, `on_change` the tab
`%{"id" => id, "tab" => tab_id}`; each takes an event name (to `target`) or a `%JS{}`.

`variant="canvas"` is the compact panel (rows only); `classic` has a title bar, tabs and footer.
`count_tone` (or `count_tone` in a tab map) turns the tab counters neutral and highlights only the
one on the selected tab; it is `group-aria-selected:` utilities on the tab, so it follows the
selection without JS and the server-rendered HTML is already right.

`inline` renders only the panel, in the page flow (no bell, no hook).

## Streams

`items` may be a stream (`items={@streams.notifications}`): the rows go in a container with
`phx-update="stream"`, a new notification is one insert and marking one as read patches only
that row. The list can no longer be counted, so `unread` is required and, in the `classic`
variant, so is the `count` of every tab other than `"all"` (which shows none) and `"unread"`
(which takes `unread`); an `ArgumentError` says what is missing. With a stream the rows have no
`group` heading (it depends on the previous row) and the empty card is not drawn (draw your own
when the list has no rows). Each row needs a stream `id` (`dom_id`), so use `id` in the items.

The `classic` header takes an `:actions` slot (controls after "mark all as read") and `closable`, a
close button that closes the popover and returns focus to the bell (`close_label` is its `aria-label`).

## `<.notification_center>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `items` | `:any` | `[]` | A list of maps or a stream (`@streams.x`): with a stream `unread` (and the `count` of the `classic` tabs) is required. |
| `tabs` | `:list` | `nil` |  |
| `unread` | `:integer` | `nil` |  |
| `title` | `:string` | `nil` |  |
| `bell_label` | `:string` | `nil` |  |
| `read_all_label` | `:string` | `nil` |  |
| `preferences_label` | `:string` | `nil` |  |
| `close_label` | `:string` | `nil` |  |
| `all_label` | `:string` | `nil` |  |
| `unread_label` | `:string` | `nil` |  |
| `empty` | `:string` | `nil` |  |
| `empty_text` | `:string` | `nil` |  |
| `variant` | `:string` | `"canvas"` | `canvas`, `classic` |
| `empty_icon` | `:string` | `nil` |  |
| `empty_tone` | `:string` | `"success"` | `neutral`, `primary`, `info`, `success`, `warning`, `error` |
| `all_href` | `:string` | `nil` |  |
| `preferences_href` | `:string` | `nil` |  |
| `on_read_all` | `:any` | `nil` |  |
| `on_read` | `:any` | `nil` |  |
| `on_change` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `count_tone` | `:string` | `nil` | `nil`, `acc`, `pos`, `neg`, `warn`, `info`, `lime`, `primary`, `success`, `error`, `warning` - `classic`: the tone of the tab counters. The highlight follows the selected tab (the others stay neutral). Without it every counter keeps the accent look. A tab can override it with its own `count_tone`. |
| `size` | `:string` | `"md"` | `md`, `sm` - The bell: `md` is 36px, `sm` the 32px button of the top bar (like `navbar_bell size="sm"`). |
| `open` | `:boolean` | `false` |  |
| `placement` | `:string` | `"bottom-end"` | `bottom-start`, `bottom`, `bottom-end`, `top-start`, `top`, `top-end`, `left-start`, `left`, `left-end`, `right-start`, `right`, `right-end` - Where the panel opens, as in `dropdown`. |
| `arrow` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` | Merged into the panel. |
| `inline` | `:boolean` | `false` | Only the panel, in the page flow: no bell, no hook. |
| `closable` | `:boolean` | `false` | `classic`: a close button at the end of the header (closes the popover, focus goes back to the bell). Ignored when `inline`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - `classic`: extra controls at the end of the header, after "mark all as read" and before the close button.
- `<:empty_action>`

## Implement / change

- Source: `lib/ledger_ui/components/notification_center.ex`
- Tests:
  - `test/ledger_ui/components/notification_center_test.exs`
  - `test/ledger_ui/focus_ring_test.exs`
  - `test/ledger_ui/tone_leftovers_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/float.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
