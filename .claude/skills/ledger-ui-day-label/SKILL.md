---
name: ledger-ui-day-label
description: >-
  Working on the Ledger UI component day_label (day_label) in the ledger_ui repo: Day label: the small line that splits a list by day ("Hoje", "Amanhã", "17 set").
disable-model-invocation: true
---

# LedgerUI.Components.DayLabel

Components: `<.day_label>`. Source: `lib/ledger_ui/components/day_label.ex`.

## How it works

Day label: the small line that splits a list by day ("Hoje", "Amanhã", "17 set").

- Source: `lib/ledger_ui/components/day_label.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.DayLabel`).
- Hooks: none, nothing to import in JS.

## Use

Day label: the small line that splits a list by day ("Hoje", "Amanhã", "17 set").

    <.day_label day="tomorrow" />
    <.day_label>17 set</.day_label>

12.5px `text-muted` with 14px above and 4px below. `day` (`today`, `yesterday`, `tomorrow`) writes the
word in the locale (`LedgerUI.I18n`); a date or any other text goes in the inner block, which wins
over `day`. It is a `<p>`: put it above the `data_list/1` of that day (one list per day).

## `<.day_label>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `day` | `:string` | `nil` | `nil`, `today`, `yesterday`, `tomorrow` |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/day_label.ex`
- Tests:
  - `test/ledger_ui/components/day_label_test.exs`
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
