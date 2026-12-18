---
name: ledger-ui-resource-rail
description: >-
  Working on the Ledger UI component resource_rail (resource_rail) in the ledger_ui repo: Resource rail: the 44px card of icons of the "rail + panel" sidebar, the `icon_rail` of the Panelo board.
disable-model-invocation: true
---

# LedgerUI.Components.ResourceRail

Components: `<.resource_rail>`. Source: `lib/ledger_ui/components/resource_rail.ex`.

## How it works

Resource rail: the 44px card of icons of the "rail + panel" sidebar, the `icon_rail` of the Panelo board.

- Source: `lib/ledger_ui/components/resource_rail.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ResourceRail`).
- Hooks: none, nothing to import in JS.

## Use

Resource rail: the 44px card of icons of the "rail + panel" sidebar, the `icon_rail` of the Panelo board.

    <div class="flex items-start gap-2">
      <.resource_rail label="Navegação">
        <:logo><.icon name="layers" size="base" /></:logo>
        <:item icon="grid" label="Recursos" active navigate={~p"/recursos"} />
        <:item icon="users" label="Contatos" navigate={~p"/contatos"} />
        <:bottom><.icon_button icon="settings" label="Configurações" /></:bottom>
      </.resource_rail>
      <.resource_panel title="Recursos">...</.resource_panel>
    </div>

A `<nav>` card: 44px wide, `bg-panel`, 14px corner, `border-line-strong`, 6px of padding and 4px between the
buttons. A button is 32x32 (radius 8, 16px icon in `ink-2`; the active one is `ink` at 8% with `aria-current`). The
`:logo` slot is the first button (18px icon); `:bottom` is pinned to the end (a settings button, the avatar). The panel
beside it is `resource_panel/1`; leave it out to get the "hidden panel" state.

It is not `rail/1` (the 48px rail of the shell, with previews and groups, no card): this one is the card of the
sidebar board and does not collapse. The shell alias `icon_rail/1` of `main_sidebar/1` already owns that name, so this
one is `resource_rail/1`.

## `<.resource_rail>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` | `aria-label` of the `<nav>`. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:bottom>` - Pinned to the bottom: settings, the avatar.
- `<:item>` (required) - attrs: `icon` (required), `label` (required), `active`, `href`, `navigate`, `patch`, `on_click`
- `<:logo>` - The first button, the mark of the product.

## Implement / change

- Source: `lib/ledger_ui/components/resource_rail.ex`
- Tests:
  - `test/ledger_ui/components/resource_rail_test.exs`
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
