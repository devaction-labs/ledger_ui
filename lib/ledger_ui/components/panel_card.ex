defmodule LedgerUI.Components.PanelCard do
  @moduledoc """
  Panel card: the card of a column of the record page of a contact ("Informações de contato", "Sobre",
  "Empresa"), a title and the pairs of label and value, that the person can put in another order.

      <.panel_column id="left" group="contact" event="reorder_cards">
        <.panel_card id="contact-info" title="Informações de contato" handle>
          <.panel_field label="E-mail">michael@ekstrom.dev</.panel_field>
          <.panel_field label="Telefone">
            <span>+1 (555) 234-5678 <.tag as="span" tone="blue" variant="soft">Trabalho</.tag></span>
          </.panel_field>
        </.panel_card>
        <.panel_card id="about" title="Sobre" handle>...</.panel_card>
      </.panel_column>

  `panel_card/1` is a 14px corner card with a `line-strong` border, 16px of padding and 12px between
  its parts. The title is 15/600; `handle` draws the grip (a 14px `grip` in `text-subtle`) before it, the
  only place the card is dragged by; `:actions` goes at the end of the header (a count, a link
  icon). `panel_field/1` is a label (12.5px, `text-muted`) over its value (13.5px).

  Reordering is `panel_column/1`, a list under the hook `LedgerUI.Sortable` (the same as `kanban/1`): the
  cards are its items (`data-id` is the card `id`), the grips are the `data-handle`. Dropping a card pushes
  `event` with `%{"id" => card_id, "from" => column_id, "to" => column_id, "index" => n}` to `target`, and
  the render of the server is the new order. With `local` the column also moves the card by itself
  (a demo, or a column the server does not render again). Columns with the same `group` exchange cards.
  Escape cancels a drag. It also works with the keyboard: the grip is focusable (`role="button"`), and
  with it focused ↑/↓ move the card one place in its column and ←/→ to the neighbour column of the
  same `group`, pushing the same event; the column has an `aria-live` region that says the new position
  (`moved_label`) and the focus stays on the grip. With `local` the hook also moves the card.
  """
  use LedgerUI.Component

  # ---------------------------------------------------------------------------
  # panel_column
  # ---------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :group, :string, default: nil, doc: "Columns with the same group exchange cards."
  attr :event, :string, default: nil, doc: "The event pushed when a card is dropped."
  attr :target, :any, default: nil
  attr :disabled, :boolean, default: false, doc: "Nothing is dragged."

  attr :local, :boolean,
    default: false,
    doc: "The column moves the dropped card itself, besides pushing `event`."

  attr :moved_label, :string,
    default: nil,
    doc:
      "What the live region says after a card moves with the keyboard (`%{n}` and `%{total}`). Default from `LedgerUI.I18n`."

  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "`panel_card/1`s with an `id`."

  def panel_column(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, moved_label: "panel_card.moved")

    ~H"""
    <div
      id={@id}
      data-part="panel-column"
      data-list={@id}
      data-group={@group}
      data-event={@event}
      data-handle="[data-part=panel-card-handle]"
      data-disabled={@disabled && "true"}
      data-lu-local={@local && "true"}
      data-lu-moved={@moved_label}
      phx-hook="LedgerUI.Sortable"
      phx-target={@target}
      class={[
        "flex min-w-0 flex-col gap-3 data-[disabled=true]:pointer-events-none data-[over]:-outline-offset-2 data-[over]:outline-2 data-[over]:outline-dashed data-[over]:outline-accent-500",
        @class
      ]}
      {@rest}
    >
      {render_slot(@inner_block)}
      <div
        id={@id <> "-live"}
        data-part="panel-column-live"
        class="sr-only"
        role="status"
        aria-live="polite"
        phx-update="ignore"
      >
      </div>
    </div>
    """
  end

  # ---------------------------------------------------------------------------
  # panel_card
  # ---------------------------------------------------------------------------

  attr :id, :string, default: nil, doc: "Needed to reorder (it is the `data-id` of the item)."
  attr :title, :string, default: nil
  attr :handle, :boolean, default: false, doc: "Draws the grip the card is dragged by."
  attr :handle_label, :string, default: nil, doc: "Default from `LedgerUI.I18n`."
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :actions, doc: "At the end of the header: a count, an icon."
  slot :inner_block, required: true

  def panel_card(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, handle_label: "panel_card.reorder")

    ~H"""
    <section
      id={@id}
      data-id={@id}
      data-part="panel-card"
      class={[
        "flex flex-col gap-3 rounded-lg border border-line-strong bg-panel p-4 data-[dragging]:opacity-50",
        @class
      ]}
      {@rest}
    >
      <div :if={@title || @handle || @actions != []} class="flex items-center gap-2">
        <span
          :if={@handle}
          data-part="panel-card-handle"
          role="button"
          tabindex="0"
          aria-label={@handle_label}
          aria-keyshortcuts="ArrowUp ArrowDown ArrowLeft ArrowRight"
          class="inline-grid flex-none cursor-grab touch-none place-items-center rounded-xs text-subtle outline-none focus-visible:shadow-focus-control active:cursor-grabbing"
        >
          <.icon name="grip" size="sm" />
        </span>
        <h3 :if={@title} class="m-0 text-[15px] leading-5 font-semibold text-ink">{@title}</h3>
        <div :if={@actions != []} class="ml-auto flex items-center gap-2 text-[13px] text-muted">
          {render_slot(@actions)}
        </div>
      </div>
      {render_slot(@inner_block)}
    </section>
    """
  end

  attr :label, :string, required: true
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The value."

  def panel_field(assigns) do
    ~H"""
    <div
      data-part="panel-field"
      class={["flex flex-col gap-[3px] text-[13.5px] text-ink", @class]}
      {@rest}
    >
      <span class="text-[12.5px] text-muted">{@label}</span>
      {render_slot(@inner_block)}
    </div>
    """
  end
end
