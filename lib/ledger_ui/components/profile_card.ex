defmodule LedgerUI.Components.ProfileCard do
  @moduledoc """
  Profile card: who or what a record is, in one row: a mark, the name and a line under it (the
  company of the block "Ficha do contato", an account, a team).

      <.profile_card name="Lumora, Inc" subtitle="Infraestrutura financeira" icon="building" />
      <.profile_card name="Michael Ekström" subtitle="Cofundador" avatar_name="Michael Ekström" />
      <.profile_card name="Equipe de vendas" bordered>
        <:actions><.button variant="outline" size="sm">Abrir</.button></:actions>
      </.profile_card>

  The mark is a 36px box with a 10px corner in `accent-500` with a white `icon` (identity is the one
  place the accent fills a surface), or the `avatar` of `avatar_name`/`avatar_src` (32px, rounded), or
  the `:mark` slot. The name is 13.5px weight 500 in `text-ink` and `subtitle` 12.5px `text-muted`.
  `bordered` makes it a card of its own (14px corner, `line-strong` border, 12px of padding) and
  `:actions` goes at the end of the row. The inner block, when there is one, is a paragraph under the row.

  `align="center"` is the profile sheet of the block "Minha semana": a card (16px of padding, 40px at
  the top) with the 32px avatar, the name (17/600) and the subtitle centred, then `:badge` (a tag after
  the subtitle), `:actions` as a row of buttons under it and the inner block as a free area (mini cards,
  a progress) at the full width; `:corner` is pinned to the top right (an edit button).

      <.profile_card align="center" name="Elias Brandt" subtitle="@elias · Engenheiro de design" avatar_name="Elias Brandt">
        <:corner><.button variant="ghost" size="sm" icon="edit" aria-label="Editar" /></:corner>
        <:badge><.tag as="span" tone="green">Online</.tag></:badge>
        <:actions><.button variant="outline" size="sm">Mensagem</.button></:actions>
        <div class="grid grid-cols-2 gap-2">...</div>
      </.profile_card>
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Avatar

  attr :name, :string, required: true
  attr :subtitle, :string, default: nil
  attr :icon, :string, default: nil, doc: "The icon of the mark (a company, an account)."
  attr :avatar_name, :string, default: nil
  attr :avatar_src, :string, default: nil
  attr :bordered, :boolean, default: false

  attr :align, :string,
    default: "start",
    values: ~w(start center),
    doc:
      "`start`: one row. `center`: the profile sheet (centred, always a card; `:actions` under the text, the inner block a free area)."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :mark, doc: "Replaces the mark."
  slot :actions, doc: "At the end of the row."
  slot :badge, doc: "`align=\"center\"`: after the subtitle (a status tag)."
  slot :corner, doc: "`align=\"center\"`: pinned to the top right."

  slot :inner_block,
    doc: "A paragraph under the row (`align=\"center\"`: a free area at the full width)."

  def profile_card(%{align: "center"} = assigns) do
    ~H"""
    <div
      data-part="profile-card"
      data-align="center"
      class={[
        "relative flex flex-col items-center gap-3 rounded-lg border border-line-strong bg-panel p-4 pt-10 text-center",
        @class
      ]}
      {@rest}
    >
      <div :if={@corner != []} data-part="profile-card-corner" class="absolute top-2.5 right-2.5">
        {render_slot(@corner)}
      </div>
      <%= cond do %>
        <% @mark != [] -> %>
          {render_slot(@mark)}
        <% @avatar_name || @avatar_src -> %>
          <Avatar.avatar
            name={@avatar_name}
            src={@avatar_src}
            size="32"
            shape="rounded"
            class="flex-none"
          />
        <% @icon -> %>
          <span
            data-part="profile-card-mark"
            class="grid size-9 flex-none place-items-center rounded-md bg-accent-500 text-white"
          >
            <.icon name={@icon} size="md" />
          </span>
        <% true -> %>
      <% end %>
      <div class="min-w-0">
        <div class="text-[17px] leading-6 font-semibold text-ink">{@name}</div>
        <div
          :if={@subtitle || @badge != []}
          class="flex items-center justify-center gap-2 text-[13px] leading-5 text-muted"
        >
          <span :if={@subtitle}>{@subtitle}</span>{render_slot(@badge)}
        </div>
      </div>
      <div
        :if={@actions != []}
        data-part="profile-card-actions"
        class="flex flex-wrap items-center justify-center gap-2"
      >
        {render_slot(@actions)}
      </div>
      <div :if={@inner_block != []} class="flex w-full flex-col gap-2 text-left">
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end

  def profile_card(assigns) do
    ~H"""
    <div
      data-part="profile-card"
      class={[
        "flex flex-col gap-2",
        @bordered && "rounded-lg border border-line-strong bg-panel p-3",
        @class
      ]}
      {@rest}
    >
      <div class="flex items-center gap-2.5">
        <%= cond do %>
          <% @mark != [] -> %>
            {render_slot(@mark)}
          <% @avatar_name || @avatar_src -> %>
            <Avatar.avatar
              name={@avatar_name}
              src={@avatar_src}
              size="32"
              shape="rounded"
              class="flex-none"
            />
          <% @icon -> %>
            <span
              data-part="profile-card-mark"
              class="grid size-9 flex-none place-items-center rounded-md bg-accent-500 text-white"
            >
              <.icon name={@icon} size="md" />
            </span>
          <% true -> %>
        <% end %>
        <div class="min-w-0">
          <div class="truncate text-[13.5px] leading-5 font-medium text-ink">{@name}</div>
          <div :if={@subtitle} class="truncate text-[12.5px] leading-[18px] text-muted">
            {@subtitle}
          </div>
        </div>
        <div :if={@actions != []} class="ml-auto flex flex-none items-center gap-2">
          {render_slot(@actions)}
        </div>
      </div>
      <p :if={@inner_block != []} class="m-0 text-[13px] leading-[19px] text-ink-2">
        {render_slot(@inner_block)}
      </p>
    </div>
    """
  end
end
