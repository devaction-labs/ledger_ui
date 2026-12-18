defmodule LedgerUI.Components.SectionHeader do
  @moduledoc """
  Section header: the title of a block of a page, with its counter, a line of facts and an action.

      <.section_header title="Agenda de hoje" count={2} action_label="Todas as tarefas" navigate={~p"/tasks"} />

      <.section_header title="Pipeline" count={7} action_label="Ver todos" navigate={~p"/deals"}>
        <:meta><b>R$ 171 mil</b> em aberto · <b>R$ 54 mil</b> ganhos</:meta>
      </.section_header>

  A row of at least 40px: the title (14/20, weight 500), a `counter/1` (`count`), the `:meta` slot in
  13px `text-muted` where every `<b>` is a number in `text-ink` (weight 400), and the action on the right
  (32px, 8px of padding, radius 8, 13px `text-muted` with a 14px arrow): a link when `href`, `navigate` or `patch` is given, a button when
  only `on_action` is. The `:actions` slot replaces that link with anything (a `button`, a menu).
  `level` is the heading level (`h2` by default).
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Counter

  attr :title, :string, required: true
  attr :level, :string, default: "h2", values: ~w(h2 h3 h4)
  attr :count, :any, default: nil, doc: "Shown in a `counter/1` after the title."
  attr :action_label, :string, default: nil, doc: "The text of the action on the right."
  attr :href, :string, default: nil, doc: "Makes the action a link."
  attr :navigate, :string, default: nil
  attr :patch, :string, default: nil

  attr :on_action, :any,
    default: nil,
    doc: "An event name or `JS` command; the action is a button."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :meta, doc: "Facts after the counter; `<b>` is a number (`text-ink`)."
  slot :actions, doc: "Replaces the action link."

  def section_header(assigns) do
    ~H"""
    <div
      data-part="section-header"
      class={["flex min-h-10 items-center gap-2 pb-2", @class]}
      {@rest}
    >
      <.heading level={@level}>{@title}</.heading>
      <Counter.counter :if={@count != nil} value={@count} />
      <span
        :if={@meta != []}
        data-part="section-header-meta"
        class="text-[13px] text-muted [&_b]:font-normal [&_b]:text-ink"
      >{render_slot(@meta)}</span>
      <span
        :if={@actions != [] or @action_label}
        data-part="section-header-action"
        class="ml-auto flex items-center gap-1 text-[13px] text-muted"
      >
        <%= if @actions != [] do %>
          {render_slot(@actions)}
        <% else %>
          <.link
            :if={@href || @navigate || @patch}
            href={@href}
            navigate={@navigate}
            patch={@patch}
            class="inline-flex h-8 items-center gap-1 rounded-sm px-2 outline-none hover:bg-hover hover:text-ink focus-visible:shadow-focus-control [&_svg]:size-3.5"
          >{@action_label}<.icon name="arrow-right" size="sm" /></.link>
          <button
            :if={!(@href || @navigate || @patch)}
            type="button"
            phx-click={@on_action}
            class="inline-flex h-8 cursor-pointer items-center gap-1 rounded-sm border-0 bg-transparent px-2 text-[13px] text-muted outline-none hover:bg-hover hover:text-ink focus-visible:shadow-focus-control [&_svg]:size-3.5"
          >{@action_label}<.icon name="arrow-right" size="sm" /></button>
        <% end %>
      </span>
    </div>
    """
  end

  attr :level, :string, required: true
  slot :inner_block, required: true

  defp heading(%{level: "h3"} = assigns),
    do: ~H|<h3 class="m-0 text-sm leading-5 font-medium">{render_slot(@inner_block)}</h3>|

  defp heading(%{level: "h4"} = assigns),
    do: ~H|<h4 class="m-0 text-sm leading-5 font-medium">{render_slot(@inner_block)}</h4>|

  defp heading(assigns),
    do: ~H|<h2 class="m-0 text-sm leading-5 font-medium">{render_slot(@inner_block)}</h2>|
end
