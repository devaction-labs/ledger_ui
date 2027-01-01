defmodule LedgerUI.Components.Chart do
  @moduledoc """
  Charts drawn by the package itself, as SVG (axis labels, grid lines, legend, tooltips, light and
  dark). Styled only with Tailwind utilities: series take their colour from the chart tokens
  (`--lu-chart-1` ... `--lu-chart-5`, derived from the accent) or from the `color` you give, so a theme
  recolours them. Old names such as `var(--chart-3)` and `var(--accent)` are read as the `--lu-` tokens.

  The look-alike canvas charts are rendered **on the server**, so they show without JavaScript; a small
  hook only adds the hover guide and tooltip:

    * `line_chart/1` (hook `LedgerUI.LineChart`): lines and areas, with head, legend and tooltip.
      The server draws the SVG at `width`; the hook then measures the container (`ResizeObserver`)
      and lays the same geometry out at the real width, so axis text and strokes stay at their CSS
      size on any screen. The lines draw in once on mount (no loop; not with
      `prefers-reduced-motion`). A series with `dash_style: "ghost"` is the dashed comparison one (hollow
      end point). The SVG takes the keyboard: `ArrowLeft`/`ArrowRight` move the guide point by point,
      `Home`/`End` jump to the ends and `Escape` hides it.
    * `donut_chart/1` (hook `LedgerUI.DonutChart`): the ring and its plan rows.
    * `waterfall_chart/1`: floating steps and totals.
    * `bar_chart/1`: the column strip (`lu-bars`). Bars outside the highlight are `line-strong`.
      `inner_labels` writes a tag inside each bar (only when it is 28px or taller), `peak_tag` puts a
      tag over the highlight bar and `overlay` draws a smooth curve over the bars. `shape="capsule"`,
      `pattern="hatched"`, `marker`, `highlight_tone="brand"` and `reference` draw the columns of the
      financial overview.
    * `cohort_heatmap/1`: the retention grid.
    * `bar_list/1` and `heatmap/1`: a ranking over tracks and a grid of dots. `bar_list` has
      `label_position="inside"`: a 38px track with the label and the value inside the bar.

  `chart/1` is the generic, options-driven chart (an ApexCharts-shaped subset: `line`, `area`,
  `bar`, `donut`/`pie`) drawn by the `LedgerUI.Chart` hook into an element LiveView leaves alone.

  Cards, headers and segmented controls around a chart are separate components; these functions
  render only the chart (and, for `line_chart/1`, its head and legend).
  """
  use LedgerUI.Component

  @ledger_ui_event_guard true

  alias LedgerUI.Components.BarLook

  @chart_colors Enum.map(1..5, &"var(--lu-chart-#{&1})")
  @accent "var(--lu-accent-500)"

  # Series colours: the old canvas names (`var(--chart-3)`, `var(--accent)`) are the `--lu-` tokens now.
  @doc false
  def tok("var(--" <> rest = v) do
    if String.starts_with?(rest, ["lu-", "color-"]), do: v, else: "var(--lu-" <> rest
  end

  def tok(v), do: v

  # --- utilities shared by the SVG charts
  @svg "block h-auto w-full overflow-visible"
  # the SVG of `line_chart/1` takes the keyboard (arrows between the points): a ring only for the keyboard
  @svg_focus "rounded-sm outline-none focus-visible:ring-2 focus-visible:ring-focus-ring"
  @default_width 640
  # fluid line chart: the SVG is stretched, the strokes keep their CSS width
  @ns "[vector-effect:non-scaling-stroke]"
  @grid "stroke-chart-grid [stroke-width:1] [stroke-dasharray:3_4]"
  # fluid chart (no `width`): the texts and end points wait for the hook to measure the container
  @pending "group-data-[lu-fluid]/line:opacity-0"
  @axis_text "font-sans text-xs tabular-nums"
  @axis @axis_text <> " fill-muted"
  @axis_on "data-[state=on]:fill-ink data-[state=on]:font-semibold"
  @axis_strong @axis_text <> " fill-ink font-semibold"
  @line "fill-none [stroke-width:2] [stroke-linecap:round]"
  @line_dashed "fill-none [stroke-width:1.5] [stroke-linecap:round] [stroke-dasharray:4_4]"
  @line_report "fill-none [stroke-width:2] [stroke-linecap:round] [stroke-dasharray:5_5]"
  # the past series of the Panelo area chart: 1.5px, `5 5`, in `chart-ghost`
  @line_ghost "fill-none [stroke-width:1.5] [stroke-linecap:round] [stroke-dasharray:5_5]"
  # the entrance plays once: the line is wiped in from the left (a clip, so dashed series keep their dash),
  # the area fades, the end point pops
  @wipe "[clip-path:inset(-6px_-6px_-6px_0)] transition-[clip-path] duration-[1200ms] ease-[cubic-bezier(.4,0,.2,1)] " <>
          "starting:[clip-path:inset(-6px_100%_-6px_0)] motion-reduce:transition-none"
  @fade "transition-opacity delay-[250ms] duration-[900ms] ease-out starting:opacity-0 motion-reduce:transition-none"
  @pop "[transform-box:fill-box] origin-center transition-[scale,opacity] delay-[900ms] duration-[450ms] " <>
         "ease-[cubic-bezier(.2,.8,.2,1)] starting:scale-0 starting:opacity-0 motion-reduce:transition-none"

  # the tooltip: the server draws the pinned one, the hook builds the others from this config
  @tip "pointer-events-none absolute z-[2] min-w-[170px] rounded-lg border border-line bg-panel px-3 py-2.5 text-[13px] shadow-md"
  @tip_cls %{
    "title" => "mb-1 block font-semibold",
    "row" => "flex items-center gap-[7px] leading-[21px]",
    "name" => "text-muted",
    "value" => "ml-auto pl-3.5 font-semibold not-italic tabular-nums",
    "dot" => "inline-block size-[7px] flex-none rounded-full",
    "kinds" => %{
      "acc" => "bg-accent-500",
      "ghost" => "bg-chart-ghost",
      # the "Net new" green of the canvas tooltip: a light lime that is not one of the tokens
      "lime" => "bg-[#a3d65c]",
      "c2" => "bg-chart-2",
      "c3" => "bg-chart-3",
      "c4" => "bg-chart-4",
      "c5" => "bg-chart-5"
    }
  }

  @tip_cls_json Jason.encode!(@tip_cls)

  @head_class %{
    "lg" => "font-display text-[30px] leading-9 font-semibold tracking-[-.03em] tabular-nums",
    "md" => "font-display text-[24px] leading-[30px] font-semibold tracking-[-.03em] tabular-nums"
  }

  # -- number helpers ---------------------------------------------------------------------------

  # `style={nil}` renders `style=""`, so an optional style goes through a spread.
  defp st(v) when v in [nil, false], do: []
  defp st(v), do: [style: v]

  @doc false
  def num(v) when is_integer(v), do: Integer.to_string(v)

  def num(v) when is_float(v) do
    r = Float.round(v, 2)
    if r == Float.round(r), do: Integer.to_string(round(r)), else: Float.to_string(r)
  end

  @doc false
  def money(v) do
    v
    |> round()
    |> Integer.to_string()
    |> String.reverse()
    |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
    |> String.reverse()
    |> String.replace("-,", "-")
    |> then(&("$" <> &1))
  end

  @doc false
  def kilo(v) when v >= 1000, do: "$" <> Integer.to_string(round(v / 1000)) <> "k"
  def kilo(v), do: "$" <> num(v)

  # -- pt-BR formatters ---------------------------------------------------------------------------
  # The same outputs as the formatters of the same name in the `LedgerUI.Chart` hook, for the
  # server-rendered charts (`value_format={&Chart.format_k/1}`, `axis_format=...`).

  @doc """
  The pt-BR compact number without prefix (`brl_compact` is the one with `R$`): `12_000` -> `"12 mil"`,
  `1_500` -> `"1,5 mil"`, `2_600_000` -> `"2,6 mi"`, `40_000_000` -> `"40 mi"`; below 1000 the number as is
  (`"500"`). Hook name: `thousands_br`.
  """
  def format_thousands_br(v) do
    cond do
      abs(v) >= 1_000_000 -> dec(v / 1_000_000) <> " mi"
      abs(v) >= 1000 -> dec(v / 1000) <> " mil"
      true -> dec(v)
    end
  end

  @doc """
  `12_000` -> `"12k"`, `1_500` -> `"1,5k"` (decimal comma); below 1000 the number as is. Hook name: `k`.
  """
  def format_k(v), do: if(abs(v) >= 1000, do: dec(v / 1000) <> "k", else: dec(v))

  @doc """
  `12_000` -> `"R$ 12 mil"`, `1_500` -> `"R$ 1,5 mil"`, `500` -> `"R$ 500"`. Hook name: `brl_thousands`.
  """
  def format_brl_thousands(v) do
    "R$ " <> if(abs(v) >= 1000, do: dec(v / 1000) <> " mil", else: dec(v))
  end

  @doc """
  The compact pt-BR amount, one decimal only when needed: `850` -> `"R$ 850"`, `850_000` -> `"R$ 850 mil"`,
  `2_600_000` -> `"R$ 2,6 mi"`, `10_414_000` -> `"R$ 10,4 mi"`, `1_200_000_000` -> `"R$ 1,2 bi"`.
  Hook name: `brl_compact`.
  """
  def format_brl_compact(v) do
    a = abs(v)

    cond do
      a >= 1_000_000_000 -> "R$ " <> dec(v / 1_000_000_000) <> " bi"
      a >= 1_000_000 -> "R$ " <> dec(v / 1_000_000) <> " mi"
      a >= 1000 -> "R$ " <> dec(v / 1000) <> " mil"
      true -> "R$ " <> dec(v)
    end
  end

  @doc """
  The full amount with two decimals: `1234.56` -> `"R$ 1.234,56"`, `-5` -> `"-R$ 5,00"`.
  Hook name: `brl_full` (the hook's `brl` keeps its simpler output).
  """
  def format_brl_full(v) do
    cents = round(abs(v) * 100)
    int = cents |> div(100) |> Integer.to_string() |> group_br()
    frac = cents |> rem(100) |> Integer.to_string() |> String.pad_leading(2, "0")
    sign = if v < 0 and cents > 0, do: "-", else: ""
    "#{sign}R$ #{int},#{frac}"
  end

  # one decimal at most, comma separator: 1.5 -> "1,5", 12.0 -> "12"
  defp dec(v) do
    r = Float.round(v * 1.0, 1)

    if r == Float.round(r),
      do: Integer.to_string(round(r)),
      else: String.replace("#{r}", ".", ",")
  end

  defp group_br(digits) do
    digits |> String.reverse() |> String.replace(~r/(\d{3})(?=\d)/, "\\1.") |> String.reverse()
  end

  defp rng(min, max) when max == min, do: 1.0
  defp rng(min, max), do: max - min

  # -- line chart -------------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :labels, :list, default: [], doc: "X axis labels, one per point."

  attr :series, :list,
    default: [],
    doc:
      "`[%{name: .., values: [..], area: bool | %{opacity: n}, dashed: bool, dash_style: \"default\" | \"report\", color: css, band: %{lower: [..], upper: [..]}, band_opacity: n, band_label: text}]`. A `nil` in `values` is a point without data: the line breaks there (no 0 is drawn), the area does not fill it and the default tooltip shows an em dash. `area: true` is a flat fill of the series colour at 12%; `area: %{opacity: .16}` sets the opacity. `dash_style: \"ghost\"` is the comparison series of the Panelo chart: dashed `5 5` at 1.5px in `chart-ghost` (the colour when none is given), with a hollow end point (the current series has the solid one), a dashed legend swatch and a `ghost` dot in the tooltip. `dash_style: \"report\"` draws a dashed series at 2px with a `5 5` dash and its legend dash and hover dot in the series colour. `stroke: \"brand\"` draws the line in the brand gradient, from `ink` at the left to the accent, with an accent area that fades to nothing (`area: %{opacity: n}` sets its top). `band` is an uncertainty band (same length as `values`, `nil` outside it) drawn behind the lines, with a legend item `band_label` (default: the translated \"Uncertainty band\"). Without series only the empty container is rendered."

  attr :min, :any, default: nil, doc: "Lowest value of the axis (default: lowest of the data)."
  attr :max, :any, default: nil
  attr :ticks, :integer, default: 4, doc: "Gaps of the Y axis (`ticks + 1` grid lines)."
  attr :label_every, :integer, default: 1, doc: "Draw one X label every N points."

  attr :axis_width, :integer,
    default: nil,
    doc:
      "Left margin of the plot (room for the Y labels), in px. Default: the width of the longest Y label (at least 46)."

  attr :axis_side, :string,
    default: "start",
    values: ~w(start end),
    doc:
      "Side of the Y labels: `start` (left) or `end`, flush with the right edge; the margins of the plot follow (`axis_width` is then the right one)."

  attr :x_focus, :string,
    default: "text",
    values: ~w(text box),
    doc:
      "How the X label of the point in focus (the `pin`, or the one under the pointer) is marked: `text` makes it bold, `box` also draws a bordered box around it. With `box`, a point whose label is not drawn (`label_every`) marks the one before it, e.g. the month of a day."

  attr :split, :any,
    default: nil,
    doc:
      "`%{at: index, before: \"realizado\", after: \"projeção\"}`: a dashed vertical line between the points `at` and `at + 1`, with a text on each side (default: the translated \"actual\" / \"projection\")."

  attr :bands, :list,
    default: [],
    doc:
      "Vertical bands over the plot, on the X axis: `[%{from: 3, to: 5, tone: \"neg\"}]`. `from` / `to` are point indexes (inclusive; `from == to` is a band one slot wide); `tone` is `neg`, `warn`, `pos` or `info` (default); `opacity` defaults to `.15`. Drawn behind the lines, as `data-part=\"line-chart-range\"` (not to be confused with the uncertainty `band` of a series)."

  attr :width, :integer,
    default: nil,
    doc:
      "Fixed width of the server-rendered SVG, in px. Default (`nil`): fluid, the chart takes the width of its container from the first paint (the SVG is stretched, its height is `height`, strokes keep their CSS width, and the texts and end points show once the hook has measured the container, so nothing jumps). In the browser the hook re-lays the chart to the measured width of its container, so text and strokes keep their CSS size."

  attr :height, :integer,
    default: 250,
    doc: "Height of the chart in CSS pixels (the same on the server and after the hook measured)."

  attr :label, :string, default: nil, doc: "`aria-label` of the SVG."

  attr :title, :string,
    default: nil,
    doc:
      "Heading of the chart, in the row above it; the legend sits at its right (`legend_position=\"end\"`) or right after it (`\"start\"`)."

  attr :head, :string, default: nil, doc: "Big figure above the chart (`+$70,320`)."

  attr :head_size, :string,
    default: "lg",
    values: ~w(lg md),
    doc: "`lg`: 30px figure; `md`: 24px (the report card)."

  attr :sub, :string, default: nil, doc: "Muted text after the figure (`since January`)."

  slot :sub_content,
    doc:
      "Rich content after `sub` (before the delta), e.g. a coloured change in the middle of the text."

  attr :legend, :any,
    default: :auto,
    doc:
      "`:auto` (default; also `true`): legend only with more than one series, with a band legend item or with `legend_note`. `:always`: legend even with a single series. `:never` (or `false`): no legend. The strings `\"auto\"`, `\"always\"` and `\"never\"` are accepted."

  attr :legend_position, :string,
    default: "end",
    values: ~w(end start),
    doc:
      "Where the legend goes in the row of `title` / `head`: `end` (default) at the right edge, `start` right after the title."

  attr :legend_note, :string,
    default: nil,
    doc:
      "Free text in muted after the legend items (same size as the legend), e.g. `\"No projection · 7 months of history\"`. With `legend: :auto` it makes the legend show; `:never` hides it."

  attr :sub_delta, :string,
    default: nil,
    doc: "A change after the muted text (`+12,4%`), in bold and colored by `sub_delta_tone`."

  attr :sub_delta_tone, :string, default: "pos", values: ~w(pos neg)

  attr :pin, :integer, default: nil, doc: "Index whose guide and tooltip stay visible."

  attr :axis_format, :any,
    default: &__MODULE__.kilo/1,
    doc: "Function of a value for the Y labels."

  attr :value_format, :any,
    default: &__MODULE__.money/1,
    doc: "Function of a value for the tooltip."

  attr :tip, :any,
    default: nil,
    doc: "Function of an index returning tooltip rows `[[name, value, kind]]`."

  attr :tip_title, :any, default: nil, doc: "Function of an index returning the tooltip title."
  attr :class, :any, default: nil
  attr :rest, :global

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def line_chart(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, label: {:pt, "chart.line"})

    assigns =
      assigns
      |> assign(:geo, line_geo(assigns))
      |> assign(:c, %{
        svg: @svg,
        grid: [@grid, @ns],
        axis: @axis,
        axis_on: @axis_on,
        line: [@line, @ns],
        line_dashed: [@line_dashed, @ns],
        line_report: [@line_report, @ns],
        line_ghost: [@line_ghost, @ns],
        wipe: @wipe,
        fade: @fade,
        pop: @pop,
        tip: @tip,
        tip_cls: @tip_cls,
        focus: @svg_focus,
        pending: @pending,
        accent: @accent
      })
      |> assign(:head_class, @head_class[assigns.head_size])
      |> assign(
        :show_head,
        !!(assigns.title || assigns.head || assigns.sub || assigns.sub_content != [])
      )
      |> then(&assign(&1, :show_legend, show_legend?(&1)))
      # the legend items sit in the head row whenever there is one, unless `legend: :never`
      |> then(
        &assign(
          &1,
          :legend_on,
          &1.show_legend || (&1.show_head && legend_mode(&1.legend) != :never)
        )
      )

    # The geometry (`geo`: the SVG, the data and the config of the hook) comes from the data only: a
    # new `label` or `head` does not send it again. The classes are not sent again either.
    assigns =
      settle(assigns, changed0,
        geo: [
          :series,
          :labels,
          :width,
          :height,
          :min,
          :max,
          :ticks,
          :label_every,
          :axis_width,
          :axis_side,
          :x_focus,
          :id,
          :split,
          :bands,
          :pin,
          :axis_format,
          :value_format,
          :tip,
          :tip_title,
          :locale
        ],
        c: [],
        head_class: [:head_size],
        show_head: [:title, :head, :sub, :sub_content],
        show_legend: [:geo, :legend, :legend_note, :series],
        legend_on: [:geo, :legend, :legend_note, :series, :title, :head, :sub, :sub_content]
      )

    ~H"""
    <div
      :if={@show_head || @head || @sub || @show_legend}
      data-part="line-chart-head"
      class="flex flex-wrap items-start gap-2.5"
    >
      <b
        :if={@title}
        data-part="line-chart-heading"
        class="mb-2 text-sm leading-5 font-medium text-ink"
      >{@title}</b>
      <div
        :if={@head || @sub || @sub_content != [] || !@title}
        data-part="line-chart-title"
        class="mb-2 flex items-baseline gap-2.5"
      >
        <b
          data-part="line-chart-figure"
          data-head=""
          class={@head_class}
        >{@head}</b><span data-part="line-chart-sub" class="text-muted" data-sub="">{@sub}{render_slot(
          @sub_content
        )}
        <%= if @sub_delta do %>
          ·
          <span data-part="line-chart-delta" class={["font-semibold", delta_color(@sub_delta_tone)]}>{@sub_delta}</span>
        <% end %></span>
      </div>
      <span :if={@legend_position != "start"} class="min-w-0 flex-1"></span>
      <span
        :if={@legend_on}
        data-part="line-chart-legend"
        class="inline-flex items-center gap-4 text-[13px] text-ink-2"
        data-legend=""
      >
        <span
          :for={s <- @geo.legend}
          data-part="line-chart-legend-item"
          class="inline-flex items-center gap-[7px]"
        ><i
          :if={s.dashed && !s.band}
          data-part="line-chart-legend-dash"
          class={s.dash_class}
          {st(s.dash_style)}
        ></i><i
          :if={!s.dashed && !s.band}
          data-part="line-chart-legend-swatch"
          class="inline-block size-[9px] rounded-[2px]"
          style={"background:" <> s.color}
        ></i><i
          :if={s.band}
          data-part="line-chart-legend-band"
          class="inline-block h-[9px] w-3.5 rounded-[2px]"
          style={"background:" <> s.color <> ";opacity:.22"}
        ></i>{s.name}</span><span
          :if={@legend_note}
          data-part="line-chart-legend-note"
          class="text-muted"
        >{@legend_note}</span>
      </span>
    </div>
    <div
      id={@id}
      data-chart=""
      class={cx([@geo.svg && "group/line relative", @class])}
      phx-hook={@geo.svg && "LedgerUI.LineChart"}
      data-part="line-chart"
      data-lu-fluid={@geo.fluid && ""}
      data-lu-chart-data={@geo.json}
      data-lu-config={@geo.config}
      {@rest}
    >
      <svg
        :if={@geo.svg}
        data-part="line-chart-svg"
        class={[@c.svg, "max-h-[260px]", @c.focus]}
        viewBox={@geo.viewbox}
        preserveAspectRatio={@geo.fluid && "none"}
        style={@geo.fluid && "height:#{@geo.h}px;max-height:none"}
        role="img"
        tabindex="0"
        aria-label={@label}
      >
        <defs :if={@geo.brand}>
          <linearGradient
            id={@geo.brand.stroke}
            data-part="line-chart-brand-stroke"
            gradientUnits="userSpaceOnUse"
            x1={@geo.pl}
            x2={@geo.pl + @geo.iw}
            y1="0"
            y2="0"
          >
            <stop offset="0" style="stop-color:var(--lu-ink)" />
            <stop offset=".55" style="stop-color:var(--lu-accent)" />
          </linearGradient>
          <linearGradient id={@geo.brand.area} x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" style="stop-color:var(--lu-accent)" />
            <stop offset="1" style="stop-color:var(--lu-accent);stop-opacity:0" />
          </linearGradient>
        </defs>
        <%= for g <- @geo.grid do %>
          <line data-part="line-chart-gridline" class={@c.grid} x1={g.x1} x2={g.x2} y1={g.y} y2={g.y} />
          <text
            data-part="line-chart-axis"
            class={[@c.axis, @c.pending]}
            x={g.tx}
            y={g.ty}
            text-anchor="end"
          >
            {g.label}
          </text>
        <% end %>
        <rect
          :if={@geo.xbox}
          data-part="line-chart-x-box"
          class={["pointer-events-none fill-panel stroke-line-strong", @c.pending]}
          rx="8"
          x={@geo.xbox.x}
          y={@geo.xbox.y}
          width={@geo.xbox.w}
          height="26"
          {st(@geo.xbox.style)}
        />
        <text
          :for={l <- @geo.xlabels}
          data-part="line-chart-x-label"
          class={[@c.axis, @c.axis_on, @c.pending]}
          data-state={l.on && "on"}
          data-i={l.i}
          x={l.x}
          y={l.y}
          text-anchor="middle"
          {st(l.hidden && "display:none")}
        >
          {l.text}
        </text>
        <path
          :for={b <- @geo.bands}
          data-part="line-chart-band"
          class="stroke-none"
          data-s={b.s}
          d={b.d}
          fill={b.color}
          fill-opacity={b.opacity}
        />
        <rect
          :for={{r, ri} <- Enum.with_index(@geo.ranges)}
          data-part="line-chart-range"
          class="pointer-events-none"
          data-r={ri}
          data-tone={r.tone}
          x={r.x}
          y={@geo.pt}
          width={r.w}
          height={@geo.ih}
          fill={r.color}
          fill-opacity={r.opacity}
        />
        <%= if @geo.split do %>
          <line
            data-part="line-chart-split"
            class="stroke-chart-ghost [stroke-dasharray:3_3]"
            x1={@geo.split.x}
            x2={@geo.split.x}
            y1={@geo.pt}
            y2={@geo.pb}
          />
          <text
            data-part="line-chart-split-label"
            data-side="before"
            class={["fill-muted font-sans text-[11px]", @c.pending]}
            x={@geo.split.xb}
            y={@geo.split.y}
            text-anchor="end"
          >
            {@geo.split.before}
          </text>
          <text
            data-part="line-chart-split-label"
            data-side="after"
            class={["fill-ink-2 font-sans text-[11px] font-medium", @c.pending]}
            x={@geo.split.xa}
            y={@geo.split.y}
          >
            {@geo.split.after}
          </text>
        <% end %>
        <%= for s <- @geo.lines do %>
          <path
            :if={s.area}
            data-part="line-chart-area"
            class={@c.fade}
            d={s.area}
            fill={s.area_fill}
            fill-opacity={s.area_opacity}
          />
          <path
            data-part="line-chart-line"
            class={[
              cond do
                s.report -> @c.line_report
                s.ghost -> @c.line_ghost
                s.dashed -> @c.line_dashed
                true -> @c.line
              end,
              @c.wipe
            ]}
            d={s.d}
            style={s.brand || "stroke:" <> s.color}
          />
          <circle
            :if={!s.dashed || s.ghost}
            data-part="line-chart-endpoint"
            data-ghost={s.ghost && ""}
            style={is_nil(s.ex) && "display:none"}
            class={[
              if(s.ghost,
                do: "fill-panel stroke-chart-ghost [stroke-width:1.5]",
                else: "fill-accent-500 stroke-panel [stroke-width:2.5]"
              ),
              @c.pop,
              @c.pending
            ]}
            cx={s.ex}
            cy={s.ey}
            r={if s.ghost, do: "3.5", else: "4"}
          />
        <% end %>
        <g data-part="line-chart-hover" {st(@geo.hover_style)}>
          <line
            data-part="line-chart-guide"
            class={[
              "[stroke-dasharray:3_3]",
              if(@geo.brand, do: "stroke-accent-500", else: "stroke-chart-ghost")
            ]}
            y1={@geo.pt}
            y2={@geo.pb}
            x1={@geo.pin && @geo.pin.x}
            x2={@geo.pin && @geo.pin.x}
          />
          <circle
            :for={{s, si} <- Enum.with_index(@geo.lines)}
            data-part="line-chart-dot"
            class={
              cond do
                s.report -> "fill-panel [stroke-width:1.5]"
                s.dashed -> "fill-panel stroke-chart-ghost [stroke-width:1.5]"
                true -> "fill-panel stroke-accent-500 [stroke-width:2.5]"
              end
            }
            data-s={si}
            r={if s.dashed, do: "3.5", else: "6"}
            cx={@geo.pin && @geo.pin.x}
            cy={@geo.pin && Enum.at(@geo.pin.ys, si)}
            style={dot_style(@geo.pin, si, s)}
          />
        </g>
        <rect
          data-part="line-chart-hit"
          class="cursor-crosshair"
          x={@geo.pl}
          y={@geo.pt}
          width={@geo.iw}
          height={@geo.ih}
          fill="transparent"
        />
      </svg>
      <div
        :if={@geo.svg}
        data-part="line-chart-tip"
        class={@c.tip}
        role="status"
        aria-live="polite"
        {st(@geo.tip_style)}
      >
        <%= if @geo.pin do %>
          <b data-part="line-chart-tip-title" class={@c.tip_cls["title"]}>{@geo.pin.title}</b>
          <div
            :for={[name, value, kind] <- @geo.pin.rows}
            data-part="line-chart-tip-row"
            class={@c.tip_cls["row"]}
          >
            <i
              data-part="line-chart-tip-dot"
              class={[@c.tip_cls["dot"], tip_kind_class(@c.tip_cls["kinds"], kind)]}
              {st(tip_kind_style(kind))}
            ></i><span
              data-part="line-chart-tip-name"
              class={@c.tip_cls["name"]}
            >{name}</span><em data-part="line-chart-tip-value" class={@c.tip_cls["value"]}>{value}</em>
          </div>
        <% end %>
      </div>
    </div>
    """
  end

  defp delta_color("neg"), do: "text-neg"
  defp delta_color(_), do: "text-pos"

  defp legend_mode(v) when v in [false, :never, "never"], do: :never
  defp legend_mode(v) when v in [:always, "always"], do: :always
  defp legend_mode(_), do: :auto

  defp show_legend?(a) do
    case legend_mode(a.legend) do
      :never -> false
      :always -> true
      :auto -> length(a.series) > 1 || a.geo.band_legend || a.legend_note not in [nil, ""]
    end
  end

  defp line_geo(%{series: []} = a) do
    %{
      svg: false,
      legend: [],
      json: nil,
      grid: [],
      xlabels: [],
      lines: [],
      bands: [],
      ranges: [],
      split: nil,
      brand: nil,
      xbox: nil,
      band_legend: false,
      pin: nil,
      hover_style: nil,
      tip_style: nil,
      config: nil,
      fluid: false,
      h: a.height,
      pt: a.height,
      pb: 0,
      pl: 0,
      iw: 0,
      ih: 0,
      viewbox: nil
    }
  end

  defp line_geo(a) do
    box? = a.x_focus == "box"
    end? = a.axis_side == "end"
    # with the box, the X labels need its height
    {w, h, pt, pb} = {a.width || @default_width, a.height, 12, if(box?, do: 36, else: 26)}
    n = length(a.labels)

    # a `nil` value is a point without data: it breaks the line and takes no part in the axis range
    # the uncertainty bands (`band.lower` / `band.upper`) are part of the domain, so they stay inside the plot
    all =
      a.series
      |> Enum.flat_map(fn s -> s.values ++ band_limits(s[:band]) end)
      |> Enum.reject(&is_nil/1)

    {lo, hi} = if all == [], do: {0, 1}, else: {Enum.min(all), Enum.max(all)}
    min = a.min || lo
    max = a.max || hi
    range = rng(min, max)

    # the Y labels first: the left margin is the width of the longest one (46px at least)
    tick_labels = for t <- 0..a.ticks, do: a.axis_format.(min + (max - min) * t / a.ticks)
    axis = a.axis_width || axis_margin(tick_labels)
    {pl, pr} = if end?, do: {14, axis}, else: {axis, 14}
    iw = w - pl - pr
    ih = h - pt - pb
    x = fn i -> if n == 1, do: pl + iw / 2, else: pl + i * iw / (n - 1) end
    y = fn v -> pt + ih - (v - min) / range * ih end

    grid =
      for {t, label} <- Enum.zip(0..a.ticks, tick_labels) do
        v = min + (max - min) * t / a.ticks
        yy = y.(v)

        %{
          x1: pl,
          x2: w - pr,
          y: num(yy * 1.0),
          tx: if(end?, do: w, else: pl - 8),
          ty: num(yy + 4.0),
          label: label
        }
      end

    xlabels =
      a.labels
      |> Enum.with_index()
      |> Enum.filter(fn {_, i} -> rem(i, a.label_every) == 0 or i == n - 1 end)
      |> then(&if(box?, do: &1, else: prune_xlabels(&1, x)))
      |> Enum.map(fn {l, i} ->
        %{
          i: i,
          x: num(x.(i) * 1.0),
          y: h - if(box?, do: 10, else: 6),
          text: l,
          on: a.pin == i,
          hidden: false
        }
      end)

    xlabels = if box?, do: xlabels |> mark_period(a.pin) |> hide_xlabels(x), else: xlabels
    xbox = if box?, do: x_box(Enum.find(xlabels, & &1.on), h)

    brand =
      if Enum.any?(a.series, &brand_stroke?/1),
        do: %{stroke: "#{a.id}-brand-stroke", area: "#{a.id}-brand-area"}

    lines =
      Enum.map(a.series, fn s ->
        pts =
          s.values
          |> Enum.with_index()
          |> Enum.map(fn
            {nil, _} -> nil
            {v, i} -> {x.(i), y.(v)}
          end)

        runs = pts |> Enum.chunk_by(&is_nil/1) |> Enum.reject(&(hd(&1) == nil))
        holes? = Enum.any?(pts, &is_nil/1)
        ds = Enum.map(runs, &run_path(&1, holes?))
        last = pts |> Enum.reject(&is_nil/1) |> List.last()

        {area_fill, area_opacity} =
          if brand_stroke?(s) and s[:area],
            do: {"url(##{brand.area})", brand_area_opacity(s[:area])},
            else: area_paint(s[:area], tok(s[:color]) || @accent)

        area =
          if s[:area] && runs != [] do
            runs
            |> Enum.zip(ds)
            |> Enum.map_join(" ", fn {run, d} ->
              {lx, _} = List.last(run)
              {fx, _} = hd(run)
              "#{d} L#{num(lx * 1.0)} #{pt + ih} L#{num(fx * 1.0)} #{pt + ih}Z"
            end)
          end

        %{
          d: Enum.join(ds, " "),
          area: area,
          dashed: !!s[:dashed],
          report: !!s[:dashed] && s[:dash_style] == "report",
          ghost: !!s[:dashed] && s[:dash_style] == "ghost",
          area_fill: area_fill,
          area_opacity: area_opacity,
          brand: brand_stroke?(s) && "stroke:url(##{brand.stroke})",
          color:
            tok(s[:color]) ||
              if(s[:dashed] && s[:dash_style] == "ghost",
                do: "var(--lu-chart-ghost)",
                else: @accent
              ),
          ex: last && num(elem(last, 0) * 1.0),
          ey: last && num(elem(last, 1) * 1.0)
        }
      end)

    bands = line_bands(a.series, x, y, a.locale)
    ranges = line_ranges(a.bands, x, n, iw)
    split = line_split(a.split, x, pt, a.locale)

    tip = a.tip || fn i -> default_tip(a.series, i, a.value_format, a.locale) end
    tip_title = a.tip_title || fn i -> Enum.at(a.labels, i) end
    tips = for i <- 0..(n - 1)//1, do: %{title: tip_title.(i), rows: tip.(i)}

    pin =
      case a.pin do
        nil ->
          nil

        i ->
          gx = x.(i)

          ys =
            Enum.map(a.series, fn s ->
              case Enum.at(s.values, i) do
                nil -> nil
                v -> y.(v)
              end
            end)

          %{
            title: tip_title.(i),
            rows: tip.(i),
            x: num(gx * 1.0),
            ys: Enum.map(ys, &(&1 && num(&1 * 1.0))),
            hover_style: nil,
            tip_style: tip_style(gx, Enum.find(ys, h / 2, & &1), w, h)
          }
      end

    json =
      %{
        w: w,
        h: h,
        pl: pl,
        pr: pr,
        pt: pt,
        pb: pb,
        iw: iw,
        ih: ih,
        min: min,
        max: max,
        ticks: a.ticks,
        label_every: a.label_every,
        pin: a.pin,
        values: Enum.map(a.series, & &1.values),
        area: Enum.map(a.series, &(!!&1[:area])),
        grid_labels: Enum.map(grid, & &1.label),
        xs: Enum.map(0..(n - 1)//1, &Float.round(x.(&1) * 1.0, 2)),
        ys:
          Enum.map(a.series, fn s ->
            Enum.map(s.values, &(&1 && Float.round(y.(&1) * 1.0, 2)))
          end),
        dashed: Enum.map(a.series, &(!!&1[:dashed])),
        ghost: Enum.map(a.series, &(!!&1[:dashed] && &1[:dash_style] == "ghost")),
        tips: tips
      }
      |> put_band_json(a.series, bands)
      |> put_split_json(a.split)
      |> then(&if(end?, do: Map.put(&1, :axis_end, true), else: &1))
      |> then(&if(box?, do: Map.put(&1, :x_box, true), else: &1))
      |> Map.put(:ranges, Enum.map(ranges, &Map.take(&1, [:from, :to])))
      |> Jason.encode!()

    legend =
      a.series
      |> Enum.filter(& &1[:name])
      |> Enum.map(fn s ->
        color = tok(s[:color]) || @accent
        report = !!s[:dashed] && s[:dash_style] == "report"

        %{
          name: s.name,
          dashed: !!s[:dashed],
          band: false,
          color: color,
          dash_class:
            if(report,
              do: "inline-block w-4 border-t-2 border-dashed",
              else: "inline-block w-3.5 border-t-[1.5px] border-dashed border-chart-ghost"
            ),
          dash_style: report && "border-color:" <> color
        }
      end)

    band_items =
      for b <- bands,
          do: %{
            name: b.label,
            dashed: false,
            band: true,
            color: b.color,
            dash_class: nil,
            dash_style: nil
          }

    %{
      svg: true,
      fluid: is_nil(a.width),
      h: h,
      viewbox: "0 0 #{w} #{h}",
      grid: grid,
      xlabels: xlabels,
      lines: lines,
      bands: bands,
      ranges: ranges,
      split: split,
      brand: brand,
      xbox: xbox,
      band_legend: band_items != [],
      pin: pin,
      hover_style: if(pin, do: nil, else: "display:none"),
      tip_style: (pin && pin.tip_style) || "display:none",
      json: json,
      config: @tip_cls_json,
      legend: legend ++ band_items,
      pl: pl,
      pt: pt,
      pb: pt + ih,
      iw: iw,
      ih: ih
    }
  end

  defp brand_stroke?(s), do: to_string(s[:stroke]) == "brand" and !s[:dashed]

  defp brand_area_opacity(%{opacity: o}) when is_number(o), do: o
  defp brand_area_opacity(_), do: 0.24

  # `x_focus="box"`: the label in focus is the one of the point or, when it is not drawn, the one before it (the same
  # rule as `periodLabel` of the hook)
  defp mark_period(labels, nil), do: labels

  defp mark_period(labels, pin) do
    shown = Enum.reject(labels, &(to_string(&1.text) == ""))
    on = shown |> Enum.filter(&(&1.i <= pin)) |> List.last() || List.first(shown)
    Enum.map(labels, &%{&1 | on: on != nil and &1.i == on.i})
  end

  # about 6.8px a character (bold) and 10px on each side; the hook redoes it with the measured text
  defp x_box(nil, h), do: %{x: 0, y: h - 27, w: 0, style: "display:none"}

  defp x_box(label, h) do
    w = String.length(to_string(label.text)) * 6.8 + 20
    {x, _} = Float.parse(label.x)
    %{x: num(x - w / 2), y: h - 27, w: num(w), style: nil}
  end

  @range_tones %{
    "neg" => "var(--lu-neg)",
    "warn" => "var(--lu-warn)",
    "pos" => "var(--lu-pos)",
    "info" => "var(--lu-info)"
  }

  # `bands: [%{from: i, to: j, tone: ..}]`: a vertical strip from the point `i` to the point `j` (a single
  # index is one slot wide). Same geometry as the hook (`ranges` in the JSON): it only moves the x and width.
  defp line_ranges(bands, x, n, iw) do
    slot = if n > 1, do: iw / (n - 1), else: iw

    for b <- bands || [],
        i0 = b[:from],
        i1 = b[:to] || i0,
        is_integer(i0) and is_integer(i1) do
      {lo, hi} = if i0 <= i1, do: {i0, i1}, else: {i1, i0}
      {x0, x1} = {x.(lo), x.(hi)}
      {x0, x1} = if x0 == x1, do: {x0 - slot / 2, x1 + slot / 2}, else: {x0, x1}
      tone = to_string(b[:tone] || "info")

      %{
        from: lo,
        to: hi,
        tone: tone,
        x: num(x0 * 1.0),
        w: num(max(x1 - x0, 0) * 1.0),
        color: Map.get(@range_tones, tone, @range_tones["info"]),
        opacity: b[:opacity] || 0.15
      }
    end
  end

  # X labels from the last to the first: one that would touch the one kept after it is not drawn
  # (about 6.4px a character plus 8px of air; the hook redoes this with the measured text widths).
  # A label with no text takes no room.
  defp prune_xlabels(labels, x) do
    {blank, named} = Enum.split_with(labels, fn {l, _} -> to_string(l) == "" end)
    Enum.sort_by(blank ++ prune_named(named, x), &elem(&1, 1))
  end

  # With `x_focus="box"` every label is in the SVG, because any of them can come into focus: the ones with no room are
  # hidden (the label in focus stays, and the ones it would touch go).
  defp hide_xlabels(labels, x) do
    kept = labels |> Enum.map(&{&1.text, &1.i}) |> prune_xlabels(x) |> MapSet.new(&elem(&1, 1))
    on = Enum.find(labels, & &1.on)

    Enum.map(labels, fn l ->
      %{l | hidden: !l.on and (!MapSet.member?(kept, l.i) or touches?(l, on, x))}
    end)
  end

  defp touches?(_label, nil, _x), do: false

  defp touches?(l, on, x),
    do:
      to_string(l.text) != "" and
        abs(x.(l.i) - x.(on.i)) <
          (String.length(to_string(l.text)) + String.length(to_string(on.text))) * 3.2 + 10

  defp prune_named(labels, x) do
    labels
    |> Enum.reverse()
    |> Enum.reduce([], fn {l, i} = item, kept ->
      half = String.length(to_string(l)) * 3.2

      case kept do
        [] ->
          [{item, x.(i), half}]

        [{_, kx, khalf} | _] ->
          if kx - x.(i) >= khalf + half + 8, do: [{item, x.(i), half} | kept], else: kept
      end
    end)
    |> Enum.map(&elem(&1, 0))
  end

  defp band_limits(%{} = band), do: List.wrap(band[:lower]) ++ List.wrap(band[:upper])
  defp band_limits(_), do: []

  # room for the widest Y label (tabular 11.5px text ~6.6px per char, 8px gap to the grid, 2px spare)
  defp axis_margin(labels) do
    chars = labels |> Enum.map(&String.length(to_string(&1))) |> Enum.max(fn -> 0 end)
    max(46, ceil(chars * 6.6) + 10)
  end

  # `area: true` is a flat fill of the series colour at 12% (Panelo); `area: %{opacity: n}` sets the opacity
  defp area_paint(true, color), do: {color, 0.12}
  defp area_paint(%{} = area, color), do: {color, area[:opacity] || 0.16}
  defp area_paint(_, _color), do: {nil, nil}

  defp put_band_json(json, series, bands) do
    if bands == [] do
      json
    else
      by_s = Map.new(bands, &{&1.s, &1})

      Map.put(
        json,
        :band,
        series
        |> Enum.with_index()
        |> Enum.map(fn {_, si} -> by_s[si] && %{lower: by_s[si].lower, upper: by_s[si].upper} end)
      )
    end
  end

  defp put_split_json(json, nil), do: json
  defp put_split_json(json, split), do: Map.put(json, :split, %{at: split[:at]})

  # Uncertainty band of a series: a closed path forward along `upper` and back along `lower`, for each run of
  # points that have both limits (a `nil` limit is outside the band).
  defp line_bands(series, x, y, locale) do
    series
    |> Enum.with_index()
    |> Enum.flat_map(fn {s, si} ->
      case s[:band] do
        %{lower: lo, upper: up} when is_list(lo) and is_list(up) ->
          pts =
            lo
            |> Enum.zip(up)
            |> Enum.with_index()
            |> Enum.map(fn
              {{l, u}, i} when not is_nil(l) and not is_nil(u) -> {{x.(i), y.(u)}, {x.(i), y.(l)}}
              _ -> nil
            end)

          runs = pts |> Enum.chunk_by(&is_nil/1) |> Enum.reject(&(hd(&1) == nil))

          d =
            Enum.map_join(runs, " ", fn run ->
              upper = Enum.map(run, &elem(&1, 0))
              lower = run |> Enum.map(&elem(&1, 1)) |> Enum.reverse()
              smooth(upper) <> " " <> String.replace_prefix(smooth(lower), "M", "L") <> " Z"
            end)

          [
            %{
              s: si,
              d: d,
              color: tok(s[:color]) || @accent,
              opacity: s[:band_opacity] || s.band[:opacity] || 0.13,
              label: s[:band_label] || s.band[:label] || I18n.t("chart.band", locale),
              lower: lo,
              upper: up
            }
          ]

        _ ->
          []
      end
    end)
  end

  defp line_split(nil, _x, _pt, _locale), do: nil

  defp line_split(%{at: at} = sp, x, pt, locale) do
    gx = (x.(at) + x.(at + 1)) / 2

    %{
      x: num(gx * 1.0),
      xb: num((gx - 6) * 1.0),
      xa: num((gx + 6) * 1.0),
      y: pt + 8,
      before: sp[:before] || I18n.t("chart.split_before", locale),
      after: sp[:after] || I18n.t("chart.split_after", locale)
    }
  end

  defp dot_style(pin, si, s) do
    hidden = pin && is_nil(Enum.at(pin.ys, si))

    case Enum.filter([s.report && "stroke:" <> s.color, hidden && "display:none"], & &1) do
      [] -> nil
      parts -> Enum.join(parts, ";")
    end
  end

  # `band` is the translucent dot of an uncertainty row (accent, or `band:<css colour>`), inline style
  defp tip_kind_class(_kinds, "band" <> _), do: nil
  defp tip_kind_class(kinds, kind), do: kinds[kind]

  defp tip_kind_style("band:" <> color),
    do: "background:color-mix(in srgb," <> color <> " 30%,transparent)"

  defp tip_kind_style("band"), do: tip_kind_style("band:" <> @accent)
  defp tip_kind_style(_), do: nil

  defp tip_style(gx, gy, w, h) do
    "left:#{num(gx / w * 100)}%;top:#{num(gy / h * 100)}%;transform:translate(calc(-100% - 14px),calc(-100% - 8px))"
  end

  # a point without data (`nil`) shows an em dash
  defp default_tip(series, i, fmt, locale) do
    Enum.flat_map(series, fn s ->
      row = [
        s[:name],
        tip_value(Enum.at(s.values, i), fmt),
        if(s[:dashed], do: "ghost", else: "acc")
      ]

      with %{lower: lo, upper: up} <- s[:band],
           l when not is_nil(l) <- Enum.at(lo, i),
           u when not is_nil(u) <- Enum.at(up, i) do
        label = s[:band_label] || s.band[:label] || I18n.t("chart.band", locale)
        [row, [label, fmt.(l) <> " \u2013 " <> fmt.(u), "band:" <> (tok(s[:color]) || @accent)]]
      else
        _ -> [row]
      end
    end)
  end

  defp tip_value(nil, _fmt), do: "\u2014"
  defp tip_value(v, fmt), do: fmt.(v)

  # one run of consecutive points; with holes in the series a lone point is a zero-length line,
  # so its round cap still shows it
  defp run_path([{x, y}], true), do: "#{smooth([{x, y}])} L#{num(x * 1.0)} #{num(y * 1.0)}"
  defp run_path(run, _holes?), do: smooth(run)

  defp smooth([{x0, y0} | rest]) do
    {d, _} =
      Enum.reduce(rest, {"M#{num(x0 * 1.0)} #{num(y0 * 1.0)}", {x0, y0}}, fn {x1, y1},
                                                                             {acc, {px, py}} ->
        cx = (px + x1) / 2

        {"#{acc} C#{num(cx * 1.0)} #{num(py * 1.0)} #{num(cx * 1.0)} #{num(y1 * 1.0)} #{num(x1 * 1.0)} #{num(y1 * 1.0)}",
         {x1, y1}}
      end)

    d
  end

  # -- donut chart ------------------------------------------------------------------------------

  # a segment carries the SVG transform rotate(-90 90 90): its pivot is the viewBox origin; `data-state=dim`
  # (hook) fades the others while one is hovered
  @donut_seg "cursor-pointer [transform-box:view-box] [transform-origin:0_0] transition-[opacity,stroke-width] duration-150 " <>
               "data-[state=dim]:opacity-[.28]! motion-reduce:animate-none"
  @donut_row "flex cursor-default items-center gap-2.5 rounded-md border-t border-line px-1 py-[9px] text-sm " <>
               "transition-colors duration-[120ms] data-[state=on]:bg-hover"
  # the report canvas rows: no divider on the first one, 13px, 7px of padding
  @donut_row_canvas "flex cursor-default items-center gap-2 border-t border-line py-[7px] text-[13px] text-ink-2 first:border-t-0 " <>
                      "transition-colors duration-[120ms] data-[state=on]:bg-hover"

  attr :id, :string, required: true

  attr :segments, :list,
    default: [],
    doc:
      "`[%{name: .., value: number, color: css, display: \"$96,900\"}]`. Empty: only the container."

  attr :center_label, :string, default: nil
  attr :center_value, :string, default: nil

  attr :center_upcase, :boolean,
    default: false,
    doc: "Write the centre label in capitals (`JAN-OUT/2026`)."

  attr :center_size, :string,
    default: "md",
    values: ~w(md sm),
    doc: "`md`: 24px centre value; `sm`: 19px (the report card)."

  attr :label, :string, default: nil

  attr :layout, :string,
    default: "stack",
    values: ~w(stack side),
    doc:
      "`stack`: the ring centred, the rows below. `side`: the ring on the left and the rows on the right (they wrap below when there is no room); the rows take the report canvas style."

  attr :size, :integer, default: 180, doc: "Side of the ring, in px."
  attr :thickness, :integer, default: 14, doc: "Stroke width of the ring, in px."

  attr :percent_precision, :integer,
    default: 1,
    doc:
      "Decimals of the share (`0`: `52%`). The separator follows the locale (`52,1%` in `pt_BR`)."

  attr :rows_style, :string,
    default: nil,
    values: [nil, "default", "canvas"],
    doc:
      "Look of the plan rows: `canvas` is the report one (no divider on the first row, 13px, 7px padding); default: `canvas` with `layout=\"side\"`, `default` otherwise."

  attr :rows, :boolean,
    default: true,
    doc: "Draw the plan rows (name, value and share) under the ring."

  attr :loop, :boolean,
    default: false,
    doc:
      "The canvas loop: the ring fades in and spins in again every 7s (`mo-donut`, `mo-dspin`)."

  attr :value_format, :any, default: &__MODULE__.money/1
  attr :class, :any, default: nil
  attr :rest, :global

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def donut_chart(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, label: {:pt, "chart.distribution"}, center_label: "chart.total")

    segs = donut_segments(assigns)
    total = Enum.reduce(assigns.segments, 0, &(&1.value + &2))
    side? = assigns.layout == "side"
    canvas_rows? = (assigns.rows_style || if(side?, do: "canvas", else: "default")) == "canvas"
    c = assigns.size / 2

    assigns =
      assigns
      |> assign(:segs, segs)
      |> assign(:viewbox, "0 0 #{assigns.size} #{assigns.size}")
      |> assign(:cx, num(c))
      |> assign(:r, num(c - assigns.thickness / 2 - 13))
      |> assign(:rotate, "rotate(-90 #{num(c)} #{num(c)})")
      |> assign(:side?, side?)
      |> assign(
        :ring_class,
        if(side?,
          do: ["relative flex-none", assigns.class],
          else: ["relative mx-auto mt-1 mb-3 size-[180px]", assigns.class]
        )
      )
      |> assign(
        :ring_style,
        if(assigns.size != 180 or side?, do: "width:#{assigns.size}px;height:#{assigns.size}px")
      )
      |> assign(:seg_class, [
        @donut_seg,
        if(assigns.loop,
          do: "animate-[mo-donut_7s_ease-out_infinite]",
          else: "animate-[mo-donut_7s_ease-out]"
        )
      ])
      |> assign(:row_class, if(canvas_rows?, do: @donut_row_canvas, else: @donut_row))
      |> assign(
        :value_class,
        if(canvas_rows?,
          do: "ml-auto font-medium text-ink tabular-nums",
          else: "ml-auto font-semibold tabular-nums"
        )
      )
      |> assign(
        :percent_class,
        if(canvas_rows?,
          do: "w-11 text-right text-muted tabular-nums",
          else: "w-[52px] text-right text-[13px] text-muted tabular-nums"
        )
      )
      |> assign(
        :center_label_class,
        [
          "text-[11px] font-medium text-muted",
          assigns.center_upcase && "tracking-[.08em] uppercase"
        ]
      )
      |> assign(
        :center_value_class,
        if(assigns.center_size == "sm",
          do: "text-[19px] leading-6 font-semibold tracking-[-.02em] tabular-nums",
          else: "text-[24px] leading-[30px] font-semibold tracking-[-.02em] tabular-nums"
        )
      )
      |> assign(
        :center_value,
        assigns.center_value || (total > 0 && assigns.value_format.(total)) || ""
      )

    # `segs` and `center_value` are data: they are sent every time. The geometry and the classes
    # hang from the attrs.
    assigns =
      settle(assigns, changed0,
        viewbox: [:size],
        cx: [:size],
        r: [:size, :thickness],
        rotate: [:size],
        side?: [:layout],
        ring_class: [:layout, :class],
        ring_style: [:size, :layout],
        seg_class: [:loop],
        row_class: [:rows_style, :layout],
        value_class: [:rows_style, :layout],
        percent_class: [:rows_style, :layout],
        center_label_class: [:center_upcase],
        center_value_class: [:center_size]
      )

    ~H"""
    <%= if @side? do %>
      <div
        data-part="donut-chart-side"
        class="flex flex-wrap items-center justify-center gap-[22px]"
      >
        <.donut_ring
          center_label={@center_label}
          center_label_class={@center_label_class}
          center_value={@center_value}
          center_value_class={@center_value_class}
          cx={@cx}
          id={@id}
          label={@label}
          loop={@loop}
          r={@r}
          rest={@rest}
          ring_class={@ring_class}
          ring_style={@ring_style}
          rotate={@rotate}
          seg_class={@seg_class}
          segs={@segs}
          thickness={@thickness}
          viewbox={@viewbox}
        />
        <div :if={@rows} data-part="donut-chart-rows" class="flex min-w-[250px] flex-1 flex-col">
          <.donut_rows
            percent_class={@percent_class}
            row_class={@row_class}
            segs={@segs}
            value_class={@value_class}
          />
        </div>
      </div>
    <% else %>
      <.donut_ring
        center_label={@center_label}
        center_label_class={@center_label_class}
        center_value={@center_value}
        center_value_class={@center_value_class}
        cx={@cx}
        id={@id}
        label={@label}
        loop={@loop}
        r={@r}
        rest={@rest}
        ring_class={@ring_class}
        ring_style={@ring_style}
        rotate={@rotate}
        seg_class={@seg_class}
        segs={@segs}
        thickness={@thickness}
        viewbox={@viewbox}
      />
      <.donut_rows
        :if={@rows}
        percent_class={@percent_class}
        row_class={@row_class}
        segs={@segs}
        value_class={@value_class}
      />
    <% end %>
    """
  end

  defp donut_ring(assigns) do
    ~H"""
    <div
      id={@id}
      class={cx(@ring_class)}
      data-donut=""
      phx-hook="LedgerUI.DonutChart"
      data-part="donut-chart"
      {st(@ring_style)}
      {@rest}
    >
      <%= if @segs != [] do %>
        <svg
          data-part="donut-chart-svg"
          viewBox={@viewbox}
          class={[
            "size-full motion-reduce:animate-none",
            if(@loop,
              do: "animate-[mo-dspin_7s_cubic-bezier(.2,.8,.2,1)_infinite]",
              else: "animate-[mo-dspin_7s_cubic-bezier(.2,.8,.2,1)]"
            )
          ]}
          role="img"
          aria-label={@label}
        >
          <circle
            :for={s <- @segs}
            data-part="donut-chart-segment"
            class={@seg_class}
            data-i={s.i}
            cx={@cx}
            cy={@cx}
            r={@r}
            fill="none"
            stroke={s.color}
            stroke-width={@thickness}
            stroke-linecap="round"
            stroke-dasharray={s.dash}
            stroke-dashoffset={s.offset}
            transform={@rotate}
          />
        </svg>
        <div
          data-part="donut-chart-center"
          class="pointer-events-none absolute inset-0 flex flex-col items-center justify-center"
        >
          <span
            data-part="donut-chart-center-label"
            class={@center_label_class}
            data-k
            data-lu-default={@center_label}
          >{@center_label}</span><b
            data-part="donut-chart-center-value"
            class={@center_value_class}
            data-v
            data-lu-default={@center_value}
          >{@center_value}</b>
        </div>
      <% end %>
    </div>
    """
  end

  defp donut_rows(assigns) do
    ~H"""
    <div
      :for={s <- @segs}
      data-part="donut-chart-row"
      class={@row_class}
      data-row={s.i}
    >
      <i
        data-part="donut-chart-swatch"
        class="size-[9px] rounded-[2px]"
        style={"background:" <> s.color}
      ></i>{s.name}<span
        data-part="donut-chart-value"
        class={@value_class}
      >{s.display}</span><span
        data-part="donut-chart-percent"
        class={@percent_class}
      >{s.percent}%</span>
    </div>
    """
  end

  defp donut_segments(%{segments: []}), do: []

  defp donut_segments(a) do
    total = Enum.reduce(a.segments, 0, &(&1.value + &2))
    r = a.size / 2 - a.thickness / 2 - 13
    c = 2 * :math.pi() * r
    gap = a.thickness / 2
    sep = I18n.t("format.decimal_sep", a.locale)

    {segs, _} =
      a.segments
      |> Enum.with_index()
      |> Enum.map_reduce(0.0, fn {s, i}, off ->
        share = s.value / total
        len = share * c - gap

        seg = %{
          i: i,
          name: s.name,
          color: tok(s[:color]) || Enum.at(@chart_colors, rem(i, length(@chart_colors))),
          display: s[:display] || a.value_format.(s.value),
          percent: percent(share * 100, a.percent_precision, sep),
          dash: "#{num(Float.round(len, 3))} #{num(Float.round(c - len, 3))}",
          offset: num(Float.round(-off, 3))
        }

        {seg, off + share * c}
      end)

    segs
  end

  defp percent(v, precision, sep) do
    text = num(Float.round(v * 1.0, precision))
    String.replace(text, ".", sep)
  end

  # -- waterfall chart --------------------------------------------------------------------------

  @doc false
  def wf_axis(0), do: "$0"
  def wf_axis(v), do: "$" <> num(v / 1000) <> "k"

  attr :id, :string, default: nil

  attr :steps, :list,
    default: [],
    doc:
      "`[%{name:, value:, label:, color:, total: bool}]`: a step moves the running total, `total` starts from zero."

  attr :max, :integer, default: 30_000, doc: "Top of the Y axis."
  attr :ticks, :integer, default: 3, doc: "Gaps of the Y axis."
  attr :label, :string, default: nil, doc: "`aria-label` of the SVG."
  attr :axis_format, :any, default: &__MODULE__.wf_axis/1

  attr :loop, :boolean,
    default: false,
    doc: "The canvas demo: the bars grow again and again (`mo-bar`) instead of once."

  attr :class, :any, default: nil
  attr :rest, :global

  # each bar grows from its base, once
  @wf_bar "[transform-box:fill-box] origin-bottom transition-transform duration-700 ease-[cubic-bezier(.2,.8,.2,1)] " <>
            "starting:scale-y-0 motion-reduce:transition-none"
  @wf_bar_loop "[transform-box:fill-box] origin-bottom animate-[mo-bar_6s_cubic-bezier(.2,.8,.2,1)_infinite] [animation-fill-mode:both] motion-reduce:animate-none"

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def waterfall_chart(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, label: {:pt, "chart.waterfall"})

    assigns =
      assigns
      |> assign(:wf, waterfall_geo(assigns))
      |> assign(
        svg: @svg,
        grid: [@grid, @ns],
        axis: @axis,
        axis_strong: @axis_strong,
        bar: if(assigns.loop, do: @wf_bar_loop, else: @wf_bar)
      )

    assigns =
      settle(assigns, changed0,
        svg: [],
        grid: [],
        axis: [],
        axis_strong: [],
        bar: [:loop]
      )

    ~H"""
    <div id={@id} data-wf="" data-part="waterfall-chart" class={@class} {@rest}>
      <svg
        :if={@wf}
        data-part="waterfall-chart-svg"
        viewBox={@wf.viewbox}
        class={@svg}
        role="img"
        aria-label={@label}
      >
        <%= for g <- @wf.grid do %>
          <line data-part="waterfall-chart-gridline" class={@grid} x1="40" x2="420" y1={g.y} y2={g.y} />
          <text data-part="waterfall-chart-axis" class={@axis} x="34" y={g.ty} text-anchor="end">
            {g.label}
          </text>
        <% end %>
        <%= for b <- @wf.bars do %>
          <rect
            data-part="waterfall-chart-bar"
            class={@bar}
            style={"#{if @loop, do: "animation", else: "transition"}-delay:#{b.delay}s"}
            x={b.x}
            y={b.y}
            width="38"
            height={b.h}
            rx="6"
            fill={b.color}
          >
            <title>{b.name} {b.label}</title>
          </rect>
          <text
            data-part="waterfall-chart-label"
            class="fill-ink text-xs font-medium tabular-nums"
            x={b.cx}
            y={b.ly}
            text-anchor="middle"
          >
            {b.label}
          </text>
          <text
            data-part="waterfall-chart-name"
            class={if b.total, do: @axis_strong, else: @axis}
            x={b.cx}
            y="254"
            text-anchor="middle"
          >
            {b.name}
          </text>
          <line
            :if={b.connector}
            data-part="waterfall-chart-connector"
            class="stroke-chart-ghost [stroke-dasharray:2_3]"
            x1={b.x1}
            x2={b.x2}
            y1={b.cy}
            y2={b.cy}
          />
        <% end %>
      </svg>
    </div>
    """
  end

  defp waterfall_geo(%{steps: []}), do: nil

  defp waterfall_geo(a) do
    {w, h, pl, pb, pt, bw} = {420, 260, 40, 26, 26, 38}
    iw = w - pl - 8
    ih = h - pt - pb
    y = fn v -> pt + ih - v / a.max * ih end
    count = length(a.steps)
    slot = iw / count

    grid =
      for t <- 0..a.ticks do
        v = a.max * t / a.ticks
        %{y: num(y.(v) * 1.0), ty: num(y.(v) + 4.0), label: a.axis_format.(round(v))}
      end

    {bars, _} =
      a.steps
      |> Enum.with_index()
      |> Enum.map_reduce(0, fn {s, i}, run ->
        x = pl + slot * i + (slot - bw) / 2
        total? = !!s[:total]

        {from, to, run} =
          if total?, do: {0, s.value, run}, else: {run, run + s.value, run + s.value}

        top = y.(max(from, to))
        height = max(abs(y.(from) - y.(to)), 4)
        line_v = if total?, do: s.value, else: run

        bar = %{
          name: s.name,
          label: s.label,
          total: total?,
          color: tok(s[:color]) || wf_color(total?, s.value),
          delay: Float.round(i * 0.08, 2),
          x: num(x * 1.0),
          y: num(top * 1.0),
          h: num(height * 1.0),
          cx: num((x + bw / 2) * 1.0),
          ly: num(top - 8.0),
          connector: i < count - 1,
          x1: num((x + bw) * 1.0),
          x2: num((x + slot) * 1.0),
          cy: num(y.(line_v) * 1.0)
        }

        {bar, run}
      end)

    %{viewbox: "0 0 #{w} #{h}", grid: grid, bars: bars}
  end

  defp wf_color(true, _), do: "var(--lu-chart-1)"
  defp wf_color(_, v) when v < 0, do: "var(--lu-neg)"
  defp wf_color(_, _), do: "var(--lu-pos)"

  # -- bar chart --------------------------------------------------------------------------------

  attr :values, :list, default: [], doc: "One number per bar."

  attr :data, :list,
    default: [],
    doc:
      "The bars as `{label, value}` tuples or `%{label:, value:}` maps, in place of `values` and `labels`."

  attr :max, :any,
    default: nil,
    doc:
      "The value of a full-height bar (the highest value, or 100 when it is lower, by default)."

  attr :labels, :list, default: [], doc: "Labels in a row under the bars."
  attr :titles, :list, default: [], doc: "`title` (hover text) of each bar."

  attr :highlight, :any,
    default: :last,
    doc: "Index of the highlighted bar, or its label (`:last`, `nil` for none)."

  attr :tones, :list,
    default: [],
    doc:
      "A tone per bar, parallel to the data (`nil` or a missing entry: the default colour): `\"warn\"` (amber), " <>
        "`\"muted\"` (sunken with a border), `\"pos\"`, `\"neg\"`, `\"accent\"`, `\"soft\"` (accent at 55%) or " <>
        "`\"hatched\"` (diagonal stripes, for what is still open), `\"ghost\"` (a soft grey that ends in a touch of the accent), `\"brand\"` (the brand gradient, upright) or a tone colour (`\"blue\"`...). With `data` maps the same goes in a " <>
        "`tone:` key of each item (`%{label: \"Jan\", value: 3, tone: \"warn\"}`); `tones` wins when both are given. " <>
        "A tone beats `highlight` on that bar; the other bars still follow `highlight`."

  attr :series, :list,
    default: [],
    doc:
      "Stacked columns: `[%{name: \"Mercadorias\", values: [..], tone: \"yellow\"}]`, the first series at the bottom of each column. " <>
        "`values` and `data` are then ignored: a column is as tall as the sum of its series (`max` still sets the full height). " <>
        "`tone` is any of `tones` plus `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` (default `accent`). " <>
        "A zero or `nil` takes no space. Only the `highlight` column is drawn in the tones; the others in `line-strong` " <>
        "(`highlight: nil` colours them all). `titles` and `value_labels` are of the whole column."

  attr :legend, :boolean,
    default: false,
    doc: "Legend of the `series` under the bars (a swatch in the tone of each one and its name)."

  attr :today, :any,
    default: nil,
    doc:
      "Index of the column (or its label) outlined as \"today\" (2px of `ink`, 2px apart; `data-today`)."

  attr :value_labels, :boolean,
    default: false,
    doc:
      "Writes the value above each bar (`data-part=\"bar-chart-value\"`), formatted by `y_format` " <>
        "(default: the number, with a decimal comma)."

  attr :shape, :string,
    default: "round",
    values: ~w(round square soft capsule),
    doc:
      "Corners of a bar: `round` (6 at the top, 3 at the base), `square` (2), `soft` (4 at the top, none at the base) or " <>
        "`capsule` (fully round at both ends, 28px wide and centred in its column; the labels go under the columns, and with `value_labels` the one of the highlight is a pill)."

  attr :pattern, :string,
    default: nil,
    values: [nil, "hatched"],
    doc:
      "`hatched`: diagonal stripes over every bar, whatever its tone (the `\"hatched\"` tone is stripes with no colour under them)."

  attr :marker, :boolean,
    default: false,
    doc: "A small light mark at the top of each bar (when it is at least 20px tall)."

  attr :highlight_tone, :string,
    default: nil,
    doc:
      "Tone of the highlight bar, any of `tones` (default `accent`): `\"brand\"` is the brand gradient."

  attr :rest_tone, :string,
    default: nil,
    doc:
      "Tone of the bars outside the highlight, any of `tones` (default: `line-strong`), e.g. `\"ghost\"`."

  attr :highlight_wide, :boolean,
    default: false,
    doc:
      "The highlight bar is a little wider than the others (42px in a `capsule`, 6px more otherwise)."

  attr :reference, :any,
    default: nil,
    doc:
      "A dashed horizontal line on the scale of the bars: `%{value: 367, label: \"Average R$ 367\"}`, or a list of them. " <>
        "The label is a tag over the chart. A value over the bars stretches the scale; one outside a scale you fixed (`max`, `y_ticks`) is not drawn."

  attr :gap, :string,
    default: "2.5",
    values: ~w(1 1.5 2 2.5 3 4),
    doc: "Space between the bars, in Tailwind steps (`2.5` is 10px, `2` is 8px)."

  attr :labels_under, :boolean,
    default: false,
    doc:
      "Puts each label in a column of the same grid as the bars (centred under its bar) instead of spreading them with `justify-between`."

  attr :loop, :boolean,
    default: false,
    doc: "The canvas loop: the bars grow from the baseline in turn (`mo-bar`, 6s, 80ms apart)."

  attr :y_axis, :boolean,
    default: false,
    doc:
      "Draws value labels to the left, at the bar heights, on \"nice\" ticks computed from the highest value " <>
        "(or `max`). The top tick is then the full height of the strip."

  attr :y_ticks, :list,
    default: nil,
    doc:
      "Explicit tick values (`[0, 1, 2]`); implies `y_axis`. The highest tick is the full height of the strip."

  attr :y_format, :any,
    default: nil,
    doc:
      "Label format of the ticks: a 1-arity function (`&Chart.format_k/1`) or the name of a kit formatter " <>
        "(`\"thousands_br\"`, `\"k\"`, `\"brl_thousands\"`, `\"brl_full\"`), computed on the server. " <>
        "Default: the number, with a decimal comma."

  attr :y_grid, :boolean,
    default: false,
    doc: "Horizontal grid lines at the ticks (needs `y_axis` or `y_ticks`)."

  attr :inner_labels, :list,
    default: [],
    doc:
      "One text per bar (`nil` = none), written inside it, centred, in a 12px / 600 tag (`data-part=\"bar-chart-inner-label\"`): " <>
        "`bg-panel` with `ink` on the highlight, hatched and tone bars, `inverse` / `on-inverse` on the neutral (`line-strong`) ones. " <>
        "The tag only shows when the bar is at least 28px tall: the server knows the height of a strip in `px` (the default 140px " <>
        "or `height: \"300px\"`); with another unit the tag is always drawn."

  attr :peak_tag, :string,
    default: nil,
    doc:
      "Text of the tag over the highlight bar (`\"R$ 24k\"`, `data-part=\"bar-chart-peak-tag\"`): 24px tall, 8px radius, " <>
        "`accent` at 18% over `panel`, text `accent-ink` 12.5px / 600. No highlight bar, no tag."

  attr :overlay, :list,
    default: [],
    doc:
      "Values (one per bar, on the same scale as the bars) of a smooth curve (cubic) drawn over the bars, in `ink` at 45%, 1.6px " <>
        "(`data-part=\"bar-chart-overlay\"`). It goes through the middle of each bar; with `loop` it is drawn again and again " <>
        "(`mo-draw`), otherwise it is wiped in once like the lines of `line_chart/1`. `nil` entries are skipped."

  attr :height, :any, default: nil, doc: "CSS height of the strip (`120px`)."
  attr :width, :any, default: nil, doc: "CSS width of the strip."
  attr :class, :any, default: nil
  attr :rest, :global

  @bar_gaps %{
    "1" => "gap-1",
    "1.5" => "gap-1.5",
    "2" => "gap-2",
    "2.5" => "gap-2.5",
    "3" => "gap-3",
    "4" => "gap-4"
  }

  @bar_gap_px %{"1" => 4, "1.5" => 6, "2" => 8, "2.5" => 10, "3" => 12, "4" => 16}
  @inner_min_px 28

  # a column grows from its base, once (the delay staggers them)
  @bar "relative min-w-0 flex-1 origin-bottom transition-transform duration-700 ease-[cubic-bezier(.2,.8,.2,1)] " <>
         "starting:scale-y-0 motion-reduce:transition-none"
  @bar_in_column String.replace(@bar, "min-w-0 flex-1", "flex-none")

  def bar_chart(assigns) do
    changed0 = assigns.__changed__
    {values, labels} = bar_data(assigns)
    item_tones = bar_item_tones(assigns)
    columns = bar_columns(assigns.series)

    values =
      if columns == [],
        do: values,
        else: Enum.map(columns, &Enum.sum(Enum.map(&1, fn {_, _, v} -> v end)))

    references = bar_references(assigns.reference)
    scale = values ++ Enum.map(references, & &1.value)

    ticks =
      cond do
        is_list(assigns.y_ticks) and assigns.y_ticks != [] -> assigns.y_ticks
        assigns.y_axis -> nice_ticks(assigns.max || Enum.max(scale, fn -> 0 end))
        true -> []
      end

    top = if ticks == [], do: assigns.max || bar_max(scale), else: Enum.max([1.0e-9 | ticks])
    references = Enum.filter(references, &(&1.value >= 0 and &1.value <= top))
    capsule? = assigns.shape == "capsule"

    # a bar in a column of its own: it can be narrower or wider than the column, and its value lies over the reference
    column? = capsule? or assigns.highlight_wide or references != []
    assigns = assign(assigns, values: values, labels: labels, max: top)
    n = length(assigns.values)

    hi =
      case assigns.highlight do
        :last -> n - 1
        label when is_binary(label) -> Enum.find_index(assigns.labels, &(to_string(&1) == label))
        other -> other
      end

    style =
      [assigns.height && "height:#{assigns.height}", assigns.width && "width:#{assigns.width}"]
      |> Enum.filter(& &1)
      |> Enum.join(";")

    today =
      case assigns.today do
        label when is_binary(label) -> Enum.find_index(assigns.labels, &(to_string(&1) == label))
        other -> other
      end

    strip_px = strip_px(assigns.height)

    bars =
      assigns.values
      |> Enum.with_index()
      |> Enum.map(fn {v, i} ->
        pct = min(v / assigns.max * 100, if(ticks == [], do: 1.0e9, else: 100))
        own_tone = Enum.at(assigns.tones, i) || Enum.at(item_tones, i)
        tone = own_tone || if(i == hi, do: assigns.highlight_tone, else: assigns.rest_tone)
        marker? = assigns.marker and v > 0 and (is_nil(strip_px) or pct / 100 * strip_px >= 20)
        finish = %{hatched: assigns.pattern == "hatched", marker: marker?}

        %{
          on: i == hi,
          today: i == today,
          segments:
            bar_segments(Enum.at(columns, i, []), i == hi or hi == nil, assigns.shape, finish),
          tone: bar_tone(tone),
          tone_name: bar_tone_name(tone),
          finish: bar_finish(finish, tone || (i == hi && "accent")),
          width: column? && bar_width(capsule?, i == hi and assigns.highlight_wide, v),
          at: column? && "bottom:max(#{num(pct)}%,#{if(capsule? and v > 0, do: 16, else: 0)}px)",
          value: if(assigns.value_labels, do: tick_label(v, assigns.y_format)),
          inner_dark:
            i != hi and is_nil(tone) and
              Enum.at(columns, i, []) == [],
          inner: inner_label(Enum.at(assigns.inner_labels, i), pct, strip_px),
          peak: if(i == hi, do: assigns.peak_tag),
          style:
            "height:#{num(pct)}%;#{if assigns.loop, do: "animation", else: "transition"}-delay:#{Float.round(min(i, 13) * 0.08, 2)}s",
          title: Enum.at(assigns.titles, i)
        }
      end)

    assigns =
      assigns
      |> assign(:bars, bars)
      |> assign(
        :ticks,
        Enum.map(ticks, &%{at: num(&1 / top * 100), label: tick_label(&1, assigns.y_format)})
      )
      |> assign(:grid, if(assigns.y_grid, do: ticks != [], else: false))
      |> assign(:strip_style, if(style != "", do: style))
      |> assign(:overlay_geo, bar_overlay(assigns.overlay, top, n, assigns.gap))
      |> assign(:bar, if(column?, do: @bar_in_column, else: @bar))
      |> assign(:column, column?)
      |> assign(:capsule, capsule?)
      |> assign(
        :references,
        Enum.map(references, &%{label: &1.label, at: num(&1.value / top * 100)})
      )
      |> assign(
        :label_items,
        labels
        |> Enum.with_index()
        |> Enum.map(fn {l, i} -> %{text: l, on: column? and i == hi} end)
      )
      |> assign(:gap_class, Map.fetch!(@bar_gaps, assigns.gap))
      |> assign(
        :labels_class,
        if(assigns.labels_under or column?,
          do: ["grid text-center", Map.fetch!(@bar_gaps, assigns.gap)],
          else: [
            "flex flex-wrap items-center justify-between",
            Map.fetch!(@bar_gaps, assigns.gap)
          ]
        )
      )
      |> assign(
        :labels_style,
        if(assigns.labels_under or column?,
          do: "grid-template-columns:repeat(#{length(assigns.labels)},minmax(0,1fr))"
        )
      )
      |> assign(:legend_items, if(assigns.legend, do: bar_legend(assigns.series), else: []))
      |> assign(
        :radius,
        case assigns.shape do
          "square" -> "rounded-[2px]"
          "soft" -> "rounded-[4px_4px_0_0]"
          "capsule" -> "rounded-full"
          _ -> "rounded-[6px_6px_3px_3px]"
        end
      )

    # `bars` and `ticks` are data: they are sent every time.
    assigns =
      settle(assigns, changed0,
        grid: [:y_grid, :y_ticks, :y_axis],
        strip_style: [:height, :width],
        overlay_geo: [:overlay, :gap, :max],
        bar: [:shape, :highlight_wide, :reference],
        column: [:shape, :highlight_wide, :reference],
        capsule: [:shape],
        legend_items: [:series, :legend],
        gap_class: [:gap],
        labels_class: [:labels_under, :gap, :shape, :highlight_wide, :reference],
        labels_style: [:labels_under, :labels, :shape, :highlight_wide, :reference],
        radius: [:shape]
      )

    ~H"""
    <.bar_chart_references
      :if={@ticks == []}
      items={@references}
      tall={@value_labels or @peak_tag != nil}
    />
    <div :if={@ticks != []} class={cx(["flex flex-col", @class])} data-part="bar-chart-frame" {@rest}>
      <.bar_chart_references items={@references} tall={@value_labels or @peak_tag != nil} />
      <div class="flex h-[140px] gap-2" {st(@strip_style)}>
        <div
          data-part="bar-chart-y-axis"
          class="relative w-10 shrink-0 font-mono text-xs leading-4 text-muted tabular-nums"
        >
          <span
            :for={t <- @ticks}
            data-part="bar-chart-y-tick"
            class="absolute right-0 translate-y-1/2 whitespace-nowrap"
            style={"bottom:#{t.at}%"}
          >
            {t.label}
          </span>
        </div>
        <div class="relative min-w-0 flex-1">
          <div
            :for={t <- if(@grid, do: @ticks, else: [])}
            data-part="bar-chart-grid-line"
            class="pointer-events-none absolute inset-x-0 h-px bg-line"
            style={"bottom:#{t.at}%"}
          >
          </div>
          <div class={["relative flex h-full items-end", @gap_class]} data-part="bar-chart">
            <.bar_chart_bar
              :for={b <- @bars}
              b={b}
              bar={@bar}
              radius={@radius}
              loop={@loop}
              column={@column}
              capsule={@capsule}
              over={@references != []}
            />
            <.bar_chart_reference_line :for={l <- @references} line={l} />
            <.bar_chart_overlay geo={@overlay_geo} loop={@loop} />
          </div>
        </div>
      </div>
      <div
        :if={@labels != []}
        data-part="bar-chart-labels"
        class={["mt-2 ml-12 text-xs leading-4 text-muted", @labels_class]}
        style={@labels_style}
      >
        <span :for={l <- @label_items} data-part="bar-chart-label" {bar_label_on(l.on)}>{l.text}</span>
      </div>
      <.bar_chart_legend items={@legend_items} />
    </div>
    <div
      :if={@ticks == []}
      class={
        cx([
          "flex h-[140px] items-end",
          (@overlay_geo || @references != []) && "relative",
          @gap_class,
          @class
        ])
      }
      {st(@strip_style)}
      data-part="bar-chart"
      {@rest}
    >
      <.bar_chart_bar
        :for={b <- @bars}
        b={b}
        bar={@bar}
        radius={@radius}
        loop={@loop}
        column={@column}
        capsule={@capsule}
        over={@references != []}
      />
      <.bar_chart_reference_line :for={l <- @references} line={l} />
      <.bar_chart_overlay geo={@overlay_geo} loop={@loop} />
    </div>
    <div
      :if={@labels != [] and @ticks == []}
      data-part="bar-chart-labels"
      class={["mt-2 text-xs leading-4 text-muted", @labels_class]}
      style={@labels_style}
    >
      <span :for={l <- @label_items} data-part="bar-chart-label" {bar_label_on(l.on)}>{l.text}</span>
    </div>
    <.bar_chart_legend :if={@ticks == []} items={@legend_items} />
    """
  end

  attr :items, :list, required: true

  defp bar_chart_legend(assigns) do
    ~H"""
    <div
      :if={@items != []}
      data-part="bar-chart-legend"
      class="mt-3 flex flex-wrap items-center gap-3.5 text-[13px] text-muted"
    >
      <span
        :for={i <- @items}
        data-part="bar-chart-legend-item"
        class="inline-flex items-center gap-1.5"
      >
        <i data-part="bar-chart-legend-swatch" class={["inline-block size-2 rounded-[2px]", i.class]}></i>{i.name}
      </span>
    </div>
    """
  end

  attr :items, :list, required: true
  attr :tall, :boolean, required: true

  # the tags of the reference lines, over the chart (`tall`: the values over the bars need their room)
  defp bar_chart_references(assigns) do
    assigns = assign(assigns, :labelled, Enum.reject(assigns.items, &(&1.label in [nil, ""])))

    ~H"""
    <div
      :if={@labelled != []}
      data-part="bar-chart-references"
      class={["flex flex-wrap items-center gap-2", if(@tall, do: "mb-8", else: "mb-3")]}
    >
      <span
        :for={i <- @labelled}
        data-part="bar-chart-reference-label"
        class="inline-flex h-6 items-center gap-1.5 rounded-sm border border-line-strong px-2 text-xs font-medium whitespace-nowrap text-ink tabular-nums"
      ><i class="w-4 border-t-2 border-dashed border-accent-500"></i>{i.label}</span>
    </div>
    """
  end

  attr :line, :map, required: true

  defp bar_chart_reference_line(assigns) do
    ~H"""
    <div
      data-part="bar-chart-reference"
      aria-hidden="true"
      class="pointer-events-none absolute inset-x-0 z-[1] border-t-[1.5px] border-dashed border-accent-500"
      style={"bottom:#{@line.at}%"}
    >
    </div>
    """
  end

  attr :b, :map, required: true
  attr :bar, :string, required: true
  attr :radius, :string, required: true
  attr :loop, :boolean, required: true
  attr :column, :boolean, default: false
  attr :capsule, :boolean, default: false
  attr :over, :boolean, default: false

  # The bar inside its column. The value and the peak tag belong to the column, not to the bar, so they stay
  # over the reference line that crosses it.
  defp bar_chart_bar(%{column: true} = assigns) do
    ~H"""
    <div
      data-part="bar-chart-column"
      class="relative flex h-full min-w-0 flex-1 items-end justify-center"
    >
      <.bar_chart_bar
        b={%{@b | value: nil, peak: nil}}
        bar={@bar}
        radius={@radius}
        loop={@loop}
      />
      <span
        :if={@b.peak}
        data-part="bar-chart-peak-tag"
        style={@b.at}
        class={[
          "pointer-events-none absolute left-1/2 z-[2] inline-flex h-6 -translate-x-1/2 items-center rounded-lg px-2 text-[12.5px] leading-4 font-semibold whitespace-nowrap text-accent-ink",
          "bg-[color-mix(in_oklab,var(--lu-accent)_18%,var(--lu-bg-panel))]",
          if(@b.value, do: "mb-7", else: "mb-1")
        ]}
      >{@b.peak}</span>
      <span
        :if={@b.value}
        data-part="bar-chart-value"
        style={@b.at}
        class={[
          "pointer-events-none absolute left-1/2 z-[2] -translate-x-1/2 text-xs leading-4 whitespace-nowrap tabular-nums",
          if(@capsule and @b.on,
            do: "mb-1.5 rounded-full bg-accent-soft px-2 py-1 font-semibold text-accent-content",
            else: ["mb-1 text-ink-2", @over && "rounded-[4px] bg-panel px-[3px]"]
          )
        ]}
      >{@b.value}</span>
    </div>
    """
  end

  defp bar_chart_bar(assigns) do
    ~H"""
    <div
      data-part="bar-chart-bar"
      class={[
        @bar,
        @b.width,
        @b.segments == [] && @radius,
        @b.segments == [] && @b.finish,
        @b.segments == [] && (@b.tone || if(@b.on, do: "bg-accent-500", else: "bg-line-strong")),
        @b.segments != [] && "flex flex-col-reverse justify-end gap-[3px]",
        @b.today && "outline-2 outline-offset-2 outline-ink",
        @loop && "origin-bottom animate-[mo-bar_6s_cubic-bezier(.2,.8,.2,1)_infinite]"
      ]}
      data-tone={@b.tone_name}
      data-today={@b.today && ""}
      style={@b.style}
      title={@b.title}
    >
      <i
        :for={g <- @b.segments}
        data-part="bar-chart-segment"
        class={["block min-h-px", g.radius, g.class]}
        style={g.style}
      ></i>
      <span
        :if={@b.inner}
        data-part="bar-chart-inner-label"
        class={[
          "pointer-events-none absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 rounded-md px-2 py-0.5 text-xs leading-4 font-semibold whitespace-nowrap",
          if(@b.inner_dark, do: "bg-inverse text-on-inverse", else: "bg-panel text-ink")
        ]}
      >{@b.inner}</span>
      <span
        :if={@b.peak}
        data-part="bar-chart-peak-tag"
        class={[
          "pointer-events-none absolute left-1/2 inline-flex h-6 -translate-x-1/2 items-center rounded-lg px-2 text-[12.5px] leading-4 font-semibold whitespace-nowrap text-accent-ink",
          "bg-[color-mix(in_oklab,var(--lu-accent)_18%,var(--lu-bg-panel))]",
          if(@b.value, do: "bottom-[calc(100%+1.75rem)]", else: "bottom-full mb-1")
        ]}
      >{@b.peak}</span>
      <span
        :if={@b.value}
        data-part="bar-chart-value"
        class="absolute inset-x-0 bottom-full mb-1 text-center text-xs leading-4 whitespace-nowrap text-ink-2 tabular-nums"
      >{@b.value}</span>
    </div>
    """
  end

  attr :geo, :any, required: true
  attr :loop, :boolean, required: true

  defp bar_chart_overlay(assigns) do
    ~H"""
    <svg
      :if={@geo}
      data-part="bar-chart-overlay"
      class="pointer-events-none absolute inset-y-0 h-full overflow-visible"
      style={@geo.style}
      viewBox="0 0 100 100"
      preserveAspectRatio="none"
      aria-hidden="true"
    >
      <path
        d={@geo.d}
        pathLength={if(@loop, do: "1200")}
        class={[
          "fill-none stroke-ink/45 [stroke-linecap:round] [stroke-width:1.6] [vector-effect:non-scaling-stroke]",
          if(@loop,
            do:
              "[stroke-dasharray:1200] animate-[mo-draw_6s_cubic-bezier(.2,.8,.2,1)_infinite] motion-reduce:animate-none",
            else:
              "[clip-path:inset(-6px_-6px_-6px_0)] transition-[clip-path] duration-[1200ms] ease-[cubic-bezier(.4,0,.2,1)] starting:[clip-path:inset(-6px_100%_-6px_0)] motion-reduce:transition-none"
          )
        ]}
      />
    </svg>
    """
  end

  # the curve goes through the middle of each bar: the SVG spans from the first centre to the last
  # one (half a bar in from each side: `(100% - (n - 1) * gap) / (2n)`), and its x runs 0..100
  defp bar_overlay(values, max, n, gap) when is_list(values) and values != [] and n > 1 do
    pts =
      values
      |> Enum.take(n)
      |> Enum.with_index()
      |> Enum.reject(fn {v, _} -> not is_number(v) end)
      |> Enum.map(fn {v, i} -> {i / (n - 1) * 100, 100 - v / max * 100} end)

    if length(pts) < 2 do
      nil
    else
      # from the middle of the first column to the middle of the last one. The width is explicit: an `svg` with only
      # `left` and `right` keeps the width of its `viewBox`
      columns = "(100% - #{(n - 1) * Map.fetch!(@bar_gap_px, gap)}px)"

      %{
        d: smooth(pts),
        style: "left:calc(#{columns} / #{2 * n});width:calc(100% - #{columns} / #{n})"
      }
    end
  end

  defp bar_overlay(_, _, _, _), do: nil

  defp strip_px(nil), do: 140

  defp strip_px(h) when is_binary(h) do
    case Regex.run(~r/\A\s*(\d+(?:\.\d+)?)px\s*\z/, h) do
      [_, n] -> String.to_float(if String.contains?(n, "."), do: n, else: n <> ".0")
      _ -> nil
    end
  end

  defp strip_px(h) when is_number(h), do: h
  defp strip_px(_), do: nil

  # the tag needs a bar of 28px or more; with a strip in another unit the height is unknown: it is drawn
  defp inner_label(nil, _pct, _px), do: nil
  defp inner_label("", _pct, _px), do: nil

  defp inner_label(text, pct, px) do
    if is_nil(px) or pct / 100 * px >= @inner_min_px, do: to_string(text)
  end

  @doc """
  "Nice" ticks from 0 to just above `max` (about 4 intervals, steps of 1, 2, 2.5 or 5 times a power
  of ten): `nice_ticks(1.7)` -> `[0, 0.5, 1, 1.5, 2]`, `nice_ticks(95)` -> `[0, 25, 50, 75, 100]`.
  """
  def nice_ticks(max) when not is_number(max) or max <= 0, do: [0, 1]

  def nice_ticks(max) do
    raw = max / 4
    pow = :math.pow(10, Float.floor(:math.log10(raw)))
    f = raw / pow
    step = Enum.find([1, 2, 2.5, 5, 10], &(&1 >= f - 1.0e-9)) * pow
    count = ceil(max / step - 1.0e-9)
    for i <- 0..count, do: tick_round(i * step)
  end

  defp tick_round(v) do
    r = Float.round(v * 1.0, 6)
    if r == Float.round(r), do: round(r), else: r
  end

  defp tick_label(v, nil), do: v |> num() |> String.replace(".", ",")
  defp tick_label(v, f) when is_function(f, 1), do: f.(v)
  defp tick_label(v, "thousands_br"), do: format_thousands_br(v)
  defp tick_label(v, "k"), do: format_k(v)
  defp tick_label(v, "brl_thousands"), do: format_brl_thousands(v)
  defp tick_label(v, "brl_compact"), do: format_brl_compact(v)
  defp tick_label(v, "brl_full"), do: format_brl_full(v)

  @bar_tones %{
    "ghost" =>
      "bg-[linear-gradient(180deg_in_oklab,var(--lu-chart-ghost)_20%,color-mix(in_oklab,var(--lu-chart-ghost)_45%,var(--lu-accent))_130%)]",
    "brand" => "bg-fill-brand-y inset-ring inset-ring-(--lu-fill-brand-edge)",
    "soft" => "bg-accent-500/55",
    "hatched" =>
      "bg-[repeating-linear-gradient(45deg,var(--lu-line-strong)_0_3px,transparent_3px_7px)]",
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid",
    "warn" => "bg-warn",
    "muted" => "bg-sunken border border-line",
    "pos" => "bg-pos",
    "neg" => "bg-neg",
    "accent" => "bg-accent-500"
  }

  # the tone of a bar: the classes, or `nil` for the default colour (and `highlight`)
  defp bar_tone(nil), do: nil
  defp bar_tone(tone), do: Map.get(@bar_tones, to_string(tone))

  defp bar_tone_name(tone), do: if(bar_tone(tone), do: to_string(tone))

  # the grey fills: their stripes take the colour of the panel
  @quiet_tones ~w(ghost muted gray)

  defp bar_finish(finish, tone) do
    tone = tone && to_string(tone)

    [
      finish.hatched and tone != "hatched" and
        BarLook.hatch(if(tone in [nil, false | @quiet_tones], do: :quiet, else: :fill)),
      finish.marker and BarLook.marker_top()
    ]
  end

  defp bar_width(true, wide?, v),
    do: [
      if(wide?, do: "w-[42px] max-w-[90%]", else: "w-7 max-w-[70%]"),
      v > 0 && "min-h-4"
    ]

  defp bar_width(false, true, _v), do: "w-[calc(100%+6px)]"
  defp bar_width(false, false, _v), do: "w-full"

  defp bar_references(nil), do: []
  defp bar_references(%{} = ref), do: bar_references([ref])

  defp bar_references(refs) when is_list(refs),
    do: for(%{value: v} = r <- refs, is_number(v), do: %{value: v, label: r[:label]})

  defp bar_label_on(true), do: %{"data-state" => "on", "class" => "font-semibold text-ink"}
  defp bar_label_on(_), do: %{}

  # `series` as columns: for each index the `{name, tone, value}` of the series with something in it
  defp bar_columns([]), do: []

  defp bar_columns(series) do
    n = series |> Enum.map(&length(&1.values)) |> Enum.max(fn -> 0 end)

    for i <- 0..(n - 1)//1 do
      for s <- series, v = Enum.at(s.values, i), is_number(v) and v > 0 do
        {s[:name], s[:tone] || "accent", v}
      end
    end
  end

  # the segments of a column (first at the bottom): heights are their share of the column, the first
  # and the last take the round corners; a column out of focus is all `line-strong`
  defp bar_segments([], _, _, _), do: []

  defp bar_segments(col, on, shape, finish) do
    last = length(col) - 1
    round? = shape == "round"

    col
    |> Enum.with_index()
    |> Enum.map(fn {{_, tone, v}, k} ->
      %{
        style: "flex:#{num(v)} 1 0%",
        class: [
          if(on,
            do: Map.get(@bar_tones, to_string(tone), "bg-accent-500"),
            else: "bg-line-strong"
          ),
          bar_finish(%{finish | marker: finish.marker and k == last}, on && tone)
        ],
        radius:
          cond do
            shape == "capsule" -> "rounded-full"
            shape == "soft" and k == last -> "rounded-[4px_4px_0_0]"
            shape == "soft" -> "rounded-none"
            !round? -> "rounded-[2px]"
            last == 0 -> "rounded-[6px_6px_3px_3px]"
            k == 0 -> "rounded-[2px_2px_6px_6px]"
            k == last -> "rounded-[6px_6px_2px_2px]"
            true -> "rounded-[2px]"
          end
      }
    end)
  end

  defp bar_legend(series) do
    for s <- series, s[:name] do
      %{
        name: s.name,
        class: Map.get(@bar_tones, to_string(s[:tone] || "accent"), "bg-accent-500")
      }
    end
  end

  defp bar_item_tones(%{data: [_ | _] = data}) do
    Enum.map(data, fn
      %{tone: tone} -> tone
      _ -> nil
    end)
  end

  defp bar_item_tones(_), do: []

  defp bar_data(%{data: [], values: values, labels: labels}), do: {values, labels}

  defp bar_data(%{data: data}) do
    pairs =
      Enum.map(data, fn
        {label, value} -> {label, value}
        %{label: label, value: value} -> {label, value}
      end)

    {Enum.map(pairs, &elem(&1, 1)), Enum.map(pairs, &elem(&1, 0))}
  end

  defp bar_max(values), do: max(100, Enum.max(values, fn -> 0 end))

  # -- cohort heatmap ---------------------------------------------------------------------------

  attr :columns, :list, required: true, doc: "Header labels (`M0`, `M1`...)."

  attr :rows, :list,
    required: true,
    doc: "`[%{label: \"Jan\", values: [100, 94, nil, ...]}]`; `nil` is an empty cell."

  attr :thresholds, :list, default: [86, 90, 94, 100], doc: "Lower bounds of levels 2 to 5."
  attr :suffix, :string, default: "%"
  attr :class, :any, default: nil
  attr :rest, :global

  @heat_th "p-1 text-center text-[12.5px] leading-4 font-medium whitespace-nowrap text-muted"
  @heat_cell "grid h-7 min-w-0 animate-[mo-heat_7s_ease-out_both] place-items-center rounded-xs text-xs font-medium tabular-nums motion-reduce:animate-none"
  @heat_levels %{
    5 => "bg-accent-600 text-(--lu-on-accent)",
    4 => "bg-accent-400 text-white",
    3 => "bg-accent-200 text-accent-900",
    2 => "bg-accent-100 text-accent-800",
    1 => "bg-accent-50 text-accent-700"
  }

  def cohort_heatmap(assigns) do
    changed0 = assigns.__changed__

    rows =
      Enum.map(assigns.rows, fn r ->
        %{
          label: r.label,
          cells:
            Enum.map(r.values, fn
              nil ->
                nil

              v ->
                %{
                  text: num(v) <> assigns.suffix,
                  level: level(v, assigns.thresholds)
                }
            end)
        }
      end)

    assigns =
      assigns
      |> assign(:data, rows)
      |> assign(:th, @heat_th)
      |> assign(:cell, @heat_cell)
      |> assign(:levels, @heat_levels)

    assigns = settle(assigns, changed0, th: [], cell: [], levels: [])

    ~H"""
    <table
      class={cx(["w-full table-fixed border-separate border-spacing-0 text-sm", @class])}
      data-part="cohort-heatmap"
      {@rest}
    >
      <thead data-part="cohort-heatmap-head">
        <tr>
          <th data-part="cohort-heatmap-corner" class={[@th, "w-10"]}></th>
          <th :for={c <- @columns} data-part="cohort-heatmap-column" class={@th}>{c}</th>
        </tr>
      </thead>
      <tbody data-part="cohort-heatmap-body">
        <tr :for={r <- @data} data-part="cohort-heatmap-row" class="hover:[&>td]:bg-hover">
          <td
            data-part="cohort-heatmap-label"
            class="w-10 p-0.5 pr-2.5 text-[13px] whitespace-nowrap text-ink-2"
          >
            {r.label}
          </td>
          <td
            :for={c <- r.cells}
            data-part="cohort-heatmap-cell"
            class="p-0.5 whitespace-nowrap text-ink-2"
          >
            <div
              :if={c}
              data-part="cohort-heatmap-value"
              class={[@cell, @levels[c.level]]}
            >
              {c.text}
            </div>
          </td>
        </tr>
      </tbody>
    </table>
    """
  end

  defp level(v, thresholds) do
    1 + Enum.count(thresholds, &(v >= &1))
  end

  # -- bar list ---------------------------------------------------------------------------------

  attr :label, :string, default: nil, doc: "The list's `aria-label`."

  attr :max, :any,
    default: nil,
    doc: "The amount of a full track (the largest `amount` by default)."

  attr :label_position, :string,
    default: "above",
    values: ~w(above inside),
    doc:
      "`above` (default): label and value over a thin track. `inside`: a 38px track with a 10px radius, the bar in `accent` at 22% " <>
        "over `panel`, the label (13.5px / 500) at the left and the value (600, tabular) at the right, both inside. " <>
        "The bar grows from the left (`scale-x`, 80ms apart from row to row; none with `motion-reduce`)."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :item, required: true do
    attr :label, :string, required: true
    attr :value, :string, required: true
    attr :amount, :any, required: true, doc: "A number: the length of the bar."
  end

  def bar_list(assigns) do
    max = assigns.max || assigns.item |> Enum.map(& &1.amount) |> Enum.max(fn -> 1 end)

    items =
      assigns.item
      |> Enum.with_index()
      |> Enum.map(fn {i, idx} ->
        %{
          label: i.label,
          value: i.value,
          width: num(Float.round(i.amount / max * 100, 1)),
          delay: Float.round(min(idx, 13) * 0.08, 2)
        }
      end)

    assigns = assign(assigns, :items, items)

    ~H"""
    <ul
      role="list"
      aria-label={@label}
      class={cx(["m-0 flex list-none flex-col gap-3 p-0", @class])}
      data-part="bar-list"
      {@rest}
    >
      <li
        :for={i <- if(@label_position == "inside", do: @items, else: [])}
        data-part="bar-list-item"
        data-label-position="inside"
      >
        <div
          data-part="bar-list-track"
          class="relative h-[38px] overflow-hidden rounded-[10px] bg-panel"
        >
          <i
            data-part="bar-list-bar"
            aria-hidden="true"
            class="absolute inset-y-0 left-0 block origin-left rounded-[10px] bg-[color-mix(in_oklab,var(--lu-accent)_22%,var(--lu-bg-panel))] transition-transform duration-700 ease-[cubic-bezier(.2,.8,.2,1)] starting:scale-x-0 motion-reduce:transition-none"
            style={"width:#{i.width}%;transition-delay:#{i.delay}s"}
          ></i>
          <div
            data-part="bar-list-row"
            class="relative flex h-full items-center justify-between gap-2.5 px-3.5"
          >
            <span data-part="bar-list-label" class="truncate text-[13.5px] font-medium">{i.label}</span><b
              data-part="bar-list-value"
              class="font-semibold tabular-nums"
            >{i.value}</b>
          </div>
        </div>
      </li>
      <li
        :for={i <- if(@label_position == "inside", do: [], else: @items)}
        data-part="bar-list-item"
        class="flex flex-col gap-1.5"
      >
        <div
          data-part="bar-list-row"
          class="flex flex-wrap items-center justify-between gap-2.5 text-[13px]"
        >
          <span data-part="bar-list-label">{i.label}</span><b
            data-part="bar-list-value"
            class="tabular-nums"
          >{i.value}</b>
        </div>
        <div
          data-part="bar-list-track"
          class="h-1 overflow-hidden rounded-xs bg-sunken"
          aria-hidden="true"
        >
          <i
            data-part="bar-list-bar"
            class="block h-full rounded-xs bg-accent-500"
            style={"width:#{i.width}%"}
          ></i>
        </div>
      </li>
    </ul>
    """
  end

  # -- heatmap (dots, or the hour x day grid) ---------------------------------------------------

  attr :variant, :string,
    default: "dots",
    values: ~w(dots grid),
    doc:
      "`dots`: the round map of `levels` (activity). `grid`: the hour x day map of the Panelo analytics: 18px cells with a 4px corner, row labels on the right, column labels below, the scale in `accent-500` and a forecast in grey."

  attr :levels, :list,
    default: [],
    doc: "`dots`: one level per cell, 0 to 4, row by row."

  attr :rows, :list,
    default: [],
    doc:
      "`grid`: one list per row, top to bottom, with one number per column, `0..100` (the share of the accent mixed into the empty colour) or `nil` (no data: the empty cell)."

  attr :row_labels, :list, default: [], doc: "`grid`: the label at the right of each row (`19h`)."
  attr :col_labels, :list, default: [], doc: "`grid`: the label under each column (`seg 2`)."

  attr :forecast_from, :integer,
    default: nil,
    doc:
      "`grid`: index of the first forecast column; from there the cells are grey (`chart-ghost` over the empty colour) instead of the accent."

  attr :columns, :integer, default: 20
  attr :size, :integer, default: 12, doc: "The cell size in pixels."
  attr :shape, :string, default: "round", values: ~w(round square)
  attr :label, :string, required: true, doc: "What the map shows, for assistive technology."
  attr :titles, :list, default: nil, doc: "A `title` per cell (row by row)."
  attr :less, :string, default: nil, doc: "Text before the scale; no scale without it."
  attr :more, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  @heat_fallback %{
    0 => "var(--heat0, var(--lu-bg-sunken))",
    1 => "var(--heat1, color-mix(in oklab, var(--lu-accent-500) 25%, var(--lu-bg-sunken)))",
    2 => "var(--heat2, color-mix(in oklab, var(--lu-accent-500) 50%, var(--lu-bg-sunken)))",
    3 => "var(--heat3, color-mix(in oklab, var(--lu-accent-500) 75%, var(--lu-bg-sunken)))",
    4 => "var(--heat4, var(--lu-accent-500))"
  }

  def heatmap(%{variant: "grid"} = assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :hm, grid_cells(assigns))
    assigns = settle(assigns, changed0, hm: [:rows, :forecast_from, :titles])

    ~H"""
    <div class={["flex flex-col gap-2", @class]} data-part="heatmap" data-variant="grid" {@rest}>
      <div class="grid grid-cols-[minmax(0,1fr)_40px] gap-x-2">
        <div
          data-part="heatmap-grid"
          role="img"
          aria-label={@label}
          class="grid gap-[3px]"
          style={"grid-template-columns:repeat(#{@hm.cols},minmax(0,1fr))"}
        >
          <i
            :for={c <- @hm.cells}
            data-part="heatmap-cell"
            data-forecast={c.forecast && ""}
            title={c.title}
            class="block h-[18px] rounded-[4px]"
            style={c.style}
          ></i>
        </div>
        <div
          data-part="heatmap-rows"
          aria-hidden="true"
          class="grid auto-rows-[18px] gap-[3px] text-[11px] text-muted"
        >
          <span :for={l <- @row_labels} class="flex items-center leading-none">{l}</span>
        </div>
      </div>
      <div
        :if={@col_labels != []}
        data-part="heatmap-cols"
        aria-hidden="true"
        class="grid grid-cols-[minmax(0,1fr)_40px] gap-x-2 text-[11px] text-muted"
      >
        <div
          class="grid text-center"
          style={"grid-template-columns:repeat(#{@hm.cols},minmax(0,1fr))"}
        >
          <span :for={l <- @col_labels} class="truncate">{l}</span>
        </div>
      </div>
      <div
        :if={@less}
        data-part="heatmap-scale"
        class="flex flex-wrap items-center gap-1 text-xs leading-4 text-muted"
        aria-hidden="true"
      >
        <span data-part="heatmap-less">{@less}</span>
        <i
          :for={p <- [0, 25, 50, 75, 100]}
          data-part="heatmap-swatch"
          class="block size-2.5 rounded-[3px]"
          style={heat_mix(p, false)}
        ></i>
        <span data-part="heatmap-more">{@more}</span>
      </div>
    </div>
    """
  end

  def heatmap(assigns) do
    changed0 = assigns.__changed__
    radius = if assigns.shape == "round", do: "50%", else: "3px"
    titles = assigns.titles || []

    cells =
      assigns.levels
      |> Enum.with_index()
      |> Enum.map(fn {l, i} ->
        %{bg: "background:" <> @heat_fallback[min(max(l, 0), 4)], title: Enum.at(titles, i)}
      end)

    assigns =
      assigns
      |> assign(:cells, cells)
      |> assign(
        :grid_style,
        "display:grid;grid-template-columns:repeat(#{assigns.columns},#{assigns.size}px);gap:4px"
      )
      |> assign(
        :cell_style,
        "width:#{assigns.size}px;height:#{assigns.size}px;border-radius:#{radius};"
      )
      |> assign(:scale, Enum.map(0..4, &@heat_fallback[&1]))

    assigns =
      settle(assigns, changed0,
        grid_style: [:columns, :size],
        cell_style: [:size, :shape],
        scale: []
      )

    ~H"""
    <div class={@class} data-part="heatmap" {@rest}>
      <div data-part="heatmap-grid" role="img" aria-label={@label} style={@grid_style}>
        <i :for={c <- @cells} data-part="heatmap-cell" title={c.title} style={@cell_style <> c.bg}></i>
      </div>
      <div
        :if={@less}
        data-part="heatmap-scale"
        class="mt-2 flex flex-wrap items-center gap-1 text-xs leading-4 text-muted"
        aria-hidden="true"
      >
        <span data-part="heatmap-less">{@less}</span>
        <i
          :for={bg <- @scale}
          data-part="heatmap-swatch"
          style={@cell_style <> "background:" <> bg}
        ></i>
        <span data-part="heatmap-more">{@more}</span>
      </div>
    </div>
    """
  end

  defp grid_cells(a) do
    cols = a.rows |> Enum.map(&length/1) |> Enum.max(fn -> 0 end)
    titles = a.titles || []

    cells =
      a.rows
      |> Enum.with_index()
      |> Enum.flat_map(fn {row, r} ->
        row
        |> Enum.with_index()
        |> Enum.map(fn {v, c} ->
          forecast = a.forecast_from != nil and c >= a.forecast_from

          %{
            style: heat_mix(v, forecast),
            forecast: forecast,
            title: Enum.at(titles, r * cols + c)
          }
        end)
      end)

    %{cols: max(cols, 1), cells: cells}
  end

  # the empty colour with `p`% of the accent (or of the grey of the forecast) mixed in
  defp heat_mix(v, forecast) do
    p = if is_number(v), do: v |> max(0) |> min(100) |> round(), else: 0
    base = if forecast, do: "var(--lu-chart-ghost)", else: "var(--lu-accent-500)"
    "background:color-mix(in oklab,#{base} #{p}%,var(--lu-line))"
  end

  # -- generic chart (hook) ---------------------------------------------------------------------

  @doc """
  The generic, options-driven chart: ApexCharts-shaped options drawn as SVG by the `LedgerUI.Chart`
  hook (supported subset only; everything else is ignored).

  ## Stacked bars

  `chart: %{type: "bar", stacked: true}` with several series piles the series up, in order, from the
  baseline (bottom to top for columns, left to right with `plotOptions: %{bar: %{horizontal: true}}`).
  Each segment is its own `rect` with `data-part="chart-stack-segment"` (`data-series`, `data-index`).
  Positive values pile up from 0, negative ones down from 0; the axis spans the stack totals (its top is raised to a round step) unless
  `yaxis.min`/`max` are given. `plotOptions.bar.borderRadius` rounds only the outermost segment
  (default: square).

      <.chart id="seg" options={%{
        chart: %{type: "bar", stacked: true, height: 280},
        series: [%{name: "Loja", data: [12, 18]}, %{name: "Online", data: [7, 9]}],
        xaxis: %{categories: ["Jan", "Fev"]}
      }} />

  ## Range band on the X axis

  `annotations: %{xaxis: [%{x: "Mar", x2: "Mai", tone: "neg", label: %{text: "Ruptura"}}]}` draws a
  translucent rectangle (`data-part="chart-band"`, opacity `.15`, `opacity` overrides it) behind the
  series. `x`/`x2` are a category (text) or an index (number, fractions allowed); without `x2` the
  band covers that one category. On bar charts the band covers whole slots; on line charts it runs
  from point to point. `tone` is `neg`, `warn`, `pos` or `info` (default) and uses the theme
  tokens; `fillColor` is accepted only as a theme variable (`"var(--lu-chart-3)"`), a loose hex is
  ignored. `label.text` is written at the top of the band.

  ## Column width and per-series area

    * `plotOptions: %{bar: %{columnWidth: "45%"}}` (a percentage of the category slot, a string or a
      number; default `60%`) sets the width of the columns (stacked) or of the group (grouped).
      `maxColumnWidth` is the cap in px (default `40`; `false` removes the cap). Without them the
      columns are `min(slot * 0.6, 40)` wide, as always.
    * `type: "area"` in `chart` fills every series. To fill only some, keep `type: "line"` and mark the
      series: `%{name: "Stock", data: [..], area: true}` (or `type: "area"`). The fill is
      `data-part="chart-area"`.

  ## Projection bars, whiskers and the "today" line (bar)

    * `plotOptions: %{bar: %{projectedFrom: 7}}` (an index or a category name): from that category on
      the bars (simple and stacked) are translucent (`projectedFillOpacity`, default `.28`) with a dashed
      outline in their own colour (`projectedStrokeDashArray`, default `"3 2"`; `projectedStrokeWidth`,
      default `1.2`), marked `data-projected`.
    * `series[].error: %{lower: [..], upper: [..]}` draws an interval whisker (a stem with two 6px caps,
      `data-part="chart-whisker"`) on the bars that have both limits, only from `projectedFrom` on, and
      the axis grows to fit the upper limits (simple bars).
    * `annotations: %{xaxis: [%{x: 6, split: %{before: "realizado", after: "projeção"}}]}` draws a dashed
      vertical line between the category `x` and the next, with a text on each side (`split: true` uses
      the translated "actual" / "projection"); `line: true` is a line through the category `x`
      (`label.text` writes a text on top). Vertical (column) bars and line charts.
    * `legend: %{projection: true, error: "Faixa"}` adds legend items to the bar chart: the translucent
      swatch and the whisker glyph (`true`: the translated "Projection" / "Uncertainty band").
      With `projection`/`error` (or `legend: %{show: "always"}`) the real series' item, with its name, is
      drawn first, even with a single series; the legend height is reserved above the plot.
    * `yaxis: %{width: 80}` sets the left margin in px; by default it follows the widest Y label
      (46px at least, 70px for horizontal bars).

  ## Markers, curve and dashes (line and area)

    * `markers: %{size: 4}` draws a circle on every point (`data-part="chart-marker"`); a list
      (`size: [0, 4]`) sets it per series, `0` meaning none.
    * `stroke: %{curve: "straight"}`: `"straight"` or `"smooth"` (the default, as before), one value
      for all series or a list per series (`["straight", "smooth"]`).
    * `stroke: %{dashArray: [0, 6]}` becomes `stroke-dasharray`: a number for all series or a list
      per series; `0` is solid.

  ## Shared tooltip

  With a `tooltip` map in the options (and not `enabled: false`), hovering or focusing a category
  shows a vertical guide (a horizontal one for horizontal bars) and a box with the value of each
  series at that category, formatted by `tooltip.y.formatter` (a name from the built-in formatters,
  given through `formatters: %{"tooltip.y.formatter" => "brl_thousands"}`). A `nil` value shows
  "—". `tooltip: %{total: true}` adds a total row (`totalLabel` renames it; handy when stacked).
  Without a `tooltip` option nothing is drawn, so existing charts are unchanged.

  Accessibility: the SVG becomes focusable (`tabindex="0"`); once focused, the arrow keys move
  between categories, `Home`/`End` jump to the first/last one and `Escape` hides the tooltip. The
  box is a polite live region (`role="status"`), and the SVG carries a `<desc>` with every value, so
  the data is available to assistive technology without hovering. (`line_chart/1`, which is
  server-rendered, has the same keys, point by point, and a tooltip that is a polite live region.)

  ## Few X labels and missing points

  `xaxis: %{tickAmount: 5}` writes about 5 category labels (first and last always, the others spread
  evenly) instead of all of them; the grid and the data are unchanged. A `nil` in a series' `data`
  is a point without data: the line breaks there (nothing is drawn at 0), an area does not fill it,
  markers skip it, bars skip it, and the tooltip shows "\u2014" for that series.

  ## Formatters

  Formatters are named, since the options travel as JSON; give them with `formatters`
  (`%{"yaxis.labels.formatter" => "k", "tooltip.y.formatter" => "brl_full"}`). Available:

  | name | 12000 | 1500 | 1234.56 |
  |---|---|---|---|
  | `thousands_br` | `12 mil` | `1,5 mil` | `1,2 mil` |
  | `k` | `12k` | `1,5k` | `1,2k` |
  | `brl_thousands` | `R$ 12 mil` | `R$ 1,5 mil` | `R$ 1,2 mil` |
  | `brl_compact` | `R$ 12 mil` | `R$ 1,5 mil` | `R$ 1,2 mil` |
  | `brl_full` | `R$ 12.000,00` | `R$ 1.500,00` | `R$ 1.234,56` |

  `thousands_br` is the pt-BR compact number without prefix: above 1 million it writes `mi`
  (`2600000` -> `2,6 mi`, `40000000` -> `40 mi`), between 1 thousand and 1 million `mil`, below that the
  number as is. `brl_compact` is the same with `R$` in front, and also writes `R$ 1,2 bi` (billions).
  `brl_thousands` always counts in thousands (`40000000` -> `R$ 40000 mil`): for large values use `brl_compact`.

  plus the older `thousands` (`12k`, no rounding), `thousands_round`, `dollars`, `number_br`
  (`12.000`), `brl` (`R$ 1234,5`: only swaps the decimal point; use `brl_full` for money),
  `percent`, `percent_round`, `round`, `hours`, `minutes` and `none`. For the server-rendered
  `line_chart/1` the same exist as functions (`format_thousands_br/1`, `format_k/1`,
  `format_brl_thousands/1`, `format_brl_compact/1`, `format_brl_full/1`) to pass as `axis_format` / `value_format`.

  ## Chart.js engine (optional)

  `engine="chartjs"` draws `line`, `area`, `bar`, `donut` and `pie` with [Chart.js](https://www.chartjs.org/)
  instead of the kit's SVG. The package does **not** bundle Chart.js: the app loads it and exposes it
  as `window.Chart` (`import Chart from "chart.js/auto"; window.Chart = Chart`, or a `<script>` tag). The
  hook uses it only when `window.Chart` exists; without it (or for any other chart type) the SVG is
  drawn, so the page never breaks. The same options are read (`series`, `xaxis.categories`, `labels`,
  `colors`, `stroke`, `markers`, `chart.stacked`, `plotOptions.bar.horizontal`, `yaxis`, formatters);
  the tooltip is Chart.js's own and the legend is always the one rendered by the server (`legend`), so
  the canvas has none.

  Series colours come from the kit tokens: `--lu-series-1` to `--lu-series-5` (under
  `data-palette="midone"`: accent, pending = warn, success = pos, warning = warn-2, danger = neg),
  or a name in `colors` / `series[].color`: `primary`, `secondary` (neutral), `success`, `pending`,
  `warning`, `danger`, or any CSS colour / `var(--lu-...)`. Colours are read when the chart is drawn;
  after a theme switch draw again (push `ledger:chart` or patch). Areas and bars use the colour at
  15% and 40%, a doughnut slice the colour at 40% with a 1px edge, as the Midone chart does.

      <.chart
        id="sales"
        engine="chartjs"
        options={%{chart: %{type: "area", height: 230}, series: [...], xaxis: %{categories: ~w(Jan Feb)}}}
        legend={[%{label: "This year"}, %{label: "Last year", tone: "secondary", dashed: true}]}
      />

  ## Options reference
  """
  attr :id, :string, required: true, doc: "DOM id; also what `push_event` payloads target."

  attr :options, :any,
    required: true,
    doc: "ApexCharts-shaped options, a map (encoded to JSON) or an encoded JSON string."

  attr :formatters, :map,
    default: %{},
    doc:
      ~s(Options path to built-in formatter name, e.g. `%{"yaxis.labels.formatter" => "thousands"}`.)

  attr :table_toggle, :any,
    default: false,
    doc: "Reserved: a Chart / Table switch (not drawn yet)."

  attr :summary, :boolean,
    default: false,
    doc: "Reserved: the cursor summary line (not drawn yet)."

  attr :on_cursor, :string, default: nil, doc: "LiveView event pushed as the cursor moves."

  attr :engine, :string,
    default: "svg",
    values: ~w(svg chartjs),
    doc:
      "`\"svg\"` (the default) draws the SVG of the kit; `\"chartjs\"` draws with Chart.js when the app provides `window.Chart` (see \"Chart.js engine\"), else the SVG."

  attr :legend, :list,
    default: nil,
    doc:
      "Legend drawn by the server under the chart: maps with `:label`, `:series` (1..5, the series colour; default the item's position) or `:tone`, `:value` and `:dashed`."

  attr :class, :any, default: nil
  attr :rest, :global

  # classes of the nodes the `LedgerUI.Chart` hook creates (the Tailwind scan only reads `lib/`)
  @chart_cls %{
    "svg" => @svg,
    "gridline" => @grid,
    "axis" => @axis,
    "line" => @line,
    "band" => "pointer-events-none",
    "marker" => "stroke-panel [stroke-width:2]",
    "guide" => "stroke-chart-ghost [stroke-dasharray:3_3]",
    "hit" => "cursor-crosshair",
    "tip" => @tip,
    "tip_title" => @tip_cls["title"],
    "tip_row" => @tip_cls["row"],
    "tip_name" => @tip_cls["name"],
    "tip_value" => @tip_cls["value"],
    "tip_dot" => @tip_cls["dot"],
    "tip_total" => "mt-1 border-t border-line pt-1 font-semibold",
    "seg" =>
      "cursor-pointer transition-[opacity,stroke-width] duration-150 data-[state=dim]:opacity-[.28]!"
  }

  @chart_cls_json Jason.encode!(@chart_cls)

  # `options` and `formatters` are encoded inside the template, not into an assign made here: an
  # assign made in the function body is always marked as changed, so any other attribute changing
  # (`class`) would send the whole JSON again.
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def chart(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:canvas_id, assigns.id <> "-canvas")
      |> then(&settle(&1, changed0, canvas_id: [:id]))

    ~H"""
    <div
      id={@id}
      class={cx(["relative", @class])}
      phx-hook="LedgerUI.Chart"
      data-lu-cls={cls_json()}
      data-options={json(@options)}
      data-formatters={Jason.encode!(@formatters)}
      data-on-cursor={@on_cursor}
      data-engine={@engine == "chartjs" && "chartjs"}
      data-lu-chart-label={hook_text("chart.aria", @locale)}
      data-lu-total-label={hook_text("chart.sum", @locale)}
      data-lu-split-before={hook_text("chart.split_before", @locale)}
      data-lu-split-after={hook_text("chart.split_after", @locale)}
      data-lu-projection-label={hook_text("chart.projection", @locale)}
      data-lu-error-label={hook_text("chart.band", @locale)}
      data-part="chart"
      {@rest}
    >
      <div id={@canvas_id} phx-update="ignore" data-canvas></div>
      <ul
        :if={@legend}
        data-part="chart-legend"
        class="mt-4 flex flex-wrap items-center justify-center gap-x-5 gap-y-2 text-xs text-muted"
      >
        <li :for={{item, i} <- Enum.with_index(@legend, 1)} class="flex items-center gap-2">
          <span class={legend_swatch(item, i)}></span>
          {item[:label]}
          <span :if={item[:value]} class="ms-auto font-medium text-ink">{item[:value]}</span>
        </li>
      </ul>
    </div>
    """
  end

  # The series colour of a legend item: `:tone` (the Midone names) or `:series` (the `--lu-series-N`
  # tokens, which the midone palette maps to accent, warn, pos, warn-2, neg); `:dashed` draws a dash.
  @legend_series %{
    1 => "bg-series-1",
    2 => "bg-series-2",
    3 => "bg-series-3",
    4 => "bg-series-4",
    5 => "bg-series-5"
  }
  @legend_dash %{
    1 => "border-series-1",
    2 => "border-series-2",
    3 => "border-series-3",
    4 => "border-series-4",
    5 => "border-series-5"
  }
  @legend_tone %{
    "primary" => {"bg-accent", "border-accent"},
    "secondary" => {"bg-neutral", "border-neutral"},
    "success" => {"bg-pos", "border-pos"},
    "pending" => {"bg-warn", "border-warn"},
    "warning" => {"bg-warn-2", "border-warn-2"},
    "danger" => {"bg-neg", "border-neg"}
  }

  defp legend_swatch(item, i) do
    {bg, border} =
      case item[:tone] do
        nil ->
          n = item[:series] || rem(i - 1, 5) + 1
          {@legend_series[n], @legend_dash[n]}

        tone ->
          @legend_tone[tone]
      end

    if item[:dashed],
      do: ["w-3.5 border-t-2 border-dashed", border],
      else: ["size-2.5 shrink-0 rounded-full", bg]
  end

  defp cls_json, do: @chart_cls_json

  # A text of the hook: sent only when the locale is not English (the hook's own texts).
  defp hook_text(key, locale) do
    if I18n.locale(locale) == "en", do: nil, else: I18n.t(key, locale)
  end

  defp json(v) when is_binary(v), do: v
  defp json(v), do: Jason.encode!(v)
end
