defmodule LedgerUI.Components.CalendarHeat do
  @moduledoc """
  Calendar heat map: one month as a grid of 7 columns, one cell per day with the day number (top
  right, semibold) and the count (bottom, muted), optionally with a 16px avatar. The weeks that
  hold the month's first and last day are completed with the days of the neighbour months (40%
  opacity, dashed border).

      <.calendar_heat
        month={~D[2026-11-01]}
        today={~D[2026-11-13]}
        data={[
          %{date: ~D[2026-11-13], count: 8, avatar: %{name: "Ana Reis"}},
          %{date: ~D[2026-11-17], count: 12},
          %{date: ~D[2026-11-18], count: 3}
        ]}
        on_select="pick_day"
        legend
      />

  `data` has one entry per day with activity (`%{date: Date, count: integer}` and, optionally,
  `avatar: %{name: .., src: ..}`); a day without an entry has no count and no tone.

  ## Tones

  The days with `count > 0` are split in `levels` (1 to 5, default 3) groups by quantile of the
  counts, and each group gets a tone of `accent` over `panel` (7 / 15 / 26% with 3 levels). Today
  is the inverse cell (`bg-inverse`) and the peak is a solid `accent` cell. `peak` is a `Date`,
  `:auto` (the in-month day with the highest count, the first one on a tie; default) or `nil` (no peak).

  ## Accessibility and keyboard

  The root is a `role="grid"` with a header row and one `role="row"` per week; every cell is a
  `gridcell` with an `aria-label` such as "17 de novembro: 12 pedidos" (`unit_label` replaces the
  noun, default "order(s)"). With `on_select` the cells are buttons (roving `tabindex`; the arrow keys,
  Home and End move between days, Enter or a click send `%{"date" => "2026-11-17"}`); the keyboard
  is the `LedgerUI.Calendar` hook, the same one of `<.calendar>`.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Avatar

  # one literal class per tone so the scanner finds them
  @tone %{
    7 => "bg-[color-mix(in_oklab,var(--lu-accent-500)_7%,var(--lu-bg-panel))]",
    12 => "bg-[color-mix(in_oklab,var(--lu-accent-500)_12%,var(--lu-bg-panel))]",
    13 => "bg-[color-mix(in_oklab,var(--lu-accent-500)_13%,var(--lu-bg-panel))]",
    15 => "bg-[color-mix(in_oklab,var(--lu-accent-500)_15%,var(--lu-bg-panel))]",
    17 => "bg-[color-mix(in_oklab,var(--lu-accent-500)_17%,var(--lu-bg-panel))]",
    20 => "bg-[color-mix(in_oklab,var(--lu-accent-500)_20%,var(--lu-bg-panel))]",
    22 => "bg-[color-mix(in_oklab,var(--lu-accent-500)_22%,var(--lu-bg-panel))]",
    26 => "bg-[color-mix(in_oklab,var(--lu-accent-500)_26%,var(--lu-bg-panel))]"
  }

  @scale %{
    1 => [26],
    2 => [7, 26],
    3 => [7, 15, 26],
    4 => [7, 13, 20, 26],
    5 => [7, 12, 17, 22, 26]
  }

  @cell "flex h-[50px] min-w-0 flex-col justify-between rounded-[10px] border border-line px-1.5 py-[5px] text-xs text-ink"
  @button "cursor-pointer text-left focus-visible:shadow-focus-control focus-visible:outline-none"

  attr :month, :any, required: true, doc: "A `Date` inside the month to draw."

  attr :data, :list,
    default: [],
    doc: "`[%{date: Date, count: integer, avatar: %{name:, src:}}]`."

  attr :today, :any, default: nil, doc: "A `Date`; default `Date.utc_today/0`."

  attr :peak, :any,
    default: :auto,
    doc: "A `Date`, `:auto` (the day with the highest count) or `nil` (none)."

  attr :week_start, :string, default: "mon", values: ~w(mon sun)

  attr :on_select, :any,
    default: nil,
    doc:
      "Event (or `JS`) of a day: sends `%{\"date\" => iso}`. Without it the cells are not buttons."

  attr :levels, :integer, default: 3, doc: "Number of tones, 1 to 5."
  attr :legend, :boolean, default: false, doc: ~s(Draws the "less ... more" scale below.)

  attr :unit_label, :string,
    default: nil,
    doc: "The noun of the aria-label of a day (default: translated \"order\" / \"orders\")."

  attr :id, :string, default: nil, doc: "Default: `calendar-heat-<yyyy-mm>`."
  attr :class, :any, default: nil
  attr :rest, :global

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def calendar_heat(assigns) do
    changed0 = assigns.__changed__
    loc = assigns.locale
    month = to_date(assigns.month)
    today = (assigns.today && to_date(assigns.today)) || Date.utc_today()
    levels = assigns.levels |> max(1) |> min(5)

    model = build(assigns, month, today, levels, loc)

    assigns =
      assigns
      |> assign(:model, model)
      |> assign(:grid_id, assigns.id || "calendar-heat-#{Calendar.strftime(month, "%Y-%m")}")
      |> assign(:hook, if(assigns.on_select, do: "LedgerUI.Calendar"))
      |> assign(:cell_attrs, if(assigns.on_select, do: %{type: "button"}, else: %{}))
      |> assign(:tones, tones(levels))
      |> assign(:less, I18n.t("calendar_heat.less", loc))
      |> assign(:more, I18n.t("calendar_heat.more", loc))

    assigns =
      settle(assigns, changed0,
        model: [:month, :data, :today, :peak, :week_start, :levels, :unit_label, :locale],
        grid_id: [:id, :month],
        hook: [:on_select],
        cell_attrs: [:on_select],
        tones: [:levels],
        less: [:locale],
        more: [:locale]
      )

    ~H"""
    <div data-part="calendar-heat" class={["flex flex-col gap-2", @class]}>
      <div
        id={@grid_id}
        role="grid"
        aria-label={@model.label}
        phx-hook={@hook}
        class="flex flex-col gap-[5px]"
        {@rest}
      >
        <div role="row" class="grid grid-cols-7 gap-[5px]">
          <div
            :for={w <- @model.weekdays}
            role="columnheader"
            class="text-center text-xs text-muted"
          >
            {w}
          </div>
        </div>
        <div :for={week <- @model.weeks} role="row" class="grid grid-cols-7 gap-[5px]">
          <.dynamic_tag
            :for={c <- week}
            tag_name={if @on_select, do: "button", else: "div"}
            {@cell_attrs}
            role="gridcell"
            data-part="calendar-heat-day"
            data-date={c.iso}
            data-level={c.level}
            data-today={c.today && "true"}
            data-peak={c.peak && "true"}
            data-outside={c.outside && "true"}
            aria-label={c.label}
            aria-current={c.today && "date"}
            tabindex={@on_select && c.tab}
            phx-click={@on_select}
            phx-value-date={@on_select && c.iso}
            class={c.class}
          >
            <b class="self-end font-semibold">{c.day}</b>
            <span class={["flex items-center gap-[3px]", c.sub]}>
              <Avatar.avatar :if={c.avatar} size={16} {c.avatar} />{c.count}
            </span>
          </.dynamic_tag>
        </div>
      </div>
      <div
        :if={@legend}
        data-part="calendar-heat-legend"
        class="flex items-center justify-end gap-1 text-xs text-muted"
        aria-hidden="true"
      >
        {@less}
        <i class="inline-block size-3 rounded-[4px] border border-line bg-panel"></i>
        <i :for={t <- @tones} class={["inline-block size-3 rounded-[4px] border border-line", t]}></i>
        {@more}
      </div>
    </div>
    """
  end

  defp tones(levels), do: Enum.map(Map.fetch!(@scale, levels), &Map.fetch!(@tone, &1))

  defp to_date(%Date{} = d), do: d
  defp to_date(iso) when is_binary(iso), do: Date.from_iso8601!(iso)

  defp build(assigns, month, today, levels, loc) do
    first = Date.beginning_of_month(month)
    last = Date.end_of_month(month)
    sun? = assigns.week_start == "sun"
    offset = if sun?, do: rem(Date.day_of_week(first), 7), else: Date.day_of_week(first) - 1
    start = Date.add(first, -offset)
    total = ceil((offset + last.day) / 7) * 7

    entries =
      Map.new(assigns.data, fn e -> {to_date(e.date), e} end)

    counts =
      for {d, e} <- entries, in_month?(d, first, last), (e[:count] || 0) > 0, do: {d, e.count}

    all_counts = for {_d, e} <- entries, (e[:count] || 0) > 0, do: e.count
    thresholds = thresholds(all_counts, levels)
    peak = peak_date(assigns.peak, counts)
    tones = @scale |> Map.fetch!(levels) |> Enum.map(&Map.fetch!(@tone, &1))

    months = I18n.list("calendar_heat.months", loc)
    unit = assigns.unit_label

    cells =
      for i <- 0..(total - 1) do
        date = Date.add(start, i)
        entry = entries[date]
        count = entry && entry[:count]
        level = level(count, thresholds)
        outside = not in_month?(date, first, last)
        is_today = date == today
        is_peak = not outside and date == peak and not is_today

        %{
          iso: Date.to_iso8601(date),
          day: date.day,
          count: count,
          level: level,
          today: is_today,
          peak: is_peak,
          outside: outside,
          avatar: entry && face(entry[:avatar]),
          label: aria(date, count, months, unit, loc),
          class:
            cx([
              @cell,
              assigns.on_select && @button,
              fill(is_today, is_peak, level, tones),
              outside && "border-dashed opacity-40"
            ]),
          sub: sub(is_today, is_peak),
          tab: nil
        }
      end

    cells = roving(cells, today, first, last)

    %{
      weeks: Enum.chunk_every(cells, 7),
      weekdays: weekdays(sun?, loc),
      label: "#{Enum.at(months, month.month - 1)} #{month.year}"
    }
  end

  defp in_month?(d, first, last),
    do: Date.compare(d, first) != :lt and Date.compare(d, last) != :gt

  defp face(nil), do: nil
  defp face(%{} = a), do: Map.take(a, [:name, :src])

  defp fill(true, _, _, _), do: "border-transparent bg-inverse text-on-inverse"
  defp fill(_, true, _, _), do: "border-transparent bg-accent-500 text-on-accent"
  defp fill(_, _, 0, _), do: "bg-panel"
  defp fill(_, _, level, tones), do: Enum.at(tones, level - 1)

  defp sub(true, _), do: "text-inherit opacity-70"
  defp sub(_, true), do: "text-inherit opacity-[.85]"
  defp sub(_, _), do: "text-muted"

  # the first in-month day (or today when it is in the month) is the one tab stop
  defp roving(cells, today, first, last) do
    stop =
      if in_month?(today, first, last),
        do: Date.to_iso8601(today),
        else: Date.to_iso8601(first)

    Enum.map(cells, fn c -> %{c | tab: if(c.iso == stop, do: "0", else: "-1")} end)
  end

  defp peak_date(:auto, []), do: nil

  defp peak_date(:auto, counts) do
    {d, _} = Enum.min_by(counts, fn {d, c} -> {-c, Date.to_erl(d)} end)
    d
  end

  defp peak_date(nil, _), do: nil
  defp peak_date(d, _), do: to_date(d)

  # lower bound of each level above the first: the value at the i/levels position of the sorted counts
  defp thresholds([], _), do: []

  defp thresholds(counts, levels) do
    sorted = Enum.sort(counts)
    n = length(sorted)
    for i <- 1..(levels - 1)//1, do: Enum.at(sorted, div(n * i, levels))
  end

  defp level(nil, _), do: 0
  defp level(count, _) when count <= 0, do: 0
  defp level(count, thresholds), do: 1 + Enum.count(thresholds, &(count >= &1))

  defp weekdays(sun?, loc) do
    days = I18n.list("calendar_heat.weekdays", loc)
    if sun?, do: days, else: tl(days) ++ [hd(days)]
  end

  defp aria(date, count, months, unit, loc) do
    noun =
      unit ||
        I18n.t(
          if(count == 1, do: "calendar_heat.unit_one", else: "calendar_heat.unit_other"),
          loc
        )

    I18n.t("calendar_heat.aria", loc,
      day: date.day,
      month: Enum.at(months, date.month - 1),
      count: count || 0,
      unit: noun
    )
  end
end
