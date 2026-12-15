---
name: ledger-ui-range
description: >-
  Working on the Ledger UI component range (range, range_slider) in the ledger_ui repo: Range slider: a rounded track with a round thumb, one value or a range of two.
disable-model-invocation: true
---

# LedgerUI.Components.Range

Components: `<.range>`, `<.range_slider>`. Source: `lib/ledger_ui/components/range.ex`.

## How it works

Range slider: a rounded track with a round thumb, one value or a range of two.

- Source: `lib/ledger_ui/components/range.ex`
- Hooks: `LedgerUI.Range`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Range`).
- Hook `LedgerUI.Range` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Range slider: a rounded track with a round thumb, one value or a range of two.

    <.range name="volume" value={50} color="primary" />
    <.range field={@form[:level]} label="Level" min={0} max={10} size="lg" show_value />
    <.range name="discount" label="Desconto" value={12} max={30} show_value value_format="%{value}%" />
    <.range start_name="from" end_name="to" value={{40, 280}} min={0} max={500} />
    <.range name="weight" orientation="vertical" value={40} />

The slider is a track, a fill and one or two thumbs, positioned by the custom properties
`--lu-sp` (the value, in %) and `--lu-rlo` (the lower value of a pair). The
`LedgerUI.Range` hook (`priv/static/ledger_ui/hooks/range.js`) drags the thumbs, takes the
arrow keys, Home, End and Page Up/Down (it adds `role="slider"` and the ARIA values to the
thumbs), keeps the value text, the fill and the marks in step, and writes the value to hidden
inputs named like the field, firing a bubbling `input` event so `phx-change` runs.

Deviations from the README: `color` has no default (no `c-*` class, the neutral look) and
`filled` defaults to `true` (`filled={false}` is the design's "sem filled"); the value is not a
native `<input type="range">` but hidden inputs.

## `<.range>`

Renders a range slider.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` |  |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `min` | `:any` | `0` |  |
| `max` | `:any` | `100` |  |
| `step` | `:any` | `1` |  |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `fill` | `:string` | `nil` |  |
| `variant` | `:string` | `"canvas"` | `canvas`, `classic` |
| `start_field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `end_field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `start_name` | `:string` | `nil` |  |
| `end_name` | `:string` | `nil` |  |
| `orientation` | `:string` | `"horizontal"` | `horizontal`, `vertical` |
| `height` | `:string` | `nil` | Height of a vertical slider (112px, the design's 8rem, by default). |
| `filled` | `:boolean` | `true` |  |
| `loop` | `:boolean` | `false` | The canvas demo animation: the value runs along the track (`--lu-sp` over 5s) and the thumb "grabs" it. The value in the hidden input stays. |
| `show_value` | `:boolean` | `false` |  |
| `value_format` | `:string` | `"%{value}"` |  |
| `marks` | `:list` | `[]` |  |
| `steppers` | `:boolean` | `false` |  |
| `decrease_label` | `:string` | `nil` |  |
| `increase_label` | `:string` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `disabled` | `:boolean` | `false` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.range_slider>`

Same as `range/1` (same attributes and slots), under the name the design vitrine uses.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` |  |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `min` | `:any` | `0` |  |
| `max` | `:any` | `100` |  |
| `step` | `:any` | `1` |  |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `fill` | `:string` | `nil` |  |
| `variant` | `:string` | `"canvas"` | `canvas`, `classic` |
| `start_field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `end_field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `start_name` | `:string` | `nil` |  |
| `end_name` | `:string` | `nil` |  |
| `orientation` | `:string` | `"horizontal"` | `horizontal`, `vertical` |
| `height` | `:string` | `nil` |  |
| `filled` | `:boolean` | `true` |  |
| `loop` | `:boolean` | `false` |  |
| `show_value` | `:boolean` | `false` |  |
| `value_format` | `:string` | `"%{value}"` |  |
| `marks` | `:list` | `[]` |  |
| `steppers` | `:boolean` | `false` |  |
| `decrease_label` | `:string` | `nil` |  |
| `increase_label` | `:string` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `disabled` | `:boolean` | `false` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/range.ex`
- Tests:
  - `test/ledger_ui/components/field_a11y_test.exs`
  - `test/ledger_ui/vitrine_api_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/range.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
