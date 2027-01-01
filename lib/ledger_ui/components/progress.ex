defmodule LedgerUI.Components.Progress do
  @moduledoc """
  Progress bar (`progress/1`), the stacked bar of parts of a total (`progress_stack/1`, also
  `stacked_bar/1`), the labelled row of the Panelo dashboards (`progress_row/1`) and the ring
  (`progress_ring/1`). Styled
  only with Tailwind utilities (the colour enters as `--c`/`--c-on`, see `LedgerUI.Color`).

      <.progress value={64} color="primary" />
      <.progress value={92} size="xl" label="92%" />
      <.progress indeterminate color="info" />
      <.progress_stack label="Sales by channel">
        <:segment value={46} label="Counter" />
        <:segment value={33} label="Online" />
      </.progress_stack>
      <.progress_ring value={64} />
      <.progress_ring size="xs" segments={[%{value: 40, tone: "blue"}, %{value: 35, tone: "yellow"}]} />
      <.progress_row label="Lead" value={100} note="248 negócios" amount="R$ 694.400" />

  `variant` and `size` default to the Panelo bar: 6px, radius 3, a `bg-sunken` track and an
  `accent-500` fill (`color` left out; a `color` brings the earlier tinted track, and `size="md"` the 8px bar). `label` is the accessible name
  (`role="progressbar"`, with `aria-valuenow`); with `size="xl"` it is drawn inside the bar
  instead. `active` runs stripes over the bar, `indeterminate` slides it, with `shine` it is a
  light that passes; `loop` fills the bar and empties it again (`mo-fillw`, CSS only).

  `variant="brand"` fills the bar with the brand gradient (`--lu-fill-brand`). `pattern="hatched"` lays
  still stripes over the fill, `marker` draws a light mark at its end and `track="framed"` puts the bar
  in a bordered track with 3px of room; the three work alone or together, and in `progress_stack/1` too:

      <.progress value={34} size="lg" variant="brand" pattern="hatched" marker track="framed" label="Limit" />
      <.progress_stack pattern="hatched" marker track="framed" label="Revenue by source">
        <:segment value={58} tone="brand" label="Services" />
        <:segment value={28} tone="violet" label="Products" />
      </.progress_stack>
  """
  use LedgerUI.Component

  alias LedgerUI.Components.BarLook

  @colors ~w(neutral primary secondary info success warning error white)

  # Midone skin: a tray track and a bar that is a 40% fill of the colour with a 90% border. The
  # template's bar is the `primary` one: the default `neutral` takes the accent under the palette.
  @midone_track "midone:bg-tray"
  @midone_accent "midone:[--c:var(--color-accent)]"
  @midone_bar "midone:border midone:border-[color-mix(in_oklab,var(--c)_90%,transparent)] midone:bg-[color-mix(in_oklab,var(--c)_40%,transparent)]"

  # the bar height is a variable: `height` (in Tailwind steps) wins over `size`
  @hgt %{
    4 => "[--hgt:4px]",
    6 => "[--hgt:6px]",
    8 => "[--hgt:8px]",
    12 => "[--hgt:12px]",
    16 => "[--hgt:16px]",
    18 => "[--hgt:18px]"
  }
  # the arcs of the SVG ring are `stroke: currentColor`, so the tone is a text colour
  @ring_arc %{
    "blue" => "text-tone-blue-solid",
    "green" => "text-tone-green-solid",
    "yellow" => "text-tone-yellow-solid",
    "orange" => "text-tone-orange-solid",
    "violet" => "text-tone-violet-solid",
    "cyan" => "text-tone-cyan-solid",
    "red" => "text-tone-red-solid",
    "gray" => "text-tone-gray-solid",
    "accent" => "text-accent-500"
  }
  # circumference of the ring of the board: r = 11 in a 28 box
  @ring_len 69.12

  @size_px %{"sm" => 4, "md" => 8, "lg" => 12, "xl" => 18}

  # background colour of the bar by variant; the gradient is an image, so no colour under it
  @bar_bg %{
    nil => "bg-(--c)",
    "solid" => "bg-(--c)",
    "soft" => "bg-[color-mix(in_oklab,var(--c)_55%,var(--lu-bg-panel))]",
    "gradient" => "bg-transparent",
    "brand" => "bg-fill-brand"
  }

  @bar_image %{
    "gradient" => "bg-[linear-gradient(90deg,var(--lu-accent-300),var(--c))]"
  }

  @stripes "bg-[repeating-linear-gradient(45deg,rgba(255,255,255,.22)_0_8px,transparent_8px_16px)] " <>
             "bg-[size:22px_22px] animate-[lu-stripes_.8s_linear_infinite]"
  @shine "bg-[linear-gradient(90deg,transparent,var(--c),transparent)] animate-[lu-ind_1.3s_ease-in-out_infinite]"
  @fill_loop "animate-[mo-fillw_5s_cubic-bezier(.4,0,.2,1)_infinite] motion-reduce:animate-none"
  @slide "animate-[lu-ind_1.3s_ease-in-out_infinite]"

  attr :value, :any, default: 0, doc: "A number between 0 and `max`."
  attr :max, :any, default: 100

  attr :color, :string,
    default: nil,
    values: [nil | @colors],
    doc: "`nil` (default): the accent fill on a `bg-sunken` track (Panelo)."

  attr :variant, :string,
    default: nil,
    values: [nil, "solid", "soft", "gradient", "brand"],
    doc:
      "`gradient` goes from a light accent to `color`; `brand` is the brand gradient (`--lu-fill-brand`), whatever the `color`."

  attr :pattern, :string,
    default: nil,
    values: [nil, "hatched"],
    doc:
      "`hatched`: still diagonal stripes over the fill, in any `color` and `variant` (`active` is the moving ones and wins)."

  attr :marker, :boolean,
    default: false,
    doc: "A light mark at the end of the fill (not on an empty or `indeterminate` bar)."

  attr :track, :string,
    default: "plain",
    values: ~w(plain framed),
    doc:
      "`framed`: a `bg-panel` track with a border and 3px of room around the fill (the bar keeps the height of `size`, the track is 6px taller)."

  attr :size, :string,
    default: nil,
    values: [nil, "sm", "md", "lg", "xl"],
    doc: "`nil` is the 6px bar; `sm` 4px, `md` 8px, `lg` 12px, `xl` 18px."

  attr :height, :string, default: nil, values: [nil, "", "1", "1.5", "2", "3", "4"]
  attr :active, :boolean, default: false
  attr :indeterminate, :boolean, default: false
  attr :shine, :boolean, default: false

  attr :loop, :boolean,
    default: false,
    doc:
      "The canvas loop (`mo-fillw`): the bar fills up to `value`, then empties, forever (demos)."

  attr :label, :string, default: nil
  attr :class, :any, default: nil
  attr :bar_class, :any, default: nil
  attr :rest, :global

  def progress(assigns) do
    changed0 = assigns.__changed__
    pct = percent(assigns.value, assigns.max)
    xl? = assigns.size == "xl"
    framed? = assigns.track == "framed"
    aria? = assigns.label != nil and not xl? and not assigns.indeterminate

    assigns =
      assigns
      |> assign(
        :classes,
        cx([
          "overflow-hidden",
          if(framed?,
            do: [BarLook.framed(), "h-[calc(var(--hgt)+6px)]"],
            else: "rounded-full h-(--hgt)"
          ),
          if(assigns.color == nil,
            do: [
              !framed? && "bg-sunken",
              "[--c:var(--lu-accent-500)] [--c-on:var(--lu-bg-panel)]"
            ],
            else: [
              !framed? && "bg-[color-mix(in_oklab,var(--c)_14%,var(--lu-bg-sunken))]",
              LedgerUI.Color.vars(assigns.color)
            ]
          ),
          !framed? && @midone_track,
          if(assigns.color in [nil, "neutral"],
            do: @midone_accent,
            else: LedgerUI.Midone.vars(assigns.color)
          ),
          @hgt[height_px(assigns)]
        ])
      )
      |> assign(:bar_classes, bar_classes(assigns, xl?, pct != "0"))
      |> assign(:bar_style, bar_style(assigns, pct))
      |> assign(:attrs, root_attrs(assigns, aria?))
      |> assign(:inner_label, if(xl?, do: assigns.label))

    assigns =
      settle(assigns, changed0,
        classes: [:color, :height, :size, :track],
        bar_classes: bar_sources(assigns),
        bar_style: [:loop, :indeterminate, :shine, :value, :max],
        attrs: [:rest, :label, :size, :indeterminate, :max, :value],
        inner_label: [:size, :label]
      )

    ~H"""
    <div data-part="progress" class={[@classes, @class]} {@attrs}>
      <i data-part="progress-bar" class={[@bar_classes, @bar_class]} style={@bar_style}>{@inner_label}</i>
    </div>
    """
  end

  defp height_px(%{height: h}) when h not in [nil, ""], do: round(parse_num(h) * 4)
  defp height_px(%{size: size}) when is_map_key(@size_px, size), do: @size_px[size]
  defp height_px(_), do: 6

  # with a marker the classes also read the value (an empty bar has no mark)
  defp bar_sources(%{marker: true}), do: [:value, :max | bar_sources(nil)]

  defp bar_sources(_),
    do: [:indeterminate, :shine, :variant, :loop, :active, :size, :pattern, :marker, :color]

  defp bar_classes(a, xl?, filled?) do
    [
      "block h-full rounded-[inherit] transition-[width] duration-500 ease-[cubic-bezier(.2,.8,.2,1)]",
      if(a.indeterminate and a.shine, do: "bg-transparent", else: @bar_bg[a.variant]),
      (a.variant not in ["gradient", "brand"] and not (a.indeterminate and a.shine)) &&
        @midone_bar,
      cond do
        a.loop and not a.indeterminate -> @fill_loop
        a.indeterminate and a.shine -> @shine
        a.indeterminate -> @slide
        a.active -> @stripes
        true -> @bar_image[a.variant]
      end,
      (a.pattern == "hatched" and not a.active and not a.indeterminate) &&
        BarLook.hatch(
          if(a.color in ["neutral", "white"] and a.variant != "brand", do: :on, else: :fill)
        ),
      (a.marker and filled? and not a.indeterminate) && BarLook.marker(),
      xl? && "flex items-center justify-end text-[11px] font-semibold not-italic",
      xl? && if(a.marker, do: "pr-3.5", else: "pr-2"),
      xl? && if(a.variant == "brand", do: "text-on-fill-brand", else: "text-(--c-on)")
    ]
  end

  defp bar_style(%{loop: true, indeterminate: false}, pct), do: "--w:#{pct}%;width:#{pct}%"
  defp bar_style(%{indeterminate: true, shine: true}, _), do: "width:100%"
  defp bar_style(%{indeterminate: true}, _), do: "width:35%"
  defp bar_style(_, pct), do: "width:#{pct}%"

  # `style` and the aria attributes go in a map: a nil value would render an empty attribute.
  defp root_attrs(assigns, aria?) do
    if aria? do
      Map.merge(assigns.rest, %{
        :role => "progressbar",
        :"aria-label" => assigns.label,
        :"aria-valuemin" => "0",
        :"aria-valuemax" => to_string(assigns.max),
        :"aria-valuenow" => to_string(pct_value(assigns.value))
      })
    else
      assigns.rest
    end
  end

  defp parse_num(s) do
    {n, _} = Float.parse(s)
    n
  end

  defp ring_arcs(arcs, max) do
    {list, _} =
      arcs
      |> Enum.with_index()
      |> Enum.map_reduce(0.0, fn {arc, i}, acc ->
        len = percent(arc[:value] || 0, max) |> parse_pct() |> Kernel.*(@ring_len / 100)

        {%{
           i: i,
           dash: "#{ring_num(len)} #{ring_num(@ring_len)}",
           offset: if(acc == 0.0, do: "0.00", else: ring_num(-acc)),
           class: @ring_arc[arc[:tone]] || @ring_arc["accent"]
         }, acc + len}
      end)

    Enum.reject(list, &(&1.dash |> String.split(" ") |> hd() == "0"))
  end

  defp parse_pct(s) do
    {n, _} = Float.parse(s)
    n
  end

  defp ring_num(n), do: n |> Float.round(2) |> :erlang.float_to_binary(decimals: 2)

  defp pct_value(v) when is_number(v), do: v
  defp pct_value(_), do: 0

  @doc false
  def percent(value, max) when is_number(value) and is_number(max) and max > 0 do
    value |> Kernel./(max) |> Kernel.*(100) |> min(100) |> max(0) |> fmt()
  end

  def percent(_, _), do: "0"

  defp fmt(n) when is_integer(n), do: Integer.to_string(n)

  defp fmt(n) when is_float(n) do
    r = Float.round(n, 1)
    if r == Float.round(r), do: r |> round() |> Integer.to_string(), else: Float.to_string(r)
  end

  # `--chart-N` of the series (the same five colours as the charts)
  @chart %{
    "1" => "bg-chart-1",
    "2" => "bg-chart-2",
    "3" => "bg-chart-3",
    "4" => "bg-chart-4",
    "5" => "bg-chart-5"
  }

  # the solid tones of the Panelo palette (`bg-tone-<t>-solid`); `neutral` is the `ink` at 20% filler
  @tone_bg %{
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid",
    "neutral" => "bg-ink/20",
    "brand" => "bg-fill-brand"
  }
  @tones ~w(blue green yellow orange violet cyan red gray neutral brand)

  attr :max, :any, default: 100
  attr :label, :string, default: nil

  attr :pattern, :string,
    default: nil,
    values: [nil, "hatched"],
    doc: "`hatched`: still diagonal stripes over every segment."

  attr :marker, :boolean,
    default: false,
    doc: "A light mark at the end of the first segment (a segment takes `marker` too)."

  attr :track, :string,
    default: "plain",
    values: ~w(plain framed),
    doc:
      "`framed`: an 18px `bg-panel` track with a border and 3px of room around the segments, which become 12px pills."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :segment, required: true do
    attr :value, :any, required: true

    attr :tone, :string,
      values: @tones,
      doc:
        "The solid tone of the segment (`blue`..`gray`, `neutral` for `ink` at 20%, or `brand` for the brand gradient)."

    attr :color, :string, doc: "`c1`..`c5` or `1`..`5` (the chart colours); `tone` wins."
    attr :label, :string
    attr :marker, :boolean, doc: "The light mark at the end of this segment."
  end

  def progress_stack(assigns) do
    changed0 = assigns.__changed__

    hatched? = assigns.pattern == "hatched"
    # the mark has a width of its own: an empty segment never has it
    first = Enum.find_index(assigns.segment, &(&1.value > 0))

    segments =
      assigns.segment
      |> Enum.with_index(1)
      |> Enum.map(fn {seg, i} ->
        %{
          title: seg[:label],
          class: [
            @tone_bg[seg[:tone]] || @chart[chart(seg[:color], i)] || @chart["1"],
            hatched? && BarLook.hatch(if(seg[:tone] == "neutral", do: :quiet, else: :fill)),
            (seg.value > 0 and Map.get(seg, :marker, assigns.marker and i - 1 == first)) &&
              BarLook.marker()
          ],
          style: "width:#{percent(seg.value, assigns.max)}%"
        }
      end)

    assigns =
      assigns
      |> assign(:segments, segments)
      |> assign(:attrs, stack_attrs(assigns))
      |> assign(
        :root_cls,
        if(assigns.track == "framed",
          do: [BarLook.framed(), "flex h-[18px] gap-[3px] overflow-hidden"],
          else: "flex h-1.5 gap-0.5 overflow-hidden rounded-[3px]"
        )
      )
      |> assign(
        :seg_radius,
        if(assigns.track == "framed", do: "rounded-full", else: "rounded-[3px]")
      )

    assigns =
      settle(assigns, changed0,
        segments: [:segment, :max, :pattern, :marker],
        attrs: [:label, :rest],
        root_cls: [:track],
        seg_radius: [:track]
      )

    ~H"""
    <div
      data-part="progress-stack"
      class={[@root_cls, @class]}
      {@attrs}
    >
      <i
        :for={seg <- @segments}
        data-part="progress-segment"
        class={["block h-full", @seg_radius, seg.class]}
        title={seg.title}
        style={seg.style}
      ></i>
    </div>
    """
  end

  attr :max, :any, default: 100
  attr :label, :string, default: nil

  attr :pattern, :string,
    default: nil,
    values: [nil, "hatched"],
    doc: "`hatched`: still diagonal stripes over every segment."

  attr :marker, :boolean,
    default: false,
    doc: "A light mark at the end of the first segment (a segment takes `marker` too)."

  attr :track, :string,
    default: "plain",
    values: ~w(plain framed),
    doc:
      "`framed`: an 18px `bg-panel` track with a border and 3px of room around the segments, which become 12px pills."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :segment, required: true do
    attr :value, :any, required: true
    attr :tone, :string, values: @tones
    attr :color, :string
    attr :label, :string
    attr :marker, :boolean, doc: "The light mark at the end of this segment."
  end

  @doc """
  The stacked bar of the Panelo board: 6px, radius 3, the solid tones of the palette with a 2px gap
  between segments. Same attributes and slots as `progress_stack/1` (this is that component under
  the name of the board).

      <.stacked_bar label="Pipeline por etapa">
        <:segment value={34} tone="blue" label="Lead" />
        <:segment value={26} tone="yellow" label="Proposta" />
        <:segment value={22} tone="neutral" label="Negociação" />
        <:segment value={18} tone="green" label="Fechado" />
      </.stacked_bar>
  """
  def stacked_bar(assigns), do: progress_stack(assigns)

  attr :label, :string, required: true, doc: "The name at the left (`Lead`)."

  attr :value, :any,
    default: 0,
    doc: "Fill of the bar, `0..max`. Ignored when the row has an inner block (a `stacked_bar`)."

  attr :max, :any, default: 100
  attr :note, :string, default: nil, doc: "Muted figure at the right of the bar (`248 negócios`)."

  attr :amount, :string,
    default: nil,
    doc: "The value in weight 500, at the far right (`R$ 694.400`)."

  attr :color, :string, default: nil, values: [nil | @colors]
  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block, doc: "Replaces the bar (a `<.stacked_bar>`)."

  @doc """
  A row of the Panelo dashboards: name (140px), a 6px bar that takes the rest, a muted note
  (96px, right) and a value in weight 500 (84px, right).

      <.progress_row label="Lead" value={100} note="248 negócios" amount="R$ 694.400" />
  """
  def progress_row(assigns) do
    ~H"""
    <div data-part="progress-row" class={["flex min-h-11 items-center gap-4 text-sm", @class]} {@rest}>
      <span data-part="progress-row-label" class="w-[140px] flex-none truncate text-ink">{@label}</span>
      <div data-part="progress-row-bar" class="min-w-0 flex-1">
        <%= if @inner_block == [] do %>
          <.progress value={@value} max={@max} color={@color} label={@label} />
        <% else %>
          {render_slot(@inner_block)}
        <% end %>
      </div>
      <span
        :if={@note}
        data-part="progress-row-note"
        class="w-24 flex-none text-right text-[13px] whitespace-nowrap text-muted"
      >{@note}</span>
      <span
        :if={@amount}
        data-part="progress-row-amount"
        class="w-[84px] flex-none text-right font-medium text-ink tabular-nums"
      >{@amount}</span>
    </div>
    """
  end

  defp stack_attrs(%{label: nil, rest: rest}), do: rest

  defp stack_attrs(%{label: l, rest: rest}),
    do: Map.merge(rest, %{:role => "img", :"aria-label" => l})

  defp chart(nil, i), do: to_string(i)
  defp chart("c" <> n, _), do: n
  defp chart(n, _), do: to_string(n)

  attr :value, :any, default: 0, doc: "A number between 0 and `max`."
  attr :max, :any, default: 100
  attr :color, :string, default: nil, values: [nil | @colors]
  attr :variant, :string, default: nil, values: [nil, "solid", "soft", "gradient", "brand"]
  attr :pattern, :string, default: nil, values: [nil, "hatched"]
  attr :marker, :boolean, default: false
  attr :track, :string, default: "plain", values: ~w(plain framed)
  attr :size, :string, default: nil, values: [nil, "sm", "md", "lg", "xl"]
  attr :height, :string, default: nil, values: [nil, "", "1", "1.5", "2", "3", "4"]
  attr :active, :boolean, default: false
  attr :indeterminate, :boolean, default: false
  attr :shine, :boolean, default: false
  attr :loop, :boolean, default: false
  attr :label, :string, default: nil
  attr :class, :any, default: nil
  attr :bar_class, :any, default: nil
  attr :rest, :global
  @doc "Same as `progress/1` (same attributes and slots), under the name the design vitrine uses."
  def progress_bar(assigns), do: progress(assigns)

  @ring_sizes %{
    "xs" => %{root: "size-7", hole: "size-5"},
    "sm" => %{root: "size-10", hole: "size-[30px] text-xs"},
    "md" => %{root: "size-14", hole: "size-11 text-[13px]"},
    "lg" => %{root: "size-[72px]", hole: "size-14 text-sm"}
  }

  attr :value, :any, default: 0, doc: "A number between 0 and `max`."
  attr :max, :any, default: 100

  attr :size, :string,
    default: "md",
    values: ~w(xs sm md lg),
    doc: "Ring diameter: 28 (`xs`, the ring of the `kpi_card`), 40, 56 or 72px."

  attr :segments, :list,
    default: nil,
    doc:
      "`[%{value: n, tone: \"blue\"}]`: one arc per entry, one after the other, in the solid tone (`blue`..`gray`, or `accent`, the default), on a `bg-sunken` track; `value` counts against `max`. Draws the SVG ring of the Panelo board (stroke 4, no label); `size=\"xs\"` without `segments` draws `value` the same way."

  attr :color, :string,
    default: nil,
    values: [nil | @colors],
    doc: "Colour of the arc; `nil` is the accent."

  attr :label, :string,
    default: nil,
    doc: "Text in the centre. Defaults to the percentage; `\"\"` leaves the centre empty."

  attr :class, :any, default: nil
  attr :rest, :global

  @doc """
  Circular progress: a conic arc around a hole with the value in the centre.

      <.progress_ring value={64} />
      <.progress_ring value={3} max={4} label="3/4" color="success" size="lg" />
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def progress_ring(%{segments: segments, size: size} = assigns)
      when is_list(segments) or size == "xs" do
    changed0 = assigns.__changed__

    arcs =
      case assigns.segments do
        nil -> [%{value: assigns.value, tone: assigns.color && "accent"}]
        list -> list
      end

    assigns =
      assigns
      |> assign(:arcs, ring_arcs(arcs, assigns.max))
      |> assign(:root_cls, [@ring_sizes[assigns.size].root, "inline-block flex-none"])
      |> assign(
        :attrs,
        Map.merge(
          %{
            :role => "progressbar",
            :"aria-label" => I18n.t("progress.label", assigns.locale),
            :"aria-valuemin" => "0",
            :"aria-valuemax" => to_string(assigns.max),
            :"aria-valuenow" => to_string(pct_value(assigns.value))
          },
          assigns.rest
        )
      )

    assigns =
      settle(assigns, changed0,
        arcs: [:segments, :value, :max, :color],
        root_cls: [:size],
        attrs: [:locale, :max, :value, :rest]
      )

    ~H"""
    <svg
      data-part="progress-ring"
      data-variant="segments"
      viewBox="0 0 28 28"
      class={[@root_cls, @class]}
      {@attrs}
    >
      <circle
        cx="14"
        cy="14"
        r="11"
        fill="none"
        stroke-width="4"
        class="stroke-sunken"
      />
      <circle
        :for={a <- @arcs}
        :key={a.i}
        data-part="progress-ring-arc"
        cx="14"
        cy="14"
        r="11"
        fill="none"
        stroke="currentColor"
        stroke-width="4"
        stroke-dasharray={a.dash}
        stroke-dashoffset={a.offset}
        transform="rotate(-90 14 14)"
        class={a.class}
      />
    </svg>
    """
  end

  def progress_ring(assigns) do
    changed0 = assigns.__changed__
    pct = percent(assigns.value, assigns.max)
    size = @ring_sizes[assigns.size]

    assigns =
      assigns
      |> assign(:pct, pct)
      |> assign(:text, assigns.label || "#{pct}%")
      |> assign(:root_cls, [
        "grid place-items-center rounded-full",
        "bg-[conic-gradient(var(--ring,var(--lu-accent-500))_calc(var(--p)*1%),var(--lu-bg-sunken)_0)]",
        "midone:bg-[conic-gradient(color-mix(in_oklab,var(--ring,var(--lu-accent-500))_90%,transparent)_calc(var(--p)*1%),var(--lu-bg-tray)_0)]",
        size.root,
        assigns.color &&
          [
            "[--ring:var(--c)]",
            LedgerUI.Color.vars(assigns.color),
            LedgerUI.Midone.vars(assigns.color)
          ]
      ])
      |> assign(:hole_cls, [
        "grid place-items-center rounded-full bg-panel font-semibold tabular-nums",
        "midone:size-[83.33%] midone:text-xs midone:font-medium",
        size.hole
      ])
      |> assign(
        :attrs,
        Map.merge(
          %{
            :role => "progressbar",
            :"aria-label" => I18n.t("progress.label", assigns.locale),
            :"aria-valuemin" => "0",
            :"aria-valuemax" => to_string(assigns.max),
            :"aria-valuenow" => to_string(pct_value(assigns.value))
          },
          assigns.rest
        )
      )

    # `attrs` also reads the process locale when `locale` is nil: like `I18n.texts/3`, it follows
    # the `locale` attr.
    assigns =
      settle(assigns, changed0,
        pct: [:value, :max],
        text: [:label, :pct],
        root_cls: [:size, :color],
        hole_cls: [:size],
        attrs: [:locale, :max, :value, :rest]
      )

    ~H"""
    <div data-part="progress-ring" class={[@root_cls, @class]} style={"--p:#{@pct}"} {@attrs}>
      <span data-part="progress-ring-label" class={@hole_cls}>{@text}</span>
    </div>
    """
  end
end
