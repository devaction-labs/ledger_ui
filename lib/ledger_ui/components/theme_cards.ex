defmodule LedgerUI.Components.ThemeCards do
  @moduledoc """
  Theme cards: the "Interface theme" of an appearance page, 190px cards with a thumbnail of the app and the name under it.

      <.theme_cards name="theme" value="system" label="Tema da interface">
        <:option value="system" label="Preferência do sistema" />
        <:option value="light" label="Claro" theme="light" />
        <:option value="dark" label="Escuro" theme="dark" />
      </.theme_cards>

  Radio inputs (`name`, one per `:option`), so the choice needs no JavaScript. The card is 190px, radius 12,
  with a `border-line-strong` border and 6px inside; the thumbnail is 104px high (a sidebar block and a content block on
  `bg-tray`). The chosen card has an `accent-500` border (1px + 1px ring) and a round blue check at its corner.

  `theme` of an option draws the thumbnail in that mode (`light`, `dark`) whatever the page is in; without it the
  thumbnail follows the page (use it for "System", or for options that are not themes, like the density of a table).
  For the palette (the colors of the brand) see `theme_picker/1`; for the dark mode switch, `theme_switch/1`.
  """
  use LedgerUI.Component

  attr :name, :string, required: true
  attr :value, :string, default: nil, doc: "The chosen option."
  attr :label, :string, default: nil, doc: "Accessible name of the group."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :option, required: true do
    attr :value, :string, required: true
    attr :label, :string, required: true
    attr :theme, :string, doc: "`light` or `dark`: the mode of the thumbnail."
    attr :disabled, :boolean
  end

  def theme_cards(assigns) do
    ~H"""
    <div
      data-part="theme-cards"
      role="radiogroup"
      aria-label={@label}
      class={["flex flex-wrap items-start gap-3.5", @class]}
      {@rest}
    >
      <label
        :for={o <- @option}
        data-part="theme-card"
        class="group/card block w-[190px] cursor-pointer has-[:disabled]:cursor-not-allowed has-[:disabled]:opacity-50"
      >
        <input
          type="radio"
          name={@name}
          value={o.value}
          checked={o.value == @value}
          disabled={o[:disabled]}
          class="sr-only"
        />
        <span class="relative block rounded-[12px] border border-line-strong p-1.5 group-has-[:checked]/card:border-accent-500 group-has-[:checked]/card:shadow-[0_0_0_1px_var(--lu-accent-500)] group-has-[:focus-visible]/card:shadow-focus-control">
          <span
            data-part="theme-card-thumb"
            data-theme={o[:theme]}
            class="flex h-[104px] gap-1.5 rounded-sm bg-tray p-2"
          >
            <i class="block h-full w-[34px] rounded-[3px] bg-line-strong"></i>
            <i class="block h-full flex-1 rounded-[3px] bg-line-strong"></i>
          </span>
          <span
            data-part="theme-card-check"
            aria-hidden="true"
            class="absolute bottom-2.5 left-2.5 hidden size-[18px] place-items-center rounded-full bg-accent-500 text-white group-has-[:checked]/card:grid [&>svg]:size-2.5"
          >
            <.icon name="check" />
          </span>
        </span>
        <span class="mt-1.5 block pl-1 text-[13px]">{o.label}</span>
      </label>
    </div>
    """
  end
end
