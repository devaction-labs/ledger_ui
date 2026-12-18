defmodule LedgerUI.Components.NoteDocument do
  @moduledoc """
  Note document: the open note of a split view: title, a grid of facts, the text and a checklist.

      <.note_document
        title="Reunião do time de produto"
        items={[
          %{id: "intro", label: "Introdução", done: true},
          %{id: "riscos", label: "Riscos do trimestre", done: false}
        ]}
        on_toggle="toggle_item"
      >
        <:meta label="Autor"><.avatar name="Fernando Pinto" size="22" />Fernando Pinto</:meta>
        <:meta label="Atualizada">8 set, 16:25</:meta>
        Esta pauta mensal de progresso segue estes itens.
      </.note_document>

  A column with 40px above and 64px at the sides, 12px between its parts, text in 15/26. The `title` is an
  `<h1>` of 28/34, weight 600. The `:meta` slots make the facts grid (a 120px muted label and the value,
  `border-line` above and below, 12px between lines; `label` is required). The inner block is the body.
  `items` (`%{id, label, done}`) draws the checklist: a header with the `checklist_label` (default
  "Checklist") and the count `done/total`, and one `checkbox/1` per item, struck through and muted when
  done. `on_toggle` is the event of a click on an item (`phx-value-id` is the item id; `target` its
  `phx-target`); without it the boxes are read-only (`disabled`).
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Checkbox

  attr :title, :string, required: true
  attr :items, :list, default: [], doc: "`%{id, label, done}`; empty draws no checklist."
  attr :checklist_label, :string, default: nil
  attr :on_toggle, :any, default: nil
  attr :target, :any, default: nil
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  slot :meta do
    attr :label, :string, required: true
  end

  def note_document(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, checklist_label: "note_document.checklist")

    ~H"""
    <div
      data-part="note-document"
      class={["flex flex-col gap-3 px-16 pt-10 text-[15px] leading-[26px] text-ink", @class]}
      {@rest}
    >
      <h1 class="m-0 mb-2.5 text-[28px] leading-[34px] font-semibold tracking-[-.025em]">{@title}</h1>
      <dl
        :if={@meta != []}
        data-part="note-document-meta"
        class="m-0 grid grid-cols-[120px_1fr] gap-y-3 border-y border-line py-3.5 text-sm leading-5"
      >
        <%= for m <- @meta do %>
          <dt class="text-muted">{m.label}</dt>
          <dd class="m-0 flex items-center gap-2">{render_slot(m)}</dd>
        <% end %>
      </dl>
      <div :if={@inner_block != []} data-part="note-document-body" class="mt-2">
        {render_slot(@inner_block)}
      </div>
      <div
        :if={@items != []}
        data-part="note-document-checklist"
        class="flex flex-col gap-2 text-sm leading-5"
      >
        <div class="flex justify-between text-[13px] text-muted">
          <span>{@checklist_label}</span><span class="tabular-nums">{done_count(@items)}/{length(
            @items
          )}</span>
        </div>
        <Checkbox.checkbox
          :for={item <- @items}
          checked={item.done}
          hidden_input={false}
          disabled={@on_toggle == nil}
          label_class={item.done && "text-muted line-through"}
          phx-click={@on_toggle}
          phx-target={@target}
          phx-value-id={item.id}
        >
          {item.label}
        </Checkbox.checkbox>
      </div>
    </div>
    """
  end

  defp done_count(items), do: Enum.count(items, & &1.done)
end
