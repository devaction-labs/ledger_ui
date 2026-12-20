defmodule LedgerUI.Components.FieldBox.ChipClass do
  @moduledoc false

  # The computation behind `FieldBox.chip_class/2` (its own module so the table can be built at compile time).
  def build(size, shape) do
    radius =
      cond do
        shape == "pill" -> "rounded-full"
        size == "lg" -> "rounded-[9px]"
        true -> "rounded-sm"
      end

    # whatever radius `Chip.chip_class/3` (or /4) brings is dropped: the field decides the radius
    tokens =
      LedgerUI.Components.Chip.chip_class(nil, false, "sm")
      |> List.flatten()
      |> Enum.filter(&is_binary/1)
      |> Enum.flat_map(&String.split/1)
      |> Enum.reject(&String.starts_with?(&1, "rounded"))

    [Enum.join(tokens, " "), radius, size == "lg" && shape != "pill" && "midone:rounded-sm"]
  end
end

defmodule LedgerUI.Components.FieldBox do
  @moduledoc false
  # The look of a text-field box (`Input`'s) for the controls that draw their own box: the
  # select trigger, the tags field, the phone field. One utility per CSS property; `display`
  # and a free height are the two things `Input` does not offer.

  # height, horizontal padding, radius
  @sizes %{
    "xs" => {"h-7", "px-2", "rounded-[8px]"},
    "sm" => {"h-8", "px-2.5", "rounded-[8px]"},
    "compact" => {"h-[38px]", "px-3", "rounded-md"},
    "md" => {"h-9", "px-3", "rounded-md"},
    "lg" => {"h-10", "px-3", "rounded-[12px]"},
    "canvas" => {"h-9", "px-3", "rounded-md"}
  }

  @min_heights %{
    "xs" => "min-h-7",
    "sm" => "min-h-8",
    "compact" => "min-h-[38px]",
    "md" => "min-h-9",
    "lg" => "min-h-10",
    "canvas" => "min-h-9"
  }

  @doc """
  Class list of the box.

  Options: `:display` (`"flex"` or `"inline-flex"`), `:gap` (a `gap-*` class), `:free_height` (a box that grows with
  its content: a minimum height and a vertical padding instead of a fixed height).

  `:invalid` (`:self` or `:within`): the error look is not picked by `state` but by the `aria-invalid="true"` of
  the element (`:self`: the box carries it) or of one inside it (`:within`), through static `aria-invalid:` /
  `has-aria-invalid:` variants. The class list then no longer depends on the errors, so it is not sent again when
  they come or go; `state == "error"` is ignored (the attribute is what paints). The variants come after the
  hover and focus utilities in the CSS and are at least as specific, so the error look wins in every state.
  """
  def classes(variant, size, shape, state, disabled, opts \\ []) do
    {h, px, r} = @sizes[size || "md"]
    free? = Keyword.get(opts, :free_height, false)
    invalid = Keyword.get(opts, :invalid)
    state = if invalid && state == "error", do: nil, else: state

    [
      Keyword.get(opts, :display, "flex"),
      "min-w-0 items-center border transition-[border-color,box-shadow] duration-150",
      Keyword.get(opts, :gap, "gap-2"),
      if(free?, do: [@min_heights[size || "md"], "py-[5px]"], else: h),
      if(shape == "pill", do: "rounded-full", else: r),
      cond do
        shape == "pill" -> "px-4"
        free? -> "px-2"
        variant == "plain" -> "pr-3 pl-0.5"
        true -> px
      end,
      colors(variant, state, disabled),
      focus(variant, state),
      disabled && "cursor-not-allowed",
      invalid && invalid_classes(invalid, variant, state),
      midone_classes(variant, size || "md", shape, state, invalid, free?)
    ]
  end

  @doc false
  # The look of the box under `data-palette="midone"` (every class is a `midone:` variant, so the
  # default HTML is the same for whoever does not use the palette): the template's heights (sm 32 / md 36 / lg 40px), the control radius (10px) also in
  # the `lg` and `canvas` sizes, the template's 3px ring (ink 18%) instead of the halo, the resting
  # `shadow-xs` and, on error, the same ring in `neg` at 20%. `invalid` is `nil`, `:self` or `:within`.
  def midone_classes(variant, size, shape, state, invalid, free? \\ false) do
    ok = "midone:focus-within:shadow-[0_0_0_3px_var(--lu-focus-ring)]"

    bad =
      "midone:focus-within:shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-neg)_20%,transparent)]"

    radius =
      cond do
        shape == "pill" -> nil
        size in ["lg", "canvas"] -> "midone:rounded-md"
        true -> nil
      end

    ring =
      cond do
        variant == "plain" ->
          nil

        invalid == :within ->
          [
            "midone:focus-within:not-has-aria-invalid:shadow-[0_0_0_3px_var(--lu-focus-ring)]",
            "midone:has-aria-invalid:focus-within:shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-neg)_20%,transparent)]"
          ]

        invalid == :self ->
          [
            "midone:focus-within:not-aria-invalid:shadow-[0_0_0_3px_var(--lu-focus-ring)]",
            "midone:aria-invalid:focus-within:shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-neg)_20%,transparent)]"
          ]

        state == "error" ->
          bad

        true ->
          ok
      end

    rest = if variant == "plain", do: nil, else: "midone:not-focus-within:shadow-xs"
    [radius, ring, rest, midone_height(size, free?)]
  end

  # the template's heights (sm 32 / md 36 / lg 40px; Input has no xl) under midone
  defp midone_height("xs", free?), do: if(free?, do: "midone:min-h-7", else: "midone:h-7")
  defp midone_height("sm", free?), do: if(free?, do: "midone:min-h-8", else: "midone:h-8")

  defp midone_height(s, free?) when s in ["md", "compact"],
    do: if(free?, do: "midone:min-h-9", else: "midone:h-9")

  defp midone_height("lg", free?), do: if(free?, do: "midone:min-h-10", else: "midone:h-10")
  defp midone_height(_, _), do: nil

  @doc false
  # The error look as variants of `aria-invalid` (`:self`) or of an `aria-invalid` inside (`:within`):
  # border, the red halo on focus (not on the `plain` variant, which has no ring) and, for the outlined
  # box with no state, the border that the hover and the focus would paint. Written out in full (not built from
  # pieces) so that the Tailwind scan sees every class.
  def invalid_classes(:self, variant, state), do: invalid(:self, variant, state)
  def invalid_classes(:within, variant, state), do: invalid(:within, variant, state)

  defp invalid(:self, "plain", _), do: "aria-invalid:border-neg"

  defp invalid(:self, "outlined", nil),
    do: [
      "aria-invalid:border-neg aria-invalid:focus-within:border-neg aria-invalid:not-focus-within:hover:border-neg",
      "aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"
    ]

  defp invalid(:self, _, _),
    do: "aria-invalid:border-neg aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"

  defp invalid(:within, "plain", _), do: "has-aria-invalid:border-neg"

  defp invalid(:within, "outlined", nil),
    do: [
      "has-aria-invalid:border-neg has-aria-invalid:focus-within:border-neg has-aria-invalid:not-focus-within:hover:border-neg",
      "has-aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"
    ]

  defp invalid(:within, _, _),
    do:
      "has-aria-invalid:border-neg has-aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"

  @doc """
  The chip drawn inside a field, concentric to it: `rounded-sm` (8px) in a `rounded` field
  (`rounded-[9px]` in a `lg` one, r14) and `rounded-full` in a `pill` field. The chip inherits the shape
  of the field; it is never a fixed pill.
  """
  # (size, shape) takes ~8 values and the result is constant: built once at compile time.
  @chip_classes (for size <- ~w(xs sm compact md lg canvas),
                     shape <- ~w(rounded pill),
                     into: %{} do
                   {{size, shape}, LedgerUI.Components.FieldBox.ChipClass.build(size, shape)}
                 end)

  def chip_class(size, shape) do
    case @chip_classes do
      %{{^size, ^shape} => cls} -> cls
      _ -> LedgerUI.Components.FieldBox.ChipClass.build(size, shape)
    end
  end

  defp colors(variant, state, disabled) do
    bg =
      cond do
        variant == "plain" -> "bg-transparent"
        variant == "filled" or disabled -> "bg-sunken"
        true -> "bg-panel"
      end

    border =
      cond do
        state == "error" ->
          "border-neg"

        state == "success" ->
          "border-pos"

        variant == "outlined" ->
          "border-line-strong not-focus-within:hover:border-[color-mix(in_oklab,var(--lu-line-strong)_60%,var(--lu-muted))]"

        true ->
          "border-transparent"
      end

    [bg, border, if(disabled, do: "text-muted", else: "text-ink")]
  end

  defp focus("plain", _state), do: "focus-within:shadow-none"

  defp focus(variant, state) do
    ring =
      if state == "error",
        do: "focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]",
        else: "focus-within:shadow-[0_0_0_3px_var(--lu-focus)]"

    [ring, (variant == "outlined" and state == nil) && "focus-within:border-focus-ring"]
  end

  @doc "The bare `<input>` (or `<select>`) inside a box."
  def control_class,
    do: "h-full min-w-0 flex-1 appearance-none border-0 bg-transparent p-0 text-sm outline-0"
end
