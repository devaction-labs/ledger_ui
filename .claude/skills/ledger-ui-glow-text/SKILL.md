---
name: ledger-ui-glow-text
description: >-
  Working on the Ledger UI component glow_text (glow_text) in the ledger_ui repo: Text with a living gradient: the colors drift across the letters.
disable-model-invocation: true
---

# LedgerUI.Components.GlowText

Components: `<.glow_text>`. Source: `lib/ledger_ui/components/glow_text.ex`.

## How it works

Text with a living gradient: the colors drift across the letters. Styled only with Tailwind utilities (a gradient clipped to the text, moved by the `mo-glowtx` keyframes).

- Source: `lib/ledger_ui/components/glow_text.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.GlowText`).
- Hooks: none, nothing to import in JS.

## Use

Text with a living gradient: the colors drift across the letters. Styled only with Tailwind
utilities (a gradient clipped to the text, moved by the `mo-glowtx` keyframes).

    <.glow_text as="h1">Signetum</.glow_text>
    <.glow_text tone="warm">New</.glow_text>

`default` runs from the ink through the accent and the assistant violet; `warm` through amber and
rose. Size it with `style` or a `text-*` class on the call.

## `<.glow_text>`

Renders the gradient text. `as` is the HTML tag.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `tone` | `:string` | `"default"` | `default`, `warm` |
| `as` | `:string` | `"span"` | `span`, `h1`, `h2`, `h3`, `p`, `div` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/glow_text.ex`
- Tests:
  - `test/ledger_ui/components/glow_text_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
