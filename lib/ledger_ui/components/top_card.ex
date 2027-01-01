defmodule LedgerUI.Components.TopCard do
  @moduledoc """
  The cards at the top of a board: `top_card/1`, the frame the other three share, and on it `count_card/1`
  (a count with the rows that make it up), `split_card/1` (a value split in bands, each a button) and
  `total_chart/1` (a value and its columns).

      <.count_card id="missing" label="Sales without a rule" count={3}>
        <:row id="missing-1" title="Sale to PE" note="2 orders waiting">
          <.button size="sm" variant="outline" phx-click="open_missing">Create rule</.button>
        </:row>
      </.count_card>

      <.split_card
        id="ageing"
        title="Due dates"
        tag="8 invoices"
        value="R$ 62,350.00"
        status="late"
        status_tone="neg"
        bands={[
          %{key: "current", label: "Not due", value: 45_240.5, text: "R$ 45,240.50", tone: "brand"},
          %{key: "late", label: "Up to 15 days", value: Decimal.new("14050"), text: "R$ 14,050.00", tone: "warn"}
        ]}
        selected="late"
        on_select="select_band"
      />

      <.total_chart
        id="receivable"
        label="Total receivable"
        value="R$ 107,590.50"
        status="+8.4%"
        status_tone="pos"
        columns={[
          %{key: "jan", label: "January", short: "Jan", value: 18_900, text: "R$ 18.9k"},
          %{key: "feb", label: "February", short: "Feb", value: 14_240, text: "R$ 14.2k"}
        ]}
        active="jan"
        on_select="select_column"
      />

  All four take `id` (required), `size`, `heading` (the level of the title, `h2` by default), `loading`, `class`
  and the global attributes; the `<section>` is labelled by its title (`aria-labelledby`).

  `size="lg"` (default) is the frame of the top cards: 22px by 24px of room (18 by 16 below `sm`), a header at
  least 38px tall and a 36/44 value (32/40 below `sm`). `size="md"` is the compact one of the design canvas:
  20px of room (16 below `sm`), a header of 22px with a 13px title and a 28/36 value.

  `loading` fills the card with a skeleton of its shape, marks it `aria-busy` and writes a screen reader text
  (`top_card.loading`); the pulse stops with `prefers-reduced-motion`.

  A number of a band or a column is a number or a `Decimal` (`Decimal` is not a dependency of the package: it is
  read through its `to_float/1`).
  """
  use LedgerUI.Component

  alias LedgerUI.Components.OpsFormat, as: F
  alias LedgerUI.I18n

  @status_tones %{
    "pos" => "bg-tone-green-bg text-tone-green-fg",
    "warn" => "bg-tone-yellow-bg text-tone-yellow-fg",
    "neg" => "bg-tone-red-bg text-tone-red-fg",
    "info" => "bg-info-soft text-info",
    "neutral" => "bg-[color-mix(in_oklab,var(--lu-ink)_5.5%,transparent)] text-ink-2"
  }
  @status_base "inline-flex h-[22px] items-center gap-1 rounded-[5px] px-[7px] text-xs font-medium whitespace-nowrap tabular-nums"

  @frame "flex h-full min-w-0 flex-col rounded-[12px] border border-line-strong bg-panel shadow-xs"
  @frames %{
    "lg" => "px-4 py-[18px] sm:px-6 sm:py-[22px]",
    "md" => "p-4 sm:p-5"
  }
  @headers %{"lg" => "min-h-[38px]", "md" => "min-h-[22px]"}
  @header_base "flex flex-wrap items-center gap-x-2 gap-y-1"
  @titles %{
    {"lg", "muted"} =>
      "m-0 min-w-0 text-[14.5px]/5 font-normal text-muted [overflow-wrap:anywhere]",
    {"md", "muted"} =>
      "m-0 min-w-0 text-[13px]/5 font-medium text-muted [overflow-wrap:anywhere]",
    {"lg", "strong"} => "m-0 min-w-0 text-base/6 font-semibold text-ink [overflow-wrap:anywhere]",
    {"md", "strong"} => "m-0 min-w-0 text-base/6 font-semibold text-ink [overflow-wrap:anywhere]"
  }
  @value_rows %{"lg" => "min-h-11", "md" => "min-h-9"}
  @value_base "mt-1.5 flex flex-wrap items-center gap-x-2.5 gap-y-1"
  @values %{
    "lg" => "text-[32px]/10 sm:text-[36px]/11",
    "md" => "text-[28px]/9"
  }
  @value_text "min-w-0 font-semibold tracking-[-0.03em] text-ink tabular-nums [overflow-wrap:anywhere]"

  @pulse "block max-w-full flex-none animate-pulse rounded-[5px] bg-ink/8 motion-reduce:animate-none"

  # the tones of the bands of a split card: the ones of the ops components, a violet and the brand fill
  @extra_tones %{"violet" => "bg-violet", "brand" => "bg-fill-brand"}

  @sizes ~w(lg md)

  # -- top_card ---------------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :title, :string, required: true, doc: "The title, the accessible name of the section."

  attr :size, :string,
    default: "lg",
    values: @sizes,
    doc: "`lg`: the frame of the top cards. `md`: the compact one of the canvas."

  attr :title_tone, :string,
    default: "muted",
    values: ~w(muted strong),
    doc: "`muted`: a discreet title. `strong`: 16px / 600 in `text-ink`."

  attr :tag, :string, default: nil, doc: "A small tinted badge beside the title."

  attr :value, :any,
    default: nil,
    doc:
      "The big value, already formatted (text or number). Too long, it breaks instead of overflowing."

  attr :status, :string, default: nil, doc: "The status badge beside the value."

  attr :status_tone, :string,
    default: "neutral",
    values: ~w(pos warn neg info neutral),
    doc: "An unknown tone is read as `neutral`."

  attr :legend, :string, default: nil, doc: "A quiet line under the value."

  attr :heading, :string,
    default: "h2",
    values: ~w(h1 h2 h3 h4),
    doc: "The element of the title."

  attr :loading, :boolean,
    default: false,
    doc: "A skeleton in place of the title and the value (the body is yours to replace)."

  attr :loading_label, :string,
    default: nil,
    doc: "The screen reader text while `loading`. Default: translated (`top_card.loading`)."

  attr :class, :any, default: nil

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :rest, :global

  slot :actions,
    doc: "At the right of the header (a period selector...); wraps below the title on a phone."

  slot :inner_block, doc: "The body under the value."

  @doc "The frame of the top cards. See the moduledoc."
  def top_card(assigns) do
    assigns = I18n.texts(assigns, loading_label: "top_card.loading")

    ~H"""
    <section
      id={@id}
      data-part="top-card"
      aria-labelledby={@id <> "-title"}
      aria-busy={@loading && "true"}
      class={[frame(@size), @class]}
      {@rest}
    >
      <div data-part="top-card-header" class={header(@size)}>
        <.dynamic_tag
          tag_name={@heading}
          id={@id <> "-title"}
          class={if(@loading, do: "sr-only", else: title_class(@size, @title_tone))}
        >
          {@title}
        </.dynamic_tag>
        <.sk :if={@loading} w="96px" h="14px" />
        <.sk :if={@loading && @tag} w="58px" h="22px" />
        <span :if={@loading} class="sr-only">{@loading_label}</span>
        <span
          :if={@tag && !@loading}
          data-part="top-card-tag"
          class={[status_class("neutral")]}
        >{@tag}</span>
        <div
          :if={@actions != [] and !@loading}
          data-part="top-card-actions"
          class="ml-auto flex min-w-0 flex-wrap items-center justify-end gap-2"
        >
          {render_slot(@actions)}
        </div>
      </div>
      <div :if={@value != nil} data-part="top-card-value-row" class={value_row(@size)}>
        <.sk :if={@loading} w="188px" h={if(@size == "md", do: "28px", else: "36px")} />
        <span
          :if={!@loading}
          data-part="top-card-value"
          aria-live="polite"
          class={[value_class(@size)]}
        >{@value}</span>
        <span
          :if={@status && !@loading}
          data-part="top-card-status"
          data-tone={@status_tone}
          class={status_class(@status_tone)}
        >{@status}</span>
      </div>
      <p
        :if={@legend && !@loading}
        data-part="top-card-legend"
        class="m-0 mt-0.5 min-h-5 text-[13px]/5 text-muted"
      >
        {@legend}
      </p>
      {render_slot(@inner_block)}
    </section>
    """
  end

  defp frame(size), do: [@frame, Map.get(@frames, size, @frames["lg"])]
  defp header(size), do: [@header_base, Map.get(@headers, size, @headers["lg"])]
  defp title_class(size, tone), do: Map.get(@titles, {size, tone}, @titles[{"lg", "muted"}])
  defp value_row(size), do: [@value_base, Map.get(@value_rows, size, @value_rows["lg"])]
  defp value_class(size), do: [Map.get(@values, size, @values["lg"]), @value_text]
  defp pulse, do: @pulse

  defp status_class(tone),
    do: [@status_base, Map.get(@status_tones, to_string(tone), @status_tones["neutral"])]

  attr :w, :string, required: true
  attr :h, :string, required: true
  attr :class, :any, default: nil

  # a block of the skeleton
  defp sk(assigns) do
    ~H"""
    <i aria-hidden="true" class={[pulse(), @class]} style={"width:#{@w};height:#{@h}"}></i>
    """
  end

  # -- count_card -------------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The title of the card."
  attr :count, :any, required: true, doc: "The big number (an integer or a text)."
  attr :size, :string, default: "lg", values: @sizes
  attr :heading, :string, default: "h2", values: ~w(h1 h2 h3 h4)
  attr :loading, :boolean, default: false

  attr :empty, :string,
    default: nil,
    doc:
      "The text when the count is zero and there are no rows (with a check mark). Default: translated (`count_card.empty`)."

  attr :class, :any, default: nil

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :rest, :global

  slot :row,
    doc:
      "A line of the list: the button goes in the slot, at the right of the title and the note." do
    attr :title, :string, required: true
    attr :note, :string
    attr :id, :string
  end

  @doc "A count with the rows that make it up. See the moduledoc."
  def count_card(assigns) do
    assigns = I18n.texts(assigns, empty: "count_card.empty")

    ~H"""
    <.top_card
      id={@id}
      title={@label}
      value={@count}
      size={@size}
      heading={@heading}
      loading={@loading}
      locale={@locale}
      class={@class}
      {@rest}
    >
      <div
        :if={@loading}
        data-part="count-card-skeleton"
        class="mt-4 flex flex-col border-t border-line-strong pt-1.5"
      >
        <div
          :for={n <- 1..3}
          class={["flex items-center justify-between gap-3 py-2", n == 3 && "pb-0"]}
        >
          <div class="flex min-w-0 flex-1 flex-col gap-1.5">
            <.sk w="72%" h="14px" />
            <.sk w="44%" h="12px" />
          </div>
          <.sk w="84px" h="32px" class="rounded-[10px]" />
        </div>
      </div>
      <ul
        :if={!@loading and @row != []}
        data-part="count-card-rows"
        class="m-0 mt-4 flex list-none flex-col border-t border-line-strong p-0 pt-1.5"
      >
        <li
          :for={r <- @row}
          id={r[:id]}
          class="flex min-h-14 flex-wrap items-center justify-between gap-x-3 gap-y-2 py-2 last:min-h-12 last:pb-0"
        >
          <div class="flex min-w-0 flex-[1_1_8rem] flex-col gap-px">
            <p class="m-0 text-sm font-medium [overflow-wrap:anywhere]">{r.title}</p>
            <p :if={r[:note]} class="m-0 text-[13px] text-muted">{r.note}</p>
          </div>
          <div class="shrink-0">{render_slot(r)}</div>
        </li>
      </ul>
      <p
        :if={!@loading and @row == [] and zero?(@count)}
        data-part="count-card-empty"
        class="m-0 mt-4 flex min-h-14 flex-1 items-center gap-2 border-t border-line-strong pt-1.5 text-sm text-muted"
      >
        <.icon name="check" class="text-pos" />{@empty}
      </p>
    </.top_card>
    """
  end

  defp zero?(0), do: true
  defp zero?(text) when is_binary(text), do: String.trim(text) in ["0", ""]
  defp zero?(_), do: false

  # -- split_card -------------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :title, :string, required: true
  attr :size, :string, default: "lg", values: @sizes
  attr :title_tone, :string, default: "muted", values: ~w(muted strong)
  attr :heading, :string, default: "h2", values: ~w(h1 h2 h3 h4)
  attr :tag, :string, default: nil, doc: "A small badge beside the title."
  attr :legend, :string, default: nil, doc: "A quiet line under the value."
  attr :value, :any, required: true, doc: "The big value, already formatted."
  attr :status, :string, default: nil
  attr :status_tone, :string, default: "neutral", values: ~w(pos warn neg info neutral)

  attr :bands, :list,
    required: true,
    doc:
      "`[%{key:, label:, value:, text:, tone:, share:}]`: `value` is a number or a `Decimal` (what decides the width of the band), " <>
        "`text` the value as written, `tone` one of `pos warn neg info neutral ink c1`..`c5 violet brand` " <>
        "(another is `neutral`) and `share` an optional percentage (a number) or text that replaces the computed one."

  attr :selected, :string,
    default: nil,
    doc: "The `key` of the selected band; the others of the bar fade."

  attr :on_select, :any,
    default: nil,
    doc:
      "An event name or a `%JS{}` run when a band (its row or its segment) is clicked, with `phx-value-key`. " <>
        "Without it the rows are plain `<div>`s."

  attr :target, :any, default: nil, doc: "`phx-target` of `on_select`."
  attr :loading, :boolean, default: false
  attr :class, :any, default: nil

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :rest, :global

  @doc "A value split in bands. See the moduledoc."
  def split_card(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :view, split_view(assigns.bands, assigns.selected, assigns.locale))
    assigns = settle(assigns, changed0, view: [:bands, :selected, :locale])

    ~H"""
    <.top_card
      id={@id}
      title={@title}
      title_tone={@title_tone}
      tag={@tag}
      legend={@legend}
      value={@value}
      status={@status}
      status_tone={@status_tone}
      size={@size}
      heading={@heading}
      loading={@loading}
      locale={@locale}
      class={@class}
      {@rest}
    >
      <div :if={@loading} data-part="split-card-skeleton" class="flex flex-1 flex-col">
        <.sk w="100%" h="12px" class="mt-4 rounded-[4px]" />
        <div class="-mx-2 mt-2.5 -mb-2 flex flex-1 flex-col justify-between">
          <div :for={_ <- 1..4} class="flex min-h-11 items-center gap-2.5 px-2 sm:min-h-10">
            <i aria-hidden="true" class="size-2.5 flex-none rounded-[3px] bg-line-strong"></i>
            <span class="min-w-0 flex-1"><.sk w="96px" h="13px" /></span>
            <.sk w="84px" h="13px" />
            <span class="flex w-12 justify-end"><.sk w="36px" h="13px" /></span>
          </div>
        </div>
      </div>
      <div
        :if={!@loading}
        data-part="split-card-bar"
        aria-hidden="true"
        class="mt-4 flex h-3 gap-0.5 overflow-hidden rounded-[4px]"
      >
        <i
          :for={s <- @view.segs}
          :key={s.i}
          data-part="bar-fill"
          data-tone={s.tone}
          class={[
            "block min-w-1 rounded-[2px] transition-[flex-grow,opacity] duration-500 motion-reduce:transition-none",
            s.bg,
            s.dim && "opacity-[.28]",
            @on_select && !@view.zero? && "cursor-pointer"
          ]}
          style={s.style}
          phx-click={@on_select && !@view.zero? && @on_select}
          phx-target={@on_select && !@view.zero? && @target}
          phx-value-key={@on_select && !@view.zero? && s.key}
        ></i>
      </div>
      <div
        :if={!@loading}
        data-part="split-card-bands"
        class="-mx-2 mt-2.5 -mb-2 flex flex-1 flex-col justify-between"
      >
        <.band
          :for={b <- @view.bands}
          b={b}
          id={"#{@id}-band-#{b.i}"}
          on_select={@on_select}
          target={@target}
          clickable={@on_select != nil and !@view.zero?}
        />
      </div>
    </.top_card>
    """
  end

  # The name asks for 6rem: where it does not have them (a card under some 320px) the value and the share go to a
  # second line, instead of the name vanishing and the share leaving the card.
  @band "flex min-h-11 w-full flex-wrap items-center gap-x-2.5 rounded-[10px] px-2 py-1.5 text-left text-sm sm:min-h-10"

  @band_button @band <>
                 " group cursor-pointer border-0 bg-transparent font-[inherit] text-inherit transition-colors duration-100 " <>
                 "hover:bg-hover aria-pressed:bg-selected aria-pressed:font-medium " <>
                 "focus-visible:shadow-focus-control focus-visible:outline-none"

  defp band_class, do: @band
  defp band_button, do: @band_button

  attr :b, :map, required: true
  attr :id, :string, required: true
  attr :on_select, :any, default: nil
  attr :target, :any, default: nil
  attr :clickable, :boolean, required: true

  defp band(%{clickable: true} = assigns) do
    ~H"""
    <button
      type="button"
      id={@id}
      data-part="split-card-band"
      class={band_button()}
      aria-pressed={to_string(@b.selected?)}
      phx-click={@on_select}
      phx-target={@target}
      phx-value-key={@b.key}
    >
      <.band_content b={@b} />
    </button>
    """
  end

  defp band(assigns) do
    ~H"""
    <div id={@id} data-part="split-card-band" class={["group", band_class()]}>
      <.band_content b={@b} />
    </div>
    """
  end

  attr :b, :map, required: true

  defp band_content(assigns) do
    ~H"""
    <i
      aria-hidden="true"
      data-tone={@b.tone}
      class={["size-2.5 flex-none rounded-[3px]", @b.bg]}
    ></i>
    <span class="min-w-0 flex-[1_1_6rem] truncate" title={@b.label}>{@b.label}</span>
    <span data-part="split-card-figures" class="ml-auto flex shrink-0 items-center gap-2.5">
      <span class="whitespace-nowrap tabular-nums">{@b.text}</span>
      <span class="flex w-12 justify-end text-[13px] whitespace-nowrap text-muted tabular-nums group-aria-pressed:text-ink-2">
        {@b.percent}
      </span>
    </span>
    """
  end

  # The bar and the rows of a split card. A part <= 0 has no segment; the shares are of the sum of the parts
  # above zero. A sum of zero: one neutral segment, neutral marks and rows that are not clickable.
  defp split_view(bands, selected, locale) do
    nums = Enum.map(bands, &to_number(&1[:value]))
    sum = nums |> Enum.filter(&(&1 > 0)) |> Enum.sum()
    zero? = sum <= 0
    keys = Enum.map(bands, &to_string(&1[:key]))
    any_selected? = selected != nil and to_string(selected) in keys and not zero?

    rows =
      bands
      |> Enum.zip(nums)
      |> Enum.with_index()
      |> Enum.map(fn {{band, n}, i} ->
        tone = band_tone(band[:tone])
        key = to_string(band[:key])
        selected? = not zero? and selected != nil and key == to_string(selected)

        %{
          i: i,
          key: key,
          label: to_string(band[:label]),
          text: to_string(band[:text]),
          tone: if(zero?, do: "neutral", else: tone),
          bg: if(zero?, do: F.bg("neutral"), else: tone_bg(tone)),
          selected?: selected?,
          dim: any_selected? and not selected?,
          flex: n,
          percent: percent(band[:share], n, sum, locale)
        }
      end)

    segs =
      if zero? do
        [
          %{
            i: 0,
            key: nil,
            tone: "neutral",
            bg: F.bg("neutral"),
            dim: false,
            style: "flex:1 1 0"
          }
        ]
      else
        for r <- rows, r.flex > 0 do
          %{
            i: r.i,
            key: r.key,
            tone: r.tone,
            bg: r.bg,
            dim: r.dim,
            style: "flex:#{F.num(r.flex / sum * 100)} 1 0"
          }
        end
      end

    %{zero?: zero?, bands: rows, segs: segs}
  end

  defp band_tone(tone) do
    name = tone |> to_string() |> String.downcase()
    if Map.has_key?(@extra_tones, name), do: name, else: F.tone(name)
  end

  defp tone_bg(tone), do: Map.get(@extra_tones, tone) || F.bg(tone)

  defp percent(share, _n, _sum, _locale) when is_binary(share), do: share

  defp percent(share, _n, _sum, locale) when is_number(share) or is_map(share),
    do: pct_text(to_number(share), locale)

  defp percent(_share, n, sum, locale) do
    cond do
      sum <= 0 or n <= 0 -> pct_text(0.0, locale)
      Float.round(n / sum * 100, 1) == 0.0 -> "<" <> pct_text(0.1, locale)
      true -> pct_text(n / sum * 100, locale)
    end
  end

  defp pct_text(p, locale), do: F.number(p, locale, 1, pad: true) <> "%"

  # A number or a `Decimal` (not a dependency of the package) as a float; anything else is 0.
  defp to_number(n) when is_number(n), do: n * 1.0
  defp to_number(%{__struct__: mod} = d) when mod == Decimal, do: apply(mod, :to_float, [d])
  defp to_number(_), do: 0.0

  # -- total_chart ------------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The title of the card (and the name of the chart)."
  attr :size, :string, default: "lg", values: @sizes
  attr :title_tone, :string, default: "muted", values: ~w(muted strong)
  attr :heading, :string, default: "h2", values: ~w(h1 h2 h3 h4)
  attr :value, :any, required: true, doc: "The big value, already formatted."
  attr :status, :string, default: nil
  attr :status_tone, :string, default: "neutral", values: ~w(pos warn neg info neutral)
  attr :legend, :string, default: nil

  attr :columns, :list,
    default: [],
    doc:
      "`[%{key:, label:, short:, value:, text:}]`: `value` is a number or a `Decimal` (the height), `text` the value as written " <>
        "(above the column and in its `aria-label`), `short` the label shown below `sm`. Empty: the `empty` text."

  attr :active, :string,
    default: nil,
    doc:
      "The `key` of the active column (`aria-pressed`, the accent colour and its value shown). Without one the highest column " <>
        "is the one in accent, but none is pressed."

  attr :on_select, :any,
    default: nil,
    doc:
      "An event name or a `%JS{}` run when a column is clicked, with `phx-value-key`. Without it the columns are not buttons."

  attr :target, :any, default: nil, doc: "`phx-target` of `on_select`."
  attr :height, :string, default: "176px", doc: "The least height of the chart (CSS)."

  attr :empty, :string,
    default: nil,
    doc: "The text when there are no `columns`. Default: translated (`total_chart.empty`)."

  attr :loading, :boolean, default: false
  attr :class, :any, default: nil

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :rest, :global
  slot :actions, doc: "At the right of the title (a period selector)."

  @plot "relative mt-2.5 flex flex-1 gap-2 after:pointer-events-none after:absolute after:inset-x-0 after:bottom-[23px] after:h-px after:bg-line-strong after:content-['']"
  @col "group flex min-w-0 flex-1 flex-col items-center gap-2 rounded-lg border-0 bg-transparent p-0 font-[inherit] text-inherit"
  @col_button "cursor-pointer focus-visible:shadow-focus-control focus-visible:outline-none"
  @bar_on "bg-accent-500"
  @bar_off "bg-[color-mix(in_oklab,var(--lu-chart-ghost)_62%,var(--lu-bg-panel))]"

  @doc "A value and its columns. See the moduledoc."
  def total_chart(assigns) do
    assigns = I18n.texts(assigns, empty: "total_chart.empty")
    changed0 = assigns.__changed__
    assigns = assign(assigns, :cols, chart_cols(assigns.columns, assigns.active, assigns.locale))
    assigns = settle(assigns, changed0, cols: [:columns, :active, :locale])

    ~H"""
    <.top_card
      id={@id}
      title={@label}
      title_tone={@title_tone}
      value={@value}
      status={@status}
      status_tone={@status_tone}
      legend={@legend}
      size={@size}
      heading={@heading}
      loading={@loading}
      locale={@locale}
      class={@class}
      {@rest}
    >
      <:actions :if={@actions != []}>{render_slot(@actions)}</:actions>
      <div
        :if={@loading}
        data-part="total-chart-skeleton"
        class={[plot(), "min-h-(--h)"]}
        style={"--h:#{@height}"}
      >
        <span
          :for={h <- [70, 54, 88, 78, 62, 48]}
          class="flex min-w-0 flex-1 flex-col items-center gap-2"
        >
          <span class="relative w-full flex-1">
            <.sk
              w="100%"
              h={"calc((100% - 24px)*0.#{h})"}
              class="absolute inset-x-0 bottom-0 mx-auto max-w-10 rounded-b-none"
            />
          </span>
          <.sk w="22px" h="12px" />
        </span>
      </div>
      <div
        :if={!@loading and @cols == []}
        data-part="total-chart-empty"
        class="mt-2.5 flex min-h-(--h) flex-1 pb-6"
        style={"--h:#{@height}"}
      >
        <p class="m-0 grid flex-1 place-items-center border-b border-line-strong text-center text-sm text-muted">
          {@empty}
        </p>
      </div>
      <div
        :if={!@loading and @cols != []}
        data-part="total-chart"
        role="group"
        aria-label={@label}
        class={[plot(), "min-h-(--h)"]}
        style={"--h:#{@height}"}
      >
        <.column
          :for={c <- @cols}
          :key={c.i}
          c={c}
          id={"#{@id}-col-#{c.i}"}
          on_select={@on_select}
          target={@target}
        />
      </div>
    </.top_card>
    """
  end

  defp plot, do: @plot
  defp col_class, do: @col
  defp col_button_class, do: @col_button
  defp bar_on, do: @bar_on
  defp bar_off, do: @bar_off

  # the value is centred over its column; one wider than the first or the last column grows inwards, not out of the card
  defp value_side(:first), do: "left-0 min-w-full"
  defp value_side(:last), do: "right-0 min-w-full"
  defp value_side(_), do: "left-1/2 -translate-x-1/2"

  attr :c, :map, required: true
  attr :id, :string, required: true
  attr :on_select, :any, default: nil
  attr :target, :any, default: nil

  defp column(%{on_select: nil} = assigns) do
    ~H"""
    <div id={@id} role="img" aria-label={@c.aria} class={col_class()}>
      <.column_content c={@c} />
    </div>
    """
  end

  defp column(assigns) do
    ~H"""
    <button
      type="button"
      id={@id}
      class={[col_class(), col_button_class()]}
      aria-pressed={to_string(@c.pressed?)}
      aria-label={@c.aria}
      phx-click={@on_select}
      phx-target={@target}
      phx-value-key={@c.key}
    >
      <.column_content c={@c} />
    </button>
    """
  end

  attr :c, :map, required: true

  defp column_content(assigns) do
    ~H"""
    <span class="relative w-full flex-1">
      <span
        data-part="total-chart-value"
        aria-hidden="true"
        style={"bottom:#{@c.height}"}
        class={[
          "pointer-events-none absolute pb-[5px] text-center text-xs/4 whitespace-nowrap text-ink-2 tabular-nums transition-opacity duration-100 group-hover:opacity-100 group-focus-visible:opacity-100",
          value_side(@c.edge),
          if(@c.focus?, do: "opacity-100", else: "opacity-0")
        ]}
      >{@c.text}</span>
      <i
        data-part="total-chart-bar"
        style={"height:#{@c.height}"}
        class={[
          "absolute inset-x-0 bottom-0 mx-auto w-full max-w-10 rounded-t-[5px] transition-[height,background-color,filter] duration-500 group-hover:brightness-95 motion-reduce:transition-none",
          if(@c.focus?, do: bar_on(), else: bar_off())
        ]}
      ></i>
    </span>
    <span class="min-h-4 max-w-full truncate text-xs/4 text-muted group-aria-pressed:font-semibold group-aria-pressed:text-ink">
      <%= if @c.short do %>
        <span aria-hidden="true" class="sm:hidden">{@c.short}</span><span class="max-sm:sr-only">{@c.label}</span>
      <% else %>
        {@c.label}
      <% end %>
    </span>
    """
  end

  # The columns: their height is a part of the highest (24px are left over the bar for its value), `focus?` marks the
  # active one, or the highest when none is active; only the active one is pressed.
  defp chart_cols(columns, active, locale) do
    nums = Enum.map(columns, &to_number(&1[:value]))
    max = nums |> Enum.max(fn -> 0.0 end) |> max(0.0)
    top = Enum.find_index(nums, &(&1 == max))
    act = active != nil && Enum.find_index(columns, &(column_key(&1) == to_string(active)))
    focus = if is_integer(act), do: act, else: top

    columns
    |> Enum.zip(nums)
    |> Enum.with_index()
    |> Enum.map(fn {{col, n}, i} ->
      text = col[:text] || F.number(n, locale, 2)
      label = to_string(col[:label])

      %{
        i: i,
        edge: edge(i, length(columns)),
        key: column_key(col),
        label: label,
        short: col[:short] && to_string(col[:short]),
        text: to_string(text),
        aria: "#{label}: #{text}",
        height: col_height(n, max),
        focus?: i == focus and max > 0,
        pressed?: i == act
      }
    end)
  end

  defp column_key(col), do: to_string(col[:key] || col[:label])

  defp edge(0, n) when n > 1, do: :first
  defp edge(i, n) when n > 1 and i == n - 1, do: :last
  defp edge(_, _), do: nil

  defp col_height(n, max) when n > 0 and max > 0,
    do: "calc((100% - 24px)*#{:erlang.float_to_binary(n / max, decimals: 4)})"

  defp col_height(_n, _max), do: "0px"
end
