---
name: ledger-ui-context-menu
description: >-
  Working on the Ledger UI component context_menu (context_menu) in the ledger_ui repo: A menu that opens under the pointer on a right click.
disable-model-invocation: true
---

# LedgerUI.Components.ContextMenu

Components: `<.context_menu>`. Source: `lib/ledger_ui/components/context_menu.ex`.

## How it works

A menu that opens under the pointer on a right click.

- Source: `lib/ledger_ui/components/context_menu.ex`
- Hooks: `LedgerUI.ContextMenu`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ContextMenu`).
- Hook `LedgerUI.ContextMenu` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A menu that opens under the pointer on a right click.

    <.context_menu id="file-menu">
      <.card variant="panel">Right click here</.card>
      <:item phx-click="rename" icon="edit" kbd="F2">Rename</:item>
      <:item phx-click="copy">Copy</:item>
      <:item phx-click="delete" tone="danger" divider icon="trash">Delete</:item>
    </.context_menu>

The hook `LedgerUI.ContextMenu` (`priv/static/ledger_ui/hooks/context_menu.js`) opens the menu
at the pointer (kept inside the window, in the top layer), moves the focus to the first item
and closes it on a click outside, `Escape`, a scroll and when an item is chosen. The arrows,
`Home`, `End` and letters move between the items.

Styled only with Tailwind utilities (the popup parts are those of
`LedgerUI.Components.Dropdown`); every element carries `data-part` (`context-menu`, `pop`,
`pop-item`, `pop-separator`, `pop-end`, `pop-kbd`).

Besides the README attrs the `:item` slot takes `icon` (a name) and `kbd` (a shortcut shown
as text).

## `<.context_menu>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `label` | `:string` | `nil` | Accessible name of the menu. |
| `class` | `:any` | `nil` |  |
| `placement` | `:string` | `"bottom-start"` | `bottom-start`, `bottom-end`, `top-start`, `top-end` - Where the menu sits against the pointer (`bottom-start`: below, from the pointer to the right). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - The area that answers to the right click.
- `<:item>` - attrs: `tone`, `divider`, `disabled`, `icon`, `kbd`, `phx-click`, `phx-value-id`, `phx-target`
- `<:trigger>` - The area that answers to the right click, in place of the inner block (the vitrine's form).

## Implement / change

- Source: `lib/ledger_ui/components/context_menu.ex`
- Tests:
  - `test/ledger_ui/components/context_menu_test.exs`
  - `test/ledger_ui/skill_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/context_menu.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
