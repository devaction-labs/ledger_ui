---
name: ledger-ui-data-table
description: >-
  Working on the Ledger UI component data_table (data_table, data_table_presence, data_table_pager, table_search, table_toolbar) in the ledger_ui repo: A table with a search box, sortable headers, a pagination footer and row selection, in the two looks of Ledger UI: `advanced` (title bar, the table as a card, summary and pager underneath) and `grid` (search at the right, the gridjs table, summary and pager).
disable-model-invocation: true
---

# LedgerUI.Components.DataTable

Components: `<.data_table>`, `<.data_table_presence>`, `<.data_table_pager>`, `<.table_search>`, `<.table_toolbar>`. Source: `lib/ledger_ui/components/data_table.ex`.

## How it works

A table with a search box, sortable headers, a pagination footer and row selection, in the two looks of Ledger UI: `advanced` (title bar, the table as a card, summary and pager underneath) and `grid` (search at the right, the gridjs table, summary and pager).

- Source: `lib/ledger_ui/components/data_table.ex`
- Hooks: `LedgerUI.DataTableReorder`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.DataTable`).
- Hook `LedgerUI.DataTableReorder` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A table with a search box, sortable headers, a pagination footer and row selection, in the two
looks of Ledger UI: `advanced` (title bar, the table as a card, summary and pager underneath)
and `grid` (search at the right, the gridjs table, summary and pager).

The LiveView owns the state: it filters, sorts and slices the rows and gives the component the
current page; the component renders it and sends events back.

    <.data_table
      id="users"
      rows={@users}
      search={@search}
      on_search="search"
      sort_by={@sort_by}
      sort_dir={@sort_dir}
      on_sort="sort"
      page={@page}
      page_size={10}
      total={@total}
      on_page="paginate"
    >
      <:title>Users</:title>
      <:col :let={user} label="Name" sort_key="name">{user.name}</:col>
      <:col :let={user} label="Email">{user.email}</:col>
    </.data_table>

    def handle_event("search", %{"search" => q}, socket), do: ...
    def handle_event("sort", %{"column" => col, "direction" => dir}, socket), do: ...
    def handle_event("paginate", %{"page" => page}, socket), do: ...

Rows may be a stream (`rows={@streams.users}`): the body renders with `phx-update="stream"` and
`total` drives the footer. `:col`, `:action`, `:expand`, `:empty`, `:foot`, `row_id`, `row_key`,
`row_item`, `row_click`, selection and columns that leave by `priority` work as in
`LedgerUI.Components.Table.table/1`, which renders the table. With `row_groups` (on by itself for
a stream with `:expand`, or with `details` and a panel or `priority` columns) or an `:empty` slot, do not pass
`limit:` or a positive `at:` to the stream: see "`limit:` and `at:` with a stream" in `Table`.

## Events

`on_search` (`%{"search" => q}`), `on_sort` (`%{"column" => c, "direction" => d}`), `on_page`
(`%{"page" => "3"}`), `on_page_size` (`%{"page_size" => "30"}`), `on_select`
(`%{"id" => key, "selected" => "true" | "false"}`), `on_select_all` (`%{"selected" => ..}`).
With `page_path` (a function of the page number) the pager renders `patch` links instead.

## Keyboard scrolling

`scroll_label` is passed to the table (off by default). With a table that scrolls sideways, give
it a name (`scroll_label="Users, scrolls sideways"`): the scrolling box becomes a `role="region"`
with `tabindex="0"`, which the keyboard can reach and axe requires
(`scrollable-region-focusable`). See `LedgerUI.Components.Table.table/1`.

## Extras over the README

A `:toolbar` slot (a row with a rule under it, for a search and buttons written by hand),
`body="card"` (the table directly in a card body instead of the scrolling wrapper of the table)
and the pager looks `canvas` (plain) and `pages` (buttons, with previous arrow). Styled only
with Tailwind utilities.

The component is one card surface (`rounded-[18px]`, 1px `border-line`, `shadow-xs`, no tray): the title
bar, toolbar and footer are separated from the table by hairlines and the table touches the card
(no box of its own; the card's `overflow-hidden` cuts its bottom corners). The title is
`text-sm font-semibold`, not upper-case.

## Records table (views, tools, selection, presence)

The block "Tabela de registros" of the Panelo canvas is this component with a few attrs; each one
is off by default and changes nothing when it is not given:

    <.data_table
      id="deals" rows={@deals} row_id={&"deal-#{&1.id}"} row_key={& &1.id}
      views={[%{id: "all", label: "All records", icon: "list"}, %{id: "hot", label: "High priority", icon: "star"}]}
      view={@view} on_view="view" on_view_add="view_add"
      tools={~w(filter order export)} on_tool="tool"
      on_search="search" search={@search}
      dividers reorder on_reorder="reorder" presence
      selected={@selected} on_select="select" on_select_all="select_all"
      pager="compact" page={@page} page_size={16} total={@total} on_page="page"
    >
      <:header>...</:header>
      <:col :let={d} label="Company" icon="building" sort_key="company">{d.company}</:col>
      <:col :let={d} label="Stage" icon="circle" class="relative">
        {d.stage}<.data_table_presence :if={d.cursor} name={d.cursor.name} tone={d.cursor.tone} />
      </:col>
    </.data_table>

  * `views` (`[%{id, label, icon}]`, `icon` optional) are the saved views, in `tabs/1`
    `variant="underline"` (40px, 2px `ink` underline); `view` is the id of the current one and
    `on_view` receives `%{"value" => id}`. `on_view_add` adds the "+" tab (it sends the event, it
    does not select itself). `tools` (`filter`, `order`, `export`, in that order of your choice)
    are the text buttons at the right of that row; each sends `on_tool` with `%{"tool" => name}`.
    With `views` the search box moves to that row too.
  * `:header` is a free area above everything (the title with its icon square, the avatars, the
    share button). `:col` takes `icon`: the type icon of the column in the header (14px, `subtle`).
  * `dividers`: thin vertical rules in `line`, 40px rows and 12px of side padding.
  * `reorder`: every row gets a drag handle (6 dots, at the left of the checkbox, shown on hover and
    on selected rows) and the `LedgerUI.DataTableReorder` hook. A drop sends `on_reorder` with
    `%{"id" => row id, "before" => id of the row it lands before, or "" at the end, "index" => n}`;
    the server's render is the new order. `row_key` is the id.
  * `presence`: the cells may carry `data_table_presence/1`, the outline in the colour of a person
    with the name on a tag (the cells become `relative`).
  * `pager="compact"`: the summary at the left (`2 selected · 16 of 128 records`) and
    `Previous  1 / 8  Next` at the right.

## Not implemented

`peek` and `peek_label` are accepted; `peek` draws nothing yet. The pager pages are not
focusable (they carry `phx-click` only).

## `<.data_table>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `rows` (required) | `:any` |  | The rows of the current page, a list or a stream. |
| `variant` | `:string` | `"advanced"` | `advanced`, `grid` |
| `body` | `:string` | `"wrap"` | `wrap`, `card` |
| `row_variant` | `:string` | `nil` | `nil`, `inset`, `boxed` - The look of the rows (`variant` of `table/1`; `variant` here is advanced/grid). `inset`: the row lines and the hover fill stop 1rem short of the panel edges. `boxed`: every row is a card. `nil` is the table as always; it replaces `variant="grid"`'s cell lines when given. |
| `row_id` | `:any` | `nil` |  |
| `row_key` | `:any` | `nil` |  |
| `row_item` | `:any` | `&Function.identity/1` |  |
| `row_click` | `:any` | `nil` |  |
| `row_class` | `:any` | `nil` |  |
| `row_attrs` | `:any` | `nil` |  |
| `hoverable` | `:boolean` | `nil` |  |
| `search` | `:string` | `""` |  |
| `search_placeholder` | `:string` | `nil` |  |
| `on_search` | `:any` | `nil` |  |
| `sort_by` | `:string` | `nil` |  |
| `sort_dir` | `:string` | `"asc"` | `asc`, `desc` |
| `on_sort` | `:any` | `nil` |  |
| `sort_patch` | `:any` | `nil` | A function `(column, direction) -> path`: a sortable header is a `patch` link (see `Table.table/1`). |
| `page` | `:integer` | `1` |  |
| `page_size` | `:integer` | `10` |  |
| `total` | `:integer` | `nil` |  |
| `on_page` | `:any` | `nil` |  |
| `page_path` | `:any` | `nil` |  |
| `footer` | `:boolean` | `true` |  |
| `compact` | `:boolean` | `false` |  |
| `head` | `:string` | `"default"` | `default`, `compact`, `canvas` - The table header look (see `Table.table/1`). |
| `sticky_header` | `:boolean` | `false` |  |
| `scroll_label` | `:string` | `nil` | Makes the scrolling box of the table a focusable `region` with this accessible name, so the keyboard can scroll it. Off by default: give it to a table that can be wider or taller than its box. See `Table.table/1`. |
| `on_viewport_top` | `:any` | `nil` | A stream only: infinite scroll upwards (`phx-viewport-top`); see `Table.table/1`. |
| `on_viewport_bottom` | `:any` | `nil` | A stream only: infinite scroll downwards (`phx-viewport-bottom`); see `Table.table/1`. |
| `peek` | `:boolean` | `false` |  |
| `peek_label` | `:string` | `nil` |  |
| `sort_label` | `:string` | `nil` |  |
| `row_label` | `:any` | `nil` |  |
| `headless` | `:boolean` | `false` |  |
| `borderless` | `:boolean` | `false` |  |
| `page_sizes` | `:list` | `[]` |  |
| `on_page_size` | `:any` | `nil` |  |
| `pager` | `:string` | `"rounded"` | `rounded`, `pill`, `circle`, `canvas`, `pages`, `compact` - The pager look: `rounded`, `pill`, `circle`, `canvas` (plain), `pages` (buttons) or `compact` (the summary "16 of 128 records" and `Previous 1 / 8 Next`). |
| `views` | `:list` | `[]` | Saved views as tabs above the table: `[%{id: "all", label: "All records", icon: "list"}]` (`icon` is optional). |
| `view` | `:string` | `nil` | The id of the current view. |
| `on_view` | `:any` | `nil` | Event for a view tab, sent with `%{"value" => id}`. |
| `on_view_add` | `:any` | `nil` | Adds the "+" tab after the views; it sends this event and does not select itself. |
| `view_add_label` | `:string` | `nil` |  |
| `tools` | `:list` | `[]` | The text buttons at the right of the views row: any of `"filter"`, `"order"`, `"export"`, in the order given. |
| `on_tool` | `:any` | `nil` | Event of a tool, sent with `%{"tool" => name}`. |
| `dividers` | `:boolean` | `false` | Thin vertical rules in `line`, 40px rows, 12px of side padding (the records table). |
| `reorder` | `:boolean` | `false` | A drag handle on every row (needs `on_select` for its place at the left of the checkbox) and the `LedgerUI.DataTableReorder` hook. |
| `on_reorder` | `:any` | `nil` | Sent on a drop with `%{"id" => id, "before" => id or "", "index" => n}`. |
| `reorder_label` | `:string` | `nil` |  |
| `presence` | `:boolean` | `false` | The cells are `relative`, for `data_table_presence/1` to outline them. |
| `pager_siblings` | `:integer` | `1` |  |
| `pager_arrows` | `:boolean` | `true` |  |
| `loading` | `:boolean` | `false` |  |
| `loading_rows` | `:integer` | `3` |  |
| `show_label` | `:string` | `nil` |  |
| `entries_label` | `:string` | `nil` |  |
| `prev_label` | `:string` | `nil` |  |
| `next_label` | `:string` | `nil` |  |
| `page_label` | `:string` | `nil` |  |
| `filter_label` | `:string` | `nil` |  |
| `summary_label` | `:string` | `nil` | Summary text with `%{from}`, `%{to}` and `%{total}`. |
| `select_all_label` | `:string` | `nil` |  |
| `select_label` | `:string` | `nil` |  |
| `selected` | `:list` | `[]` |  |
| `all_selected` | `:boolean` | `nil` |  |
| `select_sync` | `:string` | `"server"` | `server`, `client` - `"client"`: the browser paints the selection of a stream from `selected`; see `Table.table/1`. |
| `on_select` | `:any` | `nil` |  |
| `on_select_all` | `:any` | `nil` |  |
| `expand_label` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `select_attrs` | `:any` | `nil` |  |
| `grip` | `:boolean` | `false` |  |
| `grip_label` | `:string` | `nil` |  |
| `body_class` | `:any` | `nil` |  |
| `row_groups` | `:boolean` | `nil` | One `<tbody>` per row, so the `:expand` rows of a stream move with their row; on by itself for a stream with `:expand`. See `Table`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>`
- `<:actions>` - Buttons at the right of the title bar.
- `<:bulk>` - Rendered under the table (a `bulk_bar`).
- `<:col>` (required) - attrs: `label`, `class`, `head_class`, `align`, `num`, `sort_key`, `priority`, `style`, `icon`, `grow`, `wrap`, `min`
- `<:empty>`
- `<:expand>`
- `<:filters>` - A filter panel the title bar's filter button opens. Receives the `JS` that toggles it.
- `<:foot>` - attrs: `class`, `align`, `colspan`, `priority`
- `<:header>` - A free area above the views and the table (title, avatars, share).
- `<:summary>` - Replaces the summary text; receives `%{first: n, last: n, total: n}`.
- `<:title>` - The `advanced` heading.
- `<:toolbar>` - A row above the table, written by hand.

## `<.data_table_presence>`

Presence in a cell: a 2px outline in the colour of the person over the cell, with their name on a
tag above its top left corner. Put it inside the cell (`:col`); the cell must be `relative` (give
`presence` to `data_table/1`, or `class="relative"` to the column).

    <:col :let={d} label="Stage">
      {d.stage}<.data_table_presence :if={d.cursor} name="Rara" tone="violet" />
    </:col>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  | The person, on the tag. |
| `tone` | `:string` | `"blue"` | `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - The colour of the person (the `solid` of the tone). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.data_table_pager>`

The pager of the data table footer: the page numbers (`rounded`, `pill`, `circle`, `canvas`) or
the buttons of `pages`. Pages near the current one, the first and the last, with `…` between.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `page` (required) | `:integer` |  |  |
| `pages` (required) | `:integer` |  | How many pages there are. |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill`, `circle`, `canvas`, `pages`, `compact` |
| `on_page` | `:any` | `nil` | Event or `%JS{}` sent with `%{"page" => "3"}`. |
| `page_path` | `:any` | `nil` | Function of a page number returning a path (patch links). |
| `target` | `:any` | `nil` |  |
| `page_label` | `:string` | `nil` |  |
| `prev_label` | `:string` | `nil` |  |
| `next_label` | `:string` | `nil` |  |
| `siblings` | `:integer` | `1` |  |
| `arrows` | `:boolean` | `true` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.table_search>`

The search field of the title bar (a sunken box, 32px). With `on_search`, the field sits in a
form (`<id>-search-form`, input `<id>-search`) that sends `%{"search" => query}` on every change
(debounced 300ms) and on submit.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `value` | `:string` | `""` |  |
| `on_search` | `:any` | `nil` | Event name or `%JS{}` for the query changes. |
| `target` | `:any` | `nil` |  |
| `placeholder` | `:string` | `nil` |  |
| `width` | `:string` | `"220px"` |  |
| `shortcut` | `:string` | `nil` | A key hint (`/`) drawn at the right. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.table_toolbar>`

The toolbar above a table: search, controls, actions, and the row of applied filters as
removable chips.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"table-toolbar"` |  |
| `search` | `:string` | `nil` | The current query; the search field shows when `on_search` or `search` is given. |
| `on_search` | `:any` | `nil` |  |
| `search_placeholder` | `:string` | `nil` |  |
| `search_width` | `:string` | `"260px"` |  |
| `shortcut` | `:string` | `nil` |  |
| `filters` | `:list` | `[]` | Applied filters as chips: `[%{id: "plan", label: "Plano: Pro"}]`. |
| `on_remove_filter` | `:any` | `nil` | Sent with `%{"id" => id}` by a chip's remove button. |
| `on_clear` | `:any` | `nil` |  |
| `filters_label` | `:string` | `nil` |  |
| `clear_label` | `:string` | `nil` |  |
| `remove_label` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - Buttons at the right end.
- `<:start>` - Controls right after the search (a filter button, a view switch).

## Implement / change

- Source: `lib/ledger_ui/components/data_table.ex`
- Tests:
  - `test/ledger_ui/components/data_table_test.exs`
  - `test/ledger_ui/components/table_midone_test.exs`
  - `test/ledger_ui/components/table_row_groups_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/data_table_reorder.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
