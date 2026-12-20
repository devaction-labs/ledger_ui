---
name: ledger-ui-calendar-heat
description: >-
  Working on the Ledger UI component calendar_heat (calendar_heat) in the ledger_ui repo: Calendar heat map: one month as a grid of 7 columns, one cell per day with the day number (top right, semibold) and the count (bottom, muted), optionally with a 16px avatar.
disable-model-invocation: true
---

# LedgerUI.Components.CalendarHeat

Components: `<.calendar_heat>`. Source: `lib/ledger_ui/components/calendar_heat.ex`.

## How it works

Calendar heat map: one month as a grid of 7 columns, one cell per day with the day number (top right, semibold) and the count (bottom, muted), optionally with a 16px avatar. The weeks that hold the month's first and last day are completed with the days of the neighbour months (40% opacity, dashed border).

- Source: `lib/ledger_ui/components/calendar_heat.ex`
- Hooks: `LedgerUI.Calendar`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.CalendarHeat`).
- Hook `LedgerUI.Calendar` is heavy, not in `"ledger_ui/core"`: `import Calendar from "ledger_ui/hooks/calendar"` and register `"LedgerUI.Calendar": Calendar` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

Calendar heat map: one month as a grid of 7 columns, one cell per day with the day number (top
right, semibold) and the count (bottom, muted), optionally with a 16px avatar. The weeks that
hold the month's first and last day are completed with the days of the neighbour months (40%
opacity, dashed border).

    <.calendar_heat
      month={~D[2026-11-01]}
      today={~D[2026-11-13]}
      data={[
        %{date: ~D[2026-11-13], count: 8, avatar: %{name: "Ana Reis"}},
        %{date: ~D[2026-11-17], count: 12},
        %{date: ~D[2026-11-18], count: 3}
      ]}
      on_select="pick_day"
      legend
    />

`data` has one entry per day with activity (`%{date: Date, count: integer}` and, optionally,
`avatar: %{name: .., src: ..}`); a day without an entry has no count and no tone.

## Tones

The days with `count > 0` are split in `levels` (1 to 5, default 3) groups by quantile of the
counts, and each group gets a tone of `accent` over `panel` (7 / 15 / 26% with 3 levels). Today
is the inverse cell (`bg-inverse`) and the peak is a solid `accent` cell. `peak` is a `Date`,
`:auto` (the in-month day with the highest count, the first one on a tie; default) or `nil` (no peak).

## Accessibility and keyboard

The root is a `role="grid"` with a header row and one `role="row"` per week; every cell is a
`gridcell` with an `aria-label` such as "17 de novembro: 12 pedidos" (`unit_label` replaces the
noun, default "order(s)"). With `on_select` the cells are buttons (roving `tabindex`; the arrow keys,
Home and End move between days, Enter or a click send `%{"date" => "2026-11-17"}`); the keyboard
is the `LedgerUI.Calendar` hook, the same one of `<.calendar>`.

## `<.calendar_heat>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `month` (required) | `:any` |  | A `Date` inside the month to draw. |
| `data` | `:list` | `[]` | `[%{date: Date, count: integer, avatar: %{name:, src:}}]`. |
| `today` | `:any` | `nil` | A `Date`; default `Date.utc_today/0`. |
| `peak` | `:any` | `:auto` | A `Date`, `:auto` (the day with the highest count) or `nil` (none). |
| `week_start` | `:string` | `"mon"` | `mon`, `sun` |
| `on_select` | `:any` | `nil` | Event (or `JS`) of a day: sends `%{"date" => iso}`. Without it the cells are not buttons. |
| `levels` | `:integer` | `3` | Number of tones, 1 to 5. |
| `legend` | `:boolean` | `false` | Draws the "less ... more" scale below. |
| `unit_label` | `:string` | `nil` | The noun of the aria-label of a day (default: translated "order" / "orders"). |
| `id` | `:string` | `nil` | Default: `calendar-heat-<yyyy-mm>`. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/calendar_heat.ex`
- Tests:
  - `test/ledger_ui/components/calendar_heat_test.exs`
  - `test/ledger_ui/escape_scan_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/calendar.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
