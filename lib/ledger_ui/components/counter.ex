defmodule LedgerUI.Components.Counter do
  @moduledoc """
  Counter: the small box that shows how many items a title, a group or a menu entry holds.

      <.counter>{length(@tasks)}</.counter>
      <.counter value={248} />

  A 24px box (it grows with the number), 8px corner, ink at 6% (`bg-ink/6`), 12.5px `text-muted`, tabular
  figures. It is the counter of `section_header/1`, `group_chip/1` and the sidebar of the Panelo
  direction. The text is the `value` attr or the inner block (the block wins). It is a plain
  `<span>`: an app that needs to announce a change wraps it in its own `aria-live` region.
  """
  use LedgerUI.Component

  attr :value, :any, default: nil, doc: "What is shown when there is no inner block."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  def counter(assigns) do
    ~H"""
    <span
      data-part="counter"
      class={[
        "inline-grid h-6 min-w-6 flex-none place-items-center rounded-sm bg-ink/6 px-1.5 text-[12.5px] leading-none font-normal text-muted tabular-nums",
        @class
      ]}
      {@rest}
    >{if @inner_block == [], do: @value, else: render_slot(@inner_block)}</span>
    """
  end
end
