---
name: ledger-ui-todo-list
description: >-
  Working on the Ledger UI component todo_list (todo_list) in the ledger_ui repo: To-do list: tasks in colored groups that fold, each with a checkbox and a "+ To do" row.
disable-model-invocation: true
---

# LedgerUI.Components.TodoList

Components: `<.todo_list>`. Source: `lib/ledger_ui/components/todo_list.ex`.

## How it works

To-do list: tasks in colored groups that fold, each with a checkbox and a "+ To do" row.

- Source: `lib/ledger_ui/components/todo_list.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.TodoList`).
- Hooks: none, nothing to import in JS.

## Use

To-do list: tasks in colored groups that fold, each with a checkbox and a "+ To do" row.

    <.todo_list
      id="todo"
      groups={[
        %{id: "week", title: "Esta semana", tone: "cyan", items: [
          %{id: 1, title: "Texto da página de preços"},
          %{id: 2, title: "Notas do teste de usabilidade", done: true}
        ]},
        %{id: "someday", title: "Algum dia", tone: "orange", items: []},
        %{id: "me", title: "Pessoal", open: false, items: []}
      ]}
      on_toggle="todo_toggle"
      on_add="todo_add"
    />

A group is a map with `:id`, `:title`, `:items` and optionally `:tone` (`blue green yellow orange
violet cyan red gray`: the title takes the tone's text colour), `:open` (default `true`) and
`:add` (`false` hides its add row). An item is `%{id, title, done}`. A group is a native `<details>`:
it folds on the client, with no round trip, and the chevron turns with it.

The row is 30px, text 13.5px; the checkbox is a 16px box with a 4px corner and a 1.5px `subtle`
border, and the done one is `accent-500` with a white check, the title in `text-muted` with a
line through it. `on_toggle` is an event (or `JS` command) that gets `phx-value-id`,
`phx-value-group` and `phx-value-done` (the new state); without it the boxes are not buttons.
`on_add` gets `phx-value-group`; without it the add row is not drawn. The add row says "To do" /
"A fazer" (`add_label` replaces it).

## `<.todo_list>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `groups` (required) | `:list` |  | Maps with `:id`, `:title`, `:items`, `:tone`, `:open`. |
| `on_toggle` | `:any` | `nil` | An event name or `JS` command for a checkbox. |
| `on_add` | `:any` | `nil` | An event name or `JS` command for the add row. |
| `target` | `:any` | `nil` | `phx-target` of the events. |
| `add_label` | `:string` | `nil` | Text of the add row; default from `LedgerUI.I18n`. |
| `label` | `:string` | `nil` | Accessible name of the list. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/todo_list.ex`
- Tests:
  - `test/ledger_ui/components/todo_list_test.exs`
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
