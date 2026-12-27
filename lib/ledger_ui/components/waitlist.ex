defmodule LedgerUI.Components.Waitlist do
  @moduledoc """
  Waitlist: the side panel of the booking calendar, with counted tabs and one card per person.

      <.waitlist
        id="wl"
        tabs={[
          %{id: "waiting", label: "Esperando", count: 4},
          %{id: "expired", label: "Expirados", count: 2},
          %{id: "booked", label: "Reservados"}
        ]}
        active="waiting"
        on_tab="wl_tab"
        on_book="wl_book"
        items={[
          %{
            id: 1,
            name: "Zara Malik",
            contact: "(75) 98822-3123 · zara@fikri.studio",
            window: "19 sáb · 12:45 → 13:45",
            detail: "Zumba · 1 h"
          }
        ]}
      >
        <:action><.button size="sm">Adicionar</.button></:action>
        <:toolbar><.input name="q" placeholder="Buscar" size="sm" /></:toolbar>
      </.waitlist>

  The header is the title ("Waitlist" / "Lista de espera", 18px 600; `title` replaces it) and the
  `:action` slot; `:toolbar` is a free row under it (search, sort). The tabs are an underline
  `tablist` of 36px; the active one carries its `:count` in a black box, the others in a small sunken
  one; `on_tab` gets `phx-value-tab`. `items` is the list of the active tab: a card (12px corner,
  `line-strong` border, 12px padding) with the name and an avatar, the `:contact` line in muted, the
  `:window` and the `:detail` lines with an icon, and the "Book" button (`on_book` gets
  `phx-value-id`; `book_label` replaces the text). The `:item_actions` slot adds buttons after it and
  receives the item. Without items the `empty` text is shown.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.{Avatar, Button}

  attr :id, :string, required: true
  attr :title, :string, default: nil, doc: "The heading; default from `LedgerUI.I18n`."

  attr :tabs, :list,
    default: [],
    doc: "Maps with `:id`, `:label` and optionally `:count`."

  attr :active, :string, default: nil, doc: "The `:id` of the active tab."

  attr :items, :list,
    default: [],
    doc:
      "Maps with `:name` and optionally `:id`, `:contact`, `:window`, `:detail`, `:tone`, `:initials`."

  attr :on_tab, :any, default: nil, doc: "An event name or `JS` command for a tab."
  attr :on_book, :any, default: nil, doc: "An event name or `JS` command for \"Book\"."
  attr :target, :any, default: nil, doc: "`phx-target` of the events."
  attr :book_label, :string, default: nil
  attr :empty, :string, default: nil
  attr :label, :string, default: nil, doc: "Accessible name of the tabs."
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :action, doc: "Next to the title (an \"Add\" button)."
  slot :toolbar, doc: "A row under the title (search, sort)."
  slot :item_actions, doc: "Buttons after \"Book\"; receives the item."

  def waitlist(assigns) do
    assigns =
      LedgerUI.I18n.texts(assigns,
        title: "waitlist.title",
        book_label: "waitlist.book",
        empty: "waitlist.empty",
        label: "waitlist.label"
      )

    ~H"""
    <section id={@id} data-part="waitlist" class={["flex flex-col gap-3", @class]} {@rest}>
      <div class="flex items-center justify-between gap-2">
        <h3 class="m-0 text-[18px] leading-6 font-semibold">{@title}</h3>
        {render_slot(@action)}
      </div>
      <div :if={@toolbar != []} class="flex items-center gap-2">{render_slot(@toolbar)}</div>
      <div
        :if={@tabs != []}
        role="tablist"
        aria-label={@label}
        class="flex h-9 items-center gap-[18px] border-b border-line-strong"
      >
        <button
          :for={t <- @tabs}
          type="button"
          role="tab"
          data-part="waitlist-tab"
          aria-selected={to_string(t.id == @active)}
          phx-click={@on_tab}
          phx-target={@target}
          phx-value-tab={t.id}
          class={[
            "relative flex h-9 cursor-pointer items-center gap-[7px] border-0 bg-transparent p-0 text-[13px] font-medium transition-colors duration-150 outline-none focus-visible:shadow-focus-control",
            if(t.id == @active,
              do:
                "text-ink after:absolute after:inset-x-0 after:-bottom-px after:h-0.5 after:rounded-[1px] after:bg-ink after:content-['']",
              else: "text-muted hover:text-ink"
            )
          ]}
        >
          {t.label}
          <span
            :if={t[:count]}
            class={[
              "inline-grid place-items-center tabular-nums",
              if(t.id == @active,
                do: "h-6 min-w-6 rounded-sm bg-inverse px-1.5 text-[12.5px] text-on-inverse",
                else: "h-5 min-w-5 rounded-xs bg-sunken px-[5px] text-[11.5px] text-ink"
              )
            ]}
          >{t.count}</span>
        </button>
      </div>
      <p :if={@items == []} class="m-0 py-6 text-center text-[13px] text-muted">{@empty}</p>
      <article
        :for={item <- @items}
        data-part="waitlist-item"
        class="flex flex-col gap-2 rounded-[12px] border border-line-strong p-3 text-[13px]"
      >
        <div class="flex items-center justify-between gap-2 text-sm font-medium">
          <span class="min-w-0 truncate">{item.name}</span>
          <Avatar.avatar name={item.name} initials={item[:initials]} tone={item[:tone]} size="sm" />
        </div>
        <div :if={item[:contact]} class="text-[12.5px] text-muted">{item[:contact]}</div>
        <div :if={item[:window]} class="flex items-center gap-1.5">
          <span class="inline-grid flex-none text-muted [&_svg]:size-3.5"><.icon name="calendar" /></span>{item[
            :window
          ]}
        </div>
        <div :if={item[:detail]} class="flex items-center gap-1.5">
          <span class="inline-grid flex-none text-muted [&_svg]:size-3.5"><.icon name="clock" /></span>{item[
            :detail
          ]}
        </div>
        <div class="flex items-center gap-1.5">
          <Button.button
            size="sm"
            phx-click={@on_book}
            phx-target={@target}
            phx-value-id={item[:id]}
          >{@book_label}</Button.button>
          {render_slot(@item_actions, item)}
        </div>
      </article>
    </section>
    """
  end
end
