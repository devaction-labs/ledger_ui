defmodule LedgerUI.Components.Rail do
  @moduledoc """
  `rail/1`: the floating navigation rail of the Aurora look, with a preview card on each item, and
  `rail_user_menu/1`, the account menu for its bottom group.

      <.rail id="rail" current={@current_path} variant="compact" shape="rounded">
        <:top><.logo /></:top>
        <:item path="/contatos" icon="users" label="Contatos" count={214} alert={true}
               preview_title="Contatos" preview_description="Clientes e pessoas">
          <div class="grid h-full place-items-center"><.icon name="users" size="xl" /></div>
        </:item>
        <:item path="/relatorios" icon="chart" label="Relatorios" disabled={true} />
        <:bottom>
          <.rail_user_menu id="rail-user" name="Ana Souza" email="ana@example.com"
                           profile_path="/perfil" settings_path="/config" sign_out_path="/sair" />
        </:bottom>
      </.rail>

  ## Why the preview is not a nested slot

  HEEx has no slots inside slots, so `<:item><:preview>` cannot be written. The preview of an item is
  described on the `:item` itself: the attrs `preview_title` and `preview_description` are its texts and
  **the body of the `:item` is its thumbnail** (96px high, free drawing). An item with neither a title
  nor a description has no preview.

  ## Look

  The Panelo rail: three flat groups (top, navigation, bottom), no card, no border, 4px between the
  buttons. `variant="compact"` is 48px wide (icons); `"expanded"` is 232px with the label
  and the `count`. An item is 36x36, radius 9, icon 18px `ink-2`; the active one is ink at 8% (`bg-ink/8`) and
  `ink`; `alert` draws a 6px red dot at the corner. The logo of the `:top` slot is a 22px black square of radius 7 (`bg-inverse text-on-inverse`,
  black on the light theme) centred in a 36px button, with 10px under it; `disabled` is dimmed (`opacity-35`), not
  navigable and `aria-disabled`. `shape="pill"` makes the items fully round (the groups draw no card, so only the items change).

  ## Collapsing `expanded` on the client

  `variant="expanded"` reads `data-collapsed` of an ancestor (`<html>` by convention, the attribute
  `sidebar_script/1` and the `LedgerUI.Sidebar` hook also use): with it, on `md` and up, the rail is
  48px, the icons sit where `compact` has them, and the labels and counts leave with `opacity` and
  `clip-path` (120ms; they are not removed, so the accessible names stay). No hook and no round trip:

      <.button phx-click={JS.toggle_attribute({"data-collapsed", ""}, to: "html")}>Collapse</.button>

  Inside `shell layout="aurora"` the rail fills its column and the shell animates the column
  (`grid-template-columns`, 200ms), so the page is not laid out by a `width` animation. `compact`
  ignores `data-collapsed`. What you put in `:top` and `:bottom` must fit in 48px by itself.

  Below `md` the rail becomes a floating bottom bar (`bg-panel` with a `line-strong` border, radius 20, 64px high): the `:top` group
  and the labels go away, the previews are off.

  ## Groups of items

  `group` on an `:item` names the block it belongs to. Neighbouring items with the same value form a
  block, and a hairline (`data-part="rail-divider"`, `aria-hidden`) is drawn wherever the value
  changes from one item to the next (an item without `group` is a block of its own kind: `nil` is a
  value too). The value is only compared, never shown. The blocks stay inside the one navigation
  group, so they scroll together. Without `group` on any item nothing is rendered for it.

      <:item path="/" icon="home" label="Início" group="overview" />
      <:item path="/painel" icon="chart" label="Painel" group="overview" />
      <:item path="/contratos" icon="file" label="Contratos" group="manage" />
      <:item path="/usuarios" icon="users" label="Usuários" group="admin" />

  ## Many items

  When the items do not fit, the navigation group scrolls and `:top` and `:bottom` stay whole and
  visible: vertically in the rail (give the rail a height, as `shell layout="aurora"` does),
  horizontally in the bottom bar below `md`, where `:bottom` stays at the end of the bar. The
  scrollbar is hidden (a compact item is 36px wide); wheel, touch and the keyboard focus scroll it.
  The `LedgerUI.RailPreview` hook scrolls that group (never the page) to bring the active item into view on mount and when the active item changes.

  ## Active item

  `current` (the path of the page, a query string is ignored) activates the item whose `path` equals it
  or is a prefix of it on a segment boundary (`/contatos` is active on `/contatos/3`, not on
  `/contatos-2`; `/` only on the root). With two matches the longest path wins. The item is a
  `<.link navigate>` with `aria-current="page"`.

  ## Preview

  Every preview is in the DOM, hidden (`popover="manual"`, 220px wide), and the item points at it with
  `aria-describedby`. The hook `LedgerUI.RailPreview` (`priv/static/ledger_ui/hooks/rail_preview.js`)
  only shows and positions it: it puts the card in the browser's top layer (above every stacking
  context and `overflow`, so the page content never covers it) at the right edge of the rail plus 8px,
  aligned to the item and kept inside the viewport. It opens after `preview_delay` ms (80) of hover
  (never on touch) or keyboard focus, moves to the next item without delay and without animating
  again, closes when the pointer leaves the item, when the focus leaves the rail, on a click and on Esc. It keeps no listener on `document` or `window` while closed. With reduced
  motion there is no animation.

  ## Prefetch

  With `prefetch`, 80 ms of hover or keyboard focus on an item pushes `"lu:prefetch"` with
  `%{"to" => path}` to the LiveView that renders the rail, once per destination and per hover (not
  for the current page, a disabled item, or with `navigator.connection.saveData`). The kit keeps
  no cache: the LiveView **must** handle the event (an unhandled event crashes it) and only warm
  what the page will read. The contract is in the guide "Cromo persistente", section "Prefetch no
  hover do menu".

      <.rail id="rail" current={@current_path} prefetch>

      def handle_event("lu:prefetch", %{"to" => to}, socket) do
        MyApp.Prefetch.warm(to, socket.assigns.current_user)
        {:noreply, socket}
      end

  Styled only with Tailwind utilities; elements carry `data-part` (`rail`, `rail-group`, `rail-item`,
  `rail-alert`, `rail-preview`, `rail-user-menu`...).
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Avatar
  alias LedgerUI.Components.Popover
  alias LedgerUI.Components.ThemeSwitch

  @root "relative flex h-full flex-col justify-between max-md:fixed max-md:inset-x-3.5 max-md:bottom-3.5 max-md:z-40 max-md:h-16 max-md:w-auto max-md:flex-row max-md:items-center max-md:justify-around max-md:rounded-xl max-md:border max-md:border-line-strong max-md:bg-panel max-md:px-2"
  # `expanded` collapses on the client (`data-collapsed` on an ancestor, `<html>` by convention): 232px -> 48px.
  # Inside the rail column of `shell layout="aurora"` it fills the column, whose width the shell
  # animates with `grid-template-columns`; alone, it animates its own width.
  # (The classes are written out in full: Tailwind reads them from this file.)
  @width %{
    "compact" => "w-12 items-center md:gap-1",
    # `card`: the 44px card of the "rail + panel" sidebar of the Panelo board (it has a box, the others do not)
    "card" =>
      "w-11 items-center rounded-lg border border-line-strong bg-panel md:min-h-40 md:gap-1 md:p-1.5",
    "expanded" =>
      "w-[232px] items-stretch md:gap-1 md:in-data-[collapsed]:w-12 md:in-[[data-part=shell-rail]]:w-full md:transition-[width] md:duration-200 md:ease-[cubic-bezier(.2,.8,.2,1)] motion-reduce:transition-none"
  }
  @group_base "flex flex-col gap-1 p-0"
  # `:top` and `:bottom` never shrink; below `md` their children sit straight in the bar.
  @group @group_base <> " flex-none max-md:contents"
  # The navigation group is the one that scrolls when the items do not fit (#175): vertically in the
  # rail (it shrinks, `:top` and `:bottom` stay whole), horizontally in the bottom bar below `md`,
  # where it has no background of its own (the bar has it) and takes the room `:bottom` leaves. No scrollbar:
  # a classic one would take 8 of the 40px of a compact item. No smooth scrolling, so nothing to
  # turn off with reduced motion. The previews are `fixed` siblings of the groups, not clipped.
  # (No `max-md:contents` here: it would fight `max-md:flex` in the same variant.)
  @group_nav @group_base <>
               " min-h-0 overscroll-contain [scrollbar-width:none] [&::-webkit-scrollbar]:hidden md:overflow-y-auto max-md:h-full max-md:min-w-0 max-md:flex-1 max-md:flex-row max-md:items-center max-md:overflow-x-auto max-md:overflow-y-hidden max-md:rounded-none max-md:border-0 max-md:bg-transparent max-md:px-1 max-md:py-0"
  # 27px = half the width of a compact group (a capsule); a fixed radius keeps the expanded one a stadium, not an ellipse
  @group_shape %{"rounded" => "rounded-xl", "pill" => "rounded-[27px]"}
  @stack "flex min-h-0 flex-col max-md:contents"
  @stack_gap %{
    "compact" => "items-center gap-1",
    "card" => "items-center gap-1",
    "expanded" => "gap-1"
  }

  # `max-md:mx-auto`: the auto margins spread the items along the bottom bar (as `justify-around` did)
  # and are 0 when the items overflow, so the first one stays reachable by scrolling.
  @item "relative flex-none no-underline outline-none [&_svg]:size-[18px] focus-visible:shadow-focus-control max-md:mx-auto max-md:size-11 max-md:justify-center max-md:px-0"
  # the button of `card`: 32px, radius 8, a 16px icon
  @item_card "relative flex-none no-underline outline-none [&_svg]:size-4 focus-visible:shadow-focus-control max-md:mx-auto max-md:size-11 max-md:justify-center max-md:px-0 grid size-8 place-items-center rounded-sm transition-colors"
  @item_variant %{
    "compact" => "grid size-9 place-items-center transition-colors",
    # collapsed: 15px of padding puts the 18px icon where `compact` has it (the centre of the 48px rail)
    "expanded" =>
      "flex h-9 w-full items-center gap-3 px-[9px] text-[13.5px] font-medium md:in-data-[collapsed]:overflow-hidden md:in-data-[collapsed]:px-[15px] transition-[padding,background-color,color] duration-200 motion-reduce:transition-none"
  }
  # The label and the count of `expanded` leave with opacity and a clip (never `display: none` or a
  # width): nothing is laid out again and the name stays there for screen readers.
  # (`inset(0)` open: the two ends of the clip interpolate.)
  @label_out "md:transition-[opacity,clip-path] md:duration-[120ms] md:[clip-path:inset(0)] md:in-data-[collapsed]:opacity-0 md:in-data-[collapsed]:[clip-path:inset(0_100%_0_0)] motion-reduce:transition-none"
  @item_shape %{"rounded" => "rounded-[9px]", "pill" => "rounded-full"}
  @item_on "cursor-pointer bg-ink/8 text-ink"
  @item_off "cursor-pointer text-ink-2 hover:bg-hover hover:text-ink"
  @item_disabled "cursor-not-allowed text-ink-2 opacity-35"

  # Between two blocks of items (`group` of the `:item`): a hairline across the group, upright in the bottom bar.
  # In the compact and card rails (`items-center`) the hairline has a width of its own: with none it would be 0px wide.
  @divider "mx-3 my-1.5 h-px flex-none bg-line-strong max-md:mx-1 max-md:my-0 max-md:h-5 max-md:w-px"
  @divider_narrow "my-1.5 h-px w-6 flex-none self-center bg-line-strong max-md:my-0 max-md:h-5 max-md:w-px"

  @dot "size-1.5 flex-none rounded-full bg-neg"

  @preview "pointer-events-none fixed inset-auto z-50 m-0 hidden w-[220px] flex-col gap-2.5 overflow-visible rounded-[18px] border-0 bg-tip p-2.5 text-white shadow-popover before:absolute before:top-(--ay) before:-left-1.5 before:size-3 before:rotate-45 before:rounded-[3px] before:bg-inherit before:content-[''] data-[side=left]:before:right-[-6px] data-[side=left]:before:left-auto md:data-[open]:flex"

  attr :id, :string,
    required: true,
    doc: "Needed by the hook; the ids of the previews derive from it."

  attr :current, :string,
    default: nil,
    doc: "Path of the current page; picks the active item (see \"Active item\")."

  attr :variant, :string,
    default: "compact",
    values: ~w(compact expanded card),
    doc:
      "`compact`: 48px, icons only. `expanded`: 232px with the label and the count. `card`: 44px in a card (`bg-panel`, `line-strong` border, radius 14, 32px buttons), the icon rail that sits beside `resource_panel/1`."

  attr :shape, :string,
    default: "rounded",
    values: ~w(rounded pill),
    doc: "`rounded`: radius 9 items (the Panelo board). `pill`: fully round."

  attr :preview_delay, :integer,
    default: 80,
    doc: "Milliseconds of hover or focus before a preview opens."

  attr :prefetch, :boolean,
    default: false,
    doc:
      "Pushes `\"lu:prefetch\"` (`%{\"to\" => path}`) after 80 ms of hover or focus on an item; the LiveView must handle it (see \"Prefetch\")."

  attr :label, :string,
    default: nil,
    doc: "`aria-label` of the `nav` (default: \"Main navigation\")."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :class, :any, default: nil, doc: "Layout only."
  attr :rest, :global

  slot :top, doc: "Group above the navigation: the brand, a search button."
  slot :bottom, doc: "Group below: sign out, `rail_user_menu/1`."

  slot :item,
    doc: "A navigation item. Its body is the thumbnail of the preview (96px high)." do
    attr :path, :string,
      required: true,
      doc: "Destination (`<.link navigate>`) and what `current` is matched against."

    attr :icon, :string, required: true, doc: "Icon name (`users` or `huge-users`)."

    attr :label, :string,
      required: true,
      doc: "The name; shown in `expanded`, otherwise only for screen readers."

    attr :group, :string,
      doc:
        "Name of the block the item belongs to: neighbouring items with the same value form a block, and a divider is drawn where the value changes (see \"Groups of items\")."

    attr :alert, :boolean, doc: "A red dot with a ring: something needs attention."
    attr :disabled, :boolean, doc: "Dimmed, not navigable, `aria-disabled`."
    attr :count, :integer, doc: "A number shown at the end of the item in `expanded`."
    attr :preview_title, :string, doc: "Title of the preview card (15px, white)."
    attr :preview_description, :string, doc: "Text of the preview card (13px, white 62%)."
  end

  def rail(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, label: "rail.label")

    assigns =
      assigns
      |> assign(:root_class, cx([@root, @width[assigns.variant], assigns.class]))
      |> assign(:group_class, cx([@group, @group_shape[assigns.shape]]))
      |> assign(:nav_class, cx([@group_nav, @group_shape[assigns.shape]]))
      |> assign(:stack_class, cx([@stack, @stack_gap[assigns.variant]]))
      |> assign(:entries, entries(assigns.id, assigns.item, assigns.current))

    assigns =
      settle(assigns, changed0,
        root_class: [:variant, :class],
        group_class: [:shape],
        nav_class: [:shape],
        stack_class: [:variant]
      )

    ~H"""
    <nav
      id={@id}
      aria-label={@label}
      phx-hook="LedgerUI.RailPreview"
      data-part="rail"
      data-variant={@variant}
      data-shape={@shape}
      data-lu-delay={@preview_delay}
      data-lu-prefetch={@prefetch}
      class={@root_class}
      {@rest}
    >
      <div data-part="rail-stack" class={@stack_class}>
        <div
          :if={@top != []}
          data-part="rail-group"
          data-group="top"
          class={[@group_class, "mb-1.5 max-md:hidden"]}
        >
          {render_slot(@top)}
        </div>
        <div :if={@entries != []} data-part="rail-group" data-group="nav" class={@nav_class}>
          <.rail_item
            :for={e <- @entries}
            :key={e.path}
            path={e.path}
            icon={e.icon}
            label={e.label}
            variant={@variant}
            shape={@shape}
            on={e.on}
            alert={e.alert}
            disabled={e.disabled}
            divider={e.divider}
            count={e.count}
            describedby={e.pv_id}
            alert_label={I18n.t("rail.alert", @locale)}
          />
        </div>
      </div>
      <div :if={@bottom != []} data-part="rail-group" data-group="bottom" class={@group_class}>
        {render_slot(@bottom)}
      </div>
      <.rail_preview
        :for={e <- @entries}
        :if={e.pv_id}
        :key={e.pv_id}
        id={e.pv_id}
        title={e.pv_title}
        description={e.pv_description}
        slot={e.slot}
      />
    </nav>
    """
  end

  # The data of each item, computed once per render of the rail (the active one is the longest match).
  defp entries(id, items, current) do
    active = active_path(items, current)

    items
    |> Enum.zip(dividers(items))
    |> Enum.with_index()
    |> Enum.map(fn {{item, divider}, i} ->
      title = item[:preview_title]
      desc = item[:preview_description]
      preview? = title != nil or desc != nil

      %{
        path: item.path,
        icon: item.icon,
        label: item.label,
        on: item.path == active,
        alert: item[:alert] == true,
        disabled: item[:disabled] == true,
        divider: divider,
        count: item[:count],
        pv_id: if(preview?, do: "#{id}-pv-#{i}"),
        pv_title: title,
        pv_description: desc,
        slot: item
      }
    end)
  end

  # true for an item whose `group` differs from the one of the item before it (never for the first).
  defp dividers([]), do: []

  defp dividers([_ | rest] = items) do
    [false | Enum.zip_with(items, rest, &(&1[:group] != &2[:group]))]
  end

  defp active_path(_items, nil), do: nil

  defp active_path(items, current) do
    cp = path_of(current)

    items
    |> Enum.reject(&(&1[:disabled] == true))
    |> Enum.map(& &1.path)
    |> Enum.filter(fn p ->
      pp = path_of(p)
      pp == cp or (pp != "/" and String.starts_with?(cp, String.trim_trailing(pp, "/") <> "/"))
    end)
    |> Enum.max_by(&byte_size(path_of(&1)), fn -> nil end)
  end

  defp path_of(url), do: url |> String.split(["?", "#"]) |> hd()

  attr :path, :string, required: true
  attr :icon, :string, required: true
  attr :label, :string, required: true
  attr :variant, :string, required: true
  attr :shape, :string, required: true
  attr :on, :boolean, default: false
  attr :alert, :boolean, default: false
  attr :disabled, :boolean, default: false
  attr :divider, :boolean, default: false
  attr :count, :integer, default: nil
  attr :describedby, :string, default: nil
  attr :alert_label, :string, required: true

  defp rail_item(%{disabled: true} = assigns) do
    ~H"""
    <span :if={@divider} aria-hidden="true" data-part="rail-divider" class={divider(@variant)}></span><span
      role="link"
      aria-disabled="true"
      aria-describedby={@describedby}
      data-part="rail-item"
      data-rail-item
      data-disabled
      class={item_class(@variant, @shape, false, true)}
    >
      <.item_body
        icon={@icon}
        label={@label}
        variant={@variant}
        alert={@alert}
        count={@count}
        alert_label={@alert_label}
      />
    </span>
    """
  end

  defp rail_item(assigns) do
    ~H"""
    <span :if={@divider} aria-hidden="true" data-part="rail-divider" class={divider(@variant)}></span><.link
      navigate={@path}
      aria-current={@on && "page"}
      aria-describedby={@describedby}
      data-part="rail-item"
      data-rail-item
      class={item_class(@variant, @shape, @on, false)}
    >
      <.item_body
        icon={@icon}
        label={@label}
        variant={@variant}
        alert={@alert}
        count={@count}
        alert_label={@alert_label}
      />
    </.link>
    """
  end

  defp item_class("card", _shape, on, disabled) do
    cx([
      @item_card,
      cond do
        disabled -> @item_disabled
        on -> @item_on
        true -> @item_off
      end
    ])
  end

  defp item_class(variant, shape, on, disabled) do
    cx([
      @item,
      @item_variant[variant],
      @item_shape[shape],
      cond do
        disabled -> @item_disabled
        on -> @item_on
        true -> @item_off
      end
    ])
  end

  attr :icon, :string, required: true
  attr :label, :string, required: true
  attr :variant, :string, required: true
  attr :alert, :boolean, required: true
  attr :count, :integer, default: nil
  attr :alert_label, :string, required: true

  defp item_body(%{variant: "expanded"} = assigns) do
    ~H"""
    <.icon name={@icon} />
    <span data-part="rail-label" class={["max-md:sr-only min-w-0 flex-1 truncate", label_out()]}>{@label}</span>
    <span
      :if={@count || @alert}
      data-part="rail-meta"
      class={["flex items-center gap-2 max-md:hidden", label_out()]}
    >
      <span :if={@count} class="text-[12px] font-normal text-muted tabular-nums">{@count}</span>
      <span :if={@alert} data-part="rail-alert" class={dot()}></span>
    </span>
    <span :if={@alert} class="sr-only">{@alert_label}</span>
    """
  end

  defp item_body(assigns) do
    ~H"""
    <.icon name={@icon} />
    <span class="sr-only">{@label}<span :if={@count}> ({@count})</span></span>
    <span :if={@alert} data-part="rail-alert" class={[dot(), "absolute top-2 right-2"]}></span>
    <span :if={@alert} class="sr-only">{@alert_label}</span>
    """
  end

  defp dot, do: @dot
  defp divider("expanded"), do: @divider
  defp divider(_), do: @divider_narrow
  defp label_out, do: @label_out

  attr :id, :string, required: true
  attr :title, :string, default: nil
  attr :description, :string, default: nil
  attr :slot, :any, required: true

  defp rail_preview(assigns) do
    ~H"""
    <div
      id={@id}
      popover="manual"
      role="tooltip"
      data-part="rail-preview"
      data-lu-rail-preview
      class={preview_class()}
    >
      <div
        :if={@slot.inner_block}
        data-part="rail-preview-art"
        class="relative h-24 overflow-hidden rounded-md bg-white/8"
      >
        {render_slot(@slot)}
      </div>
      <b :if={@title} class="px-1 text-[15px] leading-5 font-medium text-white">{@title}</b>
      <span
        :if={@description}
        class={["px-1 pb-1 text-[13px] leading-[18px] text-white/62", @title && "-mt-1.5"]}
      >
        {@description}
      </span>
    </div>
    """
  end

  @doc false
  # The classes of a preview card; `Sidebar` (`format="aurora"`) draws the same card.
  def preview_class, do: @preview

  # -- user menu -----------------------------------------------------------------------------------

  @menu_item "flex h-[38px] w-full cursor-pointer items-center gap-2.5 rounded-[10px] border-0 bg-transparent px-2 text-left text-[14px] text-ink no-underline outline-none hover:bg-hover focus-visible:shadow-focus-control [&_svg]:size-[17px] [&_svg]:text-ink-2"

  attr :id, :string, required: true

  attr :name, :string,
    required: true,
    doc: "Shown in the header of the menu; gives the initials of the avatar."

  attr :email, :string, default: nil, doc: "Shown under the name."
  attr :src, :string, default: nil, doc: "Picture of the avatar."

  attr :profile_path, :string,
    default: nil,
    doc: "Destination of \"Profile\"; no item without it."

  attr :settings_path, :string,
    default: nil,
    doc: "Destination of \"Settings\"; no item without it."

  attr :sign_out_path, :string,
    default: nil,
    doc: "Destination of \"Sign out\"; no item without it."

  attr :sign_out_method, :string,
    default: "delete",
    doc: "HTTP method of the sign out link (`<.link method>`)."

  attr :theme, :boolean,
    default: true,
    doc:
      "The sun / moon / monitor choice (`theme_switch/1`, same hook and storage; its id is `<id>-theme`)."

  attr :placement, :string,
    default: "right-end",
    doc: "Where the menu opens (a `popover/1` placement); it flips when there is no room."

  attr :label, :string,
    default: nil,
    doc: "`aria-label` of the avatar button (default: \"Account menu\")."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :item,
    doc:
      "An extra entry of the menu, after Theme and before \"Sign out\", with the look of the built-in ones." do
    attr :label, :string, required: true, doc: "The text of the entry."
    attr :icon, :string, doc: "Icon name (`shield` or `huge-shield`); no icon without it."
    attr :navigate, :string, doc: "Destination in the same `live_session` (`<.link navigate>`)."
    attr :patch, :string, doc: "Destination in the same LiveView (`<.link patch>`)."
    attr :href, :string, doc: "A plain link (`<.link href>`)."
    attr :method, :string, doc: "HTTP method of an `href` link (`<.link method>`; default `get`)."
  end

  slot :footer,
    doc:
      "A discreet line at the end of the menu, after \"Sign out\" (the version of the system): 12px, muted, above a hairline."

  @doc """
  The account menu of the rail: the avatar is the trigger of a 280px popover with the header (avatar,
  name, e-mail), Profile, Settings, Theme (`theme_switch/1`) and Sign out. Put it in the `:bottom` slot of
  `rail/1`.

  The `:item` slot adds entries of the app before "Sign out" (same markup as the built-in ones:
  a `<.link>` with `data-part="rail-user-item"`), and `:footer` a discreet last line
  (`data-part="rail-user-footer"`):

      <.rail_user_menu id="rail-user" name="Ana Souza" sign_out_path="/sair">
        <:item icon="shield" label="Segurança" navigate="/seguranca" />
        <:item icon="eye" label="Ver como cliente" href="/portal" method="post" />
        <:footer>v1.42.0</:footer>
      </.rail_user_menu>
  """
  def rail_user_menu(assigns) do
    assigns = I18n.texts(assigns, label: "rail.user_menu")

    # `<.user_item :for>` and the footer are glued to the sign out link (`/><.link`, `</.link><div`)
    # on purpose: a line of their own would leave its whitespace in the HTML even without the slots,
    # and without them the HTML is byte for byte the one of 0.28.0 (the same goes for the divider of
    # `rail_item/1`).

    ~H"""
    <Popover.popover
      id={@id}
      width="280px"
      placement={@placement}
      fallbacks={["top-end", "bottom-end", "left-end"]}
      label={@label}
      locale={@locale}
      class={@class}
      data-part="rail-user-menu"
      {@rest}
    >
      <:trigger :let={aria}>
        <button
          type="button"
          aria-label={@label}
          data-part="rail-user-trigger"
          class="grid size-9 cursor-pointer place-items-center rounded-[9px] border-0 bg-transparent p-0 outline-none focus-visible:shadow-focus-control"
          {aria}
        >
          <Avatar.avatar name={@name} src={@src} size={36} shape="rounded" />
        </button>
      </:trigger>
      <div class="-m-1.5 flex flex-col gap-0.5">
        <div
          data-part="rail-user-head"
          class="mb-1.5 flex items-center gap-2.5 border-b border-line px-2 pt-2 pb-3"
        >
          <Avatar.avatar name={@name} src={@src} size={36} shape="rounded" />
          <div class="min-w-0">
            <b class="block truncate text-[14.5px] font-semibold text-ink">{@name}</b>
            <span :if={@email} class="block truncate text-[12.5px] text-muted">{@email}</span>
          </div>
        </div>
        <.link
          :if={@profile_path}
          navigate={@profile_path}
          data-part="rail-user-item"
          class={menu_item()}
        >
          <.icon name="user" />{I18n.t("rail.profile", @locale)}
        </.link>
        <.link
          :if={@settings_path}
          navigate={@settings_path}
          data-part="rail-user-item"
          class={menu_item()}
        >
          <.icon name="settings" />{I18n.t("rail.settings", @locale)}
        </.link>
        <div
          :if={@theme}
          data-part="rail-user-theme"
          class="flex h-[38px] items-center gap-2.5 px-2 text-[14px] text-ink"
        >
          <.icon name="palette" class="text-ink-2" />
          <span class="flex-1">{I18n.t("rail.theme", @locale)}</span>
          <ThemeSwitch.theme_switch id={@id <> "-theme"} size="sm" locale={@locale} />
        </div>
        <.user_item
          :for={item <- @item}
          label={item.label}
          icon={item[:icon]}
          navigate={item[:navigate]}
          patch={item[:patch]}
          href={item[:href]}
          method={item[:method] || "get"}
        /><.link
          :if={@sign_out_path}
          href={@sign_out_path}
          method={@sign_out_method}
          data-part="rail-user-item"
          class={menu_item()}
        >
          <.icon name="logout" />{I18n.t("rail.sign_out", @locale)}
        </.link><div
          :if={@footer != []}
          data-part="rail-user-footer"
          class="mt-1.5 border-t border-line px-2 pt-2.5 pb-1 text-[12px] text-muted"
        >
          {render_slot(@footer)}
        </div>
      </div>
    </Popover.popover>
    """
  end

  attr :label, :string, required: true
  attr :icon, :string, default: nil
  attr :navigate, :string, default: nil
  attr :patch, :string, default: nil
  attr :href, :string, default: nil
  attr :method, :string, default: "get"

  # An entry of the `:item` slot: the same link as Profile, Settings and Sign out.
  defp user_item(assigns) do
    ~H"""
    <.link
      navigate={@navigate}
      patch={@patch}
      href={@href}
      method={@method}
      data-part="rail-user-item"
      class={menu_item()}
    >
      <.icon :if={@icon} name={@icon} />{@label}
    </.link>
    """
  end

  defp menu_item, do: @menu_item
end
