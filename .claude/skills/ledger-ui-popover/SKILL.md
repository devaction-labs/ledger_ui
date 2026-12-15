---
name: ledger-ui-popover
description: >-
  Working on the Ledger UI component popover (popover) in the ledger_ui repo: A card with an arrow next to its trigger (`<.popover>`), for more than a tooltip holds.
disable-model-invocation: true
---

# LedgerUI.Components.Popover

Components: `<.popover>`. Source: `lib/ledger_ui/components/popover.ex`.

## How it works

A card with an arrow next to its trigger (`<.popover>`), for more than a tooltip holds.

- Source: `lib/ledger_ui/components/popover.ex`
- Hooks: `LedgerUI.Float`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Popover`).
- Hook `LedgerUI.Float` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A card with an arrow next to its trigger (`<.popover>`), for more than a tooltip holds.

    <.popover id="lesson">
      <:trigger><.button variant="primary">Lessons</.button></:trigger>
      <:title>Group Lesson</:title>
      <p class="mt-2">Lorem ipsum dolor sit amet.</p>
    </.popover>

    <.popover id="john" trigger_on="hover" placement="top" width="192px">...</.popover>

Opens and closes from the browser (`LedgerUI.toggle("lesson")`), from the server
(`LedgerUI.close(socket, "lesson")`) or from `open`; a click outside and Esc close it. The
`LedgerUI.Float` hook (`priv/static/ledger_ui/hooks/float.js`) places it (`placement`, `fallbacks` when there
is no room, `offset`), draws the arrow and runs `on_open` / `on_close` (an event name with payload
`%{"id" => id}` to `target`, or a `%JS{}`).

The panel is a `role="dialog"` named by its `:title` or by `label`. `width` is the card's width
(272px by default; `nil` leaves it to its content).

## `<.popover>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `placement` | `:string` | `"right-start"` | `bottom-start`, `bottom`, `bottom-end`, `top-start`, `top`, `top-end`, `left-start`, `left`, `left-end`, `right-start`, `right`, `right-end` |
| `fallbacks` | `:list` | `["bottom", "top"]` |  |
| `offset` | `:integer` | `12` |  |
| `trigger_on` | `:string` | `"click"` | `click`, `hover` |
| `arrow` | `:boolean` | `true` |  |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `label` | `:string` | `nil` | The accessible name of the card when there is no `:title` (default: a generic "Dialog"). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` | Merged into the card. |
| `width` | `:string` | `"272px"` | The card's width; `nil` for its content's. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`
- `<:title>`
- `<:trigger>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/popover.ex`
- Tests:
  - `test/ledger_ui/components/popover_test.exs`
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
