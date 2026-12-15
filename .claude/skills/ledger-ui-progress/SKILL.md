---
name: ledger-ui-progress
description: >-
  Working on the Ledger UI component progress (progress, progress_stack, progress_bar, progress_ring) in the ledger_ui repo: Progress bar (`progress/1`) and the stacked bar of parts of a total (`progress_stack/1`).
disable-model-invocation: true
---

# LedgerUI.Components.Progress

Components: `<.progress>`, `<.progress_stack>`, `<.progress_bar>`, `<.progress_ring>`. Source: `lib/ledger_ui/components/progress.ex`.

## How it works

Progress bar (`progress/1`) and the stacked bar of parts of a total (`progress_stack/1`). Styled only with Tailwind utilities (the colour enters as `--c`/`--c-on`, see `LedgerUI.Color`).

- Source: `lib/ledger_ui/components/progress.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Progress`).
- Hooks: none, nothing to import in JS.

## Use

Progress bar (`progress/1`) and the stacked bar of parts of a total (`progress_stack/1`). Styled
only with Tailwind utilities (the colour enters as `--c`/`--c-on`, see `LedgerUI.Color`).

    <.progress value={64} color="primary" />
    <.progress value={92} size="xl" label="92%" />
    <.progress indeterminate color="info" />
    <.progress_stack label="Sales by channel">
      <:segment value={46} label="Counter" />
      <:segment value={33} label="Online" />
    </.progress_stack>
    <.progress_ring value={64} />

`variant` and `size` default to the solid, 8px bar. `label` is the accessible name
(`role="progressbar"`, with `aria-valuenow`); with `size="xl"` it is drawn inside the bar
instead. `active` runs stripes over the bar, `indeterminate` slides it, with `shine` it is a
light that passes; `loop` fills the bar and empties it again (`mo-fillw`, CSS only).

## `<.progress>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `value` | `:any` | `0` | A number between 0 and `max`. |
| `max` | `:any` | `100` |  |
| `color` | `:string` | `"neutral"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `white` |
| `variant` | `:string` | `nil` | `nil`, `solid`, `soft`, `gradient` |
| `size` | `:string` | `nil` | `nil`, `sm`, `md`, `lg`, `xl` |
| `height` | `:string` | `nil` | `nil`, ``, `1`, `1.5`, `2`, `3`, `4` |
| `active` | `:boolean` | `false` |  |
| `indeterminate` | `:boolean` | `false` |  |
| `shine` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | The canvas loop (`mo-fillw`): the bar fills up to `value`, then empties, forever (demos). |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `bar_class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.progress_stack>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `max` | `:any` | `100` |  |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:segment>` (required) - attrs: `value` (required), `color`, `label`

## `<.progress_bar>`

Same as `progress/1` (same attributes and slots), under the name the design vitrine uses.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `value` | `:any` | `0` | A number between 0 and `max`. |
| `max` | `:any` | `100` |  |
| `color` | `:string` | `"neutral"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `white` |
| `variant` | `:string` | `nil` | `nil`, `solid`, `soft`, `gradient` |
| `size` | `:string` | `nil` | `nil`, `sm`, `md`, `lg`, `xl` |
| `height` | `:string` | `nil` | `nil`, ``, `1`, `1.5`, `2`, `3`, `4` |
| `active` | `:boolean` | `false` |  |
| `indeterminate` | `:boolean` | `false` |  |
| `shine` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `bar_class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.progress_ring>`

Circular progress: a conic arc around a hole with the value in the centre.

    <.progress_ring value={64} />
    <.progress_ring value={3} max={4} label="3/4" color="success" size="lg" />

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `value` | `:any` | `0` | A number between 0 and `max`. |
| `max` | `:any` | `100` |  |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` - Ring diameter: 40, 56 or 72px. |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `white` - Colour of the arc; `nil` is the accent. |
| `label` | `:string` | `nil` | Text in the centre. Defaults to the percentage; `""` leaves the centre empty. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/progress.ex`
- Tests:
  - `test/ledger_ui/components/progress_test.exs`
  - `test/ledger_ui/escape_scan_test.exs`
  - `test/ledger_ui/vitrine_api_test.exs`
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
