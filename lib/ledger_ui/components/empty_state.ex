defmodule LedgerUI.Components.EmptyState do
  @moduledoc """
  Empty state: what the area is, why it is empty and the one next step. Styled only with Tailwind
  utilities.

      <.empty_state icon="inbox" title="No orders yet">
        Orders from the counter and the site show up here.
        <:action><.button size="sm">New order</.button></:action>
      </.empty_state>

      <.empty_state variant="inline" icon="inbox" title="No comments yet.">
        <a href="#">Write the first</a>
      </.empty_state>

  Variants:

    * `canvas` (default) - the Panelo block: a dashed frame (14px corners), a 40px icon tile on `bg-tray`, a 14px title, a 13px muted reason and the action (an `outline` `sm` button);
    * `card` - centered block for a whole area, icon with pulsing rings (`tone` default,
      `gradient` or `positive`) and an optional `kicker`;
    * `inline` - compact dashed notice for lists and results (`color` neutral/success/error);
    * `table` - centered notice for the body of an empty table (a disc tinted by `color`);
    * `plain` - the faint one-line notice inside a card;
    * `tile` - the quiet block of the app boards: a 56px panel tile (18px corners, `shadow-xs`) with a 24px icon,
      a 19px display title (`<h3>`), a reason up to 44ch and the actions in a row, with no dashed rings
      and no pulse.

  `color` also tints the `plain` line (a green "all caught up"). `loop` plays the canvas loop (`mo-stg`,
  CSS only): the notice fades in, stays and leaves, forever. `inline_empty/1` (the one-line notice of
  a panel or a table cell) takes `loop` too.

  `text_width` (`sm`, `md`, `lg`, `full`) sets how wide the reason may get, for a notice in a wide area.

  `level` (2, 3 or 4) marks the title of a `card` as a heading (`aria-level`); without it the
  title is a plain bold line.
  """
  use LedgerUI.Component

  @tones %{"default" => nil, "gradient" => "accent", "positive" => "success"}

  # the ring of the `card` icon: two dashed frames that grow and fade, the second half a cycle later
  @ring "relative inline-grid " <>
          "before:pointer-events-none before:absolute before:-inset-2.5 before:rounded-xl before:border before:border-dashed before:border-line-strong before:content-[''] before:animate-[mo-ring_3s_ease-out_infinite] " <>
          "after:pointer-events-none after:absolute after:-inset-2.5 after:rounded-xl after:border after:border-dashed after:border-line-strong after:content-[''] after:animate-[mo-ring_3s_ease-out_1.5s_infinite]"

  # the icon of the `canvas` variant: a 40px tile with 12px corners on `bg-tray`
  @art "grid size-10 place-items-center rounded-[12px] bg-tray text-muted [&_svg]:size-[18px]"

  # the loop of the canvas: the whole notice fades in and out (`mo-stg`)
  @loop "animate-[mo-stg_6s_cubic-bezier(.2,.8,.2,1)_infinite] motion-reduce:animate-none"

  @inline_ink %{"neutral" => "text-muted", "success" => "text-pos", "error" => "text-neg"}

  @plain_ink %{"neutral" => "text-muted", "success" => "text-pos", "error" => "text-neg"}

  attr :variant, :string, default: "canvas", values: ~w(canvas card inline table plain tile)
  attr :title, :string, required: true
  attr :kicker, :string, default: nil
  attr :icon, :string, default: nil
  attr :tone, :string, default: "default", values: ~w(default gradient positive)
  attr :color, :string, default: "neutral", values: ~w(neutral success error)
  attr :level, :integer, default: nil, values: [nil, 2, 3, 4]

  attr :loop, :boolean,
    default: false,
    doc: "The canvas loop (`mo-stg`): it fades in, stays, leaves, forever."

  attr :text_width, :string,
    default: nil,
    values: [nil, "sm", "md", "lg", "full"],
    doc:
      "The widest the reason gets: `sm` 320px, `md` 480px, `lg` 640px, `full` the whole area. Default: 320px in `canvas`, 44ch in `tile`, no limit in `card` and `table`. Not for `inline` and `plain`."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :action, doc: "The next step."
  slot :actions, doc: "Alias of `:action` (used when `:action` is empty)."
  slot :illustration, doc: "Replaces the icon."
  slot :inner_block, doc: "The reason it is empty."

  def empty_state(%{actions: [_ | _], action: []} = assigns) do
    changed = assigns.__changed__

    changed =
      if is_map(changed) and Map.has_key?(changed, :actions),
        do: Map.put(changed, :action, true),
        else: changed

    empty_state(%{assigns | action: assigns.actions, actions: [], __changed__: changed})
  end

  def empty_state(%{variant: "canvas"} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:loop_cls, @loop)
      |> assign(:art, @art)
      |> assign(
        :classes,
        cx([
          "flex flex-col items-center gap-2 rounded-lg border border-dashed border-line-strong p-7 text-center",
          # the positive tone paints the muted ink (the tile and the reason) green
          assigns.tone == "positive" && "[--lu-muted:var(--lu-pos)]"
        ])
      )

    assigns = settle(assigns, changed0, loop_cls: [], art: [], classes: [:tone])

    ~H"""
    <div data-part="empty-state" class={[@classes, @loop && @loop_cls, @class]} {@rest}>
      <span :if={@icon || @illustration != []} data-part="empty-state-art" class={@art}>
        {if @illustration == [], do: icon_for(@icon, "lg"), else: render_slot(@illustration)}
      </span>
      <b data-part="empty-state-title" class="text-[14px] font-medium">{@title}</b>
      <p
        :if={!blank?(@inner_block)}
        data-part="empty-state-text"
        class={["m-0", text_max(@text_width, "max-w-[320px]"), "text-[13px] text-muted"]}
      >
        {render_slot(@inner_block)}
      </p>
      {render_slot(@action)}
    </div>
    """
  end

  def empty_state(%{variant: "tile"} = assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :loop_cls, @loop)
    assigns = settle(assigns, changed0, loop_cls: [])

    ~H"""
    <div
      data-part="empty-state"
      class={["flex flex-col items-center gap-3 px-6 py-12 text-center", @loop && @loop_cls, @class]}
      {@rest}
    >
      <span
        :if={@icon || @illustration != []}
        data-part="empty-state-art"
        class="grid size-14 place-items-center rounded-[18px] border border-line bg-panel text-ink-2 shadow-xs [&>svg]:size-6"
      >
        {if @illustration == [], do: icon_for(@icon, "lg"), else: render_slot(@illustration)}
      </span>
      <h3
        data-part="empty-state-title"
        class="m-0 font-display text-[19px] font-semibold tracking-[-.02em] text-ink"
      >
        {@title}
      </h3>
      <p
        :if={!blank?(@inner_block)}
        data-part="empty-state-text"
        class={["m-0", text_max(@text_width, "max-w-[44ch]"), "text-[14px] leading-[21px] text-muted"]}
      >
        {render_slot(@inner_block)}
      </p>
      <div
        :if={@action != []}
        data-part="empty-state-actions"
        class="mt-1 flex flex-wrap justify-center gap-2"
      >
        {render_slot(@action)}
      </div>
    </div>
    """
  end

  def empty_state(%{variant: "card"} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:loop_cls, @loop)
      |> assign(:ring, @ring)
      |> assign(:tile_tone, @tones[assigns.tone])

    assigns = settle(assigns, changed0, loop_cls: [], ring: [], tile_tone: [:tone])

    ~H"""
    <div
      data-part="empty-state"
      class={["flex flex-col items-center gap-2.5 p-[26px] text-center", @loop && @loop_cls, @class]}
      {@rest}
    >
      <span :if={@icon || @illustration != []} data-part="empty-state-ring" class={@ring}>
        <.icon boxed box_size={52} tone={@tile_tone}>
          {if @illustration == [], do: icon_for(@icon, "lg"), else: render_slot(@illustration)}
        </.icon>
      </span>
      <span
        :if={@kicker}
        data-part="empty-state-kicker"
        class="text-xs font-medium text-muted"
      >{@kicker}</span>
      <b data-part="empty-state-title" role={@level && "heading"} aria-level={@level}>{@title}</b>
      <span
        :if={!blank?(@inner_block)}
        data-part="empty-state-text"
        class={["text-[13px] leading-[18px] text-muted", text_max(@text_width, nil)]}
      >{render_slot(@inner_block)}</span>
      {render_slot(@action)}
    </div>
    """
  end

  def empty_state(%{variant: "inline"} = assigns) do
    changed0 = assigns.__changed__
    assigns = assigns |> assign(:ink, @inline_ink[assigns.color]) |> assign(:loop_cls, @loop)
    assigns = settle(assigns, changed0, ink: [:color], loop_cls: [])

    ~H"""
    <div
      data-part="empty-state"
      class={[
        "flex flex-wrap items-center gap-2.5 rounded-lg border border-dashed border-line bg-panel px-3.5 py-3",
        @ink,
        @loop && @loop_cls,
        @class
      ]}
      {@rest}
    >
      {icon_for(@icon, "md")}{@title}{render_slot(@inner_block)}{render_slot(@action)}
    </div>
    """
  end

  def empty_state(%{variant: "plain"} = assigns) do
    changed0 = assigns.__changed__
    assigns = assigns |> assign(:ink, @plain_ink[assigns.color]) |> assign(:loop_cls, @loop)
    assigns = settle(assigns, changed0, ink: [:color], loop_cls: [])

    ~H"""
    <div
      data-part="empty-state"
      class={[
        "flex flex-wrap items-center gap-2.5 px-1 py-2.5 text-[13px] leading-[18px]",
        @ink,
        @loop && @loop_cls,
        @class
      ]}
      {@rest}
    >
      {icon_for(@icon, "md")}{@title}{render_slot(@inner_block)}{render_slot(@action)}
    </div>
    """
  end

  def empty_state(%{variant: "table"} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns |> assign(:disc, LedgerUI.Color.vars(assigns.color)) |> assign(:loop_cls, @loop)

    assigns = settle(assigns, changed0, disc: [:color], loop_cls: [])

    ~H"""
    <div
      data-part="empty-state"
      class={["flex flex-col items-center gap-2 px-4 py-8 text-center", @loop && @loop_cls, @class]}
      {@rest}
    >
      <span
        :if={@icon || @illustration != []}
        data-part="empty-state-disc"
        class={[
          "relative inline-grid size-12 flex-none place-items-center rounded-[28%] bg-(--c-soft) text-(--c-ink)",
          @disc
        ]}
      >
        {if @illustration == [], do: icon_for(@icon, "md"), else: render_slot(@illustration)}
      </span>
      <b data-part="empty-state-title">{@title}</b>
      <span
        :if={!blank?(@inner_block)}
        data-part="empty-state-text"
        class={["text-[13px] leading-[18px] text-muted", text_max(@text_width, nil)]}
      >{render_slot(@inner_block)}</span>
      {render_slot(@action)}
    </div>
    """
  end

  defp text_max(nil, default), do: default
  defp text_max("sm", _), do: "max-w-[320px]"
  defp text_max("md", _), do: "max-w-[480px]"
  defp text_max("lg", _), do: "max-w-[640px]"
  defp text_max("full", _), do: "max-w-none"

  defp blank?(slot), do: LedgerUI.Components.Modal.Support.blank?(slot)

  defp icon_for(nil, _size), do: nil

  defp icon_for(name, size) do
    assigns = %{name: name, size: size}
    ~H"<.icon name={@name} size={@size} />"
  end

  attr :variant, :string,
    default: "canvas",
    values: ["canvas", "card", "inline", "table", "plain", "tile"]

  attr :title, :string, required: true
  attr :kicker, :string, default: nil
  attr :icon, :string, default: nil
  attr :tone, :string, default: "default", values: ["default", "gradient", "positive"]
  attr :color, :string, default: "neutral", values: ["neutral", "success", "error"]
  attr :level, :integer, default: nil, values: [nil, 2, 3, 4]

  attr :loop, :boolean,
    default: false,
    doc: "The canvas loop (`mo-stg`): it fades in, stays, leaves, forever."

  attr :text_width, :string,
    default: nil,
    values: [nil, "sm", "md", "lg", "full"],
    doc:
      "The widest the reason gets: `sm` 320px, `md` 480px, `lg` 640px, `full` the whole area. Default: 320px in `canvas`, 44ch in `tile`, no limit in `card` and `table`. Not for `inline` and `plain`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :action, doc: "The next step."
  slot :actions, doc: "Alias of `:action` (used when `:action` is empty)."
  slot :illustration, doc: "Replaces the icon."
  slot :inner_block, doc: "The reason it is empty."

  @doc "Same as `empty_state/1` (same attributes and slots), under the name the design vitrine uses."
  def empty_state_card(assigns), do: empty_state(assigns)

  attr :text, :string, required: true
  attr :icon, :string, default: nil
  attr :color, :string, default: "neutral", values: ~w(neutral success error)

  attr :loop, :boolean,
    default: false,
    doc: "The canvas loop (`mo-stg`): it fades in, stays, leaves, forever."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :action, doc: "The next step."

  @doc """
  The one-line empty state inside a panel or a table cell: an icon and a sentence, in a dashed box
  with no background (13/18px text, 8px gap).

      <.inline_empty icon="inbox" text="No comments yet" />
  """
  def inline_empty(assigns) do
    changed0 = assigns.__changed__
    assigns = assigns |> assign(:ink, @inline_ink[assigns.color]) |> assign(:loop_cls, @loop)
    assigns = settle(assigns, changed0, ink: [:color], loop_cls: [])

    ~H"""
    <div
      data-part="empty-state"
      class={[
        "flex flex-wrap items-center gap-2 rounded-md border border-dashed border-line-strong p-3 text-[13px] leading-[18px]",
        @ink,
        @loop && @loop_cls,
        @class
      ]}
      {@rest}
    >
      {icon_for(@icon, "md")}{@text}{render_slot(@action)}
    </div>
    """
  end
end
