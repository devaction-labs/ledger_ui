---
name: ledger-ui-theme-cards
description: >-
  Working on the Ledger UI component theme_cards (theme_cards) in the ledger_ui repo: Theme cards: the "Interface theme" of an appearance page, 190px cards with a thumbnail of the app and the name under it.
disable-model-invocation: true
---

# LedgerUI.Components.ThemeCards

Components: `<.theme_cards>`. Source: `lib/ledger_ui/components/theme_cards.ex`.

## How it works

Theme cards: the "Interface theme" of an appearance page, 190px cards with a thumbnail of the app and the name under it.

- Source: `lib/ledger_ui/components/theme_cards.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ThemeCards`).
- Hooks: none, nothing to import in JS.

## Use

Theme cards: the "Interface theme" of an appearance page, 190px cards with a thumbnail of the app and the name under it.

    <.theme_cards name="theme" value="system" label="Tema da interface">
      <:option value="system" label="Preferência do sistema" />
      <:option value="light" label="Claro" theme="light" />
      <:option value="dark" label="Escuro" theme="dark" />
    </.theme_cards>

Radio inputs (`name`, one per `:option`), so the choice needs no JavaScript. The card is 190px, radius 12,
with a `border-line-strong` border and 6px inside; the thumbnail is 104px high (a sidebar block and a content block on
`bg-tray`). The chosen card has an `accent-500` border (1px + 1px ring) and a round blue check at its corner.

`theme` of an option draws the thumbnail in that mode (`light`, `dark`) whatever the page is in; without it the
thumbnail follows the page (use it for "System", or for options that are not themes, like the density of a table).
For the palette (the colors of the brand) see `theme_picker/1`; for the dark mode switch, `theme_switch/1`.

## `<.theme_cards>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  |  |
| `value` | `:string` | `nil` | The chosen option. |
| `label` | `:string` | `nil` | Accessible name of the group. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:option>` (required) - attrs: `value` (required), `label` (required), `theme`, `disabled`

## Implement / change

- Source: `lib/ledger_ui/components/theme_cards.ex`
- Tests:
  - `test/ledger_ui/components/theme_cards_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
