defmodule LedgerUI.Components.BrandSwatches do
  @moduledoc """
  Brand swatches: the color picker of an appearance page, a row of round swatches and a field for a custom hex.

      <.brand_swatches
        name="brand"
        value="#4062e0"
        colors={~w(#0a0a0a #a37bfa #4711bb #4062e0 #05a0c6 #00a1a3 #11c27b)}
      />

  Native radio inputs (`name`, one per color), so the choice needs no JavaScript and reaches the form
  as `brand=#4062e0`. A swatch is 26px and round; the chosen one has a 2px gap and a 2px ring in
  `accent-500` (`peer-checked`). `colors` takes CSS colors (they are data of the app, the brand colors
  of its customers) or `%{value, label}` maps; the label is the accessible name (the color itself
  without it).

  With `custom` (default) the line "Custom color:" follows: a `# FFFFFF` field of 32px (`name` +
  `_custom`) and a round preview of `value` (the chosen color, so a form with `phx-change` keeps it in
  step). What a typed hex means (it wins over the swatches, or it only fills in the preview) is the app's decision.
  """
  use LedgerUI.Component

  attr :name, :string,
    required: true,
    doc: "The radio group name; the custom field is `name <> \"_custom\"`."

  attr :colors, :list, required: true
  attr :value, :string, default: nil, doc: "The chosen color (one of `colors`, or a custom hex)."
  attr :custom, :boolean, default: true, doc: "Draws the custom hex field and the preview."
  attr :custom_label, :string, default: nil
  attr :hex_label, :string, default: nil, doc: "Accessible name of the hex field."
  attr :class, :any, default: nil
  attr :rest, :global
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."

  def brand_swatches(assigns) do
    assigns =
      I18n.texts(assigns,
        custom_label: "brand_swatches.custom",
        hex_label: "brand_swatches.hex"
      )

    ~H"""
    <div data-part="brand-swatches" class={["flex flex-col gap-3", @class]} {@rest}>
      <div role="radiogroup" class="flex flex-wrap gap-2.5">
        <label :for={c <- @colors} class="relative cursor-pointer">
          <input
            type="radio"
            name={@name}
            value={color_value(c)}
            checked={same?(color_value(c), @value)}
            aria-label={color_label(c)}
            class="peer sr-only"
          />
          <span
            data-part="brand-swatch"
            class="block size-[26px] rounded-full peer-checked:shadow-[0_0_0_2px_var(--lu-bg-panel),0_0_0_4px_var(--lu-accent-500)] peer-focus-visible:shadow-[0_0_0_2px_var(--lu-bg-panel),0_0_0_4px_var(--lu-focus-ring)]"
            style={"background:#{color_value(c)}"}
          ></span>
        </label>
      </div>
      <div
        :if={@custom}
        data-part="brand-swatches-custom"
        class="flex flex-wrap items-center gap-3 text-[13px] text-muted"
      >
        <label for={@name <> "_custom"}>{@custom_label}</label>
        <span class="flex h-8 min-w-30 items-center gap-2 rounded-md border border-line-strong bg-panel px-2.5 text-[13.5px] focus-within:border-focus-ring focus-within:shadow-focus-control">
          <span class="text-subtle" aria-hidden="true">#</span>
          <input
            id={@name <> "_custom"}
            type="text"
            name={@name <> "_custom"}
            value={hex(@value)}
            maxlength="6"
            autocomplete="off"
            aria-label={@hex_label}
            class="w-full min-w-0 border-0 bg-transparent p-0 uppercase text-ink outline-none"
          />
        </span>
        <i
          :if={@value}
          data-part="brand-swatches-preview"
          class="inline-block size-[30px] rounded-full shadow-[0_0_0_2px_var(--lu-bg-panel),0_0_0_4px_var(--lu-accent-500)]"
          style={"background:#{@value}"}
        ></i>
      </div>
    </div>
    """
  end

  defp color_value(%{value: v}), do: v
  defp color_value(v) when is_binary(v), do: v

  defp color_label(%{label: l}), do: l
  defp color_label(v) when is_binary(v), do: v

  defp same?(a, b) when is_binary(a) and is_binary(b),
    do: String.downcase(a) == String.downcase(b)

  defp same?(_, _), do: false

  defp hex(nil), do: nil
  defp hex("#" <> h), do: h
  defp hex(h), do: h
end
