defmodule LedgerUI.Tones do
  @moduledoc """
  The eight tones of the Panelo direction (`blue green yellow orange violet cyan red gray`), shared by
  `Tag`, `Badge` and `Avatar`. Each tone has a background, a border, a text and a solid colour
  (`bg-tone-*-bg`, `border-tone-*-bd`, `text-tone-*-fg`, `bg-tone-*-solid`; see the tokens
  `--lu-tone-*` of the stylesheet).

  The class lists are written out in full (not built from pieces) so the Tailwind scan sees every class.
  `legacy/1` maps the older semantic names (`pos`, `neg`, `warn`, `info`, `accent`, `neutral`...) to the
  nearest tone.
  """

  @names ~w(blue green yellow orange violet cyan red gray)

  # soft: the tone's background and text (no border, as the Panelo tag)
  @soft %{
    "blue" => "border-transparent bg-tone-blue-bg text-tone-blue-fg",
    "green" => "border-transparent bg-tone-green-bg text-tone-green-fg",
    "yellow" => "border-transparent bg-tone-yellow-bg text-tone-yellow-fg",
    "orange" => "border-transparent bg-tone-orange-bg text-tone-orange-fg",
    "violet" => "border-transparent bg-tone-violet-bg text-tone-violet-fg",
    "cyan" => "border-transparent bg-tone-cyan-bg text-tone-cyan-fg",
    "red" => "border-transparent bg-tone-red-bg text-tone-red-fg",
    "gray" => "border-transparent bg-tone-gray-bg text-tone-gray-fg"
  }

  # outline: the `line-strong` border and the tone's text on the panel
  @outline %{
    "blue" => "border-line-strong bg-panel text-tone-blue-fg",
    "green" => "border-line-strong bg-panel text-tone-green-fg",
    "yellow" => "border-line-strong bg-panel text-tone-yellow-fg",
    "orange" => "border-line-strong bg-panel text-tone-orange-fg",
    "violet" => "border-line-strong bg-panel text-tone-violet-fg",
    "cyan" => "border-line-strong bg-panel text-tone-cyan-fg",
    "red" => "border-line-strong bg-panel text-tone-red-fg",
    "gray" => "border-line-strong bg-panel text-tone-gray-fg"
  }

  # solid: the tone's solid colour
  @solid %{
    "blue" => "border-transparent bg-tone-blue-solid text-on-inverse",
    "green" => "border-transparent bg-tone-green-solid text-on-inverse",
    "yellow" => "border-transparent bg-tone-yellow-solid text-on-inverse",
    "orange" => "border-transparent bg-tone-orange-solid text-on-inverse",
    "violet" => "border-transparent bg-tone-violet-solid text-on-inverse",
    "cyan" => "border-transparent bg-tone-cyan-solid text-on-inverse",
    "red" => "border-transparent bg-tone-red-solid text-on-inverse",
    "gray" => "border-transparent bg-tone-gray-solid text-on-inverse"
  }

  # face: background and text (no border), for avatars
  @face %{
    "blue" => "bg-tone-blue-bg text-tone-blue-fg",
    "green" => "bg-tone-green-bg text-tone-green-fg",
    "yellow" => "bg-tone-yellow-bg text-tone-yellow-fg",
    "orange" => "bg-tone-orange-bg text-tone-orange-fg",
    "violet" => "bg-tone-violet-bg text-tone-violet-fg",
    "cyan" => "bg-tone-cyan-bg text-tone-cyan-fg",
    "red" => "bg-tone-red-bg text-tone-red-fg",
    "gray" => "bg-tone-gray-bg text-tone-gray-fg"
  }

  # dot: the solid colour
  @dot %{
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid"
  }

  @legacy %{
    "pos" => "green",
    "success" => "green",
    "ok" => "green",
    "neg" => "red",
    "error" => "red",
    "danger" => "red",
    "err" => "red",
    "warn" => "yellow",
    "warning" => "yellow",
    "info" => "blue",
    "acc" => "blue",
    "accent" => "blue",
    "primary" => "blue",
    "secondary" => "violet",
    "neutral" => "gray",
    "muted" => "gray",
    "default" => "gray"
  }

  @doc "The eight tone names."
  def names, do: @names

  @doc "`true` when `tone` is one of the eight tones."
  def tone?(tone), do: tone in @names

  @doc "The tone for one of the eight names or an older semantic one (`pos`, `neg`, `warn`...); `nil` otherwise."
  def legacy(tone) when tone in @names, do: tone
  def legacy(tone), do: @legacy[tone]

  @doc "Soft look (border, background, text) of a tone."
  def soft(tone), do: Map.fetch!(@soft, tone)

  @doc "Outline look of a tone."
  def outline(tone), do: Map.fetch!(@outline, tone)

  @doc "Solid look of a tone."
  def solid(tone), do: Map.fetch!(@solid, tone)

  @doc "Background and text of a tone (the avatar face)."
  def face(tone), do: Map.fetch!(@face, tone)

  @doc "The dot colour of a tone."
  def dot(tone), do: Map.fetch!(@dot, tone)

  @doc "A tone picked by the name (the same for the same name); `gray` without one."
  def auto(nil), do: "gray"
  def auto(name), do: Enum.at(@names, :erlang.phash2(name, length(@names)))
end
