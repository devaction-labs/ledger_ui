---
name: ledger-ui-card-table
description: >-
  Working on the Ledger UI component card_table (card_table, card_table_columns, ctable_sub) in the ledger_ui repo: The "card" table: one row per record in a single card surface (`rounded-[18px]`, 1px border, `shadow-xs`; `size="canvas"` is the Aurora metric: radius 20, no shadow, 52px header, title weight 500, `shape="plain"` radius 14; styled with utilities only; the table touches the card and its bottom corners are cut by it), with an optional heading, a footer line and sub-lines.
disable-model-invocation: true
---

# LedgerUI.Components.CardTable

Components: `<.card_table>`, `<.card_table_columns>`, `<.ctable_sub>`. Source: `lib/ledger_ui/components/card_table.ex`.

## How it works

The "card" table: one row per record in a single card surface (`rounded-[18px]`, 1px border, `shadow-xs`; `size="canvas"` is the Aurora metric: radius 20, no shadow, 52px header, title weight 500, `shape="plain"` radius 14; styled with utilities only; the table touches the card and its bottom corners are cut by it), with an optional heading, a footer line and sub-lines. For long lists (orders, invoices, clients).

- Source: `lib/ledger_ui/components/card_table.ex`
- Hooks: `LedgerUI.CardTableColumns`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.CardTable`).
- Hook `LedgerUI.CardTableColumns` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

The "card" table: one row per record in a single card surface (`rounded-[18px]`, 1px border, `shadow-xs`; `size="canvas"` is the Aurora metric: radius 20, no shadow, 52px header, title weight 500, `shape="plain"` radius 14; styled with utilities only; the table touches the card and its bottom corners are cut by it), with an optional heading, a
footer line and sub-lines. For long lists (orders, invoices, clients).

    <.card_table id="orders" rows={@streams.orders} on_select="select" selected={@selected}
      status={&order_status/1}>
      <:col :let={{_id, o}} label="Pedido" class="mono">{o.number}</:col>
      <:col :let={{_id, o}} label="Cliente">
        {o.client}
        <.ctable_sub priority={2}>{o.issuer}</.ctable_sub>
      </:col>
      <:col :let={{_id, o}} label="Total" align="right">{o.total}</:col>
      <:foot><span>Mostrando 1–6 de 128</span></:foot>
    </.card_table>

It renders `LedgerUI.Components.Table.table/1` inside the card, so rows (list or stream), sorting,
selection and the other `row_*` attrs work as there. `variant="flat"` is the plain table of the
canvas dashboards (`lu-table flat`), in a card only when it has a `title`, `:top`, `:actions` or
`:foot`.

Columns leave by `priority` (1 to 4) when the table's own box is narrower than `breakpoints`
(`[1180, 960, 720, 520]` by default; between 2 and 5 strictly descending integers, else
`ArgumentError`). A `<.ctable_sub>` is a second line inside a cell that leaves by its own
`priority`, or shows only once the columns of `when_hidden` (`p1`..`p4`) have left.
`<:expand :let={row}>` is a full-width line under each row for which `row_expanded` is true.

## Row tooltip: `peek`

`peek` (`true` or `"cursor"`) shows, over a row, a tooltip that follows the cursor with the
columns that LEFT by `priority` at the current width (label + the same content as the cell), then
the optional `<:peek_extra :let={row}>` slot (`:peek` is the attribute, a slot cannot share its name):

    <.card_table id="orders" rows={@orders} peek row_panel={false}>
      <:col :let={o} label="Pedido">{o.number}</:col>
      <:col :let={o} label="Emissor" priority={2}>{o.issuer}</:col>
      <:col :let={o} label="Total" priority={1} align="right">{o.total}</:col>
      <:peek_extra :let={o}>Atualizado {o.updated_at}</:peek_extra>
    </.card_table>

It is read only (`role="tooltip"`, no pointer events), shows without delay and does not blink when
the cursor goes from one row to the next. A focused row (`tabindex="0"`) shows it too, under the
row, and the row gets `aria-describedby` while it is shown; Esc closes it. ONE hook (`LedgerUI.CardTable`)
and one tooltip element serve the whole table: the content of the columns that may leave is rendered
once per row in a hidden element of its first cell and the hook shows the ones whose cell is
`display: none` at that width (`getComputedStyle`), so the tooltip follows the container
queries without a request to the server. When nothing left and there is no `<:peek_extra>` the tooltip
does not appear. It adds, per row, a second copy of the columns that may leave.

## Click without a panel: `row_panel`, `on_row_click`

`row_panel` (default `true`) keeps the panel under the clicked row; `row_panel={false}` turns it off.
`on_row_click` makes a click on a row an event: a string (`phx-click` with the id of the row,
the key `on_select` uses, in `phx-value-id`, sent to `target`), a `%JS{}` or a function
`fn row -> JS | event end` (the row as `:col` receives it). The row gets `tabindex="0"` and Enter or
Space click it.

    <.card_table id="orders" rows={@orders} row_panel={false} on_row_click="open_order">
      ...
    </.card_table>

    def handle_event("open_order", %{"id" => id}, socket), do: ...

A click on a link or a button inside a row that has no `phx-click` of its own also sends the
event: give those a `phx-click` (or `JS.exec`) as with `Table`'s `row_click`.

## Columns chosen by the user: `columns_state`

`columns_state` (`%{order: [ids], hidden: [ids]}`, atom or string keys) takes the order and the
visibility of the columns from the app (see `card_table_columns/1`, the menu that edits it). A
`<:col id="...">` is reordered by `order` (ids not in it keep the order of the template, after
the ones that are), left out when in `hidden`, and its cut priority comes from its place: the
LAST visible column leaves first (priority 1), then the one before it (2)... up to the number of
`breakpoints` (the `priority` of the column is ignored). A column with `fixed` (or no `id`) keeps
its place, is never hidden and never leaves. Without `columns_state` but with an `id` on some `<:col>`, the default state applies (the order of
the template, nothing hidden) and the priority comes from the position all the same, so the table
cuts what `card_table_columns/1` says does not fit; an explicit `priority` on a column with `id`
is ignored. With no `id` on any column the columns are used as they are. The `:foot` and `:action` cells are not reordered.

The menu that edits that state is `card_table_columns/1` (a "Colunas" button and a popover); the
app keeps the choice, the kit only sends the event:

    <.card_table_columns id="orders-cols" for="orders" columns={@columns}
      on_change="columns_changed" on_reset="columns_reset" />

    def handle_event("columns_changed", %{"order" => order, "hidden" => hidden}, socket) do
      {:noreply, assign(socket, columns_state: %{order: order, hidden: hidden})}
    end

## Optimistic selection

With `on_select`/`on_select_all` a click on a row checkbox shows, in the browser and at once,
the checked box, the selected row (`aria-selected` and tint) and the header checkbox (checked
or indeterminate); the event still goes to the server with the same payload. A
`<.bulk_bar for="orders">` (the `id` of this `card_table`) shows its count and appears in the
same instant, through the `lu:selection` DOM event (see `LedgerUI.Components.Table` and
`LedgerUI.Components.BulkBar`). The server prevails: when its patch (or its answer without a
patch) arrives, its selection replaces the optimistic one. The diff of #70 is kept: the only
additions to the markup are the static `data-lu-select`/`data-lu-sel-class` of the table and
an `aria-selected` on each selectable row.

## Card layout, panel, copy, edit

  * Under the last breakpoint (`520` by default) rows with a column `role` (`head`, `status`,
    `title`, `value`) become two-line cards; `card` keeps a column in its own line, `truncate`,
    `width` shape the tracks, `<:action card={false}>` leaves the action cell out.
  * With `<:detail>` slots or columns with `priority`, a click on a row (rows variant) opens a
    panel under it (hook `LedgerUI.CardTable`, on the `<tbody>`); `panel_label` names it.
    `row_panel={false}` turns the panel off (see "Row tooltip" and "Click without a panel").
  * `copy` / `copy_label` / `copied_label` / `copy_show` / `copy_tip` on a column draw a copy button
    (same hook). A copy shows a toast with the value in bold (`ledger:toast`, as `clipboard/1`; the
    page needs a `toaster`): `copy_toast={false}` turns it off, `copy_toast_message="%s copiado"`
    sets the text, and both can be set on one column too.
  * A stream with `<:expand>` or a details panel renders one `<tbody>` per row (`row_groups`), so
    the detail rows follow their row on a reset, `at: 0` insert and delete (#24). Do not use
    `limit:` or a positive `at:` on that stream: the `<thead>` and the empty `<tbody>` are
    children of the `<table>` and count as items (see `Table`, "`limit:` and `at:` with a stream").
  * `row_editing` + `<:edit>` swap a row for an inline form; `row_action` drops the action of a
    row.

`status` paints an inset bar through `box-shadow` on the row (`data-status` carries the colour name).

The card, its heading (`text-sm font-semibold`, not upper-case), description, toolbar, selection strip and footer (separated by `border-b`/`border-t` hairlines) are styled here; the table inside (rows, cells,
breakpoints, details panel) is `LedgerUI.Components.Table`. `ctable_sub` hides itself with the same
container-query utilities (`Table.Layout`), from the `breakpoints` it is given.

## `<.card_table>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `rows` (required) | `:any` |  | A list or a `@streams.x` stream. |
| `row_id` | `:any` | `nil` |  |
| `row_item` | `:any` | `&Function.identity/1` |  |
| `row_key` | `:any` | `nil` |  |
| `row_attrs` | `:any` | `nil` | Function of the row returning extra `<tr>` attributes. |
| `status` | `:any` | `nil` | Function of the row returning a colour for the bar at its left, or `nil`. |
| `on_select` | `:any` | `nil` |  |
| `on_select_all` | `:any` | `nil` |  |
| `selected` | `:list` | `[]` |  |
| `all_selected` | `:boolean` | `nil` |  |
| `select_sync` | `:string` | `"server"` | `server`, `client` - `"client"`: the browser paints the selection of a stream from `selected`; see `Table.table/1`. |
| `select_all_label` | `:string` | `nil` |  |
| `select_label` | `:string` | `nil` |  |
| `panel_label` | `:string` | `nil` | The accessible name of the details panel. |
| `on_sort` | `:any` | `nil` |  |
| `sort_patch` | `:any` | `nil` | A function `(column, direction) -> path`: a sortable header is a `patch` link (see `Table.table/1`). |
| `sort_by` | `:string` | `nil` |  |
| `sort_dir` | `:string` | `"asc"` | `asc`, `desc` |
| `target` | `:any` | `nil` |  |
| `title` | `:string` | `nil` |  |
| `description` | `:string` | `nil` |  |
| `meta` | `:string` | `nil` | A small muted text right after the title. |
| `size` | `:string` | `"md"` | `md`, `canvas` - `canvas`: the Aurora canvas metric of the card (radius 20, no shadow, 52px header with a bottom border, title 14px weight 500, meta 12.5px, actions at -4px, footer `py-2.5` at 12.5px). Opt-in; `md` is unchanged. |
| `shape` | `:string` | `"rounded"` | `rounded`, `plain` - With `size="canvas"`, `plain` is the canvas radius without Aurora (14px). |
| `head` | `:string` | `nil` | `nil`, `default`, `compact`, `canvas` - The table header look (see `Table.table/1`). `nil`: `canvas` with `size="canvas"`, else `default`. |
| `bordered` | `:boolean` | `true` | `false` drops the card's own border, shadow and background. |
| `row_expanded` | `:any` | `nil` |  |
| `row_editing` | `:any` | `nil` | Function of the row; true shows the `<:edit>` slot in place of the cells. |
| `row_action` | `:any` | `nil` | Function of the row; false leaves out the content of its action cell. |
| `breakpoints` | `:list` | `[1180, 960, 720, 520]` | Widths (px) under which priority 1, 2, 3... leave, descending; the last is the card layout. |
| `on_viewport_top` | `:any` | `nil` | A stream only: infinite scroll upwards (`phx-viewport-top`); see `Table.table/1`. |
| `on_viewport_bottom` | `:any` | `nil` | A stream only: infinite scroll downwards (`phx-viewport-bottom`); see `Table.table/1`. |
| `body_class` | `:any` | `nil` | Classes of the `<tbody>`. |
| `row_groups` | `:boolean` | `nil` | One `<tbody>` per row (with its panel and `:expand` rows), so a stream moves them together. `nil` turns it on for a stream with `:expand`/`row_expanded` or a details panel; `false` keeps the single `<tbody>`. See `Table`. |
| `variant` | `:string` | `"rows"` | `rows`, `flat` |
| `peek` | `:any` | `false` | `true` or `"cursor"`: a tooltip that follows the cursor over a row with the columns that left by priority, plus the `:peek_extra` slot. |
| `row_panel` | `:boolean` | `true` | `false` turns off the panel under the clicked row (the `:detail` slots and the columns that left). |
| `on_row_click` | `:any` | `nil` | A click (and Enter / Space) on a row: an event name (with `phx-value-id`, sent to `target`), a `%JS{}` or a function of the row returning either. |
| `columns_state` | `:any` | `nil` | `%{order: [ids], hidden: [ids]}`: reorders the `:col`s by `id`, leaves the hidden ones out and takes the cut priority from the place (the last leaves first). |
| `copy_toast` | `:boolean` | `true` | A toast (event `ledger:toast` on the page's `toaster`) with the copied value in bold after a `copy` column copies. `false` turns it off; a column's own `copy_toast` wins. Not shown while `loading` or with an `error` (no rows then). |
| `copy_toast_message` | `:string` | `nil` | The toast text, `%s` is the copied value (`"%s copiado"`). Default: `"%s · <copied_label>"`. |
| `selection_label` | `:string` | `nil` | The text after the count in the `:selection` badge, for one selected. |
| `selection_label_plural` | `:string` | `nil` | Same, for several (`selection_label` when nil). |
| `selection_badge` | `:boolean` | `true` | `false` leaves the count badge out of the `:selection` strip (the slot draws all of it). |
| `loading` | `:boolean` | `false` | Skeleton lines (`loading_rows`, with the columns) in place of the rows. |
| `loading_rows` | `:integer` | `5` |  |
| `loading_label` | `:string` | `nil` |  |
| `error` | `:string` | `nil` | A message: shows the error state in place of the rows (wins over `loading`). |
| `on_retry` | `:any` | `nil` | Event name or `JS` of the retry button of the error state. |
| `retry_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - attrs: `priority`, `card` - The last cell of every row (a menu button); receives the row.
- `<:actions>` - Buttons at the right of the heading.
- `<:col>` (required) - attrs: `label`, `width`, `priority`, `role`, `align`, `num`, `truncate`, `grow`, `wrap`, `min`, `class`, `sort_key`, `copy`, `copy_label`, `copied_label`, `copy_show`, `card`, `copy_tip`, `style`, `copy_toast`, `copy_toast_message`, `id`, `fixed` - A column; receives the row (after `row_item`).
- `<:detail>` - attrs: `label` - A line of the details panel that opens when a row is clicked.
- `<:edit>` - Inline form in place of the cells of a row being edited.
- `<:empty>` - Shown when there are no rows. Receives `%{id, rows, selected, title}`.
- `<:expand>` - A full-width line under a row (see `row_expanded`); receives the row.
- `<:foot>` - A line inside the card under the rows. Receives `%{id, rows, selected, title}`.
- `<:peek_extra>` - With `peek`: a line of the row tooltip after the columns that left; receives the row.
- `<:selection>` - A strip under the toolbar, only while something is selected, with the `accent-soft` fill and no border. Receives `%{count, selected}`; the count badge is drawn before it.
- `<:toolbar>` - A strip inside the card, between the heading and the table (search, filters, export), with a hairline under it.
- `<:top>` - With `variant="flat"`, what heads the card instead of the title (tabs).

## `<.card_table_columns>`

The "Colunas" menu of a `card_table`: a button that opens a popover with the numbered list of the
columns. Each one has a switch (shows or hides it) and a handle (`⋮⋮`) to drag it, or Alt + Up /
Down on the keyboard; a `fixed?` column has no switch or handle and says "fixa". The order is the
cut priority: the last column that is on leaves first.

The header "Cabem N de M nesta largura (W px)" and the divider "Não cabem nesta largura" are
worked out in the browser (hook `LedgerUI.CardTableColumns`) from the width of the table `for` and
the `breakpoints`, in the same way the table cuts its columns, and follow the width as it
changes. A switch or a move sends `on_change` with `%{"order" => ids, "hidden" => ids}` (the whole
state, as `card_table/1` takes it in `columns_state`) and updates the list at once; the app keeps
the choice and sends the columns back. "Restore default" is `on_reset` (the app clears its state).

    <.card_table_columns id="orders-cols" for="orders" columns={@columns}
      on_change="columns_changed" on_reset="columns_reset" />

    # @columns: [%{id: "number", label: "Pedido", fixed?: true, visible?: true}, ...]

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `for` (required) | `:string` |  | The `id` of the `card_table` whose width is measured. |
| `columns` (required) | `:list` |  | The columns in their current order: maps `%{id, label, fixed?, visible?}` (`fixed?` default false, `visible?` default true). |
| `on_change` (required) | `:any` |  | Event name sent with `%{"order" => [ids], "hidden" => [ids]}` (to `target`) when a column is switched or moved. |
| `on_reset` | `:any` | `nil` | Event name or `JS` of the "Restore default" button; without it the button is left out. |
| `target` | `:any` | `nil` |  |
| `breakpoints` | `:list` | `[1180, 960, 720, 520]` | The `breakpoints` of the `card_table`: with the width of its container they say how many columns fit. |
| `label` | `:string` | `nil` | The text of the button (default: "Columns"). |
| `placement` | `:string` | `"bottom-end"` |  |
| `width` | `:string` | `"320px"` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.ctable_sub>`

A second line inside a `card_table` cell (12px, faint) that leaves by its own `priority`; or,
with `when_hidden="p2"`, shows only once the columns of priority 2 have left.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `priority` | `:integer` | `nil` | 1 to 4: leaves where the columns of that priority leave. |
| `when_hidden` | `:string` | `nil` | `nil`, `p1`, `p2`, `p3`, `p4` |
| `breakpoints` | `:list` | `[1180, 960, 720]` | The widths of the table's priorities 1, 2, 3...: the `breakpoints` of the `card_table` without its last (card) width. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/card_table.ex`
- Tests:
  - `test/ledger_ui/components/card_table_columns_test.exs`
  - `test/ledger_ui/components/card_table_focus_test.exs`
  - `test/ledger_ui/components/card_table_test.exs`
  - `test/ledger_ui/components/table_row_groups_test.exs`
  - `test/ledger_ui/wrap_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/card_table_columns.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
