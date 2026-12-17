---
name: ledger-ui-mini-card
description: >-
  Working on the Ledger UI component mini_card (mini_card) in the ledger_ui repo: The canvas's mini card: a small card for a shortcut (an icon box over a bold label) or for a short figure (a faint label over a mono value).
disable-model-invocation: true
---

# LedgerUI.Components.MiniCard

Components: `<.mini_card>`. Source: `lib/ledger_ui/components/mini_card.ex`.

## How it works

The canvas's mini card: a small card for a shortcut (an icon box over a bold label) or for a short figure (a faint label over a mono value).

- Source: `lib/ledger_ui/components/mini_card.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.MiniCard`).
- Hooks: none, nothing to import in JS.

## Use

The canvas's mini card: a small card for a shortcut (an icon box over a bold label) or for a
short figure (a faint label over a mono value).

    <.mini_card icon="huge-invoice-01" tone="accent" label="Novo pedido" navigate={~p"/pedidos/novo"} />
    <.mini_card label="A receber" value="R$ 41,2 mil" />

With `href`, `navigate` or `patch` the card is a link and ends in an arrow. The inner block
goes under the label. `surface="card"` draws it as a card (rounded 16px, a hairline and a soft
shadow) with a rounded icon avatar (a row of shortcuts) instead of the default panel. Styled only
with Tailwind utilities.

## `<.mini_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `value` | `:string` | `nil` | A short figure: the label becomes a caption over it. |
| `icon` | `:string` | `nil` |  |
| `tone` | `:string` | `"neutral"` | `accent`, `error`, `info`, `neutral`, `success`, `warning` |
| `surface` | `:string` | `"panel"` | `panel`, `card` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`.

Slots:

- `<:inner_block>` - Extra content under the label.

## Implement / change

- Source: `lib/ledger_ui/components/mini_card.ex`
- Tests:
  - `test/ledger_ui/components/card_midone_test.exs`
  - `test/ledger_ui/components/mini_card_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
