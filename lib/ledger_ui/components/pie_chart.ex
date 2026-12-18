defmodule LedgerUI.Components.PieChart do
  @moduledoc """
  Pie chart: slices with rounded corners and a 4px gap, in the single hue of the `ink` (the slices go
  from solid to a light grey), with a legend that lifts the slice on hover. Drawn on the server as
  SVG, so it renders without JavaScript.

      <.pie_chart
        label="Fontes de tráfego"
        slices={[
          %{label: "Direto", value: 56},
          %{label: "Busca orgânica", value: 24},
          %{label: "Indicação", value: 13},
          %{label: "Social", value: 6}
        ]}
      />

  Each slice is `%{label: .., value: number}` (the share is the value over the sum), in order from
  the top, clockwise. The colour follows the position in the monochrome scale (`ink`, `ink` at 70%,
  at 45%, `line-strong`, ...); a slice with `color: "var(--lu-chart-2)"` (a `--lu-*` token) brings its own,
  for a series that is a colour on purpose. The percentage is written inside the slice (`labels={false}`
  leaves it out), the legend is a list at the right (`legend={false}` leaves it out, and with
  `legend_value={:value}` it shows the value instead of the share). The gap is a stroke in the colour
  of the surface behind the chart (`gap_class`, `stroke-panel` by default; `stroke-tray` on a tray).
  Hovering a legend row or a slice moves the slice outwards (CSS only).
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Chart

  @center 100
  @radius 82

  # position in the monochrome scale: the slice and the text over it
  @scale [
    {"fill-ink", "fill-panel"},
    {"fill-[color-mix(in_oklab,var(--lu-ink)_70%,var(--lu-bg-panel))]", "fill-panel"},
    {"fill-[color-mix(in_oklab,var(--lu-ink)_45%,var(--lu-bg-panel))]", "fill-panel"},
    {"fill-line-strong", "fill-ink"},
    {"fill-[color-mix(in_oklab,var(--lu-ink)_25%,var(--lu-bg-panel))]", "fill-ink"},
    {"fill-line", "fill-ink"}
  ]
  @swatch [
    "bg-ink",
    "bg-[color-mix(in_oklab,var(--lu-ink)_70%,var(--lu-bg-panel))]",
    "bg-[color-mix(in_oklab,var(--lu-ink)_45%,var(--lu-bg-panel))]",
    "bg-line-strong",
    "bg-[color-mix(in_oklab,var(--lu-ink)_25%,var(--lu-bg-panel))]",
    "bg-line"
  ]

  # the slice that goes with a hovered legend row (the classes are literal for the scanner)
  @lift_rows [
    "[&:has([data-row='0']:hover)_[data-slice='0']]:[transform:translate(var(--lu-lift))]",
    "[&:has([data-row='1']:hover)_[data-slice='1']]:[transform:translate(var(--lu-lift))]",
    "[&:has([data-row='2']:hover)_[data-slice='2']]:[transform:translate(var(--lu-lift))]",
    "[&:has([data-row='3']:hover)_[data-slice='3']]:[transform:translate(var(--lu-lift))]",
    "[&:has([data-row='4']:hover)_[data-slice='4']]:[transform:translate(var(--lu-lift))]",
    "[&:has([data-row='5']:hover)_[data-slice='5']]:[transform:translate(var(--lu-lift))]",
    "[&:has([data-row='6']:hover)_[data-slice='6']]:[transform:translate(var(--lu-lift))]",
    "[&:has([data-row='7']:hover)_[data-slice='7']]:[transform:translate(var(--lu-lift))]"
  ]

  attr :slices, :list,
    required: true,
    doc:
      "`[%{label: .., value: number, color: nil | \"var(--lu-...)\"}]`, from the top, clockwise."

  attr :label, :string,
    required: true,
    doc: "What the chart shows, for assistive technology (`role=\"img\"`)."

  attr :gap, :integer, default: 4, doc: "Gap between the slices, in px (also the rounding)."
  attr :size, :integer, default: 200, doc: "Side of the SVG, in px."
  attr :labels, :boolean, default: true, doc: "The percentage inside each slice (from 4%)."
  attr :legend, :boolean, default: true

  attr :legend_value, :atom,
    default: :percent,
    values: [:percent, :value],
    doc: "What the legend shows at the right of each name."

  attr :gap_class, :string,
    default: "stroke-panel",
    doc: "The stroke that draws the gap: the colour of the surface behind the chart."

  attr :class, :any, default: nil
  attr :rest, :global

  def pie_chart(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :pie, pie(assigns))
    assigns = settle(assigns, changed0, pie: [:slices, :gap, :legend_value])
    assigns = assign(assigns, :lift_rows, @lift_rows)

    ~H"""
    <div
      data-part="pie-chart"
      class={["flex items-center gap-[30px]", @lift_rows, @class]}
      {@rest}
    >
      <svg
        data-part="pie-chart-svg"
        role="img"
        aria-label={@label}
        viewBox="0 0 200 200"
        class="flex-none"
        style={"width:#{@size}px;height:#{@size}px"}
      >
        <g
          :for={s <- @pie.slices}
          data-part="pie-chart-slice"
          data-slice={s.i}
          style={"--lu-lift:#{s.lift}"}
          class="cursor-default transition-transform duration-150 ease-out hover:[transform:translate(var(--lu-lift))] motion-reduce:transition-none"
        >
          <path
            :if={s.d}
            d={s.d}
            class={[@gap_class, s.fill]}
            fill={s.color}
            stroke-width={@gap}
            stroke-linejoin="round"
          />
          <circle
            :if={!s.d}
            cx="100"
            cy="100"
            r="82"
            class={[@gap_class, s.fill]}
            fill={s.color}
            stroke-width={@gap}
          />
          <text
            :if={@labels and s.pct >= 4}
            data-part="pie-chart-percent"
            x={s.tx}
            y={s.ty}
            text-anchor="middle"
            class={["font-sans text-[11px] font-semibold", s.text]}
          >
            {s.pct}%
          </text>
        </g>
      </svg>
      <ul
        :if={@legend}
        data-part="pie-chart-legend"
        class="m-0 flex min-w-0 flex-1 list-none flex-col gap-2.5 p-0"
      >
        <li
          :for={s <- @pie.slices}
          data-part="pie-chart-legend-item"
          data-row={s.i}
          class="flex cursor-default items-center justify-between gap-2 text-[13px] text-ink"
        >
          <span class="inline-flex items-center gap-2">
            <i
              data-part="pie-chart-swatch"
              class={["inline-block size-[9px] flex-none rounded-[2px]", s.swatch]}
              {s.swatch_attrs}
            ></i>{s.label}
          </span>
          <b class="font-semibold tabular-nums">{s.legend}</b>
        </li>
      </ul>
    </div>
    """
  end

  defp pie(a) do
    slices = Enum.filter(a.slices, &(is_number(&1.value) and &1.value > 0))
    total = slices |> Enum.map(& &1.value) |> Enum.sum()

    {out, _} =
      slices
      |> Enum.with_index()
      |> Enum.map_reduce(-90.0, fn {s, i}, start ->
        frac = s.value / total
        sweep = frac * 360.0
        mid = start + sweep / 2
        {fill, text} = Enum.at(@scale, rem(i, length(@scale)))
        rad = mid * :math.pi() / 180
        {dx, dy} = {:math.cos(rad), :math.sin(rad)}
        # the whole slice moves out by the gap: its tip is not where the others meet
        {ax, ay} = {@center + a.gap * dx, @center + a.gap * dy}
        pct = round(frac * 100)

        slice = %{
          i: i,
          label: s.label,
          pct: pct,
          legend: if(a.legend_value == :value, do: fmt(s.value), else: "#{pct}%"),
          d: path(ax, ay, start, start + sweep),
          fill: if(s[:color], do: nil, else: fill),
          color: s[:color] && Chart.tok(s[:color]),
          text: text,
          swatch: Enum.at(@swatch, rem(i, length(@swatch))),
          swatch_attrs:
            if(s[:color], do: [style: "background:" <> Chart.tok(s[:color])], else: []),
          tx: n(ax + @radius * 0.65 * dx),
          ty: n(ay + @radius * 0.65 * dy + 4),
          lift: "#{n(a.gap * 0.5 * dx)}px #{n(a.gap * 0.5 * dy)}px"
        }

        {slice, start + sweep}
      end)

    %{slices: out}
  end

  # a full circle has no arc between two different points
  defp path(_ax, _ay, from, to) when to - from >= 359.99, do: nil

  defp path(ax, ay, from, to) do
    {x1, y1} = point(ax, ay, from)
    {x2, y2} = point(ax, ay, to)
    large = if to - from > 180, do: 1, else: 0

    "M#{n(ax)},#{n(ay)} L#{n(x1)},#{n(y1)} A#{@radius},#{@radius} 0 #{large} 1 #{n(x2)},#{n(y2)} Z"
  end

  defp point(ax, ay, deg) do
    rad = deg * :math.pi() / 180
    {ax + @radius * :math.cos(rad), ay + @radius * :math.sin(rad)}
  end

  defp n(v), do: v |> Float.round(1) |> Float.to_string()

  defp fmt(v) when is_integer(v), do: Integer.to_string(v)
  defp fmt(v), do: Chart.num(v)
end
