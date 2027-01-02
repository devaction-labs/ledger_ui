---
name: ledger-ui-empty-state
description: >-
  Working on the Ledger UI component empty_state (empty_state, empty_state_card, inline_empty) in the ledger_ui repo: Empty state: what the area is, why it is empty and the one next step.
disable-model-invocation: true
---

# LedgerUI.Components.EmptyState

Components: `<.empty_state>`, `<.empty_state_card>`, `<.inline_empty>`. Source: `lib/ledger_ui/components/empty_state.ex`.

## How it works

Empty state: what the area is, why it is empty and the one next step. Styled only with Tailwind utilities.

- Source: `lib/ledger_ui/components/empty_state.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.EmptyState`).
- Hooks: none, nothing to import in JS.

## Use

Empty state: what the area is, why it is empty and the one next step. Styled only with Tailwind
utilities.

    <.empty_state icon="inbox" title="No orders yet">
      Orders from the counter and the site show up here.
      <:action><.button size="sm">New order</.button></:action>
    </.empty_state>

    <.empty_state variant="inline" icon="inbox" title="No comments yet.">
      <a href="#">Write the first</a>
    </.empty_state>

Variants:

  * `canvas` (default) - the Panelo block: a dashed frame (14px corners), a 40px icon tile on `bg-tray`, a 14px title, a 13px muted reason and the action (an `outline` `sm` button);
  * `card` - centered block for a whole area, icon with pulsing rings (`tone` default,
    `gradient` or `positive`) and an optional `kicker`;
  * `inline` - compact dashed notice for lists and results (`color` neutral/success/error);
  * `table` - centered notice for the body of an empty table (a disc tinted by `color`);
  * `plain` - the faint one-line notice inside a card;
  * `tile` - the quiet block of the app boards: a 56px panel tile (18px corners, `shadow-xs`) with a 24px icon,
    a 19px display title (`<h3>`), a reason up to 44ch and the actions in a row, with no dashed rings
    and no pulse.

`color` also tints the `plain` line (a green "all caught up"). `loop` plays the canvas loop (`mo-stg`,
CSS only): the notice fades in, stays and leaves, forever. `inline_empty/1` (the one-line notice of
a panel or a table cell) takes `loop` too.

`text_width` (`sm`, `md`, `lg`, `full`) sets how wide the reason may get, for a notice in a wide area.

`level` (2, 3 or 4) marks the title of a `card` as a heading (`aria-level`); without it the
title is a plain bold line.

## `<.empty_state>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"canvas"` | `canvas`, `card`, `inline`, `table`, `plain`, `tile` |
| `title` (required) | `:string` |  |  |
| `kicker` | `:string` | `nil` |  |
| `icon` | `:string` | `nil` |  |
| `tone` | `:string` | `"default"` | `default`, `gradient`, `positive` |
| `color` | `:string` | `"neutral"` | `neutral`, `success`, `error` |
| `level` | `:integer` | `nil` | `nil`, `2`, `3`, `4` |
| `loop` | `:boolean` | `false` | The canvas loop (`mo-stg`): it fades in, stays, leaves, forever. |
| `text_width` | `:string` | `nil` | `nil`, `sm`, `md`, `lg`, `full` - The widest the reason gets: `sm` 320px, `md` 480px, `lg` 640px, `full` the whole area. Default: 320px in `canvas`, 44ch in `tile`, no limit in `card` and `table`. Not for `inline` and `plain`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - The next step.
- `<:actions>` - Alias of `:action` (used when `:action` is empty).
- `<:illustration>` - Replaces the icon.
- `<:inner_block>` - The reason it is empty.

## `<.empty_state_card>`

Same as `empty_state/1` (same attributes and slots), under the name the design vitrine uses.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"canvas"` | `canvas`, `card`, `inline`, `table`, `plain`, `tile` |
| `title` (required) | `:string` |  |  |
| `kicker` | `:string` | `nil` |  |
| `icon` | `:string` | `nil` |  |
| `tone` | `:string` | `"default"` | `default`, `gradient`, `positive` |
| `color` | `:string` | `"neutral"` | `neutral`, `success`, `error` |
| `level` | `:integer` | `nil` | `nil`, `2`, `3`, `4` |
| `loop` | `:boolean` | `false` | The canvas loop (`mo-stg`): it fades in, stays, leaves, forever. |
| `text_width` | `:string` | `nil` | `nil`, `sm`, `md`, `lg`, `full` - The widest the reason gets: `sm` 320px, `md` 480px, `lg` 640px, `full` the whole area. Default: 320px in `canvas`, 44ch in `tile`, no limit in `card` and `table`. Not for `inline` and `plain`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - The next step.
- `<:actions>` - Alias of `:action` (used when `:action` is empty).
- `<:illustration>` - Replaces the icon.
- `<:inner_block>` - The reason it is empty.

## `<.inline_empty>`

The one-line empty state inside a panel or a table cell: an icon and a sentence, in a dashed box
with no background (13/18px text, 8px gap).

    <.inline_empty icon="inbox" text="No comments yet" />

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `text` (required) | `:string` |  |  |
| `icon` | `:string` | `nil` |  |
| `color` | `:string` | `"neutral"` | `neutral`, `success`, `error` |
| `loop` | `:boolean` | `false` | The canvas loop (`mo-stg`): it fades in, stays, leaves, forever. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - The next step.

## Implement / change

- Source: `lib/ledger_ui/components/empty_state.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_026_test.exs`
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/empty_state_test.exs`
  - `test/ledger_ui/vitrine_api_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
