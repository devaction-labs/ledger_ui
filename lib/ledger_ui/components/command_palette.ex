defmodule LedgerUI.Components.CommandPalette do
  @moduledoc """
  A dialog opened with Ctrl K (or `LedgerUI.open/1`) where the person types, narrows the results
  by scope and jumps to a page or runs an action from the keyboard (`<.command_palette>`).

      <.command_palette
        id="palette"
        scopes={[{"All", "all"}, {"Pages", "pages"}, {"Actions", "actions"}]}
        items={[
          %{group: "Go to", scope: "pages", label: "Orders", icon: "cart", navigate: "/orders", keys: ["G", "O"]},
          %{group: "Actions", scope: "actions", label: "New order", icon: "plus", value: "new-order"}
        ]}
        assistant={%{label: "Ask the assistant: “%{query}”", sub: "Answers with your data"}}
        on_select="palette-select"
      />

      <.button phx-click={LedgerUI.open("palette")}>Search</.button>

  The palette is a modal: `LedgerUI.open/close/toggle`, `open`, `on_open` and `on_close` work as for
  `LedgerUI.Components.Modal`, and `shortcut` toggles it from anywhere. The items are filtered in the
  browser by label, `sub` and `keywords` (ignoring case and accents) and by scope; with `on_search`
  the server filters instead. Arrows move the active row, Enter presses it, Ctrl Enter opens a link
  in a new tab and Esc closes. The behaviour comes from the `LedgerUI.Overlay` hook
  (`priv/static/ledger_ui/hooks/overlay.js`); the ARIA is rendered by the server: the card is a
  `role="dialog"` (`aria-modal`, `aria-label`), the input a `role="combobox"` with
  `aria-controls`/`aria-expanded`/`aria-autocomplete`, the list a `role="listbox"` and the rows
  `role="option"` with stable ids (`"\#{id}-opt-N"`); the hook only moves `aria-selected` and
  `aria-activedescendant`. The static previews (`inline`/`bare`) keep the design's `menuitem` rows.

  Each item is a map with `label` (required) and optionally `value` (what `on_select` receives),
  `sub`, `icon`, `avatar` (`%{initials: "CD", tint: "#d97a1e"}`), `keys` (key names on the right),
  `count` (a badge), `group`, `scope`, `keywords`, `style` and one of `navigate`, `patch` or `href`.

  Events (`on_select`: `%{"id", "value", "new_tab"}`, `on_assistant`: `%{"id", "query"}`,
  `on_search`: `%{"id", "query", "scope"}`, `on_open`/`on_close`: `%{"id"}`) take an event name or a
  `%JS{}` and go to `target` when given.

  ## `defer_items`: a lighter page

  The rows are the heaviest part of the palette (about 2.8 KB of HTML per item, sent in every mount
  even when the palette is closed; 40 items are ~116 KB). With `defer_items` the server sends only
  the shell, one compact JSON with the items (label, link, icon name, scope...) and one `<template>`
  per distinct icon (not per item); the hook builds the rows in the browser when the palette opens,
  so the filter, the keyboard and the highlight work as before. Use it when the palette sits in the
  layout and holds many items (a navigation index); a palette with a few items gains nothing.
  `item_icon` is not available in this mode (with the slot the rows are rendered by the server as
  usual). The default is `false` and renders exactly the same HTML as before.

      <.command_palette id="palette" items={@pages} defer_items />

  `inline` renders the dialog over its own in-page scrim (a static preview, always open, no hook);
  `bare` renders only the `lu-cmd` card.
  """
  use LedgerUI.Component

  @ledger_ui_event_guard true
  alias LedgerUI.Components.Modal.Support

  # the backdrop: closed = `hidden`; open (the `open` class LedgerUI.open sets, or data-state="open") and
  # closing (the hook plays the leave animation while it is `closing`) are `flex`
  @scrim_hooked "fixed inset-0 z-[var(--ledger-z-modal,60)] hidden items-start justify-center overflow-hidden rounded-none bg-overlay px-7 pt-[12vh] pb-7 " <>
                  "data-[state=open]:flex data-[state=closing]:pointer-events-none data-[state=closing]:flex [&.open]:flex midone:backdrop-blur-xs"
  @scrim_inline "relative flex items-center justify-center overflow-hidden rounded-lg bg-overlay p-7"
  @card "w-[560px] max-w-full overflow-hidden border border-line-strong bg-panel shadow-popover midone:bg-popover midone:w-2xl"
  @input_row "flex h-12 items-center gap-2.5 border-b border-line px-3.5 text-muted midone:h-14 midone:gap-3 midone:border-b-0 midone:px-5"
  @input "min-w-0 flex-1 border-0 bg-transparent px-0.5 py-px text-[14px] text-ink outline-0 placeholder:text-muted midone:h-full midone:text-sm"
  @kbd "inline-flex h-[22px] min-w-[22px] items-center justify-center rounded-xs bg-tray px-1.5 font-sans text-[11.5px] leading-none text-muted"
  # the key of a row (`↵`): plain text in `subtle`, as the menu shortcuts
  @row_kbd "font-sans text-[11.5px] leading-none text-subtle"
  @chip "inline-flex h-[30px] cursor-pointer items-center gap-1.5 rounded-md border border-line-strong bg-panel px-[11px] text-[13px] font-medium text-ink-2 " <>
          "aria-[pressed=false]:hover:bg-hover aria-pressed:border-inverse aria-pressed:bg-inverse aria-pressed:text-on-inverse " <>
          "midone:h-8 midone:gap-2 midone:rounded-full midone:border-line midone:px-3.5 midone:text-sm midone:font-normal midone:text-muted midone:shadow-sm midone:hover:text-ink " <>
          "midone:aria-pressed:border-accent/30 midone:aria-pressed:bg-accent/8 midone:aria-pressed:text-accent"
  @label "px-2.5 pt-2 pb-1 text-[11px] tracking-[.06em] text-muted uppercase " <>
           "midone:mt-2 midone:border-t midone:border-dashed midone:border-line midone:pt-3 midone:pb-2 midone:text-xs midone:font-normal midone:tracking-wider midone:first:mt-0 midone:first:border-t-0 midone:first:pt-2"
  @item "flex h-8 w-full cursor-pointer items-center gap-2 rounded-sm border-0 bg-transparent px-2.5 text-left text-[13.5px] text-ink [&_svg]:size-[15px] [&_svg]:text-muted " <>
          "hover:bg-hover data-[lu-hl]:bg-hover focus-visible:shadow-focus-control focus-visible:outline-none " <>
          "midone:h-auto midone:gap-3 midone:rounded-sm midone:py-2 midone:text-ink midone:[&_svg]:text-muted"
  @keys "ml-auto flex items-center gap-1 ps-4 text-[11.5px] text-subtle"
  @count "inline-grid h-4 min-w-[18px] place-items-center rounded-[5px] bg-neg-count px-[5px] text-[11px] font-semibold text-on-neg-count tabular-nums"
  @avatar "relative inline-grid size-6 flex-none place-items-center rounded-[30%] text-[calc(24px*.36)] font-semibold tracking-[-.01em] text-ink-2"
  @sub "ml-2 text-xs/4 text-muted"
  @footer "flex gap-3.5 border-t border-line bg-tray px-3.5 py-[9px] text-[12px] text-muted midone:border-dashed midone:bg-transparent midone:px-5"

  # the filter field (`variant="filter"`): 40px, AI icon
  @filter %{
    card:
      "w-[360px] max-w-full overflow-hidden rounded-[12px] border border-line-strong bg-panel shadow-popover",
    input_row:
      "flex h-10 items-center gap-2 border-b border-line px-3 text-[13.5px] text-muted [&_svg]:size-[15px]"
  }

  @spotlight %{
    scrim: String.replace(@scrim_hooked, "pt-[12vh]", "pt-[110px]"),
    card: String.replace(@card, "w-[560px]", "w-[640px]"),
    input_row: "flex items-center gap-2.5 border-b border-line px-4 py-3.5",
    input: String.replace(@input, "text-[14px]", "text-[17px]"),
    label:
      "px-2.5 pt-2 pb-1 font-mono text-[11px] font-medium tracking-[.06em] text-muted uppercase",
    item:
      "grid h-[60px] w-full cursor-pointer grid-cols-[30px_minmax(0,1fr)_auto] content-center items-center gap-x-3 rounded-[12px] border-0 bg-transparent px-2.5 text-left text-sm text-ink " <>
        "[&>svg]:row-span-2 [&>svg]:size-[30px] [&>svg]:rounded-md [&>svg]:bg-sunken [&>svg]:p-[7px] [&>svg]:text-ink " <>
        "[&>[data-part=palette-avatar]]:row-span-2 [&>[data-part=palette-keys]]:col-start-3 [&>[data-part=palette-keys]]:row-span-2 [&>[data-part=palette-keys]]:row-start-1 " <>
        "hover:bg-hover data-[lu-hl]:bg-hover focus-visible:shadow-focus-control focus-visible:outline-none",
    sub: "col-start-2 row-start-2 text-[12.5px] leading-4 text-muted",
    list: "p-2"
  }

  attr :id, :string, required: true
  attr :open, :boolean, default: false
  attr :label, :string, default: nil
  attr :placeholder, :string, default: nil
  attr :scopes, :list, default: []
  attr :scopes_label, :string, default: nil
  attr :items, :list, default: []
  attr :empty, :string, default: nil
  attr :assistant, :map, default: nil
  attr :assistant_mode, :string, default: "no_match", values: ~w(no_match always)
  attr :on_select, :any, default: nil
  attr :on_assistant, :any, default: nil
  attr :on_search, :string, default: nil
  attr :debounce, :integer, default: 200
  attr :query, :string, default: ""
  attr :on_open, :any, default: nil
  attr :on_close, :any, default: nil
  attr :target, :any, default: nil
  attr :shortcut, :any, default: "Mod+k"

  attr :variant, :string,
    default: "palette",
    values: ~w(palette filter field canvas classic spotlight trigger),
    doc:
      "`palette` (the default; `canvas` is its old name): the 560px card with 14px corners, a 48px search row with a divider, 11px uppercase group titles, 32px rows with the active one on `bg-hover` and the `↵`/`Esc` keys. `filter`: the 40px filter field with the AI icon (`sparkles`) that narrows a list (\"Search or filter contacts…\"), a 360px card with 12px corners. `field`: only the filter field, flat, 40px, 100% wide, 12px corners, `line-strong` border, `sparkles` icon and a real `<input name=\"query\">` (no card, list or keys): the same field as `.inp.lg` of the Panelo screens; it filters your list on the server with `on_search` (a `phx-keyup` event whose `\"value\"` is the text, `debounce` ms, plus `target`) and shows `query`; other attributes (`phx-change` inside your own form, `name`, `autocomplete`) go to the input. `trigger`: only the command button of the sidebar (32px, 9px corners, `ink` 3% fill, `line-strong` 70% ring, 13.5px `muted` 80% label, 12px `subtle` shortcut): a `<button>` with the `search` icon, `label` and `kbd`; open the palette with `phx-click={LedgerUI.open(\"palette\")}`. `spotlight`: the 640px card with 20px corners, the opening 110px from the top, a roomy search row (17px text, `esc` key), rows of 60px with the icon on a 30px tile and the `sub` under the label, mono group titles and no footer."

  attr :hints, :boolean, default: true
  attr :highlight, :string, default: "always", values: ~w(always typed)
  attr :hint_navigate, :string, default: nil
  attr :hint_open, :string, default: nil
  attr :hint_new_tab, :any, default: nil
  attr :hint_close, :string, default: nil

  attr :state, :string,
    default: nil,
    values: [nil, "no_match"],
    doc:
      "`\"no_match\"` draws only the empty-result card (the `empty` text and the assistant row, which the hook shows when nothing matches), a static preview."

  attr :class, :any, default: nil

  attr :list_style, :string,
    default: nil,
    doc: "Inline style of the list (replaces the variant padding)."

  attr :inline, :boolean,
    default: false,
    doc: "Static preview over an in-page scrim: always open, no hook."

  attr :bare, :boolean, default: false, doc: "Only the `lu-cmd` card, always open, no hook."

  attr :defer_items, :boolean,
    default: false,
    doc:
      "Opt-in: do not render the rows on the server (each one weighs ~2.8 KB of HTML in every mount, open or not); " <>
        "the hook builds them in the browser, the first time the palette opens, from a compact JSON and one `<template>` per distinct icon. " <>
        "Opening stays instant, the local filter, the keyboard and the highlight work as before. " <>
        "The `item_icon` slot is not available then (with the slot the rows are rendered by the server as usual); `inline` and `bare` ignore it. Default `false`: the HTML is unchanged."

  attr :portal, :any,
    default: false,
    doc:
      "Opt-in: `true` teleports the palette to `body` (`<.portal>`), a string is the CSS selector of the target. " <>
        "Use it when the palette sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it). " <>
        "Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline` and `bare`. Default `false`: the HTML is unchanged."

  attr :rest, :global

  attr :kbd, :any,
    default: "/",
    doc:
      "`variant=\"trigger\"`: the shortcut drawn at the end of the button (12px, `subtle`); `false` hides it."

  attr :icon, :string,
    default: "search",
    doc:
      "`variant=\"trigger\"`: the icon at the start of the button (`search`; the `command` icon for a \"⌘\" shortcut, as in the Panelo sidebar)."

  slot :footer
  slot :item_icon

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  @trigger "flex h-8 w-full cursor-pointer items-center gap-2 rounded-[9px] border border-line-strong/70 bg-ink/3 px-2.5 text-left text-[13.5px] text-muted/80 " <>
             "outline-none transition-colors duration-150 hover:bg-ink/5 focus-visible:shadow-focus-control [&_svg]:size-3.5"

  @field "flex h-10 w-full items-center gap-2 rounded-[12px] border border-line-strong bg-panel px-3 text-[13.5px] text-muted " <>
           "focus-within:border-focus-ring focus-within:shadow-focus-control [&_svg]:size-3.5 [&_svg]:flex-none"

  def command_palette(%{variant: "field"} = assigns) do
    assigns =
      assigns
      |> I18n.texts(label: "cmd.label", placeholder: "cmd.placeholder")
      |> assign(:field_class, @field)

    ~H"""
    <div id={@id} data-part="palette-field" class={[@field_class, @class]}>
      <.icon name="sparkles" />
      <input
        type="search"
        name="query"
        data-part="palette-input"
        aria-label={@label}
        placeholder={@placeholder}
        value={@query}
        autocomplete="off"
        phx-keyup={@on_search}
        phx-debounce={@on_search && @debounce}
        phx-target={@target}
        class="min-w-0 flex-1 border-0 bg-transparent p-0 text-[13.5px] text-ink outline-0 placeholder:text-muted [&::-webkit-search-cancel-button]:hidden"
        {@rest}
      />
    </div>
    """
  end

  def command_palette(%{variant: "trigger"} = assigns) do
    assigns = assigns |> I18n.texts(label: "cmd.trigger") |> assign(:trigger_class, @trigger)

    ~H"""
    <button
      id={@id}
      type="button"
      data-part="command-trigger"
      aria-haspopup="dialog"
      aria-keyshortcuts={is_binary(@kbd) && @kbd}
      class={[@trigger_class, @class]}
      {@rest}
    ><.icon name={@icon} size="sm" /><span class="min-w-0 flex-1 truncate">{@label}</span><span
      :if={@kbd}
      data-part="command-trigger-kbd"
      class="text-[12px] text-subtle"
    >{@kbd}</span></button>
    """
  end

  def command_palette(%{state: "no_match"} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns,
        label: "cmd.label",
        placeholder: "cmd.placeholder",
        scopes_label: "cmd.scopes",
        empty: "cmd.empty",
        hint_navigate: "cmd.navigate",
        hint_open: "cmd.open",
        hint_new_tab: "cmd.new_tab",
        hint_close: "common.close"
      )

    assistant = assigns.assistant
    label = assistant && String.replace(assistant[:label] || "", "%{query}", assigns.query)

    assigns =
      assigns
      |> assign(:item_class, style(assigns.variant, :item))
      |> assign(:sub_class, style(assigns.variant, :sub))
      |> assign(:assistant_label, label)

    assigns =
      settle(assigns, changed0,
        item_class: [:variant],
        sub_class: [:variant],
        assistant_label: [:assistant, :query]
      )

    ~H"""
    <div
      id={@id}
      data-part="palette"
      data-state="no_match"
      role="group"
      aria-label={@label}
      class={[
        "min-w-[220px] w-[280px] max-w-full rounded-lg border border-line bg-panel p-3.5 shadow-popover",
        @class
      ]}
      {@rest}
    >
      <span data-part="palette-empty" class="block pt-0.5 text-[13px]/[18px] text-muted">{@empty}</span>
      <div :if={@assistant} class="mt-2">
        <button type="button" data-part="palette-item" class={@item_class} role="menuitem">
          <.icon name={assistant_icon(@assistant)} />{@assistant_label}<span
            :if={@assistant[:sub]}
            data-part="palette-sub"
            class={@sub_class}
          >{@assistant[:sub]}</span>
        </button>
      </div>
    </div>
    """
  end

  def command_palette(assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns,
        label: "cmd.label",
        placeholder: "cmd.placeholder",
        scopes_label: "cmd.scopes",
        empty: "cmd.empty",
        hint_navigate: "cmd.navigate",
        hint_open: "cmd.open",
        hint_new_tab: "cmd.new_tab",
        hint_close: "common.close"
      )

    static? = assigns.inline or assigns.bare

    cfg =
      if static?,
        do: %{},
        else:
          Support.cfg("palette",
            open: Support.flag(assigns.open),
            "lock-scroll": "true",
            "on-open": Support.handler(assigns.on_open),
            "on-close": Support.handler(assigns.on_close),
            "on-select": Support.handler(assigns.on_select),
            "on-assistant": Support.handler(assigns.on_assistant),
            "on-search": assigns.on_search,
            debounce: assigns.debounce,
            shortcut: assigns.shortcut,
            highlight: assigns.highlight,
            "assistant-mode": assigns.assistant_mode,
            empty: assigns.empty,
            query: assigns.query,
            target: assigns.target
          )

    assigns =
      assigns
      |> assign(:cfg, cfg)
      |> assign(:root_class, root_class(assigns.inline, assigns.variant))
      |> assign(:hook, if(static?, do: nil, else: "LedgerUI.Overlay"))
      |> assign(:overlay_attr, if(static?, do: nil, else: ""))
      |> assign(:defer, !static? and assigns.defer_items and assigns.item_icon == [])
      |> assign(:state, if(!static?, do: if(assigns.open, do: "open", else: "closed")))

    assigns = assign(assigns, :defer_data, if(assigns.defer, do: defer_payload(assigns)))

    # A new `placeholder` or `query` must not send the classes, the config or the data again.
    assigns =
      settle(assigns, changed0,
        cfg: [
          :inline,
          :bare,
          :open,
          :on_open,
          :on_close,
          :on_select,
          :on_assistant,
          :on_search,
          :debounce,
          :shortcut,
          :highlight,
          :assistant_mode,
          :empty,
          :query,
          :target
        ],
        root_class: [:inline, :variant],
        hook: [:inline, :bare],
        overlay_attr: [:inline, :bare],
        defer: [:inline, :bare, :defer_items, :item_icon],
        state: [:inline, :bare, :open],
        defer_data: [:inline, :bare, :defer_items, :item_icon, :items, :assistant]
      )

    # The card (the rows) takes the attributes one by one, raw, and derives its own values: a render
    # that only changes the state of the root (`open`) does not send the rows again.
    render = if assigns.defer, do: &palette_deferred/1, else: &palette_markup/1
    Support.with_portal(assigns, render, !static?)
  end

  defp root_class(true, _variant), do: @scrim_inline
  defp root_class(false, "spotlight"), do: @spotlight.scrim
  defp root_class(false, _variant), do: @scrim_hooked

  # `defer_items`: the same root, without the rows, plus the data the hook builds them from.
  defp palette_deferred(assigns) do
    ~H"""
    <div
      id={@id}
      data-part="palette-overlay"
      class={@root_class}
      phx-hook={@hook}
      data-lu-overlay={@overlay_attr}
      data-state={@state}
      {@cfg}
      {@rest}
    >
      <.card_body
        id={@id}
        label={@label}
        placeholder={@placeholder}
        query={@query}
        scopes={@scopes}
        scopes_label={@scopes_label}
        items={@items}
        assistant={@assistant}
        variant={@variant}
        class={@class}
        list_style={@list_style}
        inline={@inline}
        bare={@bare}
        highlight={@highlight}
        hints={@hints}
        hint_navigate={@hint_navigate}
        hint_open={@hint_open}
        hint_new_tab={@hint_new_tab}
        hint_close={@hint_close}
        footer={@footer}
        item_icon={@item_icon}
        defer={true}
        rest={@rest}
      />
      <.defer_box id={@id} data={@defer_data} />
    </div>
    """
  end

  defp palette_markup(assigns) do
    ~H"""
    <%= if @bare do %>
      <.card_body
        id={@id}
        label={@label}
        placeholder={@placeholder}
        query={@query}
        scopes={@scopes}
        scopes_label={@scopes_label}
        items={@items}
        assistant={@assistant}
        variant={@variant}
        class={@class}
        list_style={@list_style}
        inline={@inline}
        bare={@bare}
        highlight={@highlight}
        hints={@hints}
        hint_navigate={@hint_navigate}
        hint_open={@hint_open}
        hint_new_tab={@hint_new_tab}
        hint_close={@hint_close}
        footer={@footer}
        item_icon={@item_icon}
        defer={false}
        rest={@rest}
      />
    <% else %>
      <div
        id={@id}
        data-part="palette-overlay"
        class={@root_class}
        phx-hook={@hook}
        data-lu-overlay={@overlay_attr}
        data-state={@state}
        {@cfg}
        {@rest}
      >
        <.card_body
          id={@id}
          label={@label}
          placeholder={@placeholder}
          query={@query}
          scopes={@scopes}
          scopes_label={@scopes_label}
          items={@items}
          assistant={@assistant}
          variant={@variant}
          class={@class}
          list_style={@list_style}
          inline={@inline}
          bare={@bare}
          highlight={@highlight}
          hints={@hints}
          hint_navigate={@hint_navigate}
          hint_open={@hint_open}
          hint_new_tab={@hint_new_tab}
          hint_close={@hint_close}
          footer={@footer}
          item_icon={@item_icon}
          defer={false}
          rest={@rest}
        />
      </div>
    <% end %>
    """
  end

  # The card: all the attributes it uses, raw (`rest` only matters when `bare`).
  defp card_body(assigns) do
    changed0 = assigns.__changed__
    static? = assigns.inline or assigns.bare
    root_attrs = if assigns.bare, do: %{"id" => assigns.id}, else: %{}

    card_attrs = %{
      "role" => "dialog",
      "aria-modal" => if(!static?, do: "true"),
      "aria-label" => assigns.label
    }

    assigns =
      assigns
      |> assign(:root_attrs, root_attrs)
      |> assign(:card_attrs, card_attrs)
      |> assign(
        :card_class,
        cx([card_base(assigns.variant), card_radius(assigns.variant), assigns.class])
      )
      |> assign(
        :list_class,
        cx([
          "max-h-[300px] overflow-auto",
          list_padding(assigns.variant),
          "midone:max-h-[min(60vh,34rem)] midone:border-t midone:border-dashed midone:border-line"
        ])
      )
      |> assign(
        :list_attrs,
        if(assigns.list_style, do: %{"style" => assigns.list_style}, else: %{})
      )
      |> assign(:groups, groups(assigns.items, assigns.highlight))
      |> assign(:row_role, if(static?, do: "menuitem", else: "option"))
      |> assign(
        :list_aria,
        if(static?,
          do: %{},
          else: %{
            "id" => assigns.id <> "-list",
            "role" => "listbox",
            "aria-label" => assigns.label
          }
        )
      )
      |> assign(
        :combo,
        if(static?,
          do: %{},
          else: %{
            "role" => "combobox",
            "aria-controls" => assigns.id <> "-list",
            "aria-autocomplete" => "list",
            "aria-expanded" => "true"
          }
        )
      )
      |> assign(:scope_list, Enum.map(assigns.scopes, &scope/1))
      |> assign(:ft?, footer?(assigns.variant, assigns.hints, assigns.footer))
      |> assign(:both?, assigns.hints and assigns.footer != [])
      |> assign(:esc, esc_text(assigns.variant))
      |> assign(:search_icon, if(assigns.variant == "filter", do: "sparkles", else: "search"))
      |> assign(:item_class, style(assigns.variant, :item))
      |> assign(:sub_class, style(assigns.variant, :sub))
      |> assign(:static?, static?)
      |> assign(:input_row, style(assigns.variant, :input_row))
      |> assign(:input_class, style(assigns.variant, :input))
      |> assign(:kbd_class, @kbd)
      |> assign(:chip_class, @chip)
      |> assign(:label_class, style(assigns.variant, :label))
      |> assign(:footer_class, @footer)

    # deferred: no rows (and no assistant row) from the server; the hook builds them from the data
    assigns =
      if assigns.defer,
        do: assigns |> assign(:groups, []) |> assign(:assistant_row, nil),
        else: assign(assigns, :assistant_row, assigns.assistant)

    # The rows and the classes do not come again when only the text of the field changes.
    assigns =
      settle(assigns, changed0,
        root_attrs: [:bare, :id],
        card_attrs: [:inline, :bare, :label],
        card_class: [:variant, :class],
        list_class: [:variant],
        esc: [:variant],
        search_icon: [:variant],
        item_class: [:variant],
        sub_class: [:variant],
        list_attrs: [:list_style],
        groups: [:items, :highlight, :defer],
        assistant_row: [:assistant, :defer],
        row_role: [:inline, :bare],
        list_aria: [:inline, :bare, :id, :label],
        combo: [:inline, :bare, :id],
        scope_list: [:scopes],
        ft?: [:variant, :hints, :footer],
        both?: [:hints, :footer],
        static?: [:inline, :bare],
        input_row: [:variant],
        input_class: [:variant],
        kbd_class: [],
        chip_class: [],
        label_class: [:variant],
        footer_class: []
      )

    card(assigns)
  end

  defp card(assigns) do
    ~H"""
    <div
      data-part="palette"
      class={@card_class}
      {@root_attrs}
      {@card_attrs}
      {if @bare, do: @rest, else: %{}}
    >
      <div data-part="palette-search" class={@input_row}>
        <.icon name={@search_icon} />
        <input
          data-part="palette-input"
          class={@input_class}
          placeholder={@placeholder}
          value={@query}
          {@combo}
        />
        <kbd data-part="palette-kbd" class={@kbd_class}>{@esc}</kbd>
      </div>
      <div
        :if={@scope_list != []}
        data-part="palette-scopes"
        class="flex flex-wrap items-center gap-1.5 px-3 pt-2 midone:gap-2 midone:border-t midone:border-dashed midone:border-line midone:px-5 midone:py-3.5"
        role="group"
        aria-label={@scopes_label}
      >
        <button
          :for={{{label, value}, i} <- Enum.with_index(@scope_list)}
          type="button"
          data-part="palette-scope"
          class={@chip_class}
          aria-pressed={Support.flag(i == 0)}
          data-lu-scope={value}
        >
          {label}
        </button>
      </div>
      <div
        data-part="palette-list"
        class={@list_class}
        phx-update={@defer && "ignore"}
        {@list_attrs}
        {@list_aria}
      >
        <%= for {group, rows} <- @groups do %>
          <div :if={group} data-part="palette-label" class={@label_class} role="presentation">
            {group}
          </div>
          <%= for {item, hl, i} <- rows do %>
            <.row
              item={item}
              hl={hl}
              item_icon={@item_icon}
              item_class={@item_class}
              sub_class={@sub_class}
              role={@row_role}
              opt_id={!@static? && @id <> "-opt-" <> Integer.to_string(i)}
            />
          <% end %>
        <% end %>
        <button
          :if={@assistant_row}
          type="button"
          data-part="palette-item"
          class={@item_class}
          role={@row_role}
          hidden
          data-lu-assistant=""
          data-lu-label={@assistant_row[:label]}
        >
          <.icon name={assistant_icon(@assistant_row)} />{@assistant_row[:label]}<span
            :if={@assistant_row[:sub]}
            data-part="palette-sub"
            class={@sub_class}
          >{@assistant_row[:sub]}</span>
        </button>
      </div>
      <div :if={@ft?} data-part="palette-footer" class={@footer_class}>
        <%= if @hints do %>
          <span data-part="palette-hint">↑↓ {@hint_navigate}</span>
          <span data-part="palette-hint">↵ {@hint_open}</span>
          <span :if={@hint_new_tab} data-part="palette-hint">⌃↵ {@hint_new_tab}</span>
          <span data-part="palette-hint">esc {@hint_close}</span>
        <% end %>
        <span :if={@both?} data-part="palette-spacer" class="min-w-0 flex-1"></span>
        {render_slot(@footer)}
      </div>
    </div>
    """
  end

  defp row(%{item: %{navigate: to}} = assigns) do
    assigns = assign(assigns, :link_attrs, LedgerUI.LinkAttrs.resolve(navigate: to))

    ~H"""
    <a
      data-part="palette-item"
      data-lu-hl={@hl && ""}
      class={@item_class}
      role={@role}
      id={@opt_id}
      {Support.st(@item[:style])}
      {@link_attrs}
      {row_attrs(@item)}
    >
      <.row_body item={@item} item_icon={@item_icon} sub_class={@sub_class} />
    </a>
    """
  end

  defp row(%{item: %{patch: to}} = assigns) do
    assigns = assign(assigns, :link_attrs, LedgerUI.LinkAttrs.resolve(patch: to))

    ~H"""
    <a
      data-part="palette-item"
      data-lu-hl={@hl && ""}
      class={@item_class}
      role={@role}
      id={@opt_id}
      {Support.st(@item[:style])}
      {@link_attrs}
      {row_attrs(@item)}
    >
      <.row_body item={@item} item_icon={@item_icon} sub_class={@sub_class} />
    </a>
    """
  end

  defp row(%{item: %{href: to}} = assigns) do
    assigns = assign(assigns, :link_attrs, LedgerUI.LinkAttrs.resolve(href: to))

    ~H"""
    <a
      data-part="palette-item"
      data-lu-hl={@hl && ""}
      class={@item_class}
      role={@role}
      id={@opt_id}
      {Support.st(@item[:style])}
      {@link_attrs}
      {row_attrs(@item)}
    >
      <.row_body item={@item} item_icon={@item_icon} sub_class={@sub_class} />
    </a>
    """
  end

  defp row(assigns) do
    ~H"""
    <button
      data-part="palette-item"
      data-lu-hl={@hl && ""}
      class={@item_class}
      role={@role}
      id={@opt_id}
      {Support.st(@item[:style])}
      type="button"
      {row_attrs(@item)}
    >
      <.row_body item={@item} item_icon={@item_icon} sub_class={@sub_class} />
    </button>
    """
  end

  defp row_body(assigns) do
    assigns =
      assign(assigns,
        avatar_class: @avatar,
        kbd_class: @row_kbd,
        count_class: @count,
        keys_class: @keys
      )

    ~H"""
    <%= cond do %>
      <% @item[:icon] -> %>
        <.icon name={@item[:icon]} />
      <% @item[:avatar] -> %>
        <span
          data-part="palette-avatar"
          class={[@avatar_class, !@item.avatar[:tint] && "bg-sunken"]}
          {Support.st(@item.avatar[:tint] && "background:" <> to_string(@item.avatar[:tint]))}
        >{@item.avatar[:initials]}</span>
      <% @item_icon != [] -> %>
        {render_slot(@item_icon, @item)}
      <% true -> %>
    <% end %>
    {@item.label}<span :if={@item[:sub]} data-part="palette-sub" class={@sub_class}>{@item[:sub]}</span><span
      :if={@item[:keys] || @item[:count]}
      data-part="palette-keys"
      class={@keys_class}
    ><kbd :for={k <- List.wrap(@item[:keys])} data-part="palette-kbd" class={@kbd_class}>{k}</kbd><span
      :if={@item[:count]}
      data-part="palette-count"
      class={@count_class}
    >{@item[:count]}</span></span>
    """
  end

  defp defer_box(%{data: data} = assigns) do
    assigns =
      assign(assigns,
        icons: Enum.map(data.icons, &{&1, icon_inner(&1)}),
        json: data.json,
        attrs: data.attrs
      )

    # The JSON is a script (type application/json, never run): its text needs no attribute escaping
    # (the quotes would cost 6 bytes each). The icon templates have an id, so a patch replaces them
    # instead of diffing the content of a <template>.
    ~H"""
    <div hidden data-part="palette-data" {@attrs}>
      <script type="application/json" data-part="palette-items">
        <%= @json %>
      </script>
      <template :for={{name, inner} <- @icons} id={@id <> "-ic-" <> name} data-lu-icon={name}>{inner}</template>
    </div>
    """
  end

  # The shapes of an icon, without the `<svg>` (its class and viewBox are the same for every icon: the
  # hook clones the `<svg>` of the search field); one distinct icon costs only its paths.
  defp icon_inner(name) do
    assigns = %{name: name}

    html =
      ~H"<.icon name={@name} />" |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()

    case svg_inner(html) do
      # a <template> is parsed as HTML, where `<path/>` does not close: the shapes would nest
      # (and only the outer one would be drawn); close them explicitly
      nil -> ""
      inner -> {:safe, close_tags(inner)}
    end
  end

  # What `<svg[^>]*>(.*)</svg>` captured: from the `>` that closes the first `<svg` to the last `</svg>`.
  defp svg_inner(html) do
    with {start, _} <- :binary.match(html, "<svg"),
         rest = binary_part(html, start, byte_size(html) - start),
         {gt, 1} <- :binary.match(rest, ">"),
         [_ | _] = closes <- :binary.matches(rest, "</svg>"),
         {last, _} = List.last(closes),
         true <- last > gt do
      binary_part(rest, gt + 1, last - gt - 1)
    else
      _ -> nil
    end
  end

  # `<name attrs/>` -> `<name attrs></name>` (what `<(\w+)([^>]*?)\s*\/>` did)
  defp close_tags(inner) do
    [last | rest] = inner |> String.split("/>") |> Enum.reverse()

    rest
    |> Enum.reverse()
    |> Enum.map(&close_tag/1)
    |> Enum.join()
    |> Kernel.<>(last)
  end

  defp close_tag(piece) do
    case :binary.matches(piece, "<") do
      [] ->
        piece <> "/>"

      matches ->
        {pos, 1} = List.last(matches)
        head = binary_part(piece, 0, pos)
        tag = binary_part(piece, pos + 1, byte_size(piece) - pos - 1)
        name = tag |> String.split([" ", "\t", "\n", ">"], parts: 2) |> hd()
        head <> "<" <> String.trim_trailing(tag) <> "></" <> name <> ">"
    end
  end

  # `defer_items`: what the hook needs to build the rows in the browser. The JSON uses short keys
  # (l label, v value, s sub, i icon, a avatar [initials, tint], k keys, c count, sc scope,
  # kw keywords, st style, n/p/h navigate/patch/href, g group heading before the row) and omits
  # what is empty; the row classes go once in `data-lu-c-*`, the icons in one `<template>` each.
  defp defer_payload(assigns) do
    {rows, static_icons} =
      assigns.items
      |> groups("typed")
      |> Enum.flat_map(fn {group, list} ->
        list
        |> Enum.with_index()
        |> Enum.map(fn {{item, _hl, _i}, n} -> {item, n == 0 && group} end)
      end)
      |> Enum.map_reduce([], fn {item, group}, icons ->
        icon = item[:icon]
        {defer_row(item, group), if(icon, do: [icon | icons], else: icons)}
      end)

    assistant = assigns.assistant
    a_icon = assistant && assistant_icon(assistant)

    payload =
      if assistant,
        do: %{r: rows, a: compact(%{l: assistant[:label], s: assistant[:sub], i: a_icon})},
        else: %{r: rows}

    used = fn key -> Enum.any?(rows, &Map.has_key?(&1, key)) end

    # only the classes of the parts the items use
    attrs =
      [
        {"data-lu-c-item", style(assigns.variant, :item)},
        {"data-lu-c-label", used.(:g) && style(assigns.variant, :label)},
        {"data-lu-c-avatar", used.(:a) && @avatar},
        {"data-lu-c-kbd", used.(:k) && @row_kbd},
        {"data-lu-c-keys", (used.(:k) or used.(:c)) && @keys},
        {"data-lu-c-count", used.(:c) && @count},
        {"data-lu-c-sub",
         (used.(:s) or (assistant != nil and assistant[:sub] != nil)) &&
           style(assigns.variant, :sub)}
      ]
      |> Enum.filter(&elem(&1, 1))
      |> Map.new()

    %{
      icons: Enum.uniq(if(a_icon, do: [a_icon | static_icons], else: static_icons)),
      # `</`, `<!--` and `&` as \u00XX: safe inside a <script>
      json: {:safe, Jason.encode_to_iodata!(payload, escape: :html_safe)},
      attrs: attrs
    }
  end

  defp defer_row(item, group) do
    {kind, to} =
      cond do
        Map.has_key?(item, :navigate) -> {:n, item.navigate}
        Map.has_key?(item, :patch) -> {:p, item.patch}
        Map.has_key?(item, :href) -> {:h, item.href}
        true -> {:n, nil}
      end

    %{
      g: group,
      l: to_string(item.label),
      v: if(item[:value], do: to_string(item[:value])),
      s: item[:sub],
      i: item[:icon],
      a: if(!item[:icon] && item[:avatar], do: [item.avatar[:initials], item.avatar[:tint]]),
      k: if(item[:keys], do: item[:keys] |> List.wrap() |> Enum.map(&to_string/1)),
      c: item[:count],
      sc: item[:scope],
      kw: item[:keywords],
      st: item[:style]
    }
    |> compact()
    |> then(&if(to, do: Map.put(&1, kind, to), else: &1))
  end

  defp compact(map), do: map |> Enum.reject(fn {_, v} -> v in [nil, false] end) |> Map.new()

  defp style("spotlight", key), do: Map.fetch!(@spotlight, key)
  defp style("filter", :input_row), do: @filter.input_row
  defp style(_variant, :item), do: @item
  defp style(_variant, :sub), do: @sub
  defp style(_variant, :label), do: @label
  defp style(_variant, :input_row), do: @input_row
  defp style(_variant, :input), do: @input

  defp card_base("spotlight"), do: @spotlight.card
  defp card_base("filter"), do: @filter.card
  defp card_base(_variant), do: @card

  defp card_radius("palette"), do: "rounded-lg"
  defp card_radius("canvas"), do: "rounded-lg"
  defp card_radius("filter"), do: "rounded-[12px]"
  defp card_radius("spotlight"), do: "rounded-[20px]"
  defp card_radius(_variant), do: "rounded-2xl"

  defp list_padding("palette"), do: "p-1.5 midone:px-3 midone:py-3"
  defp list_padding("canvas"), do: "p-1.5 midone:px-3 midone:py-3"
  defp list_padding("spotlight"), do: @spotlight.list
  defp list_padding(_variant), do: "p-1.5"

  defp footer?("spotlight", _hints, footer), do: footer != []
  defp footer?(_variant, hints, footer), do: hints or footer != []

  defp esc_text("spotlight"), do: "esc"
  defp esc_text(_variant), do: "Esc"

  defp row_attrs(item) do
    %{
      "data-lu-value" => to_string(item[:value] || item.label),
      "data-lu-scope" => item[:scope],
      "data-lu-keywords" => item[:keywords]
    }
  end

  defp assistant_icon(a), do: a[:icon] || "sparkles"

  defp scope({label, value}), do: {label, value}
  defp scope(%{label: label, value: value}), do: {label, value}
  defp scope(label) when is_binary(label), do: {label, label}

  # Items without a group come first (no heading); the groups keep their first-seen order.
  # The first row is marked active unless `highlight="typed"`.
  defp groups(items, highlight) do
    {ungrouped, grouped} = Enum.split_with(items, &(!&1[:group]))

    named =
      grouped
      |> Enum.chunk_by(& &1.group)
      |> Enum.map(&{hd(&1).group, &1})

    all = if ungrouped == [], do: named, else: [{nil, ungrouped} | named]

    {rows, _} =
      Enum.map_reduce(all, {highlight == "always", 0}, fn {group, list}, acc ->
        {list, acc} =
          Enum.map_reduce(list, acc, fn item, {first?, i} ->
            {{item, first?, i}, {false, i + 1}}
          end)

        {{group, list}, acc}
      end)

    rows
  end

  attr :id, :string, required: true
  attr :open, :boolean, default: false
  attr :label, :string, default: nil
  attr :placeholder, :string, default: nil
  attr :scopes, :list, default: []
  attr :scopes_label, :string, default: nil
  attr :items, :list, default: []
  attr :empty, :string, default: nil
  attr :assistant, :map, default: nil
  attr :assistant_mode, :string, default: "no_match", values: ["no_match", "always"]
  attr :on_select, :any, default: nil
  attr :on_assistant, :any, default: nil
  attr :on_search, :string, default: nil
  attr :debounce, :integer, default: 200
  attr :query, :string, default: ""
  attr :on_open, :any, default: nil
  attr :on_close, :any, default: nil
  attr :target, :any, default: nil
  attr :shortcut, :any, default: "Mod+k"

  attr :variant, :string,
    default: "palette",
    values: ["palette", "filter", "field", "canvas", "classic", "spotlight"]

  attr :hints, :boolean, default: true
  attr :highlight, :string, default: "always", values: ["always", "typed"]
  attr :hint_navigate, :string, default: nil
  attr :hint_open, :string, default: nil
  attr :hint_new_tab, :any, default: nil
  attr :hint_close, :string, default: nil

  attr :state, :string,
    default: nil,
    values: [nil, "no_match"],
    doc:
      "`\"no_match\"` draws only the empty-result card (the `empty` text and the assistant row, which the hook shows when nothing matches), a static preview."

  attr :class, :any, default: nil

  attr :list_style, :string,
    default: nil,
    doc: "Inline style of the list (replaces the variant padding)."

  attr :inline, :boolean,
    default: false,
    doc: "Static preview over an in-page scrim: always open, no hook."

  attr :bare, :boolean, default: false, doc: "Only the `lu-cmd` card, always open, no hook."

  attr :defer_items, :boolean,
    default: false,
    doc: "See `command_palette/1`: the rows are built by the hook, not rendered by the server."

  attr :portal, :any,
    default: false,
    doc:
      "Opt-in: `true` teleports the palette to `body` (`<.portal>`), a string is the CSS selector of the target. " <>
        "Use it when the palette sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it). " <>
        "Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline` and `bare`. Default `false`: the HTML is unchanged."

  attr :rest, :global

  attr :kbd, :any,
    default: "/",
    doc: "See `command_palette/1`: the shortcut of `variant=\"trigger\"`."

  attr :icon, :string,
    default: "search",
    doc: "See `command_palette/1`: the icon of `variant=\"trigger\"`."

  slot :footer
  slot :item_icon

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  @doc "Same as `command_palette/1` (same attributes and slots), under the name the design vitrine uses."
  def command_palette_dialog(assigns), do: command_palette(assigns)

  attr :for, :string, required: true, doc: "The `id` of the `command_palette/1` it opens."
  attr :hint, :string, default: "⌘K", doc: "The keys shown next to the icon; `nil` hides them."

  attr :label, :string,
    default: nil,
    doc: "The accessible name (default: \"Search\", from `LedgerUI.I18n`)."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :class, :any, default: nil
  attr :rest, :global

  @doc """
  The search pill that opens a `command_palette/1` (the trigger of the Midone template): a round
  button with the search icon and the shortcut. It works under any palette.

      <.command_pill for="palette" />
      <.command_palette id="palette" items={@pages} />
  """
  def command_pill(assigns) do
    assigns = I18n.texts(assigns, label: "cmd.search")

    ~H"""
    <button
      type="button"
      data-part="palette-pill"
      aria-label={@label}
      aria-haspopup="dialog"
      phx-click={LedgerUI.open(@for)}
      class={[
        "inline-flex h-9 cursor-pointer items-center gap-2.5 rounded-full border border-line bg-panel px-3.5 text-sm text-muted shadow-sm transition-colors outline-none [&_svg]:size-4",
        "hover:text-ink focus-visible:shadow-focus-control",
        @class
      ]}
      {@rest}
    >
      <.icon name="search" /><span :if={@hint}>{@hint}</span>
    </button>
    """
  end
end
