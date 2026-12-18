---
name: ledger-ui-filter-chips
description: >-
  Working on the Ledger UI component filter_chips (filter_chips) in the ledger_ui repo: Filter chips: the row of small toggles that narrows a list or a table (a label, an owner, a status).
disable-model-invocation: true
---

# LedgerUI.Components.FilterChips

Components: `<.filter_chips>`. Source: `lib/ledger_ui/components/filter_chips.ex`.

## How it works

Filter chips: the row of small toggles that narrows a list or a table (a label, an owner, a status).

- Source: `lib/ledger_ui/components/filter_chips.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.FilterChips`).
- Hooks: none, nothing to import in JS.

## Use

Filter chips: the row of small toggles that narrows a list or a table (a label, an owner, a status).

    <.filter_chips id="task-filters">
      <:chip icon="filter" label="Filtros" active />
      <:chip icon="tag" active on_click="toggle_filter" value="label">Rótulo</:chip>
      <:chip icon="users" on_click="toggle_filter" value="owner">Responsável</:chip>
      <:chip icon="plus" label="Adicionar filtro" on_click="add_filter" />
    </.filter_chips>

A `role="group"` row with 6px between the chips. A chip is a 26px button with a 8px corner, 9px of
padding, a `border-line-strong` border, `bg-panel`, 12.5px `ink-2` text and a 13px `muted` icon; the
`active` one is `bg-tray` with no border and `ink` text, and sets `aria-pressed`. A chip with no text
(icon only) needs its `label`, which becomes the `aria-label`. `on_click` is an event name or a `JS`
command and `value` goes to `phx-value-value`. Without `on_click` the chip is a plain `<span>` (the
state is shown, not toggled).

It is not `filter_chip/1` (singular): that one is a 32px field with its label inside and a control (input, select,
date, `filter_menu`) in it, one chip per filter.

It is the filter bar of `task_table`/`data_table` blocks, not the `filter_menu/1` (the menu that
builds the filter) and not a `tag` (a value, not a control).

## `<.filter_chips>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `label` | `:string` | `nil` | `aria-label` of the group; default from `LedgerUI.I18n`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:chip>` (required) - attrs: `icon`, `active`, `label`, `on_click`, `value`, `target`, `class`

## Implement / change

- Source: `lib/ledger_ui/components/filter_chips.ex`
- Tests:
  - `test/ledger_ui/components/filter_chip_test.exs`
  - `test/ledger_ui/components/filter_chips_test.exs`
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
