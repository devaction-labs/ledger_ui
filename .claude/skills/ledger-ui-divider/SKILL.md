---
name: ledger-ui-divider
description: >-
  Working on the Ledger UI component divider (divider) in the ledger_ui repo: A 1px separator in the `line` colour, horizontal or vertical, with optional centred or left-aligned text.
disable-model-invocation: true
---

# LedgerUI.Components.Divider

Components: `<.divider>`. Source: `lib/ledger_ui/components/divider.ex`.

## How it works

A 1px separator in the `line` colour, horizontal or vertical, with optional centred or left-aligned text.

- Source: `lib/ledger_ui/components/divider.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Divider`).
- Hooks: none, nothing to import in JS.

## Use

A 1px separator in the `line` colour, horizontal or vertical, with optional centred or
left-aligned text.

    <.divider />
    <.divider>ou continue com</.divider>
    <.divider align="left">Entrega</.divider>
    <div class="flex items-center gap-2.5"><span>Day</span><.divider orientation="vertical" /><span>Month</span></div>

A horizontal divider without text is an `<hr>` 1px high in the `line` colour. With text it is a
row of two lines around the text (`align="center"`) or the text followed by one line
(`align="left"`), the text being a small uppercase label. A vertical divider is a 1px column,
18px high unless you pass `style="height:40px"` or an `h-*` class. Styled only with Tailwind
utilities.

## `<.divider>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `orientation` | `:string` | `"horizontal"` | `horizontal`, `vertical` |
| `align` | `:string` | `"center"` | `center`, `left` - Where a horizontal divider's text sits. |
| `label` | `:string` | `nil` | The text, as an attribute instead of the inner block. |
| `class` | `:any` | `nil` |  |
| `style` | `:string` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/divider.ex`
- Tests:
  - `test/ledger_ui/components/divider_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
