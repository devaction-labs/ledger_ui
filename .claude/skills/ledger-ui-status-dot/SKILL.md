---
name: ledger-ui-status-dot
description: >-
  Working on the Ledger UI component status_dot (status_dot) in the ledger_ui repo: Status dot: the 16px circle that tells where a task is.
disable-model-invocation: true
---

# LedgerUI.Components.StatusDot

Components: `<.status_dot>`. Source: `lib/ledger_ui/components/status_dot.ex`.

## How it works

Status dot: the 16px circle that tells where a task is.

- Source: `lib/ledger_ui/components/status_dot.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.StatusDot`).
- Hooks: none, nothing to import in JS.

## Use

Status dot: the 16px circle that tells where a task is.

    <.status_dot status="todo" />
    <.status_dot status="progress" />
    <.status_dot status="review" />
    <.status_dot status="done" />

`todo` is an empty ring (1.5px, drawn as an inset shadow: a border of 1.5px is rounded to 1px by the browser), `progress` a yellow disc with a dash, `review` a blue ring with a core and
`done` a green disc with a check (the tones `yellow` and `green`, the accent for review). It is an
image with an accessible name (`aria-label`: "To do", "In progress", "In review", "Done", from
`LedgerUI.I18n`; `label` replaces it). In a `list_row/1` it goes in the `:status` slot; to make it
a button (toggle done) wrap it in one.

## `<.status_dot>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `status` | `:string` | `"todo"` | `todo`, `progress`, `review`, `done` |
| `label` | `:string` | `nil` | Accessible name; default from `LedgerUI.I18n`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/status_dot.ex`
- Tests:
  - `test/ledger_ui/components/status_dot_test.exs`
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
