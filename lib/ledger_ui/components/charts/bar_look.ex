defmodule LedgerUI.Components.BarLook do
  @moduledoc false
  # The finish shared by the bars (`progress`, `progress_stack`, `segment_bar`, `bar_chart`): the still hatch, the
  # marker at the end of the fill and the framed track. Both marks are pseudo-elements, so they lie over any fill
  # (a colour or the brand gradient) without a second background.

  @hatch "relative isolate before:absolute before:inset-0 before:-z-1 before:rounded-[inherit] before:content-[''] " <>
           "before:bg-[repeating-linear-gradient(135deg,var(--hx)_0_4px,transparent_4px_9px)]"

  @stripes %{
    # a strong colour or the gradient
    fill: "[--hx:rgba(255,255,255,.2)]",
    # a fill that is white in one of the themes: the stripes take the colour of the text over it
    on: "[--hx:color-mix(in_oklab,var(--c-on)_22%,transparent)]",
    # a grey fill
    quiet: "[--hx:color-mix(in_oklab,var(--lu-bg-panel)_50%,transparent)]"
  }

  @mark "relative after:absolute after:rounded-[2px] after:bg-white after:shadow-[0_0_0_1px_rgba(0,0,0,.14)] after:content-['']"

  @framed "rounded-full bg-panel p-[3px] inset-ring inset-ring-line-strong"

  # `kind`: `:fill`, `:on` or `:quiet`
  def hatch(kind), do: [@hatch, @stripes[kind]]

  # the marker of a horizontal bar: at its right end
  def marker, do: [@mark, "min-w-3 after:inset-y-[22%] after:right-[5px] after:w-[3px]"]

  # the marker of a column: at its top
  def marker_top,
    do: [
      @mark,
      "after:top-2 after:left-1/2 after:h-1 after:w-3 after:max-w-[60%] after:-translate-x-1/2"
    ]

  def framed, do: @framed
end
