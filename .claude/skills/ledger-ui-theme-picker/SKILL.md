---
name: ledger-ui-theme-picker
description: >-
  Working on the Ledger UI component theme_picker (theme_picker) in the ledger_ui repo: Lets the user choose a named palette: a menu in the top bar or a grid of previews on a settings page.
disable-model-invocation: true
---

# LedgerUI.Components.ThemePicker

Components: `<.theme_picker>`. Source: `lib/ledger_ui/components/theme_picker.ex`.

## How it works

Lets the user choose a named palette: a menu in the top bar or a grid of previews on a settings page. Each option previews its own colors.

- Source: `lib/ledger_ui/components/theme_picker.ex`
- Hooks: `LedgerUI.ThemePicker`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ThemePicker`).
- Hook `LedgerUI.ThemePicker` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Lets the user choose a named palette: a menu in the top bar or a grid of previews on a settings
page. Each option previews its own colors.

    <.theme_picker id="palette" />
    <.theme_picker id="palette" variant="grid" />
    <.theme_picker id="palette" themes={~w(ledger noite)} label="Tema" />

The palette is apart from the mode: `theme_switch/1` picks light, dark or system, the picker
picks which palette. The `LedgerUI.ThemePicker` hook puts the choice on
`<html data-palette>`, keeps it in `localStorage["ledger-palette"]`, marks the option and tells every
picker through the `ledger:palette` window event. `on_change` also pushes `%{"theme" => id}` to
the LiveView. Put `<.theme_script theme="..." />` in the root layout so the stored palette is on
before the first paint.

`assets/css/ledger_ui.css` ships `panelo` (the default since Phase 9: near-black neutrals, one blue accent, flat surfaces; `<html data-palette="panelo">`
or no attribute), `ledger` (Aurora, the default until Phase 9: plum neutrals, mint brand; `<html data-palette="ledger">`), `classic` (the palette from before Aurora: warm neutrals, teal, black primary button; `<html data-palette="classic">`),
`crepusculo` (`<html data-palette="crepusculo">`: indigo brand, Inter Tight headings, its own hero and auth art) and `midone`;
`themes/0` lists them first-class next to the sample previews. Pass `themes={~w(panelo ledger classic crepusculo)}` for the real ones.

`themes` takes ids of the built-in list (`themes/0`) or maps `%{id, label}` (optionally `bg`,
`accent`, `ink` for the preview).

## `<.theme_picker>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `variant` | `:string` | `"menu"` | `menu`, `grid` |
| `themes` | `:list` | `nil` | Ids or `%{id, label}` maps; default `themes/0`. |
| `default` | `:string` | `nil` | The theme shown when nothing is stored. |
| `current` | `:string` | `nil` | The same as `default`. |
| `label` | `:string` | `nil` |  |
| `placement` | `:string` | `"bottom-end"` | `bottom-end`, `bottom-start` |
| `on_change` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `open` | `:boolean` | `false` | `variant="menu"`: a static preview of the open menu, in the flow and without the trigger. |
| `loop` | `:boolean` | `false` | `variant="grid"`: the demo motion, each box takes the highlight in turn. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/theme_picker.ex`
- Tests:
  - `test/ledger_ui/components/theme_picker_test.exs`
  - `test/ledger_ui/js_hidden_attr_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/theme_picker.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
