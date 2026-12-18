---
name: ledger-ui-group-chip
description: >-
  Working on the Ledger UI component group_chip (group_chip) in the ledger_ui repo: Group chip: the label that opens a group of rows of a list (a status, a stage, a week).
disable-model-invocation: true
---

# LedgerUI.Components.GroupChip

Components: `<.group_chip>`. Source: `lib/ledger_ui/components/group_chip.ex`.

## How it works

Group chip: the label that opens a group of rows of a list (a status, a stage, a week).

- Source: `lib/ledger_ui/components/group_chip.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.GroupChip`).
- Hooks: none, nothing to import in JS.

## Use

Group chip: the label that opens a group of rows of a list (a status, a stage, a week).

    <.group_chip tone="blue" icon="check-circle" count={4}>Em revisão</.group_chip>

    <.group_chip tone="yellow" icon="pin" count={2}>
      Fixadas
      <:action><.icon name="plus" size="sm" /></:action>
    </.group_chip>

A 32px chip with a 9px corner: the 15px icon and the label in the tone (`tone-*-solid` at 25% fill, `tone-*-fg`
text, 14/500, 8px at the start and 14px at the end), then a `counter/1` and, when given, the `:action` slot in `text-muted` (a button that
adds an item to the group). `tone` is one of the eight tones; `spaced` (default) adds the 14px above
and 4px below the canvas puts around it in a list. Put the chip before the `data_list/1` of its rows.

## `<.group_chip>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `tone` | `:string` | `"gray"` | `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` |
| `icon` | `:string` | `nil` | A kit icon, drawn at 15px. |
| `count` | `:any` | `nil` | Shown in a `counter/1` after the label. |
| `spaced` | `:boolean` | `true` | The margin the canvas gives the chip in a list. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - After the counter, in `text-muted`.
- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/group_chip.ex`
- Tests:
  - `test/ledger_ui/components/group_chip_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
