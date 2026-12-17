defmodule LedgerUI.Components.KpiTabs do
  @moduledoc """
  Each key figure is a tab: pick one and the chart beside it changes to that series (the "sales
  report" block of a dashboard). The tab shows the label, the value and a delta; the selected one
  gets an accent underline. The body (the chart, its legend) is the inner block, drawn under
  the tabs inside the same frame.

      <.kpi_tabs
        id="sales"
        active={@metric}
        on_change="set_metric"
        tabs={[
          %{name: "revenue", label: "Revenue", value: "$396,000", delta: "32.9%"},
          %{name: "orders", label: "Orders", value: "4,812", delta: "18.2%"},
          %{name: "avg", label: "Avg. order", value: "$82.30", delta: "-1.2%"}
        ]}
      >
        <.chart id="sales-chart" options={@options} />
      </.kpi_tabs>

  The server owns the selection (`active`): a click pushes `on_change` (an event name; the payload
  is `%{"id" => id, "tab" => name}`) and the LiveView assigns the new `active` and the series of
  the chart. A tab with a `:patch` (or `:navigate`) is a link instead, so the choice lives in the URL.
  `on_change` may be a `%Phoenix.LiveView.JS{}` too (push your own payload with `JS.push/2`).

  Each tab is a map: `:name`, `:label`, `:value`, `:delta` (the arrow follows the sign, as in
  `kpi_strip/1`: `:trend`, `:delta_tone`), optionally `:hint` (a small supporting text under the value, e.g.
  `"$334.22 so far"`) and `:patch` / `:navigate`.
  `frame={false}` leaves out the surrounding panel, for a card of your own.

  Parts: `data-part` `kpi-tabs`, `kpi-tabs-list`, `kpi-tab`, `kpi-tab-hint`, `kpi-tabs-body`.
  """
  use LedgerUI.Component
  alias LedgerUI.Components.KpiStrip

  @frame "flex flex-col gap-5 overflow-hidden rounded-lg border border-line bg-panel p-4 shadow-xs midone:rounded-[calc(var(--radius-lg)-0.25rem)] midone:shadow-none"
  @frame_bare "flex flex-col gap-5"

  @list "relative grid auto-cols-fr grid-flow-col after:pointer-events-none after:absolute after:inset-x-4 after:bottom-0 after:h-px after:bg-line"

  @tab "relative cursor-pointer bg-panel px-4 py-4 text-start transition-colors outline-none not-first:before:absolute not-first:before:inset-y-4 not-first:before:start-0 not-first:before:w-px not-first:before:bg-line after:absolute after:inset-x-4 after:bottom-0 after:h-0.5 after:rounded-t-full after:bg-accent after:opacity-0 after:transition-opacity focus-visible:ring-3 focus-visible:ring-focus-ring focus-visible:ring-inset not-aria-selected:hover:bg-hover aria-selected:after:opacity-100"

  attr :id, :string, required: true
  attr :tabs, :list, required: true, doc: "Maps with `:name`, `:label`, `:value`, `:delta`."

  attr :active, :string,
    default: nil,
    doc: "The `name` of the selected tab (the first when `nil`)."

  attr :on_change, :any,
    default: nil,
    doc: "Event name (or `%JS{}`) pushed when a tab is clicked."

  attr :frame, :boolean, default: true
  attr :label, :string, default: nil, doc: "`aria-label` of the tab list."
  attr :locale, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "The chart (or anything) that follows the selected tab."

  def kpi_tabs(assigns) do
    assigns = I18n.texts(assigns, label: "kpi_tabs.label")

    ~H"""
    <div
      id={@id}
      data-part="kpi-tabs"
      class={[frame_class(@frame), @class]}
      {@rest}
    >
      <div
        role="tablist"
        aria-label={@label}
        data-part="kpi-tabs-list"
        class={[list_class(@frame)]}
      >
        <.kpi_tab
          :for={tab <- @tabs}
          tab={tab}
          id={@id}
          selected={selected?(tab, @tabs, @active)}
          on_change={@on_change}
        />
      </div>
      <div :if={@inner_block != []} data-part="kpi-tabs-body" class="flex flex-col gap-5">
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end

  attr :tab, :map, required: true
  attr :id, :string, required: true
  attr :selected, :boolean, required: true
  attr :on_change, :any, default: nil

  defp kpi_tab(%{tab: %{patch: _}} = assigns), do: kpi_link(assigns)
  defp kpi_tab(%{tab: %{navigate: _}} = assigns), do: kpi_link(assigns)

  defp kpi_tab(assigns) do
    ~H"""
    <button
      type="button"
      role="tab"
      data-part="kpi-tab"
      data-tab={@tab[:name]}
      aria-selected={to_string(@selected)}
      phx-click={@on_change}
      phx-value-id={@on_change && @id}
      phx-value-tab={@on_change && @tab[:name]}
      class={tab_class()}
    >
      <.kpi_tab_body tab={@tab} />
    </button>
    """
  end

  defp kpi_link(assigns) do
    ~H"""
    <.link
      patch={@tab[:patch]}
      navigate={@tab[:navigate]}
      role="tab"
      data-part="kpi-tab"
      data-tab={@tab[:name]}
      aria-selected={to_string(@selected)}
      class={tab_class()}
    >
      <.kpi_tab_body tab={@tab} />
    </.link>
    """
  end

  attr :tab, :map, required: true

  defp kpi_tab_body(assigns) do
    ~H"""
    <span class="block text-sm text-muted">{@tab[:label]}</span>
    <span class="mt-1.5 flex flex-wrap items-baseline gap-x-2.5 gap-y-1">
      <span class="text-lg font-medium text-ink">{@tab[:value]}</span>
      <span
        :if={@tab[:delta]}
        class={["flex items-center gap-0.5 text-sm font-medium", KpiStrip.delta_class(@tab)]}
      >
        <.icon name="arrow-up-right" size="sm" class={KpiStrip.arrow_class(@tab)} />{@tab[:delta]}
      </span>
    </span>
    <span :if={@tab[:hint]} data-part="kpi-tab-hint" class="mt-1 block text-xs text-muted">
      {@tab[:hint]}
    </span>
    """
  end

  defp frame_class(true), do: @frame
  defp frame_class(_), do: @frame_bare

  # the frame has 16px of padding that the tab list bleeds into
  defp list_class(true), do: cx([@list, "-mx-4 -mt-4"])
  defp list_class(_), do: @list

  defp tab_class, do: @tab

  defp selected?(tab, tabs, nil), do: tab == List.first(tabs)
  defp selected?(tab, _tabs, active), do: tab[:name] == active
end
