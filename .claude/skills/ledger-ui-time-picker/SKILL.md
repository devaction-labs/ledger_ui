---
name: ledger-ui-time-picker
description: >-
  Working on the Ledger UI component time_picker (time_picker_panel, time_picker) in the ledger_ui repo: Time picker: an input with a clock icon that opens a scrollable list of times (`variant="input"`), or a list of fixed slots (`variant="list"`).
disable-model-invocation: true
---

# LedgerUI.Components.TimePicker

Components: `<.time_picker_panel>`, `<.time_picker>`. Source: `lib/ledger_ui/components/time_picker.ex`.

## How it works

Time picker: an input with a clock icon that opens a scrollable list of times (`variant="input"`), or a list of fixed slots (`variant="list"`).

- Source: `lib/ledger_ui/components/time_picker.ex`
- Hooks: `LedgerUI.TimePicker`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.TimePicker`).
- Hook `LedgerUI.TimePicker` is heavy, not in `"ledger_ui/core"`: `import TimePicker from "ledger_ui/hooks/time_picker"` and register `"LedgerUI.TimePicker": TimePicker` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

Time picker: an input with a clock icon that opens a scrollable list of times
(`variant="input"`), or a list of fixed slots (`variant="list"`).

    <.time_picker field={@form[:opens_at]} placeholder="Choose time..." />
    <.time_picker name="alarm" time_24hr min_time="15:00" max_time="22:30" minute_step={15} />
    <.time_picker field={@form[:slot]} variant="list" min_time="14:00" max_time="14:45" minute_step={15} />

The form gets `"HH:MM"` (24-hour) through a hidden input named like the field and every change
fires a bubbling `input` event, so `phx-change` runs. The behaviour lives in the
`LedgerUI.TimePicker` hook (`priv/static/ledger_ui/hooks/time_picker.js`).

`time_picker_panel/1` renders only the popup surface (a popover with the list of times), or with
`variant="bare"` the plain list of the canvas (no box, 110px wide, mono 13px, 32px rows) that
`loop` scrolls up and down.

## `<.time_picker_panel>`

The popup surface: a popover with the list of times (or, `variant="bare"`, the plain list).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `times` | `:list` | `[]` | The `"HH:MM"` texts of the buttons. |
| `value` | `:any` | `nil` | The chosen time (`"HH:MM"`) highlighted. |
| `variant` | `:string` | `"popover"` | `popover`, `bare` - `popover` is the box of the popup; `bare` the plain 110px list, with no box or hover. |
| `loop` | `:boolean` | `false` | `variant="bare"`: the canvas demo, the list scrolling down and back (8s). |
| `height` | `:integer` | `180` | `variant="bare"`: the height of the list, in px. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.time_picker>`

Renders a time input.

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
| `time_24hr` | `:boolean` | `false` |  |
| `min_time` | `:string` | `nil` |  |
| `max_time` | `:string` | `nil` |  |
| `minute_step` | `:integer` | `5` |  |
| `step` | `:integer` | `nil` | The same as `minute_step`; it wins when given. |
| `hour_step` | `:integer` | `1` |  |
| `default_hour` | `:integer` | `12` |  |
| `display_format` | `:string` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `labels` | `:map` | `%{}` |  |
| `variant` | `:string` | `"input"` | `input`, `list` |
| `show_icon` | `:boolean` | `true` |  |
| `disabled` | `:boolean` | `false` |  |
| `on_change` | `:any` | `nil` | An event name (pushed with `%{"id", "value"}`, to `target` when given) or a `%JS{}` (run in the browser). |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:icon>` - Replaces the clock icon.
- `<:trailing>` - Buttons joined to the right of the input.

## Implement / change

- Source: `lib/ledger_ui/components/time_picker.ex`
- Tests:
  - `test/ledger_ui/components/time_picker_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/time_picker.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
