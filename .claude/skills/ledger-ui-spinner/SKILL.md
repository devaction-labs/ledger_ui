---
name: ledger-ui-spinner
description: >-
  Working on the Ledger UI component spinner (spinner) in the ledger_ui repo: Short loading indicator: five designs, five sizes and the system colours.
disable-model-invocation: true
---

# LedgerUI.Components.Spinner

Components: `<.spinner>`. Source: `lib/ledger_ui/components/spinner.ex`.

## How it works

Short loading indicator: five designs, five sizes and the system colours. Styled only with Tailwind utilities (the colour enters as `--c`, see `LedgerUI.Color`).

- Source: `lib/ledger_ui/components/spinner.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Spinner`).
- Hooks: none, nothing to import in JS.

## Use

Short loading indicator: five designs, five sizes and the system colours. Styled only with
Tailwind utilities (the colour enters as `--c`, see `LedgerUI.Color`).

    <.spinner color="primary" variant="soft" size="md" label="Saving" />

With a `label` (default `"Loading"`) it is `role="status"` and `aria-label`led; pass
`label={nil}` for a purely decorative one. `white` and `current` (the surrounding text colour)
are for spinners inside filled buttons.

## `<.spinner>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `color` | `:string` | `"neutral"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `white`, `current` |
| `variant` | `:string` | `"canvas"` | `canvas`, `border`, `soft`, `grow`, `svg` |
| `size` | `:string` | `"sm"` | `xs`, `sm`, `md`, `lg`, `xl` |
| `elastic` | `:boolean` | `false` | An elastic easing instead of the default one. |
| `label` | `:any` | `:default` | Accessible name; `nil` for a decorative spinner. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/spinner.ex`
- Tests:
  - `test/ledger_ui/components/spinner_test.exs`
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
