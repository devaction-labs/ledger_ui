defmodule LedgerUI.Components.Pagination do
  @moduledoc """
  Pagination: the canvas pager (`shape` `canvas`, `rounded` or `pill`) or the classic bar of
  buttons (`shape="classic"`), in three sizes. Styled only with Tailwind utilities; every part
  carries `data-part` (`pagination`, `pagination-page`, `pagination-arrow`, `pagination-ellipsis`,
  `pagination-footer`, `pagination-summary`, `pagination-size`...).

      <.pagination page={@page} total_pages={10} patch={&"/orders?page=\#{&1}"} />
      <.pagination page={@page} total_pages={10} on_change="paginate" shape="pill" />

  Each page is a link when `patch`, `navigate` or `href` is given (a function from the page number
  to a path); otherwise a button pushing `on_change` with `%{"page" => "3"}` (to `target`). With
  neither, the pager is display-only (plain `span`s). Pages far from the current one collapse
  into `…`: `siblings` pages on each side of the current one and `boundaries` at each end.

  A list footer: `total_entries` and `page_size` add the "Showing 1–15 of 128" summary (and work
  out `total_pages`), `page_sizes` a rows-per-page select in its own `<form>` pushing
  `on_page_size` with `%{"page_size" => "30"}`. With a summary, a select or an `:aside` the root
  is a `lu-row` around the pages.

  The canvas shapes style `> span`, so interactive pages are `span`s holding the
  button or link. `summary` defaults to "Showing %{first}–%{last} of %{total}" when
  `total_entries` is given; an explicit `summary` is shown as-is without it.
  Accessibility, rendered server-side: the current page carries `aria-current="page"` (on the
  link/button, or on the `span` when the pager is display-only), every page and arrow has an
  `aria-label` (`page_label`, `prev_label`, `next_label`), the summary is `role="status"`.
  `shape="rounded"` follows the canvas: 8px corners on the pages and arrows and, with `total_entries`
  and no `summary`, the short summary "1–8 of 120 <summary_label>" (`pagination.summary_short`). It has
  no page size select unless `page_sizes` is given.
  `shape="classic"` is an addition to the README.

  `shape="compact"` is the pager of long lists: the previous arrow, `page / total` in mono and the
  next arrow (no page numbers), e.g. `‹ 1 / 8.775 ›`. With one page both arrows are disabled
  (`aria-disabled="true"`). The current page text carries `aria-current="page"`.

  Numbers in the summary and in the compact pager use the thousands separator of the locale
  (`105.299` in `pt_BR`, `105,299` in `en`). Without `summary` the summary is the translated
  `pagination.summary` ("Mostrando 1–15 de 128" in `pt_BR`). To put text from the app in front
  (`1 selecionado ·`) write it in the `summary` template: `summary="1 selecionado · %{shown} de %{total}"`.

  `arrow_text` writes the text next to the arrows, in the markup: "‹ Previous" before the pages and "Next ›"
  after them (the arrows go to the sides, as with `arrows_at="sides"`). `prev_label` and `next_label` are
  that text (default `pagination.arrow_prev`/`pagination.arrow_next`: "Previous"/"Next", "Anterior"/"Próxima")
  and, as the text is visible, also the accessible name: the arrow has no separate `aria-label`. Without
  `arrow_text` they stay the `aria-label` of the icon-only arrow ("Previous page"). It does not apply to
  `shape="compact"`. The list footer "1–9 de 1.284 empenhos" on the left is the summary of `shape="rounded"`
  (`total_entries`, `page_size` and `summary_label`), with the pages at the right:

      <.pagination shape="rounded" arrow_text page={1} page_size={9} total_entries={1284}
        summary_label="empenhos" patch={&"/empenhos?page=\#{&1}"} />

  `arrow_icon="arrow"` draws the arrows as ← → (the `arrow-left`/`arrow-right` icons) instead of ‹ ›, and
  `arrow_frame={false}` takes the box (border) off the arrows of the canvas pager, keeping their size, click
  area and focus. Both work with `arrow_text` and `arrows_at="sides"`:

      <.pagination shape="rounded" arrows_at="sides" arrow_icon="arrow" arrow_frame={false}
        page={1} total_pages={9} patch={&"/empenhos?page=\#{&1}"} />

  `shape="outline"` is the pager without boxes: loose numbers (only the current page has a 1px outline and
  an 8px radius), loose arrows (no box, dimmed to 45% at the ends, always at the sides of the pages) and a
  `···` that on hover turns into a jump of 5 pages (a link or button to page +-5, when the pager is
  interactive). `size` is 28 / 32 / 36px (`sm` / `md` / `lg`, radius 7 / 8 / 10). `total_entries` writes the
  total at the left, muted, with the number in `ink` ("Total of **50** items", `pagination.total`); with
  `summary_label` the range form "**1–10** of 128 customers" (`pagination.summary_outline`). A `summary`
  template can bold a part with `**...**`. The rows-per-page select (`page_sizes`) has 32px and an 8px radius.
  `arrow_text` and `arrow_frame` have no effect on it. `loop` (give `page={0}`) makes the numbers between the
  boundaries (up to 5) take the current look in turn (`lu-pgo-on`, 7.5s, 1.5s apart, a step each; never the
  current page); with `prefers-reduced-motion` there is no animation.

  `page_size_at` places the page size select: `end` (default, after the pages), `summary` (right
  after the summary) or `before` (before the pages). With an `id`, the select's form is
  `"\#{id}-size-form"` and the select `"\#{id}-page-size"`.
  """
  use LedgerUI.Component

  @shapes ~w(canvas rounded pill classic compact outline)

  # the button or link inside a page of the canvas pager: it fills the page
  @reset "grid h-full min-w-full cursor-pointer place-items-center border-0 bg-transparent p-0 no-underline"

  # canvas pager: a page / the current page / an arrow, per shape and size
  @pager_font %{"sm" => "text-[12px]", "md" => "text-[13px]", "lg" => "text-[14px]"}
  @page_dims %{
    "sm" => "min-w-[26px] h-[26px]",
    "md" => "min-w-8 h-8",
    "lg" => "min-w-10 h-10"
  }
  @page_off "text-ink-2"
  @page_on %{
    "canvas" => "bg-ink text-on-inverse font-semibold",
    "rounded" =>
      "bg-panel text-ink font-semibold shadow-[0_0_0_1px_var(--lu-line-strong),var(--lu-shadow-xs)]",
    "pill" => "bg-accent text-accent-foreground font-semibold"
  }
  @arrow_dims %{
    "sm" => "min-w-[26px] h-[26px]",
    "md" => "min-w-7 h-7",
    "lg" => "min-w-10 h-10"
  }

  @arrow_h %{"sm" => "h-[26px]", "md" => "h-7", "lg" => "h-10"}

  # classic bar: the button of a page, and the ghost icon button of the arrows
  @classic_base "inline-grid h-8 min-w-8 cursor-pointer place-items-center rounded-md midone:rounded-sm border-0 bg-transparent px-2 text-[13.5px] text-ink-2 tabular-nums no-underline hover:bg-hover"
  # the current page is the one with `aria-current="page"` (links and buttons)
  @classic_on "aria-[current=page]:bg-panel aria-[current=page]:font-semibold aria-[current=page]:text-ink aria-[current=page]:shadow-[0_0_0_1px_var(--lu-line-strong),var(--lu-shadow-xs)]"
  @classic_page @classic_base <> " " <> @classic_on
  # the arrows are buttons like the pages (the original `lu-btn` ghost icon ones take the bar's rules)
  @classic_arrow @classic_base <>
                   " disabled:cursor-not-allowed disabled:opacity-45 disabled:hover:bg-transparent [&_svg]:size-4"

  # `arrow_text`: the arrow grows to its text (an icon and a word, side by side)
  @reset_text "flex h-full min-w-full cursor-pointer items-center justify-center gap-1.5 border-0 bg-transparent p-0 whitespace-nowrap no-underline"
  @classic_arrow_text "inline-flex h-8 cursor-pointer items-center gap-1.5 rounded-md midone:rounded-sm border-0 bg-transparent px-2.5 text-[13.5px] whitespace-nowrap text-ink-2 no-underline hover:bg-hover disabled:cursor-not-allowed disabled:opacity-45 disabled:hover:bg-transparent [&_svg]:size-4"

  @size_select "h-8 min-w-0 rounded-md border border-line-strong bg-panel px-2.5 text-ink transition-[border-color,box-shadow] hover:border-[color-mix(in_oklab,var(--lu-line-strong)_60%,var(--lu-muted))] focus-within:border-focus-ring focus-visible:outline-none focus-visible:shadow-focus-control"

  # `shape="outline"`: numbers and arrows without a box, the current page with a 1px outline
  @outline_reset @reset <> " outline-none"
  @outline_base "box-border grid place-items-center border bg-transparent px-1.5 font-medium transition-[background-color,color,border-color] duration-150 hover:bg-hover hover:text-ink has-[:focus-visible]:border-accent-500 has-[:focus-visible]:text-ink has-[:focus-visible]:shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-accent-500)_30%,transparent)]"
  @outline_off_page "border-transparent text-ink-2"
  @outline_on "border-[color-mix(in_oklab,var(--lu-ink)_38%,transparent)] text-ink font-semibold"
  @outline_dims %{
    "sm" => "min-w-7 h-7 rounded-[7px] text-[13px]",
    "md" => "min-w-8 h-8 rounded-[8px] text-[14px]",
    "lg" => "min-w-9 h-9 rounded-[10px] text-[15px]"
  }
  @outline_gap %{"sm" => "gap-0.5", "md" => "gap-1", "lg" => "gap-1.5"}
  @outline_off "border-transparent pointer-events-none text-[color-mix(in_oklab,var(--lu-muted)_45%,transparent)]"
  @size_select_outline "h-8 min-w-0 rounded-[8px] border border-line-strong bg-panel pr-2.5 pl-3 text-[14px] text-ink shadow-xs transition-[border-color,box-shadow] hover:border-[color-mix(in_oklab,var(--lu-line-strong)_60%,var(--lu-muted))] focus-within:border-focus-ring focus-visible:outline-none focus-visible:shadow-focus-control"

  attr :page, :integer, required: true
  attr :total_pages, :integer, default: nil
  attr :total_entries, :integer, default: nil
  attr :page_size, :integer, default: nil
  attr :page_sizes, :list, default: []
  attr :on_page_size, :any, default: nil
  attr :summary, :string, default: nil

  attr :summary_label, :string,
    default: nil,
    doc:
      "`shape=\"rounded\"` with `total_entries`: the noun after the short summary (\"1–8 of 120 orders\"); the template can use `%{label}`."

  attr :page_size_label, :string, default: nil
  attr :page_size_aria, :string, default: nil
  attr :siblings, :integer, default: 1
  attr :boundaries, :integer, default: 1
  attr :patch, :any, default: nil
  attr :navigate, :any, default: nil
  attr :href, :any, default: nil
  attr :on_change, :any, default: nil
  attr :target, :any, default: nil
  attr :divided, :boolean, default: false

  attr :loop, :boolean,
    default: false,
    doc:
      "The animated mock: pages 1-4 (`outline`: the first 5 numbers between the boundaries) take the current look in turn (give `page={0}`)."

  attr :shape, :string, default: "canvas", values: @shapes

  attr :variant, :string,
    default: nil,
    values: [nil | @shapes],
    doc: "The same as `shape`; it wins when given."

  attr :size, :string, default: "md", values: ~w(sm md lg)
  attr :arrows, :boolean, default: true

  attr :page_size_at, :string,
    default: "end",
    values: ~w(end summary before),
    doc:
      "Where the page size select goes: `end` (after the pages), `summary` (right after the summary) or `before` (before the pages)."

  attr :arrows_at, :string,
    default: "end",
    values: ~w(end sides),
    doc:
      "Where the arrows go in the canvas pager: `end` (the bundle: both after the pages) or `sides` (previous before the pages, next after them, as in the classic bar)."

  attr :arrow_text, :boolean,
    default: false,
    doc:
      "Writes the text next to the arrows (\"Previous\" / \"Next\"; `prev_label` and `next_label` change it) and puts the arrows at the sides of the pages. The text is the accessible name. No effect on `shape=\"compact\"`."

  attr :arrow_icon, :string,
    default: "chevron",
    values: ~w(chevron arrow),
    doc:
      "The icon of the arrows: `chevron` (‹ ›) or `arrow` (← →, the `arrow-left`/`arrow-right` icons)."

  attr :arrow_frame, :boolean,
    default: true,
    doc:
      "`false` takes the box (border) off the arrows of the canvas pager, keeping their size, click area and focus. No effect on `shape=\"classic\"` (already without box) and `shape=\"compact\"`."

  attr :prev_label, :string,
    default: nil,
    doc:
      "`aria-label` of the previous arrow; with `arrow_text` the visible text of the arrow (and its name)."

  attr :next_label, :string,
    default: nil,
    doc:
      "`aria-label` of the next arrow; with `arrow_text` the visible text of the arrow (and its name)."

  attr :page_label, :string, default: nil

  attr :page_attrs, :any,
    default: nil,
    doc:
      "Function from a page number (or `:ellipsis`) to extra attrs (`%{style: ..., class: ...}`) of its item, e.g. for staggered animations."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :aside

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def pagination(assigns) do
    changed0 = assigns.__changed__

    text? =
      assigns.arrow_text and (assigns.variant || assigns.shape) not in ["compact", "outline"]

    assigns =
      I18n.texts(assigns,
        page_size_label: "pagination.page_size",
        page_size_aria: "pagination.rows_per_page",
        prev_label: if(text?, do: "pagination.arrow_prev", else: "pagination.prev_page"),
        next_label: if(text?, do: "pagination.arrow_next", else: "pagination.next_page"),
        page_label: "pagination.page"
      )

    assigns = assign(assigns, :shape, assigns.variant || assigns.shape)
    total = total_pages(assigns)
    page = min(assigns.page, total)

    footer? =
      assigns.summary != nil or assigns.total_entries != nil or assigns.page_sizes != [] or
        assigns.aside != []

    assigns =
      assigns
      |> assign(:footer?, footer?)
      |> assign(:single?, total <= 1)
      |> assign(:pages, if(assigns.shape == "compact", do: [], else: pages(page, total, assigns)))
      |> assign(:nav_class, nav_class(assigns, footer?))
      |> assign(:nav_rest, if(footer?, do: %{}, else: assigns.rest))
      |> assign(:summary_text, summary_text(assigns, page))
      |> assign(:summary_parts, summary_parts(assigns, summary_text(assigns, page)))
      |> assign(:summary_class, summary_class(assigns.shape))
      |> assign(:current_text, current_text(assigns, page, total))
      |> assign(:form_id, assigns.rest[:id] && "#{assigns.rest[:id]}-size-form")
      |> assign(:select_id, assigns.rest[:id] && "#{assigns.rest[:id]}-page-size")
      |> assign(:summary_role, if(assigns.total_entries, do: "status"))
      |> assign(:ellipsis_attrs, extra_attrs(assigns.page_attrs, :ellipsis)[:attrs] || %{})
      |> assign(
        :prev,
        arrow(assigns, page - 1, page > 1, assigns.prev_label, arrow_icon(assigns, "left"))
      )
      |> assign(
        :next,
        arrow(assigns, page + 1, page < total, assigns.next_label, arrow_icon(assigns, "right"))
      )
      |> assign(
        :arrows_at_eff,
        if(assigns.arrow_text or assigns.shape == "outline", do: "sides", else: assigns.arrows_at)
      )
      |> assign(:sizes, Enum.map(assigns.page_sizes, &size_option(&1, assigns)))
      |> assign(:row_class, row_class(assigns.shape, assigns.class))
      |> assign(:size_select, size_select(assigns.shape))

    # What reads the locale of the process (when `locale` is not given) is not listed.
    nav = [:patch, :navigate, :href, :on_change]
    count = [:total_pages, :total_entries, :page_size]

    assigns =
      settle(
        assigns,
        changed0,
        [
          shape: [:variant],
          footer?: [:summary, :total_entries, :page_sizes, :aside],
          single?: count,
          pages:
            [:shape, :page, :siblings, :boundaries, :page_label, :page_attrs, :loop, :divided] ++
              count ++ nav,
          nav_class: [:shape, :size, :footer?, :class],
          summary_class: [:shape],
          nav_rest: [:footer?, :rest],
          form_id: [:rest],
          select_id: [:rest],
          summary_role: [:total_entries],
          ellipsis_attrs: [:page_attrs],
          arrows_at_eff: [:arrow_text, :arrows_at, :shape],
          prev: [:page, :prev_label, :target, :arrow_text, :arrow_icon, :shape] ++ count ++ nav,
          next: [:page, :next_label, :target, :arrow_text, :arrow_icon, :shape] ++ count ++ nav,
          sizes: [:page_sizes, :page_size, :page_size_label],
          row_class: [:shape, :class],
          size_select: [:shape]
        ] ++
          if(assigns.locale,
            do: [
              summary_text: [:summary, :page, :shape, :summary_label] ++ count ++ [:locale],
              summary_parts: [:summary, :page, :shape, :summary_label] ++ count ++ [:locale],
              current_text: [:shape, :page] ++ count ++ [:locale]
            ],
            else: []
          )
      )

    ~H"""
    <div :if={@footer?} data-part="pagination-footer" class={@row_class} {@rest}>
      <span
        :if={@summary_text && @shape != "outline"}
        data-part="pagination-summary"
        class={@summary_class}
        role={@summary_role}
      >{@summary_text}</span>
      <span
        :if={@summary_text && @shape == "outline"}
        data-part="pagination-summary"
        class={@summary_class}
        role={@summary_role}
      ><%= for {text, bold?} <- @summary_parts do %>
        <b :if={bold?} class="font-medium text-ink">{text}</b>
        <%= if !bold? do %>
          {text}
        <% end %>
      <% end %></span>
      <.size_form
        :if={@sizes != [] and @page_size_at == "summary"}
        sizes={@sizes}
        on_page_size={@on_page_size}
        target={@target}
        aria_label={@page_size_aria}
        class={@size_select}
        form_id={@form_id}
        select_id={@select_id}
      />
      <span data-part="pagination-spacer" class="min-w-0 flex-1"></span>
      {render_slot(@aside)}
      <.size_form
        :if={@sizes != [] and @page_size_at == "before"}
        sizes={@sizes}
        on_page_size={@on_page_size}
        target={@target}
        aria_label={@page_size_aria}
        class={@size_select}
        form_id={@form_id}
        select_id={@select_id}
      />
      <.pager
        :if={!(@single? and @aside != [])}
        shape={@shape}
        size={@size}
        class={@nav_class}
        rest={@nav_rest}
        pages={@pages}
        arrows={@arrows}
        arrows_at={@arrows_at_eff}
        arrow_text={@arrow_text}
        arrow_frame={@arrow_frame}
        prev={@prev}
        next={@next}
        on_change={@on_change}
        target={@target}
        ellipsis_attrs={@ellipsis_attrs}
        current_text={@current_text}
      />
      <.size_form
        :if={@sizes != [] and @page_size_at == "end"}
        sizes={@sizes}
        on_page_size={@on_page_size}
        target={@target}
        aria_label={@page_size_aria}
        class={@size_select}
        form_id={@form_id}
        select_id={@select_id}
      />
    </div>
    <.pager
      :if={!@footer?}
      shape={@shape}
      size={@size}
      class={@nav_class}
      rest={@nav_rest}
      pages={@pages}
      arrows={@arrows}
      arrows_at={@arrows_at_eff}
      arrow_text={@arrow_text}
      arrow_frame={@arrow_frame}
      prev={@prev}
      next={@next}
      on_change={@on_change}
      target={@target}
      ellipsis_attrs={@ellipsis_attrs}
      current_text={@current_text}
    />
    """
  end

  attr :sizes, :list, required: true
  attr :on_page_size, :any, required: true
  attr :target, :any, required: true
  attr :aria_label, :string, required: true
  attr :class, :string, required: true
  attr :form_id, :string, default: nil
  attr :select_id, :string, default: nil

  defp size_form(assigns) do
    ~H"""
    <form id={@form_id} phx-change={@on_page_size} phx-target={@target}>
      <select
        id={@select_id}
        data-part="pagination-size"
        name="page_size"
        aria-label={@aria_label}
        class={@class}
      >
        <option :for={s <- @sizes} value={s.value} selected={s.selected}>{s.label}</option>
      </select>
    </form>
    """
  end

  attr :shape, :string, required: true
  attr :size, :string, required: true
  attr :class, :any, required: true
  attr :rest, :any, required: true
  attr :pages, :list, required: true
  attr :arrows, :boolean, required: true
  attr :arrows_at, :string, default: "end"
  attr :arrow_text, :boolean, default: false
  attr :arrow_frame, :boolean, default: true
  attr :prev, :map, required: true
  attr :next, :map, required: true
  attr :on_change, :any, required: true
  attr :target, :any, required: true
  attr :ellipsis_attrs, :map, default: %{}
  attr :current_text, :string, default: nil

  defp pager(%{shape: "compact"} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      assign(assigns,
        reset: @reset,
        arrow_class: arrow_class("compact", assigns.size)
      )

    assigns = settle(assigns, changed0, reset: [], arrow_class: [:size])

    ~H"""
    <div data-part="pagination" class={@class} {@rest}>
      <span
        :if={@arrows}
        data-part="pagination-arrow"
        class={[@arrow_class, !@prev.enabled? && "opacity-45"]}
        aria-disabled={!@prev.enabled? && "true"}
      ><.arrow_body arrow={@prev} reset={@reset} /></span>
      <span data-part="pagination-current" class="px-1.5 text-ink" aria-current="page">{@current_text}</span>
      <span
        :if={@arrows}
        data-part="pagination-arrow"
        class={[@arrow_class, !@next.enabled? && "opacity-45"]}
        aria-disabled={!@next.enabled? && "true"}
      ><.arrow_body arrow={@next} reset={@reset} /></span>
    </div>
    """
  end

  defp pager(%{shape: "outline"} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      assign(assigns,
        reset: @outline_reset,
        page_off: @outline_off_page,
        outline_on: @outline_on,
        page_class: [@outline_base, @outline_dims[assigns.size]],
        arrow_class: [@outline_base, @outline_dims[assigns.size], "[&_svg]:size-4"]
      )

    assigns =
      settle(assigns, changed0,
        reset: [],
        page_off: [],
        outline_on: [],
        page_class: [:size],
        arrow_class: [:size]
      )

    ~H"""
    <div data-part="pagination" class={@class} {@rest}>
      <.outline_arrow :if={@arrows} arrow={@prev} class={@arrow_class} reset={@reset} />
      <%= for p <- @pages do %>
        <span
          :if={p[:ellipsis]}
          data-part="pagination-ellipsis"
          class={[@page_class, "group/el border-transparent font-semibold tracking-[1px] text-muted"]}
          {@ellipsis_attrs}
        >
          <%= if p.interactive? do %>
            <.outline_jump p={p} reset={@reset} on_change={@on_change} target={@target} />
          <% else %>
            ···
          <% end %>
        </span>
        <span
          :if={!p[:ellipsis]}
          data-part="pagination-page"
          class={cx([@page_class, if(p.on?, do: @outline_on, else: @page_off), p.class])}
          aria-current={!p.interactive? && p.on? && "page"}
          {p.attrs}
        >
          <%= cond do %>
            <% !p.interactive? -> %>
              {p.page}
            <% p.link != %{} -> %>
              <a
                data-part="pagination-link"
                class={@reset}
                aria-label={p.label}
                aria-current={p.on? && "page"}
                {p.link}
              >{p.page}</a>
            <% true -> %>
              <button
                data-part="pagination-button"
                type="button"
                class={@reset}
                aria-label={p.label}
                aria-current={p.on? && "page"}
                phx-click={@on_change}
                phx-value-page={p.page}
                phx-target={@target}
              >{p.page}</button>
          <% end %>
        </span>
      <% end %>
      <.outline_arrow :if={@arrows} arrow={@next} class={@arrow_class} reset={@reset} />
    </div>
    """
  end

  defp pager(%{shape: "classic"} = assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, page: @classic_page)
    assigns = settle(assigns, changed0, page: [])

    ~H"""
    <div data-part="pagination" class={@class} data-lu-single {@rest}>
      <.classic_arrow :if={@arrows} arrow={@prev} />
      <%= for p <- @pages do %>
        <button :if={p == :ellipsis} data-part="pagination-ellipsis" type="button" class={@page}>…</button>
        <a
          :if={p != :ellipsis and p.link != %{}}
          data-part="pagination-page"
          class={@page}
          aria-label={p.label}
          aria-current={p.on? && "page"}
          {p.link}
        >{p.page}</a>
        <button
          :if={p != :ellipsis and p.link == %{}}
          data-part="pagination-page"
          class={@page}
          type="button"
          aria-label={p.label}
          aria-current={p.on? && "page"}
          phx-click={@on_change}
          phx-value-page={p.page}
          phx-target={@target}
        >{p.page}</button>
      <% end %>
      <.classic_arrow :if={@arrows} arrow={@next} />
    </div>
    """
  end

  defp pager(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assign(assigns,
        reset: @reset,
        arrow_reset: if(assigns.arrow_text, do: @reset_text, else: @reset),
        page_off: @page_off,
        page_class: page_class(assigns.shape, assigns.size),
        on_class: @page_on[assigns.shape],
        arrow_class:
          arrow_class(assigns.shape, assigns.size, assigns.arrow_text, assigns.arrow_frame)
      )

    assigns =
      settle(assigns, changed0,
        reset: [],
        arrow_reset: [:arrow_text],
        page_off: [],
        page_class: [:shape, :size],
        on_class: [:shape],
        arrow_class: [:shape, :size, :arrow_text, :arrow_frame]
      )

    ~H"""
    <div data-part="pagination" class={@class} {@rest}>
      <span :if={@arrows and @arrows_at == "sides"} data-part="pagination-arrow" class={@arrow_class}><.arrow_body
        arrow={@prev}
        reset={@arrow_reset}
      /></span>
      <%= for p <- @pages do %>
        <span
          :if={p == :ellipsis}
          data-part="pagination-ellipsis"
          class={[@page_class, @page_off]}
          {@ellipsis_attrs}
        >…</span>
        <span
          :if={p != :ellipsis}
          data-part="pagination-page"
          class={cx([@page_class, if(p.on?, do: @on_class, else: @page_off), p.class])}
          aria-current={!p.interactive? && p.on? && "page"}
          {p.attrs}
        >
          <%= cond do %>
            <% !p.interactive? -> %>
              {p.page}
            <% p.link != %{} -> %>
              <a
                data-part="pagination-link"
                class={@reset}
                aria-label={p.label}
                aria-current={p.on? && "page"}
                {p.link}
              >{p.page}</a>
            <% true -> %>
              <button
                data-part="pagination-button"
                type="button"
                class={@reset}
                aria-label={p.label}
                aria-current={p.on? && "page"}
                phx-click={@on_change}
                phx-value-page={p.page}
                phx-target={@target}
              >{p.page}</button>
          <% end %>
        </span>
      <% end %>
      <span :if={@arrows and @arrows_at != "sides"} data-part="pagination-arrow" class={@arrow_class}><.arrow_body
        arrow={@prev}
        reset={@reset}
      /></span>
      <span :if={@arrows} data-part="pagination-arrow" class={@arrow_class}><.arrow_body
        arrow={@next}
        reset={@arrow_reset}
      /></span>
    </div>
    """
  end

  attr :arrow, :map, required: true
  attr :reset, :string, required: true

  defp arrow_body(%{arrow: %{enabled?: true, interactive?: true}} = assigns) do
    ~H"""
    <a
      :if={@arrow.link != %{}}
      data-part="pagination-link"
      class={@reset}
      aria-label={!@arrow.text? && @arrow.label}
      {@arrow.link}
    ><.arrow_content arrow={@arrow} /></a>
    <button
      :if={@arrow.link == %{}}
      data-part="pagination-button"
      type="button"
      class={@reset}
      aria-label={!@arrow.text? && @arrow.label}
      phx-click={@arrow.on_change}
      phx-value-page={@arrow.page}
      phx-target={@arrow.target}
    ><.arrow_content arrow={@arrow} /></button>
    """
  end

  # a disabled arrow with its text: the whole arrow is dimmed and marked
  defp arrow_body(%{arrow: %{text?: true, enabled?: false}} = assigns) do
    ~H"""
    <span
      data-part="pagination-arrow-disabled"
      class={[@reset, "cursor-default opacity-45"]}
      aria-disabled="true"
    ><.arrow_content arrow={@arrow} /></span>
    """
  end

  defp arrow_body(assigns) do
    ~H"""
    <.arrow_content arrow={@arrow} />
    """
  end

  # the icon alone, or with the visible text (`arrow_text`): the previous one is "icon text", the next one "text icon"
  attr :arrow, :map, required: true

  defp arrow_content(%{arrow: %{text?: true}} = assigns) do
    ~H"""
    <.icon :if={@arrow.icon in ["chevron-left", "arrow-left"]} name={@arrow.icon} size="sm" /><span data-part="pagination-arrow-text">{@arrow.label}</span><.icon
      :if={@arrow.icon not in ["chevron-left", "arrow-left"]}
      name={@arrow.icon}
      size="sm"
    />
    """
  end

  defp arrow_content(assigns) do
    ~H"""
    <.icon name={@arrow.icon} size="sm" />
    """
  end

  attr :arrow, :map, required: true
  attr :class, :any, required: true
  attr :reset, :string, required: true

  # an arrow of `shape="outline"`: loose, dimmed (45%) and inert when there is no page that way
  defp outline_arrow(assigns) do
    ~H"""
    <span
      data-part="pagination-arrow"
      class={[@class, if(@arrow.enabled?, do: "border-transparent text-muted", else: outline_off())]}
      aria-label={!(@arrow.enabled? and @arrow.interactive?) && @arrow.label}
      aria-disabled={!@arrow.enabled? && "true"}
    ><.arrow_body arrow={@arrow} reset={@reset} /></span>
    """
  end

  attr :p, :map, required: true
  attr :reset, :string, required: true
  attr :on_change, :any, required: true
  attr :target, :any, required: true

  # the `···` of `shape="outline"`: on hover (or focus) it becomes the jump of 5 pages
  defp outline_jump(assigns) do
    ~H"""
    <a
      :if={@p.link != %{}}
      data-part="pagination-link"
      class={@reset}
      aria-label={@p.label}
      {@p.link}
    ><.outline_jump_body icon={@p.icon} /></a>
    <button
      :if={@p.link == %{}}
      data-part="pagination-button"
      type="button"
      class={@reset}
      aria-label={@p.label}
      phx-click={@on_change}
      phx-value-page={@p.page}
      phx-target={@target}
    ><.outline_jump_body icon={@p.icon} /></button>
    """
  end

  attr :icon, :string, required: true

  defp outline_jump_body(assigns) do
    ~H"""
    <span class="group-hover/el:hidden group-has-[:focus-visible]/el:hidden">···</span><span class="hidden group-hover/el:inline-grid group-has-[:focus-visible]/el:inline-grid"><.icon
      name={@icon}
      size="sm"
    /></span>
    """
  end

  attr :arrow, :map, required: true

  defp classic_arrow(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assign(
        assigns,
        :arrow_class,
        if(assigns.arrow.text?, do: @classic_arrow_text, else: @classic_arrow)
      )

    assigns = settle(assigns, changed0, arrow_class: [:arrow])

    ~H"""
    <a
      :if={@arrow.link != %{} and @arrow.enabled?}
      data-part="pagination-arrow"
      aria-label={!@arrow.text? && @arrow.label}
      class={@arrow_class}
      {@arrow.link}
    ><.arrow_content arrow={@arrow} /></a>
    <button
      :if={@arrow.link == %{} or !@arrow.enabled?}
      data-part="pagination-arrow"
      aria-label={!@arrow.text? && @arrow.label}
      class={@arrow_class}
      type="button"
      disabled={!@arrow.enabled?}
      phx-click={@arrow.enabled? && @arrow.on_change}
      phx-value-page={@arrow.page}
      phx-target={@arrow.target}
    ><.arrow_content arrow={@arrow} /></button>
    """
  end

  defp outline_off, do: @outline_off

  defp page_class(shape, size) do
    [
      "grid place-items-center px-1.5",
      @page_dims[size],
      @pager_font[size],
      radius(shape)
    ]
  end

  defp arrow_class(shape, size, text? \\ false, frame? \\ true)

  # `arrow_text`: as tall as a page, as wide as its text
  defp arrow_class(shape, size, true, frame?) do
    [
      "inline-flex items-center px-2.5 text-ink-2",
      frame? && "border border-line-strong",
      @arrow_h[size],
      @pager_font[size],
      radius(shape)
    ]
  end

  defp arrow_class(shape, size, false, frame?) do
    [
      "grid place-items-center px-1.5 text-ink-2",
      frame? && "border border-line-strong",
      @arrow_dims[size],
      @pager_font[size],
      radius(shape)
    ]
  end

  # the canvas `rounded` pager has 8px corners (`.lu-pg2 > span`); the others keep the kit radius
  defp radius("pill"), do: "rounded-full"
  defp radius("rounded"), do: "rounded-[8px] midone:rounded-sm"
  defp radius(_), do: "rounded-md midone:rounded-sm"

  # -- data -------------------------------------------------------------------------------

  defp total_pages(%{total_pages: n}) when is_integer(n), do: max(n, 1)

  defp total_pages(%{total_entries: t, page_size: s})
       when is_integer(t) and is_integer(s) and s > 0,
       do: max(div(t + s - 1, s), 1)

  defp total_pages(_), do: 1

  defp interactive?(a), do: Enum.any?([a.patch, a.navigate, a.href, a.on_change])

  defp link_attrs(a, page) do
    # the attributes of the `<a>` that `<.link>` would render (see `LedgerUI.LinkAttrs`)
    cond do
      is_function(a[:patch], 1) -> LedgerUI.LinkAttrs.resolve(%{patch: a.patch.(page)})
      is_function(a[:navigate], 1) -> LedgerUI.LinkAttrs.resolve(%{navigate: a.navigate.(page)})
      is_function(a[:href], 1) -> LedgerUI.LinkAttrs.resolve(%{href: a.href.(page)})
      true -> %{}
    end
  end

  # {class, other attrs} of the item from `page_attrs`.
  defp extra_attrs(nil, _), do: %{class: nil, attrs: %{}}

  defp extra_attrs(fun, p) when is_function(fun, 1) do
    extra = fun.(p) |> Map.new()
    %{class: extra[:class], attrs: Map.drop(extra, [:class])}
  end

  defp arrow_icon(%{arrow_icon: "arrow"}, side), do: "arrow-" <> side
  defp arrow_icon(_, side), do: "chevron-" <> side

  defp arrow(a, page, enabled?, label, icon) do
    %{
      page: page,
      enabled?: enabled?,
      interactive?: interactive?(a),
      text?: a.arrow_text and a.shape not in ["compact", "outline"],
      label: label,
      icon: icon,
      link: if(enabled?, do: link_attrs(a, page), else: %{}),
      on_change: a.on_change,
      target: a.target
    }
  end

  defp nav_class(%{shape: "classic"} = a, footer?),
    do: cx(["flex items-center gap-1", !footer? && a.class])

  defp nav_class(%{shape: "outline"} = a, footer?),
    do: cx(["flex items-center tabular-nums", @outline_gap[a.size], !footer? && a.class])

  defp nav_class(a, footer?),
    do: cx(["flex items-center gap-1 font-mono", !footer? && a.class])

  defp row_class("outline", class), do: cx(["flex flex-wrap items-center gap-4", class])
  defp row_class(_, class), do: cx(["flex flex-wrap items-center gap-2.5", class])

  defp size_select("outline"), do: @size_select_outline
  defp size_select(_), do: @size_select

  defp summary_class("outline"), do: "text-[14px] leading-5 text-muted"
  defp summary_class(_), do: "text-[13px] leading-[18px] text-muted"

  # `shape="outline"`: the text split at `**` into `{text, bold?}` (the number in `ink`)
  defp summary_parts(%{shape: "outline"}, text) when is_binary(text) do
    text
    |> String.split("**")
    |> Enum.with_index()
    |> Enum.map(fn {t, i} -> {t, rem(i, 2) == 1} end)
  end

  defp summary_parts(_, _), do: []

  # `shape="rounded"` without `summary`: the short canvas form "1–8 of 120 orders" (`summary_label` is the noun)
  defp summary_key(%{shape: "rounded"}), do: "pagination.summary_short"
  defp summary_key(%{shape: "outline", summary_label: nil}), do: "pagination.total"
  defp summary_key(%{shape: "outline"}), do: "pagination.summary_outline"
  defp summary_key(_), do: "pagination.summary"

  defp summary_text(a, page) do
    template =
      a.summary || if(a.total_entries, do: I18n.t(summary_key(a), a.locale))

    loc = I18n.locale(a.locale)

    if template do
      size = a.page_size || 0
      total = a.total_entries || 0
      first = if total == 0, do: 0, else: (page - 1) * size + 1
      last = if size > 0, do: min(page * size, total), else: total
      shown = max(last - first + 1, 0)

      template
      |> String.replace("%{first}", fmt(first, loc))
      |> String.replace("%{last}", fmt(last, loc))
      |> String.replace("%{shown}", fmt(shown, loc))
      |> String.replace("%{total}", fmt(total, loc))
      |> label(a.summary_label)
    end
  end

  defp label(text, nil),
    do:
      if(text =~ "%{label}",
        do: text |> String.replace("%{label}", "") |> String.trim(),
        else: text
      )

  defp label(text, label), do: String.replace(text, "%{label}", label)

  defp current_text(%{shape: "compact"} = a, page, total) do
    loc = I18n.locale(a.locale)
    fmt(page, loc) <> " / " <> fmt(total, loc)
  end

  defp current_text(_, _, _), do: nil

  # the integer with the thousands separator of the locale: from the locale (`format.thousands_sep`)
  defp fmt(n, locale) do
    sep = I18n.t("format.thousands_sep", locale)

    n
    |> Integer.to_string()
    |> String.replace(~r/\B(?=(\d{3})+(?!\d))/, sep)
  end

  defp size_option(size, a) do
    %{
      value: size,
      label: String.replace(a.page_size_label, "%{size}", to_string(size)),
      selected: size == a.page_size
    }
  end

  defp pages(page, total, a) do
    interactive? = interactive?(a)

    items = items(page, total, a)
    slots = outline_loop_slots(a, items, total, page)

    items
    |> Enum.with_index()
    |> Enum.map(fn
      {:ellipsis, i} when a.shape == "outline" ->
        outline_jump_item(a, page, total, Enum.drop(items, i + 1), interactive?)

      {:ellipsis, _} ->
        :ellipsis

      {p, _} ->
        %{
          page: p,
          on?: p == page,
          interactive?: interactive?,
          link: link_attrs(a, p),
          label: String.replace(a.page_label, "%{page}", to_string(p)),
          class: cx([loop_class(a, p, slots), extra_attrs(a.page_attrs, p)[:class]]),
          attrs: loop_attrs(a, p, slots, extra_attrs(a.page_attrs, p)[:attrs])
        }
    end)
  end

  # `shape="outline"`: the `···` jumps 5 pages, back when the next number is at or before the current page
  defp outline_jump_item(a, page, total, rest, interactive?) do
    next = Enum.find(rest, &is_integer/1)
    back? = next != nil and next <= page
    target = if back?, do: max(page - 5, 1), else: min(page + 5, total)

    %{
      ellipsis: true,
      page: target,
      interactive?: interactive?,
      link: link_attrs(a, target),
      label: String.replace(a.page_label, "%{page}", to_string(target)),
      icon: if(back?, do: "chevron-left", else: "chevron-right")
    }
  end

  # `loop`: pages 1-4 take the current look in turn, 1.5s apart
  # `shape="outline"`: the numbers between the boundaries (up to 5, but never the current page) take the current look
  # in turn, 1.5s apart in a 7.5s cycle; `slots` is `%{page => index}`
  defp outline_loop_slots(%{shape: "outline", loop: true} = a, items, total, page) do
    items
    |> Enum.filter(&(is_integer(&1) and &1 > a.boundaries and &1 <= total - a.boundaries))
    |> Enum.reject(&(&1 == page))
    |> Enum.take(5)
    |> Enum.with_index()
    |> Map.new()
  end

  defp outline_loop_slots(_, _, _, _), do: %{}

  defp loop_class(%{shape: "outline"}, p, slots) when is_map_key(slots, p),
    do:
      "animate-[lu-pgo-on_7.5s_steps(1)_infinite] [animation-delay:var(--dl)] motion-reduce:animate-none"

  defp loop_class(%{shape: "outline"}, _, _), do: nil

  defp loop_class(a, p, _), do: loop_class(a, p)

  defp loop_class(%{loop: true}, p) when is_integer(p) and p <= 4,
    do: "animate-[lu-pgon_6s_infinite] [animation-delay:var(--dl)]"

  defp loop_class(_, _), do: nil

  defp loop_attrs(%{shape: "outline"}, p, slots, attrs) when is_map_key(slots, p),
    do: Map.put_new(attrs, :style, "--dl:#{Float.round(slots[p] * 1.5, 1)}s")

  defp loop_attrs(%{shape: "outline"}, _, _, attrs), do: attrs
  defp loop_attrs(a, p, _, attrs), do: loop_attrs(a, p, attrs)

  defp loop_attrs(%{loop: true}, p, attrs) when is_integer(p) and p <= 4,
    do: Map.put_new(attrs, :style, "--dl:#{Float.round((p - 1) * 1.5, 1)}s")

  defp loop_attrs(_, _, attrs), do: attrs

  # The numbers (and `:ellipsis`) to show. The window always holds `page - siblings..page + siblings`;
  # an ellipsis never hides a single page (the number is shown instead).
  @doc false
  def items(page, total, a) do
    b = a.boundaries
    s = a.siblings
    slots = 2 * b + 2 * s + 2
    head = Enum.to_list(1..b//1)
    tail = Enum.to_list((total - b + 1)..total//1)

    cond do
      total <= slots ->
        Enum.to_list(1..total)

      page <= b + s + 2 ->
        (Enum.to_list(1..max(slots - b - 1, page + s)) ++ [:ellipsis] ++ tail) |> fill_gaps(total)

      page >= total - (b + s + 1) ->
        first = min(total - (slots - b - 1) + 1, page - s)
        (head ++ [:ellipsis] ++ Enum.to_list(first..total)) |> fill_gaps(total)

      true ->
        (head ++ [:ellipsis] ++ Enum.to_list((page - s)..(page + s)) ++ [:ellipsis] ++ tail)
        |> fill_gaps(total)
    end
  end

  # Swaps an ellipsis that would hide exactly one page for that page.
  defp fill_gaps(list, total) do
    list
    |> Enum.with_index()
    |> Enum.map(fn
      {:ellipsis, i} ->
        prev = list |> Enum.take(i) |> Enum.reverse() |> Enum.find(0, &is_integer/1)
        next = list |> Enum.drop(i + 1) |> Enum.find(total + 1, &is_integer/1)
        if next - prev == 2, do: prev + 1, else: :ellipsis

      {n, _} ->
        n
    end)
  end
end
