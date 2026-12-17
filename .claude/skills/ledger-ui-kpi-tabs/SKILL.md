---
name: ledger-ui-kpi-tabs
description: >-
  Working on the Ledger UI component kpi_tabs (kpi_tabs) in the ledger_ui repo: Each key figure is a tab: pick one and the chart beside it changes to that series (the "sales report" block of a dashboard).
disable-model-invocation: true
---

# LedgerUI.Components.KpiTabs

Components: `<.kpi_tabs>`. Source: `lib/ledger_ui/components/kpi_tabs.ex`.

## How it works

Each key figure is a tab: pick one and the chart beside it changes to that series (the "sales report" block of a dashboard). The tab shows the label, the value and a delta; the selected one gets an accent underline. The body (the chart, its legend) is the inner block, drawn under the tabs inside the same frame.

- Source: `lib/ledger_ui/components/kpi_tabs.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.KpiTabs`).
- Hooks: none, nothing to import in JS.

## Use

Each key figure is a tab: pick one and the chart beside it changes to that series (the "sales
report" block of a dashboard). The tab shows the label, the value and a delta; the selected one
gets an accent underline. The body (the chart, its legend) is the inner block, drawn under
the tabs inside the same frame.

    <.kpi_tabs
      id="sales"
      active={@metric}
      on_change="set_metric"
      tabs={[
        %{name: "revenue", label: "Revenue", value: "$396,000", delta: "32.9%"},
        %{name: "orders", label: "Orders", value: "4,812", delta: "18.2%"},
        %{name: "avg", label: "Avg. order", value: "$82.30", delta: "-1.2%"}
      ]}
    >
      <.chart id="sales-chart" options={@options} />
    </.kpi_tabs>

The server owns the selection (`active`): a click pushes `on_change` (an event name; the payload
is `%{"id" => id, "tab" => name}`) and the LiveView assigns the new `active` and the series of
the chart. A tab with a `:patch` (or `:navigate`) is a link instead, so the choice lives in the URL.
`on_change` may be a `%Phoenix.LiveView.JS{}` too (push your own payload with `JS.push/2`).

Each tab is a map: `:name`, `:label`, `:value`, `:delta` (the arrow follows the sign, as in
`kpi_strip/1`: `:trend`, `:delta_tone`), optionally `:hint` (a small supporting text under the value, e.g.
`"$334.22 so far"`) and `:patch` / `:navigate`.
`frame={false}` leaves out the surrounding panel, for a card of your own.

Parts: `data-part` `kpi-tabs`, `kpi-tabs-list`, `kpi-tab`, `kpi-tab-hint`, `kpi-tabs-body`.

## `<.kpi_tabs>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `tabs` (required) | `:list` |  | Maps with `:name`, `:label`, `:value`, `:delta`. |
| `active` | `:string` | `nil` | The `name` of the selected tab (the first when `nil`). |
| `on_change` | `:any` | `nil` | Event name (or `%JS{}`) pushed when a tab is clicked. |
| `frame` | `:boolean` | `true` |  |
| `label` | `:string` | `nil` | `aria-label` of the tab list. |
| `locale` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - The chart (or anything) that follows the selected tab.

## Implement / change

- Source: `lib/ledger_ui/components/kpi_tabs.ex`
- Tests:
  - `test/ledger_ui/components/kpi_tabs_test.exs`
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
