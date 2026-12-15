---
name: ledger-ui-countdown-bar
description: >-
  Working on the Ledger UI component countdown_bar (countdown_bar) in the ledger_ui repo: A thin bar that shows how much is left of a span of time or a stock: the fraction `value` (0 to 1) of the track is filled, like the 70% of "next delivery in 20h".
disable-model-invocation: true
---

# LedgerUI.Components.CountdownBar

Components: `<.countdown_bar>`. Source: `lib/ledger_ui/components/charts/countdown_bar.ex`.

## How it works

A thin bar that shows how much is left of a span of time or a stock: the fraction `value` (0 to 1) of the track is filled, like the 70% of "next delivery in 20h".

- Source: `lib/ledger_ui/components/charts/countdown_bar.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.CountdownBar`).
- Hooks: none, nothing to import in JS.

## Use

A thin bar that shows how much is left of a span of time or a stock: the fraction `value` (0 to 1)
of the track is filled, like the 70% of "next delivery in 20h".

    <.countdown_bar value={0.7} />
    <.countdown_bar value={0.2} tone="warn" />

`tone` colours the fill: `ink` (default), `pos`, `warn`, `neg`, `info`, `neutral` or `c1`..`c5`.
The bar is `role="img"` with an `aria-label` (`70% left`, translated; `label` replaces it). The
fill is a width, so the bar moves smoothly when `value` changes (not with `prefers-reduced-motion`).

## `<.countdown_bar>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `value` (required) | `:any` |  | The fraction left: a number from 0 to 1. |
| `tone` | `:string` | `"ink"` | `c1`, `c2`, `c3`, `c4`, `c5`, `info`, `ink`, `neg`, `neutral`, `pos`, `warn`, `error`, `success`, `warning` - The fill: `ink` (default), `pos`, `warn`, `neg`, `info`, `neutral` or `c1`..`c5`. |
| `label` | `:string` | `nil` | The `aria-label`; default: `70% left`, translated. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/charts/countdown_bar.ex`
- Tests:
  - `test/ledger_ui/components/countdown_bar_test.exs`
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
