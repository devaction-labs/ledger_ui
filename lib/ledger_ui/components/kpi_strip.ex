defmodule LedgerUI.Components.KpiStrip do
  @moduledoc """
  A strip of key figures split by dividers: an icon, the label, a large value and a delta with an
  arrow (the "general report" row of a dashboard). Styled only with Tailwind utilities and the
  kit tokens, so it works in any palette; under `data-palette="midone"` it takes the Midone look
  (bare icon, the frame one step smaller than the box around it, no frame inside a card body, a tighter block).

      <.kpi_strip items={[
        %{icon: "wallet", label: "Item sales", value: "$724,091", delta: "12.4%", note: "vs last month"},
        %{icon: "clock", label: "Pending", value: "1,304", delta: "-4.1%", icon_tone: "pending"}
      ]} />

  Each item is a map (or keyword list):

    * `:label` and `:value`: the text and the large figure.
    * `:icon`: an icon name (see `LedgerUI.Components.Icon`); `:icon_tone` colours it
      (`primary`, the default, `secondary`, `success`, `pending`, `warning`, `danger`).
    * `:delta`: the change, as text (`"12.4%"`). The arrow points up (`pos`) unless `:trend` is
      `"down"` (`neg`) or the text starts with `-`; `:delta_tone` (`"pos"`, `"neg"`, `"warn"`, `"neutral"` or its older name `"muted"`) overrides it.
    * `:note`: the small text after the delta (`"vs last month"`).

  `delta_position="label"` moves the change to the line of the label, at its right, and
  `delta_style="pill"` draws it as a tag on the soft fill of its tone: with no arrow unless the item has
  a `:trend`, so it also holds a plain text (`%{delta: "12 months", delta_tone: "neutral"}`).
  `surface="sunken"` is the strip that goes inside a card: a `bg-sunken` box, lines from edge to edge
  and two figures side by side on a phone.

      <.kpi_strip surface="sunken" delta_position="label" delta_style="pill" items={[
        %{label: "Income", value: "$64,200", delta: "+8.4%"},
        %{label: "Expenses", value: "$61,813", delta: "+3.1%", delta_tone: "neg"}
      ]} />

  `cols` is the widest layout (2, 3 or 4; 4 by default): the strip folds into fewer columns on
  narrow screens and the dividers follow. The icon sits in a soft circle (`icon_shape="circle"`)
  or bare (`"plain"`; under midone it is always bare).

  Parts: `data-part` `kpi-strip`, `kpi-item`, `kpi-icon`, `kpi-label`, `kpi-value`, `kpi-delta`, `kpi-note`.
  """
  use LedgerUI.Component

  @cols ~w(2 3 4)
  @shapes ~w(circle plain)

  @frame "grid overflow-hidden rounded-lg border border-line bg-panel shadow-xs midone:rounded-[calc(var(--radius-lg)-0.25rem)] midone:shadow-none"
  # inside a card body (a panel already) the midone strip has no frame of its own: only the dividers
  @frame_in_card "midone:in-data-[part=card-body]:rounded-none midone:in-data-[part=card-body]:border-0 midone:in-data-[part=card-body]:bg-transparent"
  @frame_bare "grid"

  @grids %{
    "2" => "sm:grid-cols-2",
    "3" => "sm:grid-cols-3",
    "4" => "sm:grid-cols-2 xl:grid-cols-4"
  }

  @cell "relative flex flex-col gap-5 p-5 midone:gap-3 max-sm:not-first:after:absolute max-sm:not-first:after:inset-x-5 max-sm:not-first:after:top-0 max-sm:not-first:after:h-px max-sm:not-first:after:bg-line"

  # the divider lines per layout (the first item has none; a row break draws a top line)
  @cells %{
    "2" =>
      "sm:not-first:before:absolute sm:not-first:before:inset-y-5 sm:not-first:before:start-0 sm:not-first:before:w-px sm:not-first:before:bg-line",
    "3" =>
      "sm:not-first:before:absolute sm:not-first:before:inset-y-5 sm:not-first:before:start-0 sm:not-first:before:w-px sm:not-first:before:bg-line",
    "4" =>
      "sm:max-xl:nth-[n+3]:after:absolute sm:max-xl:nth-[n+3]:after:inset-x-5 sm:max-xl:nth-[n+3]:after:top-0 sm:max-xl:nth-[n+3]:after:h-px sm:max-xl:nth-[n+3]:after:bg-line sm:max-xl:even:before:absolute sm:max-xl:even:before:inset-y-5 sm:max-xl:even:before:start-0 sm:max-xl:even:before:w-px sm:max-xl:even:before:bg-line xl:not-first:before:absolute xl:not-first:before:inset-y-5 xl:not-first:before:start-0 xl:not-first:before:w-px xl:not-first:before:bg-line"
  }

  @icon_text %{
    "primary" => "text-accent",
    "secondary" => "text-muted",
    "success" => "text-pos",
    "pending" => "text-warn",
    "warning" => "text-warn-2",
    "danger" => "text-neg"
  }

  @icon_soft %{
    "primary" => "bg-accent-soft",
    "secondary" => "bg-tray",
    "success" => "bg-pos-soft",
    "pending" => "bg-warn-soft",
    "warning" => "bg-warn-soft",
    "danger" => "bg-neg-soft"
  }

  @delta_text %{
    "pos" => "text-pos",
    "neg" => "text-neg",
    "warn" => "text-warn",
    "neutral" => "text-muted",
    "muted" => "text-muted"
  }

  @delta_pill %{
    "pos" => "bg-pos-soft text-pos",
    "neg" => "bg-neg-soft text-neg",
    "warn" => "bg-warn-soft text-warn",
    "neutral" => "bg-panel text-ink-2 inset-ring inset-ring-line-strong",
    "muted" => "bg-panel text-ink-2 inset-ring inset-ring-line-strong"
  }
  @pill "inline-flex h-6 flex-none items-center gap-1 rounded-full px-2 text-xs leading-none font-semibold whitespace-nowrap tabular-nums [&_svg]:size-3"

  # The sunken strip. Each figure draws the line at its left and over it, outside its box: the frame clips the ones of
  # the first column and row, so the lines are right in any number of columns.
  @frame_sunken "grid overflow-hidden rounded-[16px] border border-line-strong bg-sunken"
  @grids_sunken %{
    "2" => "grid-cols-2",
    "3" => "grid-cols-1 sm:grid-cols-3",
    "4" => "grid-cols-2 xl:grid-cols-4"
  }
  @cell_sunken "flex min-w-0 flex-col gap-2 px-3 py-3 shadow-[-1px_0_0_var(--lu-line-strong),0_-1px_0_var(--lu-line-strong)] sm:px-4.5 sm:py-4"

  attr :items, :list,
    required: true,
    doc: "Maps with `:icon`, `:label`, `:value`, `:delta`, `:note`."

  attr :cols, :string, default: "4", values: @cols
  attr :icon_shape, :string, default: "circle", values: @shapes

  attr :frame, :boolean,
    default: true,
    doc:
      "`false` leaves out the border, background and shadow (for a panel of your own). Under midone the frame is also left out inside a card body."

  attr :surface, :string,
    default: "panel",
    values: ~w(panel sunken),
    doc:
      "`sunken`: a `bg-sunken` strip with dividers from edge to edge and a tighter block (20px figures), to sit inside a card. With `frame={false}` only the grid and the dividers stay."

  attr :delta_position, :string,
    default: "value",
    values: ~w(value label),
    doc: "Where the change goes: under the value, or in the line of the label, at its right."

  attr :delta_style, :string,
    default: "text",
    values: ~w(text pill),
    doc:
      "`pill`: a tag on the soft fill of the tone (`pos`, `neg`, `warn`, `neutral`); the arrow only shows when the item has a `:trend`."

  attr :class, :any, default: nil
  attr :rest, :global

  def kpi_strip(assigns) do
    ~H"""
    <div data-part="kpi-strip" class={cx([frame(@cols, @frame, @surface), @class])} {@rest}>
      <div
        :for={item <- @items}
        data-part="kpi-item"
        class={cell(@cols, @surface)}
      >
        <div class={[
          "flex items-center",
          if(@surface == "sunken", do: "min-h-6 gap-2", else: "gap-3")
        ]}>
          <span
            :if={item[:icon]}
            data-part="kpi-icon"
            class={icon_class(@icon_shape, item[:icon_tone])}
          >
            <.icon name={item[:icon]} size="lg" />
          </span>
          <span data-part="kpi-label" class={label_class(@surface, @delta_position)}>{item[:label]}</span>
          <.strip_delta
            :if={item[:delta] && @delta_position == "label"}
            item={item}
            style={@delta_style}
            class="ms-auto"
          />
        </div>
        <div>
          <p data-part="kpi-value" class={value_class(@surface)}>
            {item[:value]}
          </p>
          <p
            :if={(item[:delta] && @delta_position != "label") || item[:note]}
            class={[
              "flex items-center gap-1.5 text-sm whitespace-nowrap",
              if(@surface == "sunken", do: "mt-1", else: "mt-2")
            ]}
          >
            <.strip_delta
              :if={item[:delta] && @delta_position != "label"}
              item={item}
              style={@delta_style}
            />
            <span :if={item[:note]} data-part="kpi-note" class="text-xs text-muted">
              {item[:note]}
            </span>
          </p>
        </div>
      </div>
    </div>
    """
  end

  attr :item, :any, required: true
  attr :style, :string, required: true
  attr :class, :any, default: nil

  defp strip_delta(%{style: "pill"} = assigns) do
    ~H"""
    <span data-part="kpi-delta" class={[pill_class(@item), @class]}>
      <.icon
        :if={@item[:trend]}
        name="arrow-up-right"
        size="sm"
        class={arrow_class(@item)}
      />{@item[:delta]}
    </span>
    """
  end

  defp strip_delta(assigns) do
    ~H"""
    <span
      data-part="kpi-delta"
      class={["flex items-center gap-0.5 font-medium", delta_class(@item), @class]}
    >
      <.icon name="arrow-up-right" size="sm" class={arrow_class(@item)} />{@item[:delta]}
    </span>
    """
  end

  defp cell(_cols, "sunken"), do: @cell_sunken
  defp cell(cols, _), do: cx([@cell, @cells[cols]])
  defp frame(cols, true, "sunken"), do: cx([@frame_sunken, @grids_sunken[cols]])
  defp frame(cols, _, "sunken"), do: cx(["grid overflow-hidden", @grids_sunken[cols]])
  defp frame(cols, true, _), do: cx([@frame, @frame_in_card, @grids[cols]])
  defp frame(cols, _, _), do: cx([@frame_bare, @grids[cols]])

  defp label_class("sunken", _), do: "min-w-0 truncate text-[13px] text-muted"
  defp label_class(_, "label"), do: "min-w-0 truncate text-muted"
  defp label_class(_, _), do: "text-muted"

  defp value_class("sunken"),
    do:
      "text-base leading-7 font-semibold tracking-[-.02em] whitespace-nowrap text-ink tabular-nums sm:text-xl"

  defp value_class(_), do: "text-2xl font-medium tracking-tight text-ink"

  defp icon_class(shape, tone) do
    tone = tone || "primary"

    cx([
      "grid shrink-0 place-items-center",
      @icon_text[tone],
      shape == "circle" && "size-10 rounded-full #{@icon_soft[tone]}",
      shape == "circle" && "midone:size-auto midone:rounded-none midone:bg-transparent",
      "midone:[&>svg]:stroke-1"
    ])
  end

  @doc false
  def down?(item) do
    item[:trend] == "down" or
      (item[:trend] == nil and is_binary(item[:delta]) and String.starts_with?(item[:delta], "-"))
  end

  defp delta_tone(item),
    do: item[:delta_tone] || if(down?(item), do: "neg", else: "pos")

  defp pill_class(item), do: [@pill, @delta_pill[delta_tone(item)] || @delta_pill["neutral"]]

  @doc false
  def delta_class(item) do
    @delta_text[delta_tone(item)]
  end

  @doc false
  def arrow_class(item), do: if(down?(item), do: "rotate-90", else: nil)
end
