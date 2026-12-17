---
name: ledger-ui-donut-list
description: >-
  Working on the Ledger UI component donut_list (donut_list, donut_alert) in the ledger_ui repo: A ring with the total in the middle and, under it, a list with one row per slice: a coloured dot, the label, the amount and the percentage (the "orders by status" block of a dashboard).
disable-model-invocation: true
---

# LedgerUI.Components.DonutList

Components: `<.donut_list>`, `<.donut_alert>`. Source: `lib/ledger_ui/components/donut_list.ex`.

## How it works

A ring with the total in the middle and, under it, a list with one row per slice: a coloured dot, the label, the amount and the percentage (the "orders by status" block of a dashboard). The ring is drawn on the server as SVG, so it shows without JavaScript and without Chart.js, in any palette; under `data-palette="midone"` the ring is drawn as slices (the colour at 40% with a 1px edge, as the Chart.js doughnut of the template) and the dots take the same look.

- Source: `lib/ledger_ui/components/donut_list.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.DonutList`).
- Hooks: none, nothing to import in JS.

## Use

A ring with the total in the middle and, under it, a list with one row per slice: a coloured dot,
the label, the amount and the percentage (the "orders by status" block of a dashboard). The ring
is drawn on the server as SVG, so it shows without JavaScript and without Chart.js, in any
palette; under `data-palette="midone"` the ring is drawn as slices (the colour at 40% with a 1px edge, as the Chart.js doughnut of the template) and the dots take the same look.

    <.donut_list
      id="orders-status"
      total="1,304"
      total_label="Total orders"
      unit="orders"
      items={[
        %{label: "Paid", value: 812, pct: 62, tone: "success"},
        %{label: "Waiting", value: 364, pct: 28, tone: "pending"},
        %{label: "Refunded", value: 128, pct: 10, tone: "danger"}
      ]}
    >
      <:footer>
        <.donut_alert href="/orders" action="Review">
          <span class="font-medium">12</span> waiting over 2 days
        </.donut_alert>
      </:footer>
    </.donut_list>

Each item: `:label`, `:value` (a number or text), `:pct` (a number, 0 to 100; it draws the arc and
is written as `62%`) and `:tone` (`primary`, `secondary`, `success`, `pending`, `warning`,
`danger`; the series colours of the kit: accent, neutral, pos, warn, warn-2, neg). Without `:pct`
the arc is `value` over the sum of the numeric values. `unit` follows each value (`812 orders`).
`total` is the figure in the middle; when `nil` it is the sum of the numeric values.

The `footer` slot is for an alert row under the list (a link, a banner); it is drawn with a top
space and no frame of its own.  `donut_alert/1` is the alert row of the Midone block.

Parts: `data-part` `donut-list`, `donut-ring`, `donut-arc`, `donut-slice` (midone), `donut-total`, `donut-row`, `donut-footer`.

## `<.donut_list>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `items` (required) | `:list` |  |  |
| `total` | `:any` | `nil` | The figure in the middle; the sum of the values when `nil`. |
| `total_label` | `:string` | `nil` | The small text over the total (default: translated "Total"). |
| `unit` | `:string` | `nil` | Text after each value (`orders`). |
| `locale` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>` - An alert row under the list.

## `<.donut_alert>`

The alert row of the Midone "orders by status" block: an icon, the text and a trailing action,
tinted by `tone` (`pending` or `danger`).

    <.donut_alert href={~p"/orders"} icon="clock" action="Review">
      <span class="font-medium">12</span> waiting over 2 days
    </.donut_alert>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `tone` | `:string` | `"pending"` | `pending`, `danger` |
| `icon` | `:string` | `"clock"` |  |
| `action` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/donut_list.ex`
- Tests:
  - `test/ledger_ui/components/donut_list_test.exs`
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
