defmodule LedgerUI.Components.FilterChips do
  @moduledoc """
  Filter chips: the row of small toggles that narrows a list or a table (a label, an owner, a status).

      <.filter_chips id="task-filters">
        <:chip icon="filter" label="Filtros" active />
        <:chip icon="tag" active on_click="toggle_filter" value="label">Rótulo</:chip>
        <:chip icon="users" on_click="toggle_filter" value="owner">Responsável</:chip>
        <:chip icon="plus" label="Adicionar filtro" on_click="add_filter" />
      </.filter_chips>

  A `role="group"` row with 6px between the chips. A chip is a 26px button with a 8px corner, 9px of
  padding, a `border-line-strong` border, `bg-panel`, 12.5px `ink-2` text and a 13px `muted` icon; the
  `active` one is `bg-tray` with no border and `ink` text, and sets `aria-pressed`. A chip with no text
  (icon only) needs its `label`, which becomes the `aria-label`. `on_click` is an event name or a `JS`
  command and `value` goes to `phx-value-value`. Without `on_click` the chip is a plain `<span>` (the
  state is shown, not toggled).

  It is not `filter_chip/1` (singular): that one is a 32px field with its label inside and a control (input, select,
  date, `filter_menu`) in it, one chip per filter.

  It is the filter bar of `task_table`/`data_table` blocks, not the `filter_menu/1` (the menu that
  builds the filter) and not a `tag` (a value, not a control).
  """
  use LedgerUI.Component

  alias LedgerUI.I18n

  @chip "inline-flex h-[26px] flex-none items-center gap-1.5 rounded-sm border px-[9px] text-[12.5px] leading-none whitespace-nowrap [&_svg]:size-[13px] [&_svg]:text-muted"
  @off "border-line-strong bg-panel text-ink-2"
  @on "border-transparent bg-tray text-ink"
  @live "cursor-pointer outline-none focus-visible:shadow-focus-control"

  attr :id, :string, default: nil

  attr :label, :string,
    default: nil,
    doc: "`aria-label` of the group; default from `LedgerUI.I18n`."

  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :chip, required: true do
    attr :icon, :string, doc: "A kit icon, drawn at 13px."
    attr :active, :boolean, doc: "The chip is on: `bg-tray`, `ink`, `aria-pressed`."
    attr :label, :string, doc: "Accessible name; needed when the chip has no text."
    attr :on_click, :any, doc: "Event name or `%JS{}`; without it the chip is not a button."
    attr :value, :string, doc: "Sent as `phx-value-value`."
    attr :target, :any, doc: "`phx-target` of `on_click`."
    attr :class, :any
  end

  def filter_chips(assigns) do
    assigns = I18n.texts(assigns, label: "filter_chips.label")

    ~H"""
    <div
      id={@id}
      data-part="filter-chips"
      role="group"
      aria-label={@label}
      class={["flex flex-wrap items-center gap-1.5", @class]}
      {@rest}
    >
      <%= for c <- @chip do %>
        <button
          :if={c[:on_click]}
          type="button"
          data-part="filter-chip"
          data-active={c[:active] || nil}
          aria-pressed={to_string(c[:active] == true)}
          aria-label={c[:label]}
          phx-click={c[:on_click]}
          phx-value-value={c[:value]}
          phx-target={c[:target]}
          class={[chip_class(c[:active], true), c[:class]]}
        >
          <.icon :if={c[:icon]} name={c.icon} />{c[:inner_block] && render_slot(c)}
        </button>
        <span
          :if={!c[:on_click]}
          data-part="filter-chip"
          data-active={c[:active] || nil}
          aria-label={c[:label]}
          role={c[:label] && "img"}
          class={[chip_class(c[:active], false), c[:class]]}
        >
          <.icon :if={c[:icon]} name={c.icon} />{c[:inner_block] && render_slot(c)}
        </span>
      <% end %>
    </div>
    """
  end

  defp chip_class(active, button?),
    do: cx([@chip, if(active, do: @on, else: @off), button? && @live])
end
