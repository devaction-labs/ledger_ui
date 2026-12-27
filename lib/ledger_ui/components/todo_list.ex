defmodule LedgerUI.Components.TodoList do
  @moduledoc """
  To-do list: tasks in colored groups that fold, each with a checkbox and a "+ To do" row.

      <.todo_list
        id="todo"
        groups={[
          %{id: "week", title: "Esta semana", tone: "cyan", items: [
            %{id: 1, title: "Texto da página de preços"},
            %{id: 2, title: "Notas do teste de usabilidade", done: true}
          ]},
          %{id: "someday", title: "Algum dia", tone: "orange", items: []},
          %{id: "me", title: "Pessoal", open: false, items: []}
        ]}
        on_toggle="todo_toggle"
        on_add="todo_add"
      />

  A group is a map with `:id`, `:title`, `:items` and optionally `:tone` (`blue green yellow orange
  violet cyan red gray`: the title takes the tone's text colour), `:open` (default `true`) and
  `:add` (`false` hides its add row). An item is `%{id, title, done}`. A group is a native `<details>`:
  it folds on the client, with no round trip, and the chevron turns with it.

  The row is 30px, text 13.5px; the checkbox is a 16px box with a 4px corner and a 1.5px `subtle`
  border, and the done one is `accent-500` with a white check, the title in `text-muted` with a
  line through it. `on_toggle` is an event (or `JS` command) that gets `phx-value-id`,
  `phx-value-group` and `phx-value-done` (the new state); without it the boxes are not buttons.
  `on_add` gets `phx-value-group`; without it the add row is not drawn. The add row says "To do" /
  "A fazer" (`add_label` replaces it).
  """
  use LedgerUI.Component

  @title_tones %{
    "blue" => "text-tone-blue-fg",
    "green" => "text-tone-green-fg",
    "yellow" => "text-tone-yellow-fg",
    "orange" => "text-tone-orange-fg",
    "violet" => "text-tone-violet-fg",
    "cyan" => "text-tone-cyan-fg",
    "red" => "text-tone-red-fg",
    "gray" => "text-tone-gray-fg"
  }

  defp title_tone(tone), do: @title_tones[tone] || "text-ink"

  attr :id, :string, required: true

  attr :groups, :list,
    required: true,
    doc: "Maps with `:id`, `:title`, `:items`, `:tone`, `:open`."

  attr :on_toggle, :any, default: nil, doc: "An event name or `JS` command for a checkbox."
  attr :on_add, :any, default: nil, doc: "An event name or `JS` command for the add row."
  attr :target, :any, default: nil, doc: "`phx-target` of the events."

  attr :add_label, :string,
    default: nil,
    doc: "Text of the add row; default from `LedgerUI.I18n`."

  attr :label, :string, default: nil, doc: "Accessible name of the list."
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global

  def todo_list(assigns) do
    assigns =
      LedgerUI.I18n.texts(assigns, add_label: "todo_list.add", label: "todo_list.label")

    ~H"""
    <div id={@id} data-part="todo-list" role="group" aria-label={@label} class={@class} {@rest}>
      <details
        :for={g <- @groups}
        id={"#{@id}-#{g[:id]}"}
        data-part="todo-group"
        open={Map.get(g, :open, true)}
        class="group/todo"
      >
        <summary class={[
          "flex cursor-pointer list-none items-center gap-1.5 rounded-xs pt-3 pb-1.5 text-sm leading-5 font-semibold outline-none marker:hidden focus-visible:shadow-focus-control [&::-webkit-details-marker]:hidden",
          title_tone(g[:tone])
        ]}>
          <span class="inline-grid size-4 flex-none place-items-center transition-transform duration-150 group-not-open/todo:-rotate-90 motion-reduce:transition-none [&_svg]:size-4">
            <.icon name="chevron-down" />
          </span>{g.title}
        </summary>
        <ul class="m-0 flex list-none flex-col p-0">
          <li
            :for={item <- g.items}
            data-part="todo-item"
            data-done={to_string(item[:done] == true)}
            class="flex h-[30px] items-center gap-2.5 text-[13.5px]"
          >
            <.box item={item} group={g} on_toggle={@on_toggle} target={@target} />
            <span class={[
              "min-w-0 flex-1 truncate",
              item[:done] && "text-muted line-through"
            ]}>{item.title}</span>
          </li>
          <li :if={@on_add && Map.get(g, :add, true)} class="flex h-[30px] items-center">
            <button
              type="button"
              data-part="todo-add"
              phx-click={@on_add}
              phx-target={@target}
              phx-value-group={g[:id]}
              class="inline-flex h-[30px] cursor-pointer items-center gap-2.5 rounded-xs border-0 bg-transparent p-0 text-[13.5px] text-muted transition-colors duration-150 outline-none hover:text-ink focus-visible:shadow-focus-control [&_svg]:size-4"
            >
              <.icon name="plus" />{@add_label}
            </button>
          </li>
        </ul>
      </details>
    </div>
    """
  end

  attr :item, :map, required: true
  attr :group, :map, required: true
  attr :on_toggle, :any, default: nil
  attr :target, :any, default: nil

  defp box(assigns) do
    assigns = assign(assigns, :done, assigns.item[:done] == true)

    ~H"""
    <button
      type="button"
      role="checkbox"
      aria-checked={to_string(@done)}
      aria-label={@item.title}
      disabled={@on_toggle == nil}
      phx-click={@on_toggle}
      phx-target={@target}
      phx-value-id={@item[:id]}
      phx-value-group={@group[:id]}
      phx-value-done={to_string(!@done)}
      class={[
        "relative before:absolute before:-inset-[5.5px] before:content-[''] grid size-4 flex-none cursor-pointer place-items-center rounded-[4px] border-[1.5px] p-0 text-white outline-none focus-visible:shadow-focus-control disabled:cursor-default [&_svg]:size-2.5",
        if(@done, do: "border-accent-500 bg-accent-500", else: "border-subtle bg-panel")
      ]}
    ><.icon :if={@done} name="check" /></button>
    """
  end
end
