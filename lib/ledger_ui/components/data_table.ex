defmodule LedgerUI.Components.DataTable do
  @moduledoc """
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
  `LedgerUI.Components.Table.table/1`, which renders the table.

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
        id="deals" rows={@deals} row_id={&"deal-\#{&1.id}"} row_key={& &1.id}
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
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Button
  alias LedgerUI.Components.Table
  alias LedgerUI.Components.Tabs
  alias LedgerUI.Components.Typography

  @tray "flex min-w-0 flex-col overflow-hidden rounded-[18px] border border-line bg-panel shadow-xs"
  @bar "flex min-h-12 items-center gap-2.5 border-b border-line px-4 py-3"
  @row "flex flex-wrap items-center gap-2.5"
  @title "inline-flex items-center gap-2 font-display text-sm leading-5 font-semibold text-ink"
  @footer "flex items-center gap-2 border-t border-line px-4 py-3 text-[13px] text-muted"

  # the pager `lu-pg2`: a page, the current page and the arrow of each look
  @pg_page "grid h-[26px] min-w-[26px] place-items-center px-1.5 text-ink-2 text-[12px]"
  @pg_look %{
    "rounded" => %{
      page: "rounded-md",
      on:
        "bg-panel font-semibold text-ink shadow-[0_0_0_1px_var(--lu-line-strong),var(--lu-shadow-xs)]",
      arrow: "rounded-md"
    },
    "pill" => %{
      page: "rounded-full",
      on: "bg-accent-600 font-semibold text-accent-foreground",
      arrow: "rounded-full"
    },
    "circle" => %{
      page: "rounded-md",
      on: "bg-ink font-semibold text-on-inverse",
      arrow: "rounded-full"
    },
    "canvas" => %{
      page: "rounded-md",
      on: "bg-ink font-semibold text-on-inverse",
      arrow: "rounded-full"
    }
  }

  # the pager `lu-pages`: buttons
  @pages_btn "inline-grid h-8 min-w-8 cursor-pointer place-items-center rounded-md border-0 bg-transparent px-2 text-[13.5px] text-ink-2 tabular-nums hover:bg-hover"
  @pages_on "bg-panel font-semibold text-ink shadow-[0_0_0_1px_var(--lu-line-strong),var(--lu-shadow-xs)] hover:bg-panel"

  # -- data_table -------------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :rows, :any, required: true, doc: "The rows of the current page, a list or a stream."
  attr :variant, :string, default: "advanced", values: ~w(advanced grid)
  attr :body, :string, default: "wrap", values: ~w(wrap card)

  attr :row_variant, :string,
    default: nil,
    values: [nil, "inset", "boxed"],
    doc:
      "The look of the rows (`variant` of `table/1`; `variant` here is advanced/grid). `inset`: the row lines and the hover fill stop 1rem short of the panel edges. `boxed`: every row is a card. `nil` is the table as always; it replaces `variant=\"grid\"`'s cell lines when given."

  attr :row_id, :any, default: nil
  attr :row_key, :any, default: nil
  attr :row_item, :any, default: &Function.identity/1
  attr :row_click, :any, default: nil
  attr :row_class, :any, default: nil
  attr :row_attrs, :any, default: nil
  attr :hoverable, :boolean, default: nil
  attr :search, :string, default: ""
  attr :search_placeholder, :string, default: nil
  attr :on_search, :any, default: nil
  attr :sort_by, :string, default: nil
  attr :sort_dir, :string, default: "asc", values: ~w(asc desc)
  attr :on_sort, :any, default: nil

  attr :sort_patch, :any,
    default: nil,
    doc:
      "A function `(column, direction) -> path`: a sortable header is a `patch` link (see `Table.table/1`)."

  attr :page, :integer, default: 1
  attr :page_size, :integer, default: 10
  attr :total, :integer, default: nil
  attr :on_page, :any, default: nil
  attr :page_path, :any, default: nil
  attr :footer, :boolean, default: true
  attr :compact, :boolean, default: false

  attr :head, :string,
    default: "default",
    values: ~w(default compact canvas),
    doc: "The table header look (see `Table.table/1`)."

  attr :sticky_header, :boolean, default: false

  attr :scroll_label, :string,
    default: nil,
    doc:
      "Makes the scrolling box of the table a focusable `region` with this accessible name, so the keyboard can scroll it. Off by default: give it to a table that can be wider or taller than its box. See `Table.table/1`."

  attr :on_viewport_top, :any,
    default: nil,
    doc: "A stream only: infinite scroll upwards (`phx-viewport-top`); see `Table.table/1`."

  attr :on_viewport_bottom, :any,
    default: nil,
    doc: "A stream only: infinite scroll downwards (`phx-viewport-bottom`); see `Table.table/1`."

  attr :peek, :boolean, default: false
  attr :peek_label, :string, default: nil
  attr :sort_label, :string, default: nil
  attr :row_label, :any, default: nil
  attr :headless, :boolean, default: false
  attr :borderless, :boolean, default: false
  attr :page_sizes, :list, default: []
  attr :on_page_size, :any, default: nil

  attr :pager, :string,
    default: "rounded",
    values: ~w(rounded pill circle canvas pages compact),
    doc:
      "The pager look: `rounded`, `pill`, `circle`, `canvas` (plain), `pages` (buttons) or `compact` (the summary \"16 of 128 records\" and `Previous 1 / 8 Next`)."

  attr :views, :list,
    default: [],
    doc:
      "Saved views as tabs above the table: `[%{id: \"all\", label: \"All records\", icon: \"list\"}]` (`icon` is optional)."

  attr :view, :string, default: nil, doc: "The id of the current view."
  attr :on_view, :any, default: nil, doc: "Event for a view tab, sent with `%{\"value\" => id}`."

  attr :on_view_add, :any,
    default: nil,
    doc: "Adds the \"+\" tab after the views; it sends this event and does not select itself."

  attr :view_add_label, :string, default: nil

  attr :tools, :list,
    default: [],
    doc:
      "The text buttons at the right of the views row: any of `\"filter\"`, `\"order\"`, `\"export\"`, in the order given."

  attr :on_tool, :any, default: nil, doc: "Event of a tool, sent with `%{\"tool\" => name}`."

  attr :dividers, :boolean,
    default: false,
    doc: "Thin vertical rules in `line`, 40px rows, 12px of side padding (the records table)."

  attr :reorder, :boolean,
    default: false,
    doc:
      "A drag handle on every row (needs `on_select` for its place at the left of the checkbox) and the `LedgerUI.DataTableReorder` hook."

  attr :on_reorder, :any,
    default: nil,
    doc: "Sent on a drop with `%{\"id\" => id, \"before\" => id or \"\", \"index\" => n}`."

  attr :reorder_label, :string, default: nil

  attr :presence, :boolean,
    default: false,
    doc: "The cells are `relative`, for `data_table_presence/1` to outline them."

  attr :pager_siblings, :integer, default: 1
  attr :pager_arrows, :boolean, default: true
  attr :loading, :boolean, default: false
  attr :loading_rows, :integer, default: 3
  attr :show_label, :string, default: nil
  attr :entries_label, :string, default: nil
  attr :prev_label, :string, default: nil
  attr :next_label, :string, default: nil
  attr :page_label, :string, default: nil
  attr :filter_label, :string, default: nil

  attr :summary_label, :string,
    default: nil,
    doc: "Summary text with `%{from}`, `%{to}` and `%{total}`."

  attr :select_all_label, :string, default: nil
  attr :select_label, :string, default: nil
  attr :selected, :list, default: []
  attr :all_selected, :boolean, default: nil

  attr :select_sync, :string,
    default: "server",
    values: ~w(server client),
    doc:
      "`\"client\"`: the browser paints the selection of a stream from `selected`; see `Table.table/1`."

  attr :on_select, :any, default: nil
  attr :on_select_all, :any, default: nil
  attr :expand_label, :string, default: nil
  attr :target, :any, default: nil
  attr :class, :any, default: nil
  attr :wrapper_class, :any, default: nil
  attr :select_attrs, :any, default: nil
  attr :body_class, :any, default: nil

  attr :row_groups, :boolean,
    default: nil,
    doc:
      "One `<tbody>` per row, so the `:expand` rows of a stream move with their row; on by itself for a stream with `:expand`. See `Table`."

  attr :rest, :global

  slot :action
  slot :actions, doc: "Buttons at the right of the title bar."

  slot :col, required: true do
    attr :label, :string
    attr :class, :any
    attr :head_class, :any
    attr :align, :string, values: ~w(left center right)

    attr :num, :any,
      doc: "A numeric column: `true` (right, tabular, sans, `ink-2`) or `\"strong\"`."

    attr :sort_key, :string
    attr :priority, :integer
    attr :style, :string
    attr :icon, :string, doc: "The type icon of the column, before its label in the header."
    attr :grow, :integer
    attr :wrap, :string, values: ~w(auto never truncate)
    attr :min, :string
  end

  slot :empty
  slot :expand

  slot :header, doc: "A free area above the views and the table (title, avatars, share)."

  slot :filters,
    doc: "A filter panel the title bar's filter button opens. Receives the `JS` that toggles it."

  slot :foot do
    attr :class, :any
    attr :align, :string
    attr :colspan, :any
    attr :priority, :integer
  end

  slot :summary, doc: "Replaces the summary text; receives `%{first: n, last: n, total: n}`."
  slot :title, doc: "The `advanced` heading."
  slot :toolbar, doc: "A row above the table, written by hand."
  slot :bulk, doc: "Rendered under the table (a `bulk_bar`)."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def data_table(assigns) do
    changed0 = Map.get(assigns, :__changed__)

    assigns =
      I18n.texts(assigns,
        peek_label: "data_table.peek",
        show_label: "data_table.show",
        entries_label: "data_table.entries",
        prev_label: "pagination.prev",
        next_label: "pagination.next",
        page_label: "pagination.page",
        filter_label: "data_table.filter",
        view_add_label: "data_table.view_add",
        reorder_label: "data_table.reorder",
        select_all_label: "table.select_all",
        select_label: "table.select_row"
      )

    total = assigns.total || total_of(assigns.rows)

    # a `page_size` under 1 would divide by zero: it counts as 1 here (the attribute is shown as given)
    size = max(assigns.page_size, 1)
    pages = max(ceil_div(total, size), 1)
    first = if total == 0, do: 0, else: (assigns.page - 1) * size + 1
    last = min(assigns.page * size, total)
    footer? = assigns.footer and (assigns.on_page != nil or assigns.page_path != nil)
    search? = assigns.on_search != nil or assigns.search_placeholder != nil
    views? = assigns.views != []

    bar? =
      assigns.title != [] or (search? and not views?) or assigns.filters != [] or
        assigns.actions != []

    toggle = JS.toggle(to: "#" <> assigns.id <> "-filters")

    assigns =
      assigns
      |> assign(:total_n, total)
      |> assign(:pages, pages)
      |> assign(:first, first)
      |> assign(:last, last)
      |> assign(:footer?, footer?)
      |> assign(:search?, search?)
      |> assign(:views?, views?)
      |> assign(:bar?, bar?)
      |> assign(:cols, head_icons(assigns.col))
      |> assign(:root_class, [@tray, root_class(assigns), assigns.class])
      |> assign(:reorder_hook, assigns.reorder and assigns.on_reorder != nil)
      |> assign(:row_attrs_fn, row_attrs_fn(assigns))
      |> assign(:select_attrs_fn, select_attrs_fn(assigns))
      |> assign(:grid?, assigns.variant == "grid")
      |> assign(:toggle, toggle)
      |> assign(:summary_text, summary_text(assigns, first, last, total))
      |> assign(:pager_shape, assigns.pager)
      |> assign(:tray, @tray)
      |> assign(:bar_class, @bar)
      |> assign(:line_class, @row)
      |> assign(:title_class, @title)
      |> assign(:footer_class, @footer)

    # What this component derives is assigned from scratch on every call: `settle/3` drops from
    # `__changed__` what the call did not touch the sources of (#89). `summary_text` reads the
    # process locale when `locale` is not given, so it is not listed and goes with every call.
    assigns =
      settle(assigns, changed0,
        total_n: [:total, :rows],
        pages: [:total, :rows, :page_size],
        first: [:total, :rows, :page, :page_size],
        last: [:total, :rows, :page, :page_size],
        footer?: [:footer, :on_page, :page_path],
        search?: [:on_search, :search_placeholder],
        views?: [:views],
        bar?: [:title, :search?, :views?, :filters, :actions],
        cols: [:col],
        root_class: [:class, :dividers, :presence, :reorder],
        reorder_hook: [:reorder, :on_reorder],
        row_attrs_fn: [:reorder, :row_attrs, :row_key, :row_id, :row_item],
        select_attrs_fn: [:reorder, :select_attrs, :reorder_label],
        grid?: [:variant],
        toggle: [:id],
        pager_shape: [:pager],
        tray: [],
        bar_class: [],
        line_class: [],
        title_class: [],
        footer_class: []
      )

    ~H"""
    <div
      id={@id}
      class={@root_class}
      data-part="data-table"
      phx-hook={@reorder_hook && "LedgerUI.DataTableReorder"}
      data-event={@reorder_hook && @on_reorder}
      data-target={@reorder_hook && @target}
      {@rest}
    >
      <div :if={@header != []} data-part="data-table-head" class="px-4 pt-4 pb-3">
        {render_slot(@header)}
      </div>
      <div :if={@views?} data-part="data-table-views" class="px-4">
        <Tabs.tabs
          id={@id <> "-views"}
          variant="underline"
          selected={@view}
          on_change={@on_view}
          target={@target}
        >
          <:tab :for={v <- @views} name={v.id}>
            <.icon :if={v[:icon]} name={v.icon} /> {v.label}
          </:tab>
          <:tab
            :if={@on_view_add}
            name="__add"
            role={nil}
            title={@view_add_label}
            phx-click={@on_view_add}
            phx-target={@target}
          >
            <.icon name="plus" />
          </:tab>
          <:trailing>
            <Button.button
              :for={tool <- @tools}
              variant="ghost"
              size="sm"
              data-tool={tool}
              phx-click={@on_tool}
              phx-value-tool={tool}
              phx-target={@target}
            >
              {tool_label(tool, @filter_label, @locale)}
            </Button.button>
            <.table_search
              :if={@search?}
              locale={@locale}
              id={@id}
              value={@search}
              on_search={@on_search}
              target={@target}
              placeholder={@search_placeholder}
              width="180px"
            />
          </:trailing>
        </Tabs.tabs>
      </div>
      <div
        :if={@toolbar != []}
        data-part="data-table-toolbar"
        class={[@line_class, "border-b border-line px-4 py-2.5"]}
      >
        {render_slot(@toolbar)}
      </div>
      <div :if={@bar? and not @grid?} data-part="data-table-header" class={@bar_class}>
        <span :if={@title != []} data-part="data-table-title" class={@title_class}>{render_slot(
          @title
        )}</span>
        <div data-part="data-table-actions" class="ml-auto flex items-center gap-1.5">
          <.table_search
            :if={@search? and not @views?}
            locale={@locale}
            id={@id}
            value={@search}
            on_search={@on_search}
            target={@target}
            placeholder={@search_placeholder}
          />
          <Button.button :if={@filters != []} canvas size="sm" phx-click={@toggle}>
            <.icon name="filter" size="md" />{@filter_label}
          </Button.button>
          {render_slot(@actions)}
        </div>
      </div>
      <div
        :if={@bar? and @grid?}
        data-part="data-table-header"
        class={[@line_class, "justify-end border-b border-line px-4 py-2.5"]}
      >
        <.table_search
          :if={@search? and not @views?}
          locale={@locale}
          id={@id}
          value={@search}
          on_search={@on_search}
          target={@target}
          placeholder={@search_placeholder}
        />
        {render_slot(@actions)}
      </div>
      <div
        :if={@filters != []}
        id={@id <> "-filters"}
        data-part="data-table-filters"
        class="hidden border-b border-line px-4 py-2.5"
      >
        {render_slot(@filters, @toggle)}
      </div>
      <.body_frame
        card?={@body == "card"}
        page_scroll?={page_scroll?(@rows, @on_viewport_top, @on_viewport_bottom, @wrapper_class)}
      >
        <.data_table_body
          locale={@locale}
          id={@id}
          rows={@rows}
          row_id={@row_id}
          row_key={@row_key}
          row_item={@row_item}
          row_click={@row_click}
          row_class={@row_class}
          row_attrs={@row_attrs_fn}
          hoverable={@hoverable}
          sort_by={@sort_by}
          sort_dir={@sort_dir}
          on_sort={@on_sort}
          sort_patch={@sort_patch}
          selected={@selected}
          all_selected={@all_selected}
          select_sync={@select_sync}
          on_select={@on_select}
          on_select_all={@on_select_all}
          compact={@compact}
          head={@head}
          headless={@headless}
          borderless={@borderless}
          sticky_header={@sticky_header}
          scroll_label={@scroll_label}
          on_viewport_top={@on_viewport_top}
          on_viewport_bottom={@on_viewport_bottom}
          sort_label={@sort_label}
          row_label={@row_label}
          select_all_label={@select_all_label}
          select_label={@select_label}
          expand_label={@expand_label}
          peek={@peek}
          peek_label={@peek_label}
          target={@target}
          wrapper_class={@wrapper_class}
          select_attrs={@select_attrs_fn}
          row_groups={@row_groups}
          body_class={@body_class}
          loading={@loading}
          loading_rows={@loading_rows}
          variant={@variant}
          row_variant={@row_variant}
          col={@cols}
          action={@action}
          empty={@empty}
          expand={@expand}
          foot={@foot}
          wrapper={@body != "card"}
        />
      </.body_frame>
      {render_slot(@bulk)}
      <div :if={@footer?} data-part="data-table-footer" class={@footer_class}>
        <span :if={@summary == []}>{@summary_text}</span>
        <span :if={@summary != []}>
          {render_slot(@summary, %{first: @first, last: @last, total: @total_n})}
        </span>
        <span data-part="data-table-spacer" class="min-w-0 flex-1"></span>
        <form
          :if={@page_sizes != [] and @on_page_size}
          id={@id <> "-page-size"}
          phx-change={@on_page_size}
          phx-target={@target}
        >
          <label data-part="data-table-size" class="text-xs leading-4 text-muted">
            {@show_label}
            <select
              data-part="data-table-size-select"
              name="page_size"
              class="h-8 rounded-md border border-line-strong bg-panel px-2.5 text-ink"
            >
              <option :for={n <- @page_sizes} value={n} selected={n == @page_size}>{n}</option>
            </select>
            {@entries_label}
          </label>
        </form>
        <.data_table_pager
          locale={@locale}
          page={@page}
          pages={@pages}
          shape={@pager_shape}
          on_page={@on_page}
          page_path={@page_path}
          target={@target}
          page_label={@page_label}
          prev_label={@prev_label}
          next_label={@next_label}
          siblings={@pager_siblings}
          arrows={@pager_arrows}
        />
      </div>
    </div>
    """
  end

  # `on_viewport_*` on a stream and no height or overflow in `wrapper_class` (`Table.page_scroll?/1`):
  # the page scrolls, so the box of the `card` body must not be the scroll container the LiveView
  # listens to (#101).
  defp page_scroll?(rows, top, bottom, wrapper_class) do
    match?(%Phoenix.LiveView.LiveStream{}, rows) and (top != nil or bottom != nil) and
      Table.page_scroll?(wrapper_class)
  end

  # The box around the table of the `card` body (no border: the table touches the card).
  attr :card?, :boolean, required: true
  attr :page_scroll?, :boolean, required: true
  slot :inner_block, required: true

  defp body_frame(assigns) do
    ~H"""
    <div
      :if={@card?}
      data-part="data-table-body"
      class={
        if @page_scroll?,
          do: "relative min-w-0 flex-1 overflow-x-auto overflow-y-clip bg-panel p-0",
          else: "relative min-w-0 flex-1 overflow-auto bg-panel p-0"
      }
    >
      {render_slot(@inner_block)}
    </div>
    <%= if !@card? do %>
      {render_slot(@inner_block)}
    <% end %>
    """
  end

  # The table, with the data table's slots forwarded to `Table.table/1`. It gets its attributes one
  # by one (not a spread of all the assigns): spreading every assign made the LiveView send all the
  # rows again on every render of the data table (a new `search` or `page` would do it), and building
  # the slots map in the function body marked it as changed every time. The slots go through as the
  # original entries: re-wrapping each `:col` in a new closure over `assigns` made the flat size of
  # the state grow per layer of slot forwarding (#23).
  #
  # `Table.table/1` is called as a function, with the `__changed__` of this component (see
  # `table_changed/1`): in a `<Table.table ... {%{col: ...}}>` call (a map of slots) the engine
  # hands it `__changed__: nil` (everything changed), and a changed row or a new selection would
  # send the whole table again (#89; the same as `card_table`, #70, #86).
  defp data_table_body(assigns) do
    ~H"""
    <%= if @loading do %>
      <Table.table_skeleton
        locale={@locale}
        id={@id <> "-table"}
        rows={@loading_rows}
        columns={Enum.map(@col, &(&1[:label] || ""))}
        variant={if(@variant == "grid", do: "grid")}
        compact={@compact}
        headless={@headless}
      />
    <% else %>
      {Table.table(table_assigns(assigns))}
    <% end %>
    """
  end

  defp table_assigns(a) do
    %{
      __changed__: table_changed(Map.get(a, :__changed__)),
      locale: a.locale,
      id: a.id <> "-table",
      rows: a.rows,
      wrapper: a.wrapper,
      bleed: true,
      row_id: a.row_id,
      row_key: a.row_key,
      row_item: a.row_item,
      row_click: a.row_click,
      row_class: a.row_class,
      row_attrs: a.row_attrs,
      variant: a.row_variant || if(a.variant == "grid", do: "grid"),
      hoverable: a.hoverable,
      sort_by: a.sort_by,
      sort_dir: a.sort_dir,
      on_sort: a.on_sort,
      sort_patch: a.sort_patch,
      selected: a.selected,
      all_selected: a.all_selected,
      select_sync: a.select_sync,
      on_select: a.on_select,
      on_select_all: a.on_select_all,
      compact: a.compact,
      head: a.head,
      headless: a.headless,
      borderless: a.borderless,
      sticky_header: a.sticky_header,
      scroll_label: a.scroll_label,
      on_viewport_top: a.on_viewport_top,
      on_viewport_bottom: a.on_viewport_bottom,
      sort_label: a.sort_label,
      row_label: a.row_label,
      select_all_label: a.select_all_label,
      select_label: a.select_label,
      expand_label: a.expand_label,
      peek: a.peek,
      peek_label: a.peek_label,
      target: a.target,
      wrapper_class: a.wrapper_class,
      select_attrs: a.select_attrs,
      body_class: a.body_class,
      row_groups: a.row_groups,
      col: a.col,
      action: a.action,
      empty: a.empty,
      expand: a.expand,
      foot: a.foot
    }
  end

  # What `Table.table/1` gets as changed: the keys this component got as changed, under the same
  # names (every attr goes through as itself; `id` and `variant` come from the one of the same
  # name). `loading` and `loading_rows` never reach the table. No `__changed__` (the first render,
  # a static render) means everything changed (`nil`).
  defp table_changed(%{} = changed) do
    changed = Map.drop(changed, [:loading, :loading_rows])
    if Map.has_key?(changed, :row_variant), do: Map.put(changed, :variant, true), else: changed
  end

  defp table_changed(_), do: nil

  defp total_of(rows) when is_list(rows), do: length(rows)
  defp total_of(_), do: 0

  defp ceil_div(a, b), do: div(a + b - 1, b)

  defp summary_text(%{summary_label: nil, pager: "compact"} = a, first, last, total) do
    shown = max(last - first + 1, 0)

    case length(a.selected) do
      0 ->
        I18n.t("data_table.summary_of", a.locale, shown: shown, total: total)

      1 ->
        I18n.t("data_table.summary_selected_one", a.locale, shown: shown, total: total)

      n ->
        I18n.t("data_table.summary_selected", a.locale, selected: n, shown: shown, total: total)
    end
  end

  defp summary_text(%{summary_label: nil, variant: "grid"} = a, first, last, total),
    do: I18n.t("data_table.summary_grid", a.locale, from: first, to: last, total: total)

  defp summary_text(%{summary_label: nil} = a, first, last, total),
    do: I18n.t("data_table.summary", a.locale, from: first, to: last, total: total)

  defp summary_text(%{summary_label: label}, first, last, total) do
    label
    |> String.replace("%{from}", to_string(first))
    |> String.replace("%{to}", to_string(last))
    |> String.replace("%{total}", to_string(total))
  end

  # -- records table: header icons, rules, drag handle ------------------------------------------

  # `Table.table/1` draws a header as the `label` of its column, in `{}`: a label that is
  # `{:safe, iodata}` keeps its markup, so the type icon of a column (`icon`) goes there. Columns
  # without an icon are not touched; a table without any icon keeps the very list it was given.
  defp head_icons(cols) do
    if Enum.any?(cols, & &1[:icon]), do: Enum.map(cols, &head_icon/1), else: cols
  end

  defp head_icon(%{icon: icon} = col) when is_binary(icon) do
    html = Phoenix.HTML.Safe.to_iodata(head_label(%{icon: icon, label: col[:label]}))
    Map.put(col, :label, {:safe, html})
  end

  defp head_icon(col), do: col

  defp head_label(assigns) do
    ~H"""
    <span data-part="data-table-type" class="inline-flex items-center gap-1.5"><.icon
      name={@icon}
      size="sm"
      class="text-subtle"
    />{@label}</span>
    """
  end

  # the look of the records table, as selectors on the card (the table is inside it)
  @dividers "[&_table]:[--tbr:1px_solid_var(--lu-line)] [&_table]:[--tpx:12px] [&_th]:h-10 [&_td]:h-10 [&_table>tbody>tr>td:first-child]:pl-3 [&_table>thead>tr>th:first-child]:pl-3"
  @reorder_pad "[&_table>tbody>tr>td:first-child]:pl-7 [&_table>thead>tr>th:first-child]:pl-7"

  defp root_class(a) do
    [
      a.dividers && @dividers,
      a.reorder && @reorder_pad,
      a.presence && "[&_tbody_td]:relative"
    ]
  end

  # a row that is dragged (`LedgerUI.DataTableReorder`): `data-id`, the drop line and the dimming
  @row_reorder "data-[dragging]:opacity-50 [&[data-drop=before]>td]:shadow-[inset_0_2px_0_0_var(--lu-accent-500)] [&[data-drop=after]>td]:shadow-[inset_0_-2px_0_0_var(--lu-accent-500)]"

  defp row_attrs_fn(%{reorder: true} = a) do
    fn item ->
      base = if a.row_attrs, do: Map.new(a.row_attrs.(item)), else: %{}
      key = if a.row_key, do: a.row_key.(item), else: is_map(item) && Map.get(item, :id)

      base
      |> Map.put(:"data-id", key && to_string(key))
      |> Map.put(:class, cx([@row_reorder, base[:class]]))
    end
  end

  defp row_attrs_fn(a), do: a.row_attrs

  # The handle is the `::before` of the checkbox label: six dots at its left, shown when the row is
  # hovered or selected. A press on it (the label, not the box) starts the drag.
  @grip "relative before:absolute before:top-1/2 before:-left-[22px] before:h-3.5 before:w-[9px] before:-translate-y-1/2 before:cursor-grab before:opacity-0 before:content-[''] before:bg-[radial-gradient(circle,var(--lu-subtle)_1.1px,transparent_1.7px)] before:[background-size:4.5px_4.7px] [tr:hover_&]:before:opacity-100 [tr[aria-selected=true]_&]:before:opacity-100"

  defp select_attrs_fn(%{reorder: true} = a) do
    fn item ->
      base = if a.select_attrs, do: Map.new(a.select_attrs.(item) || %{}), else: %{}

      base
      |> Map.put(:class, cx([@grip, base[:class]]))
      |> Map.put(:"data-lu-grip", "")
      |> Map.put(:title, a.reorder_label)
    end
  end

  defp select_attrs_fn(a), do: a.select_attrs

  defp tool_label("filter", filter, _locale), do: filter
  defp tool_label("order", _filter, locale), do: I18n.t("data_table.tool_order", locale)
  defp tool_label("export", _filter, locale), do: I18n.t("data_table.tool_export", locale)
  defp tool_label(other, _filter, _locale), do: other

  # -- presence ---------------------------------------------------------------------------------

  @presence_outline %{
    "blue" => "border-tone-blue-solid",
    "green" => "border-tone-green-solid",
    "yellow" => "border-tone-yellow-solid",
    "orange" => "border-tone-orange-solid",
    "violet" => "border-tone-violet-solid",
    "cyan" => "border-tone-cyan-solid",
    "red" => "border-tone-red-solid",
    "gray" => "border-tone-gray-solid"
  }

  @presence_tag %{
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid"
  }

  attr :name, :string, required: true, doc: "The person, on the tag."

  attr :tone, :string,
    default: "blue",
    values: ~w(blue green yellow orange violet cyan red gray),
    doc: "The colour of the person (the `solid` of the tone)."

  attr :class, :any, default: nil
  attr :rest, :global

  @doc """
  Presence in a cell: a 2px outline in the colour of the person over the cell, with their name on a
  tag above its top left corner. Put it inside the cell (`:col`); the cell must be `relative` (give
  `presence` to `data_table/1`, or `class="relative"` to the column).

      <:col :let={d} label="Stage">
        {d.stage}<.data_table_presence :if={d.cursor} name="Rara" tone="violet" />
      </:col>
  """
  def data_table_presence(assigns) do
    assigns =
      assigns
      |> assign(:presence_outline, @presence_outline)
      |> assign(:presence_tag, @presence_tag)

    ~H"""
    <span
      data-part="data-table-presence"
      class={[
        "pointer-events-none absolute -inset-px z-10 border-2 border-solid",
        @presence_outline[@tone],
        @class
      ]}
      {@rest}
    >
      <b class={[
        "absolute -top-[18px] -left-0.5 rounded-[4px] px-[5px] py-px text-[10.5px] leading-[1.4] font-medium whitespace-nowrap text-white",
        @presence_tag[@tone]
      ]}>{@name}</b>
    </span>
    """
  end

  # -- pager ------------------------------------------------------------------------------------

  attr :page, :integer, required: true
  attr :pages, :integer, required: true, doc: "How many pages there are."

  attr :shape, :string,
    default: "rounded",
    values: ~w(rounded pill circle canvas pages compact)

  attr :on_page, :any, default: nil, doc: "Event or `%JS{}` sent with `%{\"page\" => \"3\"}`."

  attr :page_path, :any,
    default: nil,
    doc: "Function of a page number returning a path (patch links)."

  attr :target, :any, default: nil
  attr :page_label, :string, default: nil
  attr :prev_label, :string, default: nil
  attr :next_label, :string, default: nil
  attr :siblings, :integer, default: 1
  attr :arrows, :boolean, default: true
  attr :class, :any, default: nil
  attr :rest, :global

  @doc """
  The pager of the data table footer: the page numbers (`rounded`, `pill`, `circle`, `canvas`) or
  the buttons of `pages`. Pages near the current one, the first and the last, with `…` between.
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def data_table_pager(%{shape: "pages"} = assigns) do
    changed0 = Map.get(assigns, :__changed__)

    assigns =
      I18n.texts(assigns,
        page_label: "pagination.page",
        prev_label: "pagination.prev",
        next_label: "pagination.next"
      )

    assigns =
      assigns
      |> assign(:items, page_items(assigns.page, assigns.pages, assigns.siblings))
      |> assign(:btn, @pages_btn)
      |> assign(:on_class, @pages_on)

    assigns =
      LedgerUI.Helpers.settle(assigns, changed0,
        items: [:page, :pages, :siblings],
        btn: [],
        on_class: []
      )

    ~H"""
    <div
      data-part="data-table-pager"
      class={["flex items-center gap-1", @class]}
      data-lu-single=""
      {@rest}
    >
      <button
        :if={@arrows}
        data-part="data-table-page"
        aria-label={@prev_label}
        class={@btn}
        type="button"
        phx-click={@page > 1 && @on_page}
        phx-value-page={@page - 1}
        phx-target={@target}
      >
        <.icon name="chevron-left" size="md" />
      </button>
      <%= for item <- @items do %>
        <button
          :if={item != :gap}
          data-part="data-table-page"
          class={[@btn, item == @page && @on_class]}
          type="button"
          aria-label={String.replace(@page_label, "%{page}", to_string(item))}
          aria-current={item == @page && "page"}
          phx-click={@on_page}
          phx-value-page={item}
          phx-target={@target}
        >
          {item}
        </button>
        <button :if={item == :gap} data-part="data-table-page" class={@btn} type="button">…</button>
      <% end %>
      <button
        :if={@arrows}
        data-part="data-table-page"
        aria-label={@next_label}
        class={@btn}
        type="button"
        phx-click={@page < @pages && @on_page}
        phx-value-page={@page + 1}
        phx-target={@target}
      >
        <.icon name="chevron-right" size="md" />
      </button>
    </div>
    """
  end

  def data_table_pager(%{shape: "compact"} = assigns) do
    assigns =
      I18n.texts(assigns,
        prev_label: "pagination.prev",
        next_label: "pagination.next"
      )

    assigns =
      assign(
        assigns,
        :of,
        I18n.t("data_table.page_of", assigns.locale, page: assigns.page, pages: assigns.pages)
      )

    ~H"""
    <div
      data-part="data-table-pager"
      class={["flex items-center gap-2 text-[13px] text-muted", @class]}
      {@rest}
    >
      <Button.button
        variant="outline"
        size="xs"
        disabled={@page <= 1}
        part="data-table-page"
        phx-click={@page > 1 && @on_page}
        phx-value-page={@page - 1}
        phx-target={@target}
      >
        {@prev_label}
      </Button.button>
      <span data-part="data-table-page-of" class="tabular-nums">{@of}</span>
      <Button.button
        variant="outline"
        size="xs"
        disabled={@page >= @pages}
        part="data-table-page"
        phx-click={@page < @pages && @on_page}
        phx-value-page={@page + 1}
        phx-target={@target}
      >
        {@next_label}
      </Button.button>
    </div>
    """
  end

  def data_table_pager(assigns) do
    changed0 = Map.get(assigns, :__changed__)

    assigns =
      I18n.texts(assigns,
        page_label: "pagination.page",
        prev_label: "pagination.prev",
        next_label: "pagination.next"
      )

    look = @pg_look[assigns.shape]

    assigns =
      assigns
      |> assign(:items, page_items(assigns.page, assigns.pages, assigns.siblings))
      |> assign(:page_class, [@pg_page, look.page])
      |> assign(:on_class, look.on)
      |> assign(:arrow_class, [
        "grid h-[26px] min-w-[26px] place-items-center border border-line-strong px-1.5 text-ink-2",
        look.arrow
      ])

    assigns =
      LedgerUI.Helpers.settle(assigns, changed0,
        items: [:page, :pages, :siblings],
        page_class: [:shape],
        on_class: [:shape],
        arrow_class: [:shape]
      )

    ~H"""
    <div
      data-part="data-table-pager"
      class={["flex items-center gap-1 font-mono text-[13px]", @class]}
      {@rest}
    >
      <%= for item <- @items do %>
        <%= cond do %>
          <% item == :gap -> %>
            <span data-part="data-table-page" class={@page_class}>…</span>
          <% @page_path -> %>
            <a
              data-part="data-table-page"
              class={[@page_class, item == @page && @on_class]}
              aria-label={String.replace(@page_label, "%{page}", to_string(item))}
              aria-current={item == @page && "page"}
              {LedgerUI.LinkAttrs.resolve(patch: @page_path.(item))}
            >
              {item}
            </a>
          <% true -> %>
            <button
              type="button"
              data-part="data-table-page"
              class={[
                @page_class,
                "border-0 font-[family-name:inherit]",
                if(item == @page, do: @on_class, else: "bg-transparent")
              ]}
              aria-label={String.replace(@page_label, "%{page}", to_string(item))}
              aria-current={item == @page && "page"}
              phx-click={@on_page}
              phx-value-page={item}
              phx-target={@target}
            >
              {item}
            </button>
        <% end %>
      <% end %>
      <button
        :if={@arrows and @page < @pages}
        type="button"
        data-part="data-table-page"
        class={[@arrow_class, "bg-transparent font-[family-name:inherit]"]}
        aria-label={@next_label}
        phx-click={@on_page}
        phx-value-page={@page + 1}
        phx-target={@target}
      >
        <.icon name="chevron-right" size="sm" />
      </button>
    </div>
    """
  end

  # Page numbers to draw: first, last and the ones around `page`, with `:gap` where pages are skipped.
  defp page_items(_page, pages, _sib) when pages <= 1, do: [1]

  defp page_items(page, pages, sib) do
    keep = Enum.uniq([1, pages | Enum.filter((page - sib)..(page + sib), &(&1 in 1..pages))])

    keep
    |> Enum.sort()
    |> Enum.flat_map_reduce(nil, fn n, prev ->
      cond do
        prev == nil -> {[n], n}
        n - prev == 2 -> {[prev + 1, n], n}
        n - prev > 2 -> {[:gap, n], n}
        true -> {[n], n}
      end
    end)
    |> elem(0)
  end

  # -- search -----------------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :value, :string, default: ""
  attr :on_search, :any, default: nil, doc: "Event name or `%JS{}` for the query changes."
  attr :target, :any, default: nil
  attr :placeholder, :string, default: nil
  attr :width, :string, default: "220px"
  attr :shortcut, :string, default: nil, doc: "A key hint (`/`) drawn at the right."
  attr :class, :any, default: nil
  attr :rest, :global

  @doc """
  The search field of the title bar (a sunken box, 32px). With `on_search`, the field sits in a
  form (`<id>-search-form`, input `<id>-search`) that sends `%{"search" => query}` on every change
  (debounced 300ms) and on submit.
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def table_search(%{on_search: nil} = assigns) do
    changed0 = Map.get(assigns, :__changed__)
    assigns = I18n.texts(assigns, placeholder: "data_table.search")

    assigns = assign(assigns, :box, search_box(assigns.class))
    assigns = LedgerUI.Helpers.settle(assigns, changed0, box: [:class])

    ~H"""
    <span data-part="table-search" class={@box} style={"width:" <> @width} {@rest}>
      <.icon name="search" size="md" class="text-ink" />
      <input
        data-part="table-search-input"
        class={search_input()}
        placeholder={@placeholder}
        value={@value != "" && @value}
      />
      <Typography.kbd :if={@shortcut}>{@shortcut}</Typography.kbd>
    </span>
    """
  end

  def table_search(assigns) do
    changed0 = Map.get(assigns, :__changed__)
    assigns = I18n.texts(assigns, placeholder: "data_table.search")

    assigns = assign(assigns, :box, search_box(assigns.class))
    assigns = LedgerUI.Helpers.settle(assigns, changed0, box: [:class])

    ~H"""
    <form
      id={@id <> "-search-form"}
      phx-change={@on_search}
      phx-submit={@on_search}
      phx-target={@target}
      class="contents"
    >
      <span data-part="table-search" class={@box} style={"width:" <> @width} {@rest}>
        <.icon name="search" size="md" class="text-ink" />
        <input
          data-part="table-search-input"
          id={@id <> "-search"}
          class={search_input()}
          name="search"
          type="search"
          autocomplete="off"
          placeholder={@placeholder}
          aria-label={@placeholder}
          value={@value}
          phx-debounce="300"
        />
        <Typography.kbd :if={@shortcut}>{@shortcut}</Typography.kbd>
      </span>
    </form>
    """
  end

  defp search_box(class) do
    [
      "flex h-8 min-w-0 items-center gap-2 rounded-md border border-transparent bg-sunken px-2.5 text-ink transition-[border-color,box-shadow] duration-150",
      "focus-within:border-focus-ring focus-within:bg-panel focus-within:shadow-focus-field",
      class
    ]
  end

  defp search_input do
    "h-full min-w-0 flex-1 appearance-none border-0 bg-transparent p-0 text-[14px] text-ink outline-0 placeholder:text-muted focus:outline-0 [&::-webkit-search-cancel-button]:appearance-none"
  end

  # -- toolbar ----------------------------------------------------------------------------------

  attr :id, :string, default: "table-toolbar"

  attr :search, :string,
    default: nil,
    doc: "The current query; the search field shows when `on_search` or `search` is given."

  attr :on_search, :any, default: nil
  attr :search_placeholder, :string, default: nil
  attr :search_width, :string, default: "260px"
  attr :shortcut, :string, default: nil

  attr :filters, :list,
    default: [],
    doc: "Applied filters as chips: `[%{id: \"plan\", label: \"Plano: Pro\"}]`."

  attr :on_remove_filter, :any,
    default: nil,
    doc: "Sent with `%{\"id\" => id}` by a chip's remove button."

  attr :on_clear, :any, default: nil
  attr :filters_label, :string, default: nil
  attr :clear_label, :string, default: nil
  attr :remove_label, :string, default: nil
  attr :target, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :start, doc: "Controls right after the search (a filter button, a view switch)."
  slot :actions, doc: "Buttons at the right end."

  @doc """
  The toolbar above a table: search, controls, actions, and the row of applied filters as
  removable chips.
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def table_toolbar(assigns) do
    changed0 = Map.get(assigns, :__changed__)

    assigns =
      I18n.texts(assigns,
        filters_label: {:pt, "data_table.filters"},
        clear_label: {:pt, "data_table.clear_all"},
        remove_label: {:pt, "common.remove"}
      )

    assigns =
      assigns
      |> assign(
        :search?,
        assigns.on_search != nil or assigns.search != nil or assigns.search_placeholder != nil
      )
      |> assign(:chips?, assigns.filters != [])
      |> assign(:line_class, @row)

    assigns =
      LedgerUI.Helpers.settle(assigns, changed0,
        search?: [:on_search, :search, :search_placeholder],
        chips?: [:filters],
        line_class: []
      )

    ~H"""
    <div
      :if={@chips?}
      data-part="table-toolbar"
      class={["flex flex-col gap-2.5", @class]}
      {@rest}
    >
      <.toolbar_row
        actions={@actions}
        chips?={@chips?}
        class={@class}
        id={@id}
        line_class={@line_class}
        locale={@locale}
        on_search={@on_search}
        rest={@rest}
        search={@search}
        search?={@search?}
        search_placeholder={@search_placeholder}
        search_width={@search_width}
        shortcut={@shortcut}
        start={@start}
        target={@target}
      />
      <div data-part="table-toolbar-row" class={@line_class}>
        <span data-part="table-toolbar-label" class="text-xs leading-4 text-muted">{@filters_label}</span>
        <span
          :for={f <- @filters}
          data-part="table-filter-chip"
          class="inline-flex h-[26px] items-center gap-1.5 rounded-sm border border-line-strong bg-panel pr-1.5 pl-[9px] text-[13px] text-ink-2"
        >
          {f.label}<button
            data-part="table-filter-remove"
            aria-label={@remove_label}
            data-lu-remove=""
            type="button"
            class="grid size-[18px] cursor-pointer place-items-center rounded-[4px] border-0 bg-transparent p-0 text-muted hover:bg-hover hover:text-ink"
            phx-click={@on_remove_filter}
            phx-value-id={f.id}
            phx-target={@target}
          ><.icon name="x" size="sm" /></button>
        </span>
        <button
          :if={@on_clear}
          data-part="table-clear"
          class="inline-flex cursor-pointer items-center justify-center gap-1.5 border-0 bg-transparent px-2.5 py-0 text-[13px] leading-none font-medium whitespace-nowrap text-accent-content hover:underline hover:underline-offset-[3px]"
          type="button"
          phx-click={@on_clear}
          phx-target={@target}
        >
          {@clear_label}
        </button>
      </div>
    </div>
    <.toolbar_row
      :if={!@chips?}
      actions={@actions}
      chips?={@chips?}
      class={@class}
      id={@id}
      line_class={@line_class}
      locale={@locale}
      on_search={@on_search}
      rest={@rest}
      search={@search}
      search?={@search?}
      search_placeholder={@search_placeholder}
      search_width={@search_width}
      shortcut={@shortcut}
      start={@start}
      target={@target}
    />
    """
  end

  defp toolbar_row(assigns) do
    ~H"""
    <div
      data-part="table-toolbar"
      class={[@line_class, !@chips? && @class]}
      {if @chips?, do: [], else: @rest}
    >
      <.table_search
        :if={@search?}
        locale={@locale}
        id={@id}
        value={@search || ""}
        on_search={@on_search}
        target={@target}
        placeholder={@search_placeholder}
        width={@search_width}
        shortcut={@shortcut}
      />
      {render_slot(@start)}
      <span :if={@actions != []} data-part="table-toolbar-spacer" class="min-w-0 flex-1"></span>
      {render_slot(@actions)}
    </div>
    """
  end
end
