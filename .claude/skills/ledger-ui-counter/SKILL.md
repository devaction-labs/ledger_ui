---
name: ledger-ui-counter
description: >-
  Working on the Ledger UI component counter (counter) in the ledger_ui repo: Counter: the small box that shows how many items a title, a group or a menu entry holds.
disable-model-invocation: true
---

# LedgerUI.Components.Counter

Components: `<.counter>`. Source: `lib/ledger_ui/components/counter.ex`.

## How it works

Counter: the small box that shows how many items a title, a group or a menu entry holds.

- Source: `lib/ledger_ui/components/counter.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Counter`).
- Hooks: none, nothing to import in JS.

## Use

Counter: the small box that shows how many items a title, a group or a menu entry holds.

    <.counter>{length(@tasks)}</.counter>
    <.counter value={248} />

A 24px box (it grows with the number), 8px corner, ink at 6% (`bg-ink/6`), 12.5px `text-muted`, tabular
figures. It is the counter of `section_header/1`, `group_chip/1` and the sidebar of the Panelo
direction. The text is the `value` attr or the inner block (the block wins). It is a plain
`<span>`: an app that needs to announce a change wraps it in its own `aria-live` region.

## `<.counter>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `value` | `:any` | `nil` | What is shown when there is no inner block. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/counter.ex`
- Tests:
  - `test/ledger_ui/components/counter_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
