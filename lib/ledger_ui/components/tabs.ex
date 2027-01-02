defmodule LedgerUI.Components.Tabs do
  @moduledoc """
  Tabs: `line` (also called `underline`), `boxed`, `pill`, `text`, `segmented` and `nav`, plus the `classic` underline tabs
  with count badges, horizontal or vertical. Styled only with Tailwind utilities; the selected tab
  carries `data-state="on"` (and `aria-selected`) and the utilities read it (`data-[state=on]:text-ink`...).

      <.tabs id="profile" selected="home" on_change="select_tab">
        <:tab name="home">Home</:tab>
        <:tab name="profile" count={4}>Profile</:tab>
        <:panel name="home">...</:panel>
        <:panel name="profile">...</:panel>
      </.tabs>

  Switching happens in the browser through the hook `LedgerUI.Tabs`
  (`priv/static/ledger_ui/hooks/tabs.js`): click, ←/→ (↑/↓ when vertical), Home and End, no
  round trip. A choice made in the browser survives patches; when the server changes
  `selected` the server wins. `on_change` (an event name or a `%JS{}`) is pushed with
  `%{"id" => id, "value" => name, "tab" => name}`, and every selection dispatches a
  bubbling `ledger:change` event with `detail: {id, value, tab}`.

  `variant="underline"` (the same as `line`, the Panelo tabs) is 40px tall with a 2px `ink` underline under the
  chosen tab, 15px icons and 18px between tabs; the slot `:trailing` puts something at the end of the row (a
  date range, the actions), outside the tab order:

      <.tabs id="sales" variant="underline" selected="sales">
        <:tab name="sales"><.icon name="chart-line-data-01" /> Vendas</:tab>
        <:tab name="activity"><.icon name="activity-01" /> Atividade</:tab>
        <:trailing>17 ago – 15 set</:trailing>
      </.tabs>

  Tabs with `patch`, `navigate` or `href` are links (`aria-current="page"` when selected).

  ## Notes on the markup

  The server renders the ARIA: `role="tablist"` (+ `aria-orientation` when vertical), tab buttons
  with `role="tab"`, `aria-selected`, the roving `tabindex` and `aria-controls` (when there is a
  panel); the hook only updates `aria-selected`/`tabindex`/`data-state` as the selection changes.
  `color` (`primary`, the default look, or `neutral`) tints the `pill` and `text` variants. Panels
  are `role="tabpanel"` boxes that the hook shows/hides; there is no sliding transition,
  `transition` is exposed as `data-transition` for apps that style it (and `loop` runs the
  canvas demo where the panels come in from the left or from below by themselves). `bordered`, `overlap` and
  `grow` are kept for compatibility and have no visual effect.

  Under the Midone palette (`data-palette="midone"`) the `boxed` tabs are the Midone tabs: a bordered
  list with no fill (`p-[3px]`), the chosen tab the white panel with the item radius (`rounded-sm`).

  ## A tab that stands for a hidden one

  On a tall screen an app may hide a tab by CSS (`class="[@media(min-height:900px)]:hidden"`) and show the content
  of two tabs together. When the hidden tab is the chosen one, no tab would look chosen. `covers` on a visible tab
  names the tabs it stands for (`covers="b"` or `covers={["b", "c"]}`, names have no space; it is
  `data-lu-covers="b c"`, on link tabs too):

      <.tabs id="t" selected="b">
        <:tab name="a" covers="b">A</:tab>
        <:tab name="b" class="[@media(min-height:900px)]:hidden">B</:tab>
        <:panel name="a">...</:panel>
        <:panel name="b">...</:panel>
      </.tabs>

  While the chosen tab is `display: none` and a visible tab covers it, the hook marks the one that covers it
  (`data-state="on"`, `aria-selected="true"` or `aria-current="page"` on a link, `tabindex="0"`, `data-lu-covering`);
  the hidden one keeps `tabindex="-1"`, and the chosen name (the server's, the saved one, the one reported) is still
  `b`: back on a low screen `b` is marked again. The panels of the group show together, and `aria-controls` of the
  tab that covers lists them. The hook looks again when the window (or the list) changes size. Without `covers`
  nothing changes. The arrows, Home and End skip a tab with `display: none`.

  Every part carries `data-part`: `tabs`, `tabs-list`, `tab`, `tab-count`, `tabs-panels`, `tabs-panel`.

  Additive tab attrs: `role` (pass `nil` to drop it) and `count_tone` (`acc`, `neg`...).
  """
  use LedgerUI.Component
  import LedgerUI.Components.Badge, only: [badge: 1]

  @variants ~w(line underline boxed pill text segmented nav classic)
  @sizes ~w(xs sm md)

  @loop_panels "relative mt-4 h-[92px] overflow-hidden"
  @underline "data-[state=on]:after:absolute data-[state=on]:after:rounded-[2px] data-[state=on]:after:bg-ink data-[state=on]:after:content-['']"

  # the list: layout and frame per variant (horizontal / vertical)
  @lists %{
    "line" => {"gap-[18px] border-b border-line", "border-l border-line"},
    "boxed" =>
      {"inline-flex gap-0.5 rounded-md bg-tray p-[3px] midone:border midone:border-line midone:bg-transparent",
       "inline-flex rounded-md bg-tray p-[3px] border-l border-line midone:border midone:bg-transparent"},
    "pill" => {"gap-1", "border-l border-line"},
    "text" => {"gap-[18px]", "border-l border-line"},
    "segmented" =>
      {"inline-flex gap-0 overflow-hidden rounded-md border border-line-strong",
       "inline-flex overflow-hidden rounded-md border border-line-strong border-b-0 border-l-line"},
    "nav" => {"gap-1", "border-l border-line"}
  }

  @heights %{
    "line" => "h-10",
    "text" => "h-10",
    "boxed" => "h-[30px] midone:h-7",
    "pill" => "h-8",
    "segmented" => "h-8",
    "nav" => "h-8"
  }

  @pads %{
    "line" => "px-0",
    "text" => "px-0",
    "boxed" => "px-3",
    "pill" => "px-3.5",
    "segmented" => "px-3.5",
    "nav" => "px-2.5"
  }

  @radii %{
    "boxed" => "rounded-[9px] midone:rounded-sm",
    "pill" => "rounded-md",
    "nav" => "rounded-md"
  }

  # what the selected tab looks like
  @on %{
    "line" => "data-[state=on]:text-ink",
    "text" => "data-[state=on]:text-accent-content",
    "boxed" =>
      "data-[state=on]:bg-panel data-[state=on]:text-ink data-[state=on]:shadow-[var(--lu-shadow-xs),0_0_0_1px_var(--lu-line)]",
    "pill" => "data-[state=on]:bg-accent data-[state=on]:text-accent-foreground",
    "segmented" => "data-[state=on]:bg-sunken data-[state=on]:text-ink",
    "nav" => "data-[state=on]:bg-selected data-[state=on]:text-ink"
  }

  @on_neutral %{
    "pill" => "data-[state=on]:bg-ink data-[state=on]:text-on-inverse",
    "text" => "data-[state=on]:text-ink"
  }

  @count_tones %{
    "acc" => "primary",
    "pos" => "success",
    "neg" => "error",
    "warn" => "warning",
    "info" => "info",
    "lime" => "lime"
  }

  attr :id, :string, required: true
  attr :selected, :string, default: nil
  attr :variant, :string, default: "line", values: @variants
  attr :size, :string, default: "md", values: @sizes

  attr :shape, :string,
    default: "rounded",
    values: ~w(rounded pill),
    doc:
      "Corner shape of the `pill` variant tabs; `pill` is fully round, `rounded` (default) is 8px."

  attr :density, :string,
    default: "default",
    values: ~w(default compact),
    doc:
      "`compact`: the `line`, `text` and `classic` tabs are 36px high (`h-9`) with 13px text and 16px between tabs."

  attr :count_style, :string,
    default: "badge",
    values: ~w(badge plain),
    doc: "`plain`: the count of a tab is plain muted text (no badge, no background)."

  attr :count_shape, :string,
    default: "pill",
    values: ~w(pill rounded badge),
    doc:
      "`rounded`: the neutral count of a tab has 8px corners instead of the full pill. " <>
        "`badge`: the canvas `lu-tab .lu-badge` (18px high, `px-1.5`, 11px, 6px corners, `bg-sunken`)."

  attr :color, :string, default: nil, values: [nil, "primary", "neutral"]
  attr :orientation, :string, default: "horizontal", values: ~w(horizontal vertical)
  attr :bordered, :boolean, default: false

  attr :divider, :boolean,
    default: true,
    doc:
      "`false` drops the line under the tab list (`border-b`) of the `line` and `classic` variants, e.g. tabs inside a `page_header` that already has its own rule."

  attr :overlap, :boolean, default: false
  attr :grow, :boolean, default: false
  attr :transition, :string, default: "left", values: ~w(left up none)

  attr :loop, :boolean,
    default: false,
    doc:
      "The canvas demo (`variant=\"line\"`, up to 3 tabs): the indicator slides under the tabs, the tab text follows it and the panels come in (`transition` left or up) every 6s, by themselves."

  attr :loop_widths, :list,
    default: [110, 110, 110],
    doc:
      "`loop`: the widths in px of the tabs (set them yourself, e.g. `class=\"w-[110px]\"`) to place the indicator; the gap is the 22px of the line list."

  attr :on_change, :any, default: nil
  attr :soon_label, :string, default: nil
  attr :target, :any, default: nil
  attr :list_class, :any, default: nil
  attr :panels_class, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :panel do
    attr :name, :string, required: true
    attr :class, :any
  end

  slot :trailing,
    doc:
      "Something at the end of the tab row (a date range, the actions); not a tab. Horizontal tabs."

  slot :tab, required: true do
    attr :name, :string,
      doc: "Names the tab for `selected` and its panel (the position when missing)."

    attr :active, :boolean,
      doc: "The tab that is selected at first, when `selected` is not given."

    attr :disabled, :boolean
    attr :count, :any
    attr :overdue, :boolean
    attr :count_tone, :string
    attr :patch, :string
    attr :navigate, :string
    attr :href, :string
    attr :replace, :boolean
    attr :soon, :boolean

    attr :covers, :any,
      doc:
        "A name (or a list of names) of tabs that this one stands for while the app hides them by CSS (`data-lu-covers`). See \"A tab that stands for a hidden one\"."

    attr :role, :any
    attr :"aria-selected", :string
    attr :title, :string
    attr :id, :string
    attr :class, :any
    attr :"phx-click", :any
    attr :"phx-target", :any
    attr :"phx-value-id", :any
    attr :"phx-value-name", :any
  end

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def tabs(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, soon_label: {:pt, "tabs.soon"})

    tabs =
      assigns.tab
      |> Enum.with_index()
      |> Enum.map(fn {tab, i} -> Map.put_new(tab, :name, "#{i}") end)

    selected =
      assigns.selected ||
        Enum.find_value(tabs, &(&1[:active] && &1.name)) || tabs |> List.first() |> Map.get(:name)

    classic? = assigns.variant == "classic"

    # a link tab has no id: when a tab covers another, the hook reads the names from `data-lu-name`
    covers? = Enum.any?(tabs, &(covers_names(&1[:covers]) != ""))

    # `underline` is the `line` variant under the name of the Panelo direction
    assigns =
      if assigns.variant == "underline", do: Map.put(assigns, :variant, "line"), else: assigns

    assigns =
      assigns
      |> assign(:list_classes, list_classes(assigns))
      |> assign(
        :tabs,
        tabs
        |> Enum.with_index(1)
        |> Enum.map(fn {t, i} -> tab_attrs(t, assigns, selected, i, covers?) end)
      )
      |> assign(:count_size, if(classic?, do: "sm", else: "md"))
      |> assign(:count_opts, %{
        style: assigns.count_style,
        shape: assigns.count_shape,
        classic: classic?
      })
      |> assign(:hook_attrs, hook_attrs(assigns))
      |> assign(:list_rest, Map.merge(list_aria(assigns), assigns.rest))
      |> assign(:vertical_aria, list_aria(assigns))
      |> assign(:vertical, assigns.orientation == "vertical")
      |> assign(:selected_name, selected)
      |> assign(:panels_classes, cx([assigns.panels_class, assigns.loop && @loop_panels]))
      |> assign(:loop_style, assigns.loop && loop_style(tabs, assigns.loop_widths))
      |> assign(:ind_style, assigns.loop && ind_style(assigns.loop_widths))

    # `panel` is not a source: it is only checked for being empty or for the names of the panels
    # (fixed by the call site); a new body of a tab or of a panel changes `tab` / `panel`, not these.
    assigns =
      settle(assigns, changed0,
        list_classes: [:orientation, :variant, :loop, :list_class, :class, :divider, :density],
        count_opts: [:count_style, :count_shape, :variant],
        tabs: [
          :tab,
          :panel,
          :selected,
          :variant,
          :color,
          :size,
          :shape,
          :density,
          :orientation,
          :loop,
          :soon_label,
          :id
        ],
        count_size: [:variant],
        hook_attrs: [:variant, :on_change, :target],
        list_rest: [:orientation, :rest],
        vertical_aria: [:orientation],
        vertical: [:orientation],
        selected_name: [:selected, :tab],
        panels_classes: [:panels_class, :loop],
        loop_style: [:loop, :tab],
        ind_style: [:loop, :loop_widths]
      )

    ~H"""
    <div
      :if={@panel == []}
      id={@id}
      data-part="tabs-list"
      class={@list_classes}
      style={@loop_style}
      phx-hook="LedgerUI.Tabs"
      {@hook_attrs}
      {@list_rest}
    >
      <.tab_list_items
        tabs={@tabs}
        soon_label={@soon_label}
        count_size={@count_size}
        count_opts={@count_opts}
        trailing={@trailing}
      />
      <.indicator :if={@loop} style={@ind_style} />
    </div>
    <div
      :if={@panel != []}
      id={@id}
      data-part="tabs"
      class={cx([@class])}
      phx-hook="LedgerUI.Tabs"
      data-transition={@transition != "left" && @transition}
      {@hook_attrs}
      {@rest}
    >
      <div data-part="tabs-list" class={@list_classes} style={@loop_style} {@vertical_aria}>
        <.tab_list_items
          tabs={@tabs}
          soon_label={@soon_label}
          count_size={@count_size}
          count_opts={@count_opts}
          trailing={@trailing}
        />
        <.indicator :if={@loop} style={@ind_style} />
      </div>
      <div data-part="tabs-panels" class={@panels_classes}>
        <div
          :for={{panel, i} <- Enum.with_index(@panel, 1)}
          id={"#{@id}-panel-#{panel.name}"}
          data-part="tabs-panel"
          class={[panel[:class], @loop && loop_panel(@transition, i)]}
          role="tabpanel"
          aria-labelledby={"#{@id}-tab-#{panel.name}"}
          hidden={!@loop and panel.name != @selected_name}
        >
          {render_slot(panel)}
        </div>
      </div>
    </div>
    """
  end

  attr :style, :string, required: true

  # the sliding underline of the `loop` demo; the widths/offsets of the tabs come as `--w1…--x3`
  defp indicator(assigns) do
    ~H"""
    <span
      data-part="tabs-indicator"
      aria-hidden="true"
      class="absolute -bottom-px left-0 h-0.5 w-(--w1) animate-[lu-tbind_6s_cubic-bezier(.4,0,.2,1)_infinite] rounded-[2px] bg-ink"
      style={@style}
    ></span>
    """
  end

  defp ind_style(widths) do
    w = Enum.map(widths, &(&1 || 0)) |> Enum.take(3)
    xs = for i <- 0..2, do: Enum.sum(Enum.take(w, i)) + 22 * i

    [
      "--w1:#{Enum.at(w, 0, 0)}px;--w2:#{Enum.at(w, 1, 0)}px;--w3:#{Enum.at(w, 2, 0)}px",
      "--x2:#{Enum.at(xs, 1)}px;--x3:#{Enum.at(xs, 2)}px"
    ]
    |> Enum.join(";")
  end

  defp loop_tab(1), do: "animate-[lu-tbc1_6s_infinite]"
  defp loop_tab(2), do: "animate-[lu-tbc2_6s_infinite]"
  defp loop_tab(3), do: "animate-[lu-tbc3_6s_infinite]"
  defp loop_tab(_), do: nil

  defp loop_style(tabs, _widths), do: "--n:#{length(tabs)}"

  defp loop_panel(transition, i) do
    [
      "absolute inset-0 opacity-0",
      case {transition, i} do
        {"up", 1} -> "animate-[lu-tu1_6s_infinite]"
        {"up", 2} -> "animate-[lu-tu2_6s_infinite]"
        {"up", _} -> "animate-[lu-tu3_6s_infinite]"
        {_, 1} -> "animate-[lu-tp1_6s_infinite]"
        {_, 2} -> "animate-[lu-tp2_6s_infinite]"
        {_, _} -> "animate-[lu-tp3_6s_infinite]"
      end
    ]
  end

  attr :tabs, :list, required: true
  attr :soon_label, :string, required: true
  attr :count_size, :string, required: true
  attr :count_opts, :map, required: true
  attr :trailing, :list, default: []

  defp tab_list_items(assigns) do
    ~H"""
    <%= for tab <- @tabs do %>
      <a
        :if={tab.link?}
        data-part="tab"
        data-state={tab.on? && "on"}
        class={tab.class}
        aria-current={tab.current}
        {tab.rest}
      >
        {render_slot_full(tab.slot)}
        <.tab_count
          count={tab.count}
          color={tab.count_color}
          size={@count_size}
          opts={@count_opts}
        />
      </a>
      <button
        :if={!tab.link?}
        id={tab.id}
        data-part="tab"
        data-state={tab.on? && "on"}
        class={tab.class}
        type="button"
        disabled={tab.disabled}
        title={tab.title}
        {tab.rest}
      >
        {render_slot_full(tab.slot)}
        <.tab_count
          count={tab.count}
          color={tab.count_color}
          size={@count_size}
          opts={@count_opts}
        />
      </button>
    <% end %>
    <div
      :if={@trailing != []}
      data-part="tabs-trailing"
      role="presentation"
      class="ml-auto flex items-center gap-2 self-center text-[13px] font-normal text-muted"
    >
      {render_slot(@trailing)}
    </div>
    """
  end

  # The counter of a tab: a 20px circle (`bg-line-strong`); a toned count (`count_tone`) is a badge.
  attr :count, :any, required: true
  attr :color, :string, required: true
  attr :size, :string, required: true
  attr :opts, :map, required: true

  defp tab_count(%{count: nil} = assigns), do: ~H""

  defp tab_count(%{opts: %{style: "plain"}} = assigns) do
    ~H"""
    <span data-part="tab-count" class="text-xs font-normal text-muted tabular-nums">{@count}</span>
    """
  end

  defp tab_count(%{color: "neutral", opts: %{shape: "badge"}} = assigns) do
    ~H"""
    <span
      data-part="tab-count"
      class="inline-flex h-[18px] items-center rounded-xs bg-sunken px-1.5 text-[11px] leading-none font-medium text-ink-2 tabular-nums"
    >{@count}</span>
    """
  end

  defp tab_count(%{color: "neutral"} = assigns) do
    ~H"""
    <span
      data-part="tab-count"
      class={[
        "inline-grid h-5 min-w-5 place-items-center",
        (@opts[:classic] && "rounded-[10px] px-1.5") || (@opts.shape == "rounded" && "rounded-lg") ||
          "rounded-full",
        "bg-line-strong text-[11.5px] leading-none font-medium text-ink-2 tabular-nums",
        !@opts[:classic] && "px-1.5"
      ]}
    >{@count}</span>
    """
  end

  defp tab_count(assigns) do
    ~H"""
    <.badge
      data-part="tab-count"
      canvas
      size={@size}
      color={@color}
      class={@opts[:classic] && "h-5 min-w-5 justify-center rounded-[10px] px-1.5"}
    >
      {@count}
    </.badge>
    """
  end

  defp compact_gap(classes, "compact"),
    do: classes |> String.replace("gap-[22px]", "gap-4") |> String.replace("gap-[18px]", "gap-4")

  defp compact_gap(classes, _), do: classes

  defp undivided(classes, true), do: classes
  defp undivided(classes, false), do: String.replace(classes, " border-b border-line", "")

  defp list_classes(a) do
    vertical? = a.orientation == "vertical"

    cond do
      a.variant == "classic" ->
        cx([
          undivided(compact_gap("flex gap-[22px] border-b border-line", a.density), a.divider),
          a.list_class,
          a.panel == [] && a.class
        ])

      true ->
        {horizontal, vertical} = @lists[a.variant]
        horizontal = compact_gap(horizontal, a.density)

        cx([
          if(a.loop,
            do: "relative grid grid-cols-[repeat(var(--n),auto)] justify-start",
            else: "relative flex"
          ),
          if(vertical?,
            do: ["flex-col w-[180px] gap-0", vertical],
            else: undivided(horizontal, a.divider)
          ),
          a.list_class,
          a.panel == [] && a.class
        ])
    end
  end

  # one tab: font, dimensions per variant and size, the selected look
  defp tab_classes(a) do
    base =
      "relative inline-flex cursor-pointer items-center gap-[7px] border-0 bg-transparent font-medium text-muted [&_svg]:size-[15px]"

    # a link tab shows a focus ring on a rounded radius
    link_focus =
      "[&:is(a)]:no-underline [&:is(a)]:focus-visible:rounded-md [&:is(a)]:focus-visible:outline-0 [&:is(a)]:focus-visible:shadow-focus-control [&:is(a):not([data-state=on])]:hover:text-ink"

    cond do
      a.variant == "classic" ->
        [
          base,
          classic_dims(a.density),
          "data-[state=on]:text-ink",
          @underline,
          "data-[state=on]:after:inset-x-0 data-[state=on]:after:-bottom-px data-[state=on]:after:h-0.5"
        ]

      true ->
        [
          base,
          link_focus,
          dims(a.variant, a.size, a.orientation == "vertical", a.shape, a.density),
          on_classes(a)
        ]
    end
  end

  # height, padding, font and radius: the variant gives the base, `sm`/`xs` and vertical tabs
  # change the height (the boxed ones follow the size), one utility per property
  defp classic_dims("compact"),
    do:
      "h-9 p-0 text-[13px] hover:text-ink focus-visible:outline-none focus-visible:shadow-focus-control"

  defp classic_dims(_),
    do:
      "h-10 p-0 text-[14px] hover:text-ink focus-visible:outline-none focus-visible:shadow-focus-control"

  defp dims(variant, size, vertical?, shape, density) do
    boxed? = variant == "boxed"
    compact? = density == "compact" and variant in ["line", "text"] and not vertical?

    height =
      cond do
        compact? -> "h-9"
        boxed? and size == "sm" -> "h-[26px]"
        boxed? and size == "xs" -> "h-[22px]"
        vertical? -> "h-[34px]"
        size == "sm" -> "h-[34px]"
        size == "xs" -> "h-7"
        true -> @heights[variant]
      end

    px =
      cond do
        boxed? and size == "xs" -> "px-2.5"
        vertical? -> "px-3"
        true -> @pads[variant]
      end

    font =
      cond do
        compact? -> "text-[13px]"
        boxed? and size == "sm" -> "text-[12.5px]"
        size == "sm" -> "text-[13px]"
        size == "xs" -> "text-[12px]"
        true -> "text-[14px]"
      end

    [
      height,
      px,
      font,
      if(variant == "pill" and shape == "pill", do: "rounded-full", else: @radii[variant]),
      variant == "segmented" && "border-l border-line-strong first:border-l-0",
      vertical? && "justify-start"
    ]
  end

  defp on_classes(%{variant: variant, color: color} = a) do
    base =
      cond do
        color == "neutral" and @on_neutral[variant] -> @on_neutral[variant]
        true -> @on[variant]
      end

    [base, a.variant == "line" && line_mark(a.orientation == "vertical")]
  end

  defp line_mark(false),
    do: [
      @underline,
      "data-[state=on]:after:inset-x-0 data-[state=on]:after:-bottom-px data-[state=on]:after:h-0.5"
    ]

  defp line_mark(true),
    do: [
      @underline,
      "data-[state=on]:after:-left-px data-[state=on]:after:top-1.5 data-[state=on]:after:bottom-1.5 data-[state=on]:after:w-0.5"
    ]

  defp hook_attrs(a) do
    %{}
    |> put_if(a.variant == "classic", :"data-lu-single", "")
    |> put_if(is_binary(a.on_change), :"data-on-change", a.on_change)
    |> put_if(match?(%JS{}, a.on_change), :"data-on-change-js", a.on_change)
    |> put_if(a.target, :"data-target", a.target)
  end

  defp list_aria(a) do
    if a.orientation == "vertical",
      do: %{role: "tablist", "aria-orientation": "vertical"},
      else: %{role: "tablist"}
  end

  defp put_if(map, cond, key, value), do: if(cond, do: Map.put(map, key, value), else: map)

  # `covers` as the value of `data-lu-covers`: the names, separated by a space
  defp covers_names(nil), do: ""

  defp covers_names(names) when is_list(names),
    do: names |> Enum.map(&to_string/1) |> Enum.join(" ")

  defp covers_names(name), do: to_string(name)

  defp count_color(nil), do: "neutral"
  defp count_color(false), do: "neutral"
  defp count_color(tone), do: @count_tones[tone] || tone

  defp tab_attrs(tab, a, selected, index, covers?) do
    name = tab[:name]
    link? = Enum.any?([:patch, :navigate, :href], &tab[&1])
    on? = name != nil and name == selected
    soon_or_disabled = tab[:disabled] == true or tab[:soon] == true
    covers = covers_names(tab[:covers])

    role =
      case Map.fetch(tab, :role) do
        {:ok, r} -> r
        :error -> if link?, do: nil, else: "tab"
      end

    drop = [
      :__slot__,
      :inner_block,
      :name,
      :disabled,
      :count,
      :overdue,
      :count_tone,
      :soon,
      :covers,
      :role,
      :title,
      :id,
      :class
    ]

    rest =
      tab
      |> Map.drop(drop)
      |> then(fn r ->
        if link?, do: r, else: Map.drop(r, [:patch, :navigate, :href, :replace])
      end)
      |> then(fn r -> if role, do: Map.put(r, :role, role), else: r end)
      |> put_if(covers != "", :"data-lu-covers", covers)
      |> put_if(link? and covers?, :"data-lu-name", name)
      |> then(fn r ->
        if role == "tab" and not link? do
          panel? = Enum.any?(a.panel, &(&1.name == name))

          %{"aria-selected": to_string(on?), tabindex: if(on?, do: "0", else: "-1")}
          |> put_if(panel?, :"aria-controls", "#{a.id}-panel-#{name}")
          |> Map.merge(r)
        else
          r
        end
      end)

    %{
      slot: [tab],
      link?: link?,
      on?: on? and not a.loop,
      id: name && "#{a.id}-tab-#{name}",
      class: cx([tab_classes(a), a.loop && loop_tab(index), tab[:class]]),
      count: tab[:count],
      count_color: count_color(tab[:count_tone] || (tab[:overdue] && "neg")),
      disabled: soon_or_disabled,
      title: tab[:title] || (tab[:soon] && a.soon_label) || nil,
      current: link? && on? && "page",
      # the attributes of the `<a>` that `<.link>` would render (see `LedgerUI.LinkAttrs`)
      rest:
        if(link?,
          do:
            LedgerUI.LinkAttrs.resolve(rest, ["data-part", "data-state", "class", "aria-current"]),
          else: rest
        )
    }
  end
end
