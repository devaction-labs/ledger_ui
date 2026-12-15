---
name: ledger-ui-target-sparkline
description: >-
  Working on the Ledger UI component target_sparkline (target_sparkline) in the ledger_ui repo: A sparkline with a goal: the line and its soft fill, a dashed line at the `target` with its label, and the points that miss the target drawn as `warn` dots.
disable-model-invocation: true
---

# LedgerUI.Components.TargetSparkline

Components: `<.target_sparkline>`. Source: `lib/ledger_ui/components/charts/target_sparkline.ex`.

## How it works

A sparkline with a goal: the line and its soft fill, a dashed line at the `target` with its label, and the points that miss the target drawn as `warn` dots. Drawn on the server (the paths stretch to the width of the box; the dots and the label are HTML, so they stay round and sharp).

- Source: `lib/ledger_ui/components/charts/target_sparkline.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.TargetSparkline`).
- Hooks: none, nothing to import in JS.

## Use

A sparkline with a goal: the line and its soft fill, a dashed line at the `target` with its
label, and the points that miss the target drawn as `warn` dots. Drawn on the server (the paths
stretch to the width of the box; the dots and the label are HTML, so they stay round and sharp).

    <.target_sparkline id="taxa" values={@taxa} target={95.0} target_label="Meta 95,0%" />

`better="higher"` (default) means a point under the target misses it; `better="lower"` (a
response time, a defect rate) means a point over it does. `color` is the line (`c1`..`c5`, `pos`,
`info`...). The height is 46px; `class` can change it.

The box is `role="img"` with an `aria-label` that sums it up (points, last value, target, how many
miss it; translated), and each dot has its value as native tooltip. `format` writes the values of
the label and the tooltips (default: the number in the locale). `id` names the gradient and must be
unique on the page.

## `<.target_sparkline>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Names the gradient of the fill, so it must be unique. |
| `values` (required) | `:list` |  | Numbers for the line. |
| `target` (required) | `:any` |  | The goal: a number. |
| `target_label` | `:string` | `nil` | Text under the target line (`Meta 95,0%`). |
| `better` | `:string` | `"higher"` | `higher`, `lower` - `higher`: points under the target miss it. `lower`: points over it do. |
| `color` | `:string` | `"c1"` | `c1`, `c2`, `c3`, `c4`, `c5`, `info`, `ink`, `neg`, `neutral`, `pos`, `warn`, `error`, `success`, `warning` - The line and the fill. |
| `format` | `:any` | `nil` | `fn number -> text` for the values of the label and the tooltips. |
| `label` | `:string` | `nil` | The `aria-label`; default: a summary, translated. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/charts/target_sparkline.ex`
- Tests:
  - `test/ledger_ui/components/target_sparkline_test.exs`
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
