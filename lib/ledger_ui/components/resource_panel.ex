defmodule LedgerUI.Components.ResourcePanel do
  @moduledoc """
  Resource panel: the card of navigation that sits beside an icon rail (or alone as a sidebar), made of items, children, section labels and a tree of spaces.

      <.resource_panel id="resources" title="Recursos" label="Recursos">
        <:item label="Tudo" icon="grid" active />
        <:item label="Contatos" icon="users" navigate={~p"/contatos"} />
        <:item kind="section" label="Coleções" on_search="search" on_add="new_collection" />
        <:item label="Objetivos Q3" icon="target" />
        <:footer><.upgrade_card title="Experimente a IA" action="Upgrade">Upgrade para uploads.</.upgrade_card></:footer>
      </.resource_panel>

  It draws no parts of its own: it is a thin wrapper that turns its `:item` slots into the `nav` of
  `sidebar/1` with `format="card"` (the item of 30px, the child of 28px, the section label with `...` and `+`, the
  account square `entity_square/1`, the dashed `upgrade_card/1`) and renders it, 250px wide (`width` changes it). The
  head is the `:header` slot (a `workspace_switcher/1` with `variant="card"`) or `title` with the `:actions` slot. The rows are one ordered slot,
  `:item`, with a `kind`:

    * `item` (default): `icon`, or a colored 20px square (`tone`, a tone name, with the `icon` inside it: the root of a tree
      of spaces); `count` or `kbd` at the end; `active` is `ink` at 5% with `aria-current`.
    * `sub`: a child of the item before it (28px, `pl-[34px]`), always open.
    * `section`: a group label (11px uppercase), a chevron at the start and, at the end, a search and a `+` button when
      `on_search` / `on_add` are given (an event name or a `JS` command). The group is always open (`keep_open`).

  A row with `href`, `navigate` or `patch` is a link, one with `on_click` is clicked (a `phx-click` on the row). The
  `:footer` slot is pinned to the bottom (`upgrade_card/1`) and so is an `:item` with `footer` ("Importar arquivos"),
  which goes before it; `:top` is the line under the head, for a search field. No emoji in the collections: an icon
  per type. The icon rail that goes beside it is `rail/1` with `variant="card"`.

  The corner is the one of the sidebar card (18px), the same as the Panelo board's sidebar: use `sidebar/1` directly
  for the shell, and this one for a panel beside a rail that does not need the brand, the command button or the plan.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Sidebar

  @tones ~w(blue green yellow orange violet cyan red gray)

  attr :id, :string, default: "resource-panel", doc: "Id of the menu inside (the hook needs one)."
  attr :title, :string, default: nil
  attr :width, :integer, default: nil, doc: "Width in px (default 250)."
  attr :label, :string, default: nil, doc: "`aria-label` of the menu."
  attr :class, :any, default: nil
  attr :rest, :global
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."

  slot :header, doc: "Replaces the title (a `workspace_switcher/1` with `variant=\"card\"`)."
  slot :actions, doc: "At the end of the title."
  slot :top, doc: "Under the head: a search field."
  slot :footer, doc: "Pinned to the bottom."

  slot :item, required: true do
    attr :kind, :string, doc: "`item` (default), `sub` or `section`."
    attr :footer, :boolean, doc: "Pinned to the bottom, before the `:footer` slot."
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
    assigns =
      assigns
      |> I18n.texts(label: "resource_panel.label")
      |> assign(:nav, nav(assigns.item, assigns.locale))

    ~H"""
    <div
      data-part="resource-panel"
      style={@width && "--lu-panel-w:#{@width}px"}
      class={["flex h-full w-(--lu-panel-w,250px) flex-none flex-col", @class]}
      {@rest}
    >
      <Sidebar.sidebar
        id={@id}
        format="card"
        nav={@nav}
        label={@label}
        locale={@locale}
        footer="none"
      >
        <:brand_mark :if={@header != [] or @title != nil or @actions != [] or @top != []}>
          <div class="flex min-w-0 flex-1 flex-col gap-1.5">
            <%= if @header != [] do %>
              {render_slot(@header)}
            <% else %>
              <div
                :if={@title || @actions != []}
                data-part="resource-panel-title"
                class="flex items-center gap-2 text-sm font-semibold text-ink"
              >
                {@title}
                <span :if={@actions != []} class="ml-auto flex items-center gap-1 text-muted">{render_slot(
                  @actions
                )}</span>
              </div>
            <% end %>
            <div :if={@top != []} data-part="resource-panel-top">
              {render_slot(@top)}
            </div>
          </div>
        </:brand_mark>
        <:sidebar_footer :if={@footer != []}>{render_slot(@footer)}</:sidebar_footer>
      </Sidebar.sidebar>
    </div>
    """
  end

  # The `:item` slots as the `nav` of the card: a `section` opens a group, a `sub` is a child of the item before it, an
  # item with `footer` goes to the footer group.
  defp nav(items, locale) do
    {entries, foot} =
      Enum.reduce(items, {[], []}, fn i, {entries, foot} ->
        cond do
          i[:kind] == "section" -> {[section(i, locale) | entries], foot}
          i[:footer] -> {entries, [entry(i) | foot]}
          i[:kind] == "sub" -> {put_child(entries, entry(i)), foot}
          true -> {put_item(entries, entry(i)), foot}
        end
      end)

    Enum.reverse(Enum.map(entries, &finish/1)) ++
      if(foot == [], do: [], else: [%{group: "footer", footer: true, items: Enum.reverse(foot)}])
  end

  defp put_item([%{items: items} = g | rest], item), do: [%{g | items: [item | items]} | rest]
  defp put_item(entries, item), do: [item | entries]

  defp put_child([%{items: [last | items]} = g | rest], kid),
    do: [%{g | items: [add_kid(last, kid) | items]} | rest]

  defp put_child([%{items: []} = g | rest], kid), do: [%{g | items: [kid]} | rest]
  defp put_child([last | rest], kid), do: [add_kid(last, kid) | rest]
  defp put_child([], kid), do: [kid]

  # a parent with `sub` rows is always open, as the rows of the panel always were
  defp add_kid(item, kid),
    do:
      item
      |> Map.update(:children, [kid], &(&1 ++ [kid]))
      |> Map.merge(%{open: true, keep_open: true})

  defp finish(%{items: items} = g), do: %{g | items: Enum.reverse(items)}
  defp finish(item), do: item

  defp section(i, locale) do
    %{
      group: i.label,
      open: true,
      keep_open: true,
      items: [],
      actions:
        Enum.reject(
          [
            i[:on_search] &&
              %{
                icon: "search",
                label: I18n.t("resource_panel.search", locale),
                click: i[:on_search]
              },
            i[:on_add] &&
              %{icon: "plus", label: I18n.t("resource_panel.add", locale), click: i[:on_add]}
          ],
          &(&1 in [nil, false])
        )
    }
  end

  defp entry(i) do
    %{label: i.label, icon: i[:icon], active: i[:active] == true}
    |> put_if(:color, i[:tone] in @tones && i[:tone])
    |> put_if(:count, i[:count] != nil && i[:count])
    |> put_if(:count, i[:kbd] && i[:kbd])
    |> put_if(:navigate, i[:navigate])
    |> put_if(:patch, i[:patch])
    |> put_if(:href, i[:href])
    |> put_if(:click, i[:on_click])
  end

  defp put_if(map, _key, v) when v in [nil, false], do: map
  defp put_if(map, key, v), do: Map.put(map, key, v)
end
