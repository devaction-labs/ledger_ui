---
name: ledger-ui-ring-month
description: >-
  Working on the Ledger UI component ring_month (ring_month) in the ledger_ui repo: The month as a ring: one spoke per day (day 1 at the top, clockwise), the outer ring with the share of each series and a hollow circle where the pace says the total should be.
disable-model-invocation: true
---

# LedgerUI.Components.RingMonth

Components: `<.ring_month>`. Source: `lib/ledger_ui/components/charts/ring_month.ex`.

## How it works

The month as a ring: one spoke per day (day 1 at the top, clockwise), the outer ring with the share of each series and a hollow circle where the pace says the total should be. Drawn on the server as SVG (no JavaScript needed to read it).

- Source: `lib/ledger_ui/components/charts/ring_month.ex`
- Hooks: `LedgerUI.Enter`, `LedgerUI.RingMonth`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.RingMonth`).
- Hook `LedgerUI.Enter` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.RingMonth` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

The month as a ring: one spoke per day (day 1 at the top, clockwise), the outer ring with the
share of each series and a hollow circle where the pace says the total should be. Drawn on the
server as SVG (no JavaScript needed to read it).

    <.ring_month id="receb" days={30} today={24} month={~D[2026-11-01]}
      series={[%{id: :direct, label: "Venda direta", color: "c1", pending: 3_500}, ...]}
      days_data={@per_day} last_month={@last_month}
      target={400_000} pace={313_300} format={&brl/1}>
      <:center label="Recebimentos" value="R$ 303,6 mil" sub="76% de R$ 400 mil" />
    </.ring_month>

  * `series`: up to 5 `%{id, label, color: "c1".."c5", pending: number | nil}` (colours are the
    `--lu-series-1..5` tokens, utilities `bg-series-N`, `stroke-series-N`...).
  * `days_data`: one entry per day (day 1 first), a map `%{series_id => number}` (or a list in the
    order of `series`). Days after `today` are drawn in grey from `last_month`, a list with the
    total of the same day last month.
  * the outer ring spans the elapsed fraction of the month (`today / days`) split by each series'
    share of the total so far; the circle marks `elapsed * pace / total`, and the seal in the centre
    says "Below pace" (warn) when the total is under `pace`, "On pace" (pos) when it is over, and
    "Target met" when it reached `target`.
  * a spoke's segments are 8px capsules with 3px between them; one too short to be a capsule joins the longest of the day.
  * `progress_only` draws only the ring (no spokes, no labels), for a compact card.

## Interaction

The centre is the tooltip. Hovering (or focusing) a spoke dims the other days and the centre shows
that day (date, total, leading series, change against the same day last month; today shows
"Still counting", future days the last month's value as "Expected"). Hovering an arc of the outer
ring lights only that series on the spokes and the ring, and the centre shows its total, share and
what is in transit. This is plain CSS (`:has()`, `:hover` and `data-active`); the `LedgerUI.RingMonth`
hook adds the keyboard (arrows walk the days with a roving tabindex, `Esc` goes back to the summary) and
links the rows of a `breakdown_list` (`ring={id}`): their `data-lu-series` rows light the series here.

Accessibility: the SVG is `role="img"` with a summary in `aria-label`, and a visually hidden table has
the values of every day.

## `<.ring_month>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | DOM id of the chart; a `breakdown_list` links to it with `ring={id}`. |
| `days` | `:integer` | `30` | `28`, `29`, `30`, `31` - Days of the month (one spoke each). |
| `today` | `:integer` | `nil` | Days elapsed (0..days); the day `today` is the last one drawn in colour. Default: `days` (a closed month). |
| `series` | `:list` | `[]` | Up to 5 series: `[%{id: term, label: "Direct", color: "c1".."c5", pending: number \| nil}]`. `color` defaults to the position; `pending` is what is still in transit. |
| `days_data` | `:list` | `[]` | One entry per day, day 1 first: a map `%{series_id => number}` or a list of numbers in the order of `series`. |
| `last_month` | `:list` | `[]` | Total of each day of the last month (day 1 first): the grey spokes of the days to come. |
| `month` | `:any` | `nil` | A `Date` of the month shown: the centre then writes the weekday and month (`seg, 9 nov`). Without it: `Day 9`. |
| `target` | `:any` | `nil` | Target of the month (number): the % in the centre. |
| `pace` | `:any` | `nil` | Where the total should be today to hit the target: places the hollow circle. |
| `format` | `:any` | `nil` | Function of one number returning the text of a value. Default: the kit's compact number for the locale. |
| `size` | `:integer` | `320` | Side of the chart in px. |
| `progress_only` | `:boolean` | `false` | Only the progress ring (no spokes, no labels, no hover): the compact variant. |
| `label` | `:string` | `nil` | Name of the chart in the `aria-label` and the table caption. Default: the centre label. |
| `labels` | `:map` | `%{}` | Overrides of the texts by key (`:day`, `:total`, `:last_month`, `:below_pace`, `:on_pace`, `:goal_met`, `:counting`, `:forecast`, `:last_same_day`, `:all_received`, `:led`, `:of_received`, `:in_transit`, `:day_n`). |
| `enter` | `:integer` | `nil` | The position of the ring in its group: it enters with a stagger (`data-lu-enter`, `style="--i: N"`; the rays and the arcs draw in). Needs an `id`. The interactive ring keeps its `LedgerUI.RingMonth` hook, which runs the entry too; with `progress_only` the hook is `LedgerUI.Enter`. `nil`: no entry motion. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:center>` - attrs: `label`, `value`, `count`, `decimals`, `prefix`, `suffix`, `sub`, `seal`, `seal_tone` - The summary in the centre (the slot is read once; its attrs are the texts).

## Implement / change

- Source: `lib/ledger_ui/components/charts/ring_month.ex`
- Tests:
  - `test/ledger_ui/components/charts/ring_month_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/enter.js`
  - `priv/static/ledger_ui/hooks/ring_month.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
