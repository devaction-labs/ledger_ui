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

  ## Not implemented

  `peek` and `peek_label` are accepted; `peek` draws nothing yet. The pager pages are not
  focusable (they carry `phx-click` only).
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Button
  alias LedgerUI.Components.Table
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
    values: ~w(rounded pill circle canvas pages),
    doc: "The pager look: `rounded`, `pill`, `circle`, `canvas` (plain) or `pages` (buttons)."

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
    attr :grow, :integer
    attr :wrap, :string, values: ~w(auto never truncate)
    attr :min, :string
  end

  slot :empty
  slot :expand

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
    bar? = assigns.title != [] or search? or assigns.filters != [] or assigns.actions != []
    toggle = JS.toggle(to: "#" <> assigns.id <> "-filters")

    assigns =
      assigns
      |> assign(:total_n, total)
      |> assign(:pages, pages)
      |> assign(:first, first)
      |> assign(:last, last)
      |> assign(:footer?, footer?)
      |> assign(:search?, search?)
      |> assign(:bar?, bar?)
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
        bar?: [:title, :search?, :filters, :actions],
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
    <div id={@id} class={[@tray, @class]} data-part="data-table" {@rest}>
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
            :if={@search?}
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
          :if={@search?}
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
          row_attrs={@row_attrs}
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
          select_attrs={@select_attrs}
          row_groups={@row_groups}
          body_class={@body_class}
          loading={@loading}
          loading_rows={@loading_rows}
          variant={@variant}
          row_variant={@row_variant}
          col={@col}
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

  # -- pager ------------------------------------------------------------------------------------

  attr :page, :integer, required: true
  attr :pages, :integer, required: true, doc: "How many pages there are."

  attr :shape, :string,
    default: "rounded",
    values: ~w(rounded pill circle canvas pages)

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
