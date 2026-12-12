defmodule LedgerUI.Components.GlowText do
  @moduledoc """
  Text with a living gradient: the colors drift across the letters. Styled only with Tailwind
  utilities (a gradient clipped to the text, moved by the `mo-glowtx` keyframes).

      <.glow_text as="h1">Signetum</.glow_text>
      <.glow_text tone="warm">New</.glow_text>

  `default` runs from the ink through the accent and the assistant violet; `warm` through amber and
  rose. Size it with `style` or a `text-*` class on the call.
  """
  use LedgerUI.Component

  @base "bg-[length:250%_100%] bg-clip-text font-semibold tracking-[-.03em] text-transparent " <>
          "animate-[mo-glowtx_4s_linear_infinite]"

  @tones %{
    "default" =>
      "bg-[linear-gradient(90deg,var(--lu-ink)_0%,var(--lu-accent-500)_30%,var(--lu-aura-2)_50%,var(--lu-accent-500)_70%,var(--lu-ink)_100%)]",
    "warm" =>
      "bg-[linear-gradient(90deg,var(--lu-ink)_0%,#e8b04a_30%,#e57487_50%,#e8b04a_70%,var(--lu-ink)_100%)]"
  }

  attr :tone, :string, default: "default", values: ~w(default warm)
  attr :as, :string, default: "span", values: ~w(span h1 h2 h3 p div)
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "Renders the gradient text. `as` is the HTML tag."
  def glow_text(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :classes, [@base, @tones[assigns.tone], assigns.class])
    assigns = settle(assigns, changed0, classes: [:tone, :class])

    glow_tag(assigns)
  end

  # One clause per tag (guide, rule 6): a new content does not resend the tag and the class.

  defp glow_tag(%{as: "span"} = assigns) do
    ~H"""
    <span class={@classes} data-part="glow-text" {@rest}>
      {render_slot(@inner_block)}
    </span>
    """
  end

  defp glow_tag(%{as: "h1"} = assigns) do
    ~H"""
    <h1 class={@classes} data-part="glow-text" {@rest}>
      {render_slot(@inner_block)}
    </h1>
    """
  end

  defp glow_tag(%{as: "h2"} = assigns) do
    ~H"""
    <h2 class={@classes} data-part="glow-text" {@rest}>
      {render_slot(@inner_block)}
    </h2>
    """
  end

  defp glow_tag(%{as: "h3"} = assigns) do
    ~H"""
    <h3 class={@classes} data-part="glow-text" {@rest}>
      {render_slot(@inner_block)}
    </h3>
    """
  end

  defp glow_tag(%{as: "p"} = assigns) do
    ~H"""
    <p class={@classes} data-part="glow-text" {@rest}>
      {render_slot(@inner_block)}
    </p>
    """
  end

  defp glow_tag(%{as: "div"} = assigns) do
    ~H"""
    <div class={@classes} data-part="glow-text" {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end
end
