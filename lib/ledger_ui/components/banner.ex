defmodule LedgerUI.Components.Banner do
  @moduledoc """
  Banner: a notice card at the top of a page that announces something new and offers one action.

      <.banner id="assistant-banner" dismissible>
        <b>Assistente</b> responde sobre pipeline e contatos. Tente
        <:example>“Quais negociações travaram esta semana?”</:example>
        <:action><.button size="sm">Perguntar</.button></:action>
      </.banner>

  A card with a 14px corner, a `border-line-strong` border and 8px of padding: the "Novo" chip (`badge`,
  accent tone, with the `icon`), the text (`text-muted`, a `<b>` is `text-ink` weight 500), an optional
  `:example` in a neutral chip (`bg-tray`, `text-ink`), the `:action` slot (a small button) on the right
  and the close button. `badge={nil}` hides the chip, `icon={nil}` the icon.

  `dismissible` draws the close button: it runs `on_dismiss` (an event name or a `JS` command) or, with
  only an `id`, hides the banner in the browser (`JS.hide`). Saving that the person closed it is the
  app's job (a cookie, a column).

  It is a page notice, not the connection state (`connection_banner/1`) nor the "viewing as" bar
  (`impersonation_banner/1`), and not an inline `alert/1`.
  """
  use LedgerUI.Component

  attr :id, :string, default: nil, doc: "Required by the browser-only dismissal."
  attr :badge, :any, default: :default, doc: "The text of the chip; `nil` hides it."
  attr :icon, :any, default: "sparkles", doc: "The icon of the chip; `nil` for none."
  attr :dismissible, :boolean, default: false
  attr :on_dismiss, :any, default: nil, doc: "Event name or `%JS{}` run by the close button."
  attr :target, :any, default: nil, doc: "`phx-target` of `on_dismiss`."
  attr :close_label, :string, default: nil
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true
  slot :example, doc: "A sample of what to type or click, in a neutral chip."
  slot :action, doc: "The action, on the right."

  def banner(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, [badge: "banner.new"], :default)
    assigns = LedgerUI.I18n.texts(assigns, close_label: "common.close")

    ~H"""
    <div
      id={@id}
      data-part="banner"
      role="note"
      class={[
        "flex items-center gap-2.5 rounded-lg border border-line-strong bg-panel py-2 pr-2 pl-2.5 text-[13.5px] text-muted [&_b]:font-medium [&_b]:text-ink",
        @class
      ]}
      {@rest}
    >
      <span
        :if={@badge}
        data-part="banner-badge"
        class="inline-flex h-6 flex-none items-center gap-1 rounded-[7px] bg-accent-soft px-2 text-[12.5px] leading-none font-medium text-accent-content [&_svg]:size-3"
      >
        <.icon :if={@icon} name={@icon} />{@badge}
      </span>
      <span data-part="banner-text">{render_slot(@inner_block)}</span>
      <span
        :for={e <- @example}
        data-part="banner-example"
        class="inline-flex h-6 items-center rounded-[7px] bg-tray px-2 text-[12.5px] text-ink"
      >{render_slot(e)}</span>
      <span class="min-w-0 flex-1"></span>
      <span :if={@action != []} data-part="banner-action" class="inline-flex items-center gap-2">
        {render_slot(@action)}
      </span>
      <button
        :if={@dismissible}
        type="button"
        data-part="banner-close"
        aria-label={@close_label}
        phx-click={dismiss(@on_dismiss, @id)}
        phx-target={@target}
        class="grid size-8 flex-none cursor-pointer place-items-center rounded-sm border-0 bg-transparent p-0 text-muted outline-none hover:bg-hover hover:text-ink focus-visible:shadow-focus-control"
      >
        <.icon name="x" size="md" />
      </button>
    </div>
    """
  end

  defp dismiss(nil, nil), do: nil
  defp dismiss(nil, id), do: JS.hide(to: "#" <> id)
  defp dismiss(on_dismiss, _id), do: on_dismiss
end
