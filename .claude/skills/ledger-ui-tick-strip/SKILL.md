---
name: ledger-ui-tick-strip
description: >-
  Working on the Ledger UI component tick_strip (tick_strip) in the ledger_ui repo: One thin stroke per item, coloured by its status: the mini chart of a `kpi_card` that shows how many items are fine (`pos`), low (`warn`) or out (`neg`).
disable-model-invocation: true
---

# LedgerUI.Components.TickStrip

Components: `<.tick_strip>`. Source: `lib/ledger_ui/components/charts/tick_strip.ex`.

## How it works

One thin stroke per item, coloured by its status: the mini chart of a `kpi_card` that shows how many items are fine (`pos`), low (`warn`) or out (`neg`). Drawn on the server as one SVG that stretches to the width of its box (the strokes keep their 2.5px).

- Source: `lib/ledger_ui/components/charts/tick_strip.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.TickStrip`).
- Hooks: none, nothing to import in JS.

## Use

One thin stroke per item, coloured by its status: the mini chart of a `kpi_card` that shows
how many items are fine (`pos`), low (`warn`) or out (`neg`). Drawn on the server as one SVG that
stretches to the width of its box (the strokes keep their 2.5px).

    <.tick_strip items={@skus} by={&(&1.status)} />

`by` returns the tone of an item: `pos`, `warn`, `neg`, `info`, `neutral` or a series colour `c1`..`c5`
(`success`, `warning` and `error` are read as `pos`, `warn` and `neg`). Without `by` an item is
its own tone (`["pos", "pos", "neg"]`) or a map with a `:tone` or `:status` key. `item_title`
returns the hover text of a stroke (a native tooltip; default: the `:label` or `:name` of a map).

The SVG is `role="img"` with an `aria-label` that sums it up (`29 items: 15 good, 8 warning, 6
critical`, translated); `label` replaces it.

## `<.tick_strip>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `items` (required) | `:list` |  | One stroke per item. |
| `by` | `:any` | `nil` | `fn item -> tone`: `pos`, `warn`, `neg`, `info`, `neutral`, `c1`..`c5`. Default: the item itself, or its `:tone`/`:status`. |
| `item_title` | `:any` | `nil` | `fn item -> text`: the native tooltip of a stroke. Default: `:label`/`:name` of a map. |
| `label` | `:string` | `nil` | The `aria-label`; default: the count per tone, translated. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/charts/tick_strip.ex`
- Tests:
  - `test/ledger_ui/components/tick_strip_test.exs`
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
