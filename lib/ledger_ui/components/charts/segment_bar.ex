defmodule LedgerUI.Components.SegmentBar do
  @moduledoc """
  A thin bar split into segments, each as wide as its share of the total and tinted by its tone:
  how many items of a KPI are out of stock, on order... Rounded segments with a small gap.

      <.segment_bar segments={[
        %{value: 3, tone: "neg", label: "sem estoque"},
        %{value: 3, tone: "warn", label: "em encomenda"}
      ]} />

  A segment is `%{value: number, tone: tone, label: text, title: text}`. `tone` is `pos`, `warn`,
  `neg`, `info`, `neutral`, `c1`..`c5` or `brand`, the brand gradient (the long names `success`, `warning`, `error` work too);
  a segment of value 0 is left out. The bar is `role="img"` with an `aria-label` made from the
  segments (`3 sem estoque, 3 em encomenda`; without a `label` the tone word, translated); `label`
  replaces it.

  `pattern="hatched"`, `marker` and `track="framed"` are the finish of `progress/1`: still stripes
  over the segments, a light mark at the end of the first one (or of the ones with `marker: true`) and
  a bordered track with 3px of room.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.BarLook
  alias LedgerUI.Components.OpsFormat, as: F

  @bar "flex h-1.5 w-full gap-[3px]"
  @seg "h-1.5 min-w-1 rounded-[4px]"
  @bar_framed "flex h-[18px] w-full gap-[3px] overflow-hidden"
  @seg_framed "h-3 min-w-3 rounded-full"

  attr :id, :string, default: nil

  attr :segments, :list,
    required: true,
    doc: "`[%{value: number, tone: tone, label: text, title: text, marker: boolean}]`."

  attr :label, :string, default: nil, doc: "The `aria-label`; default: made from the segments."

  attr :pattern, :string,
    default: nil,
    values: [nil, "hatched"],
    doc: "`hatched`: still diagonal stripes over every segment."

  attr :marker, :boolean,
    default: false,
    doc: "A light mark at the end of the first segment (a segment takes `marker:` too)."

  attr :track, :string,
    default: "plain",
    values: ~w(plain framed),
    doc:
      "`framed`: an 18px `bg-panel` track with a border and 3px of room around the segments, which become 12px pills."

  attr :class, :any, default: nil

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :rest, :global

  def segment_bar(assigns) do
    changed0 = assigns.__changed__
    segs = segments(assigns)
    framed? = assigns.track == "framed"

    assigns =
      assigns
      |> assign(
        :bar_class,
        cx([if(framed?, do: [@bar_framed, BarLook.framed()], else: @bar), assigns.class])
      )
      |> assign(:seg_class, if(framed?, do: @seg_framed, else: @seg))
      |> assign(:segs, segs)
      |> assign(:aria, assigns.label || Enum.map_join(segs, ", ", & &1.text))

    assigns =
      settle(assigns, changed0,
        bar_class: [:class, :track],
        seg_class: [:track],
        segs: [:segments, :locale, :pattern, :marker],
        aria: [:segments, :locale, :label]
      )

    ~H"""
    <div id={@id} data-part="segment-bar" role="img" aria-label={@aria} class={@bar_class} {@rest}>
      <i
        :for={s <- @segs}
        :key={s.i}
        data-part="bar-fill"
        data-tone={s.tone}
        class={[@seg_class, s.bg]}
        style={s.style}
        title={s.title}
      ></i>
    </div>
    """
  end

  defp segments(%{segments: segments, locale: locale} = a) do
    segments
    |> Enum.with_index()
    |> Enum.filter(fn {s, _} -> (s[:value] || 0) > 0 end)
    |> Enum.with_index()
    |> Enum.map(fn {{s, i}, n} ->
      brand? = to_string(s[:tone]) == "brand"
      tone = if brand?, do: "brand", else: F.tone(s[:tone])
      word = s[:label] || F.tone_word(tone, locale)
      text = "#{F.value(s.value, locale)} #{word}"

      %{
        i: i,
        tone: tone,
        bg: [
          if(brand?, do: "bg-fill-brand", else: F.bg(tone)),
          a.pattern == "hatched" && BarLook.hatch(if(tone == "neutral", do: :quiet, else: :fill)),
          Map.get(s, :marker, a.marker and n == 0) && BarLook.marker()
        ],
        style: "flex:#{F.num(s.value * 1.0)}",
        title: s[:title] || text,
        text: text
      }
    end)
  end
end
