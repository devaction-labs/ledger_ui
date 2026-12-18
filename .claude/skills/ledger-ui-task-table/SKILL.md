---
name: ledger-ui-task-table
description: >-
  Working on the Ledger UI component task_table (task_table) in the ledger_ui repo: Task table, `variant="overview"`: one panel per project, its tasks grouped by label, each group with its own pager.
disable-model-invocation: true
---

# LedgerUI.Components.TaskTable

Components: `<.task_table>`. Source: `lib/ledger_ui/components/task_table.ex`.

## How it works

Task table, `variant="overview"`: one panel per project, its tasks grouped by label, each group with its own pager.

- Source: `lib/ledger_ui/components/task_table.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.TaskTable`).
- Hooks: none, nothing to import in JS.

## Use

Task table, `variant="overview"`: one panel per project, its tasks grouped by label, each group with
its own pager.

    <.task_table
      id="signetum"
      title="Signetum"
      tone="orange"
      count={143}
      groups={@groups}
      on_page="group_page"
      on_group_hide="group_hide"
      on_group_sort="group_sort"
      on_group_more="group_more"
    >
      <:filters>
        <.filter_chips>
          <:chip icon="filter" label="Filters" active />
          <:chip icon="tag" active>Label</:chip>
        </.filter_chips>
      </:filters>
    </.task_table>

Each group of `groups` is a map:

    %{
      id: "discovery",
      label: "Discovery",
      tone: "blue",
      count: 14,
      page: 1,
      page_size: 5,
      total: 14,
      rows: [
        %{
          id: "T-101",
          status: "progress",
          priority: %{tone: "blue", label: "Normal"},
          title: "Test the team permissions",
          subtasks: 12,
          label: "Discovery",
          date: "3 jan",
          assignee: %{name: "Ana Nogueira", tone: "blue"}
        }
      ]
    }

The panel is a 14px card with a 12px colour square (`tone`), the name (14px, weight 500), the
visibility icon, the `count` and the `:actions` slot at the right; under it the `:filters` slot (the
`filter_chips/1` row). A group is the `# LABEL` line (the `#` in the `solid` of its tone, 12px
upper-case text, a counter) with the three actions at the right (hide, sort, more: each one is drawn when its
event is given and sends `%{"group" => id}`), then its rows and its pager (`1–5 of 14` at the left,
`‹ 1 / 3 ›` at the right, sending `on_page` with `%{"group" => id, "page" => "2"}`).

A row is 38px in a thin card (10px corner, `border-line`), in this order: `status_dot/1` (`status`:
`todo`, `progress`, `review` or `done`), the priority flag in the `solid` of its tone, the title, the
count of subtasks, the label (`# DISCOVERY`, an outlined 11px chip), the date and the dot of the
assignee (14px, the `solid` of its tone, named by `assignee.name`). Every part but the title is optional.
With `on_row` the row is a button that sends `%{"id" => id}`.

The priority flag is the `bookmark` icon until the dictionary has a flag. Texts (`hide`, `sort`,
`more`, the pager) come from `LedgerUI.I18n` and can be replaced with the `*_label` attrs.

## `<.task_table>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `variant` | `:string` | `"overview"` | `overview` |
| `title` (required) | `:string` |  | The name of the project. |
| `tone` | `:string` | `"gray"` | `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - The colour of the square before the name. |
| `count` | `:any` | `nil` | The number of tasks of the project, in a counter. |
| `icon` | `:string` | `"eye"` | The visibility icon after the name; `nil` leaves it out. |
| `groups` | `:list` | `[]` | The groups, see the module doc. |
| `on_page` | `:any` | `nil` | Sent with `%{"group" => id, "page" => "2"}`. |
| `on_group_hide` | `:any` | `nil` | Sent with `%{"group" => id}`; draws the button. |
| `on_group_sort` | `:any` | `nil` | Sent with `%{"group" => id}`; draws the button. |
| `on_group_more` | `:any` | `nil` | Sent with `%{"group" => id}`; draws the button. |
| `on_row` | `:any` | `nil` | Sent with `%{"id" => id}` when a row is pressed. |
| `target` | `:any` | `nil` | `phx-target` of every event. |
| `hide_label` | `:string` | `nil` |  |
| `sort_label` | `:string` | `nil` |  |
| `more_label` | `:string` | `nil` |  |
| `prev_label` | `:string` | `nil` |  |
| `next_label` | `:string` | `nil` |  |
| `visibility_label` | `:string` | `nil` |  |
| `unassigned_label` | `:string` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - At the right of the name.
- `<:filters>` - Under the name: the `filter_chips/1` row.

## Implement / change

- Source: `lib/ledger_ui/components/task_table.ex`
- Tests:
  - `test/ledger_ui/components/task_table_test.exs`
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
