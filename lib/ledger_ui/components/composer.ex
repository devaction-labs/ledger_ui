defmodule LedgerUI.Components.Composer do
  @moduledoc """
  Composer: the one-line field that starts a post in a feed, with the avatar of who writes.

      <.composer name="update" avatar_name="Alex Nogueira" on_submit="post" />

      <.composer name="update" value={@draft} on_change="draft" on_submit="post">
        <:avatar><.avatar name={@current_user.name} size="22" /></:avatar>
        <:actions><.button size="sm">Publicar</.button></:actions>
      </.composer>

  A `<form>` of 44px with a 12px corner and a `border-line-strong` border (the border turns to the
  focus ring while the field has the focus): the avatar (22px; `avatar_name`/`avatar_src` or the
  `:avatar` slot), a text input with the placeholder "Publicar uma atualização…" (`LedgerUI.I18n`;
  `placeholder` replaces it) and the `:actions` slot. `on_submit` / `on_change` are the form events
  (`phx-submit` / `phx-change`), `target` their `phx-target`; the other `phx-*` of the input
  (`phx-keydown`, `phx-debounce`) go through `rest`.

  Not the `ai_composer/1`: that one asks the assistant (context chips, attachments, microphone, send,
  stop while an answer streams) and has a multi-line field. The `composer/1` publishes a short update
  to people, in one line, like the box at the top of "Atividade recente".
  """
  use LedgerUI.Component

  attr :name, :string, default: "update", doc: "Name of the input."
  attr :value, :string, default: nil
  attr :id, :string, default: nil
  attr :placeholder, :string, default: nil

  attr :label, :string,
    default: nil,
    doc: "Accessible name of the input; default from `LedgerUI.I18n`."

  attr :avatar_name, :string, default: nil, doc: "Name of the avatar on the left."
  attr :avatar_src, :string, default: nil
  attr :on_submit, :any, default: nil, doc: "Event name or `%JS{}` of `phx-submit`."
  attr :on_change, :any, default: nil, doc: "Event name or `%JS{}` of `phx-change`."
  attr :target, :any, default: nil, doc: "`phx-target` of the form events."
  attr :disabled, :boolean, default: false
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil

  attr :rest, :global,
    doc: "Attributes of the input (`phx-keydown`, `phx-debounce`, `autocomplete`)."

  slot :avatar, doc: "Replaces `avatar_name` / `avatar_src`."
  slot :actions, doc: "After the input (a publish button)."

  def composer(assigns) do
    assigns =
      LedgerUI.I18n.texts(assigns,
        placeholder: "composer.placeholder",
        label: "composer.label"
      )

    ~H"""
    <form
      data-part="composer"
      phx-submit={@on_submit}
      phx-change={@on_change}
      phx-target={@target}
      class={[
        "flex h-11 items-center gap-2.5 rounded-[12px] border border-line-strong bg-panel px-2.5 text-[13.5px] text-muted focus-within:border-focus-ring focus-within:shadow-focus-field",
        @class
      ]}
    >
      <%= if @avatar != [] do %>
        {render_slot(@avatar)}
      <% else %>
        <LedgerUI.Components.Avatar.avatar
          :if={@avatar_name || @avatar_src}
          name={@avatar_name}
          src={@avatar_src}
          size="22"
        />
      <% end %>
      <input
        type="text"
        id={@id}
        name={@name}
        value={@value}
        placeholder={@placeholder}
        aria-label={@label}
        disabled={@disabled}
        autocomplete="off"
        class="min-w-0 flex-1 border-0 bg-transparent p-0 text-[13.5px] text-ink outline-none placeholder:text-muted"
        {@rest}
      />
      <span :if={@actions != []} data-part="composer-actions" class="inline-flex items-center gap-2">
        {render_slot(@actions)}
      </span>
    </form>
    """
  end
end
