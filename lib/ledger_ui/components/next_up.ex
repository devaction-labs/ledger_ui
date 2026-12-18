defmodule LedgerUI.Components.NextUp do
  @moduledoc """
  Next up: the card that lists what comes next on the calendar of a person.

      <.next_up items={[
        %{title: "Demo do sprint 22", meta: "Hoje · 15:00", tag: "em 2 h", tone: "blue"},
        %{title: "Crítica de design com a Signetum", meta: "Qui 12 nov · 10:30"},
        %{title: "Standup", meta: "Dias úteis · 9:30", icon: "clock"}
      ]} />

  A card (14px corner, 16px padding, `line-strong` border, no shadow) with the title ("Up next" /
  "A seguir", `title` replaces it) and one row per item: a 32px box with an icon (`icon`, the
  calendar by default), the item `:title` in 500, the `:meta` line in `text-muted` 12.5px and, at the
  end, an optional `:tag` (a `tag/1` in the item `:tone`, blue by default). An item may carry
  `:href` or `:navigate` to turn the row into a link; without those keys the row is a plain list item.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Tag

  attr :title, :string, default: nil, doc: "The heading; default from `LedgerUI.I18n`."

  attr :items, :list,
    required: true,
    doc:
      "Maps with `:title` and optionally `:meta`, `:tag`, `:tone`, `:icon`, `:href`, `:navigate`."

  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global

  def next_up(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, title: "next_up.title")

    ~H"""
    <section
      data-part="next-up"
      class={["flex flex-col gap-3 rounded-lg border border-line-strong bg-panel p-4", @class]}
      {@rest}
    >
      <h3 class="m-0 text-[15px] leading-5 font-semibold">{@title}</h3>
      <ul class="m-0 flex list-none flex-col gap-1 p-0">
        <li :for={item <- @items} data-part="next-up-item">
          <.row item={item} />
        </li>
      </ul>
    </section>
    """
  end

  attr :item, :map, required: true

  defp row(%{item: %{href: _}} = assigns), do: link_row(assigns)
  defp row(%{item: %{navigate: _}} = assigns), do: link_row(assigns)
  defp row(assigns), do: plain_row(assigns)

  defp link_row(assigns) do
    ~H"""
    <.link
      href={@item[:href]}
      navigate={@item[:navigate]}
      class="flex items-center gap-3 rounded-sm py-1 text-ink no-underline outline-none focus-visible:shadow-focus-control"
    >
      <.row_body item={@item} />
    </.link>
    """
  end

  defp plain_row(assigns) do
    ~H"""
    <div class="flex items-center gap-3 py-1">
      <.row_body item={@item} />
    </div>
    """
  end

  attr :item, :map, required: true

  defp row_body(assigns) do
    ~H"""
    <span
      aria-hidden="true"
      class="grid size-8 flex-none place-items-center rounded-sm border border-line-strong/70 bg-panel text-ink [&_svg]:size-4"
    ><.icon name={@item[:icon] || "calendar"} /></span>
    <span class="min-w-0 flex-1">
      <b class="block truncate text-[13.5px] leading-5 font-medium">{@item.title}</b>
      <small :if={@item[:meta]} class="block text-[12.5px] leading-4 text-muted">{@item[:meta]}</small>
    </span>
    <Tag.tag :if={@item[:tag]} as="span" tone={@item[:tone] || "blue"}>{@item[:tag]}</Tag.tag>
    """
  end
end
