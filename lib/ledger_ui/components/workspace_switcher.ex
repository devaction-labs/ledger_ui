defmodule LedgerUI.Components.WorkspaceSwitcher do
  @moduledoc """
  Workspace switcher: the head of a sidebar card, the black logo of the workspace, its name, the up-down chevron and the avatar of the person.

      <.workspace_switcher name="DevAction" initials="AN" phx-click={JS.toggle(to: "#workspaces")} />

      <.workspace_switcher name="Northstar" icon="rocket" aria-expanded="false" />

  A full-width button (`aria-haspopup="menu"`) of 14px, weight 600: a 24px logo (radius 7, `bg-inverse` with
  `text-on-inverse`, an icon of 12px: `icon`, or the `:logo` slot), the `name`, a 14px `updown` in `text-muted`
  and, at the end, the avatar (20px, radius 5, tone blue, 9px/600): `initials`, or the `:avatar` slot. The menu
  it opens is the app's (a `dropdown/1` or a `popover/1`); the component only draws the trigger.

  It is the mark of `sidebar format="card"`: the sidebar draws it itself (`variant="card"`, from its `brand`), or you
  put your own in the `:brand_mark` slot. `variant="card"` is the one of the Panelo sidebar head: a 22px logo, the name
  in 14.5px and a `chevron-down` (`chevron` changes or, with `nil`, removes it), no padding of its own (the head
  has it) and filling the room the collapse button leaves.
  """
  use LedgerUI.Component

  attr :name, :string, required: true
  attr :icon, :string, default: "layers", doc: "The icon of the logo tile."

  attr :initials, :string,
    default: nil,
    doc: "Shown in the avatar at the end; none without it and without `:avatar`."

  attr :variant, :string,
    default: "default",
    values: ~w(default card),
    doc: "`card`: the head of `sidebar format=\"card\"` (22px logo, 14.5px name, no padding)."

  attr :chevron, :any,
    default: :auto,
    doc: "The icon after the name (default `updown`, `chevron-down` in `card`); `nil` draws none."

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
    card? = assigns.variant == "card"

    assigns =
      assign(assigns,
        card?: card?,
        chevron_icon:
          if(assigns.chevron == :auto,
            do: if(card?, do: "chevron-down", else: "updown"),
            else: assigns.chevron
          )
      )

    ~H"""
    <button
      type="button"
      data-part="workspace-switcher"
      aria-haspopup="menu"
      title={@label}
      class={[
        "flex cursor-pointer items-center gap-2 border-0 bg-transparent text-left font-semibold text-ink outline-none focus-visible:shadow-focus-control",
        if(@card?,
          do: "min-w-0 flex-1 rounded-xs p-0 text-[14.5px]",
          else: "w-full rounded-sm px-2 pt-1.5 pb-2.5 text-sm"
        ),
        @class
      ]}
      {@rest}
    >
      <span
        data-part="workspace-logo"
        class={[
          "relative grid flex-none place-items-center overflow-hidden rounded-[7px] bg-inverse text-on-inverse",
          if(@card?, do: "size-[22px] [&>svg]:size-[13px]", else: "size-6 [&>svg]:size-3")
        ]}
      >
        <%= if @logo != [] do %>
          {render_slot(@logo)}
        <% else %>
          <.icon name={@icon} />
        <% end %>
      </span>
      <span data-part="workspace-name" class="min-w-0 truncate">{@name}</span>
      <.icon :if={@chevron_icon} name={@chevron_icon} size="sm" class="flex-none text-muted" />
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
