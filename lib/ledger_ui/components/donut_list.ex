defmodule LedgerUI.Components.DonutList do
  @moduledoc """
  A ring with the total in the middle and, under it, a list with one row per slice: a coloured dot,
  the label, the amount and the percentage (the "orders by status" block of a dashboard). The ring
  is drawn on the server as SVG, so it shows without JavaScript and without Chart.js, in any
  palette; under `data-palette="midone"` the ring is drawn as slices (the colour at 40% with a 1px edge, as the Chart.js doughnut of the template) and the dots take the same look.

      <.donut_list
        id="orders-status"
        total="1,304"
        total_label="Total orders"
        unit="orders"
        items={[
          %{label: "Paid", value: 812, pct: 62, tone: "success"},
          %{label: "Waiting", value: 364, pct: 28, tone: "pending"},
          %{label: "Refunded", value: 128, pct: 10, tone: "danger"}
        ]}
      >
        <:footer>
          <.donut_alert href="/orders" action="Review">
            <span class="font-medium">12</span> waiting over 2 days
          </.donut_alert>
        </:footer>
      </.donut_list>

  Each item: `:label`, `:value` (a number or text), `:pct` (a number, 0 to 100; it draws the arc and
  is written as `62%`) and `:tone` (`primary`, `secondary`, `success`, `pending`, `warning`,
  `danger`; the series colours of the kit: accent, neutral, pos, warn, warn-2, neg). Without `:pct`
  the arc is `value` over the sum of the numeric values. `unit` follows each value (`812 orders`).
  `total` is the figure in the middle; when `nil` it is the sum of the numeric values.

  The `footer` slot is for an alert row under the list (a link, a banner); it is drawn with a top
  space and no frame of its own.  `donut_alert/1` is the alert row of the Midone block.

  Parts: `data-part` `donut-list`, `donut-ring`, `donut-arc`, `donut-slice` (midone), `donut-total`, `donut-row`, `donut-footer`.
  """
  use LedgerUI.Component

  @stroke %{
    "primary" => "stroke-accent",
    "secondary" => "stroke-neutral",
    "success" => "stroke-pos",
    "pending" => "stroke-warn",
    "warning" => "stroke-warn-2",
    "danger" => "stroke-neg"
  }

  # the dot: a solid circle; under midone, the tinted fill with a ring
  @dot %{
    "primary" => "bg-accent midone:border midone:border-accent/90 midone:bg-accent/40",
    "secondary" => "bg-neutral midone:border midone:border-neutral/90 midone:bg-neutral/40",
    "success" => "bg-pos midone:border midone:border-pos/90 midone:bg-pos/40",
    "pending" => "bg-warn midone:border midone:border-warn/90 midone:bg-warn/40",
    "warning" => "bg-warn-2 midone:border midone:border-warn-2/90 midone:bg-warn-2/40",
    "danger" => "bg-neg midone:border midone:border-neg/90 midone:bg-neg/40"
  }

  # the slice under midone: the colour at 40% with a 1px edge, as the Chart.js doughnut of the template
  @slice %{
    "primary" => "fill-accent/40 stroke-accent",
    "secondary" => "fill-neutral/40 stroke-neutral",
    "success" => "fill-pos/40 stroke-pos",
    "pending" => "fill-warn/40 stroke-warn",
    "warning" => "fill-warn-2/40 stroke-warn-2",
    "danger" => "fill-neg/40 stroke-neg"
  }

  @r 42
  @r_out 48
  @r_in 36
  @circ 2 * :math.pi() * @r

  attr :id, :string, default: nil
  attr :items, :list, required: true

  attr :total, :any,
    default: nil,
    doc: "The figure in the middle; the sum of the values when `nil`."

  attr :total_label, :string,
    default: nil,
    doc: "The small text over the total (default: translated \"Total\")."

  attr :unit, :string, default: nil, doc: "Text after each value (`orders`)."
  attr :locale, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :footer, doc: "An alert row under the list."

  def donut_list(assigns) do
    assigns = I18n.texts(assigns, total_label: "donut_list.total")

    ~H"""
    <div
      id={@id}
      data-part="donut-list"
      class={cx(["flex flex-1 flex-col gap-5", @class])}
      {@rest}
    >
      <div class="flex flex-1 items-center justify-center">
        <div class="relative w-full max-w-60">
          <svg
            viewBox="0 0 100 100"
            role="img"
            aria-label={ring_label(@items, @unit)}
            data-part="donut-ring"
            class="block w-full -rotate-90"
          >
            <circle
              cx="50"
              cy="50"
              r={r()}
              fill="none"
              class="stroke-line midone:hidden"
              stroke-width="12"
            />
            <circle
              :for={arc <- arcs(@items)}
              cx="50"
              cy="50"
              r={r()}
              fill="none"
              stroke-width="12"
              stroke-dasharray={arc.dash}
              stroke-dashoffset={arc.offset}
              class={[arc.class, "midone:hidden"]}
              data-part="donut-arc"
            />
            <path
              :for={slice <- slices(@items)}
              d={slice.d}
              stroke-width="1"
              stroke-linejoin="round"
              class={["hidden midone:block", slice.class]}
              data-part="donut-slice"
            />
          </svg>
          <div class="pointer-events-none absolute inset-0 flex flex-col items-center justify-center">
            <span class="text-xs text-muted">{@total_label}</span>
            <span data-part="donut-total" class="mt-0.5 text-2xl font-medium tracking-tight text-ink">
              {total(@total, @items)}
            </span>
          </div>
        </div>
      </div>
      <ul class="flex flex-col gap-3 border-t border-line pt-4">
        <li :for={item <- @items} data-part="donut-row" class="flex items-center gap-2.5">
          <span class={["size-2.5 shrink-0 rounded-full", dot(item[:tone])]}></span>
          <span class="text-muted">{item[:label]}</span>
          <span class="ms-auto text-sm text-muted">{amount(item[:value], @unit)}</span>
          <span class="w-10 text-end font-medium text-ink">{pct(item, @items)}%</span>
        </li>
      </ul>
      <div :if={@footer != []} data-part="donut-footer">{render_slot(@footer)}</div>
    </div>
    """
  end

  defp r, do: @r

  defp dot(tone), do: @dot[tone || "primary"]

  defp num(v) when is_number(v), do: v
  defp num(_), do: 0

  defp sum(items), do: Enum.reduce(items, 0, &(num(&1[:value]) + &2))

  defp total(nil, items), do: fmt(sum(items))
  defp total(t, _), do: t

  defp fmt(n) when is_float(n), do: n |> Float.round(1) |> to_string()
  defp fmt(n) when is_integer(n) and n >= 1000, do: group(n)
  defp fmt(n), do: to_string(n)

  defp group(n) do
    n
    |> Integer.to_string()
    |> String.reverse()
    |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
    |> String.reverse()
  end

  defp amount(v, nil), do: to_string(v)
  defp amount(v, unit), do: "#{v} #{unit}"

  # the item's own `:pct`, else its share of the numeric values
  defp share(item, items) do
    case item[:pct] do
      p when is_number(p) ->
        p * 1.0

      _ ->
        s = sum(items)
        if s > 0, do: num(item[:value]) / s * 100, else: 0.0
    end
  end

  defp pct(item, items) do
    s = share(item, items)
    if s == Float.round(s), do: trunc(s), else: Float.round(s, 1)
  end

  defp ring_label(items, unit) do
    Enum.map_join(items, ", ", &"#{&1[:label]} #{amount(&1[:value], unit)}")
  end

  # one arc per item, laid end to end (the SVG is rotated so it starts at the top)
  defp arcs(items) do
    {list, _} =
      Enum.map_reduce(items, 0.0, fn item, acc ->
        len = min(share(item, items), 100.0) / 100 * @circ

        arc = %{
          dash: "#{Float.round(len, 2)} #{Float.round(@circ - len, 2)}",
          offset: Float.round(-acc, 2),
          class: @stroke[item[:tone] || "primary"]
        }

        {arc, acc + len}
      end)

    Enum.reject(list, &(&1.dash =~ ~r/^0\.0 /))
  end

  # the same arcs as ring sectors (angles from the top, the SVG is rotated), for the midone look
  defp slices(items) do
    {list, _} =
      Enum.map_reduce(items, 0.0, fn item, acc ->
        len = min(share(item, items), 99.99)
        # a small gap between slices (they are separate pieces in the template's doughnut)
        gap = if len < 99, do: min(1.2, len / 3), else: 0
        a0 = (acc + gap / 2) / 100 * 2 * :math.pi()
        a1 = (acc + len - gap / 2) / 100 * 2 * :math.pi()

        {%{d: sector(a0, a1), class: @slice[item[:tone] || "primary"], len: len}, acc + len}
      end)

    Enum.reject(list, &(&1.len <= 0))
  end

  defp sector(a0, a1) do
    large = if a1 - a0 > :math.pi(), do: 1, else: 0
    {ox0, oy0} = pt(@r_out, a0)
    {ox1, oy1} = pt(@r_out, a1)
    {ix1, iy1} = pt(@r_in, a1)
    {ix0, iy0} = pt(@r_in, a0)

    "M#{ox0} #{oy0}A#{@r_out} #{@r_out} 0 #{large} 1 #{ox1} #{oy1}L#{ix1} #{iy1}A#{@r_in} #{@r_in} 0 #{large} 0 #{ix0} #{iy0}Z"
  end

  defp pt(r, a),
    do: {Float.round(50 + r * :math.cos(a), 2), Float.round(50 + r * :math.sin(a), 2)}

  @doc """
  The alert row of the Midone "orders by status" block: an icon, the text and a trailing action,
  tinted by `tone` (`pending` or `danger`).

      <.donut_alert href={~p"/orders"} icon="clock" action="Review">
        <span class="font-medium">12</span> waiting over 2 days
      </.donut_alert>
  """
  attr :tone, :string, default: "pending", values: ~w(pending danger)
  attr :icon, :string, default: "clock"
  attr :action, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(href navigate patch)
  slot :inner_block, required: true

  def donut_alert(assigns) do
    ~H"""
    <.link
      data-part="donut-alert"
      class={cx([alert_class(@tone), @class])}
      {@rest}
    >
      <.icon name={@icon} size="md" class={alert_text(@tone)} />
      <span class="min-w-0 flex-1 truncate text-sm text-ink">{render_slot(@inner_block)}</span>
      <span :if={@action} class={["shrink-0 text-sm font-medium", alert_text(@tone)]}>{@action}</span>
    </.link>
    """
  end

  defp alert_class("danger"),
    do:
      "flex items-center gap-2.5 rounded-md bg-neg-soft px-3 py-2.5 transition-colors outline-none hover:bg-neg-soft/70 focus-visible:ring-3 focus-visible:ring-focus-ring"

  defp alert_class(_),
    do:
      "flex items-center gap-2.5 rounded-md bg-warn-soft px-3 py-2.5 transition-colors outline-none hover:bg-warn-soft/70 focus-visible:ring-3 focus-visible:ring-focus-ring"

  defp alert_text("danger"), do: "text-neg"
  defp alert_text(_), do: "text-warn"
end
