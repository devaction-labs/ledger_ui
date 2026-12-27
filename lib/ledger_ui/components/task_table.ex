defmodule LedgerUI.Components.TaskTable do
  @moduledoc """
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

  The priority flag is the `flag` icon. Texts (`hide`, `sort`,
  `more`, the pager) come from `LedgerUI.I18n` and can be replaced with the `*_label` attrs.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.StatusDot
  alias LedgerUI.I18n

  @tones ~w(blue green yellow orange violet cyan red gray)

  @square %{
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid"
  }

  @mark %{
    "blue" => "text-tone-blue-solid",
    "green" => "text-tone-green-solid",
    "yellow" => "text-tone-yellow-solid",
    "orange" => "text-tone-orange-solid",
    "violet" => "text-tone-violet-solid",
    "cyan" => "text-tone-cyan-solid",
    "red" => "text-tone-red-solid",
    "gray" => "text-tone-gray-solid"
  }

  @panel "flex min-w-0 flex-col gap-2 rounded-lg border border-line-card/70 bg-panel px-3.5 py-3"
  @count "inline-grid h-5 min-w-5 flex-none place-items-center rounded-xs bg-sunken px-[5px] text-[11.5px] leading-none font-normal tracking-normal text-muted normal-case tabular-nums"
  @icon_btn "relative before:absolute before:-inset-0.5 before:content-[''] grid size-5 cursor-pointer place-items-center rounded-xs border-0 bg-transparent p-0 text-muted outline-none transition-colors duration-150 hover:text-ink focus-visible:shadow-focus-control disabled:cursor-default disabled:opacity-45 disabled:hover:text-muted [&_svg]:size-3.5"
  @row "flex h-[38px] items-center gap-2 rounded-md border border-line bg-panel px-2.5 text-[13.5px] text-ink"

  attr :id, :string, required: true
  attr :variant, :string, default: "overview", values: ~w(overview)
  attr :title, :string, required: true, doc: "The name of the project."

  attr :tone, :string,
    default: "gray",
    values: @tones,
    doc: "The colour of the square before the name."

  attr :count, :any, default: nil, doc: "The number of tasks of the project, in a counter."

  attr :icon, :string,
    default: "eye",
    doc: "The visibility icon after the name; `nil` leaves it out."

  attr :groups, :list, default: [], doc: "The groups, see the module doc."
  attr :on_page, :any, default: nil, doc: "Sent with `%{\"group\" => id, \"page\" => \"2\"}`."

  attr :on_group_hide, :any,
    default: nil,
    doc: "Sent with `%{\"group\" => id}`; draws the button."

  attr :on_group_sort, :any,
    default: nil,
    doc: "Sent with `%{\"group\" => id}`; draws the button."

  attr :on_group_more, :any,
    default: nil,
    doc: "Sent with `%{\"group\" => id}`; draws the button."

  attr :on_row, :any, default: nil, doc: "Sent with `%{\"id\" => id}` when a row is pressed."
  attr :target, :any, default: nil, doc: "`phx-target` of every event."
  attr :hide_label, :string, default: nil
  attr :sort_label, :string, default: nil
  attr :more_label, :string, default: nil
  attr :prev_label, :string, default: nil
  attr :next_label, :string, default: nil
  attr :visibility_label, :string, default: nil
  attr :unassigned_label, :string, default: nil

  attr :locale, :string,
    default: nil,
    doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :filters, doc: "Under the name: the `filter_chips/1` row."
  slot :actions, doc: "At the right of the name."

  def task_table(assigns) do
    assigns =
      I18n.texts(assigns,
        hide_label: "task_table.hide",
        sort_label: "task_table.sort",
        more_label: "task_table.more",
        prev_label: "task_table.prev",
        next_label: "task_table.next",
        visibility_label: "task_table.visibility",
        unassigned_label: "task_table.unassigned"
      )

    assigns =
      assigns
      |> assign(:panel, @panel)
      |> assign(:count_class, @count)
      |> assign(:icon_btn, @icon_btn)
      |> assign(:row_class, @row)

    ~H"""
    <section
      id={@id}
      data-part="task-table"
      data-variant={@variant}
      class={[@panel, @class]}
      {@rest}
    >
      <header data-part="task-table-head" class="flex items-center gap-2 text-sm font-medium text-ink">
        <i
          aria-hidden="true"
          class={["inline-block size-3 flex-none rounded-[3px]", square(@tone)]}
        ></i>
        <h3 class="m-0 text-sm leading-5 font-medium">{@title}</h3>
        <span
          :if={@icon}
          data-part="task-table-visibility"
          role="img"
          aria-label={@visibility_label}
          class="inline-flex text-muted"
        >
          <.icon name={@icon} size="sm" />
        </span>
        <span :if={@count != nil} data-part="task-table-count" class={@count_class}>{@count}</span>
        <span :if={@actions != []} class="ml-auto flex items-center gap-2.5 text-muted">
          {render_slot(@actions)}
        </span>
      </header>
      <div :if={@filters != []} data-part="task-table-filters">{render_slot(@filters)}</div>
      <%= for g <- @groups do %>
        <.group
          g={g}
          tone={g[:tone] || "gray"}
          id={@id}
          icon_btn={@icon_btn}
          count_class={@count_class}
          row_class={@row_class}
          on_page={@on_page}
          on_group_hide={@on_group_hide}
          on_group_sort={@on_group_sort}
          on_group_more={@on_group_more}
          on_row={@on_row}
          target={@target}
          hide_label={@hide_label}
          sort_label={@sort_label}
          more_label={@more_label}
          prev_label={@prev_label}
          next_label={@next_label}
          unassigned_label={@unassigned_label}
          locale={@locale}
        />
      <% end %>
    </section>
    """
  end

  attr :g, :map, required: true
  attr :tone, :string, required: true
  attr :id, :string, required: true
  attr :icon_btn, :string, required: true
  attr :count_class, :string, required: true
  attr :row_class, :string, required: true
  attr :on_page, :any, default: nil
  attr :on_group_hide, :any, default: nil
  attr :on_group_sort, :any, default: nil
  attr :on_group_more, :any, default: nil
  attr :on_row, :any, default: nil
  attr :target, :any, default: nil
  attr :hide_label, :string, required: true
  attr :sort_label, :string, required: true
  attr :more_label, :string, required: true
  attr :prev_label, :string, required: true
  attr :next_label, :string, required: true
  attr :unassigned_label, :string, required: true
  attr :locale, :string, default: nil

  defp group(assigns) do
    g = assigns.g
    rows = g[:rows] || []
    total = g[:total] || g[:count] || length(rows)
    size = max(g[:page_size] || length(rows), 1)
    page = g[:page] || 1
    pages = max(div(total + size - 1, size), 1)
    first = if total == 0, do: 0, else: (page - 1) * size + 1
    last = min(page * size, total)

    assigns =
      assigns
      |> assign(:rows, rows)
      |> assign(:page, page)
      |> assign(:pages, pages)
      |> assign(
        :range,
        I18n.t("task_table.range", assigns.locale, from: first, to: last, total: total)
      )
      |> assign(:page_of, I18n.t("task_table.page", assigns.locale, page: page, pages: pages))
      |> assign(:gid, g[:id] || g[:label])

    ~H"""
    <div data-part="task-table-group" data-group={@gid} class="flex flex-col gap-1.5">
      <div
        data-part="task-table-group-head"
        class="flex items-center gap-2 px-1 pt-2 pb-0.5 text-xs leading-4 font-medium tracking-[.06em] text-ink-2 uppercase"
      >
        <span aria-hidden="true" class={["text-sm font-semibold tracking-normal", mark(@tone)]}>#</span>
        <span>{@g.label}</span>
        <span :if={@g[:count] != nil} class={@count_class}>{@g.count}</span>
        <span class="ml-auto flex items-center gap-2.5">
          <button
            :if={@on_group_hide}
            type="button"
            class={@icon_btn}
            aria-label={@hide_label}
            phx-click={@on_group_hide}
            phx-value-group={@gid}
            phx-target={@target}
          >
            <.icon name="eye-off" size="sm" />
          </button>
          <button
            :if={@on_group_sort}
            type="button"
            class={@icon_btn}
            aria-label={@sort_label}
            phx-click={@on_group_sort}
            phx-value-group={@gid}
            phx-target={@target}
          >
            <.icon name="sort" size="sm" />
          </button>
          <button
            :if={@on_group_more}
            type="button"
            class={@icon_btn}
            aria-label={@more_label}
            phx-click={@on_group_more}
            phx-value-group={@gid}
            phx-target={@target}
          >
            <.icon name="more-h" size="sm" />
          </button>
        </span>
      </div>
      <div data-part="task-table-rows" class="flex flex-col gap-1.5">
        <.task_row
          :for={row <- @rows}
          row={row}
          row_class={@row_class}
          on_row={@on_row}
          target={@target}
          unassigned_label={@unassigned_label}
          locale={@locale}
        />
      </div>
      <div
        data-part="task-table-pager"
        class="flex items-center justify-between px-1 pt-0.5 text-[12.5px] text-muted"
      >
        <span class="tabular-nums">{@range}</span>
        <span class="flex items-center gap-1 tabular-nums">
          <button
            type="button"
            class={@icon_btn}
            aria-label={@prev_label}
            disabled={@page <= 1}
            phx-click={@page > 1 && @on_page}
            phx-value-group={@gid}
            phx-value-page={@page - 1}
            phx-target={@target}
          >
            <.icon name="chevron-left" size="sm" />
          </button>
          {@page_of}
          <button
            type="button"
            class={@icon_btn}
            aria-label={@next_label}
            disabled={@page >= @pages}
            phx-click={@page < @pages && @on_page}
            phx-value-group={@gid}
            phx-value-page={@page + 1}
            phx-target={@target}
          >
            <.icon name="chevron-right" size="sm" />
          </button>
        </span>
      </div>
    </div>
    """
  end

  attr :row, :map, required: true
  attr :row_class, :string, required: true
  attr :on_row, :any, default: nil
  attr :target, :any, default: nil
  attr :unassigned_label, :string, required: true
  attr :locale, :string, default: nil

  defp task_row(assigns) do
    row = assigns.row
    priority = row[:priority]
    assignee = row[:assignee]

    assigns =
      assigns
      |> assign(:status, row[:status])
      |> assign(:priority, priority)
      |> assign(:assignee, assignee)
      |> assign(
        :subtasks_label,
        row[:subtasks] && I18n.t("task_table.subtasks", assigns.locale, count: row[:subtasks])
      )

    ~H"""
    <div
      data-part="task-row"
      id={@row[:id] && "task-" <> to_string(@row.id)}
      class={[@row_class, @on_row && "cursor-pointer hover:bg-hover"]}
      role={@on_row && "button"}
      tabindex={@on_row && "0"}
      phx-click={@on_row}
      phx-value-id={@on_row && @row[:id]}
      phx-target={@on_row && @target}
    >
      <StatusDot.status_dot :if={@status} status={@status} locale={@locale} />
      <span
        :if={@priority}
        data-part="task-priority"
        role="img"
        aria-label={@priority[:label]}
        class={["inline-flex flex-none [&_svg]:size-3.5", mark(@priority[:tone] || "gray")]}
      >
        <.icon name="flag" size="sm" />
      </span>
      <span class="min-w-0 truncate">{@row.title}</span>
      <span
        :if={@row[:subtasks]}
        data-part="task-subtasks"
        title={@subtasks_label}
        class="inline-flex flex-none items-center gap-[3px] text-xs text-muted tabular-nums [&_svg]:size-3"
      >
        <.icon name="tree" size="sm" />{@row.subtasks}
      </span>
      <span class="ml-auto flex flex-none items-center gap-2">
        <span
          :if={@row[:label]}
          data-part="task-label"
          class="rounded-xs border border-line px-1.5 py-0.5 text-[11px] leading-none tracking-[.04em] whitespace-nowrap text-muted uppercase"
        >
          # {@row.label}
        </span>
        <span
          :if={@row[:date]}
          data-part="task-date"
          class="w-[46px] text-right text-[12.5px] whitespace-nowrap text-ink-2"
        >
          {@row.date}
        </span>
        <span
          data-part="task-assignee"
          role="img"
          aria-label={(@assignee && @assignee[:name]) || @unassigned_label}
          title={(@assignee && @assignee[:name]) || @unassigned_label}
          class={[
            "size-3.5 flex-none rounded-full",
            if(@assignee,
              do: square(@assignee[:tone] || "gray"),
              else: "border-[1.5px] border-dashed border-subtle"
            )
          ]}
        ></span>
      </span>
    </div>
    """
  end

  defp square(tone), do: @square[tone]
  defp mark(tone), do: @mark[tone]
end
