defmodule LedgerUI.Components.ResourcePanel do
  @moduledoc """
  Resource panel: the card of navigation that sits beside an icon rail (or alone as a sidebar), made of items, children, section labels and a tree of spaces.

      <.resource_panel title="Recursos" aria-label="Recursos">
        <:item label="Tudo" icon="grid" active />
        <:item label="Contatos" icon="users" navigate={~p"/contatos"} />
        <:item kind="section" label="Coleções" on_search="search" on_add="new_collection" />
        <:item label="Objetivos Q3" icon="target" />
        <:footer><.upgrade_card title="Experimente a IA" action="Upgrade">Upgrade para uploads.</.upgrade_card></:footer>
      </.resource_panel>

  A `<nav>` card (`bg-panel`, 14px corner, `border-line-strong`, 8px of padding, 2px between rows, 250px wide;
  `width` changes it). The head is the `:header` slot (a `workspace_switcher/1`) or `title` with the `:actions` slot.
  The rows are one ordered slot, `:item`, with a `kind`:

    * `item` (default): 30px, radius 8, 13.5px weight 500 in `ink` at 75%; a 16px `icon`, or a colored 20px square
      (`tone`, a tone name, with the `icon` inside it in white: the root of a tree of spaces); `count` or `kbd` at the end
      (11.5px, `muted` at 70%); `active` is `ink` at 5% with `aria-current`.
    * `sub`: a child, 28px, `pl-[34px]`, weight 400, `ink` at 60%.
    * `section`: 11px, weight 500, uppercase with `.06em`, `muted` at 80%, a chevron at the start and, at the end, a search
      and a `+` button when `on_search` / `on_add` are given (an event name or a `JS` command).

  A row with `href`, `navigate` or `patch` is a link, one with `on_click` a button. The `:footer` slot is pinned to the
  bottom (`upgrade_card/1`, a dashed card) and so is an `:item` with `footer` ("Importar arquivos"); `:top` is the line
  under the head, for a search field. No emoji in the collections: an icon per type.
  The icon rail that goes beside it is `resource_rail/1`.
  """
  use LedgerUI.Component

  import LedgerUI.Components.Button, only: [button: 1]

  @tones ~w(blue green yellow orange violet cyan red gray)

  attr :title, :string, default: nil
  attr :width, :integer, default: nil, doc: "Width in px (default 250)."
  attr :label, :string, default: nil, doc: "`aria-label` of the `<nav>`."
  attr :class, :any, default: nil
  attr :rest, :global
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."

  slot :header, doc: "Replaces the title (a `workspace_switcher/1`)."
  slot :actions, doc: "At the end of the title."
  slot :top, doc: "Under the head: a search field."
  slot :footer, doc: "Pinned to the bottom."

  slot :item, required: true do
    attr :kind, :string, doc: "`item` (default), `sub` or `section`."
    attr :footer, :boolean, doc: "Pinned to the bottom, after the `:footer` slot."
    attr :label, :string, required: true
    attr :icon, :string
    attr :tone, :string, doc: "A colored square instead of the bare icon."
    attr :active, :boolean
    attr :count, :any
    attr :kbd, :string
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
    attr :on_click, :any
    attr :on_search, :any, doc: "`section`: the search button."
    attr :on_add, :any, doc: "`section`: the add button."
  end

  def resource_panel(assigns) do
    assigns = I18n.texts(assigns, label: "resource_panel.label")

    ~H"""
    <nav
      data-part="resource-panel"
      aria-label={@label}
      style={@width && "--lu-panel-w:#{@width}px"}
      class={[
        "flex w-(--lu-panel-w,250px) flex-col gap-0.5 rounded-lg border border-line-strong bg-panel p-2",
        @class
      ]}
      {@rest}
    >
      <%= if @header != [] do %>
        {render_slot(@header)}
      <% else %>
        <div
          :if={@title || @actions != []}
          data-part="resource-panel-title"
          class="flex items-center gap-2 px-2 pt-1.5 pb-2.5 text-sm font-semibold"
        >
          {@title}
          <span :if={@actions != []} class="ml-auto flex items-center gap-1 text-muted">{render_slot(
            @actions
          )}</span>
        </div>
      <% end %>
      <div :if={@top != []} data-part="resource-panel-top" class="mb-1.5">
        {render_slot(@top)}
      </div>
      <.row :for={i <- @item} :if={!i[:footer]} item={i} locale={@locale} />
      <div
        :if={footer?(@footer, @item)}
        data-part="resource-panel-footer"
        class="mt-auto flex flex-col gap-0.5 pt-2"
      >
        {render_slot(@footer)}
        <.row :for={i <- @item} :if={i[:footer]} item={i} locale={@locale} />
      </div>
    </nav>
    """
  end

  attr :item, :map, required: true
  attr :locale, :string, default: nil

  defp row(%{item: %{kind: "section"}} = assigns) do
    ~H"""
    <div
      data-part="resource-section"
      class="mt-2 flex h-7 items-center gap-1.5 px-2 text-[11px] font-medium tracking-[.06em] text-muted/80 uppercase"
    >
      <.icon name="chevron-down" size="sm" />{@item.label}
      <span class="ml-auto flex gap-1 text-subtle">
        <button
          :if={@item[:on_search]}
          type="button"
          phx-click={@item.on_search}
          aria-label={I18n.t("resource_panel.search", @locale)}
          class="grid size-5 cursor-pointer place-items-center rounded-xs border-0 bg-transparent p-0 text-subtle outline-none hover:text-ink focus-visible:shadow-focus-control"
        >
          <.icon name="search" size="sm" />
        </button>
        <button
          :if={@item[:on_add]}
          type="button"
          phx-click={@item.on_add}
          aria-label={I18n.t("resource_panel.add", @locale)}
          class="grid size-5 cursor-pointer place-items-center rounded-xs border-0 bg-transparent p-0 text-subtle outline-none hover:text-ink focus-visible:shadow-focus-control"
        >
          <.icon name="plus" size="sm" />
        </button>
      </span>
    </div>
    """
  end

  defp row(assigns) do
    ~H"""
    <%= cond do %>
      <% @item[:href] || @item[:navigate] || @item[:patch] -> %>
        <.link
          href={@item[:href]}
          navigate={@item[:navigate]}
          patch={@item[:patch]}
          data-part="resource-item"
          aria-current={@item[:active] && "page"}
          class={row_class(@item)}
        >
          <.content item={@item} />
        </.link>
      <% @item[:on_click] -> %>
        <button
          type="button"
          phx-click={@item[:on_click]}
          data-part="resource-item"
          aria-current={@item[:active] && "page"}
          class={[row_class(@item), "w-full cursor-pointer border-0 bg-transparent text-left"]}
        >
          <.content item={@item} />
        </button>
      <% true -> %>
        <div
          data-part="resource-item"
          aria-current={@item[:active] && "page"}
          class={row_class(@item)}
        >
          <.content item={@item} />
        </div>
    <% end %>
    """
  end

  attr :item, :map, required: true

  defp content(assigns) do
    ~H"""
    <span
      :if={square?(@item)}
      data-part="resource-square"
      class={[
        "grid size-5 flex-none place-items-center rounded-[5px] text-white [&>svg]:size-[11px]",
        square_tone(@item[:tone])
      ]}
    >
      <.icon :if={@item[:icon]} name={@item[:icon]} />
    </span>
    <.icon :if={@item[:icon] && !square?(@item)} name={@item[:icon]} size="md" class="flex-none" />
    <span class="min-w-0 truncate">{@item.label}</span>
    <span :if={@item[:count] != nil} class="ml-auto text-[11.5px] font-normal text-muted/70">{@item[
      :count
    ]}</span>
    <span :if={@item[:kbd]} class="ml-auto text-[11.5px] font-normal text-muted/70">{@item[:kbd]}</span>
    """
  end

  defp footer?([], items), do: Enum.any?(items, & &1[:footer])
  defp footer?(_, _), do: true

  defp square?(item), do: item[:tone] in @tones

  @square %{
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid"
  }
  defp square_tone(tone), do: @square[tone]

  defp row_class(item) do
    cx([
      "flex items-center gap-2.5 rounded-sm px-2 text-[13.5px] text-ink/75 no-underline outline-none hover:bg-hover focus-visible:shadow-focus-control",
      if(item[:kind] == "sub",
        do: "h-7 pl-[34px] font-normal text-ink/60",
        else: "h-[30px] font-medium"
      ),
      item[:active] && "bg-ink/5 text-ink"
    ])
  end

  attr :title, :string, required: true
  attr :action, :string, default: nil, doc: "The label of the button (`on_action` or `href`)."
  attr :on_action, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The dashed card at the foot of a sidebar: a title with an icon, a line of text and a small blue button."
  def upgrade_card(assigns) do
    ~H"""
    <div
      data-part="upgrade-card"
      class={[
        "flex flex-col gap-1.5 rounded-md border border-dashed border-line-strong p-2.5 text-[12.5px] text-muted",
        @class
      ]}
      {@rest}
    >
      <b class="flex items-center gap-1.5 font-medium text-ink"><.icon name="sparkles" size="sm" />{@title}</b>
      <span>{render_slot(@inner_block)}</span>
      <.button :if={@action} color="accent" size="xs" phx-click={@on_action} class="w-fit">{@action}</.button>
    </div>
    """
  end
end
