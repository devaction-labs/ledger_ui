defmodule LedgerUI.Components.Modal.Support do
  @moduledoc false
  # Small helpers shared by the overlay components of group 12 (modal, drawer, popover,
  # tooltip, command palette, notification center, collapse). Not public API.
  import Phoenix.Component, only: [sigil_H: 2, portal: 1, assign: 2]

  # The floating box of a tooltip / popover / notification panel: placed next to its anchor by the
  # `data-lu-placement` the `LedgerUI.Float` hook keeps (it flips it when there is no room). The centring
  # uses `transform`, since the hook animates the separate `translate` property.
  # With the Popover API (`popover="manual"` on the box) the hook puts it in the top layer and places it
  # with inline viewport coordinates (#192); the first line of utilities cancels the UA style of
  # `[popover]` (inset, margin, padding, border, overflow, background, colour) and the rest is the
  # fallback placement for browsers without it.
  @float "absolute z-[4] whitespace-nowrap inset-auto m-0 p-0 border-0 overflow-visible bg-transparent text-inherit " <>
           "data-[lu-placement^=top]:bottom-[calc(100%+8px)] data-[lu-placement^=bottom]:top-[calc(100%+8px)] " <>
           "data-[lu-placement=top]:left-1/2 data-[lu-placement=top]:[transform:translateX(-50%)] " <>
           "data-[lu-placement=bottom]:left-1/2 data-[lu-placement=bottom]:[transform:translateX(-50%)] " <>
           "data-[lu-placement=top-start]:left-0 data-[lu-placement=bottom-start]:left-0 " <>
           "data-[lu-placement=top-end]:right-0 data-[lu-placement=bottom-end]:right-0 " <>
           "data-[lu-placement^=left]:right-[calc(100%+8px)] data-[lu-placement^=right]:left-[calc(100%+8px)] " <>
           "data-[lu-placement=left]:top-1/2 data-[lu-placement=left]:[transform:translateY(-50%)] " <>
           "data-[lu-placement=right]:top-1/2 data-[lu-placement=right]:[transform:translateY(-50%)] " <>
           "data-[lu-placement=left-start]:top-0 data-[lu-placement=right-start]:top-0 " <>
           "data-[lu-placement=left-end]:bottom-0 data-[lu-placement=right-end]:bottom-0"
  @doc "Utilities of the floating box (see `data-lu-placement`)."
  def float_class, do: @float

  # How a panel appears (select, pickers, menus): 120ms of fade and a 2% scale from the side of its
  # control. `starting:` runs on each opening and never on a patch. It closes at once. The `scale`
  # property leaves `offsetWidth` alone, so the hooks that place a panel by it are not affected.
  # Reduced motion: the global rule of the theme covers it.
  @open_fade "transition-[opacity] duration-120 starting:opacity-0"
  @open "origin-top transition-[opacity,scale] duration-120 starting:scale-98 starting:opacity-0 data-[side=top]:origin-bottom"
  @doc "Utilities of the opening of a panel placed under (or over) its control."
  def open_class, do: @open
  @doc "The same, only the fade: for a side panel whose hook reads its rectangle to flip it."
  def open_fade_class, do: @open_fade

  @width_re ~r/\A[A-Za-z0-9\s.,%()+*\/-]+\z/

  @doc """
  The CSS width of a `width` attribute: an integer is px, a string is a CSS value
  (`"56rem"`, `"min(90vw, 900px)"`). Returns `nil` (the width is ignored) for anything else, so
  nothing but a value reaches the `style` attribute: only letters, digits, spaces and
  `. , % ( ) + - * /` are accepted, with balanced parentheses (no `;`, `{`, `}`, quotes or `:`).
  """
  def panel_width(n) when is_integer(n) and n > 0, do: "#{n}px"

  def panel_width(s) when is_binary(s) do
    s = String.trim(s)
    if s != "" and Regex.match?(@width_re, s) and balanced?(s), do: s
  end

  def panel_width(_), do: nil

  defp balanced?(s) do
    s
    |> String.graphemes()
    |> Enum.reduce_while(0, fn
      "(", d -> {:cont, d + 1}
      ")", 0 -> {:halt, -1}
      ")", d -> {:cont, d - 1}
      _, d -> {:cont, d}
    end)
    |> Kernel.==(0)
  end

  @doc "`rest` with the `--lu-panel-w` variable of a valid `width` put in front of its `style`."
  def merge_width(rest, width) do
    case panel_width(width) do
      nil ->
        rest

      _ ->
        Map.merge(rest, Map.new(panel_style(width, rest[:style]), fn {k, v} -> {:"#{k}", v} end))
    end
  end

  @doc "Inline style attrs of a panel: the `--lu-panel-w` variable of a valid `width`, then `style`."
  def panel_style(width, style) do
    case panel_width(width) do
      nil -> st(style)
      w -> st(style(["--lu-panel-w: " <> w, style]))
    end
  end

  @doc """
  The accessible name a dialog gets when nothing names it (no title, no `<:header>`, no
  `aria-label`): an unnamed `role="dialog"` is announced with no hint of what it is. A generic name
  is better than none; the caller's `title`, `<:header>` or `aria-label` always wins.
  """
  def default_name(locale \\ nil), do: LedgerUI.I18n.t("modal.dialog", locale)

  @doc "`\"true\"`/`\"false\"` for the `data-lu-*` flags the hooks read."
  def flag(v), do: if(v, do: "true", else: "false")

  @doc "Joins inline style fragments, dropping empties."
  def style(parts) do
    parts
    |> List.flatten()
    |> Enum.reject(&(&1 in [nil, false, ""]))
    |> Enum.map(&String.trim_trailing(&1, ";"))
    |> case do
      [] -> nil
      list -> Enum.join(list, ";")
    end
  end

  @doc """
  `{text, slot, rest}` of a component whose `title` is both: the `<:title>` slot (a list) and the
  `title="..."` string (that Phoenix leaves in the assigns, and in `rest`, as it is a global attribute).
  """
  def split_title(assigns) do
    {from_rest, rest} = Map.pop(assigns.rest, :title)

    case assigns[:title] do
      list when is_list(list) -> {from_rest, list, rest}
      text when is_binary(text) -> {text, [], rest}
      _ -> {from_rest, [], rest}
    end
  end

  @doc """
  True when the default slot has no content. A component call with only named slots still gets
  an `inner_block` holding whitespace, so look inside.
  """
  def blank?([]), do: true

  def blank?([%{inner_block: inner}]) do
    case inner do
      %Phoenix.LiveView.Rendered{static: static, dynamic: dynamic} when is_function(dynamic, 1) ->
        Enum.all?(static, &(String.trim(&1) == "")) and dynamic.(false) == []

      _ ->
        false
    end
  end

  def blank?(_), do: false

  @doc "Attribute map for an inline style: `%{}` when empty (`style={nil}` would render `style=\"\"`)."
  def st(nil), do: %{}
  def st(""), do: %{}
  def st(style) when is_binary(style), do: %{"style" => style}

  @doc "`nil` when the class string is empty (no `class=\"\"` in the HTML)."
  def class(str) when str in [nil, ""], do: nil
  def class(str), do: str

  @doc """
  Hook configuration attributes (`data-lu-*`, read by the hooks in `priv/static/ledger_ui/hooks`).
  `nil` values are dropped by the template engine.
  """
  def cfg(kind, pairs) do
    Map.new([
      {"data-lu-kind", kind} | Enum.map(pairs, fn {k, v} -> {"data-lu-" <> to_string(k), v} end)
    ])
  end

  @doc """
  The `portal` attribute of the overlays (`modal`, `drawer`, `command_palette`): `false` (the default)
  renders the component where it is written (and so does `enabled?` false: the static previews); `true` teleports it to `body` and a string is the CSS
  selector of the target, with `Phoenix.Component.portal/1`. The component is drawn by `render` (a
  function of the assigns that returns the usual markup) and, with a portal, goes inside it.
  """
  def with_portal(assigns, render, enabled? \\ true) do
    case enabled? && portal_target(assigns[:portal]) do
      falsy when falsy in [nil, false] ->
        render.(assigns)

      target ->
        body = render.(assigns)
        assigns = assign(assigns, portal_target: target, portal_body: body)

        ~H"""
        <.portal id={@id <> "-portal"} target={@portal_target}>{@portal_body}</.portal>
        """
    end
  end

  defp portal_target(true), do: "body"
  defp portal_target(target) when is_binary(target) and target != "", do: target
  defp portal_target(_), do: nil

  @doc "`on_*` attrs: an event name (string) or a `%JS{}`; both are read by the hook."
  def handler(nil), do: nil
  def handler(v) when is_binary(v), do: v
  def handler(%Phoenix.LiveView.JS{} = js), do: js
end

defmodule LedgerUI.Components.Modal do
  @moduledoc """
  Modal dialog for short tasks and confirmations (`<.modal>`).

      <.button phx-click={LedgerUI.open("export")}>Export</.button>

      <.modal id="export" title="Export report" description="October 2026" icon="download" size="sm">
        <p>Choose a format.</p>
        <:footer>
          <.button variant="ghost" phx-click={LedgerUI.close("export")}>Cancel</.button>
          <.button variant="primary">Export</.button>
        </:footer>
      </.modal>

  The title is either `title="Export report"` or the `<:title>` slot (markup); the footer is `<:footer>`
  or `<:actions>`; `show` is `open` under the name of Phoenix's generated `modal`.

  Canvas options (all opt-in, the default is unchanged): `radius="xl"` (20px corners), `avatar="AS"`
  (initials in a 40px square before the title, as an alternative to `icon`), `footer_align="between"`
  (first child of the footer on the left) and `footer_tone="body"` (no `bg-tray` band, the default).

  It opens and closes in the browser (`LedgerUI.open/close/toggle("export")`, no round trip),
  from the server (`LedgerUI.open(socket, "export")`) or from the `open` assign. The
  `LedgerUI.Overlay` hook (`priv/static/ledger_ui/hooks/overlay.js`) keeps the focus inside, closes on
  Esc and on a click on the backdrop (unless `prevent_close`), returns the focus to the trigger and
  locks the page's scroll. `on_open` / `on_close` run however it opened or closed; as event names
  they push `%{"id" => id}` to the LiveView (or `target`).

  The `open` class and `data-state` are sticky (LiveView 1.2 `this.js()` commands, set by the hook and by
  `LedgerUI.open/close`): a server patch keeps the browser's state, with no `dom:` option in the LiveSocket.

  `inline` renders the dialog in the page flow, always visible and without the hook: a static preview.

  ## Width

  `size` picks a fixed width (`xs` 320 px ... `xl` 960 px, `full`). Two ways to take another:

  `size="auto"`: the card is as wide as its content (`w-max`), at least the `sm` width (460 px) and
  at most the screen minus the backdrop's margin; it scrolls horizontally only when the content
  does not fit the screen. The height is the same as always (`max-h`, the body scrolls vertically).

      <.modal id="items" title="Items" size="auto">
        <.table id="items-table" rows={@items}>...</.table>
      </.modal>

  `width`: an integer (px) or a CSS value, through the `--lu-panel-w` variable of the card, always
  limited to the screen. It wins over `size`. A string with anything but a CSS value (`;`, `{`, `}`,
  quotes, `:`) is ignored. `card_style` is merged with the variable.

      <.modal id="wide" title="Report" width={780}>...</.modal>
      <.modal id="wide" title="Report" width="min(90vw, 900px)">...</.modal>

  `size="auto"` and `width` also apply to `layout="page"`.

  `layout="page"` is the dialog of the app templates: only while `open`, a dim `lu-overlay` and a
  `div.lu-modal` (`header`, `.bd`, `footer`) laid over the closest positioned ancestor, no hook;
  the page owns the state and the overlay, Esc and × push `on_close`. The `:header` slot is then
  the content before the ×. With `phx-submit` or `phx-change` in the attributes the dialog itself
  is a `<form>` (so its controls validate and submit); `phx-target` goes to the form.
  """
  use LedgerUI.Component
  alias LedgerUI.Components.Avatar
  alias LedgerUI.Components.Modal.Support

  # width of the card (px) and the placement of the dialog in its backdrop
  @sizes %{
    "xs" => "w-[320px] rounded-lg",
    "sm" => "w-[460px] rounded-lg",
    "md" => "w-[560px] rounded-lg",
    "lg" => "w-[720px] rounded-lg",
    "xl" => "w-[960px] rounded-lg",
    "full" => "h-full w-full rounded-none"
  }
  @align %{
    "top" => "items-start",
    "center" => "items-center",
    "bottom" => "items-end",
    "bottom-right" => "items-end justify-end"
  }
  @tones %{
    "neutral" => "neutral",
    "accent" => "acc",
    "success" => "pos",
    "error" => "neg",
    "warning" => "warn",
    "info" => "info",
    "lime" => "lime",
    "violet" => "violet"
  }

  # the backdrop: closed = `hidden`; open (the `open` class LedgerUI.open sets, or data-state="open") and
  # closing (the hook plays the leave animation while it is `closing`) are `flex`
  @scrim_hooked "fixed inset-0 z-[var(--ledger-z-modal,60)] hidden overflow-hidden rounded-none bg-overlay p-7 midone:backdrop-blur-xs " <>
                  "data-[state=open]:flex data-[state=closing]:pointer-events-none data-[state=closing]:flex [&.open]:flex"
  @scrim_inline "relative flex justify-center overflow-hidden rounded-lg bg-overlay p-7"

  # the card, as the canvas draws it over its backdrop: centred by `transform` (the hook animates the
  # separate `translate` / `scale` properties, so they compose with it). With only the corner ×
  # (no header) it stays a flex item of the backdrop instead, which centres it.
  @card "absolute left-1/2 z-[41] flex max-h-[calc(100%-64px)] max-w-full flex-col overflow-hidden border border-line-strong bg-nest midone:overflow-visible midone:bg-popover " <>
          "shadow-popover"

  # `size="auto"` / `width`: the same card with `max-w-[calc(100%-56px)]` (the backdrop's `p-7` margin,
  # as the absolute card's `100%` is the whole backdrop)
  @card_fit String.replace(@card, "max-w-full", "max-w-[calc(100%-56px)]")
  @auto "w-max min-w-[min(460px,100%)] rounded-lg"
  @fixed "w-(--lu-panel-w) rounded-lg"

  # where the absolute card sits: centred, or against the top / bottom edge with the 12px margin of the
  # canvas drawers (`placement`); the transform only centres the horizontal axis then
  @card_at %{
    "center" => "top-1/2 [transform:translate(-50%,-50%)]",
    "top" => "top-3 [transform:translate(-50%,0)]",
    "bottom" => "bottom-3 [transform:translate(-50%,0)]",
    "bottom-right" => "right-3 bottom-3 [transform:none]"
  }
  @page_card_at %{
    "center" => "top-1/2 [transform:translate(-50%,-50%)_var(--lu-m,)]",
    "top" => "top-3 [transform:translate(-50%,0)_var(--lu-m,)]",
    "bottom" => "bottom-3 [transform:translate(-50%,0)_var(--lu-m,)]",
    "bottom-right" => "right-3 bottom-3 [transform:none_var(--lu-m,)]"
  }
  @card_corner "relative z-[41] flex max-h-[calc(100%-64px)] max-w-full flex-col overflow-hidden border border-line-strong bg-nest midone:overflow-visible midone:bg-popover " <>
                 "shadow-popover"

  @header "flex items-start gap-3 px-5 pt-5 pb-1.5 midone:px-6 midone:pt-6"
  @title "m-0 text-[16px]/6 font-semibold midone:text-base/6 midone:font-medium"
  @desc "mt-1 mb-0 text-[13.5px]/5 text-muted"
  @body "flex min-h-0 flex-1 flex-col gap-3.5 overflow-y-auto px-5 py-3.5 midone:px-6"
  @footer "flex justify-end gap-2 border-t border-line bg-tray px-5 py-3.5 midone:border-t-0 midone:bg-transparent midone:px-6 midone:pt-2 midone:pb-7"
  @footer_body "flex justify-end gap-2 px-5 pt-2 pb-5 midone:border-t-0 midone:bg-transparent midone:px-6 midone:pt-2 midone:pb-7"
  @footer_between "[&>:first-child]:mr-auto"
  @avatar_class "rounded-[10px]! flex-none"
  @x "ml-auto grid size-8 flex-none cursor-pointer place-items-center rounded-md border-0 bg-transparent text-muted transition-colors duration-150 hover:bg-hover hover:text-ink midone:absolute midone:-top-2 midone:-right-2 midone:z-[1] midone:rounded-full midone:border midone:border-line midone:bg-popover midone:shadow-xs"
  @x_lg "ml-auto grid size-8 flex-none cursor-pointer place-items-center rounded-[9px] border-0 bg-transparent text-muted transition-colors duration-150 hover:bg-hover hover:text-ink midone:absolute midone:-top-2 midone:-right-2 midone:z-[1] midone:rounded-full midone:border midone:border-line midone:bg-popover midone:shadow-xs"
  @tile [box_size: "40", box_radius: "md", box_icon: "18"]

  # `layout="page"`: the dialog of the app templates
  @overlay "absolute inset-0 z-40 bg-[rgba(12,14,14,.38)] backdrop-blur-[2px] dark:bg-[rgba(0,0,0,.55)] midone:bg-overlay midone:backdrop-blur-xs"
  @page_card "absolute left-1/2 z-[41] flex max-h-[calc(100%-64px)] w-[620px] max-w-full flex-col overflow-hidden rounded-lg border border-line bg-nest midone:bg-popover " <>
               "shadow-lg " <>
               "[&>[data-part=modal-body]>*]:shrink-0"
  @page_header "flex items-start gap-3 px-[22px] pt-5 pb-3.5 [&_h3]:m-0 [&_h3]:font-display [&_h3]:text-[18px] [&_h3]:font-[650] [&_h3]:tracking-[-.02em] " <>
                 "[&_p]:mt-[3px] [&_p]:mb-0 [&_p]:text-[13.5px] [&_p]:text-muted"
  @page_body "flex flex-1 flex-col gap-[18px] overflow-auto px-[22px] pt-1 pb-5"
  @page_footer "flex items-center justify-end gap-2 border-t border-line bg-panel px-[22px] py-3.5"

  # enter / leave of the page dialog (the vitrine's timings): the backdrop fades .22s; the card's opacity
  # takes .2s (ease) and its transform .28s, on cubic-bezier(.2,.8,.2,1). Leaving mirrors entering.
  @fade "transition-opacity duration-200 ease"
  @move "transition-[opacity,transform] duration-[200ms,280ms] ease-[ease,cubic-bezier(.2,.8,.2,1)]"
  @sheet_move "transition-transform duration-[280ms] ease-[cubic-bezier(.2,.8,.2,1)]"
  @motion %{
    "fade" => {@fade, "opacity-0", "opacity-100"},
    "scale" => {@move, "opacity-0 [--lu-m:scale(.9)]", "opacity-100 [--lu-m:scale(1)]"},
    "shift-down" =>
      {@move, "opacity-0 [--lu-m:translateY(-22px)]", "opacity-100 [--lu-m:translateY(0)]"},
    "shift-up" =>
      {@move, "opacity-0 [--lu-m:translateY(22px)]", "opacity-100 [--lu-m:translateY(0)]"},
    "sheet" => {@sheet_move, "[--lu-m:translateY(100vh)]", "[--lu-m:translateY(0)]"}
  }

  attr :id, :string, required: true

  attr :layout, :string,
    default: nil,
    values: [nil, "", "page"],
    doc:
      "`page`: the canvas-v2 dialog (a dim overlay + a dialog with `header`, `.bd`, `footer`), " <>
        "shown only while `open` and closed by `on_close` (a LiveView event or `%JS{}`)."

  attr :open, :boolean,
    default: false,
    doc: "The server's state; the browser can still open and close it."

  attr :show, :boolean,
    default: false,
    doc: "The same as `open` (the name of Phoenix's generated `modal`); either one opens it."

  attr :animation, :string, default: "fade", values: ~w(fade scale sheet shift-down shift-up)

  attr :size, :string,
    default: "lg",
    values: ~w(auto full lg md sm xl xs),
    doc:
      "`auto`: the card takes the width of its content (at least the `sm` width, at most the " <>
        "screen minus the margin)."

  attr :width, :any,
    default: nil,
    doc:
      "A width: an integer (px) or a CSS value (`\"56rem\"`, `\"min(90vw, 900px)\"`), limited to " <>
        "the screen. It wins over `size`. A value with anything but a CSS value is ignored."

  attr :placement, :string,
    default: "center",
    values: ~w(bottom bottom-right center top),
    doc:
      "Where the card sits in its backdrop. `bottom-right` pins it to the corner (12px margin), as a composer or a chat window."

  attr :origin, :string, default: "center", values: ~w(bottom center top)
  attr :blur, :boolean, default: false

  attr :backdrop_blur, :string,
    default: "default",
    values: ~w(default none),
    doc:
      "`none`: the dim overlay of `layout=\"page\"` has no `backdrop-blur` (the default blurs 2px)."

  attr :title_tag, :string,
    default: "h3",
    values: ~w(h1 h2 h3 h4 h5 h6 div p),
    doc: "The element of the dialog title (`h3` by default)."

  attr :backdrop_class, :any, default: nil
  attr :prevent_close, :boolean, default: false
  attr :close_button, :boolean, default: true
  attr :close_variant, :string, default: "plain", values: ~w(plain chip)
  attr :on_open, :any, default: nil
  attr :on_close, :any, default: nil
  attr :target, :any, default: nil
  attr :close_label, :string, default: nil
  attr :role, :string, default: "dialog", values: ~w(dialog alertdialog)
  attr :description, :string, default: nil
  attr :body_class, :any, default: nil
  attr :class, :any, default: nil, doc: "Merged into the card."
  attr :icon, :string, default: nil, doc: "An icon tile before the title (needs `title`)."
  attr :icon_tone, :string, default: "neutral", values: Map.keys(@tones)

  attr :icon_style, :string,
    default: "circle",
    values: ~w(circle tile),
    doc:
      "`tile`: the icon in a 40px box with 12px corners and an 18px icon (default: a 36px circle)."

  attr :surface, :string,
    default: "panel",
    values: ~w(panel nest tray),
    doc:
      "The card's background: `panel` (default: the white card of the Panelo board, with a border and `shadow-popover`), `nest` (the nesting surface) or `tray`."

  attr :radius, :string,
    default: "default",
    values: ~w(default lg xl),
    doc:
      "`lg`: 18px corners on the card; `xl`: 20px, the canvas' `--radius-xl` (default 16px; not with `size=\"full\"`)."

  attr :avatar, :string,
    default: nil,
    doc:
      "Initials in a 40px square with 10px corners before the title, as an alternative to `icon` (`icon` wins when both are given)."

  attr :footer_align, :string,
    default: "end",
    values: ~w(end between),
    doc:
      "`between`: the first child of the footer goes to the left, the others to the right. Default `end`."

  attr :footer_tone, :string,
    default: "body",
    values: ~w(body tray),
    doc:
      "`body` (default): the buttons at the right on the card itself. `tray`: the footer on a `bg-tray` band with a top rule."

  attr :close_size, :string,
    default: "md",
    values: ~w(md lg),
    doc:
      "`lg`: the × button with 9px corners and an 18px icon (default: `rounded-md` and a 16px icon)."

  attr :card_style, :string,
    default: nil,
    doc:
      "Inline style of the card (overrides the `size` width; merged with the `width` variable)."

  attr :inline, :boolean,
    default: false,
    doc: "Static preview: in the page flow, always open, no hook."

  attr :portal, :any,
    default: false,
    doc:
      "Opt-in: `true` teleports the dialog to `body` (`<.portal>`), a string is the CSS selector of the target. " <>
        "Use it when the modal sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it) " <>
        "or inside a `<form>` (the modal that is a form would nest). Needs `[data-phx-teleported-src]{display:contents}` in the CSS. " <>
        "Ignored by `inline`. Default `false`: the HTML is unchanged."

  attr :rest, :global

  slot :title,
    doc:
      "The dialog's title (the `title=\"...\"` attribute, a plain string, does the same); draws the header."

  slot :desc,
    doc:
      "The description as markup (e.g. a `<code>` in mono) instead of the `description` string; the string wins when both are given."

  slot :actions, doc: "The footer's buttons; the same as `:footer`."

  slot :header do
    attr :variant, :string
    attr :class, :any
    attr :style, :string
  end

  slot :footer do
    attr :class, :any
    attr :style, :string
  end

  slot :inner_block

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def modal(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, close_label: "common.close")

    # `title` is a slot, and the string form is a global HTML attribute
    {text, slot, rest} = Support.split_title(assigns)
    named? = Map.get(rest, :"aria-label") != nil
    titled? = text != nil or slot != []

    # With a `<:header>` (no title element) the dialog is named by the header; an `aria-label` in `rest`
    # names it instead, and goes to the dialog (the card), not to the backdrop that carries `rest`.
    # The same without a title: the label is for the dialog.
    {aria_label, rest} =
      if assigns.layout != "page" and (assigns.header != [] or not titled?),
        do: Map.pop(rest, :"aria-label"),
        else: {nil, rest}

    labelled? = titled? or (assigns.header != [] and not named?)
    # nothing names the dialog: a generic name (see `Support.default_name/1`)
    aria_label =
      aria_label || if(labelled? or named?, do: nil, else: Support.default_name(assigns.locale))

    # in the page layout `rest` is on the dialog itself
    {aria_label, rest} =
      if aria_label && assigns.layout == "page",
        do: {nil, Map.put(rest, :"aria-label", aria_label)},
        else: {aria_label, rest}

    assigns
    |> assign(:rest, rest)
    |> assign(:title_text, text)
    |> assign(:title, slot)
    |> assign(:titled?, titled?)
    |> assign(:labelled?, labelled?)
    |> assign(:aria_label, aria_label)
    |> assign(:open, assigns.open or assigns.show)
    |> assign(:footer, assigns.footer ++ assigns.actions)
    |> settle(changed0,
      title: [],
      rest: [:title, :header, :layout, :locale],
      title_text: [:title, :rest],
      titled?: [:title, :rest],
      labelled?: [:title, :rest, :header],
      aria_label: [:title, :rest, :header, :layout, :locale],
      open: [:show],
      footer: [:actions]
    )
    |> Support.with_portal(&render_modal/1, !assigns.inline)
  end

  defp overlay("none"), do: String.replace(@overlay, " backdrop-blur-[2px]", "")
  defp overlay(_blur), do: @overlay

  attr :tag, :string, required: true
  attr :id, :string, required: true
  attr :title, :list, required: true
  attr :text, :any, required: true
  attr :class, :any, required: true

  # One clause per tag (guide, rule 6).
  defp title_text(%{tag: "h1"} = assigns) do
    ~H"""
    <h1 id={@id} class={@class} data-part="modal-title">
      {if @title != [], do: render_slot(@title), else: @text}
    </h1>
    """
  end

  defp title_text(%{tag: "h2"} = assigns) do
    ~H"""
    <h2 id={@id} class={@class} data-part="modal-title">
      {if @title != [], do: render_slot(@title), else: @text}
    </h2>
    """
  end

  defp title_text(%{tag: "h3"} = assigns) do
    ~H"""
    <h3 id={@id} data-part="modal-title" class={@class}>
      {if @title != [], do: render_slot(@title), else: @text}
    </h3>
    """
  end

  defp title_text(%{tag: "h4"} = assigns) do
    ~H"""
    <h4 id={@id} class={@class} data-part="modal-title">
      {if @title != [], do: render_slot(@title), else: @text}
    </h4>
    """
  end

  defp title_text(%{tag: "h5"} = assigns) do
    ~H"""
    <h5 id={@id} class={@class} data-part="modal-title">
      {if @title != [], do: render_slot(@title), else: @text}
    </h5>
    """
  end

  defp title_text(%{tag: "h6"} = assigns) do
    ~H"""
    <h6 id={@id} class={@class} data-part="modal-title">
      {if @title != [], do: render_slot(@title), else: @text}
    </h6>
    """
  end

  defp title_text(%{tag: "div"} = assigns) do
    ~H"""
    <div id={@id} class={@class} data-part="modal-title">
      {if @title != [], do: render_slot(@title), else: @text}
    </div>
    """
  end

  defp title_text(%{tag: "p"} = assigns) do
    ~H"""
    <p id={@id} class={@class} data-part="modal-title">
      {if @title != [], do: render_slot(@title), else: @text}
    </p>
    """
  end

  defp render_modal(%{layout: "page"} = assigns) do
    changed0 = assigns.__changed__
    form? = Map.has_key?(assigns.rest, :"phx-submit") or Map.has_key?(assigns.rest, :"phx-change")
    {move, from, to} = Map.get(@motion, assigns.animation, @motion["fade"])
    backdrop = @fade <> " duration-[220ms]"

    assigns =
      assigns
      |> assign(:tag, if(form?, do: "form", else: "div"))
      |> assign(:overlay, overlay(assigns.backdrop_blur))
      |> assign(:page_header, @page_header)
      |> assign(:page_footer, @page_footer)
      |> assign(:x, @x)
      |> assign(
        :card_class,
        cx([page_card(assigns), @page_card_at[assigns.placement], assigns.class])
      )
      |> assign(:rest, Support.merge_width(assigns.rest, assigns.width))
      |> assign(:body_class_s, cx([@page_body, assigns.body_class]))
      |> assign(
        :enter,
        JS.transition(JS.focus_first(to: "#" <> assigns.id), {move, from, to}, time: 280)
      )
      |> assign(:leave, JS.hide(transition: {move, to, from}, time: 280))
      |> assign(:overlay_enter, JS.transition({backdrop, "opacity-0", "opacity-100"}, time: 220))
      |> assign(
        :overlay_leave,
        JS.hide(transition: {backdrop, "opacity-100", "opacity-0"}, time: 220)
      )

    assigns =
      settle(assigns, changed0,
        rest: [:width],
        tag: [:rest],
        overlay: [:backdrop_blur],
        page_header: [],
        page_footer: [],
        x: [],
        card_class: [:size, :width, :placement, :class],
        body_class_s: [:body_class],
        enter: [:id, :animation],
        leave: [:animation],
        overlay_enter: [],
        overlay_leave: []
      )

    ~H"""
    <div
      :if={@open}
      data-part="modal-overlay"
      class={@overlay}
      phx-mounted={@overlay_enter}
      phx-remove={@overlay_leave}
      phx-click={@on_close}
      phx-target={@target}
    >
    </div>
    <.dynamic_tag
      :if={@open}
      tag_name={@tag}
      id={@id}
      data-part="modal"
      data-surface="nest"
      data-lu-animation={@animation}
      class={@card_class}
      phx-mounted={@enter}
      phx-remove={@leave}
      role={@role}
      aria-modal="true"
      aria-labelledby={@labelled? && @id <> "-title"}
      tabindex="-1"
      phx-window-keydown={@on_close}
      phx-key="Escape"
      {@rest}
    >
      <header id={@header != [] && @id <> "-title"} data-part="modal-header" class={@page_header}>
        <%= if @header == [] do %>
          <div data-part="modal-heading">
            <.title_text
              id={@id <> "-title"}
              tag={@title_tag}
              title={@title}
              text={@title_text}
              class={nil}
            />
            <p :if={@description || @desc != []} data-part="modal-description">
              {@description || render_slot(@desc)}
            </p>
          </div>
        <% else %>
          <%= for h <- @header do %>
            {render_slot(h)}
          <% end %>
        <% end %>
        <button
          :if={@close_button}
          data-part="modal-close"
          type="button"
          class={@x}
          aria-label={@close_label}
          phx-click={@on_close}
          phx-target={@target}
        >
          <.icon name="x" />
        </button>
      </header>
      <div data-part="modal-body" class={@body_class_s}>{render_slot(@inner_block)}</div>
      <footer :for={f <- @footer} data-part="modal-footer" class={@page_footer}>
        {render_slot(f)}
      </footer>
    </.dynamic_tag>
    """
  end

  defp render_modal(assigns) do
    changed0 = assigns.__changed__
    inline = assigns.inline
    corner? = has_corner?(assigns)

    # ARIA is always rendered (also in the inline preview); only the modal behavior differs.
    card_attrs =
      %{
        "role" => assigns.role,
        "aria-modal" => if(!inline, do: "true"),
        "aria-labelledby" => if(assigns.labelled?, do: assigns.id <> "-title"),
        "aria-label" => assigns.aria_label,
        "aria-describedby" =>
          if((assigns.description || assigns.desc != []) && assigns.header == [],
            do: assigns.id <> "-desc"
          ),
        "tabindex" => if(!inline, do: "-1")
      }

    cfg =
      if inline,
        do: %{},
        else:
          Support.cfg("modal",
            animation: assigns.animation,
            origin: assigns.origin,
            open: Support.flag(assigns.open),
            "prevent-close": Support.flag(assigns.prevent_close),
            "lock-scroll": "true",
            "on-open": Support.handler(assigns.on_open),
            "on-close": Support.handler(assigns.on_close),
            target: assigns.target
          )

    assigns =
      assigns
      |> assign(
        :root_class,
        cx([
          if(inline,
            do: @scrim_inline,
            else: [@scrim_hooked, assigns.blur && "backdrop-blur-[4px]"]
          ),
          @align[assigns.placement],
          assigns.backdrop_class
        ])
      )
      |> assign(:state, if(assigns.open, do: "open", else: "closed"))
      |> assign(
        :card_class,
        cx([
          if(corner?, do: @card_corner, else: [card(assigns), @card_at[assigns.placement]]),
          size_class(assigns),
          assigns.class
        ])
        |> surface(assigns.surface)
        |> radius(assigns.radius)
      )
      |> assign(:card_attrs, card_attrs)
      |> assign(:card_style_s, Support.panel_style(assigns.width, assigns.card_style))
      |> assign(:header_class, @header)
      |> assign(:title_class, @title)
      |> assign(:desc_class, @desc)
      |> assign(:x_class, if(assigns.close_size == "lg", do: @x_lg, else: @x))
      |> assign(:x_icon, if(assigns.close_size == "lg", do: "base", else: "md"))
      |> assign(:icon_attrs, if(assigns.icon_style == "tile", do: @tile, else: []))
      |> assign(:nest, if(assigns.surface == "nest", do: "nest"))
      |> assign(:body_class_s, @body)
      |> assign(
        :footer_class,
        cx([
          if(assigns.footer_tone == "body", do: @footer_body, else: @footer),
          assigns.footer_align == "between" && @footer_between
        ])
      )
      |> assign(:avatar_class, @avatar_class)
      |> assign(:cfg, cfg)
      |> assign(:hook, if(inline, do: nil, else: "LedgerUI.Overlay"))
      |> assign(:icon_tone_s, @tones[assigns.icon_tone])
      |> assign(:blank?, Support.blank?(assigns.inner_block))
      |> assign(:corner?, corner?)
      |> assign(:corner_class, corner_class(assigns.close_variant))
      |> assign(:close_js, LedgerUI.close(assigns.id))

    # A new body, footer or title must not send the classes and the hook config again. The default
    # slot is not a source of the classes: it is the one that changes.
    assigns =
      settle(assigns, changed0,
        root_class: [:inline, :blur, :placement, :backdrop_class],
        state: [:open],
        corner?: [:close_button, :header, :titled?],
        card_class: [:corner?, :size, :width, :placement, :class, :surface, :radius],
        card_attrs: [:role, :inline, :labelled?, :aria_label, :id, :description, :desc, :header],
        card_style_s: [:width, :card_style],
        header_class: [],
        title_class: [],
        desc_class: [],
        x_class: [:close_size],
        x_icon: [:close_size],
        icon_attrs: [:icon_style],
        nest: [:surface],
        body_class_s: [],
        footer_class: [:footer_tone, :footer_align],
        avatar_class: [],
        cfg: [
          :inline,
          :animation,
          :origin,
          :open,
          :prevent_close,
          :on_open,
          :on_close,
          :target
        ],
        hook: [:inline],
        icon_tone_s: [:icon_tone],
        blank?: [:inner_block],
        corner_class: [:close_variant],
        close_js: [:id]
      )

    ~H"""
    <div
      id={@id}
      data-part="modal-overlay"
      class={@root_class}
      phx-hook={@hook}
      data-lu-overlay={!@inline && ""}
      data-state={!@inline && @state}
      {@cfg}
      {@rest}
    >
      <div
        data-part="modal"
        data-surface={@nest}
        class={@card_class}
        {@card_style_s}
        {@card_attrs}
      >
        <div
          :if={@header != [] or @titled?}
          id={@header != [] && @id <> "-title"}
          data-part="modal-header"
          class={cx([@header_class, header_class(@header)])}
          {Support.st(header_style(@header))}
        >
          <.icon :if={@icon} name={@icon} boxed tone={@icon_tone_s} {@icon_attrs} />
          <Avatar.avatar
            :if={@avatar && !@icon}
            initials={@avatar}
            shape="square"
            size="40"
            class={@avatar_class}
          />
          <div :if={@header == []} data-part="modal-heading">
            <.title_text
              id={@id <> "-title"}
              tag={@title_tag}
              title={@title}
              text={@title_text}
              class={@title_class}
            />
            <p
              :if={@description || @desc != []}
              id={@id <> "-desc"}
              data-part="modal-description"
              class={@desc_class}
            >
              {@description || render_slot(@desc)}
            </p>
          </div>
          <%= for h <- @header do %>
            {render_slot(h)}
          <% end %>
          <button
            :if={@close_button}
            data-part="modal-close"
            aria-label={@close_label}
            class={@x_class}
            type="button"
            phx-click={@close_js}
          >
            <.icon name="x" size={@x_icon} />
          </button>
        </div>
        <button
          :if={@corner?}
          data-part="modal-close"
          aria-label={@close_label}
          class={@corner_class}
          type="button"
          phx-click={@close_js}
        >
          <.icon name="x" size="md" />
        </button>
        <div :if={!@blank?} data-part="modal-body" class={cx([@body_class_s, @body_class])}>
          {render_slot(@inner_block)}
        </div>
        <div
          :for={f <- @footer}
          data-part="modal-footer"
          class={cx([@footer_class, f[:class]])}
          {Support.st(f[:style])}
        >
          {render_slot(f)}
        </div>
      </div>
    </div>
    """
  end

  @flat_shadow "shadow-[0_30px_80px_rgba(0,0,0,.24),0_2px_8px_rgba(0,0,0,.08)]"

  defp surface(cls, "panel"), do: String.replace(cls, "bg-nest", "bg-panel")

  defp surface(cls, "tray"),
    do:
      cls
      |> String.replace("bg-nest", "bg-tray")
      |> String.replace("shadow-popover", @flat_shadow)

  defp surface(cls, _), do: cls

  defp radius(cls, "lg"), do: String.replace(cls, "rounded-lg", "rounded-[18px]")
  defp radius(cls, "xl"), do: String.replace(cls, "rounded-lg", "rounded-[20px]")
  defp radius(cls, _), do: cls

  defp fit?(a), do: a.size == "auto" or Support.panel_width(a.width) != nil

  @card_free String.replace(@card, " left-1/2", "")
  @card_fit_free String.replace(@card_fit, " left-1/2", "")

  defp card(%{placement: "bottom-right"} = a),
    do: if(fit?(a), do: @card_fit_free, else: @card_free)

  defp card(a), do: if(fit?(a), do: @card_fit, else: @card)

  defp size_class(a) do
    cond do
      Support.panel_width(a.width) -> @fixed
      a.size == "auto" -> @auto
      true -> @sizes[a.size]
    end
  end

  @page_card_fit String.replace(@page_card, "max-w-full", "max-w-[calc(100%-32px)]")
  defp page_card(%{placement: "bottom-right"} = a),
    do: String.replace(page_card(%{a | placement: "center"}), " left-1/2", "")

  defp page_card(a) do
    cond do
      Support.panel_width(a.width) ->
        String.replace(@page_card_fit, "w-[620px]", "w-(--lu-panel-w)")

      a.size == "auto" ->
        String.replace(@page_card_fit, "w-[620px]", "w-max min-w-[min(460px,100%)]")

      true ->
        @page_card
    end
  end

  defp has_corner?(a), do: a.close_button and a.header == [] and not a.titled?

  defp corner_class("chip"),
    do:
      "absolute top-2.5 right-2.5 m-0 grid size-8 flex-none cursor-pointer place-items-center rounded-full border-0 bg-[rgba(0,0,0,.35)] text-white"

  defp corner_class(_),
    do:
      "absolute top-2.5 right-2.5 m-0 grid size-8 flex-none cursor-pointer place-items-center rounded-md border-0 bg-transparent text-muted transition-colors duration-150 hover:bg-hover hover:text-ink"

  defp header_class([h | _]), do: h[:class]
  defp header_class(_), do: nil
  defp header_style([h | _]), do: h[:style]
  defp header_style(_), do: nil
end
