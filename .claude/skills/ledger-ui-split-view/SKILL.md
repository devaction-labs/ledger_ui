---
name: ledger-ui-split-view
description: >-
  Working on the Ledger UI component split_view (split_view) in the ledger_ui repo: Split view: a list on the left, a divider and the open document on the right (the Notas screen).
disable-model-invocation: true
---

# LedgerUI.Components.SplitView

Components: `<.split_view>`. Source: `lib/ledger_ui/components/split_view.ex`.

## How it works

Split view: a list on the left, a divider and the open document on the right (the Notas screen).

- Source: `lib/ledger_ui/components/split_view.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.SplitView`).
- Hooks: none, nothing to import in JS.

## Use

Split view: a list on the left, a divider and the open document on the right (the Notas screen).

    <.split_view list_label="Notas">
      <:list>
        <.note_card title="Reunião do time de produto" date="8 set" selected>...</.note_card>
      </:list>
      <:bar>Fixada</:bar>
      <.note_document title="Reunião do time de produto">...</.note_document>
    </.split_view>

A three-column grid: the `:list` pane (420px, `list_width` `320`, `360`, `420` or `480`; padding 24px
on the left and vertical, rows 14px apart), a 1px `bg-line` divider and the detail pane (padding
24px). The detail is the inner block, with the context bar above it when `:bar` is given: 48px,
13px `text-muted`, `border-line` underneath, run to the edges of the pane. The panes are
`min-w-0` so a long title truncates instead of widening the grid. The grid fills the height of its
container (`min-h-0`): give the container a height and put `overflow-y-auto` on the pane classes
(`list_class`, `detail_class`) to scroll each one apart.

The list is a `<section>` named by `list_label`; the detail is an `<article>`. Below 768px only the
detail shows when `detail_only` is set (the app sets it when a note is open), and only the list
otherwise; the app decides which one is open with `patch`.

## `<.split_view>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `list_width` | `:string` | `"420"` | `320`, `360`, `420`, `480` |
| `list_label` | `:string` | `nil` | Accessible name of the list pane. |
| `detail_only` | `:boolean` | `false` | Below 768px: show only the detail pane. |
| `list_class` | `:any` | `nil` |  |
| `detail_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:bar>` - The context bar above the detail.
- `<:inner_block>` (required) - The detail.
- `<:list>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/split_view.ex`
- Tests:
  - `test/ledger_ui/components/split_view_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
