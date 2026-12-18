defmodule LedgerUI.Components.RecordPage do
  @moduledoc """
  Record page: the sheet of one company or one contact, with its header, a timeline grouped by day or
  period and the panel of details (the blocks "Ficha da empresa" and "Ficha do contato" of the Panelo
  direction).

  A company (`variant="company"`, the default): a header with a logo, the name, a line of facts and the
  context chips; the `:tabs` row; the timeline (the inner block); and, in a column of 300px at the right
  separated by a divider, the `:details` panel.

      <.record_page title="Signetum" subtitle="Ferramentas dev · Feira de Santana, BA">
        <:chips>
          <.tag as="span" tone="green" variant="soft">Muito forte com Livia Saris</.tag>
        </:chips>
        <:tabs>
          <.tabs id="company-tabs" variant="underline" selected="activity">
            <:tab name="activity">Atividade</:tab>
            <:tab name="mails" count={3}>E-mails</:tab>
          </.tabs>
        </:tabs>

        <.record_timeline>
          <.record_group label="Próximas" tone="orange">
            <.record_event icon="calendar" tone="orange" time="Amanhã">
              <b>7 pessoas</b> foram convidadas para uma reunião
              <:card><.record_card>Signetum × NexusPro: planejamento do rollout</.record_card></:card>
            </.record_event>
          </.record_group>
        </.record_timeline>

        <:details>
          <.record_fields>
            <.record_field icon="globe" label="Domínio">signetum.com.br</.record_field>
          </.record_fields>
          <.record_label>Sobre</.record_label>
          <p>A Signetum entrega assinatura e gestão fiscal para PMEs.</p>
        </:details>
      </.record_page>

  A contact (`variant="contact"`): the header is a card with the `:avatar`, the name, the role and the
  `:actions` bar; below it three columns (`:left`, the inner block and `:right`, 300px · fluid · 300px)
  of `panel_card/1`.

      <.record_page variant="contact" title="Michael Ekström" subtitle="Cofundador na Lumora · Nova York">
        <:avatar><.avatar name="Michael Ekström" size="32" shape="rounded" /></:avatar>
        <:actions><.button variant="outline">Editar</.button></:actions>
        <:left>...<.panel_card /></:left>
        <.segmented id="contact-view" value="activity" options={[...]} class="w-full" />
        <:right>...</:right>
      </.record_page>

  The timeline is built with `record_timeline/1` (the column), `record_group/1` (the period: a tag, a
  line and a chevron), `record_event/1` (a boxed icon in the tone of the type, the people, the sentence
  with the names in weight 500, the time and, below, a `record_card/1`) and `record_toggle/1` ("Mostrar 3
  atividades futuras"). The details use `record_fields/1` with `record_field/1` (icon, label and value)
  and `record_label/1` (the small upper case title of a block). `record_activity/1` is the row of the
  activity list of a contact: an icon in a box of the tone, the type, the date and the text.

  Every part carries `data-part`: `record-page`, `record-header`, `record-details`, `record-timeline`,
  `record-group`, `record-event`, `record-card`, `record-fields`, `record-field`, `record-label` and
  `record-activity`.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Tag

  @tones ~w(blue green yellow orange violet cyan red gray)

  @solid %{
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid"
  }

  @face %{
    "blue" => "bg-tone-blue-bg text-tone-blue-fg",
    "green" => "bg-tone-green-bg text-tone-green-fg",
    "yellow" => "bg-tone-yellow-bg text-tone-yellow-fg",
    "orange" => "bg-tone-orange-bg text-tone-orange-fg",
    "violet" => "bg-tone-violet-bg text-tone-violet-fg",
    "cyan" => "bg-tone-cyan-bg text-tone-cyan-fg",
    "red" => "bg-tone-red-bg text-tone-red-fg",
    "gray" => "bg-tone-gray-bg text-tone-gray-fg"
  }

  # ---------------------------------------------------------------------------
  # record_page
  # ---------------------------------------------------------------------------

  attr :variant, :string, default: "company", values: ~w(company contact)
  attr :title, :string, required: true, doc: "The name of the company or of the person."

  attr :subtitle, :string,
    default: nil,
    doc: "The line under the name (the sector and the city, the role)."

  attr :icon, :string,
    default: "building",
    doc: "`company`: the icon of the logo box (without the `:logo` slot)."

  attr :details_title, :string,
    default: nil,
    doc: "`company`: the title of the details panel; default from `LedgerUI.I18n`."

  attr :details_label, :string,
    default: nil,
    doc: "`company`: the accessible name of the details panel."

  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :logo, doc: "`company`: replaces the logo box (40px, 10px corner, black)."
  slot :avatar, doc: "`contact`: the avatar of the header."

  slot :chips,
    doc: "`company`: the context chips at the right of the header (connection, last contact)."

  slot :actions, doc: "`contact`: the action bar at the right of the header."
  slot :tabs, doc: "`company`: the row of tabs under the header (`tabs variant=\"underline\"`)."
  slot :details, doc: "`company`: the panel of the right column."
  slot :left, doc: "`contact`: the left column (300px), cards of `panel_card/1`."
  slot :right, doc: "`contact`: the right column (300px)."
  slot :inner_block, required: true, doc: "`company`: the timeline. `contact`: the center column."

  def record_page(%{variant: "contact"} = assigns) do
    ~H"""
    <div
      data-part="record-page"
      data-variant="contact"
      class={["flex flex-col gap-4", @class]}
      {@rest}
    >
      <header
        data-part="record-header"
        class="flex flex-wrap items-center gap-4 rounded-lg border border-line-strong bg-panel p-4"
      >
        {render_slot(@avatar)}
        <div class="min-w-0">
          <h1 class="m-0 text-[22px] leading-7 font-semibold tracking-[-.02em] text-ink">{@title}</h1>
          <p :if={@subtitle} class="m-0 text-[13.5px] leading-5 text-muted">{@subtitle}</p>
        </div>
        <div :if={@actions != []} class="ml-auto flex flex-wrap items-center gap-2">
          {render_slot(@actions)}
        </div>
      </header>
      <div class="grid grid-cols-1 items-start gap-4 lg:grid-cols-[300px_minmax(0,1fr)_300px]">
        <div data-part="record-column" class="flex min-w-0 flex-col gap-3">
          {render_slot(@left)}
        </div>
        <div data-part="record-column" class="flex min-w-0 flex-col gap-3">
          {render_slot(@inner_block)}
        </div>
        <div data-part="record-column" class="flex min-w-0 flex-col gap-3">
          {render_slot(@right)}
        </div>
      </div>
    </div>
    """
  end

  def record_page(assigns) do
    assigns =
      LedgerUI.I18n.texts(assigns,
        details_title: "record_page.details",
        details_label: "record_page.details"
      )

    ~H"""
    <div
      data-part="record-page"
      data-variant="company"
      class={["grid grid-cols-1 gap-6 lg:grid-cols-[minmax(0,1fr)_300px]", @class]}
      {@rest}
    >
      <div class="flex min-w-0 flex-col gap-3.5">
        <header data-part="record-header" class="flex flex-wrap items-center gap-3.5">
          <%= if @logo != [] do %>
            {render_slot(@logo)}
          <% else %>
            <span
              data-part="record-logo"
              class="grid size-10 flex-none place-items-center rounded-md bg-inverse text-on-inverse"
            >
              <.icon name={@icon} class="size-5" />
            </span>
          <% end %>
          <div class="min-w-0">
            <h1 class="m-0 text-xl leading-7 font-semibold tracking-[-.02em] text-ink">{@title}</h1>
            <p :if={@subtitle} class="m-0 mt-0.5 text-[13px] leading-[18px] text-muted">
              {@subtitle}
            </p>
          </div>
          <div :if={@chips != []} class="ml-auto flex flex-wrap items-center gap-2">
            {render_slot(@chips)}
          </div>
        </header>
        {render_slot(@tabs)}
        {render_slot(@inner_block)}
      </div>
      <aside
        data-part="record-details"
        aria-label={@details_label}
        class="flex min-w-0 flex-col gap-3.5 lg:border-l lg:border-line lg:pl-5"
      >
        <h2 class="m-0 text-[15px] leading-5 font-semibold text-ink">{@details_title}</h2>
        {render_slot(@details)}
      </aside>
    </div>
    """
  end

  # ---------------------------------------------------------------------------
  # timeline
  # ---------------------------------------------------------------------------

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "`record_group/1`s, `record_event/1`s."

  def record_timeline(assigns) do
    ~H"""
    <div data-part="record-timeline" class={["flex flex-col", @class]} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :label, :string,
    required: true,
    doc: "The period: \"Próximas\", \"Esta semana\", \"Ontem\"."

  attr :tone, :string, default: "gray", values: @tones
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The events of the period."

  def record_group(assigns) do
    ~H"""
    <section data-part="record-group" class={@class} {@rest}>
      <div class="flex items-center gap-2.5 py-2.5 text-[12.5px]">
        <Tag.tag as="span" tone={@tone} variant="soft">{@label}</Tag.tag>
        <span class="h-px flex-1 bg-line" aria-hidden="true"></span>
        <.icon name="chevron-down" size="md" class="text-muted" />
      </div>
      {render_slot(@inner_block)}
    </section>
    """
  end

  attr :icon, :string,
    default: nil,
    doc: "The icon of the type of the event (in a 22px box of the tone)."

  attr :tone, :string,
    default: "blue",
    values: @tones,
    doc: "The colour of the type: a meeting orange, a file blue, an e-mail violet."

  attr :time, :string, default: nil, doc: "\"Amanhã\", \"2 h atrás\"; at the right of the row."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :people, doc: "An `avatar` (20px) or an `avatar_group` before the sentence."

  slot :inner_block,
    required: true,
    doc: "The sentence; a `<b>` is a name or an object (weight 500)."

  slot :card, doc: "A `record_card/1` under the sentence (a meeting, a comment, an e-mail)."

  def record_event(assigns) do
    ~H"""
    <div data-part="record-event" class={@class} {@rest}>
      <div class="flex min-h-[38px] items-center gap-2 text-[13.5px] text-ink [&_b]:font-medium">
        <span
          :if={@icon}
          data-part="record-event-icon"
          class={[
            "grid size-[22px] flex-none place-items-center rounded-xs text-white",
            solid(@tone)
          ]}
        >
          <.icon name={@icon} size="sm" class="size-3" />
        </span>
        {render_slot(@people)}
        <span class="min-w-0">{render_slot(@inner_block)}</span>
        <span :if={@time} class="ml-auto pl-2 text-[12.5px] whitespace-nowrap text-muted">{@time}</span>
      </div>
      <div :if={@card != []} class="mt-1 mb-2 ml-[30px]">
        {render_slot(@card)}
      </div>
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def record_card(assigns) do
    ~H"""
    <div
      data-part="record-card"
      class={[
        "rounded-[12px] border border-line-strong bg-panel px-3.5 py-3 text-[13.5px] leading-5 text-ink [&_h5]:m-0 [&_h5]:mt-1.5 [&_h5]:mb-0.5 [&_h5]:text-sm [&_h5]:font-medium [&_p]:m-0 [&_p]:text-[13px] [&_p]:text-muted",
        @class
      ]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(type disabled)
  slot :inner_block, required: true

  def record_toggle(assigns) do
    ~H"""
    <button
      type="button"
      data-part="record-toggle"
      class={[
        "flex min-h-[38px] cursor-pointer items-center gap-2 border-0 bg-transparent p-0 text-[13px] text-muted hover:text-ink focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring",
        @class
      ]}
      {@rest}
    >
      <.icon name="chevron-down" size="md" />
      {render_slot(@inner_block)}
    </button>
    """
  end

  # ---------------------------------------------------------------------------
  # details
  # ---------------------------------------------------------------------------

  attr :meta, :string,
    default: nil,
    doc: "A fact at the right, not in upper case (\"Fechado 2 dez\")."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def record_label(assigns) do
    ~H"""
    <div
      data-part="record-label"
      class={[
        "flex items-center justify-between text-[11px] leading-4 font-medium tracking-[.06em] text-muted uppercase",
        @class
      ]}
      {@rest}
    >
      {render_slot(@inner_block)}
      <span :if={@meta} class="tracking-normal normal-case">{@meta}</span>
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "`record_field/1`s."

  def record_fields(assigns) do
    ~H"""
    <dl
      data-part="record-fields"
      class={["m-0 grid grid-cols-[110px_minmax(0,1fr)] items-center gap-y-2.5 text-[13.5px]", @class]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </dl>
    """
  end

  attr :label, :string, required: true
  attr :icon, :string, default: nil
  slot :inner_block, required: true, doc: "The value (text, tags, an avatar and a name)."

  def record_field(assigns) do
    ~H"""
    <dt data-part="record-field" class="flex items-center gap-1.5 text-muted">
      <.icon :if={@icon} name={@icon} size="sm" class="flex-none" />{@label}
    </dt>
    <dd class="m-0 flex flex-wrap items-center gap-1.5 text-ink">{render_slot(@inner_block)}</dd>
    """
  end

  # ---------------------------------------------------------------------------
  # activity list of a contact
  # ---------------------------------------------------------------------------

  attr :icon, :string, required: true
  attr :tone, :string, default: "violet", values: @tones
  attr :title, :string, required: true, doc: "The type: \"Chamada\", \"Reunião\"."
  attr :meta, :string, default: nil, doc: "The date, after the type."
  attr :divider, :boolean, default: true
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "The text of the activity."

  def record_activity(assigns) do
    ~H"""
    <div
      data-part="record-activity"
      class={["flex gap-3 py-3 text-[13.5px]", @divider && "border-b border-line", @class]}
      {@rest}
    >
      <span class={["grid size-[34px] flex-none place-items-center rounded-[9px]", face(@tone)]}>
        <.icon name={@icon} size="md" />
      </span>
      <div class="min-w-0">
        <b class="font-medium text-ink">{@title}</b>
        <span :if={@meta} class="ml-2 text-[12.5px] text-muted">{@meta}</span>
        <p :if={@inner_block != []} class="m-0 mt-1 text-ink-2">{render_slot(@inner_block)}</p>
      </div>
    </div>
    """
  end

  defp solid(tone), do: @solid[tone]
  defp face(tone), do: @face[tone]
end
