defmodule LedgerUI.Components.StatusDot do
  @moduledoc """
  Status dot: the 16px circle that tells where a task is.

      <.status_dot status="todo" />
      <.status_dot status="progress" />
      <.status_dot status="review" />
      <.status_dot status="done" />

  `todo` is an empty ring (1.5px, drawn as an inset shadow: a border of 1.5px is rounded to 1px by the browser), `progress` a yellow disc with a dash, `review` a blue ring with a core and
  `done` a green disc with a check (the tones `yellow` and `green`, the accent for review). It is an
  image with an accessible name (`aria-label`: "To do", "In progress", "In review", "Done", from
  `LedgerUI.I18n`; `label` replaces it). In a `list_row/1` it goes in the `:status` slot; to make it
  a button (toggle done) wrap it in one.
  """
  use LedgerUI.Component

  @statuses ~w(todo progress review done)

  @base "inline-grid size-4 flex-none place-items-center rounded-full"

  @styles %{
    "todo" => "shadow-[inset_0_0_0_1.5px_var(--lu-subtle)]",
    "progress" =>
      "bg-tone-yellow-solid after:h-[1.5px] after:w-1.5 after:bg-white after:content-['']",
    "review" =>
      "shadow-[inset_0_0_0_1.5px_var(--lu-accent-500)] after:size-[7px] after:rounded-full after:bg-accent-500 after:content-['']",
    "done" => "bg-tone-green-solid text-white [&_svg]:size-2.5"
  }

  attr :status, :string, default: "todo", values: @statuses
  attr :label, :string, default: nil, doc: "Accessible name; default from `LedgerUI.I18n`."
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global

  def status_dot(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, label: "status_dot." <> assigns.status)

    ~H"""
    <span
      data-part="status-dot"
      data-status={@status}
      role="img"
      aria-label={@label}
      class={[status_class(@status), @class]}
      {@rest}
    ><.icon :if={@status == "done"} name="check" /></span>
    """
  end

  defp status_class(status), do: cx([@base, @styles[status]])
end
