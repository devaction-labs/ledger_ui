defmodule LedgerUI.Components.GroupChip do
  @moduledoc """
  Group chip: the label that opens a group of rows of a list (a status, a stage, a week).

      <.group_chip tone="blue" icon="check-circle" count={4}>Em revisão</.group_chip>

      <.group_chip tone="yellow" icon="pin" count={2}>
        Fixadas
        <:action><.icon name="plus" size="sm" /></:action>
      </.group_chip>

  A 32px chip with a 9px corner: the 15px icon and the label in the tone (`tone-*-solid` at 25% fill, `tone-*-fg`
  text, 14/500, 8px at the start and 14px at the end), then a `counter/1` and, when given, the `:action` slot in `text-muted` (a button that
  adds an item to the group). `tone` is one of the eight tones; `spaced` (default) adds the 14px above
  and 4px below the canvas puts around it in a list. Put the chip before the `data_list/1` of its rows.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Counter

  @tones ~w(blue green yellow orange violet cyan red gray)

  @tone_classes %{
    "blue" => "bg-tone-blue-solid/25 text-tone-blue-fg",
    "green" => "bg-tone-green-solid/25 text-tone-green-fg",
    "yellow" => "bg-tone-yellow-solid/25 text-tone-yellow-fg",
    "orange" => "bg-tone-orange-solid/25 text-tone-orange-fg",
    "violet" => "bg-tone-violet-solid/25 text-tone-violet-fg",
    "cyan" => "bg-tone-cyan-solid/25 text-tone-cyan-fg",
    "red" => "bg-tone-red-solid/25 text-tone-red-fg",
    "gray" => "bg-tone-gray-solid/25 text-tone-gray-fg"
  }

  attr :tone, :string, default: "gray", values: @tones
  attr :icon, :string, default: nil, doc: "A kit icon, drawn at 15px."
  attr :count, :any, default: nil, doc: "Shown in a `counter/1` after the label."
  attr :spaced, :boolean, default: true, doc: "The margin the canvas gives the chip in a list."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true
  slot :action, doc: "After the counter, in `text-muted`."

  def group_chip(assigns) do
    ~H"""
    <div
      data-part="group-chip"
      class={["inline-flex items-center gap-2", @spaced && "mt-3.5 mb-1", @class]}
      {@rest}
    >
      <span
        data-part="group-chip-label"
        class={[
          "inline-flex h-8 items-center gap-2 rounded-[9px] pr-3.5 pl-2 text-sm [&_svg]:size-[15px] leading-5 font-medium",
          tone_class(@tone)
        ]}
      >
        <.icon :if={@icon} name={@icon} />{render_slot(@inner_block)}
      </span>
      <Counter.counter :if={@count != nil} value={@count} />
      <span :if={@action != []} data-part="group-chip-action" class="inline-flex text-muted">
        {render_slot(@action)}
      </span>
    </div>
    """
  end

  defp tone_class(tone), do: @tone_classes[tone]
end
