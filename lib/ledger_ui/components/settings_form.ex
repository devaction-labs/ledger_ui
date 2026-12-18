defmodule LedgerUI.Components.SettingsForm do
  @moduledoc """
  Settings form: a settings page in one card, as rows of a label on the left and its control on the right.

      <.settings_form title="Aparência" on_cancel="cancel" phx-submit="save">
        <:row label="Logo da empresa" help="Atualize o logo da empresa.">
          <.button variant="outline" size="sm">Substituir logo</.button>
        </:row>
        <:row label="Sidebar transparente" help="Deixa a sidebar do desktop transparente.">
          <.switch name="transparent" checked />
        </:row>
      </.settings_form>

  A `<form>` in a card (`bg-panel`, 18px corner, `border-line-strong`, 24px of padding): the title
  (20px, weight 600) with an optional `:actions` slot beside it, then the rows. A row is a grid of
  300px for the label (weight 500, the `help` under it in 13px `text-muted`) and the rest for the
  control (`:row` is a slot with `label` and `help` attributes, its body is the control), a 22px
  padding and a `border-line` divider. Under 768px the row is one column.

  The footer is "Cancel" and "Save changes" (right-aligned, `sm` buttons; the second submits the form).
  `on_cancel` is the event or `JS` command of Cancel; without it the Cancel button is not drawn.
  The `:footer` slot replaces both buttons, and `footer={false}` removes the footer.

  Use it with `brand_swatches/1`, `theme_cards/1`, `switch/1` and `select/1` as the controls.
  """
  use LedgerUI.Component

  import LedgerUI.Components.Button, only: [button: 1]

  attr :title, :string, default: nil
  attr :footer, :boolean, default: true, doc: "`false` draws no footer at all."
  attr :cancel_label, :string, default: nil
  attr :save_label, :string, default: nil
  attr :on_cancel, :any, default: nil, doc: "Event name or `%JS{}` of the Cancel button."
  attr :target, :any, default: nil, doc: "`phx-target` of `on_cancel`."
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(action method novalidate)
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."

  slot :actions, doc: "Beside the title (a ghost icon button)."
  slot :footer_actions, doc: "Replaces the Cancel and Save buttons."

  slot :row, required: true do
    attr :label, :string, required: true
    attr :help, :string
    attr :class, :any
  end

  def settings_form(assigns) do
    assigns =
      I18n.texts(assigns,
        cancel_label: "common.cancel",
        save_label: "settings_form.save"
      )

    ~H"""
    <form
      data-part="settings-form"
      class={[
        "flex flex-col rounded-xl border border-line-strong bg-panel p-6",
        @class
      ]}
      {@rest}
    >
      <div
        :if={@title || @actions != []}
        data-part="settings-form-header"
        class="flex items-center justify-between pb-2.5"
      >
        <h2 class="m-0 text-xl leading-7 font-semibold">{@title}</h2>
        {render_slot(@actions)}
      </div>
      <div
        :for={r <- @row}
        data-part="settings-row"
        class={[
          "grid grid-cols-[300px_1fr] items-start gap-6 border-b border-line py-[22px] max-md:grid-cols-1 max-md:gap-3",
          r[:class]
        ]}
      >
        <div data-part="settings-row-label" class="flex min-w-0 flex-col gap-0.5">
          <b class="text-sm leading-5 font-medium text-ink">{r.label}</b>
          <span :if={r[:help]} class="text-[13px] leading-[18px] text-muted">{r.help}</span>
        </div>
        <div data-part="settings-row-control" class="min-w-0">{render_slot(r)}</div>
      </div>
      <div
        :if={@footer}
        data-part="settings-form-footer"
        class="flex items-center justify-end gap-3 pt-5"
      >
        <%= if @footer_actions != [] do %>
          {render_slot(@footer_actions)}
        <% else %>
          <.button
            :if={@on_cancel}
            type="button"
            variant="outline"
            size="sm"
            phx-click={@on_cancel}
            phx-target={@target}
          >
            {@cancel_label}
          </.button>
          <.button type="submit" size="sm">{@save_label}</.button>
        <% end %>
      </div>
    </form>
    """
  end
end
