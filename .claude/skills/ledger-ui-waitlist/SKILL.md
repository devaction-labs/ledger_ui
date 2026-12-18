---
name: ledger-ui-waitlist
description: >-
  Working on the Ledger UI component waitlist (waitlist) in the ledger_ui repo: Waitlist: the side panel of the booking calendar, with counted tabs and one card per person.
disable-model-invocation: true
---

# LedgerUI.Components.Waitlist

Components: `<.waitlist>`. Source: `lib/ledger_ui/components/waitlist.ex`.

## How it works

Waitlist: the side panel of the booking calendar, with counted tabs and one card per person.

- Source: `lib/ledger_ui/components/waitlist.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Waitlist`).
- Hooks: none, nothing to import in JS.

## Use

Waitlist: the side panel of the booking calendar, with counted tabs and one card per person.

    <.waitlist
      id="wl"
      tabs={[
        %{id: "waiting", label: "Esperando", count: 4},
        %{id: "expired", label: "Expirados", count: 2},
        %{id: "booked", label: "Reservados"}
      ]}
      active="waiting"
      on_tab="wl_tab"
      on_book="wl_book"
      items={[
        %{
          id: 1,
          name: "Zara Malik",
          contact: "(75) 98822-3123 · zara@fikri.studio",
          window: "19 sáb · 12:45 → 13:45",
          detail: "Zumba · 1 h"
        }
      ]}
    >
      <:action><.button size="sm">Adicionar</.button></:action>
      <:toolbar><.input name="q" placeholder="Buscar" size="sm" /></:toolbar>
    </.waitlist>

The header is the title ("Waitlist" / "Lista de espera", 18px 600; `title` replaces it) and the
`:action` slot; `:toolbar` is a free row under it (search, sort). The tabs are an underline
`tablist` of 36px; the active one carries its `:count` in a black box, the others in a small sunken
one; `on_tab` gets `phx-value-tab`. `items` is the list of the active tab: a card (12px corner,
`line-strong` border, 12px padding) with the name and an avatar, the `:contact` line in muted, the
`:window` and the `:detail` lines with an icon, and the "Book" button (`on_book` gets
`phx-value-id`; `book_label` replaces the text). The `:item_actions` slot adds buttons after it and
receives the item. Without items the `empty` text is shown.

## `<.waitlist>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `title` | `:string` | `nil` | The heading; default from `LedgerUI.I18n`. |
| `tabs` | `:list` | `[]` | Maps with `:id`, `:label` and optionally `:count`. |
| `active` | `:string` | `nil` | The `:id` of the active tab. |
| `items` | `:list` | `[]` | Maps with `:name` and optionally `:id`, `:contact`, `:window`, `:detail`, `:tone`, `:initials`. |
| `on_tab` | `:any` | `nil` | An event name or `JS` command for a tab. |
| `on_book` | `:any` | `nil` | An event name or `JS` command for "Book". |
| `target` | `:any` | `nil` | `phx-target` of the events. |
| `book_label` | `:string` | `nil` |  |
| `empty` | `:string` | `nil` |  |
| `label` | `:string` | `nil` | Accessible name of the tabs. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - Next to the title (an "Add" button).
- `<:item_actions>` - Buttons after "Book"; receives the item.
- `<:toolbar>` - A row under the title (search, sort).

## Implement / change

- Source: `lib/ledger_ui/components/waitlist.ex`
- Tests:
  - `test/ledger_ui/components/waitlist_test.exs`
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
