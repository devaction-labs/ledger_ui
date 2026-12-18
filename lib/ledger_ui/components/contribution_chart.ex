defmodule LedgerUI.Components.ContributionChart do
  @moduledoc """
  Contribution chart: the year of activity as a grid of weeks (7 rows, one column per week, filled
  column by column), with the summary figures above and the scale under it. Drawn on the server as
  plain HTML.

      <.contribution_chart
        label="Contribuições de 16 nov 2025 a 20 nov 2026"
        levels={@levels}
        stats={[
          %{label: "Total no ano", value: "1.036", unit: "contribuições", note: "16 nov 2025 — 20 nov 2026"},
          %{label: "Dia mais ativo", value: "45", unit: "contribuições", note: "16 jan"}
        ]}
        note="Como as contribuições são contadas"
      />

  `levels` has one number per day, `0` to `4`, in order (the first day of the first week first); the
  last week may be incomplete. `titles` is the `title` of each day. The cells are the empty colour
  (`line`) mixed with `tone` (`green` by default, a tone of the kit: `bg-tone-*-solid`) at 25, 50, 75 and 100%.
  `stats` are the summary figures (`value` in 24px semibold with the `unit` beside it, a muted
  `label` above and `note` below). `note` is the text at the bottom left;
  the scale "Less ... More" is translated (`less`, `more`). The header (title, calendar and 3D
  switch) belongs to the card around the chart.
  """
  use LedgerUI.Component

  # one literal class per tone and level so the scanner finds them; level 0 is `bg-line`
  @scale %{
    "green" => [
      "bg-line",
      "bg-[color-mix(in_oklab,var(--lu-tone-green-solid)_25%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-green-solid)_50%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-green-solid)_75%,var(--lu-line))]",
      "bg-tone-green-solid"
    ],
    "blue" => [
      "bg-line",
      "bg-[color-mix(in_oklab,var(--lu-tone-blue-solid)_25%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-blue-solid)_50%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-blue-solid)_75%,var(--lu-line))]",
      "bg-tone-blue-solid"
    ],
    "violet" => [
      "bg-line",
      "bg-[color-mix(in_oklab,var(--lu-tone-violet-solid)_25%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-violet-solid)_50%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-violet-solid)_75%,var(--lu-line))]",
      "bg-tone-violet-solid"
    ],
    "orange" => [
      "bg-line",
      "bg-[color-mix(in_oklab,var(--lu-tone-orange-solid)_25%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-orange-solid)_50%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-orange-solid)_75%,var(--lu-line))]",
      "bg-tone-orange-solid"
    ],
    "gray" => [
      "bg-line",
      "bg-[color-mix(in_oklab,var(--lu-tone-gray-solid)_25%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-gray-solid)_50%,var(--lu-line))]",
      "bg-[color-mix(in_oklab,var(--lu-tone-gray-solid)_75%,var(--lu-line))]",
      "bg-tone-gray-solid"
    ]
  }

  attr :levels, :list, required: true, doc: "One level per day, `0` to `4`, week after week."
  attr :titles, :list, default: nil, doc: "A `title` per day."

  attr :stats, :list,
    default: [],
    doc: "`[%{label: .., value: .., unit: .., note: ..}]`: the summary figures above the grid."

  attr :tone, :string, default: "green", values: ~w(green blue violet orange gray)
  attr :note, :string, default: nil, doc: "Text at the bottom left of the grid."

  attr :label, :string,
    required: true,
    doc: "What the chart shows, for assistive technology (`role=\"img\"`)."

  attr :less, :string,
    default: nil,
    doc: "Text before the scale (default: the translated \"Less\")."

  attr :more, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def contribution_chart(assigns) do
    assigns =
      I18n.texts(assigns, less: "contribution_chart.less", more: "contribution_chart.more")

    changed0 = assigns.__changed__
    scale = Map.fetch!(@scale, assigns.tone)

    assigns =
      assigns
      |> assign(:cells, cells(assigns.levels, assigns.titles, scale))
      |> assign(:scale, scale)

    assigns = settle(assigns, changed0, cells: [:levels, :titles, :tone], scale: [:tone])

    ~H"""
    <div data-part="contribution-chart" class={["flex flex-col gap-3", @class]} {@rest}>
      <dl
        :if={@stats != []}
        data-part="contribution-chart-stats"
        class="flex flex-wrap gap-x-7 gap-y-3"
      >
        <div :for={s <- @stats} data-part="contribution-chart-stat" class="flex flex-col gap-0.5">
          <dt class="text-[12.5px] text-muted">{s.label}</dt>
          <dd class="m-0 text-2xl leading-7 font-semibold tracking-[-0.02em] text-ink tabular-nums">
            {s.value}<small
              :if={s[:unit]}
              class="ml-1.5 text-[13px] font-normal tracking-normal text-ink-2"
            >{s.unit}</small>
          </dd>
          <dd :if={s[:note]} class="m-0 text-[12.5px] text-muted">{s.note}</dd>
        </div>
      </dl>
      <div
        data-part="contribution-chart-grid"
        role="img"
        aria-label={@label}
        class="grid grid-flow-col grid-rows-[repeat(7,minmax(0,1fr))] gap-0.5 [&>i]:block [&>i]:aspect-square [&>i]:rounded-[2px]"
        style={"grid-template-columns:repeat(#{@cells.cols},minmax(0,1fr))"}
      >
        <i :for={c <- @cells.list} title={c.title} class={c.class}></i>
      </div>
      <div class="flex items-center justify-between gap-3 text-xs text-muted">
        <span data-part="contribution-chart-note">{@note}</span>
        <span
          data-part="contribution-chart-scale"
          class="inline-flex items-center gap-1"
          aria-hidden="true"
        >
          {@less}
          <i
            :for={c <- @scale}
            data-part="contribution-chart-swatch"
            class={["inline-block size-2.5 rounded-[2px]", c]}
          ></i>
          {@more}
        </span>
      </div>
    </div>
    """
  end

  defp cells(levels, titles, scale) do
    titles = titles || []

    list =
      levels
      |> Enum.with_index()
      |> Enum.map(fn {l, i} ->
        %{class: Enum.at(scale, l |> max(0) |> min(4)), title: Enum.at(titles, i)}
      end)

    %{list: list, cols: max(div(length(levels) + 6, 7), 1)}
  end
end
