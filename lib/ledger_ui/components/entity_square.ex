defmodule LedgerUI.Components.EntitySquare do
  @moduledoc """
  Entity square: the 20px square that stands for a company, an account or a space.

      <.entity_square>N</.entity_square>
      <.entity_square tone="blue" icon="building" />
      <.entity_square tone="orange">SG</.entity_square>

  A 20x20 box with a 5px corner. Neutral, it is ink at 5.5% with the text (the initials, 10px / 600) in ink
  at 70%: it is what the company column of a list uses. With a `tone` (`blue`, `green`, `yellow`, `orange`,
  `violet`, `cyan`, `red`, `gray`) it is the solid tone with white text and a white 11px `icon`: it is the
  account square of the `sidebar` (`format="card"`). Decoration: it has no role; put the name next to it.
  """
  use LedgerUI.Component

  @tones ~w(blue green yellow orange violet cyan red gray)

  @base "inline-grid size-5 flex-none place-items-center rounded-[5px] text-[10px] leading-none font-semibold [&_svg]:size-[11px]"

  @tone_classes %{
    "blue" => "bg-tone-blue-solid text-white [&_svg]:size-[11px]! [&_svg]:text-white!",
    "green" => "bg-tone-green-solid text-white [&_svg]:size-[11px]! [&_svg]:text-white!",
    "yellow" => "bg-tone-yellow-solid text-white [&_svg]:size-[11px]! [&_svg]:text-white!",
    "orange" => "bg-tone-orange-solid text-white [&_svg]:size-[11px]! [&_svg]:text-white!",
    "violet" => "bg-tone-violet-solid text-white [&_svg]:size-[11px]! [&_svg]:text-white!",
    "cyan" => "bg-tone-cyan-solid text-white [&_svg]:size-[11px]! [&_svg]:text-white!",
    "red" => "bg-tone-red-solid text-white [&_svg]:size-[11px]! [&_svg]:text-white!",
    "gray" => "bg-tone-gray-solid text-white [&_svg]:size-[11px]! [&_svg]:text-white!"
  }

  attr :tone, :string, default: nil, values: [nil | @tones], doc: "`nil`: the neutral square."

  attr :icon, :string,
    default: nil,
    doc: "A kit icon, drawn at 11px; the inner block is the text."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "The initials (one or two letters)."

  def entity_square(assigns) do
    ~H"""
    <span data-part="entity-square" class={[square_class(@tone), @class]} {@rest}>
      <.icon :if={@icon} name={@icon} />{render_slot(@inner_block)}
    </span>
    """
  end

  defp square_class(nil), do: cx([@base, "bg-ink/[5.5%] text-ink/70"])
  defp square_class(tone), do: cx([@base, @tone_classes[tone]])
end
