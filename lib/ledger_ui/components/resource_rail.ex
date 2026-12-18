defmodule LedgerUI.Components.ResourceRail do
  @moduledoc """
  Resource rail: the 44px card of icons of the "rail + panel" sidebar, the `icon_rail` of the Panelo board.

      <div class="flex items-start gap-2">
        <.resource_rail label="Navegação">
          <:logo><.icon name="layers" size="base" /></:logo>
          <:item icon="grid" label="Recursos" active navigate={~p"/recursos"} />
          <:item icon="users" label="Contatos" navigate={~p"/contatos"} />
          <:bottom><.icon_button icon="settings" label="Configurações" /></:bottom>
        </.resource_rail>
        <.resource_panel title="Recursos">...</.resource_panel>
      </div>

  A `<nav>` card: 44px wide, `bg-panel`, 14px corner, `border-line-strong`, 6px of padding and 4px between the
  buttons. A button is 32x32 (radius 8, 16px icon in `ink-2`; the active one is `ink` at 8% with `aria-current`). The
  `:logo` slot is the first button (18px icon); `:bottom` is pinned to the end (a settings button, the avatar). The panel
  beside it is `resource_panel/1`; leave it out to get the "hidden panel" state.

  It is not `rail/1` (the 48px rail of the shell, with previews and groups, no card): this one is the card of the
  sidebar board and does not collapse. The shell alias `icon_rail/1` of `main_sidebar/1` already owns that name, so this
  one is `resource_rail/1`.
  """
  use LedgerUI.Component

  attr :label, :string, default: nil, doc: "`aria-label` of the `<nav>`."
  attr :class, :any, default: nil
  attr :rest, :global
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."

  slot :logo, doc: "The first button, the mark of the product."
  slot :bottom, doc: "Pinned to the bottom: settings, the avatar."

  slot :item, required: true do
    attr :icon, :string, required: true
    attr :label, :string, required: true, doc: "Accessible name and tooltip."
    attr :active, :boolean
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :on_click, :any
  end

  def resource_rail(assigns) do
    assigns = I18n.texts(assigns, label: "resource_rail.label")

    ~H"""
    <nav
      data-part="resource-rail"
      aria-label={@label}
      class={[
        "flex min-h-40 w-11 flex-none flex-col items-center gap-1 rounded-lg border border-line-strong bg-panel p-1.5",
        @class
      ]}
      {@rest}
    >
      <span
        :if={@logo != []}
        data-part="resource-rail-logo"
        class="grid size-8 place-items-center rounded-sm text-ink"
      >
        {render_slot(@logo)}
      </span>
      <%= for i <- @item do %>
        <.link
          :if={i[:href] || i[:navigate] || i[:patch]}
          href={i[:href]}
          navigate={i[:navigate]}
          patch={i[:patch]}
          data-part="resource-rail-item"
          aria-label={i.label}
          title={i.label}
          aria-current={i[:active] && "page"}
          class={btn(i[:active])}
        >
          <.icon name={i.icon} size="md" />
        </.link>
        <button
          :if={!(i[:href] || i[:navigate] || i[:patch])}
          type="button"
          data-part="resource-rail-item"
          aria-label={i.label}
          title={i.label}
          aria-current={i[:active] && "page"}
          phx-click={i[:on_click]}
          class={[btn(i[:active]), "cursor-pointer border-0 bg-transparent p-0"]}
        >
          <.icon name={i.icon} size="md" />
        </button>
      <% end %>
      <div
        :if={@bottom != []}
        data-part="resource-rail-bottom"
        class="mt-auto flex flex-col items-center gap-1 pt-2"
      >
        {render_slot(@bottom)}
      </div>
    </nav>
    """
  end

  defp btn(active?) do
    cx([
      "relative grid size-8 place-items-center rounded-sm text-ink-2 no-underline outline-none hover:bg-hover focus-visible:shadow-focus-control",
      active? && "bg-ink/8 text-ink"
    ])
  end
end
