---
name: ledger-ui-resource-panel
description: >-
  Working on the Ledger UI component resource_panel (resource_panel, upgrade_card) in the ledger_ui repo: Resource panel: the card of navigation that sits beside an icon rail (or alone as a sidebar), made of items, children, section labels and a tree of spaces.
disable-model-invocation: true
---

# LedgerUI.Components.ResourcePanel

Components: `<.resource_panel>`, `<.upgrade_card>`. Source: `lib/ledger_ui/components/resource_panel.ex`.

## How it works

Resource panel: the card of navigation that sits beside an icon rail (or alone as a sidebar), made of items, children, section labels and a tree of spaces.

- Source: `lib/ledger_ui/components/resource_panel.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ResourcePanel`).
- Hooks: none, nothing to import in JS.

## Use

Resource panel: the card of navigation that sits beside an icon rail (or alone as a sidebar), made of items, children, section labels and a tree of spaces.

    <.resource_panel title="Recursos" aria-label="Recursos">
      <:item label="Tudo" icon="grid" active />
      <:item label="Contatos" icon="users" navigate={~p"/contatos"} />
      <:item kind="section" label="Coleções" on_search="search" on_add="new_collection" />
      <:item label="Objetivos Q3" icon="target" />
      <:footer><.upgrade_card title="Experimente a IA" action="Upgrade">Upgrade para uploads.</.upgrade_card></:footer>
    </.resource_panel>

A `<nav>` card (`bg-panel`, 14px corner, `border-line-strong`, 8px of padding, 2px between rows, 250px wide;
`width` changes it). The head is the `:header` slot (a `workspace_switcher/1`) or `title` with the `:actions` slot.
The rows are one ordered slot, `:item`, with a `kind`:

  * `item` (default): 30px, radius 8, 13.5px weight 500 in `ink` at 75%; a 16px `icon`, or a colored 20px square
    (`tone`, a tone name, with the `icon` inside it in white: the root of a tree of spaces); `count` or `kbd` at the end
    (11.5px, `muted` at 70%); `active` is `ink` at 5% with `aria-current`.
  * `sub`: a child, 28px, `pl-[34px]`, weight 400, `ink` at 60%.
  * `section`: 11px, weight 500, uppercase with `.06em`, `muted` at 80%, a chevron at the start and, at the end, a search
    and a `+` button when `on_search` / `on_add` are given (an event name or a `JS` command).

A row with `href`, `navigate` or `patch` is a link, one with `on_click` a button. The `:footer` slot is pinned to the
bottom (`upgrade_card/1`, a dashed card) and so is an `:item` with `footer` ("Importar arquivos"); `:top` is the line
under the head, for a search field. No emoji in the collections: an icon per type.
The icon rail that goes beside it is `resource_rail/1`.

## `<.resource_panel>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` |  |
| `width` | `:integer` | `nil` | Width in px (default 250). |
| `label` | `:string` | `nil` | `aria-label` of the `<nav>`. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - At the end of the title.
- `<:footer>` - Pinned to the bottom.
- `<:header>` - Replaces the title (a `workspace_switcher/1`).
- `<:item>` (required) - attrs: `kind`, `footer`, `label` (required), `icon`, `tone`, `active`, `count`, `kbd`, `href`, `navigate`, `patch`, `on_click`, `on_search`, `on_add`
- `<:top>` - Under the head: a search field.

## `<.upgrade_card>`

The dashed card at the foot of a sidebar: a title with an icon, a line of text and a small blue button.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` (required) | `:string` |  |  |
| `action` | `:string` | `nil` | The label of the button (`on_action` or `href`). |
| `on_action` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/resource_panel.ex`
- Tests:
  - `test/ledger_ui/components/resource_panel_test.exs`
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
