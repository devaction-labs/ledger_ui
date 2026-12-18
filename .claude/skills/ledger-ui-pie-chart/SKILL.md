---
name: ledger-ui-pie-chart
description: >-
  Working on the Ledger UI component pie_chart (pie_chart) in the ledger_ui repo: Pie chart: slices with rounded corners and a 4px gap, in the single hue of the `ink` (the slices go from solid to a light grey), with a legend that lifts the slice on hover.
disable-model-invocation: true
---

# LedgerUI.Components.PieChart

Components: `<.pie_chart>`. Source: `lib/ledger_ui/components/pie_chart.ex`.

## How it works

Pie chart: slices with rounded corners and a 4px gap, in the single hue of the `ink` (the slices go from solid to a light grey), with a legend that lifts the slice on hover. Drawn on the server as SVG, so it renders without JavaScript.

- Source: `lib/ledger_ui/components/pie_chart.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.PieChart`).
- Hooks: none, nothing to import in JS.

## Use

Pie chart: slices with rounded corners and a 4px gap, in the single hue of the `ink` (the slices go
from solid to a light grey), with a legend that lifts the slice on hover. Drawn on the server as
SVG, so it renders without JavaScript.

    <.pie_chart
      label="Fontes de tráfego"
      slices={[
        %{label: "Direto", value: 56},
        %{label: "Busca orgânica", value: 24},
        %{label: "Indicação", value: 13},
        %{label: "Social", value: 6}
      ]}
    />

Each slice is `%{label: .., value: number}` (the share is the value over the sum), in order from
the top, clockwise. The colour follows the position in the monochrome scale (`ink`, `ink` at 70%,
at 45%, `line-strong`, ...); a slice with `color: "var(--lu-chart-2)"` (a `--lu-*` token) brings its own,
for a series that is a colour on purpose. The percentage is written inside the slice (`labels={false}`
leaves it out), the legend is a list at the right (`legend={false}` leaves it out, and with
`legend_value={:value}` it shows the value instead of the share). The gap is a stroke in the colour
of the surface behind the chart (`gap_class`, `stroke-panel` by default; `stroke-tray` on a tray).
Hovering a legend row or a slice moves the slice outwards (CSS only).

## `<.pie_chart>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `slices` (required) | `:list` |  | `[%{label: .., value: number, color: nil \| "var(--lu-...)"}]`, from the top, clockwise. |
| `label` (required) | `:string` |  | What the chart shows, for assistive technology (`role="img"`). |
| `gap` | `:integer` | `4` | Gap between the slices, in px (also the rounding). |
| `size` | `:integer` | `200` | Side of the SVG, in px. |
| `labels` | `:boolean` | `true` | The percentage inside each slice (from 4%). |
| `legend` | `:boolean` | `true` |  |
| `legend_value` | `:atom` | `:percent` | `:percent`, `:value` - What the legend shows at the right of each name. |
| `gap_class` | `:string` | `"stroke-panel"` | The stroke that draws the gap: the colour of the surface behind the chart. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/pie_chart.ex`
- Tests:
  - `test/ledger_ui/components/pie_chart_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
