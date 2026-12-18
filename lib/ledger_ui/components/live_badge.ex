defmodule LedgerUI.Components.LiveBadge do
  @moduledoc """
  Live badge: the small red tag with a pulsing dot that says a page or a block is live.

      <.live_badge />
      <.live_badge label="On air" />
      <.live_badge tone="green" pulse={false} />

  A 24px box with an 8px corner, the soft face of a tone (`red` by default: `bg-tone-red-bg` and
  `text-tone-red-fg`), 12.5px text and a 6px dot in the solid colour of the tone. The dot pulses
  (`animate-pulse`, only without `prefers-reduced-motion`) unless `pulse={false}`. The text is
  "Live" / "Ao vivo" (`LedgerUI.I18n`); `label` or the inner block replace it. It is a plain
  `<span>`: it has no state of its own, the page decides when to show it.
  """
  use LedgerUI.Component

  attr :label, :string, default: nil, doc: "The text; default from `LedgerUI.I18n` (\"Live\")."

  attr :tone, :string,
    default: "red",
    values: LedgerUI.Tones.names(),
    doc: "One of the eight tones."

  attr :pulse, :boolean, default: true, doc: "Pulses the dot."
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "Replaces the text."

  def live_badge(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, label: "live_badge.label")

    ~H"""
    <span
      data-part="live-badge"
      class={[
        "inline-flex h-6 flex-none items-center gap-1.5 rounded-sm px-1.5 text-[12.5px] leading-none font-normal whitespace-nowrap",
        LedgerUI.Tones.face(@tone),
        @class
      ]}
      {@rest}
    >
      <i
        data-part="live-badge-dot"
        aria-hidden="true"
        class={[
          "size-1.5 rounded-full",
          LedgerUI.Tones.dot(@tone),
          @pulse && "motion-safe:animate-pulse"
        ]}
      ></i>{if @inner_block == [], do: @label, else: render_slot(@inner_block)}
    </span>
    """
  end
end
