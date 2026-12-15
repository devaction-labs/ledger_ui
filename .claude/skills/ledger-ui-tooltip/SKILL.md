---
name: ledger-ui-tooltip
description: >-
  Working on the Ledger UI component tooltip (tooltip, tip, tip_host, tooltip_tip) in the ledger_ui repo: A short hint around a trigger (`<.tooltip>`).
disable-model-invocation: true
---

# LedgerUI.Components.Tooltip

Components: `<.tooltip>`, `<.tip>`, `<.tip_host>`, `<.tooltip_tip>`. Source: `lib/ledger_ui/components/tooltip.ex`.

## How it works

A short hint around a trigger (`<.tooltip>`).

- Source: `lib/ledger_ui/components/tooltip.ex`
- Hooks: `LedgerUI.Float`, `LedgerUI.Tip`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Tooltip`).
- Hook `LedgerUI.Float` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.Tip` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A short hint around a trigger (`<.tooltip>`).

    <.tooltip id="save-tip" text="Save the draft">
      <.button>Save</.button>
    </.tooltip>

    <.tooltip id="top-start" text="Top Start" color="success" placement="top-start">
      <.button variant="outline">Top Start</.button>
    </.tooltip>

    <.tooltip id="profile" trigger="click">
      <.button>Content</.button>
      <:content><div class="p-3">...</div></:content>
    </.tooltip>

The trigger is the inner block (or, with a `<:trigger>` slot, the slot, and the inner block is
the hint: `<.tooltip id="t"><:trigger><.button>Save</.button></:trigger>Save the draft</.tooltip>`); the hint floats next to it (`placement`, 12 values) in any
`color`. The `LedgerUI.Float` hook (`priv/static/ledger_ui/hooks/float.js`) shows it on hover/focus,
click or never (`manual`), after `delay` ms, optionally following the cursor, and flips it when
there is no room. `LedgerUI.open/close/toggle("id")` show and hide it, `open` drives it from the
server. `on_open` / `on_close` take an event name (payload `%{"id" => id}`, sent to `target`) or a `%JS{}`.

## Light mode: `tip/1` + `tip_host/1`

Each `tooltip/1` brings its own hook, its own `MutationObserver` and the hint already in the DOM
(1.6 to 3 KB of HTML per tooltip, depending on the trigger: 100 add 160 to 320 KB, and 100 hook instances at mount). That is the
right price for a handful of tooltips with options (`click`, `follow_cursor`, a `content` slot,
`open` from the server). For many plain text hints (table rows, toolbars, icon buttons) use the
opt-in light mode: `tip/1` only wraps the trigger in a span with `data-lu-tip="text"`, and ONE
`tip_host/1` (around the page content, or the layout's main area) carries a single delegated hook
(`LedgerUI.Tip`, `priv/static/ledger_ui/hooks/tip.js`) that builds the hint when the pointer
enters or the focus reaches the trigger and removes it when it leaves, with the same classes,
placement and arrow.

    <.tip_host id="tips">
      <.tip text="Save the draft"><.button>Save</.button></.tip>
      <.tip text="Delete" placement="bottom" color="error"><.button>Delete</.button></.tip>
    </.tip_host>

Accessible: the hint is a `role="tooltip"` and the trigger gets `aria-describedby` while it is
shown (the tooltip appears on keyboard focus too); Esc hides it. The light mode is text only:
no `click`/`manual` triggers, `follow_cursor`, `content` slot, `open` or events: use `tooltip/1`
for those. `tooltip/1` is unchanged.

## `<.tooltip>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `text` | `:string` | `nil` |  |
| `color` | `:string` | `"neutral"` | `neutral`, `light`, `dark`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `placement` | `:string` | `"top"` | `top`, `top-start`, `top-end`, `right`, `right-start`, `right-end`, `bottom`, `bottom-start`, `bottom-end`, `left`, `left-start`, `left-end` |
| `delay` | `:integer` | `0` |  |
| `duration` | `:integer` | `300` |  |
| `follow_cursor` | `:string` | `nil` | `nil`, ``, `both`, `horizontal`, `vertical`, `initial` |
| `arrow` | `:boolean` | `true` |  |
| `interactive` | `:boolean` | `nil` |  |
| `open` | `:boolean` | `false` |  |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `tip_class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `trigger`, `content`.

Slots:

- `<:content>`
- `<:inner_block>` (required)
- `<:trigger>` - The element the hint hangs from; the inner block is then the hint.

## `<.tip>`

Light mode (opt-in) of `tooltip/1`: wraps the trigger in a span with `data-lu-tip` (text, plus
`data-lu-tip-placement`, `-color`, `-arrow`, `-delay` only when they are not the default). It has no
hook and no hint in the DOM; the hint is created by the `LedgerUI.Tip` hook of the enclosing
`tip_host/1`, on hover or focus. Outside a host it renders the trigger and shows nothing.

    <.tip text="Archive"><.button variant="ghost" aria-label="Archive">...</.button></.tip>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `text` (required) | `:string` |  | The hint (text only). |
| `color` | `:string` | `"neutral"` | `neutral`, `light`, `dark`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `placement` | `:string` | `"top"` | `top`, `top-start`, `top-end`, `right`, `right-start`, `right-end`, `bottom`, `bottom-start`, `bottom-end`, `left`, `left-start`, `left-end` |
| `arrow` | `:boolean` | `true` |  |
| `delay` | `:integer` | `0` | Milliseconds before the hint appears. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - The trigger.

## `<.tip_host>`

The container of the light tooltips (`tip/1`): carries the ONE delegated `LedgerUI.Tip` hook of
everything inside it, and the classes the hook gives the hints it creates (once, not per tip).
Put it around the page content or the layout's main area; one per page is enough.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `class` | `:any` | `"contents"` | Default `contents`: the host adds no box to the layout. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.tooltip_tip>`

Only the bubble of a tooltip, in the page flow: no trigger, no hook, no floating. For previews
and for hints you place yourself.

    <.tooltip_tip arrow="bottom">Search <.kbd variant="dark">⌘K</.kbd></.tooltip_tip>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `color` | `:string` | `"neutral"` | `neutral`, `light`, `dark`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `size` | `:string` | `"sm"` | `sm`, `md` - `sm` is the 12px hint of `tooltip/1`; `md` the larger 12.5px one (more padding, a deeper shadow). |
| `arrow` | `:string` | `nil` | `nil`, `top`, `bottom`, `left`, `right` - The side the arrow is drawn on (it points away from the bubble); no arrow by default. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/tooltip.ex`
- Tests:
  - `test/ledger_ui/components/tooltip_test.exs`
  - `test/ledger_ui/perf/optin_test.exs`
  - `test/ledger_ui/perf/tooltip_select_diff_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/float.js`
  - `priv/static/ledger_ui/hooks/tip.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
