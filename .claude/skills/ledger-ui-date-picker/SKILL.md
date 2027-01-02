---
name: ledger-ui-date-picker
description: >-
  Working on the Ledger UI component date_picker (date_picker_panel, date_picker_calendar, date_picker) in the ledger_ui repo: Date picker: one date, several dates or a range, with limits, disabled days, a custom text format and presets.
disable-model-invocation: true
---

# LedgerUI.Components.DatePicker

Components: `<.date_picker_panel>`, `<.date_picker_calendar>`, `<.date_picker>`. Source: `lib/ledger_ui/components/date_picker.ex`.

## How it works

Date picker: one date, several dates or a range, with limits, disabled days, a custom text format and presets. The calendar pops under the input or stays inline.

- Source: `lib/ledger_ui/components/date_picker.ex`
- Hooks: `LedgerUI.DatePicker`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.DatePicker`).
- Hook `LedgerUI.DatePicker` is heavy, not in `"ledger_ui/core"`: `import DatePicker from "ledger_ui/hooks/date_picker"` and register `"LedgerUI.DatePicker": DatePicker` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

Date picker: one date, several dates or a range, with limits, disabled days, a custom
text format and presets. The calendar pops under the input or stays inline.

    <.date_picker field={@form[:due_on]} placeholder="Choose date..." />
    <.date_picker name="trip" mode="range" value={{~D[2026-10-10], ~D[2026-10-20]}} />
    <.date_picker name="days" mode="multiple" disabled_weekdays={[0, 6]} week_start={1} />
    <.date_picker start_field={@form[:from]} end_field={@form[:to]} locale="pt_BR"
      presets={[{"Este mês", "this_month"}, {"Mês passado", "last_month"}]} />

The input shows the date in `display_format` (flatpickr tokens `Y y m n d j F M l D`); the
form gets ISO text through hidden inputs named like the field (`name` for one date,
`name[]` for `multiple` and `range`, with an empty `name[]` first). A pick fires a
bubbling `input` event, so `phx-change` runs.

The behaviour lives in the `LedgerUI.DatePicker` hook (`priv/static/ledger_ui/hooks/date_picker.js`).
The popup is an overlay: `LedgerUI.open/close/toggle("id-pop")` is not needed, the hook
opens it; `date_picker_clear/1` empties the picker.

`date_picker_panel/1` renders just the calendar surface (a popover with the month), the markup
the popup is made of.

## `<.date_picker_panel>`

The calendar surface of the picker: month title with arrows, weekday letters and the days,
optionally with a column of `presets` on the left.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `month` | `:any` | `nil` | A `Date` of the month to show (today's month by default). |
| `selected` | `:any` | `nil` | A date or a list of dates drawn as selected. |
| `range` | `:any` | `nil` | `{from, to}`: painted as a continuous band. |
| `today` | `:any` | `nil` |  |
| `min` | `:any` | `nil` |  |
| `max` | `:any` | `nil` |  |
| `disabled_dates` | `:list` | `[]` |  |
| `disabled_weekdays` | `:list` | `[]` |  |
| `week_start` | `:integer` | `0` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `months` | `:list` | `nil` |  |
| `weekdays` | `:list` | `nil` |  |
| `labels` | `:map` | `%{}` |  |
| `presets` | `:list` | `[]` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.date_picker_calendar>`

The month: title, arrows, weekday letters and day buttons.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `month` | `:any` | `nil` |  |
| `selected` | `:any` | `nil` |  |
| `range` | `:any` | `nil` |  |
| `today` | `:any` | `nil` |  |
| `min` | `:any` | `nil` |  |
| `max` | `:any` | `nil` |  |
| `disabled_dates` | `:list` | `[]` |  |
| `disabled_weekdays` | `:list` | `[]` |  |
| `week_start` | `:integer` | `0` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `months` | `:list` | `nil` |  |
| `weekdays` | `:list` | `nil` |  |
| `labels` | `:map` | `%{}` |  |

Any other HTML/phx attribute goes to the root element.

## `<.date_picker>`

Renders a date input with its calendar.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` |  |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `label_hint` | `:string` | `nil` | Text beside the label ("optional"), as in `input/1`; needs `label`. |
| `hint_align` | `:string` | `"end"` | `end`, `inline` - Where `label_hint` goes: `end` (pushed to the right) or `inline` (right after the label). |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `placeholder` | `:string` | `nil` |  |
| `mode` | `:string` | `"single"` | `single`, `multiple`, `range` |
| `range` | `:boolean` | `false` | The same as `mode="range"`. |
| `start_field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `end_field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `start_name` | `:string` | `nil` |  |
| `end_name` | `:string` | `nil` |  |
| `presets` | `:list` | `[]` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `range_separator` | `:string` | `nil` |  |
| `labels` | `:map` | `%{}` |  |
| `min` | `:any` | `nil` |  |
| `max` | `:any` | `nil` |  |
| `disabled_dates` | `:list` | `[]` |  |
| `disabled_weekdays` | `:list` | `[]` |  |
| `week_start` | `:integer` | `0` |  |
| `display_format` | `:string` | `nil` |  |
| `months` | `:list` | `nil` |  |
| `weekdays` | `:list` | `nil` |  |
| `today` | `:any` | `nil` |  |
| `inline` | `:boolean` | `false` |  |
| `show_icon` | `:boolean` | `true` |  |
| `skin` | `:string` | `nil` | `nil`, ``, `linea` |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `disabled` | `:boolean` | `false` |  |
| `on_change` | `:any` | `nil` | An event name (pushed with `%{"id", "value"}`, to `target` when given) or a `%JS{}` (run in the browser). |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:icon>` - Replaces the calendar icon.
- `<:trailing>` - Buttons joined to the right of the input.

## Implement / change

- Source: `lib/ledger_ui/components/date_picker.ex`
- Tests:
  - `test/ledger_ui/components/date_picker_test.exs`
  - `test/ledger_ui/components/filter_chip_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/date_picker.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
