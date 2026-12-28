defmodule LedgerUI.Components.CardTable do
  @moduledoc """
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
  """
  use LedgerUI.Component

  import LedgerUI.Components.Skeleton, only: [skeleton: 1]

  alias LedgerUI.Components.Popover
  alias LedgerUI.Components.Switch
  alias LedgerUI.Components.Table

  @tray "flex min-w-0 flex-col overflow-hidden rounded-[18px]"
  @tray_look "border border-line bg-panel shadow-xs in-data-[surface=nest]:bg-raised in-data-[surface=nest]:border-line-raised in-data-[surface=nest]:shadow-raised midone:shadow-md midone:in-data-[surface=nest]:shadow-md in-data-[surface=nest]:rounded-2xl midone:rounded-lg midone:in-data-[surface=nest]:rounded-lg"
  @tray_bare "border-0 bg-transparent"
  @head "flex min-h-12 items-center gap-2.5 border-b border-line px-4 py-3"
  @title "inline-flex items-center gap-2 font-display text-sm leading-5 font-semibold text-ink"
  # `size="canvas"`: the Aurora canvas metric (radius 20, no shadow, 52px header, title 500)
  @tray_canvas "flex min-w-0 flex-col overflow-hidden rounded-[20px]"
  @tray_canvas_plain "flex min-w-0 flex-col overflow-hidden rounded-[14px]"
  @tray_look_canvas "border border-line bg-panel in-data-[surface=nest]:bg-raised in-data-[surface=nest]:border-line-raised in-data-[surface=nest]:shadow-raised midone:shadow-md midone:in-data-[surface=nest]:shadow-md in-data-[surface=nest]:rounded-2xl midone:rounded-lg midone:in-data-[surface=nest]:rounded-lg"
  @head_canvas "flex min-h-[52px] items-center gap-2.5 border-b border-line px-4 py-3"
  @title_canvas "inline-flex items-center gap-2 font-display text-sm leading-5 font-medium tracking-[-.005em] text-ink"
  @foot_canvas "flex flex-wrap items-center justify-between gap-2 border-t border-line px-4 py-2.5 text-[12.5px] text-muted"
  @body "relative min-w-0 flex-1 p-0"
  @toolbar "flex flex-wrap items-center gap-2.5 border-b border-line px-4 py-2.5"
  @selection "flex flex-wrap items-center gap-2.5 border-b border-line bg-accent-soft px-4 py-2 text-[13px] text-accent-content"
  @selection_badge "inline-flex h-6 items-center rounded-full bg-accent-600 px-2.5 text-xs leading-none font-medium whitespace-nowrap text-accent-foreground tabular-nums"
  @state "flex flex-col items-center justify-center gap-2.5 px-3.5 py-10 text-center text-[13px] text-muted"
  @cell "border-t border-line px-3.5 py-3"
  @foot "flex flex-wrap items-center justify-between gap-2 border-t border-line px-4 py-3 text-[13px] text-muted"

  @status_colors %{
    "success" => "var(--lu-pos)",
    "info" => "var(--lu-info)",
    "warning" => "var(--lu-chart-3)",
    "error" => "var(--lu-neg)",
    "primary" => "var(--lu-accent)"
  }

  attr :id, :string, required: true
  attr :rows, :any, required: true, doc: "A list or a `@streams.x` stream."
  attr :row_id, :any, default: nil
  attr :row_item, :any, default: &Function.identity/1
  attr :row_key, :any, default: nil

  attr :row_attrs, :any,
    default: nil,
    doc: "Function of the row returning extra `<tr>` attributes."

  attr :status, :any,
    default: nil,
    doc: "Function of the row returning a colour for the bar at its left, or `nil`."

  attr :on_select, :any, default: nil
  attr :on_select_all, :any, default: nil
  attr :selected, :list, default: []
  attr :all_selected, :boolean, default: nil

  attr :select_sync, :string,
    default: "server",
    values: ~w(server client),
    doc:
      "`\"client\"`: the browser paints the selection of a stream from `selected`; see `Table.table/1`."

  attr :select_all_label, :string, default: nil
  attr :select_label, :string, default: nil
  attr :panel_label, :string, default: nil, doc: "The accessible name of the details panel."
  attr :on_sort, :any, default: nil

  attr :sort_patch, :any,
    default: nil,
    doc:
      "A function `(column, direction) -> path`: a sortable header is a `patch` link (see `Table.table/1`)."

  attr :sort_by, :string, default: nil
  attr :sort_dir, :string, default: "asc", values: ~w(asc desc)
  attr :target, :any, default: nil
  attr :title, :string, default: nil
  attr :description, :string, default: nil
  attr :meta, :string, default: nil, doc: "A small muted text right after the title."

  attr :size, :string,
    default: "md",
    values: ~w(md canvas),
    doc:
      "`canvas`: the Aurora canvas metric of the card (radius 20, no shadow, 52px header with a bottom border, title 14px weight 500, meta 12.5px, actions at -4px, footer `py-2.5` at 12.5px). Opt-in; `md` is unchanged."

  attr :shape, :string,
    default: "rounded",
    values: ~w(rounded plain),
    doc: "With `size=\"canvas\"`, `plain` is the canvas radius without Aurora (14px)."

  attr :head, :string,
    default: nil,
    values: [nil | ~w(default compact canvas)],
    doc:
      "The table header look (see `Table.table/1`). `nil`: `canvas` with `size=\"canvas\"`, else `default`."

  attr :bordered, :boolean,
    default: true,
    doc: "`false` drops the card's own border, shadow and background."

  attr :row_expanded, :any, default: nil

  attr :row_editing, :any,
    default: nil,
    doc: "Function of the row; true shows the `<:edit>` slot in place of the cells."

  attr :row_action, :any,
    default: nil,
    doc: "Function of the row; false leaves out the content of its action cell."

  attr :breakpoints, :list,
    default: [1180, 960, 720, 520],
    doc:
      "Widths (px) under which priority 1, 2, 3... leave, descending; the last is the card layout."

  attr :on_viewport_top, :any,
    default: nil,
    doc: "A stream only: infinite scroll upwards (`phx-viewport-top`); see `Table.table/1`."

  attr :on_viewport_bottom, :any,
    default: nil,
    doc: "A stream only: infinite scroll downwards (`phx-viewport-bottom`); see `Table.table/1`."

  attr :body_class, :any, default: nil, doc: "Classes of the `<tbody>`."

  attr :row_groups, :boolean,
    default: nil,
    doc:
      "One `<tbody>` per row (with its panel and `:expand` rows), so a stream moves them together. `nil` turns it on for a stream with `:expand`/`row_expanded` or a details panel; `false` keeps the single `<tbody>`. See `Table`."

  attr :variant, :string, default: "rows", values: ~w(rows flat)

  attr :peek, :any,
    default: false,
    doc:
      "`true` or `\"cursor\"`: a tooltip that follows the cursor over a row with the columns that left by priority, plus the `:peek_extra` slot."

  attr :row_panel, :boolean,
    default: true,
    doc:
      "`false` turns off the panel under the clicked row (the `:detail` slots and the columns that left)."

  attr :on_row_click, :any,
    default: nil,
    doc:
      "A click (and Enter / Space) on a row: an event name (with `phx-value-id`, sent to `target`), a `%JS{}` or a function of the row returning either."

  attr :columns_state, :any,
    default: nil,
    doc:
      "`%{order: [ids], hidden: [ids]}`: reorders the `:col`s by `id`, leaves the hidden ones out and takes the cut priority from the place (the last leaves first)."

  attr :copy_toast, :boolean,
    default: true,
    doc:
      "A toast (event `ledger:toast` on the page's `toaster`) with the copied value in bold after a `copy` column copies. `false` turns it off; a column's own `copy_toast` wins. Not shown while `loading` or with an `error` (no rows then)."

  attr :copy_toast_message, :string,
    default: nil,
    doc:
      "The toast text, `%s` is the copied value (`\"%s copiado\"`). Default: `\"%s · <copied_label>\"`."

  attr :selection_label, :string,
    default: nil,
    doc: "The text after the count in the `:selection` badge, for one selected."

  attr :selection_label_plural, :string,
    default: nil,
    doc: "Same, for several (`selection_label` when nil)."

  attr :selection_badge, :boolean,
    default: true,
    doc:
      "`false` leaves the count badge out of the `:selection` strip (the slot draws all of it)."

  attr :loading, :boolean,
    default: false,
    doc: "Skeleton lines (`loading_rows`, with the columns) in place of the rows."

  attr :loading_rows, :integer, default: 5
  attr :loading_label, :string, default: nil

  attr :error, :string,
    default: nil,
    doc: "A message: shows the error state in place of the rows (wins over `loading`)."

  attr :on_retry, :any,
    default: nil,
    doc: "Event name or `JS` of the retry button of the error state."

  attr :retry_label, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :action, doc: "The last cell of every row (a menu button); receives the row." do
    attr :priority, :integer
    attr :card, :boolean
  end

  slot :actions, doc: "Buttons at the right of the heading."

  slot :col, required: true, doc: "A column; receives the row (after `row_item`)." do
    attr :label, :string
    attr :width, :string
    attr :priority, :integer
    attr :role, :string
    attr :align, :string, values: ~w(start end left center right)

    attr :num, :any,
      doc: "A numeric column: `true` (right, tabular, sans, `ink-2`) or `\"strong\"`."

    attr :truncate, :boolean
    attr :grow, :integer
    attr :wrap, :string, values: ~w(auto never truncate)
    attr :min, :string
    attr :class, :any
    attr :sort_key, :string
    attr :copy, :any
    attr :copy_label, :string
    attr :copied_label, :string
    attr :copy_show, :string
    attr :card, :boolean
    attr :copy_tip, :string
    attr :style, :string
    attr :copy_toast, :boolean
    attr :copy_toast_message, :string
    attr :id, :string, doc: "With `columns_state`: the id of the column."
    attr :fixed, :boolean, doc: "With `columns_state`: keeps its place and never leaves."
  end

  slot :detail, doc: "A line of the details panel that opens when a row is clicked." do
    attr :label, :string
  end

  slot :peek_extra,
    doc: "With `peek`: a line of the row tooltip after the columns that left; receives the row."

  slot :edit, doc: "Inline form in place of the cells of a row being edited."
  slot :empty, doc: "Shown when there are no rows. Receives `%{id, rows, selected, title}`."
  slot :expand, doc: "A full-width line under a row (see `row_expanded`); receives the row."

  slot :foot,
    doc: "A line inside the card under the rows. Receives `%{id, rows, selected, title}`."

  slot :toolbar,
    doc:
      "A strip inside the card, between the heading and the table (search, filters, export), with a hairline under it."

  slot :selection,
    doc:
      "A strip under the toolbar, only while something is selected, with the `accent-soft` fill and no border. Receives `%{count, selected}`; the count badge is drawn before it."

  slot :top, doc: "With `variant=\"flat\"`, what heads the card instead of the title (tabs)."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def card_table(assigns) do
    assigns =
      if assigns.selection_label == nil and assigns.selection_label_plural == nil,
        do: %{
          assigns
          | selection_label_plural: I18n.t("card_table.selected_plural", assigns.locale)
        },
        else: assigns

    assigns =
      I18n.texts(assigns,
        select_all_label: "table.select_all",
        select_label: "table.select_row",
        panel_label: "table.details",
        selection_label: "card_table.selected",
        loading_label: "common.loading",
        retry_label: {:pt, "card_table.retry"}
      )

    validate_breakpoints!(assigns.breakpoints)

    changed0 = Map.get(assigns, :__changed__)

    ctx = %{id: assigns.id, rows: assigns.rows, selected: assigns.selected, title: assigns.title}
    flat? = assigns.variant == "flat"

    card? =
      not flat? or assigns.title != nil or assigns.top != [] or assigns.actions != [] or
        assigns.foot != []

    assigns =
      assigns
      |> assign(:ctx, ctx)
      |> assign(:count, length(assigns.selected))
      |> assign(:toolbar_class, @toolbar)
      |> assign(:selection_class, @selection)
      |> assign(:selection_badge_class, @selection_badge)
      |> assign(:state_class, @state)
      |> assign(:cell_class, @cell)
      |> assign(:flat?, flat?)
      |> assign(:card?, card?)
      |> assign(:head?, assigns.title != nil or assigns.actions != [] or assigns.top != [])
      |> assign(:canvas?, assigns.size == "canvas")
      |> assign(:tray_class, tray_class(assigns))
      |> assign(:head_class, if(assigns.size == "canvas", do: @head_canvas, else: @head))
      |> assign(:title_class, if(assigns.size == "canvas", do: @title_canvas, else: @title))
      |> assign(:body_class_tray, @body)
      |> assign(:foot_class, if(assigns.size == "canvas", do: @foot_canvas, else: @foot))
      # Each value follows only what it reads, so a new `meta`, `toolbar`, `foot` or `description`
      # (or a selection) resends none of them. A constant has no source.
      |> settle(changed0,
        toolbar_class: [],
        selection_class: [],
        selection_badge_class: [],
        state_class: [],
        cell_class: [],
        flat?: [:variant],
        card?: [:variant, :title, :top, :actions, :foot],
        head?: [:title, :actions, :top],
        canvas?: [:size],
        tray_class: [:size, :shape, :bordered],
        head_class: [:size],
        title_class: [:size],
        body_class_tray: [],
        foot_class: [:size]
      )

    ~H"""
    <%= if @card? do %>
      <section
        id={@id <> "-card"}
        class={[@tray_class, @class]}
        data-part="card-table"
        {@rest}
      >
        <div :if={@head?} data-part="card-table-head" class={@head_class}>
          <%= if @top != [] do %>
            {render_slot(@top)}
          <% else %>
            <span :if={@title} data-part="card-table-title" class={@title_class}>{@title}</span>
            <span
              :if={@meta}
              data-part="card-table-meta"
              class={["text-muted", if(@canvas?, do: "text-[12.5px]/4", else: "text-xs/4")]}
            >{@meta}</span>
          <% end %>
          <div
            :if={@actions != []}
            data-part="card-table-actions"
            class={["ml-auto flex items-center gap-1.5", @canvas? && "-my-1 -mr-1"]}
          >
            {render_slot(@actions)}
          </div>
        </div>
        <p
          :if={@description}
          data-part="card-table-description"
          class="m-0 border-b border-line px-4 py-2.5 text-xs/4 text-muted"
        >
          {@description}
        </p>
        <%= if @flat? do %>
          {strips(assigns)}
          {content(assigns)}
        <% else %>
          <div data-part="card-table-body" class={@body_class_tray}>
            {strips(assigns)}
            {content(assigns)}
          </div>
        <% end %>
        <div :if={@foot != []} data-part="card-table-foot" class={@foot_class}>
          {render_slot(@foot, @ctx)}
        </div>
      </section>
    <% else %>
      {strips(assigns)}
      {content(assigns)}
    <% end %>
    """
  end

  defp tray_class(%{size: "canvas"} = a) do
    [
      if(a.shape == "plain", do: @tray_canvas_plain, else: @tray_canvas),
      if(a.bordered, do: @tray_look_canvas, else: @tray_bare)
    ]
  end

  defp tray_class(a), do: [@tray, if(a.bordered, do: @tray_look, else: @tray_bare)]

  defp strips(assigns) do
    ~H"""
    <div :if={@toolbar != []} data-part="card-table-toolbar" class={@toolbar_class}>
      {render_slot(@toolbar)}
    </div>
    <div
      :if={@selection != [] and @count > 0}
      id={@id <> "-selection"}
      data-part="card-table-selection"
      aria-live="polite"
      class={[@selection_class, @toolbar == [] && "rounded-t-[inherit]"]}
    >
      <span
        :if={@selection_badge}
        data-part="card-table-selection-count"
        class={@selection_badge_class}
      >
        {@count} {if @count == 1,
          do: @selection_label,
          else: @selection_label_plural || @selection_label}
      </span>
      {render_slot(@selection, %{count: @count, selected: @selected})}
    </div>
    """
  end

  defp content(%{error: error} = assigns) when is_binary(error) do
    ~H"""
    <div data-part="card-table-error" role="alert" class={@state_class}>
      <span data-part="card-table-error-message" class="text-ink-2">{@error}</span>
      <button
        :if={@on_retry}
        type="button"
        data-part="card-table-retry"
        class="inline-flex h-8 cursor-pointer items-center justify-center rounded-lg border border-line-strong bg-panel px-3 text-[13px] font-medium text-ink transition-colors duration-150 hover:bg-hover"
        phx-click={@on_retry}
        phx-target={@target}
      >
        {@retry_label}
      </button>
    </div>
    """
  end

  defp content(%{loading: true} = assigns) do
    ~H"""
    <div data-part="card-table-loading" role="status" aria-busy="true" aria-label={@loading_label}>
      <table class="w-full border-collapse">
        <thead>
          <tr>
            <th
              :for={c <- columns_for(@col, @columns_state, @breakpoints)}
              class={[
                "px-3.5 py-3 text-left text-[12.5px] leading-4 font-medium whitespace-nowrap text-muted",
                @canvas? && "py-2.5 text-[11px] tracking-[.06em] text-subtle uppercase"
              ]}
            >
              {c[:label]}
            </th>
          </tr>
        </thead>
        <tbody>
          <tr :for={_ <- 1..max(@loading_rows, 1)} data-part="card-table-loading-row">
            <td :for={_ <- columns_for(@col, @columns_state, @breakpoints)} class={@cell_class}>
              <.skeleton class="w-3/5" />
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  defp content(assigns), do: inner_table(assigns)

  # Reads only the attributes the caller gave (never the values derived in `card_table/1`, which
  # are marked as changed on every render) and computes what `Table.table/1` needs inside the
  # template, so the rows are sent again only when something they depend on changed.
  #
  # `Table.table/1` is called as a function, with its own `__changed__` (see `table_changed/1`):
  # in a `<Table.table ... {dynamic}>` call the engine hands it `__changed__: nil` (everything
  # changed), and a new selection would send again the header, the classes and the structure of
  # the table (#70). The `:empty` slot is the only slot that gets the `selected`.
  defp inner_table(assigns) do
    ~H"""
    {Table.table(table_assigns(assigns))}
    """
  end

  defp table_assigns(a) do
    cols = columns_for(a.col, a.columns_state, a.breakpoints)

    %{
      __changed__: table_changed(Map.get(a, :__changed__)),
      locale: a.locale,
      id: a.id,
      rows: a.rows,
      row_id: a.row_id,
      row_item: a.row_item,
      row_key: a.row_key,
      row_attrs: attrs_fun(a.status, a.row_attrs),
      row_peek: a.peek,
      row_activate: a.on_row_click != nil,
      row_click: row_click_fun(a.on_row_click),
      row_click_event: is_binary(a.on_row_click),
      variant: if(a.variant == "flat", do: "flat"),
      head: a.head || if(a.size == "canvas", do: "canvas", else: "default"),
      bleed: a.card?,
      sort_by: a.sort_by,
      sort_dir: a.sort_dir,
      on_sort: a.on_sort,
      sort_patch: a.sort_patch,
      selected: a.selected,
      all_selected: a.all_selected,
      select_sync: a.select_sync,
      on_select: a.on_select,
      on_select_all: a.on_select_all,
      select_all_label: a.select_all_label,
      select_label: a.select_label,
      target: a.target,
      breakpoints: Enum.take(a.breakpoints, length(a.breakpoints) - 1),
      card_below: card_below(a.variant, a.breakpoints),
      details: a.row_panel and details?(a.variant, a.detail, cols),
      panel_label: a.panel_label,
      row_editing: a.row_editing,
      row_action: a.row_action,
      expand_open: expand_open(a.expand, a.row_expanded),
      body_class: a.body_class,
      on_viewport_top: a.on_viewport_top,
      on_viewport_bottom: a.on_viewport_bottom,
      row_groups: a.row_groups,
      copy_toast: a.copy_toast,
      copy_toast_message: a.copy_toast_message,
      col: Enum.map(cols, &align_entry/1),
      peek_extra: a.peek_extra,
      action: a.action,
      detail: a.detail,
      edit: a.edit,
      expand: Enum.map(a.expand, &expand_row/1),
      empty: empty_slots(a.empty, a.id, a.rows, a.selected, a.title)
    }
  end

  # What `Table.table/1` gets as changed. The keys of `card_table/1` that never reach the table
  # (the description, the strips, the classes of the card, what `card_table/1` derives) are left
  # out; the selection, the rows and the sort go through (the table reads the sort only in its header); `title` only reaches the `ctx` of `:empty`. Any
  # other key (or none known: the first render) means everything changed (`nil`). So a new
  # description sends nothing of the table, and a new selection sends the checkboxes and the rows
  # put back, but not the header, the classes or the structure. `size` and `head` are not here: the
  # header of the table is `head`, or the one `size` asks for (`table_assigns/1`). `card?` is (the
  # table's `bleed`): when it flips, the card's own branch is swapped and the table is drawn anew.
  @card_only ~w(description class meta toolbar selection foot actions top rest ctx count title shape canvas?
    toolbar_class selection_class selection_badge_class state_class cell_class flat? card? head?
    tray_class head_class title_class body_class_tray foot_class)a
  @table_inputs [:selected, :all_selected, :rows, :sort_by, :sort_dir, :sort_patch]

  defp table_changed(%{} = changed) do
    keys = Map.keys(changed) -- @card_only

    if keys -- @table_inputs == [] do
      empty? = Enum.any?([:selected, :rows, :title], &Map.has_key?(changed, &1))

      changed
      |> Map.take(@table_inputs)
      |> then(&if(empty?, do: Map.put(&1, :empty, true), else: &1))
    end
  end

  defp table_changed(_), do: nil

  defp card_below("flat", _breakpoints), do: 520
  defp card_below(_variant, breakpoints), do: List.last(breakpoints)

  defp details?("flat", _detail, _col), do: false

  defp details?(_variant, detail, col),
    do: detail != [] or Enum.any?(col, &(&1[:priority] in 1..4))

  # The slots handed to `Table.table/1` as plain entries (an assign per slot, no `<:col :for=...>`
  # re-wrapping). Re-wrapping built, for each cell, a closure over the whole `assigns` of this
  # component, which holds the previous list of slots, whose closures hold the previous level...
  # (#23: the flat size grew by the column count per layer of slot forwarding). Here the original
  # entries go through; only the ones that must change get a closure, and that closure captures
  # just the entry (and the `ctx`), never `assigns`.
  defp empty_slots(empty, id, rows, selected, title) do
    ctx = %{id: id, rows: rows, selected: selected, title: title}
    Enum.map(empty, &with_arg(&1, ctx))
  end

  defp align_entry(%{align: align} = entry), do: %{entry | align: table_align(align)}
  defp align_entry(entry), do: entry

  # `:expand` receives the row here, and `%{row:, toggle:}` in `Table.table/1`.
  defp expand_row(%{inner_block: inner} = entry) when is_function(inner, 2),
    do: %{entry | inner_block: fn changed, ctx -> inner.(changed, ctx.row) end}

  defp expand_row(entry), do: entry

  # `:empty` receives the `ctx` here, and nothing in `Table.table/1`.
  defp with_arg(%{inner_block: inner} = entry, arg) when is_function(inner, 2),
    do: %{entry | inner_block: fn changed, _ -> inner.(changed, arg) end}

  defp with_arg(entry, _arg), do: entry

  defp table_align("start"), do: "left"
  defp table_align("end"), do: "right"
  defp table_align(other), do: other

  defp expand_open([], _row_expanded), do: nil
  defp expand_open(_expand, nil), do: fn _ -> true end
  defp expand_open(_expand, f), do: f

  # `on_row_click`: a string is an event (Table adds `phx-value-id` and `phx-target`), a function
  # of the row returns an event or a `JS`, a `JS` is the click itself.
  defp row_click_fun(nil), do: nil
  defp row_click_fun(f) when is_function(f, 1), do: f
  defp row_click_fun(click), do: fn _row -> click end

  # -- columns chosen by the user -------------------------------------------------------------

  @doc false
  # The `:col` entries after `columns_state`: reordered, without the hidden ones and with the cut
  # priority of the place (the last visible leaves first). `nil`: the default state (the order of
  # the template, nothing hidden) when some column has an `id`, else the columns as they are.
  def columns_for(cols, nil, breakpoints) do
    if Enum.any?(cols, &(&1[:id] != nil)),
      do: columns_for(cols, %{order: [], hidden: []}, breakpoints),
      else: cols
  end

  def columns_for(cols, state, breakpoints) do
    order = state_ids(state, :order)
    hidden = MapSet.new(state_ids(state, :hidden))
    movable? = fn c -> c[:id] != nil and c[:fixed] != true end
    by_id = for c <- cols, movable?.(c), into: %{}, do: {to_string(c.id), c}
    listed = order |> Enum.filter(&Map.has_key?(by_id, &1)) |> Enum.uniq()
    rest = for c <- cols, movable?.(c), to_string(c.id) not in listed, do: to_string(c.id)

    {placed, _} =
      Enum.map_reduce(cols, Enum.map(listed ++ rest, &Map.fetch!(by_id, &1)), fn c, queue ->
        if movable?.(c), do: {hd(queue), tl(queue)}, else: {c, queue}
      end)

    kept = Enum.reject(placed, &(movable?.(&1) and MapSet.member?(hidden, to_string(&1.id))))
    leaving = for c <- kept, movable?.(c), do: to_string(c.id)
    levels = max(length(breakpoints) - 1, 0) |> min(4)

    priorities =
      leaving
      |> Enum.reverse()
      |> Enum.take(levels)
      |> Enum.with_index(1)
      |> Map.new()

    for c <- kept do
      cond do
        movable?.(c) ->
          case Map.fetch(priorities, to_string(c.id)) do
            {:ok, p} -> Map.put(c, :priority, p)
            :error -> Map.delete(c, :priority)
          end

        c[:fixed] == true ->
          Map.delete(c, :priority)

        true ->
          c
      end
    end
  end

  defp state_ids(state, key) do
    state
    |> then(&(Map.get(&1, key) || Map.get(&1, Atom.to_string(key)) || []))
    |> Enum.map(&to_string/1)
  end

  # Composes the user's row attributes with the status colour.
  defp attrs_fun(nil, attrs), do: attrs

  defp attrs_fun(status, attrs) do
    fn item ->
      base = if attrs, do: attrs.(item), else: %{}
      color = status.(item)
      css = @status_colors[color] || "var(--lu-line-strong)"
      bar = "box-shadow:inset 3px 0 0 " <> css

      base
      |> Map.new()
      |> Map.update(:style, bar, &(bar <> ";" <> &1))
      |> Map.put(:"data-status", color || "none")
    end
  end

  defp validate_breakpoints!(bps) do
    ok? =
      is_list(bps) and length(bps) in 2..5 and Enum.all?(bps, &is_integer/1) and
        bps == Enum.sort(Enum.uniq(bps), :desc)

    unless ok?,
      do:
        raise(
          ArgumentError,
          "card_table breakpoints must be 2 to 5 strictly descending integers, got: #{inspect(bps)}"
        )
  end

  # -- the columns menu -------------------------------------------------------------------------

  @cols_item "relative flex min-h-9 items-center gap-2 rounded-lg px-1.5 hover:bg-hover focus-within:bg-hover data-[dragging]:opacity-40 data-[drop=before]:shadow-[inset_0_2px_0_var(--lu-accent)] data-[drop=after]:shadow-[inset_0_-2px_0_var(--lu-accent)]"
  @cols_handle "inline-flex size-6 flex-none cursor-grab touch-none items-center justify-center rounded-md border-0 bg-transparent p-0 text-base leading-none text-muted select-none hover:text-ink active:cursor-grabbing focus-visible:outline-none focus-visible:shadow-focus-control"

  attr :id, :string, required: true
  attr :for, :string, required: true, doc: "The `id` of the `card_table` whose width is measured."

  attr :columns, :list,
    required: true,
    doc:
      "The columns in their current order: maps `%{id, label, fixed?, visible?}` (`fixed?` default false, `visible?` default true)."

  attr :on_change, :any,
    required: true,
    doc:
      "Event name sent with `%{\"order\" => [ids], \"hidden\" => [ids]}` (to `target`) when a column is switched or moved."

  attr :on_reset, :any,
    default: nil,
    doc:
      "Event name or `JS` of the \"Restore default\" button; without it the button is left out."

  attr :target, :any, default: nil

  attr :breakpoints, :list,
    default: [1180, 960, 720, 520],
    doc:
      "The `breakpoints` of the `card_table`: with the width of its container they say how many columns fit."

  attr :label, :string, default: nil, doc: "The text of the button (default: \"Columns\")."
  attr :placement, :string, default: "bottom-end"
  attr :width, :string, default: "320px"
  attr :class, :any, default: nil
  attr :locale, :string, default: nil
  attr :rest, :global

  @doc """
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
  """
  def card_table_columns(assigns) do
    loc = assigns.locale
    cols = Enum.map(assigns.columns, &menu_column/1)
    on = Enum.count(cols, & &1.visible?)

    assigns =
      assigns
      |> assign(:cols, Enum.with_index(cols, 1))
      |> assign(:menu_label, assigns.label || I18n.t("card_table_columns.label", loc))
      |> assign(
        :fit_template,
        I18n.t("card_table_columns.fit", loc, n: "%{n}", m: "%{m}", w: "%{w}")
      )
      |> assign(:fit_text, I18n.t("card_table_columns.fit", loc, n: on, m: on, w: "…"))
      |> assign(:cut_text, I18n.t("card_table_columns.cut", loc))
      |> assign(:fixed_text, I18n.t("card_table_columns.fixed", loc))
      |> assign(:reset_text, I18n.t("card_table_columns.reset", loc))
      |> assign(:saved_text, I18n.t("card_table_columns.saved", loc))
      |> assign(:bps, Jason.encode!(assigns.breakpoints))
      |> assign(:event, if(is_binary(assigns.on_change), do: assigns.on_change))
      |> assign(:item_class, @cols_item)
      |> assign(:handle_class, @cols_handle)

    ~H"""
    <Popover.popover
      id={@id}
      placement={@placement}
      width={@width}
      label={@menu_label}
      locale={@locale}
      class={@class}
      {@rest}
    >
      <:trigger :let={aria}>
        <button
          type="button"
          data-part="card-table-columns-button"
          class="inline-flex h-8 cursor-pointer items-center justify-center gap-1.5 rounded-lg border border-line-strong bg-panel px-3 text-[13px] font-medium text-ink transition-colors duration-150 hover:bg-hover focus-visible:outline-none focus-visible:shadow-focus-control"
          {aria}
        >
          {@menu_label}
          <span class="text-muted tabular-nums" aria-hidden="true">{length(@cols)}</span>
        </button>
      </:trigger>
      <div
        id={@id <> "-menu"}
        data-part="card-table-columns"
        phx-hook="LedgerUI.CardTableColumns"
        data-lu-for={@for}
        data-lu-bps={@bps}
        data-lu-event={@event}
        data-lu-target={@target}
        data-lu-fit={@fit_template}
        class="flex flex-col text-[13px] text-ink"
      >
        <p
          data-part="card-table-columns-fit"
          data-lu-fit-text
          class="m-0 border-b border-line pb-2.5 text-xs/4 text-muted tabular-nums"
        >
          {@fit_text}
        </p>
        <ol
          data-part="card-table-columns-list"
          aria-label={@menu_label}
          class="m-0 flex list-none flex-col gap-0.5 p-0 py-2"
        >
          <li
            :for={{c, n} <- @cols}
            id={@id <> "-col-" <> c.id}
            data-part="card-table-columns-item"
            data-col-id={c.id}
            data-fixed={c.fixed? && "true"}
            data-on={to_string(c.visible?)}
            class={[@item_class, "data-[on=false]:text-muted"]}
          >
            <span
              data-part="card-table-columns-number"
              class="w-5 flex-none text-right text-xs text-muted tabular-nums"
            >
              {n}
            </span>
            <span :if={c.fixed?} class="size-6 flex-none" aria-hidden="true"></span>
            <button
              :if={!c.fixed?}
              type="button"
              data-handle
              aria-label={I18n.t("card_table_columns.move", @locale, label: c.label)}
              class={@handle_class}
            >
              <span aria-hidden="true">⋮⋮</span>
            </button>
            <span class="min-w-0 flex-1 truncate">{c.label}</span>
            <span
              :if={c.fixed?}
              data-part="card-table-columns-fixed"
              class="flex-none rounded-full bg-sunken px-2 text-[11px] leading-5 text-muted"
            >
              {@fixed_text}
            </span>
            <Switch.switch
              :if={!c.fixed?}
              size="sm"
              checked={c.visible?}
              aria-label={I18n.t("card_table_columns.show", @locale, label: c.label)}
            />
          </li>
          <li
            id={@id <> "-divider"}
            data-part="card-table-columns-divider"
            role="separator"
            hidden
            class="mt-1.5 border-t border-dashed border-line-strong px-1.5 pt-2 text-[11.5px] leading-4 text-muted"
          >
            {@cut_text}
          </li>
        </ol>
        <div
          data-part="card-table-columns-foot"
          class="flex items-center justify-between gap-3 border-t border-line pt-2.5"
        >
          <button
            :if={@on_reset}
            type="button"
            data-part="card-table-columns-reset"
            class="inline-flex h-7 cursor-pointer items-center rounded-md border-0 bg-transparent px-2 text-[13px] font-medium text-accent-content transition-colors duration-150 hover:bg-hover focus-visible:outline-none focus-visible:shadow-focus-control"
            phx-click={@on_reset}
            phx-target={@target}
          >
            {@reset_text}
          </button>
          <span data-part="card-table-columns-saved" class="ml-auto text-xs/4 text-muted">
            {@saved_text}
          </span>
        </div>
      </div>
    </Popover.popover>
    """
  end

  defp menu_column(c) do
    %{
      id: to_string(Map.fetch!(c, :id)),
      label: Map.get(c, :label) || to_string(c.id),
      fixed?: Map.get(c, :fixed?, false) == true,
      visible?: Map.get(c, :visible?, true) != false
    }
  end

  # -- sub line ---------------------------------------------------------------------------------

  attr :priority, :integer,
    default: nil,
    doc: "1 to 4: leaves where the columns of that priority leave."

  attr :when_hidden, :string, default: nil, values: [nil, "p1", "p2", "p3", "p4"]

  attr :breakpoints, :list,
    default: [1180, 960, 720],
    doc:
      "The widths of the table's priorities 1, 2, 3...: the `breakpoints` of the `card_table` without its last (card) width."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc """
  A second line inside a `card_table` cell (12px, faint) that leaves by its own `priority`; or,
  with `when_hidden="p2"`, shows only once the columns of priority 2 have left.
  """
  def ctable_sub(assigns) do
    width = fn p -> Enum.at(assigns.breakpoints, p - 1) end

    pri =
      (assigns.priority in 1..4 and width.(assigns.priority)) &&
        Table.Layout.hide(width.(assigns.priority))

    wh =
      case assigns.when_hidden do
        "p" <> n ->
          w = width.(String.to_integer(n))
          w && ["hidden", Table.Layout.block(w)]

        _ ->
          nil
      end

    assigns = assign(assigns, :classes, cx(["text-xs/4 text-muted", pri, wh, assigns.class]))

    ~H"""
    <div data-part="card-table-sub" class={@classes} {@rest}>{render_slot(@inner_block)}</div>
    """
  end
end
