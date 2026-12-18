defmodule LedgerUI.Components.NoteCard do
  @moduledoc """
  Note card: one entry of the list of notes (title, date, excerpt, tags and numbers).

      <.note_card title="Reunião do time de produto" date="8 set" selected done={2} total={4} comments={1}
        excerpt="Esta pauta mensal de progresso segue estes itens:" navigate={~p"/notes/12"}>
        <:tags>
          <.tag canvas size="sm">Semanal</.tag>
          <.tag canvas size="sm">Produto</.tag>
        </:tags>
        <:owner><.avatar name="Fernando Pinto" size="22" /></:owner>
      </.note_card>

  A card of 10px corner and `px-3 py-2.5`, 6px between its lines, with no border: `selected` paints it
  `bg-selected` (and sets `aria-current`). The title line has the `icon` (`file` by default, `pin` for
  a pinned note), the title (14/500) and the `date` (12.5px, muted); then the `excerpt` (13px muted) and
  a footer with the `:tags`, and on the right the checklist count (`done`/`total` with a check icon),
  `comments` and the `:owner`. With `href`, `navigate` or `patch` the card is a link, otherwise a `<div>`.
  It is made for `split_view/1`.
  """
  use LedgerUI.Component

  attr :title, :string, required: true
  attr :date, :string, default: nil
  attr :excerpt, :string, default: nil
  attr :icon, :string, default: "file"
  attr :selected, :boolean, default: false
  attr :done, :integer, default: nil, doc: "Checklist items done; needs `total`."
  attr :total, :integer, default: nil, doc: "Checklist items."
  attr :comments, :integer, default: nil
  attr :href, :string, default: nil
  attr :navigate, :string, default: nil
  attr :patch, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :tags
  slot :owner

  def note_card(assigns) do
    ~H"""
    <.link
      :if={@href || @navigate || @patch}
      href={@href}
      navigate={@navigate}
      patch={@patch}
      data-part="note-card"
      aria-current={@selected && "true"}
      class={[
        card_class(@selected),
        "no-underline outline-none focus-visible:shadow-focus-control",
        @class
      ]}
      {@rest}
    >
      {note_body(assigns)}
    </.link>
    <div
      :if={!(@href || @navigate || @patch)}
      data-part="note-card"
      aria-current={@selected && "true"}
      class={[card_class(@selected), @class]}
      {@rest}
    >
      {note_body(assigns)}
    </div>
    """
  end

  defp card_class(selected) do
    cx([
      "mr-3 flex flex-col gap-1.5 rounded-md px-3 py-2.5 text-ink",
      selected && "bg-selected",
      !selected && "hover:bg-hover"
    ])
  end

  defp note_body(assigns) do
    ~H"""
    <span
      data-part="note-card-title"
      class="flex items-center justify-between text-sm leading-5 font-medium"
    >
      <.icon name={@icon} size="md" class="flex-none text-muted" />
      <span class="mr-auto ml-1.5 min-w-0 flex-1 truncate">{@title}</span>
      <small :if={@date} class="flex-none text-[12.5px] font-normal text-muted">{@date}</small>
    </span>
    <span :if={@excerpt} data-part="note-card-excerpt" class="text-[13px] leading-5 text-muted">
      {@excerpt}
    </span>
    <span
      :if={@tags != [] or @owner != [] or @total != nil or @comments != nil}
      data-part="note-card-footer"
      class="flex items-center gap-1.5 text-[12.5px] text-muted"
    >
      {render_slot(@tags)}
      <span class="ml-auto flex items-center gap-2">
        <span :if={@total != nil} class="inline-flex items-center gap-[3px] tabular-nums">
          <.icon name="check-circle" size="sm" />{@done || 0}/{@total}
        </span>
        <span :if={@comments != nil} class="inline-flex items-center gap-[3px] tabular-nums">
          <.icon name="message" size="sm" />{@comments}
        </span>
        {render_slot(@owner)}
      </span>
    </span>
    """
  end
end
