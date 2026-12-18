---
name: ledger-ui-sparkline
description: >-
  Working on the Ledger UI component sparkline (sparkline) in the ledger_ui repo: The canvas's sparkline: a line with a soft fill under it, drawn on the server from a list of numbers (the highest at the top), so it renders without JavaScript.
disable-model-invocation: true
---

# LedgerUI.Components.Sparkline

Components: `<.sparkline>`. Source: `lib/ledger_ui/components/sparkline.ex`.

## How it works

The canvas's sparkline: a line with a soft fill under it, drawn on the server from a list of numbers (the highest at the top), so it renders without JavaScript. Styled only with Tailwind utilities; the line draws in once on mount (the area fades in, the end dot pops).

- Source: `lib/ledger_ui/components/sparkline.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Sparkline`).
- Hooks: none, nothing to import in JS.

## Use

The canvas's sparkline: a line with a soft fill under it, drawn on the server from a list of
numbers (the highest at the top), so it renders without JavaScript. Styled only with Tailwind
utilities; the line draws in once on mount (the area fades in, the end dot pops).

    <.sparkline id="bb" values={[8, 12, 9, 14, 11, 16]} />
    <.sparkline id="itau" values={@balances} color="primary" />

`color="primary"` draws it in the accent, `neutral` (default) in the ink. The SVG stretches to
the width of its box (`preserveAspectRatio="none"`); the box gets its size from `class`/`style`.
`variant="backdrop"` is the faded panel at the right of a `kpi_card` (it positions itself
absolutely inside the card body); `variant="canvas"` is the 96x30 one of `kpi_card size="canvas"`, at `right-3 bottom-3` (12px), `opacity-95`, not catching the pointer; `variant="corner"` is the small 96x30 one at the bottom right of the
card body (no panel behind it). `dot={false}` leaves out the dot at the end of the line.
`id` names the gradient of the fill and must be unique on the page.

`variant="bars"` is the Panelo sparkline of a `kpi_card`: 32px tall bars of 2.5px with a 3px gap, in
`ink` at 15%, the last one in `ink` (the height of each is its share of the highest value; no
SVG, no line, no dot, `color` and `dot` do not apply).

    <.sparkline id="sent" variant="bars" values={[12, 18, 14, 20, 16, 24, 18, 22, 26, 20, 24, 28]} />

## `<.sparkline>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Names the gradient of the fill, so it must be unique. |
| `values` (required) | `:list` |  | Numbers for the line. |
| `color` | `:string` | `"neutral"` | `neutral`, `primary` |
| `variant` | `:string` | `"inline"` | `inline`, `backdrop`, `corner`, `canvas`, `bars` |
| `dot` | `:boolean` | `true` | The dot at the end of the line; `false` leaves it out. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/sparkline.ex`
- Tests:
  - `test/ledger_ui/components/sparkline_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
