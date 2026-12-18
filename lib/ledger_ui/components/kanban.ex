defmodule LedgerUI.Components.Kanban do
  @moduledoc """
  Kanban board: a row of tinted columns holding cards that are dragged between them.

      <.kanban id="funnel" event="move" aria-label="Sales funnel" style="--cols:3">
        <.kanban_column id="col-open" list="open" label="Open" count={length(@open)} color="primary">
          <.kanban_card :for={card <- @open} id={"card-\#{card.id}"} item={card.id}>
            <b>{card.title}</b>
          </.kanban_card>
          <:empty>Drop here</:empty>
        </.kanban_column>
        <.kanban_lost label="Lost" count={3} list="lost" />
      </.kanban>

  Styled only with Tailwind utilities. The board is one `LedgerUI.Sortable` hook
  (`priv/static/ledger_ui/hooks/sortable.js`): columns (`data-part="kanban-column"`) are lists,
  cards (`data-part="kanban-card"`) are items, and a drop pushes `event` (to `target` when given) with
  `%{"id" => item, "from" => list, "to" => list, "index" => position}`. Nothing is moved in the
  browser: the server's render is the new order. `data-list`/`data-id` are only rendered when
  `list`/`item` are given; the hook falls back to the element ids.

  ## The Panelo card

  The column is a `bg-tray` tray (14px corner, 10px padding, 10px between cards, no border) and the card
  a `bg-panel` box with a `border-line-strong` border, a 12px corner, no shadow and 12px of padding.
  `kanban_card/1` can draw the whole card from its own parts: a top row (`:badges` and the `:menu` button
  at the right), `title`, `description` (two lines), `:meta` lines, `:subtasks`, and a footer with
  `:avatars` and `:counts`; the inner block still holds anything else. `tone` of `kanban_column/1` puts
  the 10px square of a tone before the column name.

      <.kanban_column id="col-prosp" list="prosp" label="Prospecção" count={5} tone="blue">
        <.kanban_card id="card-118" item="118" title="Revisão do pipeline Q4"
          description="Passar a previsão do Q4 negócio a negócio com os executivos de conta.">
          <:badges><.tag canvas size="sm">Em revisão</.tag></:badges>
          <:menu><.icon name="more-h" /></:menu>
          <:meta><.icon name="calendar" />17 set</:meta>
          <:avatars><.avatar_group size="22"><.avatar name="Alex Nogueira" size="22" /></.avatar_group></:avatars>
          <:counts><span><.icon name="message" />1</span></:counts>
        </.kanban_card>
      </.kanban_column>

  `drop_label` and `drop_tone` of `kanban_column/1` dress the dashed slot that shows where a dragged card lands
  (`drop_label="Drop in Doing" drop_tone="pos"`); `radius="md"` of `kanban_card/1` rounds the card to 8px
  instead of the 12px default.

  A column with a `limit` turns its pill and bar red (`data-wip="exceeded"`) when `count` goes over
  it. The board is `role="group"` when it has an `aria-label`. `--cols` in `style` sets the grid
  columns; without it the columns are 272px wide in a row that scrolls sideways (`fluid` shares
  the width instead).

  ## Long columns: scroll and infinite load

  A column grows with its cards. `scroll` on `kanban_column/1` makes the column itself the scroll box
  (thin scrollbar): the header, meta and progress stay fixed (sticky), only the cards scroll, and the drop
  slot and the edge auto-scroll of the hook keep working. Its height is `--lu-kanban-max-h` (set it with a
  `style` on a layout wrapper, e.g. `style="--lu-kanban-max-h: calc(100dvh - 12rem)"`; default
  `calc(100dvh - 14rem)`). `height="fill"` on `kanban/1` makes the board take the height of its container
  (`h-full min-h-0`; give the container a height, e.g. a flex column) and the columns `100%` of it.

  `more` adds, after the cards, a sentinel with `phx-viewport-bottom={on_more}` (LiveView watches the nearest
  scrolling ancestor: the column when it scrolls, the page otherwise) and a "Carregar mais" button as the
  click/keyboard fallback; `loading` swaps the button for a loading row while the app fetches. The sentinel
  is not a card (no `data-id`), so the hook never drags it and the drop slot lands before it.

      <div class="h-[calc(100dvh-8rem)]">
        <.kanban id="board" event="move" height="fill">
          <.kanban_column id="col-open" list="open" label="Open" count={@open_total} scroll
            more={@open_more?} on_more="load_more" more_target={@myself} loading={@loading == "open"}>
            <.kanban_card :for={c <- @open} id={"card-\#{c.id}"} item={c.id}><b>{c.title}</b></.kanban_card>
          </.kanban_column>
        </.kanban>
      </div>

  The same hook sorts any list: put `phx-hook="LedgerUI.Sortable"` on it with `data-list`,
  `data-event`, `data-group`, `data-handle`, `data-axis`, `data-target`, `data-disabled`; items
  carry `data-id`.
  """
  use LedgerUI.Component

  @colors ~w(neutral info warning primary accent success)
  @tones ~w(blue green yellow orange violet cyan red gray)

  @tone_squares %{
    "blue" => "bg-tone-blue-solid",
    "green" => "bg-tone-green-solid",
    "yellow" => "bg-tone-yellow-solid",
    "orange" => "bg-tone-orange-solid",
    "violet" => "bg-tone-violet-solid",
    "cyan" => "bg-tone-cyan-solid",
    "red" => "bg-tone-red-solid",
    "gray" => "bg-tone-gray-solid"
  }

  # the colour of the bar at the top of a column (`--kc`)
  @column_colors %{
    "neutral" => "[--kc:var(--lu-muted)]",
    "info" => "[--kc:var(--lu-info)]",
    "warning" => "[--kc:var(--lu-warn)]",
    "primary" => "[--kc:var(--lu-accent-600)]",
    "accent" => "[--kc:var(--lu-accent-400)]",
    "success" => "[--kc:var(--lu-pos)]"
  }

  @column "flex flex-col gap-2.5 rounded-lg bg-tray p-2.5 data-[disabled=true]:pointer-events-none data-[over]:-outline-offset-2 data-[over]:outline-2 data-[over]:outline-dashed data-[over]:outline-accent-500"

  @scroll "max-h-[var(--lu-kanban-col-h,var(--lu-kanban-max-h,calc(100dvh-14rem)))] overflow-y-auto overscroll-contain [scrollbar-width:thin] [scrollbar-color:var(--lu-line-strong)_transparent]"

  # ---------------------------------------------------------------------------
  # kanban
  # ---------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :event, :string, default: nil
  attr :target, :any, default: nil
  attr :group, :string, default: nil
  attr :disabled, :boolean, default: false

  attr :local, :boolean,
    default: false,
    doc: "The board moves the dropped card itself (and the counters), besides pushing `event`."

  attr :fluid, :boolean, default: false

  attr :height, :string,
    default: "auto",
    values: ~w(auto fill),
    doc:
      "`auto` is the height of the content; `fill` takes the height of the container (`h-full min-h-0`, one row of `minmax(0,1fr)`) and caps its `scroll` columns at 100% of it."

  attr :active, :string, default: nil, doc: "Phone mode: the column shown below 640px."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def kanban(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:classes, board_classes(assigns))
      |> assign(:attrs, board_attrs(assigns))

    assigns =
      settle(assigns, changed0,
        classes: [:rest, :fluid, :class, :height],
        attrs: [:rest, :event, :group, :disabled, :local, :active]
      )

    ~H"""
    <div
      id={@id}
      data-part="kanban"
      class={@classes}
      phx-hook="LedgerUI.Sortable"
      phx-target={@target}
      {@attrs}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp board_attrs(a) do
    a.rest
    |> put_attr(:"data-event", a.event)
    |> put_attr(:"data-group", a.group)
    |> put_attr(:"data-disabled", a.disabled && "true")
    |> put_attr(:"data-lu-local", a.local && "true")
    |> put_attr(:"data-phone", a.active)
    |> put_attr(:role, if(a.rest[:"aria-label"], do: "group"))
  end

  # With `--cols` in `style` the columns are a grid of that many tracks; without it they are a row
  # of fixed width cards that scrolls sideways.
  defp board_classes(a) do
    style = a.rest[:style]
    cols? = is_binary(style) and String.contains?(style, "--cols")

    cx([
      "grid gap-3 overflow-auto",
      if(cols?,
        do: "grid-cols-[repeat(var(--cols,3),minmax(220px,1fr))]",
        else: [
          "grid-cols-none grid-flow-col",
          if(a.fluid, do: "auto-cols-[minmax(0,1fr)]", else: "auto-cols-[272px]")
        ]
      ),
      a.height == "fill" && "h-full min-h-0 grid-rows-[minmax(0,1fr)] [--lu-kanban-col-h:100%]",
      "data-[phone]:snap-x data-[phone]:snap-mandatory data-[phone]:*:snap-start",
      "max-[639px]:data-[phone]:block max-[639px]:data-[phone]:overflow-visible max-[639px]:data-[phone]:*:not-data-[phone-active=true]:hidden max-[639px]:data-[phone]:*:data-[phone-active=true]:w-full",
      a.class
    ])
  end

  defp put_attr(map, _key, nil), do: map
  defp put_attr(map, _key, false), do: map
  defp put_attr(map, key, value), do: Map.put_new(map, key, value)

  # ---------------------------------------------------------------------------
  # kanban_column
  # ---------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :list, :string, default: nil
  attr :label, :string, required: true
  attr :count, :any, default: nil
  attr :count_label, :string, default: nil
  attr :over_limit, :boolean, default: false
  attr :hint, :string, default: "empty", values: ~w(empty always)
  attr :active, :boolean, default: false
  attr :color, :string, default: nil, values: [nil | @colors]

  attr :tone, :string,
    default: nil,
    values: [nil | @tones],
    doc:
      "A 10px square of this tone before the label (`tone-*-solid`), as in the Panelo board. Not the bar at the top of the column (`color`)."

  attr :limit, :integer, default: nil
  attr :meta, :string, default: nil
  attr :total, :string, default: nil
  attr :progress, :integer, default: nil
  attr :disabled, :boolean, default: false

  attr :scroll, :boolean,
    default: false,
    doc:
      "The column scrolls its cards (thin scrollbar) up to `--lu-kanban-max-h` (default `calc(100dvh - 14rem)`) or, in a `height=\"fill\"` board, up to the board; the header stays fixed."

  attr :more, :boolean,
    default: false,
    doc:
      "Renders the load-more sentinel after the cards (`phx-viewport-bottom={on_more}` plus a button)."

  attr :on_more, :any,
    default: nil,
    doc:
      "Event name (or `%JS{}`) of the sentinel: sent when it reaches the bottom of the scroll box and on click."

  attr :more_target, :any, default: nil, doc: "`phx-target` of `on_more`."

  attr :loading, :boolean,
    default: false,
    doc:
      "With `more`: shows the loading row instead of the button while the app fetches the next page."

  attr :more_label, :string,
    default: nil,
    doc:
      "Text of the load-more button; default from `LedgerUI.I18n` (\"Carregar mais\" / \"Load more\")."

  attr :loading_label, :string,
    default: nil,
    doc: "Text of the loading row; default from `LedgerUI.I18n` (\"Carregando\" / \"Loading\")."

  attr :locale, :string,
    default: nil,
    doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."

  attr :drop_label, :string,
    default: nil,
    doc:
      "The text of the dashed slot that shows where a dragged card lands in this column (e.g. `\"Drop in Doing\"`); `nil` leaves the slot empty."

  attr :drop_tone, :string,
    default: nil,
    values: [nil, "pos", "neg", "warn", "info"],
    doc: "Colour of that slot: border, text and a light tint; `nil` is the neutral dashed box."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :actions
  slot :icon
  slot :footer
  slot :inner_block

  slot :empty do
    attr :title, :string
    attr :icon, :string
  end

  def kanban_column(assigns) do
    changed0 = assigns.__changed__

    assigns =
      LedgerUI.I18n.texts(assigns,
        more_label: "kanban.more",
        loading_label: "common.loading"
      )

    exceeded? =
      assigns.over_limit or
        (is_integer(assigns.limit) and is_integer(assigns.count) and assigns.count > assigns.limit)

    pill = assigns.count_label || assigns.count

    assigns =
      assigns
      |> assign(
        :classes,
        cx([
          @column,
          assigns.color && ["shadow-[inset_0_3px_0_var(--kc)]", @column_colors[assigns.color]],
          assigns.disabled && "opacity-60",
          assigns.scroll && @scroll,
          assigns.class
        ])
      )
      |> assign(:head_class, head_class(assigns))
      |> assign(:attrs, column_attrs(assigns, exceeded?))
      |> assign(:pill, pill)
      |> assign(:exceeded?, exceeded?)
      |> assign(
        :show_empty?,
        assigns.empty != [] and (assigns.count == 0 or assigns.hint == "always")
      )
      |> assign(
        :bar_class,
        if(exceeded?, do: "[--c:var(--lu-neg)]", else: "[--c:var(--kc,var(--lu-accent-500))]")
      )

    assigns =
      settle(assigns, changed0,
        exceeded?: [:over_limit, :limit, :count],
        classes: [:color, :disabled, :class, :scroll],
        head_class: [:color, :scroll],
        attrs: [:rest, :list, :disabled, :active, :exceeded?, :drop_label, :drop_tone],
        pill: [:count_label, :count],
        show_empty?: [:empty, :count, :hint],
        bar_class: [:exceeded?]
      )

    ~H"""
    <div id={@id} data-part="kanban-column" class={@classes} {@attrs}>
      <%= if @scroll do %>
        <div data-part="kanban-column-head" class={@head_class}>
          <.column_head
            icon={@icon}
            actions={@actions}
            label={@label}
            tone={@tone}
            pill={@pill}
            exceeded?={@exceeded?}
            meta={@meta}
            total={@total}
            progress={@progress}
            bar_class={@bar_class}
          />
        </div>
      <% else %>
        <.column_head
          icon={@icon}
          actions={@actions}
          label={@label}
          tone={@tone}
          pill={@pill}
          exceeded?={@exceeded?}
          meta={@meta}
          total={@total}
          progress={@progress}
          bar_class={@bar_class}
        />
      <% end %>
      {render_slot(@inner_block)}
      <%= if @show_empty? do %>
        <%= for e <- @empty do %>
          <div
            :if={e[:title]}
            data-part="kanban-column-empty"
            class="flex flex-col items-center gap-1.5 px-6 py-8 text-center"
          >
            <span
              :if={e[:icon]}
              data-part="kanban-column-empty-icon"
              class="relative mb-2 grid size-14 place-items-center rounded-xl border border-line bg-sunken text-muted before:absolute before:-inset-2 before:rounded-2xl before:border before:border-dashed before:border-line-strong before:content-[''] after:absolute after:-inset-[18px] after:rounded-[30px] after:border after:border-dashed after:border-line-strong after:opacity-55 after:content-['']"
            ><.icon name={e[:icon]} size="lg" /></span>
            <b data-part="kanban-column-empty-title" class="text-[16px] font-semibold">{e[:title]}</b>
            <p
              data-part="kanban-column-empty-text"
              class="m-0 mb-2.5 max-w-[340px] text-sm text-muted"
            >
              {render_slot(e)}
            </p>
          </div>
          <div
            :if={!e[:title]}
            data-part="kanban-column-hint"
            class="grid h-16 place-items-center rounded-[12px] border-[1.5px] border-dashed border-line-strong text-[12.5px] text-muted"
          >
            {render_slot(e)}
          </div>
        <% end %>
      <% end %>
      {render_slot(@footer)}
      <div
        :if={@more}
        id={"#{@id}-more"}
        data-part="kanban-column-more"
        phx-viewport-bottom={@on_more}
        phx-target={@more_target}
        class="flex shrink-0 justify-center py-1"
      >
        <span
          :if={@loading}
          data-part="kanban-column-loading"
          role="status"
          class="animate-pulse py-1.5 text-xs text-muted"
        >{@loading_label}…</span>
        <button
          :if={!@loading}
          type="button"
          data-part="kanban-column-more-button"
          phx-click={@on_more}
          phx-target={@more_target}
          class="cursor-pointer rounded-md px-3 py-1.5 text-xs font-medium text-muted outline-none hover:bg-hover hover:text-ink focus-visible:shadow-focus-control"
        >{@more_label}</button>
      </div>
    </div>
    """
  end

  defp column_head(assigns) do
    ~H"""
    <div
      data-part="kanban-column-header"
      class="flex items-center gap-2 px-1.5 py-1 text-sm leading-5 font-medium"
    >
      <i
        :if={@tone}
        data-part="kanban-column-tone"
        aria-hidden="true"
        class={["inline-block size-2.5 flex-none rounded-[3px]", tone_square(@tone)]}
      ></i>{render_slot(@icon)}{@label}<span
        :if={@pill != nil}
        data-part="kanban-column-count"
        class={["font-normal tabular-nums", (@exceeded? && "text-neg") || "text-muted"]}
      >{@pill}</span><span data-part="kanban-column-spacer" class="min-w-0 flex-1"></span>{render_slot(
        @actions
      )}
    </div>
    <div
      :if={@meta || @total}
      data-part="kanban-column-meta"
      class="flex flex-wrap items-center justify-between gap-2.5 px-1.5 text-xs text-muted"
    >
      <span data-part="kanban-column-total">{@meta}</span><b class="font-bold">{@total}</b>
    </div>
    <div
      :if={@progress}
      data-part="kanban-column-progress"
      class={["mx-1.5 h-1 w-full overflow-hidden rounded-full bg-sunken", @bar_class]}
    >
      <i
        data-part="kanban-column-bar"
        class="block h-full rounded-full bg-(--c)"
        style={"width:#{@progress}%"}
      ></i>
    </div>
    """
  end

  defp tone_square(tone), do: @tone_squares[tone]

  defp head_class(a) do
    cx([
      "sticky top-0 z-10 -mx-2.5 -mt-2.5 flex flex-col gap-1.5 rounded-t-lg bg-tray px-2.5 pt-2.5 pb-1",
      a.color && "shadow-[inset_0_3px_0_var(--kc)]"
    ])
  end

  defp column_attrs(a, exceeded?) do
    a.rest
    |> put_attr(:"data-list", a.list)
    |> put_attr(:"data-wip", exceeded? && "exceeded")
    |> put_attr(:"data-disabled", a.disabled && "true")
    |> put_attr(:"data-phone-active", a.active && "true")
    |> put_attr(:"data-lu-drop-label", a.drop_label)
    |> put_attr(:"data-lu-drop-tone", a.drop_tone)
  end

  # ---------------------------------------------------------------------------
  # kanban_card
  # ---------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :item, :any, default: nil
  attr :risk, :boolean, default: false
  attr :dense, :boolean, default: false
  attr :grip, :boolean, default: false

  attr :radius, :string,
    default: "lg",
    values: ~w(md lg),
    doc:
      "`lg` is the 12px corner of the Panelo board (`rounded-[12px]`), the default; `md` is 8px (`rounded-sm`)."

  attr :title, :string,
    default: nil,
    doc: "The title of the card (14/20, weight 500), after the top row."

  attr :description, :string,
    default: nil,
    doc: "Under the title, 13px `text-muted`, clamped to two lines."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :actions
  slot :badges, doc: "The top row: tags or badges (`tag`, `badge`), at the left."
  slot :menu, doc: "The top row, at the right in `text-muted`: the \"more\" button of the card."
  slot :meta, doc: "A line of 13px `text-muted` (a date, a place), 14px icons. Repeatable."
  slot :subtasks, doc: "The line that opens the subtasks (\"Ver 2 subtarefas · 1/2\")."

  slot :avatars,
    doc: "The footer, at the left: an `avatar_group`. The footer has a `border-line` top."

  slot :counts, doc: "The footer, at the right: counts of comments and attachments."
  slot :inner_block, doc: "Free content, after the description and before the meta lines."

  def kanban_card(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:classes, card_classes(assigns))
      |> assign(:attrs, put_attr(assigns.rest, :"data-id", assigns.item))

    assigns =
      settle(assigns, changed0,
        classes: [:dense, :risk, :grip, :actions, :class, :radius],
        attrs: [:rest, :item]
      )

    ~H"""
    <div id={@id} data-part="kanban-card" class={@classes} {@attrs}>
      <div
        :if={@badges != [] or @menu != []}
        data-part="kanban-card-top"
        class="flex items-center gap-1.5"
      >
        {render_slot(@badges)}
        <span :if={@menu != []} data-part="kanban-card-menu" class="ml-auto inline-flex text-muted">
          {render_slot(@menu)}
        </span>
      </div>
      <h4
        :if={@title}
        data-part="kanban-card-title"
        class="m-0 text-sm leading-5 font-medium"
      >
        {@title}
      </h4>
      <p
        :if={@description}
        data-part="kanban-card-description"
        class="m-0 line-clamp-2 text-[13px] leading-[19px] text-muted"
      >
        {@description}
      </p>
      {render_slot(@inner_block)}
      <div
        :for={m <- @meta}
        data-part="kanban-card-meta"
        class="flex items-center gap-1.5 text-[13px] leading-5 text-muted [&_svg]:size-3.5"
      >
        {render_slot(m)}
      </div>
      <div
        :if={@subtasks != []}
        data-part="kanban-card-subtasks"
        class="flex items-center gap-1.5 text-[13px] leading-5 text-muted [&_small]:text-subtle [&_svg]:size-3.5"
      >
        {render_slot(@subtasks)}
      </div>
      <div
        :if={@avatars != [] or @counts != []}
        data-part="kanban-card-footer"
        class="mt-0.5 flex items-center gap-2 border-t border-line pt-2.5 text-[12.5px] text-muted"
      >
        {render_slot(@avatars)}
        <span
          :if={@counts != []}
          data-part="kanban-card-counts"
          class="ml-auto flex items-center gap-2.5 [&_span]:inline-flex [&_span]:items-center [&_span]:gap-[3px] [&_svg]:size-[13px]"
        >
          {render_slot(@counts)}
        </span>
      </div>
      <span
        :if={@grip}
        data-part="kanban-card-grip"
        aria-hidden="true"
        data-grip
        class="absolute top-2 right-2 text-xs leading-none tracking-[-2px] opacity-45"
      >
        ⋮⋮
      </span>
      <span
        :if={@actions != []}
        data-part="kanban-card-actions"
        data-card-actions
        class="absolute top-1.5 right-1.5"
      >
        {render_slot(@actions)}
      </span>
    </div>
    """
  end

  defp card_classes(a) do
    cx([
      "flex cursor-grab flex-col border border-line-strong bg-panel",
      if(a.radius == "lg", do: "rounded-[12px]", else: "rounded-sm"),
      if(a.dense, do: "gap-2 p-2", else: "gap-2.5 p-3"),
      a.risk && "shadow-[0_0_0_2px_var(--lu-warn)]",
      (a.grip or a.actions != []) && "relative",
      "data-[dragging]:opacity-35 data-[dragging]:outline-[1.5px] data-[dragging]:outline-dashed data-[dragging]:outline-line-strong",
      "[&_b]:text-sm [&_b]:leading-[19px] [&_b]:font-medium",
      a.class
    ])
  end

  # ---------------------------------------------------------------------------
  # kanban_lost
  # ---------------------------------------------------------------------------

  attr :label, :string, required: true
  attr :count, :integer, default: nil
  attr :meta, :string, default: nil
  attr :list, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :icon

  def kanban_lost(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:attrs, put_attr(assigns.rest, :"data-list", assigns.list))
      |> assign(
        :text,
        if(assigns.meta, do: assigns.label <> " · " <> assigns.meta, else: assigns.label)
      )

    assigns = settle(assigns, changed0, attrs: [:rest, :list], text: [:meta, :label])

    ~H"""
    <aside
      data-part="kanban-lost"
      class={[
        "flex w-[52px] flex-col items-center gap-2.5 rounded-lg bg-tray px-1.5 py-3 data-[over]:-outline-offset-2 data-[over]:outline-2 data-[over]:outline-dashed data-[over]:outline-accent-500",
        @class
      ]}
      aria-label={@label}
      {@attrs}
    >
      <span data-part="kanban-lost-icon" class="text-neg">
        {if @icon == [], do: icon_tag("x-circle"), else: render_slot(@icon)}
      </span>
      <span :if={@count} data-part="kanban-lost-count" class="text-xs tabular-nums text-muted">{@count}</span>
      <span
        data-part="kanban-lost-label"
        class="text-[13px] leading-[18px] text-muted [writing-mode:vertical-rl]"
      >{@text}</span>
    </aside>
    """
  end

  defp icon_tag(name) do
    assigns = %{name: name}
    ~H|<.icon name={@name} size="md" />|
  end
end
