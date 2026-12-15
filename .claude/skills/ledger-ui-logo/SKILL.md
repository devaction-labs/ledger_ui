---
name: ledger-ui-logo
description: >-
  Working on the Ledger UI component logo (logo) in the ledger_ui repo: The Ledger UI mark.
disable-model-invocation: true
---

# LedgerUI.Components.Logo

Components: `<.logo>`. Source: `lib/ledger_ui/components/logo.ex`.

## How it works

The Ledger UI mark. By default the chart glyph of the design canvas (an axis with a rising line) on a rounded tile: `tone="accent"` is a tile of the theme accent, `tone="mono"` the `inverse` tile. `mark="hexagon"` draws the README mark instead: a drop inside a hexagon (the ring follows the page ink, the drop takes the theme accent, or silver with `tone="mono"`).

- Source: `lib/ledger_ui/components/logo.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Logo`).
- Hooks: none, nothing to import in JS.

## Use

The Ledger UI mark. By default the chart glyph of the design canvas (an axis with a rising
line) on a rounded tile: `tone="accent"` is a tile of the theme accent, `tone="mono"` the `inverse` tile.
`mark="hexagon"` draws the README mark instead: a drop inside a hexagon (the ring follows the
page ink, the drop takes the theme accent, or silver with `tone="mono"`).

    <.logo />
    <.logo size={28} wordmark />
    <.logo tone="mono" size={56} />
    <.logo mark="hexagon" id="hero-logo" size={96} />

The tile is only utilities (`--s` is its side, set inline). With `mark="hexagon"`
and an `id` the drop gets a soft gradient named after it (`<id>-drop`); without one it is flat,
so the markup stays deterministic and logos never borrow each other's gradient.

## `<.logo>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` | Names the gradient of the drop; without one the drop is flat. |
| `mark` | `:string` | `"chart"` | `chart`, `hexagon` |
| `size` | `:integer` | `32` | The side of the mark, in px. |
| `glyph` | `:integer` | `nil` | The chart glyph's side in px (`chart` mark); half of `size` by default. |
| `tone` | `:string` | `"accent"` | `accent`, `mono`, `inverse` - `mono` is an inverse tile; `inverse` the opposite one (for an inverse surface). |
| `gap` | `:string` | `"base"` | `base`, `lg` - Mark to word: `base` is .4em, `lg` 10px (the canvas brand). |
| `wordmark` | `:boolean` | `false` | Adds "Ledger UI" after the mark. |
| `word_size` | `:integer` | `nil` | Size of the word in px (default 0.6 x size, at most 30). |
| `name` | `:string` | `nil` | Your brand's name, written after the mark (it implies `wordmark`) and used as its accessible name. |
| `context` | `:string` | `nil` | A muted line under the `name`: the workspace or the product line. |
| `label` | `:string` | `nil` | The accessible name (the `name`, or "Ledger UI"). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/logo.ex`
- Tests:
  - `test/ledger_ui/components/logo_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
