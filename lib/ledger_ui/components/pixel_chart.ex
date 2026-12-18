defmodule LedgerUI.Components.PixelChart do
  @moduledoc """
  Pixel chart: a mosaic of square cells where each column is a stack of two or three series, drawn on
  the server as plain HTML (no JavaScript, no SVG). It is the "sales trend" of the Panelo analytics.

      <.pixel_chart
        id="sales"
        label="Receita por mês, novos e recorrentes"
        series={[
          %{name: "Recorrentes", values: @recurring},
          %{name: "Novos", values: @new}
        ]}
        labels={~w(JAN FEV MAR ABR MAI JUN JUL AGO SET OUT NOV DEZ)}
        group={4}
        tips={@tips}
      />

  Each series is a list with one number per column. The columns are stacked from the base in the
  order of `series`: the first is solid `ink`, the second `ink` at 22%, the third at 10%; the empty
  cells are `line`. The number of cells of a column is its value over `max` (default: the highest
  sum of a column) times `rows`. `labels` go under the mosaic in the mono face, spread across the
  width; with `group` columns per label (4 columns for each month) the tooltips follow the labels:
  `tips` is one `%{title: "Jun 2026", rows: [["Novos", "38k"], ["Recorrentes", "18k"]]}` per group,
  shown when the pointer or the keyboard focus is on the group, or the one at `pin` always. Colours
  are only `ink` and `line` tokens, so the chart is monochrome in both themes.
  """
  use LedgerUI.Component

  @tones ["bg-ink", "bg-ink/22", "bg-ink/10"]
  @empty "bg-line"

  attr :id, :string, required: true

  attr :series, :list,
    required: true,
    doc:
      "`[%{name: \"Recorrentes\", values: [..]}]`: first series at the base. Up to three; names are for the tooltips and the accessible description."

  attr :labels, :list, default: [], doc: "Labels under the mosaic (mono, 11px, spread)."
  attr :rows, :integer, default: 22, doc: "Cells in the height of the mosaic."
  attr :max, :any, default: nil, doc: "Value of a full column (default: the highest sum)."

  attr :group, :integer,
    default: 1,
    doc: "Columns that share a tooltip (the columns of a month): one `tips` entry per group."

  attr :tips, :list, default: [], doc: "`[%{title: .., rows: [[name, value]]}]` per group."
  attr :pin, :integer, default: nil, doc: "Group whose tooltip is always visible."

  attr :label, :string,
    required: true,
    doc: "What the chart shows, for assistive technology (`role=\"img\"`)."

  attr :class, :any, default: nil
  attr :rest, :global

  def pixel_chart(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :px, geometry(assigns))
    assigns = settle(assigns, changed0, px: [:series, :rows, :max, :group, :tips, :pin])

    ~H"""
    <div id={@id} data-part="pixel-chart" class={["flex flex-col gap-2", @class]} {@rest}>
      <div class="relative">
        <div
          data-part="pixel-chart-grid"
          role="img"
          aria-label={@label}
          class="grid gap-0.5"
          style={"grid-template-columns:repeat(#{@px.cols},minmax(0,1fr))"}
        >
          <div
            :for={col <- @px.columns}
            data-part="pixel-chart-column"
            class="flex flex-col gap-0.5 [&>i]:block [&>i]:aspect-square [&>i]:rounded-[1.5px]"
          >
            <i :for={c <- col} class={c}></i>
          </div>
        </div>
        <div
          :if={@tips != []}
          data-part="pixel-chart-hits"
          class="absolute inset-0 grid"
          style={"grid-template-columns:repeat(#{@px.groups},minmax(0,1fr))"}
        >
          <div
            :for={{tip, gi} <- Enum.with_index(@tips)}
            data-part="pixel-chart-hit"
            tabindex="0"
            class="group/hit relative rounded-sm outline-none focus-visible:ring-2 focus-visible:ring-focus-ring"
          >
            <div
              data-part="pixel-chart-tip"
              role="status"
              data-pinned={@pin == gi && ""}
              class={[
                "pointer-events-none absolute top-[18%] left-1/2 z-[2] w-[170px] -translate-x-1/2 flex-col gap-0.5 rounded-[12px] border border-line-strong bg-panel px-2.5 py-2 text-[12.5px] shadow-popover",
                if(@pin == gi,
                  do: "flex",
                  else: "hidden group-hover/hit:flex group-focus-visible/hit:flex"
                )
              ]}
            >
              <b class="font-semibold text-ink">{tip.title}</b>
              <div
                :for={[name, value] <- tip.rows}
                data-part="pixel-chart-tip-row"
                class="flex items-center justify-between gap-1.5 text-muted"
              >
                <span>{name}</span><b class="font-semibold text-ink tabular-nums">{value}</b>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div
        :if={@labels != []}
        data-part="pixel-chart-labels"
        aria-hidden="true"
        class="flex justify-between font-mono text-[11px] text-muted"
      >
        <span :for={l <- @labels}>{l}</span>
      </div>
    </div>
    """
  end

  defp geometry(a) do
    series = Enum.take(a.series, 3)
    cols = series |> Enum.map(&length(&1.values)) |> Enum.max(fn -> 0 end)

    sums =
      for c <- 0..(cols - 1)//1,
          do: series |> Enum.map(&(Enum.at(&1.values, c) || 0)) |> Enum.sum()

    top = a.max || Enum.max(sums, fn -> 0 end)

    columns =
      for c <- 0..(cols - 1)//1 do
        counts =
          Enum.map(series, fn s -> cells(Enum.at(s.values, c) || 0, top, a.rows) end)

        filled =
          counts
          |> Enum.with_index()
          |> Enum.flat_map(fn {n, si} -> List.duplicate(Enum.at(@tones, si), n) end)

        # top to bottom: the empty cells, then the series from the last to the first
        empty = max(a.rows - length(filled), 0)
        List.duplicate(@empty, empty) ++ Enum.reverse(Enum.take(filled, a.rows))
      end

    %{cols: max(cols, 1), columns: columns, groups: max(length(a.tips), 1)}
  end

  defp cells(_v, top, _rows) when not is_number(top) or top <= 0, do: 0
  defp cells(v, top, rows), do: v |> Kernel./(top) |> Kernel.*(rows) |> round() |> max(0)
end
