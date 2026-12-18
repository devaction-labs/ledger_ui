---
name: ledger-ui-profile-card
description: >-
  Working on the Ledger UI component profile_card (profile_card) in the ledger_ui repo: Profile card: who or what a record is, in one row: a mark, the name and a line under it (the company of the block "Ficha do contato", an account, a team).
disable-model-invocation: true
---

# LedgerUI.Components.ProfileCard

Components: `<.profile_card>`. Source: `lib/ledger_ui/components/profile_card.ex`.

## How it works

Profile card: who or what a record is, in one row: a mark, the name and a line under it (the company of the block "Ficha do contato", an account, a team).

- Source: `lib/ledger_ui/components/profile_card.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ProfileCard`).
- Hooks: none, nothing to import in JS.

## Use

Profile card: who or what a record is, in one row: a mark, the name and a line under it (the
company of the block "Ficha do contato", an account, a team).

    <.profile_card name="Lumora, Inc" subtitle="Infraestrutura financeira" icon="building" />
    <.profile_card name="Michael Ekström" subtitle="Cofundador" avatar_name="Michael Ekström" />
    <.profile_card name="Equipe de vendas" bordered>
      <:actions><.button variant="outline" size="sm">Abrir</.button></:actions>
    </.profile_card>

The mark is a 36px box with a 10px corner in `accent-500` with a white `icon` (identity is the one
place the accent fills a surface), or the `avatar` of `avatar_name`/`avatar_src` (32px, rounded), or
the `:mark` slot. The name is 13.5px weight 500 in `text-ink` and `subtitle` 12.5px `text-muted`.
`bordered` makes it a card of its own (14px corner, `line-strong` border, 12px of padding) and
`:actions` goes at the end of the row. The inner block, when there is one, is a paragraph under the row.

`align="center"` is the profile sheet of the block "Minha semana": a card (16px of padding, 40px at
the top) with the 32px avatar, the name (17/600) and the subtitle centred, then `:badge` (a tag after
the subtitle), `:actions` as a row of buttons under it and the inner block as a free area (mini cards,
a progress) at the full width; `:corner` is pinned to the top right (an edit button).

    <.profile_card align="center" name="Elias Brandt" subtitle="@elias · Engenheiro de design" avatar_name="Elias Brandt">
      <:corner><.button variant="ghost" size="sm" icon="edit" aria-label="Editar" /></:corner>
      <:badge><.tag as="span" tone="green">Online</.tag></:badge>
      <:actions><.button variant="outline" size="sm">Mensagem</.button></:actions>
      <div class="grid grid-cols-2 gap-2">...</div>
    </.profile_card>

## `<.profile_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  |  |
| `subtitle` | `:string` | `nil` |  |
| `icon` | `:string` | `nil` | The icon of the mark (a company, an account). |
| `avatar_name` | `:string` | `nil` |  |
| `avatar_src` | `:string` | `nil` |  |
| `bordered` | `:boolean` | `false` |  |
| `align` | `:string` | `"start"` | `start`, `center` - `start`: one row. `center`: the profile sheet (centred, always a card; `:actions` under the text, the inner block a free area). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - At the end of the row.
- `<:badge>` - `align="center"`: after the subtitle (a status tag).
- `<:corner>` - `align="center"`: pinned to the top right.
- `<:inner_block>` - A paragraph under the row (`align="center"`: a free area at the full width).
- `<:mark>` - Replaces the mark.

## Implement / change

- Source: `lib/ledger_ui/components/profile_card.ex`
- Tests:
  - `test/ledger_ui/components/profile_card_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
