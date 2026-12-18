defmodule LedgerUI.Components.WorkspaceSwitcher do
  @moduledoc """
  Workspace switcher: the head of a sidebar card, the black logo of the workspace, its name, the up-down chevron and the avatar of the person.

      <.workspace_switcher name="DevAction" initials="AN" phx-click={JS.toggle(to: "#workspaces")} />

      <.workspace_switcher name="Northstar" icon="rocket" aria-expanded="false" />

  A full-width button (`aria-haspopup="menu"`) of 14px, weight 600: a 24px logo (radius 7, `bg-inverse` with
  `text-on-inverse`, an icon of 12px: `icon`, or the `:logo` slot), the `name`, a 14px `updown` in `text-muted`
  and, at the end, the avatar (20px, radius 5, tone blue, 9px/600): `initials`, or the `:avatar` slot. The menu
  it opens is the app's (a `dropdown/1` or a `popover/1`); the component only draws the trigger.

  In `sidebar format="card"` it goes in the `:brand_mark` slot (see "Integration" in the sidebar skill).
  """
  use LedgerUI.Component

  attr :name, :string, required: true
  attr :icon, :string, default: "layers", doc: "The icon of the logo tile."

  attr :initials, :string,
    default: nil,
    doc: "Shown in the avatar at the end; none without it and without `:avatar`."

  attr :label, :string,
    default: nil,
    doc: "Accessible name of the button (default: the name and \"Switch workspace\")."

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(aria-expanded aria-controls disabled)
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."

  slot :logo, doc: "Replaces the logo icon."
  slot :avatar, doc: "Replaces the initials chip."

  def workspace_switcher(assigns) do
    assigns = I18n.texts(assigns, label: "workspace_switcher.label")

    ~H"""
    <button
      type="button"
      data-part="workspace-switcher"
      aria-haspopup="menu"
      title={@label}
      class={[
        "flex w-full cursor-pointer items-center gap-2 rounded-sm border-0 bg-transparent px-2 pt-1.5 pb-2.5 text-left text-sm font-semibold text-ink outline-none focus-visible:shadow-focus-control",
        @class
      ]}
      {@rest}
    >
      <span
        data-part="workspace-logo"
        class="grid size-6 flex-none place-items-center rounded-[7px] bg-inverse text-on-inverse [&>svg]:size-3"
      >
        <%= if @logo != [] do %>
          {render_slot(@logo)}
        <% else %>
          <.icon name={@icon} />
        <% end %>
      </span>
      <span data-part="workspace-name" class="min-w-0 truncate">{@name}</span>
      <.icon name="updown" size="sm" class="flex-none text-muted" />
      <span :if={@avatar != [] || @initials} data-part="workspace-avatar" class="ml-auto flex-none">
        <%= if @avatar != [] do %>
          {render_slot(@avatar)}
        <% else %>
          <span class="grid size-5 place-items-center rounded-[5px] bg-tone-blue-bg text-[9px] font-semibold tracking-[-.02em] text-tone-blue-fg">{@initials}</span>
        <% end %>
      </span>
    </button>
    """
  end
end
