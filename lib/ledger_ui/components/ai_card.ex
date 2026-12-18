defmodule LedgerUI.Components.AiCard do
  @moduledoc """
  AI card: a short answer of the assistant about a record (a summary of the company, the next step of a
  deal), with the actions that go with it. Not the conversation: that is `ai_chat/1`.

      <.ai_card title="Resumo da conta">
        A Signetum fechou o plano Enterprise em 2 dez. O próximo passo é o kickoff de onboarding.
        <:actions>
          <.button variant="outline" size="sm">Copiar</.button>
          <.button variant="ghost" size="sm">Gerar de novo</.button>
        </:actions>
      </.ai_card>

  A card with a 14px corner, a `line-strong` border and 16px of padding. The header is a 24px box with
  the `sparkles` icon in the `violet` tone, the title (14/500, default "AI summary" from
  `LedgerUI.I18n`) and the optional `:meta` at the end (a time, "há 2 min"). The text is 13.5/20
  `text-ink-2`; `:actions` is a row under it. `loading` writes the text as busy (`aria-busy`).
  """
  use LedgerUI.Component

  attr :title, :string, default: nil, doc: "Default from `LedgerUI.I18n`."
  attr :loading, :boolean, default: false
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :meta, doc: "At the end of the header."
  slot :actions, doc: "A row of buttons under the text."
  slot :inner_block, required: true, doc: "The text of the answer."

  def ai_card(assigns) do
    assigns = LedgerUI.I18n.texts(assigns, title: "ai_card.title")

    ~H"""
    <section
      data-part="ai-card"
      aria-busy={@loading && "true"}
      class={[
        "flex flex-col gap-3 rounded-lg border border-line-strong bg-panel p-4",
        @class
      ]}
      {@rest}
    >
      <header class="flex items-center gap-2">
        <span
          aria-hidden="true"
          class="grid size-6 flex-none place-items-center rounded-sm bg-tone-violet-bg text-tone-violet-fg"
        >
          <.icon name="sparkles" size="sm" />
        </span>
        <h3 class="m-0 text-sm leading-5 font-medium text-ink">{@title}</h3>
        <div :if={@meta != []} class="ml-auto text-[12.5px] text-muted">{render_slot(@meta)}</div>
      </header>
      <div class="text-[13.5px] leading-5 text-ink-2">{render_slot(@inner_block)}</div>
      <div :if={@actions != []} class="flex flex-wrap items-center gap-2">
        {render_slot(@actions)}
      </div>
    </section>
    """
  end
end
