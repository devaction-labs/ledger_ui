---
name: ledger-ui-note-document
description: >-
  Working on the Ledger UI component note_document (note_document) in the ledger_ui repo: Note document: the open note of a split view: title, a grid of facts, the text and a checklist.
disable-model-invocation: true
---

# LedgerUI.Components.NoteDocument

Components: `<.note_document>`. Source: `lib/ledger_ui/components/note_document.ex`.

## How it works

Note document: the open note of a split view: title, a grid of facts, the text and a checklist.

- Source: `lib/ledger_ui/components/note_document.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.NoteDocument`).
- Hooks: none, nothing to import in JS.

## Use

Note document: the open note of a split view: title, a grid of facts, the text and a checklist.

    <.note_document
      title="Reunião do time de produto"
      items={[
        %{id: "intro", label: "Introdução", done: true},
        %{id: "riscos", label: "Riscos do trimestre", done: false}
      ]}
      on_toggle="toggle_item"
    >
      <:meta label="Autor"><.avatar name="Fernando Pinto" size="22" />Fernando Pinto</:meta>
      <:meta label="Atualizada">8 set, 16:25</:meta>
      Esta pauta mensal de progresso segue estes itens.
    </.note_document>

A column with 40px above and 64px at the sides, 12px between its parts, text in 15/26. The `title` is an
`<h1>` of 28/34, weight 600. The `:meta` slots make the facts grid (a 120px muted label and the value,
`border-line` above and below, 12px between lines; `label` is required). The inner block is the body.
`items` (`%{id, label, done}`) draws the checklist: a header with the `checklist_label` (default
"Checklist") and the count `done/total`, and one `checkbox/1` per item, struck through and muted when
done. `on_toggle` is the event of a click on an item (`phx-value-id` is the item id; `target` its
`phx-target`); without it the boxes are read-only (`disabled`).

## `<.note_document>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` (required) | `:string` |  |  |
| `items` | `:list` | `[]` | `%{id, label, done}`; empty draws no checklist. |
| `checklist_label` | `:string` | `nil` |  |
| `on_toggle` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`
- `<:meta>` - attrs: `label` (required)

## Implement / change

- Source: `lib/ledger_ui/components/note_document.ex`
- Tests:
  - `test/ledger_ui/components/note_document_test.exs`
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
