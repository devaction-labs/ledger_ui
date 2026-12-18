defmodule LedgerUI.Components.ActivityFeed do
  @moduledoc """
  Activity feed: who did what, when, with the quote or the tags that go with it.

      <.activity_feed>
        <.activity_item avatar_name="Fernando Pinto" time="12 min">
          <b>Fernando Pinto</b> comentou em <b>Revisão do pipeline Q4</b>
          <:quote>Subi os números reais do Q3.</:quote>
        </.activity_item>
        <.activity_item avatar_name="Carlos André" time="1 h">
          <b>Carlos André</b> moveu <b>Igreja Campo Limpo · SGE</b> para Proposta
          <:tags>
            <.tag canvas size="sm">Proposta</.tag>
            <.tag canvas size="sm">R$ 24.000</.tag>
          </:tags>
        </.activity_item>
      </.activity_feed>

  `activity_feed/1` is the `<ul>` (named by `label`, default "Recent activity"); `activity_item/1` is a
  `<li>` with the avatar (28px: `avatar_name`/`avatar_src` or the `:avatar` slot) and the text in 12.5/18
  `text-muted`, where every `<b>` (the names) is weight 500 in `text-ink`. `time` is written after the text
  as " · time". `:quote` is a `bg-tray/60` box (10px corner, an inner 1px ring `line-strong/50`, 13/20 `text-ink`) and
  `:tags` a wrapping row of tags. Items are 10px apart, split by a `border-line` divider
  (`divider={false}` on the last one). Put a `composer/1` above it for the box that starts a post.
  It takes `phx-update="stream"` as `data_list/1` does.
  """
  use LedgerUI.Component

  attr :label, :string, default: nil, doc: "Accessible name; default from `LedgerUI.I18n`."
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def activity_feed(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, label: "activity_feed.label")

    ~H"""
    <ul
      data-part="activity-feed"
      aria-label={@label}
      class={["m-0 list-none p-0", @class]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ul>
    """
  end

  attr :avatar_name, :string, default: nil
  attr :avatar_src, :string, default: nil
  attr :time, :string, default: nil, doc: "When, written after the text (\"12 min\", \"ontem\")."
  attr :divider, :boolean, default: true
  attr :class, :any, default: nil
  attr :rest, :global
  slot :avatar, doc: "Replaces `avatar_name` / `avatar_src`."
  slot :inner_block, required: true, doc: "The sentence; a `<b>` is a name or an object."
  slot :quote, doc: "A quoted comment."
  slot :tags, doc: "Tags under the sentence."

  def activity_item(assigns) do
    ~H"""
    <li
      data-part="activity-item"
      class={["flex gap-2.5 py-2.5", @divider && "border-b border-line", @class]}
      {@rest}
    >
      <%= if @avatar != [] do %>
        {render_slot(@avatar)}
      <% else %>
        <LedgerUI.Components.Avatar.avatar
          :if={@avatar_name || @avatar_src}
          name={@avatar_name}
          src={@avatar_src}
          size="28"
          class="flex-none"
        />
      <% end %>
      <div
        data-part="activity-item-body"
        class="min-w-0 text-[12.5px] leading-[18px] text-muted [&_b]:font-medium [&_b]:text-ink"
      >
        {render_slot(@inner_block)}<span :if={@time}> · {@time}</span>
        <div
          :for={q <- @quote}
          data-part="activity-item-quote"
          class="mt-2 rounded-md bg-tray/60 px-3 py-2 text-[13px] leading-5 text-ink inset-ring inset-ring-line-strong/50"
        >
          {render_slot(q)}
        </div>
        <div :if={@tags != []} data-part="activity-item-tags" class="mt-2 flex flex-wrap gap-1.5">
          {render_slot(@tags)}
        </div>
      </div>
    </li>
    """
  end
end
