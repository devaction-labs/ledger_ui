---
name: ledger-ui-note-card
description: >-
  Working on the Ledger UI component note_card (note_card) in the ledger_ui repo: Note card: one entry of the list of notes (title, date, excerpt, tags and numbers).
disable-model-invocation: true
---

# LedgerUI.Components.NoteCard

Components: `<.note_card>`. Source: `lib/ledger_ui/components/note_card.ex`.

## How it works

Note card: one entry of the list of notes (title, date, excerpt, tags and numbers).

- Source: `lib/ledger_ui/components/note_card.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.NoteCard`).
- Hooks: none, nothing to import in JS.

## Use

Note card: one entry of the list of notes (title, date, excerpt, tags and numbers).

    <.note_card title="Reunião do time de produto" date="8 set" selected done={2} total={4} comments={1}
      excerpt="Esta pauta mensal de progresso segue estes itens:" navigate={~p"/notes/12"}>
      <:tags>
        <.tag canvas size="sm">Semanal</.tag>
        <.tag canvas size="sm">Produto</.tag>
      </:tags>
      <:owner><.avatar name="Fernando Pinto" size="22" /></:owner>
    </.note_card>

A card of 10px corner and `px-3 py-2.5`, 6px between its lines, with no border: `selected` paints it
`bg-selected` (and sets `aria-current`). The title line has the `icon` (`file` by default, `pin` for
a pinned note), the title (14/500) and the `date` (12.5px, muted); then the `excerpt` (13px muted) and
a footer with the `:tags`, and on the right the checklist count (`done`/`total` with a check icon),
`comments` and the `:owner`. With `href`, `navigate` or `patch` the card is a link, otherwise a `<div>`.
It is made for `split_view/1`.

## `<.note_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` (required) | `:string` |  |  |
| `date` | `:string` | `nil` |  |
| `excerpt` | `:string` | `nil` |  |
| `icon` | `:string` | `"file"` |  |
| `selected` | `:boolean` | `false` |  |
| `done` | `:integer` | `nil` | Checklist items done; needs `total`. |
| `total` | `:integer` | `nil` | Checklist items. |
| `comments` | `:integer` | `nil` |  |
| `href` | `:string` | `nil` |  |
| `navigate` | `:string` | `nil` |  |
| `patch` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:owner>`
- `<:tags>`

## Implement / change

- Source: `lib/ledger_ui/components/note_card.ex`
- Tests:
  - `test/ledger_ui/components/note_card_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
