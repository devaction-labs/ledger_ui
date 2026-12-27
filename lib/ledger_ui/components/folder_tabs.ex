defmodule LedgerUI.Components.FolderTabs do
  @moduledoc """
  Folder tabs (Aurora): every tab is an SVG shaped like a folder tab (rounded top, the right side
  sloping down in a curve), overlapping the next one. The active tab takes the colour of the panel
  and merges with it (the panel loses its top-left corner); the inactive ones are solid colours that
  fade (a tone for the first one, a translucent one for the others, and a lighter one on hover,
  all `color-mix` of `bg-panel` and `ink` evaluated where the tab is drawn). From the second
  inactive tab onward the tone is translucent (`ink` 5% over transparent) and the tab is clipped
  by the curve of the previous one).

      <.folder_tabs id="painel" active={@tab} size="md" max={3} on_change="tab">
        <:tab id="geral" label="Visão geral" count={12} icon="map" />
        <:tab id="receita" label="Receita" />
        <:content>...</:content>
      </.folder_tabs>

  `active` is the id of the active tab (the first one when missing). The content is the one of the
  active tab, rendered by the server in the single `:content` slot (`role="tabpanel"`); the app
  changes it when `active` changes.

  ## Changing tab

    * `on_change` (an event name): each tab is a `button` with `phx-click` and `phx-value-tab=<id>`
      (the event arrives as `%{"tab" => id}`); `target` is the `phx-target`. A `%JS{}` raises, as in
      the other components: the event carries the id of the tab.
    * `patch` on the `:tab`: the tab is a link (`<a>`, live patch) and `active` follows the URL.

  Both can be used together. Switching never reloads the page.

  ## Keeping the chosen tab (`persist`)

  With `patch` the tab is in the URL and comes back with it. With `on_change` alone the tab is UI
  state that the server forgets when the user leaves the page. `persist` keeps it in the browser:
  the hook stores the id of the active tab in `sessionStorage`, per route and per `id`
  (`lu:tabs:<location.pathname>:<id>`, the storage of `LedgerUI.Persist`), and when the page is
  mounted again with another tab active it clicks the saved one, so the `on_change` event arrives
  as if the user had chosen it:

      <.folder_tabs id="painel" active={@tab} on_change="tab" persist>

      def handle_event("tab", %{"tab" => id}, socket), do: {:noreply, assign(socket, :tab, id)}

  The first render shows the tab the server chose and the saved one replaces it on connect, so
  keep `mount/3` cheap for the default tab. A saved tab that no longer exists is ignored. `persist`
  does nothing when a `:tab` has `patch` (the URL already is the state). `data-lu-storage="local"`
  on the component keeps it in `localStorage` instead.

  ## View transition

  The active tab carries `view-transition-name: lu-tab`, so in a page that runs View Transitions
  on navigation the tab slides to its new place instead of blinking. A view transition name must
  be unique in the page: with two `folder_tabs` visible at once, give `view_transition={false}`
  to all but one.

  ## Size, overflow

    * `size="md"` (default): 270×54 tabs, overlap -46px, 52px of left padding. `size="sm"`: 220×44,
      -38px, 40px. The `sm` path is the one of the Aurora board (the same curve, narrower).
    * `max`: the number of tabs that show. The others go into a `+N` button that opens a
      `dropdown` of the remaining tabs. When the active tab is among them, it takes the place of the
      last visible tab (the tab it replaces goes to the menu), so the active tab is always seen.

  ## Fitting the container (`max={:auto}`)

  The tabs have a fixed width, so a strip wider than its container would push the page into a
  horizontal scroll. `max={:auto}` makes the strip follow the container, in two steps (opt-in: without
  it the HTML and the layout are the same as always):

    1. **Shrink.** The tabs get the same, smaller width (`--ft-w`), down to a minimum (`sm`: 160px,
       `md`: 210px, enough for ~8 characters of label; the label is truncated with an ellipsis).
       The outline is drawn in three pieces: the rounded left corner and the sloping right edge keep
       their size and only the straight middle stretches, so the curves (and the clip each tab
       gets from the previous one) stay exact at any width.
    2. **Overflow.** When the tabs do not fit even at the minimum, the last ones go into the `+N`
       menu (the same menu as `max`). The active tab is always visible: when it is one of the last,
       it takes the place of the last visible tab.

  The server renders every tab and one (hidden) menu entry per tab; the hook `LedgerUI.FolderTabsFit`
  (a `ResizeObserver` on the bar) measures and toggles `hidden`, so the choice follows the width of
  the container without a round trip and also when it changes (a sidebar opening). The tab list
  clips what does not fit (`overflow-x-clip`) and the root has `min-w-0`, so the strip never causes a
  horizontal scroll in the parent, not even before the hook runs. Needs the hook (the `ledger_ui`
  entries register it); an integer `max` keeps working as before.

  ## Markup, keyboard

  The ARIA is rendered by the server: `role="tablist"` with `role="tab"` children
  (`aria-selected`, roving `tabindex`, `aria-controls` when there is a `:content`) and a
  `role="tabpanel"` labelled by the active tab. The SVG is `aria-hidden`. The keyboard is the hook
  `LedgerUI.Tabs` (the one of `tabs/1`): ←/→ move and activate (`click` on the tab, which pushes the
  event or follows the link), Home and End go to the first and the last. A bubbling `ledger:change`
  event is dispatched as in `tabs/1`.

  Parts: `folder-tabs`, `folder-tabs-list`, `folder-tab`, `folder-tab-count`, `folder-tabs-more`,
  `folder-tabs-panel`. The colours are `bg-panel`, `ink` and `focus-ring`.
  """
  use LedgerUI.Component
  @ledger_ui_event_guard true

  import LedgerUI.Components.Dropdown, only: [dropdown: 1, dropdown_item: 1]

  @sizes ~w(md sm)

  # the tab outline, per size (viewBox == the box of the tab). The fill goes 1px below the base
  # (`L.. 55 Z`) so it covers the hairline seam with the panel at browser zoom (the active tab and
  # tab-1, which are opaque).
  @paths %{
    "md" =>
      "M0 55 L0 18 Q0 0 18 0 L200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54 L270 55 Z",
    "sm" =>
      "M0 45 L0 14 Q0 0 14 0 L150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44 L220 45 Z"
  }
  # the translucent tabs (2nd inactive onward) end at the base: a translucent fill 1px below it
  # would tint the top of the panel with a visible line
  @short_paths %{
    "md" => "M0 54 L0 18 Q0 0 18 0 L200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54 Z",
    "sm" => "M0 44 L0 14 Q0 0 14 0 L150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44 Z"
  }
  # the same outline without the base: only the focus ring is drawn on it
  @edges %{
    "md" => "M0 54 L0 18 Q0 0 18 0 L200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54",
    "sm" => "M0 44 L0 14 Q0 0 14 0 L150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44"
  }
  # The inactive tabs from the 2nd one onward are translucent: each svg is clipped by the curve of
  # the previous tab (shifted by the step 224 / 182px) so the tab behind does not show through.
  @clips %{
    "md" =>
      "[clip-path:path('M-24_-20_L-24_0_C-6_0_0_5_7_16_L26_45_C32_52_37_54_46_54_L310_56_L310_-20_Z')]",
    "sm" =>
      "[clip-path:path('M-32_-20_L-32_0_C-14_0_-8_5_-1_16_L18_35_C24_42_29_44_38_44_L260_46_L260_-20_Z')]"
  }
  @boxes %{"md" => "0 0 270 54", "sm" => "0 0 220 44"}

  # `max={:auto}`: the outline in three pieces, `{left, middle, right}`, each `{box, full, short, edge}`.
  # The ends (the rounded corner, the slope; 18|14px and 70px wide) keep their size, only the straight
  # middle stretches. The right piece is anchored to the right edge of the tab, so the previous tab's
  # slope always sits at x=46|38 of the next tab and the clip of `@clips` is right at any width.
  @pieces %{
    "md" => %{
      left: {
        "0 0 18 54",
        "M0 55 L0 18 Q0 0 18 0 L18 55 Z",
        "M0 54 L0 18 Q0 0 18 0 L18 54 Z",
        "M0 54 L0 18 Q0 0 18 0"
      },
      mid: {
        "18 0 182 54",
        "M18 55 L18 0 L200 0 L200 55 Z",
        "M18 54 L18 0 L200 0 L200 54 Z",
        "M18 0 L200 0"
      },
      right: {
        "200 0 70 54",
        "M200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54 L270 55 L200 55 Z",
        "M200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54 L200 54 Z",
        "M200 0 C218 0 224 5 231 16 L250 45 C256 52 261 54 270 54"
      }
    },
    "sm" => %{
      left: {
        "0 0 14 44",
        "M0 45 L0 14 Q0 0 14 0 L14 45 Z",
        "M0 44 L0 14 Q0 0 14 0 L14 44 Z",
        "M0 44 L0 14 Q0 0 14 0"
      },
      mid: {
        "14 0 136 44",
        "M14 45 L14 0 L150 0 L150 45 Z",
        "M14 44 L14 0 L150 0 L150 44 Z",
        "M14 0 L150 0"
      },
      right: {
        "150 0 70 44",
        "M150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44 L220 45 L150 45 Z",
        "M150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44 L150 44 Z",
        "M150 0 C168 0 174 5 181 16 L200 35 C206 42 211 44 220 44"
      }
    }
  }
  @piece_class %{
    "md" => %{
      left: "absolute top-0 h-full left-0 w-[18px] overflow-visible",
      mid: "absolute top-0 h-full left-[18px] w-[calc(100%-88px)] overflow-visible",
      right: "absolute top-0 h-full right-0 w-[70px] overflow-visible"
    },
    "sm" => %{
      left: "absolute top-0 h-full left-0 w-[14px] overflow-visible",
      mid: "absolute top-0 h-full left-[14px] w-[calc(100%-84px)] overflow-visible",
      right: "absolute top-0 h-full right-0 w-[70px] overflow-visible"
    }
  }

  @tab_dims %{
    "md" => "h-[54px] w-[270px] -mr-[46px] pl-[52px] text-[15.5px]",
    "sm" => "h-11 w-[220px] -mr-[38px] pl-10 text-[14px]"
  }
  @label_max %{"md" => "max-w-[150px]", "sm" => "max-w-[125px]"}
  @more_gap %{"md" => "ml-[58px]", "sm" => "ml-[50px]"}

  # `max={:auto}`: the width comes from `--ft-w` (set by the hook on the tab list; the fallback is the
  # full width) and the label shrinks with it (the full width minus what the label does not use)
  @auto_dims %{
    "md" => "h-[54px] w-[var(--ft-w,270px)] -mr-[46px] pl-[52px] text-[15.5px]",
    "sm" => "h-11 w-[var(--ft-w,220px)] -mr-[38px] pl-10 text-[14px]"
  }
  @auto_label %{
    "md" => "max-w-[calc(var(--ft-w,270px)-120px)]",
    "sm" => "max-w-[calc(var(--ft-w,220px)-95px)]"
  }
  # min, full width and overlap, in px (read by the hook)
  @fit %{"md" => "210 270 46", "sm" => "160 220 38"}

  # `max={:auto}`: the tab list is as wide as its tabs minus the negative margin of the last one, so the
  # tail of the last tab (its slanted edge, as wide as the overlap) would stick out and the `overflow-x-clip`
  # would cut it. The right padding (= the overlap) gives that tail room inside the clip.
  @auto_list_pad %{"md" => "pr-[46px]", "sm" => "pr-[38px]"}

  @tab_base "group/ft relative flex shrink-0 cursor-pointer items-center border-0 bg-transparent p-0 text-left font-medium " <>
              "text-muted no-underline z-(--z) transition-colors duration-150 not-data-[state=on]:hover:text-ink-2 data-[state=on]:z-10 data-[state=on]:text-ink " <>
              "focus-visible:outline-none"

  # The tones are mixed where the tab is drawn (not frozen at :root): an app that overrides
  # `--lu-bg-panel` on a container still gets the right order. The classes are literal (Tailwind
  # scans the source); light percentages, with the `dark:` ones. From the 2nd inactive tab onward
  # the tone is translucent (the background shows through).
  @path "group-data-[state=on]/ft:fill-panel"
  @tone %{
    1 =>
      "fill-[color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_4%)] dark:fill-[color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_4.5%)]",
    2 =>
      "fill-[color-mix(in_oklab,var(--lu-ink)_5%,transparent)] dark:fill-[color-mix(in_oklab,var(--lu-ink)_4%,transparent)]"
  }
  @hover "group-[:not([data-state=on]):hover]/ft:fill-[color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_1.5%)] dark:group-[:not([data-state=on]):hover]/ft:fill-[color-mix(in_oklab,var(--lu-bg-panel),var(--lu-ink)_8%)]"

  # the active tab is one shared element of the page's view transition (the name follows `data-state`,
  # which the hook moves before the server answers)
  @view_transition "data-[state=on]:[view-transition-name:lu-tab]"

  # the open outline: invisible, it only draws the focus ring
  @edge "fill-none stroke-transparent stroke-2 group-focus-visible/ft:stroke-focus-ring"

  @count "ml-0.5 inline-grid h-5 min-w-5 place-items-center rounded-[10px] bg-[color-mix(in_oklab,var(--lu-ink)_7%,transparent)] px-1.5 text-[11.5px] font-medium text-ink-2 " <>
           "group-data-[state=on]/ft:bg-ink group-data-[state=on]/ft:text-panel"

  attr :id, :string, required: true

  attr :active, :string,
    default: nil,
    doc: "The id of the active tab (the first one when `nil` or unknown)."

  attr :size, :string,
    default: "md",
    values: @sizes,
    doc: "`md`: 270×54 tabs. `sm`: 220×44."

  attr :max, :any,
    default: nil,
    doc:
      "How many tabs show; the rest go into the `+N` menu (the active tab always shows, in the place of the last visible one). `nil`: all of them. `:auto`: the tabs shrink to a minimum width and the ones that still do not fit go into the menu, following the width of the container (see \"Fitting the container\")."

  attr :on_change, :string,
    default: nil,
    doc:
      "Event name sent on click, with `phx-value-tab=<id>` (`%{\"tab\" => id}`). Not a `%JS{}`: the event carries the id."

  attr :target, :any, default: nil, doc: "The `phx-target` of the `on_change` event."

  attr :persist, :boolean,
    default: false,
    doc:
      "Keeps the active tab in `sessionStorage` per route and restores it when the page is mounted again (tabs without `patch`; see \"Keeping the chosen tab\")."

  attr :view_transition, :boolean,
    default: true,
    doc:
      "`view-transition-name: lu-tab` on the active tab. `false` when another `folder_tabs` of the page already has it (the name must be unique)."

  attr :label, :string,
    default: nil,
    doc: "The accessible name of the tab list (`aria-label`)."

  attr :class, :any, default: nil, doc: "Merged into the root."
  attr :rest, :global

  slot :tab, required: true do
    attr :id, :string, required: true, doc: "The id of the tab (`active`, `phx-value-tab`)."
    attr :label, :string, required: true
    attr :count, :any, doc: "A counter after the label (a number or a string)."
    attr :icon, :string, doc: "An icon name (see `icon/1`) before the label."
    attr :patch, :string, doc: "A live patch: the tab is a link."
  end

  slot :content, doc: "The content of the active tab (the `tabpanel`)."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def folder_tabs(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, more_label: "folder_tabs.more")
    view = view(assigns)

    assigns =
      assigns
      |> assign(:auto?, assigns.max == :auto)
      |> assign(
        :root_class,
        cx(["flex flex-col", assigns.max == :auto && "min-w-0", assigns.class])
      )
      |> assign(:fit, if(assigns.max == :auto, do: @fit[assigns.size]))
      |> assign(
        :list_class,
        if(assigns.max == :auto,
          do: ["flex min-w-0 items-end overflow-x-clip", @auto_list_pad[assigns.size]],
          else: "flex items-end"
        )
      )
      |> assign(:visible, view.visible)
      |> assign(:overflow, view.overflow)
      |> assign(:more_gap, @more_gap[assigns.size])
      |> assign(:edge_d, @edges[assigns.size])
      |> assign(:box, @boxes[assigns.size])
      |> assign(:active_id, view.active)
      |> assign(:panel_id, assigns.id <> "-panel")
      |> assign(:persist?, persist?(assigns.persist, assigns.tab))

    assigns =
      settle(assigns, changed0,
        auto?: [:max],
        fit: [:max, :size],
        list_class: [:max, :size],
        root_class: [:class, :max],
        visible: [:tab, :active, :max, :size, :id, :on_change, :target, :view_transition],
        overflow: [:tab, :active, :max, :id, :on_change, :target],
        more_gap: [:size],
        edge_d: [:size],
        box: [:size],
        active_id: [:tab, :active, :max],
        panel_id: [:id],
        persist?: [:persist, :tab]
      )

    ~H"""
    <div
      id={@id}
      data-part="folder-tabs"
      class={@root_class}
      phx-hook="LedgerUI.Tabs"
      data-lu-persist={@persist?}
      {@rest}
    >
      <div
        id={@auto? && @id <> "-bar"}
        class={if @auto?, do: "flex min-w-0 items-end", else: "flex items-end"}
        phx-hook={@auto? && "LedgerUI.FolderTabsFit"}
        data-lu-fit={@fit}
      >
        <div
          data-part="folder-tabs-list"
          role="tablist"
          aria-label={@label}
          class={@list_class}
        >
          <%= for t <- @visible do %>
            <a
              :if={t.link?}
              :key={t.id}
              id={t.dom_id}
              data-part="folder-tab"
              data-state={t.on? && "on"}
              class={t.class}
              style={t.style}
              role="tab"
              aria-selected={to_string(t.on?)}
              aria-controls={@content != [] && t.on? && @panel_id}
              tabindex={if(t.on?, do: "0", else: "-1")}
              {t.link_rest}
              {t.attrs}
            >
              <.outline t={t} auto?={@auto?} box={@box} edge_d={@edge_d} />
              <.label_inner t={t} />
            </a>
            <button
              :if={!t.link?}
              :key={t.id}
              id={t.dom_id}
              type="button"
              data-part="folder-tab"
              data-state={t.on? && "on"}
              class={t.class}
              style={t.style}
              role="tab"
              aria-selected={to_string(t.on?)}
              aria-controls={@content != [] && t.on? && @panel_id}
              tabindex={if(t.on?, do: "0", else: "-1")}
              {t.attrs}
            >
              <.outline t={t} auto?={@auto?} box={@box} edge_d={@edge_d} />
              <.label_inner t={t} />
            </button>
          <% end %>
        </div>
        <.dropdown
          :if={@overflow != []}
          id={@id <> "-more"}
          anchor_class={["z-10 self-center", @more_gap]}
          placement="bottom-start"
          hidden={@auto?}
          data-fit-more={@auto? && "1"}
        >
          <:toggle :let={trig}>
            <button
              type="button"
              data-part="folder-tabs-more"
              aria-label={@more_label}
              class="inline-flex h-8 cursor-pointer items-center gap-1 rounded-[10px] border border-line bg-panel px-2.5 text-[13px] text-ink-2 hover:text-ink focus-visible:shadow-focus-control focus-visible:outline-none"
              {trig}
            >
              <%= if @auto? do %>
                +<span data-part="folder-tabs-more-count">0</span>
              <% else %>
                +{length(@overflow)}
              <% end %>
              <.icon name="chevron-down" size="sm" />
            </button>
          </:toggle>
          <.dropdown_item :for={t <- @overflow} :key={t.id} {t.item_attrs}>
            {t.label}
            <:trailing :if={t.count != nil}>{t.count}</:trailing>
          </.dropdown_item>
        </.dropdown>
      </div>
      <div
        :if={@content != []}
        id={@panel_id}
        data-part="folder-tabs-panel"
        role="tabpanel"
        aria-labelledby={@id <> "-tab-" <> @active_id}
        class="rounded-2xl rounded-tl-none bg-panel p-6"
      >
        {render_slot(@content)}
      </div>
    </div>
    """
  end

  # ---------------------------------------------------------------------------------------
  # which tabs show, which go to the menu

  # the tab is kept in the browser only when no tab is a link (with `patch` the URL is the state)
  defp persist?(persist, tabs),
    do: persist == true and not Enum.any?(tabs, &is_binary(&1[:patch]))

  defp view(%{max: :auto} = a) do
    tabs = a.tab
    first = tabs |> List.first() |> Map.fetch!(:id)
    active = if Enum.any?(tabs, &(&1.id == a.active)), do: a.active, else: first
    n = length(tabs)

    {visible, _} =
      tabs
      |> Enum.with_index()
      |> Enum.map_reduce(0, fn {t, i}, inactive ->
        on? = t.id == active
        tone = if on?, do: nil, else: min(inactive + 1, 2)
        {visible_tab(t, a, on?, tone, n - i), if(on?, do: inactive, else: inactive + 1)}
      end)

    # one hidden entry per tab: the hook shows the ones of the tabs it hides
    overflow =
      Enum.map(tabs, fn t ->
        o = overflow_tab(t, a)
        %{o | item_attrs: Map.merge(o.item_attrs, %{hidden: true, "data-fit-tab": t.id})}
      end)

    %{active: active, visible: visible, overflow: overflow}
  end

  defp view(a) do
    tabs = a.tab
    first = tabs |> List.first() |> Map.fetch!(:id)
    active = if Enum.any?(tabs, &(&1.id == a.active)), do: a.active, else: first
    {shown, hidden} = split(tabs, active, a.max)
    n = length(shown)

    {visible, _} =
      shown
      |> Enum.with_index()
      |> Enum.map_reduce(0, fn {t, i}, inactive ->
        on? = t.id == active
        tone = if on?, do: nil, else: min(inactive + 1, 2)
        {visible_tab(t, a, on?, tone, max(n - i, 1)), if(on?, do: inactive, else: inactive + 1)}
      end)

    %{active: active, visible: visible, overflow: Enum.map(hidden, &overflow_tab(&1, a))}
  end

  # more tabs than `max`: the first `max` show; an active tab in the rest takes the last place
  defp split(tabs, _active, max) when not is_integer(max) or max < 1 or length(tabs) <= max,
    do: {tabs, []}

  defp split(tabs, active, max) do
    {head, rest} = Enum.split(tabs, max)

    if Enum.any?(head, &(&1.id == active)) do
      {head, rest}
    else
      current = Enum.find(rest, &(&1.id == active))
      shown = Enum.take(head, max - 1) ++ [current]
      {shown, Enum.reject(tabs, &(&1 in shown))}
    end
  end

  defp visible_tab(t, a, on?, tone, z) do
    link? = is_binary(t[:patch])

    %{
      id: t.id,
      dom_id: "#{a.id}-tab-#{t.id}",
      link?: link?,
      on?: on?,
      class: [
        @tab_base,
        if(a.max == :auto, do: @auto_dims[a.size], else: @tab_dims[a.size]),
        a.view_transition && @view_transition
      ],
      style: "--z:#{z}",
      path_class: [@path, tone && [@tone[tone], @hover]],
      svg_class: tone == 2 && @clips[a.size],
      parts: if(a.max == :auto, do: outline_pieces(a.size, tone == 2)),
      path_d: if(tone == 2, do: @short_paths[a.size], else: @paths[a.size]),
      edge_class: @edge,
      label_class: [
        "truncate",
        if(a.max == :auto, do: @auto_label[a.size], else: @label_max[a.size])
      ],
      count_class: @count,
      label: t.label,
      count: t[:count],
      icon: t[:icon],
      link_rest: if(link?, do: LedgerUI.LinkAttrs.resolve(%{patch: t.patch}), else: %{}),
      attrs: event_attrs(t, a)
    }
  end

  defp overflow_tab(t, a) do
    item =
      if is_binary(t[:patch]), do: %{patch: t.patch}, else: %{}

    %{id: t.id, label: t.label, count: t[:count], item_attrs: Map.merge(item, event_attrs(t, a))}
  end

  # the click that asks the server for the tab: `phx-click` + `phx-value-tab`
  defp event_attrs(_t, %{on_change: nil}), do: %{}

  defp event_attrs(t, a) do
    %{"phx-click": a.on_change, "phx-value-tab": t.id}
    |> then(fn m -> if a.target, do: Map.put(m, :"phx-target", a.target), else: m end)
  end

  # the three pieces of the outline (`max={:auto}`), with the clip on the wrapper so its origin is the
  # left edge of the tab, as in the fixed-width outline
  defp outline_pieces(size, short?) do
    for k <- [:left, :mid, :right] do
      {box, full, short, edge} = @pieces[size][k]

      %{
        key: k,
        class: @piece_class[size][k],
        box: box,
        d: if(short?, do: short, else: full),
        edge_d: edge
      }
    end
  end

  attr :t, :map, required: true
  attr :auto?, :boolean, required: true
  attr :box, :string, required: true
  attr :edge_d, :string, required: true

  defp outline(%{auto?: false} = assigns) do
    ~H"""
    <.shape
      box={@box}
      d={@t.path_d}
      edge_d={@edge_d}
      class={@t.path_class}
      edge_class={@t.edge_class}
      svg_class={@t.svg_class}
    />
    """
  end

  defp outline(assigns) do
    ~H"""
    <span class={["pointer-events-none absolute inset-0", @t.svg_class]} aria-hidden="true">
      <svg
        :for={p <- @t.parts}
        :key={p.key}
        class={p.class}
        viewBox={p.box}
        preserveAspectRatio="none"
        focusable="false"
      >
        <path d={p.d} class={@t.path_class} />
        <path d={p.edge_d} class={@t.edge_class} />
      </svg>
    </span>
    """
  end

  attr :box, :string, required: true
  attr :d, :string, required: true
  attr :edge_d, :string, required: true
  attr :class, :any, required: true
  attr :edge_class, :string, required: true
  attr :svg_class, :any, default: nil

  defp shape(assigns) do
    ~H"""
    <svg
      class={["pointer-events-none absolute inset-0 size-full overflow-visible", @svg_class]}
      viewBox={@box}
      aria-hidden="true"
      focusable="false"
    >
      <path d={@d} class={@class} />
      <path d={@edge_d} class={@edge_class} />
    </svg>
    """
  end

  attr :t, :map, required: true

  defp label_inner(assigns) do
    ~H"""
    <span class="relative inline-flex items-center gap-2">
      <.icon :if={@t.icon} name={@t.icon} size="md" />
      <span class={@t.label_class}>{@t.label}</span>
      <span :if={@t.count != nil} data-part="folder-tab-count" class={@t.count_class}>{@t.count}</span>
    </span>
    """
  end
end
