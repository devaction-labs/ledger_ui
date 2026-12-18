---
name: ledger-ui-panel-card
description: >-
  Working on the Ledger UI component panel_card (panel_column, panel_card, panel_field) in the ledger_ui repo: Panel card: the card of a column of the record page of a contact ("Informações de contato", "Sobre", "Empresa"), a title and the pairs of label and value, that the person can put in another order.
disable-model-invocation: true
---

# LedgerUI.Components.PanelCard

Components: `<.panel_column>`, `<.panel_card>`, `<.panel_field>`. Source: `lib/ledger_ui/components/panel_card.ex`.

## How it works

Panel card: the card of a column of the record page of a contact ("Informações de contato", "Sobre", "Empresa"), a title and the pairs of label and value, that the person can put in another order.

- Source: `lib/ledger_ui/components/panel_card.ex`
- Hooks: `LedgerUI.Sortable`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.PanelCard`).
- Hook `LedgerUI.Sortable` is heavy, not in `"ledger_ui/core"`: `import Sortable from "ledger_ui/hooks/sortable"` and register `"LedgerUI.Sortable": Sortable` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

Panel card: the card of a column of the record page of a contact ("Informações de contato", "Sobre",
"Empresa"), a title and the pairs of label and value, that the person can put in another order.

    <.panel_column id="left" group="contact" event="reorder_cards">
      <.panel_card id="contact-info" title="Informações de contato" handle>
        <.panel_field label="E-mail">michael@ekstrom.dev</.panel_field>
        <.panel_field label="Telefone">
          <span>+1 (555) 234-5678 <.tag as="span" tone="blue" variant="soft">Trabalho</.tag></span>
        </.panel_field>
      </.panel_card>
      <.panel_card id="about" title="Sobre" handle>...</.panel_card>
    </.panel_column>

`panel_card/1` is a 14px corner card with a `line-strong` border, 16px of padding and 12px between
its parts. The title is 15/600; `handle` draws the grip (a 14px `grip` in `text-subtle`) before it, the
only place the card is dragged by; `:actions` goes at the end of the header (a count, a link
icon). `panel_field/1` is a label (12.5px, `text-muted`) over its value (13.5px).

Reordering is `panel_column/1`, a list under the hook `LedgerUI.Sortable` (the same as `kanban/1`): the
cards are its items (`data-id` is the card `id`), the grips are the `data-handle`. Dropping a card pushes
`event` with `%{"id" => card_id, "from" => column_id, "to" => column_id, "index" => n}` to `target`, and
the render of the server is the new order. With `local` the column also moves the card by itself
(a demo, or a column the server does not render again). Columns with the same `group` exchange cards.
Escape cancels a drag. It also works with the keyboard: the grip is focusable (`role="button"`), and
with it focused ↑/↓ move the card one place in its column and ←/→ to the neighbour column of the
same `group`, pushing the same event; the column has an `aria-live` region that says the new position
(`moved_label`) and the focus stays on the grip. With `local` the hook also moves the card.

## `<.panel_column>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `group` | `:string` | `nil` | Columns with the same group exchange cards. |
| `event` | `:string` | `nil` | The event pushed when a card is dropped. |
| `target` | `:any` | `nil` |  |
| `disabled` | `:boolean` | `false` | Nothing is dragged. |
| `local` | `:boolean` | `false` | The column moves the dropped card itself, besides pushing `event`. |
| `moved_label` | `:string` | `nil` | What the live region says after a card moves with the keyboard (`%{n}` and `%{total}`). Default from `LedgerUI.I18n`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - `panel_card/1`s with an `id`.

## `<.panel_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` | Needed to reorder (it is the `data-id` of the item). |
| `title` | `:string` | `nil` |  |
| `handle` | `:boolean` | `false` | Draws the grip the card is dragged by. |
| `handle_label` | `:string` | `nil` | Default from `LedgerUI.I18n`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - At the end of the header: a count, an icon.
- `<:inner_block>` (required)

## `<.panel_field>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - The value.

## Implement / change

- Source: `lib/ledger_ui/components/panel_card.ex`
- Tests:
  - `test/ledger_ui/components/panel_card_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/sortable.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
