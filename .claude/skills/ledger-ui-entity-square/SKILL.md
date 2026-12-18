---
name: ledger-ui-entity-square
description: >-
  Working on the Ledger UI component entity_square (entity_square) in the ledger_ui repo: Entity square: the 20px square that stands for a company, an account or a space.
disable-model-invocation: true
---

# LedgerUI.Components.EntitySquare

Components: `<.entity_square>`. Source: `lib/ledger_ui/components/entity_square.ex`.

## How it works

Entity square: the 20px square that stands for a company, an account or a space.

- Source: `lib/ledger_ui/components/entity_square.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.EntitySquare`).
- Hooks: none, nothing to import in JS.

## Use

Entity square: the 20px square that stands for a company, an account or a space.

    <.entity_square>N</.entity_square>
    <.entity_square tone="blue" icon="building" />
    <.entity_square tone="orange">SG</.entity_square>

A 20x20 box with a 5px corner. Neutral, it is ink at 5.5% with the text (the initials, 10px / 600) in ink
at 70%: it is what the company column of a list uses. With a `tone` (`blue`, `green`, `yellow`, `orange`,
`violet`, `cyan`, `red`, `gray`) it is the solid tone with white text and a white 11px `icon`: it is the
account square of the `sidebar` (`format="card"`). Decoration: it has no role; put the name next to it.

## `<.entity_square>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `tone` | `:string` | `nil` | `nil`, `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - `nil`: the neutral square. |
| `icon` | `:string` | `nil` | A kit icon, drawn at 11px; the inner block is the text. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - The initials (one or two letters).

## Implement / change

- Source: `lib/ledger_ui/components/entity_square.ex`
- Tests:
  - `test/ledger_ui/components/entity_square_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
