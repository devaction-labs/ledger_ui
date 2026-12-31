defmodule LedgerUI.Components.Vehicle do
  @moduledoc """
  A vehicle drawn by its type (`vehicle/1`), the truck with its load bays (`vehicle_load/1`) and the
  card of a vehicle on a trip (`vehicle_card/1`).

      <.vehicle type="semi" tone="green" width={220} />
      <.vehicle type="van" view="top" tone="accent" width={20} label="Van QXT-7A09" />

      <.vehicle_load
        id="load"
        type="semi"
        cols={5}
        selected={@bay}
        on_select="select_bay"
        bays={[
          %{id: "A1", weight: "480 kg", detail: "SSA-FEC"},
          %{id: "A2", weight: "500 kg", state: "available"}
        ]}
      />

      <.vehicle_card
        id="v-14672987"
        title="FT-204"
        from="Salvador"
        to="Feira de Santana"
        type="semi"
        status="Em rota"
        status_color="success"
        live
        progress={64}
        selected={@vehicle == "FT-204"}
        on_select={JS.push("select_vehicle", value: %{id: "FT-204"})}
      />

  ## The drawing

  `type` is `semi`, `truck`, `van`, `pickup`, `car`, `motorcycle` or `bus`. `view="side"` is the profile
  (it faces left; `facing="right"` mirrors it) and `view="top"` the vehicle seen from above, facing up, which
  is what `<.map_tracker>` turns to the direction of the road. `tone` paints the body; the box of a `semi`, a
  `truck` and a `motorcycle` stays white. `width` is in pixels and the height follows.

  The SVG is drawn on the server, with no image and no hook. Without `label` it is decorative (`aria-hidden`).

  ## Load bays

  Each bay is `%{id, label, weight, detail, state}`; `label` defaults to the `id`, `state` is `"filled"` (the
  default), `"available"` or `"blocked"`. They fill the box row by row, `cols` per row, so the number of bays and
  of rows comes from your data. With `on_select` (an event name, sent with `%{"id" => id}`, or a function that takes the
  id and returns a `JS`) each bay is a button, except the blocked ones. In a box narrower than 720px (460px for the `truck`) the vehicle scrolls
  sideways instead of shrinking until the text cannot be read. With more than three rows the `detail` is left out.
  """
  use LedgerUI.Component
  import LedgerUI.Components.Badge, only: [badge: 1]

  alias LedgerUI.{I18n, VehicleArt}

  @types VehicleArt.types()
  @loadable ~w(semi truck)
  @states ~w(filled available blocked)

  # `white` is the bare vehicle, the others are the semantic colours, the five chart colours and the eight tones
  @tones %{
    "white" => "[--vc:var(--vb)]",
    "neutral" => "[--vc:color-mix(in_oklab,black_68%,white)]",
    "accent" => "[--vc:var(--lu-accent-500)]",
    "pos" => "[--vc:var(--lu-pos)]",
    "neg" => "[--vc:var(--lu-neg)]",
    "warn" => "[--vc:var(--lu-warn)]",
    "info" => "[--vc:var(--lu-info)]",
    "chart-1" => "[--vc:var(--lu-chart-1)]",
    "chart-2" => "[--vc:var(--lu-chart-2)]",
    "chart-3" => "[--vc:var(--lu-chart-3)]",
    "chart-4" => "[--vc:var(--lu-chart-4)]",
    "chart-5" => "[--vc:var(--lu-chart-5)]",
    "blue" => "[--vc:var(--lu-tone-blue-solid)]",
    "green" => "[--vc:var(--lu-tone-green-solid)]",
    "yellow" => "[--vc:var(--lu-tone-yellow-solid)]",
    "orange" => "[--vc:var(--lu-tone-orange-solid)]",
    "violet" => "[--vc:var(--lu-tone-violet-solid)]",
    "cyan" => "[--vc:var(--lu-tone-cyan-solid)]",
    "red" => "[--vc:var(--lu-tone-red-solid)]",
    "gray" => "[--vc:var(--lu-tone-gray-solid)]"
  }
  @tone_names Map.keys(@tones)

  # tyres, glass, metal and the white box are materials, not surfaces: they do not follow the theme. In the
  # dark the box is a little dimmer and the tyres lighter, or they would vanish on the panel
  @materials "[--vk:color-mix(in_oklab,black_84%,white)] [--vg:color-mix(in_oklab,black_76%,var(--lu-accent-300))] " <>
               "[--vm:color-mix(in_oklab,white_72%,black)] [--vb:color-mix(in_oklab,white_94%,black)] " <>
               "dark:[--vb:color-mix(in_oklab,white_84%,black)] dark:[--vk:color-mix(in_oklab,black_64%,white)]"

  # the inside of the cargo box in the side drawing: {x, y, width, height}, in units of the drawing
  @box %{"semi" => {197, 21, 474, 96}, "truck" => {106, 16, 250, 94}}

  # narrower than this the text of a bay cannot be read: the box scrolls
  @min_width %{"semi" => "min-w-[720px]", "truck" => "min-w-[460px]"}
  @text %{
    "semi" => "text-[length:clamp(10px,1.2cqw,15px)]",
    "truck" => "text-[length:clamp(10px,2.1cqw,15px)]"
  }

  @doc false
  def types, do: @types

  @doc false
  def tone_names, do: @tone_names

  attr :type, :string, default: "truck", values: @types
  attr :view, :string, default: "side", values: ~w(side top)
  attr :tone, :string, default: "white", values: @tone_names, doc: "The colour of the body."
  attr :facing, :string, default: "left", values: ~w(left right), doc: "For `view=\"side\"`."

  attr :width, :integer,
    default: nil,
    doc: "In pixels; the height follows. `nil` takes the width of the parent."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Without it the drawing is hidden."

  attr :class, :any, default: nil
  attr :rest, :global

  def vehicle(assigns) do
    ~H"""
    <svg
      data-part="vehicle"
      data-type={@type}
      viewBox={view_box(@view, @type)}
      role={@label && "img"}
      aria-label={@label}
      aria-hidden={is_nil(@label) && "true"}
      style={@width && "width:#{@width}px"}
      class={[vehicle_class(@tone, @view, @facing, @width), @class]}
      {@rest}
    >{shapes(@view, @type)}</svg>
    """
  end

  defp view_box(view, type) do
    {w, h, _} = VehicleArt.get(view, type)
    "0 0 #{w} #{h}"
  end

  defp shapes(view, type), do: view |> VehicleArt.get(type) |> elem(2) |> Phoenix.HTML.raw()

  defp vehicle_class(tone, view, facing, width) do
    cx([
      "block h-auto max-w-full flex-none",
      {"w-full", is_nil(width)},
      @materials,
      @tones[tone],
      {"-scale-x-100", view == "side" and facing == "right"}
    ])
  end

  # ── load bays ──

  @bay "flex size-full min-w-0 flex-col justify-between rounded-[.45em] border px-[.6em] py-[.35em] text-left font-[inherit] leading-[1.25] tabular-nums"
  @bay_states %{
    "filled" => "border-line-strong bg-panel text-ink",
    "available" =>
      "border-dashed border-line-strong text-ink-2 bg-panel bg-[repeating-linear-gradient(135deg,color-mix(in_oklab,var(--lu-ink)_6%,transparent)_0_3px,transparent_3px_7px)]",
    "blocked" => "border-transparent bg-sunken text-muted"
  }
  @bay_selected "border-accent bg-accent-soft text-accent-content shadow-[0_0_0_1px_var(--lu-accent-500)]"
  @bay_button "cursor-pointer outline-none transition-[background-color,border-color,box-shadow] duration-150 motion-reduce:transition-none focus-visible:shadow-focus-control"
  @bay_hover %{
    "filled" => "hover:bg-hover",
    "available" => "hover:border-accent",
    "blocked" => nil
  }

  attr :id, :string, required: true
  attr :type, :string, default: "semi", values: @loadable
  attr :tone, :string, default: "white", values: @tone_names, doc: "The colour of the cab."
  attr :bays, :list, required: true, doc: "`%{id, label, weight, detail, state}`, row by row."
  attr :cols, :integer, default: 5, doc: "Bays per row."
  attr :selected, :any, default: nil, doc: "The `id` of the selected bay."

  attr :on_select, :any,
    default: nil,
    doc: "Event sent with `%{\"id\" => id}`, or a function `fn id -> %JS{} end`."

  attr :target, :any, default: nil, doc: "`phx-target` of `on_select`."
  attr :label, :string, default: nil, doc: "The accessible name of the bays (default: \"Load\")."
  attr :available_label, :string, default: nil
  attr :blocked_label, :string, default: nil

  attr :locale, :string,
    default: nil,
    doc: "`\"en\"`, `\"pt_BR\"` or `\"es\"` (see `LedgerUI.I18n`)."

  attr :class, :any, default: nil
  attr :rest, :global

  def vehicle_load(assigns) do
    assigns =
      I18n.texts(assigns,
        label: "vehicle_load.label",
        available_label: "vehicle_load.available",
        blocked_label: "vehicle_load.blocked"
      )

    ~H"""
    <div id={@id} data-part="vehicle-load" class={["w-full overflow-x-auto", @class]} {@rest}>
      <div class={["@container relative", min_width(@type)]}>
        <.vehicle type={@type} tone={@tone} />
        <ul
          role="list"
          aria-label={@label}
          style={box_style(@type, @cols, @bays)}
          class={["absolute m-0 grid list-none gap-[.4em] p-0", text(@type)]}
        >
          <li :for={bay <- bays(@bays)} class="min-h-0 min-w-0">
            <.bay
              bay={bay}
              selected={@selected != nil and to_string(@selected) == bay.id}
              on_select={@on_select}
              target={@target}
              detail={length(@bays) <= @cols * 3}
              available_label={@available_label}
              blocked_label={@blocked_label}
            />
          </li>
        </ul>
      </div>
    </div>
    """
  end

  defp bay(%{on_select: on_select, bay: %{state: state}} = assigns)
       when is_nil(on_select) or state == "blocked" do
    ~H"""
    <div
      data-part="vehicle-bay"
      data-state={@bay.state}
      data-selected={@selected}
      class={bay_class(@bay.state, @selected, false)}
    >
      <.bay_body
        bay={@bay}
        selected={@selected}
        detail={@detail}
        available_label={@available_label}
        blocked_label={@blocked_label}
      />
    </div>
    """
  end

  defp bay(assigns) do
    ~H"""
    <button
      type="button"
      data-part="vehicle-bay"
      data-state={@bay.state}
      data-selected={@selected}
      aria-pressed={to_string(@selected)}
      phx-click={if is_function(@on_select, 1), do: @on_select.(@bay.id), else: @on_select}
      phx-value-id={@bay.id}
      phx-target={@target}
      class={bay_class(@bay.state, @selected, true)}
    >
      <.bay_body
        bay={@bay}
        selected={@selected}
        detail={@detail}
        available_label={@available_label}
        blocked_label={@blocked_label}
      />
    </button>
    """
  end

  defp bay_body(assigns) do
    ~H"""
    <span class="flex min-w-0 items-baseline justify-between gap-[.5em]">
      <b class="font-semibold">{@bay.label}</b>
      <span class={["truncate", !@selected && "text-muted"]}>{@bay.weight}</span>
    </span>
    <span :if={@detail} class="flex min-w-0 items-center justify-between gap-[.5em]">
      <span class={["truncate", !@selected && "text-muted"]}>{bay_detail(
        @bay,
        @available_label,
        @blocked_label
      )}</span>
      <.icon :if={@bay.state == "available"} name="plus" class="size-[1em]!" />
      <.icon :if={@bay.state == "blocked"} name="lock" class="size-[1em]!" />
      <span
        :if={@bay.state == "filled"}
        class="size-[.5em] flex-none rounded-full bg-current opacity-45"
      ></span>
    </span>
    """
  end

  defp bay_detail(%{detail: nil, state: "available"}, available, _blocked), do: available
  defp bay_detail(%{detail: nil, state: "blocked"}, _available, blocked), do: blocked
  defp bay_detail(%{detail: detail}, _available, _blocked), do: detail

  defp bay_class(state, selected?, button?) do
    cx([
      @bay,
      if(selected?, do: @bay_selected, else: @bay_states[state]),
      {@bay_button, button?},
      {@bay_hover[state], button? and not selected?}
    ])
  end

  defp bays(list) do
    Enum.map(list, fn bay ->
      id = get(bay, :id)
      id || raise ArgumentError, "vehicle_load: every bay needs an :id"
      state = to_string(get(bay, :state) || "filled")

      state in @states or
        raise ArgumentError,
              "vehicle_load: bay state must be one of #{inspect(@states)}, got #{inspect(state)}"

      %{
        id: to_string(id),
        label: get(bay, :label) || to_string(id),
        weight: get(bay, :weight),
        detail: get(bay, :detail),
        state: state
      }
    end)
  end

  defp min_width(type), do: @min_width[type]
  defp text(type), do: @text[type]

  defp box_style(type, cols, bays) do
    {w, h, _} = VehicleArt.get("side", type)
    {x, y, bw, bh} = @box[type]
    cols = max(cols, 1)
    rows = max(ceil(length(bays) / cols), 1)

    "left:#{pct(x, w)};top:#{pct(y, h)};width:#{pct(bw, w)};height:#{pct(bh, h)};" <>
      "grid-template-columns:repeat(#{cols},minmax(0,1fr));grid-template-rows:repeat(#{rows},minmax(0,1fr))"
  end

  defp pct(part, whole), do: "#{Float.round(part / whole * 100, 3)}%"

  defp get(map, key), do: Map.get(map, key) || Map.get(map, Atom.to_string(key))

  # ── card ──

  @card "relative flex min-w-0 flex-col gap-3 rounded-xl border bg-panel p-4 text-ink"
  @card_click "transition-[border-color,box-shadow] duration-150 motion-reduce:transition-none has-[[data-part=vehicle-card-click]:focus-visible]:shadow-focus-control"

  attr :id, :string, default: nil
  attr :title, :string, required: true, doc: "The plate, the fleet number or the trip."
  attr :from, :string, default: nil
  attr :to, :string, default: nil
  attr :type, :string, default: "truck", values: @types
  attr :tone, :string, default: "white", values: @tone_names
  attr :status, :string, default: nil

  attr :status_color, :string,
    default: "neutral",
    values: ~w(neutral primary success error warning info)

  attr :live, :boolean, default: false, doc: "A pulsing dot in the status."
  attr :progress, :any, default: nil, doc: "0 to 100: the bar and the percentage."
  attr :selected, :boolean, default: false

  attr :on_select, :any,
    default: nil,
    doc:
      "Event name or `JS`: the whole card becomes a button. Give the event its value with `JS.push/2`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "More lines, under the bar (the ETA, the driver)."

  def vehicle_card(assigns) do
    ~H"""
    <article
      id={@id}
      data-part="vehicle-card"
      data-selected={@selected}
      class={[card_class(@selected, @on_select != nil), @class]}
      {@rest}
    >
      <div class="flex min-h-[22px] items-center justify-between gap-2">
        <.badge :if={@status} canvas color={@status_color} dot={@live && "live"}>{@status}</.badge>
        <span
          :if={@progress}
          class={[
            "ml-auto text-[13px] tabular-nums",
            if(@selected, do: "font-medium text-accent-content", else: "text-muted")
          ]}
        >{percent(@progress)}%</span>
      </div>
      <div class="flex items-end justify-between gap-3">
        <div class="min-w-0 flex-1">
          <h4 class="m-0 truncate text-[15px] leading-5 font-semibold tabular-nums">{@title}</h4>
        </div>
        <.vehicle type={@type} tone={@tone} width={card_width(@type)} class="shrink! max-w-[50%]!" />
      </div>
      <p
        :if={@from || @to}
        class={[
          "m-0 -mt-1.5 truncate text-[13px]",
          if(@selected, do: "text-accent-content", else: "text-muted")
        ]}
      >
        {@from}<.icon :if={@from && @to} name="arrow-right" size="sm" class="mx-1" />{@to}
      </p>
      <div
        :if={@progress}
        role="progressbar"
        aria-label={@title}
        aria-valuemin="0"
        aria-valuemax="100"
        aria-valuenow={percent(@progress)}
        class="h-1.5 overflow-hidden rounded-full bg-sunken"
      >
        <div
          style={"width:#{percent(@progress)}%"}
          class={[
            "h-full rounded-full transition-[width] duration-500 motion-reduce:transition-none",
            if(@selected, do: "bg-accent", else: "bg-ink/45")
          ]}
        >
        </div>
      </div>
      {render_slot(@inner_block)}
      <button
        :if={@on_select}
        type="button"
        data-part="vehicle-card-click"
        aria-label={@title}
        aria-pressed={to_string(@selected)}
        phx-click={@on_select}
        class="absolute inset-0 size-full cursor-pointer rounded-[inherit] border-0 bg-transparent p-0 outline-none"
      ></button>
    </article>
    """
  end

  defp card_class(selected?, click?) do
    cx([
      @card,
      if(selected?,
        do: "border-accent shadow-[0_0_0_1px_var(--lu-accent-500)]",
        else: "border-line"
      ),
      {@card_click, click?},
      {"hover:border-line-strong", click? and not selected?}
    ])
  end

  # the drawings share one scale up to 128px, so a car is smaller than a semi without vanishing
  defp card_width(type),
    do: (("side" |> VehicleArt.get(type) |> elem(0)) * 0.32) |> round() |> max(44) |> min(128)

  defp percent(value) when is_number(value), do: value |> max(0) |> min(100) |> round()
  defp percent(_value), do: 0
end
