---
name: ledger-ui-color-picker
description: >-
  Working on the Ledger UI component color_picker (color_picker) in the ledger_ui repo: A color picker that outputs hex text: a saturation/brightness area to drag, a hue slider, an optional opacity slider, a hex field and a row of preset swatches.
disable-model-invocation: true
---

# LedgerUI.Components.ColorPicker

Components: `<.color_picker>`. Source: `lib/ledger_ui/components/color_picker.ex`.

## How it works

A color picker that outputs hex text: a saturation/brightness area to drag, a hue slider, an optional opacity slider, a hex field and a row of preset swatches.

- Source: `lib/ledger_ui/components/color_picker.ex`
- Hooks: `LedgerUI.ColorPicker`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ColorPicker`).
- Hook `LedgerUI.ColorPicker` is heavy, not in `"ledger_ui/core"`: `import ColorPicker from "ledger_ui/hooks/color_picker"` and register `"LedgerUI.ColorPicker": ColorPicker` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

A color picker that outputs hex text: a saturation/brightness area to drag, a hue slider, an
optional opacity slider, a hex field and a row of preset swatches.

    <.color_picker field={@form[:color]} label="Stage color" />
    <.color_picker name="tag" value="#4C3FE0" presets={~w(#EB3B2F #F5A214 #18996E)} />
    <.color_picker field={@form[:overlay]} alpha locale="pt_BR" />
    <.color_picker name="brand" variant="swatches" hex_field presets={~w(#0D8F91 #2F5FD0 #8A5CD6)} />

The form gets `#6366F1` (upper case, `#RRGGBB`; with `alpha` a translucent color is
`#RRGGBBAA`) through a hidden input named like the field; every change fires a bubbling
`input` event from it, so `phx-change` runs. The behaviour lives in the `LedgerUI.ColorPicker`
hook (`priv/static/ledger_ui/hooks/color_picker.js`), so the picker needs a stable `id`.

`variant="compact"` is the bare canvas picker (a 220px saturation/brightness area of 120px and
the hue bar, nothing else); `variant="row"` is a wrapping flex row of swatches, sized by
`swatch_size` (`sm` 20px, default 26px, `lg` 34px). `loop` runs their canvas demo animation
(the compact area's marker wandering, or the row sliding in while the selection walks across the swatches).

`popover` draws the picker on a popover surface (300px), as in the reference of the
design; otherwise the picker has no surface of its own.

## `<.color_picker>`

Renders the color picker.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:string` |  |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `default` | `:string` | `"#4C3FE0"` |  |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `alpha` | `:boolean` | `false` |  |
| `presets` | `:list` | `["#4C3FE0", "#2763E6", "#1693CC", "#18996E", "#31A35B", "#F5A214", "#F06B0C", "#EB3B2F", "#DB428F", "#606A78"]` |  |
| `swatches` | `:list` | `nil` | The same as `presets`; it wins when given. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `labels` | `:map` | `%{}` |  |
| `variant` | `:string` | `"full"` | `full`, `compact`, `swatches`, `row` - `swatches` is the 8-column grid under no picker; `row` a wrapping row of swatches (20/26/34px); `compact` the 220px area and hue bar. |
| `loop` | `:boolean` | `false` | `compact` / `row`: the canvas demo animation (marker moving / selection walking). |
| `hex_field` | `:boolean` | `false` |  |
| `hex_label` | `:any` | `:default` |  |
| `swatch_size` | `:string` | `nil` | `nil`, ``, `sm`, `md`, `lg` |
| `popover` | `:boolean` | `false` |  |
| `disabled` | `:boolean` | `false` |  |
| `on_change` | `:any` | `nil` | An event name (pushed with `%{"id", "value"}`, to `target` when given) or a `%JS{}` (run in the browser). |
| `target` | `:any` | `nil` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/color_picker.ex`
- Tests: none yet; add `color_picker_test.exs` in `test/ledger_ui/components/`.
- Hook files:
  - `priv/static/ledger_ui/hooks/color_picker.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
