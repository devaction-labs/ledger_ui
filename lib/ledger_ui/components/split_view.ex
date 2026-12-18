defmodule LedgerUI.Components.SplitView do
  @moduledoc """
  Split view: a list on the left, a divider and the open document on the right (the Notas screen).

      <.split_view list_label="Notas">
        <:list>
          <.note_card title="Reunião do time de produto" date="8 set" selected>...</.note_card>
        </:list>
        <:bar>Fixada</:bar>
        <.note_document title="Reunião do time de produto">...</.note_document>
      </.split_view>

  A three-column grid: the `:list` pane (420px, `list_width` `320`, `360`, `420` or `480`; padding 24px
  on the left and vertical, rows 14px apart), a 1px `bg-line` divider and the detail pane (padding
  24px). The detail is the inner block, with the context bar above it when `:bar` is given: 48px,
  13px `text-muted`, `border-line` underneath, run to the edges of the pane. The panes are
  `min-w-0` so a long title truncates instead of widening the grid. The grid fills the height of its
  container (`min-h-0`): give the container a height and put `overflow-y-auto` on the pane classes
  (`list_class`, `detail_class`) to scroll each one apart.

  The list is a `<section>` named by `list_label`; the detail is an `<article>`. Below 768px only the
  detail shows when `detail_only` is set (the app sets it when a note is open), and only the list
  otherwise; the app decides which one is open with `patch`.
  """
  use LedgerUI.Component

  @widths %{
    "320" => "grid-cols-[320px_1px_minmax(0,1fr)]",
    "360" => "grid-cols-[360px_1px_minmax(0,1fr)]",
    "420" => "grid-cols-[420px_1px_minmax(0,1fr)]",
    "480" => "grid-cols-[480px_1px_minmax(0,1fr)]"
  }

  attr :list_width, :string, default: "420", values: ~w(320 360 420 480)
  attr :list_label, :string, default: nil, doc: "Accessible name of the list pane."
  attr :detail_only, :boolean, default: false, doc: "Below 768px: show only the detail pane."
  attr :list_class, :any, default: nil
  attr :detail_class, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :list, required: true
  slot :bar, doc: "The context bar above the detail."
  slot :inner_block, required: true, doc: "The detail."

  def split_view(assigns) do
    ~H"""
    <div
      data-part="split-view"
      class={[
        "grid min-h-0 flex-1",
        width_class(@list_width),
        "max-md:grid-cols-1 max-md:[&>[data-part=split-view-divider]]:hidden",
        @class
      ]}
      {@rest}
    >
      <section
        data-part="split-view-list"
        aria-label={@list_label}
        class={[
          "flex min-w-0 flex-col gap-3.5 py-6 pl-6",
          @detail_only && "max-md:hidden",
          @list_class
        ]}
      >
        {render_slot(@list)}
      </section>
      <div data-part="split-view-divider" aria-hidden="true" class="bg-line"></div>
      <article
        data-part="split-view-detail"
        class={["flex min-w-0 flex-col px-6 pb-6", !@detail_only && "max-md:hidden", @detail_class]}
      >
        <div
          :if={@bar != []}
          data-part="split-view-bar"
          class="-mx-6 flex h-12 flex-none items-center gap-2 border-b border-line px-5 text-[13px] text-muted"
        >
          {render_slot(@bar)}
        </div>
        {render_slot(@inner_block)}
      </article>
    </div>
    """
  end

  defp width_class(width), do: @widths[width]
end
