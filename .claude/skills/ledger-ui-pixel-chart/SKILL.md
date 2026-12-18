---
name: ledger-ui-pixel-chart
description: >-
  Working on the Ledger UI component pixel_chart (pixel_chart) in the ledger_ui repo: Pixel chart: a mosaic of square cells where each column is a stack of two or three series, drawn on the server as plain HTML (no JavaScript, no SVG).
disable-model-invocation: true
---

# LedgerUI.Components.PixelChart

Components: `<.pixel_chart>`. Source: `lib/ledger_ui/components/pixel_chart.ex`.

## How it works

Pixel chart: a mosaic of square cells where each column is a stack of two or three series, drawn on the server as plain HTML (no JavaScript, no SVG). It is the "sales trend" of the Panelo analytics.

- Source: `lib/ledger_ui/components/pixel_chart.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.PixelChart`).
- Hooks: none, nothing to import in JS.

## Use

Pixel chart: a mosaic of square cells where each column is a stack of two or three series, drawn on
the server as plain HTML (no JavaScript, no SVG). It is the "sales trend" of the Panelo analytics.

    <.pixel_chart
      id="sales"
      label="Receita por mês, novos e recorrentes"
      series={[
        %{name: "Recorrentes", values: @recurring},
        %{name: "Novos", values: @new}
      ]}
      labels={~w(JAN FEV MAR ABR MAI JUN JUL AGO SET OUT NOV DEZ)}
      group={4}
      tips={@tips}
    />

Each series is a list with one number per column. The columns are stacked from the base in the
order of `series`: the first is solid `ink`, the second `ink` at 22%, the third at 10%; the empty
cells are `line`. The number of cells of a column is its value over `max` (default: the highest
sum of a column) times `rows`. `labels` go under the mosaic in the mono face, spread across the
width; with `group` columns per label (4 columns for each month) the tooltips follow the labels:
`tips` is one `%{title: "Jun 2026", rows: [["Novos", "38k"], ["Recorrentes", "18k"]]}` per group,
shown when the pointer or the keyboard focus is on the group, or the one at `pin` always. Colours
are only `ink` and `line` tokens, so the chart is monochrome in both themes.

## `<.pixel_chart>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `series` (required) | `:list` |  | `[%{name: "Recorrentes", values: [..]}]`: first series at the base. Up to three; names are for the tooltips and the accessible description. |
| `labels` | `:list` | `[]` | Labels under the mosaic (mono, 11px, spread). |
| `rows` | `:integer` | `22` | Cells in the height of the mosaic. |
| `max` | `:any` | `nil` | Value of a full column (default: the highest sum). |
| `group` | `:integer` | `1` | Columns that share a tooltip (the columns of a month): one `tips` entry per group. |
| `tips` | `:list` | `[]` | `[%{title: .., rows: [[name, value]]}]` per group. |
| `pin` | `:integer` | `nil` | Group whose tooltip is always visible. |
| `label` (required) | `:string` |  | What the chart shows, for assistive technology (`role="img"`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/pixel_chart.ex`
- Tests:
  - `test/ledger_ui/components/pixel_chart_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
