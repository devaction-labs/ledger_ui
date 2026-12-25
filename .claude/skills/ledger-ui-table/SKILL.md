---
name: ledger-ui-table
description: >-
  Working on the Ledger UI component table (table, table_head, table_body, table_row, table_cell, table_foot, table_empty, table_checkbox, table_expand_toggle, table_detail_row, table_skeleton) in the ledger_ui repo: Ledger UI's tables: basic, bordered, hoverable, zebra, the grid and the lean `data` looks, with `:col` slots the way Phoenix's generated `CoreComponents.table/1` takes them.
disable-model-invocation: true
---

# LedgerUI.Components.Table

Components: `<.table>`, `<.table_head>`, `<.table_body>`, `<.table_row>`, `<.table_cell>`, `<.table_foot>`, `<.table_empty>`, `<.table_checkbox>`, `<.table_expand_toggle>`, `<.table_detail_row>`, `<.table_skeleton>`. Source: `lib/ledger_ui/components/table.ex`.

## How it works

Ledger UI's tables: basic, bordered, hoverable, zebra, the grid and the lean `data` looks, with `:col` slots the way Phoenix's generated `CoreComponents.table/1` takes them.

- Source: `lib/ledger_ui/components/table.ex`
- Hooks: `LedgerUI.CardTable`, `LedgerUI.TableCheckbox`, `LedgerUI.TableSelect`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Table`).
- Hook `LedgerUI.CardTable` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.TableCheckbox` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.TableSelect` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Ledger UI's tables: basic, bordered, hoverable, zebra, the grid and the lean `data` looks, with
`:col` slots the way Phoenix's generated `CoreComponents.table/1` takes them.

    <.table id="users" rows={@users}>
      <:col :let={user} label="Name">{user.name}</:col>
      <:col :let={user} label="Job" align="right">{user.job}</:col>
    </.table>

    <.table id="users" rows={@streams.users} variant="hoverable"
      row_click={fn {_id, user} -> JS.navigate(~p"/users/#{user.id}") end}>
      <:col :let={{_id, user}} label="Name" sort_key="name">{user.name}</:col>
      <:action :let={{_id, user}}><.button size="sm">Edit</.button></:action>
    </.table>

The markup is `div[data-part=table-wrap] > table[data-part=table]`, styled only with Tailwind
utilities: the look of the table (`variant`, `compact`, `rounded`) is a set of local variables on
the `<table>` (`--tpx`, `--td-py`, ...) that every cell reads, so the same cell classes serve the
rows mode and the hand-written tables. `variant` is `nil` for the bare table; `rounded` (`row`,
`top`) rounds the rows or the header row.

**`--tbl-edge`:** the default `plain` table has no padding at the left of its first column. It reads
`padding-left: var(--tbl-edge, 0px)` (and the last one `padding-right: var(--tbl-edge, var(--tpx))`), and a card body without padding (`body_padded={false}`,
`card_body padded={false}`) sets `--tbl-edge: var(--card-p, 16px)`, so a plain table inside it lines
up with the card (16px). Outside a card, or in a padded body, the variable is not set and the edge
stays at 0. Set it yourself (`class="[--tbl-edge:24px]"` on the table or on any ancestor) to choose the
inset. `bleed` sets it to `--card-p` too. For the old inset of a loose table use `variant={nil}`.

A cell takes its text colour, weight and size from the utilities of its `class`
(`<:col class="font-medium text-ink">`, `class="font-mono text-[13px]"`).

In the rows mode the classes every cell shares (padding, borders, header type, background) are
set once on the `<table>` with descendant selectors; a cell only carries what varies (alignment,
`class`, priority, card role). The hand-written table keeps them on each cell.

## Keyboard scrolling (`scroll_label`)

The scrolling box (`[data-part=table-wrap]`) scrolls on its own when the table is wider or taller
than it, but a scrolling box the keyboard cannot focus fails the axe rule
`scrollable-region-focusable`. `scroll_label` is off by default (a table that always fits does not
need it); give it to a table that can scroll. It makes the box `role="region"` with
`tabindex="0"` and that accessible name, so Tab reaches it and the arrow keys scroll it:

    <.table id="invoices" rows={@invoices} scroll_label="Invoices, scrolls sideways">
      <:col :let={i} label="Number">{i.number}</:col>
      <:col :let={i} label="Customer">{i.customer}</:col>
    </.table>

## Events

Every event attr takes an event name or a `%JS{}`; `target` sets `phx-target`.

  * `on_sort`: `%{"column" => sort_key, "direction" => "asc" | "desc"}` (the direction to sort
    by next). A column with `sort_key` gets `class="sort"` and the arrows; `sort_by`/`sort_dir`
    mark the current order.
  * `sort_patch`: a function `(column, direction) -> path`. With it a sortable header is a `patch`
    link to the path (the order lives in the URL: F5, back and a shared link keep it) instead of
    sending `on_sort`:

        <.table rows={@rows} sort_by={@sort_by} sort_dir={@sort_dir}
          sort_patch={fn col, dir -> ~p"/items?sort=#{col}&dir=#{dir}" end}>
  * `on_select`: `%{"id" => key, "selected" => "true" | "false"}` (the new state of that row).
    `on_select_all`: `%{"selected" => "true" | "false"}`. `selected` lists the checked keys; the
    key is `row_key.(row)` or the row's DOM id. With a stream, `stream_insert` the rows whose
    selection changed and give `all_selected`, or set `select_sync="client"` (see "Selection of a stream").

## Optimistic selection

With `on_select` or `on_select_all` the `<table>` carries `data-lu-select` and the
`LedgerUI.TableSelect` hook (the `CardTable` hook with `row_groups` and details). A click on a
row checkbox updates, in the browser and at once, the row (`aria-selected` and the selected
tint, which the server renders too), the header checkbox (checked or indeterminate, from the
rows of the page) and sends a `lu:selection` DOM event (`detail: {id, count, delta, ids}`) that a
`<.bulk_bar for="table-id">` listens to. The events to the server are the same as before.
The server prevails: its markup is the baseline (the `checked` attribute of each box), a patch
that changes a box replaces what the browser showed, and when the server answered and left a
box as it was (a refusal, the minimal diff of #70) the boxes return to the server's state.
The header's "select all" is assumed to act on the rows of the page; ids the server selects
off the page show up with its patch. A table without selection is unchanged.

## Selection of a stream

A row of a stream is sent once, so it cannot be re-rendered just to tick its box. With
`select_sync="client"` (also on `data_table/1` and `card_table/1`; the default is `"server"`, the
behavior above) the rows are rendered unticked and the `<table>` carries `data-lu-selected`, the
JSON list of `selected` (as strings). The hook paints `checked`, `aria-selected` and the selected
classes of every row from that list: on mount, when it changes, for a row that is inserted, and
once the server answered a click (a refusal puts the box back). The app then only assigns
`selected`; a new selection sends the list and not the rows. The header box is made in the
browser from the rows of the page (all ticked: checked, some: indeterminate), since the server
cannot know the rows of a stream; `all_selected` does not drive it in this mode. "Select all" of
25 rows costs a reply of about 1.2 KB, of which the list in `data-lu-selected` (about 20 bytes per
id) is the part that grows with the selection: it is the server's answer, the state the browser
checks itself against, so it cannot be left out (before, the reply was every row again, ~185 KB).

    <.table id="t" rows={@streams.items} on_select="sel" selected={@selected} select_sync="client">

## Performance

Give the table a unique `row_id`: LiveView then tracks each row by it (`:key`) and sends only the
row that changed. Without `row_id`, or with a repeated id, rows are tracked by position, and
inserting at the top resends the rows below it.

    <.table id="users" rows={@users} row_id={&"user-#{&1.id}"}>
      <:col :let={user} label="Name">{user.name}</:col>
    </.table>

With `row_id`, sorting (100 rows reversed: ~1.4 KB instead of 46 KB) and the other changes of
`sort_by`/`sort_dir` send the new order and the header, not the rows. Density (`compact`) sends
the table's class string once (~2 KB: the `class` attribute is a single value to LiveView), not
a class per cell. A new page sends the new rows, which is their content.

For long lists, or lists that grow, use a stream with `limit:`:

    stream(socket, :users, users, limit: -100)

Not with `row_groups` (a stream with `:expand`, or with `details` and a panel or `priority` columns), and not
with an `:empty` slot either: see "`limit:` and `at:` with a stream" below.

Also turn on websocket compression in the endpoint (diffs compress 30 to 70 times):

    socket "/live", Phoenix.LiveView.Socket,
      websocket: [compress: true, connect_info: [session: @session_options]]

## Hand-written tables

Without `rows`, the table renders its inner block: `table_head/1`, `table_body/1`,
`table_row/1`, `table_cell/1`, `table_foot/1` and `table_empty/1` (see each).

When the app builds the rows with a `:for`, add `:key`: without it, inserting a row at the top
resends all the rows after it (63% of the payload on a 500-row table). The kit cannot do this
for you.

    <.table id="users">
      <.table_body>
        <.table_row :for={user <- @users} :key={user.id}>
          <:cell>{user.name}</:cell>
        </.table_row>
      </.table_body>
    </.table>

## Columns that leave by priority

A `:col` with `priority` 1, 2 or 3 (up to 4) leaves (header, cells and `:foot` cell together) when
the table's own box (a container, `@container`) gets narrower than the matching `breakpoints`
entry (720, 560 and 420px by default). Tailwind only sees literal class names, so the widths are
a fixed list from 320 to 1920px (the `hide_widths` list of the internal Table.Layout module); another width raises
`ArgumentError`.

## Column sizing: `grow`, `wrap`, `min`

The table is an auto-layout `<table>` (`w-full`) and every cell is one line (`whitespace-nowrap`),
so with room to spare each column gets a share of it in proportion to its content. To give the
free width to one column (a name, a description) put `grow` on its `:col`:

    <:col :let={o} label="Cliente" grow={1}>{o.cliente}</:col>

The other columns stay at the width of their content, the grown one takes the rest, stays on a
single line while it fits and wraps when the table (or its wrapper) gets narrower. `grow` is a
weight: with `grow={2}` and `grow={1}` the first takes twice the second's share of the table.

  * `wrap="auto"`: the text may wrap (the default of a `grow` column; on a column without `grow`
    it only lets the text wrap). `wrap="never"`: always one line, the wrapper scrolls instead
    (the default of a column without `grow`). `wrap="truncate"`: one line cut with an ellipsis,
    never wider than the room the table gives it.
  * `min`: minimum width (`"12rem"`, `"200px"`), so a growing column does not wrap into a
    sliver before the table scrolls.
  * `width` wins: a column with `width` keeps its own track treatment and ignores `grow`, `wrap`
    and `min`. Without any of the three the markup is unchanged (`role="title"` does not grow by
    itself: say `grow` where you want it).
  * In the card layout (`card_below`) the column goes back to `w-auto` and drops `min`.

## Card layout, details panel, copy columns (used by `card_table/1`)

Extra attributes `card_below`, `details`, `row_editing`, `row_action` and the column attributes
`role`, `width`, `truncate`, `card`, `copy*` back the "card" table (see
`LedgerUI.Components.CardTable`): under `card_below` px each row is a two-line grid placed by the
`role` of its cells (`head`, `status`, `title`, `value`); `card_below` is one of
the `card_widths` list of the internal Table.Layout module. `details` adds a panel under the clicked row
(hook `LedgerUI.CardTable`) with the `:detail` slots and the columns that left by priority;
`copy` turns a cell into a copy button; `row_editing` swaps a row for the `:edit` slot.

## Streams with `:expand` / `:detail`: `row_groups`

The detail row (`:expand`) and the panel row (`:detail`) are siblings of the row's `<tr>`. In a
stream the client only moves the element that carries the stream id, so a reset, a `stream_insert`
at `at: 0` or a `stream_delete` would leave those rows behind. With `row_groups` each item is a
`<tbody id={dom_id}>` holding its `<tr>` and the rows that belong to it, and `phx-update="stream"`
goes on the `<table>` (its `<thead>`, `<tfoot>` and the empty `<tbody>` keep their own ids). It is
on by itself when `rows` is a stream and there is an `:expand` or a panel (`details` with `:detail`
or `priority` columns); `row_groups={false}` keeps the single `<tbody>` and `row_groups={true}`
forces the layout for lists too. In that layout the `<tr>` id is `"<dom_id>-row"`, `body_class` is
applied to every item's `<tbody>`, the hook of the panel sits on the `<table>` and the zebra
stripes count items, not `<tr>`s. Without `row_groups` (and without the stream + expand/panel
case) the markup is the one it always was.

Do not use `limit:` with `row_groups`, and do not trust a positive `at:`: the `<thead>`, the
`<tfoot>` and the empty `<tbody>` are children of the `<table>`, the container of the stream. See
"`limit:` and `at:` with a stream" below.

`row_groups` also matters for the speed of a long list (#127). The LiveView skips, on the client,
a row that did not change only when the row is ONE tag (a `<tr>`, or the `<tbody>` of
`row_groups`); a row with an `:expand` (or a panel) is a `<tr>` and a detail `<tr>` side by side,
so on a list without `row_groups` no row is skipped and the client builds and morphs all of them
at every patch, even when one cell changed. Measured in Chromium, 500 rows, one cell changed,
with a real server patch: without `row_groups` 60 ms (250 ms with 4x CPU throttling) and 2.2 MB
of HTML built on the client; with `row_groups={true}` 13 ms (58 ms at 4x) and 49 KB. So a long
list with `:expand` (or a panel) should use `row_groups={true}`. It is not on by itself for a
list because it changes the markup: one `<tbody>` per item, with the item's id, instead of the
single `<tbody data-part="table-body">`, and the `<tr>` id is `"<id>-row"`, which a stylesheet,
a hook or a test of the app may be selecting.

## Infinite scroll with a stream

`on_viewport_top` / `on_viewport_bottom` (an event name or a `%JS{}`; also on `data_table/1` and
`card_table/1`) are rendered as `phx-viewport-top` / `phx-viewport-bottom` on the element that holds
the stream (the `<tbody>`, or the `<table>` with `row_groups`); with the wrapper, its `id`
(`<id>-wrap`) is the `phx-viewport-overrun-target`. The LiveView throttles the events itself
(500 ms); there is no attribute to change it. Without them the HTML does not change. The example
below works as it is when the page scrolls (the common case) and when the wrapper does.

Three things in the LiveView's infinite scroll need care, and the table does them (#101):

  * The LiveView listens to the first ancestor with `overflow-y: auto` or `scroll`. The default
    wrapper is `overflow-auto` with no height, so it never scrolls and the page is what moves:
    nothing would fire. With `on_viewport_*` on a stream the wrapper is `overflow-x-auto
    overflow-y-clip` (`clip` computes to `hidden`, which the LiveView skips) and the listener
    goes to the page. If `wrapper_class` has a height (`max-h-*`, `h-*`) or an `overflow-*` class,
    the wrapper is taken to be the scroller and keeps `overflow-auto`; if something else
    (a parent with a fixed height) scrolls, give the wrapper `overflow-auto` too.
  * The LiveView reads the first and the last child of the element as rows. It keeps non-stream
    children (the `<thead>` and `<tfoot>` with `row_groups`, the `:empty` row) after the items,
    so the last child is not a row. A small hook (`LedgerUI.TableSelect` / `LedgerUI.CardTable`,
    see `priv/static/ledger_ui/lib/table_select.js`) answers the last stream item while a scroll
    event is handled. It needs the kit's JS hooks registered, as every other hook of the kit.
  * The LiveView puts its own hook on the element with `phx-viewport-*`, which replaces any
    `phx-hook` there. The kit's hook goes to the `<table>` (no `row_groups`), or to the `<thead>`
    with `row_groups` (the wrapper if `headless`; with `headless` and `wrapper={false}` there is
    no element for it and the last-child fix does not run).

The example below uses `limit:` because that table has no `row_groups` and no `:empty` slot,
so the `<tbody>` holds only rows. See the next section before copying it to a table that has
either.

    <.table id="items" rows={@streams.items} on_viewport_bottom="next-page">
      <:col :let={{_id, item}} label="Name">{item.name}</:col>
    </.table>

    # handle_event("next-page", _, socket): the next page at the end, the oldest rows out
    stream(socket, :items, next, at: -1, limit: -200)
    # handle_event("prev-page", _, socket) (with `on_viewport_top`): the previous page at the top
    stream(socket, :items, prev, at: 0, limit: 200)

## `limit:` and `at:` with a stream (#303)

The LiveView client applies `limit:` and a positive `at:` to ALL the children of the element that
holds the stream, not only to the stream's items. That element is the `<tbody>`, or the `<table>`
with `row_groups`.

  * With `row_groups`, the `<thead>`, the `<tfoot>` and the empty `<tbody>`
    (`id="<id>-empty-stream"`) are children of the `<table>` and count as items. A positive
    `limit` cuts from the end and a negative one from the start, and the fixed children sit before
    or after the rows depending on how the page arrived, so past the limit the table can lose its
    header, its footer and its empty state, or keep fewer rows than `limit`. No number of `limit`
    is reliable. The `<thead>` cannot leave the `<table>`, and a hook of the kit only mounts after
    the first patch, too late for the first `stream(..., limit: N)`. So do not use `limit:` with
    `row_groups`.
  * A positive `at:` (`at: 1`) is a position among all the children, so it is not reliable
    either: use `at: 0` (first) or `at: -1` (last).
  * Without `row_groups`, the `:empty` row (`id="<id>-empty-stream"`) is also a child of the
    `<tbody>` and counts in the `limit`.

To keep the DOM small in these cases, do not pass `limit:`: take the old rows out yourself with
`Phoenix.LiveView.stream_delete/3` or `Phoenix.LiveView.stream_delete_by_dom_id/3`.

## Not implemented

`peek` / `peek_label` (the panel with the hidden columns) are accepted but draw
nothing yet; the row tooltip of `card_table/1` is `row_peek` (below). `borderless` is accepted:
the design has no style for it.

## Row tooltip and focusable rows: `row_peek`, `row_activate`

`row_peek` (`true` or `"cursor"`) makes the hook of the table (`LedgerUI.CardTable`, ONE per
table) show a tooltip that follows the cursor over a row (and sits under a focused row): the
columns of that row that left by `priority` at the current width (label + the cell's content),
then the `:peek_extra` slot. The content of those columns is rendered once more in a hidden element in the
first cell of each row (`data-part="table-peek-data"`, only with `row_peek`); the hook picks the
parts of the columns whose cell is `display: none`. `row_activate` makes the rows focusable
(`tabindex="0"`, Enter or Space click them, for a `row_attrs`/`row_click` with `phx-click`).
Without either the markup does not change.

## `<.table>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `rows` | `:any` | `nil` | A list or a `@streams.x` stream. Leave it out to write the table by hand. |
| `row_id` | `:any` | `nil` | Function giving each row's DOM id (streams: the stream id). With a list it is also the key LiveView follows (`:key`), so a change, an insertion or a new order sends only the rows that moved (#86); without it the rows are followed by position and an insertion at the top sends the rows below it again. Repeated ids make the whole list follow by position. |
| `row_click` | `:any` | `nil` | Function of the row returning a `JS` or an event. |
| `row_class` | `:any` | `nil` | Function of the row returning extra classes of its `<tr>`. |
| `row_attrs` | `:any` | `nil` | Function of the row returning a map of extra `<tr>` attributes. |
| `row_item` | `:any` | `&Function.identity/1` | Maps each row before the slots get it. |
| `row_key` | `:any` | `nil` | Function giving the selection key of a row (default: DOM id). |
| `variant` | `:string` | `"plain"` | `nil`, `plain`, `basic`, `bordered`, `hoverable`, `zebra`, `grid`, `data`, `data-grid`, `flat`, `inset`, `boxed` - `plain` (default) is the Panelo table: header 12.5px / 500 muted over a `line-strong` rule, cells 13.5px over a `line-strong` 60% rule, no zebra, no vertical borders, no card around it. `nil` is the bare table (rows light up on hover; `basic` does not). `grid` is the gridjs look; `data`/`data-grid` the lean one of `data_table/1`. `inset`: row lines and hover fill 1rem short of the panel edges (Midone INSET_ROWS). `boxed`: every row is a card (no outer border on the wrapper). |
| `rounded` | `:string` | `nil` | `nil`, `row`, `top`, `none` |
| `sort_by` | `:string` | `nil` |  |
| `sort_dir` | `:string` | `"asc"` | `asc`, `desc` |
| `on_sort` | `:any` | `nil` |  |
| `sort_patch` | `:any` | `nil` | A function `(column, direction) -> path`: a sortable header becomes a `patch` link to that path (the next direction) instead of sending `on_sort`, so the order lives in the URL. |
| `on_select` | `:any` | `nil` |  |
| `on_select_all` | `:any` | `nil` |  |
| `selected` | `:list` | `[]` |  |
| `all_selected` | `:boolean` | `nil` |  |
| `select_sync` | `:string` | `"server"` | `server`, `client` - `"client"`: the browser paints the selection from `selected` (`data-lu-selected` on the `<table>`) and the rows are rendered unticked, so with a stream there is no `stream_insert` to tick a box. See "Selection of a stream". |
| `hoverable` | `:boolean` | `nil` |  |
| `compact` | `:boolean` | `false` |  |
| `head` | `:string` | `"default"` | `default`, `compact`, `canvas` - `compact` is the dense header of the app tables: 11px uppercase labels with letter spacing and 8px of vertical padding (it wins over `compact`'s header padding). `canvas` is the header of the Aurora canvas: 11px, upper-case, `.06em`, weight 500, `text-subtle`, 10px of vertical padding, transparent. |
| `headless` | `:boolean` | `false` |  |
| `sticky_header` | `:boolean` | `false` |  |
| `borderless` | `:boolean` | `false` |  |
| `bleed` | `:boolean` | `false` | For a table inside a `card` body with `padded={false}`: no box of its own (no border, radius or background) and the first and last cells are padded by the card's `--card-p` (16px outside a card), so rows run edge to edge while the content stays aligned with the card's padding. |
| `card_below` | `:integer` | `nil` | Width (px) of the table's own box under which rows become two-line cards (needs `role`s); one of `Table.Layout.card_widths/0`. |
| `details` | `:boolean` | `false` | A click on a row opens a panel under it (hook `LedgerUI.CardTable`). |
| `panel_label` | `:string` | `nil` |  |
| `row_editing` | `:any` | `nil` | Function of the row; true swaps its cells for the `:edit` slot. |
| `row_action` | `:any` | `nil` | Function of the row; false leaves the content of its `:action` cells out. |
| `body_class` | `:any` | `nil` | Classes of the `<tbody>` (of each item's, with `row_groups`). |
| `copy_toast` | `:boolean` | `false` | A toast (`ledger:toast`, the contract of `clipboard`) after a `copy` column copies. A column's own `copy_toast` wins. |
| `copy_toast_message` | `:string` | `nil` | The toast text; `%s` is the copied value, shown in bold. Default: `"%s · <copied_label>"`. |
| `row_groups` | `:boolean` | `nil` | One `<tbody>` per row, holding its `<tr>`, panel and detail rows, so a stream moves them together. `nil` turns it on for a stream with `:expand` or a details panel. Do not use `limit:` (or a positive `at:`) on its stream: the `<thead>` and the empty `<tbody>` count as items; see "`limit:` and `at:` with a stream" in `Table`. |
| `grip` | `:boolean` | `false` | A drag handle (six dots, `data-lu-grip`) at the left of the checkbox of each row, visible on hover and on a selected row; `LedgerUI.DataTableReorder` starts the drag from it. Needs `on_select` (the box column). |
| `grip_label` | `:string` | `nil` | The `title` of the drag handle. `nil` leaves it without. |
| `select_attrs` | `:any` | `nil` | Function of the row returning extra attributes (`class`, `style`) of its checkbox label. |
| `expand_open` | `:any` | `nil` | Function of the row: with `:expand`, shows its detail row always open (no toggle column), for rows it returns true for. |
| `breakpoints` | `:list` | `[720, 560, 420]` | Widths (px) under which priority 1, 2, 3... leave; each is one of `Table.Layout.hide_widths/0`. |
| `wrapper` | `:boolean` | `true` | `false` leaves out the bordered box (a table inside a card body). |
| `container` | `:boolean` | `nil` |  |
| `row_peek` | `:any` | `false` | `true` or `"cursor"`: a tooltip that follows the cursor with the columns of the row that left by `priority` plus the `:peek_extra` slot (one hook for the table). See "Row tooltip". |
| `row_click_event` | `:boolean` | `false` | `row_click` returns an event name: it is sent to `target` with the id of the row in `phx-value-id` (the key the selection uses). |
| `row_activate` | `:boolean` | `false` | Rows are focusable (`tabindex="0"`) and Enter / Space click them (the `phx-click` of `row_attrs` / `row_click`). |
| `peek` | `:boolean` | `false` | Not implemented yet. |
| `peek_label` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `expand_label` | `:string` | `nil` |  |
| `scroll_label` | `:string` | `nil` | The accessible name that makes the scrolling box of the table (`wrapper`) a focusable `region` (`role="region"`, `tabindex="0"`), so the keyboard can scroll it. Off by default: give it to a table that can be wider or taller than its box (without it a scrolling box cannot be reached with the keyboard, and axe reports `scrollable-region-focusable`). Example: `scroll_label="Invoices, scrolls sideways"`. |
| `on_viewport_top` | `:any` | `nil` | A stream only: event name or `%JS{}` for the infinite scroll upwards (`phx-viewport-top`), put on the element that holds the stream (the `<tbody>`; the `<table>` with `row_groups`). See "Infinite scroll". |
| `on_viewport_bottom` | `:any` | `nil` | A stream only: as `on_viewport_top`, downwards (`phx-viewport-bottom`). |
| `sort_label` | `:string` | `nil` |  |
| `row_label` | `:any` | `nil` |  |
| `select_all_label` | `:string` | `nil` |  |
| `select_label` | `:string` | `nil` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` | Classes of the `<table>`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - attrs: `priority`, `card` - Cells appended to every row, after the columns.
- `<:col>` - attrs: `label`, `class`, `head_class`, `dim`, `align`, `num`, `sort_key`, `icon`, `priority`, `style`, `role`, `width`, `truncate`, `grow`, `wrap`, `min`, `card`, `copy`, `copy_label`, `copied_label`, `copy_show`, `copy_tip`, `copy_toast`, `copy_toast_message` - A column; receives the row (after `row_item`).
- `<:detail>` - attrs: `label` - A `label: value` line of the details panel; receives the row.
- `<:edit>` - Inline form in place of the cells of a row for which `row_editing` is true.
- `<:empty>` - Shown in a full-width row when there are no rows.
- `<:expand>` - Detail shown under a row; receives `%{row: row, toggle: js}`.
- `<:foot>` - attrs: `class`, `align`, `colspan`, `priority` - A cell of the `<tfoot>` row, for totals.
- `<:inner_block>` - The hand-written table when `rows` is not given.
- `<:peek_extra>` - With `row_peek`: a line of the row tooltip after the columns that left; receives the row.

## `<.table_head>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `sort_by` | `:string` | `nil` |  |
| `sort_dir` | `:string` | `"asc"` | `asc`, `desc` |
| `on_sort` | `:any` | `nil` |  |
| `sort_patch` | `:any` | `nil` | A function `(column, direction) -> path`: a sortable header becomes a `patch` link to that path (the next direction) instead of sending `on_sort`, so the order lives in the URL. |
| `on_select_all` | `:any` | `nil` | Adds a select-all checkbox cell first; the event it sends. |
| `all_selected` | `:boolean` | `false` |  |
| `some_selected` | `:boolean` | `false` |  |
| `select_all_id` | `:string` | `nil` |  |
| `select_all_label` | `:string` | `nil` |  |
| `sort_label` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `sticky_header` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` | Classes of the `<tr>`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:col>` - attrs: `label`, `class`, `align`, `colspan`, `priority`, `sort_key`, `title`, `id` - A header cell; its content is the label (or give `label`).
- `<:inner_block>` - Extra `<th>` cells after the columns, or further header rows.

## `<.table_body>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.table_row>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `selected` | `:boolean` | `nil` | `true` checks the box and tints the row. |
| `on_click` | `:any` | `nil` |  |
| `on_select` | `:any` | `nil` | Adds a selection checkbox cell first; the event it sends. |
| `select_value` | `:any` | `nil` | Sent as `"id"` by the checkbox. |
| `select_label` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:cell>` - attrs: `class`, `align`, `colspan`, `rowspan`, `priority`, `title`, `id`, `wrap`, `padded` - A `<td>` of the row.
- `<:inner_block>` - Free cells after the `:cell` ones.

## `<.table_cell>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `header` | `:boolean` | `false` | Renders a `<th scope="row">`. |
| `align` | `:string` | `nil` | `nil`, `left`, `center`, `right` |
| `colspan` | `:any` | `nil` |  |
| `rowspan` | `:any` | `nil` |  |
| `priority` | `:integer` | `nil` |  |
| `wrap` | `:string` | `"never"` | `auto`, `never`, `truncate` - `never`: one line; `auto`: the text may wrap; `truncate`: one line with an ellipsis. Ignored with `header`. |
| `padded` | `:boolean` | `true` | `false` takes the cell padding out (for edge to edge content). Ignored with `header`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## `<.table_foot>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` | Classes of the `:cell` row. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:cell>` - attrs: `class`, `align`, `colspan`, `priority`, `wrap`, `padded` - A `<td>` of the totals row.
- `<:inner_block>` - Free `<tr>` rows after the `:cell` row.

## `<.table_empty>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `class` | `:any` | `nil` | Classes of the cell. |
| `wrap` | `:string` | `"never"` | `auto`, `never`, `truncate` - `never` (default, as before): one line; `auto`: a long message wraps instead of widening the table. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.table_checkbox>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `checked` | `:boolean` | `false` |  |
| `indeterminate` | `:boolean` | `false` | Draws the dash of a partial selection (needs an `id`, for its hook). |
| `label` (required) | `:string` |  | The `aria-label` of the box. |
| `middle` | `:boolean` | `false` | `vertical-align: middle` (the box of a body row; the header's sits on the baseline). |
| `on_click` | `:any` | `nil` |  |
| `values` | `:map` | `%{}` | Sent as `phx-value-*` with `on_click`. |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.table_expand_toggle>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `row_id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.table_detail_row>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `row_id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` | Classes of the detail panel. |
| `wrap` | `:string` | `"never"` | `auto`, `never`, `truncate` - `never` (default, as before): one line; `auto`: the content may wrap (free text, paragraphs). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.table_skeleton>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `rows` | `:integer` | `5` |  |
| `columns` | `:list` | `[]` | Header labels; one column each. |
| `cols` | `:integer` | `4` | How many columns when `columns` is empty. |
| `variant` | `:string` | `nil` | `nil`, `plain`, `basic`, `bordered`, `hoverable`, `zebra`, `grid`, `data`, `data-grid`, `flat`, `inset`, `boxed` |
| `rounded` | `:string` | `nil` | `nil`, `row`, `top`, `none` |
| `compact` | `:boolean` | `false` |  |
| `headless` | `:boolean` | `false` |  |
| `shapes` | `:list` | `[]` | Per column: `text` (a bar), `avatar`, `pill` or `number`. |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/table.ex`
- Tests:
  - `test/ledger_ui/components/table_cell_work_test.exs`
  - `test/ledger_ui/components/table_cell_wrap_test.exs`
  - `test/ledger_ui/components/table_midone_test.exs`
  - `test/ledger_ui/components/table_row_groups_test.exs`
  - `test/ledger_ui/components/table_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/card_table.js`
  - `priv/static/ledger_ui/hooks/table_checkbox.js`
  - `priv/static/ledger_ui/hooks/table_select.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
