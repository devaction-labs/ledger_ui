defmodule LedgerUI.Components.Drawer do
  @moduledoc """
  Side panel (`<.drawer>`) and its sheet parts (`<.sheet_header>`, `<.sheet_body>`, `<.sheet_footer>`).

      <.drawer id="customer" placement="right" size="md" title="New customer" description="Who buys from you.">
        <.form for={@form} id="customer-form" phx-submit="save">...</.form>
        <:footer>
          <.button variant="ghost" phx-click={LedgerUI.close("customer")}>Cancel</.button>
          <.button type="submit" form="customer-form" variant="primary">Save</.button>
        </:footer>
      </.drawer>

  The title is either `title="New customer"` or the `<:title>` slot (markup).

  A bare drawer is a sliding frame for a menu; with `title`, `:header` or `:footer` (or `variant`)
  it is a sheet: header, scrolling body and fixed footer. `placement="bottom"` is the phone's
  sheet (rounded top, grab handle). It opens and closes like `LedgerUI.Components.Modal`
  (`LedgerUI.open/close/toggle`, `open`, `on_open`, `on_close`) through the `LedgerUI.Overlay` hook;
  by default it does not lock the page's scroll (`lock_scroll`).

  Keep `class` and `panel_class` free of `transform`, `filter` and `contain`, so a modal rendered
  inside the drawer still covers the whole viewport.

  `layout="page"` is the sheet of the app templates: it renders only while `open`, as a dim
  `lu-overlay` and an `aside.lu-drawer` laid over the closest positioned ancestor (the app shell),
  with no hook; the page owns the state. The overlay, the Esc key and the × push `on_close`. The
  `:header` slot is then the content before the ×, `:footer` the `<footer>`:

      <.drawer :if={@order} id="order" layout="page" open on_close="close_order">
        <:header><div><h3>Pedido #2495</h3><p>Criado hoje</p></div></:header>
        ...body...
        <:footer><.button>Imprimir</.button></:footer>
      </.drawer>

  `inline` renders it in the page flow (a static preview, always open, without the hook).

  ## Canvas header and footer (opt-in)

  Defaults are unchanged. For the canvas' flush drawer: `header_rule` draws a `border-b border-line`
  under the header (`pb-3.5`); `footer_align="between"` puts the first child of the footer on the left
  and the others on the right; `footer_tone="body"` drops the `bg-tray` band; `avatar="AS"` shows the
  initials in a 40px square (10px corners) before the title, as an alternative to `icon`. Not for `layout="page"`.

      <.drawer id="d" variant="flush" placement="right" title="Order" avatar="AS" header_rule footer_align="between" footer_tone="body">
        ...
        <:footer>
          <.button variant="ghost">Cancel</.button>
          <.button variant="primary">Save</.button>
        </:footer>
      </.drawer>

  ## Fixed area under the header

  `<:subheader>` (in `drawer/1` and `sheet/1`, and with `layout="page"`) is a fixed area between the
  header and the body: tabs of a form, a filter, a summary. It does not scroll (`flex-none`), has the
  side padding of the body of that layout and no vertical padding (the content sets its own), and
  takes `class`. Having it makes a bare drawer a sheet; a `placement="bottom"` one has it too.

  With `header_rule` the rule is drawn under the fixed area (`border-b border-line` on it), not between
  the header and it, and the header loses its own `pb-3.5` rule. Tabs of the `line` kind in there use
  `divider={false}`: the tab's own mark then sits on the rule. Without `header_rule` there is no rule.

      <.drawer id="customer" placement="right" title="New customer" description="Who buys from you."
               description_short="Who buys" header_rule>
        <:subheader>
          <.tabs id="customer-tabs" selected="data" variant="line" divider={false}>
            <:tab name="data">Data</:tab>
            <:tab name="address">Address</:tab>
            <:tab name="contacts">Contacts</:tab>
          </.tabs>
        </:subheader>
        ...the form of the selected tab, it scrolls...
      </.drawer>

  `description_short` (`drawer/1`, `sheet/1`, `sheet_header/1`) is the description under 640px: with both,
  the `<p data-part="drawer-description">` has two `<span>`, the short one `sm:hidden` and the full one
  `max-sm:hidden`. Without it the HTML is the same as before.

  ## Footer of actions

  `footer_align="actions"` (also `align="actions"` of `sheet_footer/1`, and with `layout="page"`) is the footer of a
  decision: the `[data-part=button]` children are all 40px tall with 10px corners, in one line whatever the width
  (they shrink; put the text in a `<span>` and it ends in an ellipsis). The child with `data-role="danger"` goes to
  the left, the others to the right; without one, all go right. Write it first, so the Tab order follows what is seen. Write the destructive one as a text button
  (`variant="ghost"` in the error colour):

      <.drawer id="rule" title="Rule" footer_align="actions">
        ...
        <:footer>
          <.button variant="ghost" color="error" data-role="danger"><span>End</span></.button>
          <.button variant="outline"><span>Simulate</span></.button>
          <.button variant="solid"><span>Change rule</span></.button>
        </:footer>
      </.drawer>

  ## Initial focus

  An open sheet never starts on a button: an Enter right after it opens must not run an action ("Cancel the
  order"). The focus goes to the element with `autofocus`, else to the first field of the panel, else to the panel
  itself (the next Tab takes the first button). A bare drawer (a menu, not a sheet) starts on its first link. `initial_focus` picks another place: `"title"`, `"close"`, `"panel"` or a CSS selector:

      <.drawer id="order" title="Order" initial_focus="title">...</.drawer>
      <.drawer id="order" title="Order" initial_focus="#order-note">...</.drawer>

  With `layout="page"` (no hook) the default is the panel.

  ## Width

  `size` picks a fixed width (`sm` 400 px, `md`, `lg`, `wide` 800 px, `xl` 1080 px). Two ways to take another:

  `size="auto"`: the panel is as wide as its content (`w-max`), at least the `sm` width and at most
  the screen minus the margin of the drawer; the body scrolls horizontally only when the content
  does not fit the screen. The panel keeps its full height and the body scrolls vertically.

      <.drawer id="order" placement="right" size="auto" title="Order">
        <.card_table id="items" rows={@items}>...</.card_table>
      </.drawer>

  `width`: an integer (px) or a CSS value, through the `--lu-panel-w` variable of the panel, always
  limited to the screen. It wins over `size`. A string with anything but a CSS value (`;`, `{`,
  `}`, quotes, `:`) is ignored.

      <.drawer id="order" placement="right" width={900} title="Order">...</.drawer>
      <.drawer id="order" placement="right" width="min(90vw, 900px)" title="Order">...</.drawer>

  Both apply to side drawers (not to `placement="bottom"`, which is as wide as the screen), and
  to `layout="page"`. `sheet/1` takes the same; note that its `placement` is `bottom` by default.
  """
  use LedgerUI.Component
  alias LedgerUI.Components.Avatar
  alias LedgerUI.Components.Modal.Support

  @width_class %{
    "sm" => "w-[400px]",
    "md" => "w-[520px]",
    "lg" => "w-[640px]",
    "wide" => "w-[800px]",
    "xl" => "w-[1080px]"
  }

  # the backdrop: closed = `hidden`; open (the `open` class LedgerUI.open sets, or data-state="open") and
  # closing (the hook plays the leave animation while it is `closing`) are `flex`
  @scrim_hooked "fixed inset-0 z-[var(--ledger-z-overlay,50)] hidden items-center justify-center overflow-hidden rounded-none p-7 " <>
                  "data-[state=open]:flex data-[state=closing]:pointer-events-none data-[state=closing]:flex [&.open]:flex midone:backdrop-blur-xs"
  @scrim_inline "relative flex items-center justify-center overflow-hidden rounded-lg bg-overlay p-7"

  # the sliding frame: a side panel (`lu-drawer`) or the bottom sheet; the hook slides it with `translate`
  @panel "absolute z-[41] flex flex-col overflow-hidden border border-line-strong bg-nest shadow-popover midone:overflow-visible midone:bg-popover"
  @sheet "absolute inset-x-2 bottom-2 flex flex-col overflow-hidden rounded-lg border border-line-strong bg-nest shadow-popover midone:overflow-visible midone:bg-popover"
  # side x (floating | flush against the edge)
  @position %{
    {"right", false} => "top-3 right-3 bottom-3 rounded-lg",
    {"right", true} => "inset-y-0 right-0 rounded-none border-0 border-l",
    {"left", false} => "top-3 bottom-3 left-2 rounded-lg",
    {"left", true} => "inset-y-0 left-0 rounded-none border-0 border-r"
  }

  # sheet header / body / footer (the canvas' modal parts)
  # (an action of the header keeps its width: it would shrink under its own text and run over the ×; the title wraps)
  @header "flex items-start gap-3 px-5 pt-5 pb-1.5 midone:px-6 midone:pt-6 [&>[data-part=button]]:flex-none [&>[data-part=drawer-heading]]:min-w-0"
  @title "m-0 outline-none text-[16px]/6 font-semibold midone:text-lg midone:font-medium"
  @desc "mt-1 mb-0 text-[13.5px]/5 text-muted"
  @body "flex flex-1 flex-col gap-3.5 overflow-auto px-5 py-3.5 midone:px-6"
  @header_rule "flex items-start gap-3 border-b border-line px-5 pt-5 pb-3.5 [&>[data-part=button]]:flex-none [&>[data-part=drawer-heading]]:min-w-0"
  # the fixed area under the header: the side padding of the body, none above or below (the caller's tabs set it)
  @subheader "flex-none px-5 midone:px-6"
  @subheader_rule "flex-none border-b border-line px-5 midone:px-6"
  @footer "flex justify-end gap-2 border-t border-line bg-tray px-5 py-3.5"
  @footer_body "flex justify-end gap-2 border-t border-line px-5 py-3.5"
  @footer_midone "midone:border-t-0 midone:bg-transparent midone:px-6 midone:pt-2 midone:pb-7"
  @footer_between "[&>:first-child]:mr-auto"
  # `footer_align="actions"`: the buttons of one size, in one line; a `data-role="danger"` one goes left
  @footer_actions_kids "[&>[data-part=button]]:h-10 [&>[data-part=button]]:min-w-0 [&>[data-part=button]]:shrink [&>[data-part=button]]:overflow-hidden " <>
                         "[&>[data-part=button]]:rounded-[10px] [&>[data-part=button]]:text-sm [&>[data-part=button]>span]:overflow-hidden [&>[data-part=button]>span]:leading-5 [&>[data-part=button]>span]:text-ellipsis " <>
                         "[&>[data-role=danger]]:order-first [&>[data-role=danger]]:mr-auto [&>[data-role=danger]]:-ml-3 [&>[data-role=danger]]:px-3"
  @footer_actions "flex flex-nowrap items-center justify-end gap-2 border-t border-line-strong bg-tray px-4 py-3.5 sm:px-5"
  @footer_actions_body "flex flex-nowrap items-center justify-end gap-2 border-t border-line-strong px-4 py-3.5 sm:px-5"
  @page_footer_actions "flex flex-nowrap items-center justify-end gap-2 border-t border-line-strong bg-panel px-4 py-3.5 sm:px-5"
  @avatar_class "rounded-[10px]! flex-none"
  @x "grid size-8 ml-auto flex-none cursor-pointer place-items-center rounded-md border-0 bg-transparent text-muted transition-colors duration-150 hover:bg-hover hover:text-ink midone:absolute midone:-top-2 midone:-right-2 midone:z-[1] midone:rounded-full midone:border midone:border-line midone:bg-popover midone:shadow-xs"
  @x_lg "grid size-8 ml-auto flex-none cursor-pointer place-items-center rounded-[9px] border-0 bg-transparent text-muted transition-colors duration-150 hover:bg-hover hover:text-ink midone:absolute midone:-top-2 midone:-right-2 midone:z-[1] midone:rounded-full midone:border midone:border-line midone:bg-popover midone:shadow-xs"
  @tile [box_size: "40", box_radius: "md", box_icon: "18"]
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

  # `layout="page"`: the sheet of the app templates
  @overlay "absolute inset-0 z-40 bg-[rgba(12,14,14,.38)] backdrop-blur-[2px] dark:bg-[rgba(0,0,0,.55)] midone:bg-overlay midone:backdrop-blur-xs"
  @page_panel "absolute top-3 right-3 bottom-3 z-[41] flex w-[500px] max-w-[80%] flex-col overflow-hidden rounded-lg border border-line bg-nest midone:bg-popover " <>
                "shadow-lg [&>[data-part=drawer-body]>*]:shrink-0"
  @page_header "flex items-start gap-3 px-[22px] pt-5 pb-3.5 [&_h3]:m-0 [&_h3]:font-display [&_h3]:outline-none [&_h3]:text-[18px] [&_h3]:font-[650] [&_h3]:tracking-[-.02em] " <>
                 "[&_p]:mt-[3px] [&_p]:mb-0 [&_p]:text-[13.5px] [&_p]:text-muted"
  @page_body "flex flex-1 flex-col gap-[18px] overflow-auto px-[22px] pt-1 pb-5"
  @page_subheader "flex-none px-[22px]"
  @page_subheader_rule "flex-none border-b border-line px-[22px]"
  @page_footer "flex items-center justify-end gap-2 border-t border-line bg-panel px-[22px] py-3.5"

  # the backdrop fades .22s; the drawer comes in in .42s, on a curve that starts slower (the other one does most of
  # the way at once and the panel seems to appear), and leaves in .32s. The same as hooks/overlay.js.
  @fade "transition-opacity duration-[220ms] ease"
  @slide_in "transition-transform duration-[420ms] ease-[cubic-bezier(.35,.2,.1,1)]"
  @slide "transition-transform duration-[320ms] ease-[cubic-bezier(.2,.8,.2,1)]"
  @off "[transform:translateX(calc(100%+24px))]"
  @on "[transform:translateX(0)]"

  attr :id, :string, required: true
  attr :open, :boolean, default: false

  attr :layout, :string,
    default: nil,
    values: [nil, "", "page"],
    doc:
      "`page`: the canvas-v2 sheet (a dim overlay + an `aside` panel with `header`, `.bd`, `footer`), " <>
        "shown only while `open` and closed by `on_close` (a LiveView event or `%JS{}`)."

  attr :side, :string, default: "left", values: ~w(left right)

  attr :placement, :string,
    default: nil,
    values: [nil, "", "left", "right", "bottom"],
    doc: "The same as `side`, which it overrides when given."

  attr :size, :string,
    default: nil,
    values: [nil, "", "auto", "sm", "md", "lg", "wide", "xl"],
    doc:
      "`auto`: the panel takes the width of its content (at least the `sm` width, at most the screen minus the margin)."

  attr :width, :any,
    default: nil,
    doc:
      "A width: an integer (px) or a CSS value (`\"56rem\"`), limited to the screen; wins over `size`. Ignored when not a CSS value."

  attr :variant, :string, default: nil, values: [nil, "", "float", "flush"]
  attr :description, :string, default: nil

  attr :description_short, :string,
    default: nil,
    doc:
      "The description under 640px (`sm:hidden`); `description` then shows from 640px up. Without it the description is the same at every width."

  attr :close_button, :boolean, default: true
  attr :close_label, :string, default: nil

  attr :floating, :boolean,
    default: false,
    doc:
      "A sheet that floats with margins around it, the look of `variant=\"float\"`; makes a bare drawer a sheet."

  attr :overlay, :boolean, default: true
  attr :lock_scroll, :boolean, default: false
  attr :prevent_close, :boolean, default: false

  attr :initial_focus, :string,
    default: nil,
    doc:
      "Where the focus starts: `\"title\"`, `\"close\"`, `\"panel\"` or a CSS selector inside the panel (`\"#order-note\"`). Default: see \"Initial focus\"."

  attr :on_open, :any, default: nil
  attr :on_close, :any, default: nil
  attr :target, :any, default: nil

  attr :radius, :string,
    default: "default",
    values: ~w(default lg),
    doc:
      "The corners of a floating panel, a sheet and the `page` layout: `lg` is 18px (default 16px)."

  attr :title_tag, :string,
    default: "h3",
    values: ~w(h1 h2 h3 h4 h5 h6 div p),
    doc: "The element of the title (`h3` by default)."

  attr :surface, :string,
    default: "panel",
    values: ~w(panel nest),
    doc:
      "The panel's background: `panel` (default: the white card of the Panelo board, with a border and `shadow-popover`) or `nest` (the nesting surface). Not with `layout=\"page\"`."

  attr :close_size, :string,
    default: "md",
    values: ~w(md lg),
    doc:
      "`lg`: the × button with 9px corners and an 18px icon (default: `rounded-md`, 16px icon)."

  attr :icon, :string, default: nil, doc: "An icon tile before the title (needs `title`)."

  attr :icon_tone, :string,
    default: "neutral",
    values: ~w(neutral accent success error warning info lime violet)

  attr :icon_style, :string,
    default: "circle",
    values: ~w(circle tile),
    doc: "`tile`: a 40px box with 12px corners and an 18px icon (default: a 36px circle)."

  attr :header_rule, :boolean,
    default: false,
    doc:
      "Opt-in: a `border-b border-line` rule under the header with `pb-3.5` (the canvas' flush drawer). Default: no rule."

  attr :avatar, :string,
    default: nil,
    doc:
      "Initials in a 40px square with 10px corners before the title, as an alternative to `icon` (`icon` wins when both are given)."

  attr :footer_align, :string,
    default: "end",
    values: ~w(end between actions),
    doc:
      "`between`: the first child of the footer goes to the left, the others to the right (\"Cancel\" left, \"Save\" right). " <>
        "`actions`: every `[data-part=button]` child 40px tall with 10px corners, in one line (they shrink, the text ends in an ellipsis " <>
        "when it is in a `<span>`); the child with `data-role=\"danger\"` goes to the left, the others to the right. Default `end`."

  attr :footer_tone, :string,
    default: "tray",
    values: ~w(tray body),
    doc:
      "`body`: the footer without the `bg-tray` band, on the background of the body. Default `tray`."

  attr :class, :any, default: nil, doc: "Merged into the sliding frame."
  attr :panel_class, :any, default: nil
  attr :body_class, :any, default: nil

  attr :inline, :boolean,
    default: false,
    doc: "Static preview: in the page flow, always open, no hook."

  attr :portal, :any,
    default: false,
    doc:
      "Opt-in: `true` teleports the drawer to `body` (`<.portal>`), a string is the CSS selector of the target. " <>
        "Use it when the drawer sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it). " <>
        "Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline`. Default `false`: the HTML is unchanged."

  attr :rest, :global

  slot :actions
  slot :back

  slot :title,
    doc:
      "The sheet's title (the `title=\"...\"` attribute, a plain string, does the same); draws the header."

  slot :footer do
    attr :class, :any
  end

  slot :subheader,
    doc:
      "A fixed area between the header and the body (tabs, a filter): it does not scroll, has the side padding of the body " <>
        "and no vertical padding. Makes a bare drawer a sheet. See \"Fixed area under the header\"." do
    attr :class, :any
  end

  slot :header do
    attr :class, :any
    attr :style, :string
  end

  slot :inner_block, required: true

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def drawer(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, close_label: "common.close")

    # `title` is a slot, and the string form is a global HTML attribute
    {text, slot, rest} = Support.split_title(assigns)
    named? = Map.get(rest, :"aria-label") != nil
    titled? = text != nil or slot != []

    # With a `<:header>` (no title element) the sheet is named by the header; an `aria-label` in `rest`
    # names it instead, and goes to the panel, not to the backdrop that carries `rest`.
    # The same without a title: the label is for the panel.
    {aria_label, rest} =
      if assigns.layout != "page" and (assigns.header != [] or not titled?),
        do: Map.pop(rest, :"aria-label"),
        else: {nil, rest}

    labelled? = titled? or (assigns.header != [] and not named?)
    # nothing names the dialog: a generic name (see `Support.default_name/1`)
    aria_label =
      aria_label || if(labelled? or named?, do: nil, else: Support.default_name(assigns.locale))

    assigns
    |> assign(:rest, rest)
    |> assign(:title_text, text)
    |> assign(:title, slot)
    |> assign(:titled?, titled?)
    |> assign(:labelled?, labelled?)
    |> assign(:aria_label, aria_label)
    |> Support.with_portal(&render_drawer(&1, changed0), !assigns.inline)
  end

  attr :id, :string, required: true
  attr :title, :list, default: []
  attr :text, :string, default: nil
  attr :description, :string, default: nil
  attr :description_short, :string, default: nil
  attr :h_class, :string, default: nil
  attr :p_class, :string, default: nil
  attr :tag, :string, default: "h3"

  defp title_content(assigns) do
    ~H"""
    <div data-part="drawer-heading">
      <h3 :if={@tag == "h3"} id={@id} data-part="drawer-title" class={@h_class}>
        {if @title != [], do: render_slot(@title), else: @text}
      </h3>
      <.dynamic_tag
        :if={@tag != "h3"}
        tag_name={@tag}
        id={@id}
        data-part="drawer-title"
        class={@h_class}
      >
        {if @title != [], do: render_slot(@title), else: @text}
      </.dynamic_tag>
      <.description_p
        :if={@description}
        class={@p_class}
        description={@description}
        short={@description_short}
      />
    </div>
    """
  end

  # the description: the short text under 640px and the full one from there up; without a short one, the text alone
  attr :description, :string, required: true
  attr :short, :string, default: nil
  attr :class, :string, default: nil

  defp description_p(%{short: short} = assigns) when is_binary(short) do
    ~H"""
    <p data-part="drawer-description" class={@class}>{both_texts(assigns)}</p>
    """
  end

  defp description_p(assigns) do
    ~H"""
    <p data-part="drawer-description" class={@class}>{@description}</p>
    """
  end

  # one line, so the markup has no whitespace between the two spans
  defp both_texts(assigns),
    do:
      ~H|<span class="sm:hidden">{@short}</span><span class="max-sm:hidden">{@description}</span>|

  defp drawer_radius(classes, "lg") when is_binary(classes),
    do: String.replace(classes, "rounded-lg", "rounded-[18px]")

  defp drawer_radius(classes, "lg") do
    classes
    |> List.flatten()
    |> Enum.map(
      &if(is_binary(&1), do: String.replace(&1, "rounded-lg", "rounded-[18px]"), else: &1)
    )
  end

  defp drawer_radius(classes, _radius), do: classes

  defp drawer_surface(classes, "panel") do
    classes
    |> List.flatten()
    |> Enum.map(
      &if(is_binary(&1),
        do: String.replace(&1, "bg-nest", "bg-panel"),
        else: &1
      )
    )
  end

  defp drawer_surface(classes, _surface), do: classes

  defp fixed_width?(a), do: Support.panel_width(a.width) != nil

  defp width_class(a, flush?) do
    max = if(flush?, do: "max-w-full", else: "max-w-[calc(100%-16px)]")

    cond do
      fixed_width?(a) -> ["w-(--lu-panel-w)", max]
      a.size == "auto" -> ["w-max min-w-[min(400px,calc(100%-16px))]", max]
      a.size in [nil, ""] -> "w-[500px] max-w-[80%]"
      true -> [@width_class[a.size], max]
    end
  end

  defp page_panel(a) do
    cond do
      fixed_width?(a) ->
        String.replace(
          @page_panel,
          "w-[500px] max-w-[80%]",
          "w-(--lu-panel-w) max-w-[calc(100%-24px)]"
        )

      a.size == "auto" ->
        String.replace(
          @page_panel,
          "w-[500px] max-w-[80%]",
          "w-max min-w-[min(400px,calc(100%-24px))] max-w-[calc(100%-24px)]"
        )

      true ->
        @page_panel
    end
  end

  # `layout="page"` has no hook: the panel takes the focus first, so there is always somewhere safe when the place
  # asked for is not there
  defp page_focus(id, where) when where in [nil, "", "panel"], do: JS.focus(to: "#" <> id)

  defp page_focus(id, "title") do
    title = "#" <> id <> "-title"

    id
    |> page_focus(nil)
    |> JS.set_attribute({"tabindex", "-1"}, to: title)
    |> JS.focus(to: title)
  end

  defp page_focus(id, "close"), do: page_focus(id, "[data-part=drawer-close]")
  defp page_focus(id, sel), do: id |> page_focus(nil) |> JS.focus(to: {:inner, sel})

  defp render_drawer(%{layout: "page"} = assigns, changed0) do
    assigns =
      assigns
      |> assign(:overlay_class, @overlay)
      |> assign(
        :panel_class,
        cx([drawer_radius(page_panel(assigns), assigns.radius), assigns.class])
      )
      |> assign(:rest, Support.merge_width(assigns.rest, assigns.width))
      |> assign(:header_class, @page_header)
      |> assign(
        :subheader_class,
        if(assigns.header_rule, do: @page_subheader_rule, else: @page_subheader)
      )
      |> assign(:body_class_s, cx([@page_body, assigns.body_class]))
      |> assign(:footer_class, page_footer_class(assigns.footer_align))
      |> assign(:x_class, @x)
      |> assign(:overlay_enter, JS.transition({@fade, "opacity-0", "opacity-100"}, time: 220))
      |> assign(
        :overlay_leave,
        JS.hide(transition: {@fade, "opacity-100", "opacity-0"}, time: 220)
      )
      |> assign(
        :enter,
        JS.transition(page_focus(assigns.id, assigns.initial_focus), {@slide_in, @off, @on},
          time: 420
        )
      )
      |> assign(:leave, JS.hide(transition: {@slide, @on, @off}, time: 320))

    # A new title or body must not send the classes again (`rest` goes first: it only counts as
    # changed when the caller changed it or the width did, not because the title was taken out).
    assigns =
      settle(assigns, changed0,
        rest: [:width],
        title: [],
        title_text: [:rest, :title],
        titled?: [:title_text, :title],
        overlay_class: [],
        panel_class: [:size, :width, :radius, :class],
        header_class: [],
        subheader_class: [:header_rule],
        body_class_s: [:body_class],
        footer_class: [:footer_align],
        x_class: [],
        overlay_enter: [],
        overlay_leave: [],
        enter: [:id, :initial_focus],
        leave: []
      )

    ~H"""
    <div
      :if={@open}
      data-part="drawer-overlay"
      class={@overlay_class}
      phx-mounted={@overlay_enter}
      phx-remove={@overlay_leave}
      phx-click={@on_close}
      phx-target={@target}
    >
    </div>
    <aside
      :if={@open}
      id={@id}
      data-part="drawer"
      data-surface="nest"
      class={@panel_class}
      phx-mounted={@enter}
      phx-remove={@leave}
      role="dialog"
      aria-modal="true"
      aria-labelledby={@labelled? && @id <> "-title"}
      aria-label={@aria_label}
      tabindex="-1"
      phx-window-keydown={@on_close}
      phx-key="Escape"
      phx-target={@target}
      {@rest}
    >
      <header id={@header != [] && @id <> "-title"} data-part="drawer-header" class={@header_class}>
        <%= if @header == [] do %>
          <.title_content
            id={@id <> "-title"}
            title={@title}
            text={@title_text}
            description={@description}
            description_short={@description_short}
            tag={@title_tag}
          />
        <% else %>
          {render_slot(@header)}
        <% end %>
        <button
          :if={@close_button}
          data-part="drawer-close"
          type="button"
          class={@x_class}
          aria-label={@close_label}
          phx-click={@on_close}
          phx-target={@target}
        >
          <.icon name="x" />
        </button>
      </header>
      <div
        :for={s <- @subheader}
        data-part="drawer-subheader"
        class={cx([@subheader_class, s[:class]])}
      >
        {render_slot(s)}
      </div>
      <div data-part="drawer-body" class={@body_class_s}>{render_slot(@inner_block)}</div>
      <footer :for={f <- @footer} data-part="drawer-footer" class={@footer_class}>
        {render_slot(f)}
      </footer>
    </aside>
    """
  end

  defp render_drawer(assigns, changed0) do
    side = if assigns.placement in [nil, ""], do: assigns.side, else: assigns.placement
    bottom? = side == "bottom"
    flush? = assigns.variant == "flush"

    sheet? =
      assigns.titled? or assigns.header != [] or assigns.footer != [] or assigns.floating or
        assigns.variant not in [nil, ""] or assigns.back != [] or assigns.actions != [] or
        assigns.subheader != []

    panel_class =
      cond do
        bottom? ->
          [@sheet, !assigns.inline && "h-[78%]"]

        true ->
          [
            @panel,
            @position[{side, flush?}],
            width_class(assigns, flush?)
          ]
      end

    cfg =
      if assigns.inline,
        do: %{},
        else:
          Support.cfg("drawer",
            open: Support.flag(assigns.open),
            overlay: Support.flag(assigns.overlay),
            "prevent-close": Support.flag(assigns.prevent_close),
            "lock-scroll": Support.flag(assigns.lock_scroll),
            "initial-focus": assigns.initial_focus,
            "on-open": Support.handler(assigns.on_open),
            "on-close": Support.handler(assigns.on_close),
            target: assigns.target
          )

    # ARIA is always rendered (also in the inline preview); only the modal behavior differs.
    panel_attrs = %{
      "role" => "dialog",
      "aria-modal" => if(!assigns.inline, do: "true"),
      "aria-labelledby" => if(assigns.labelled?, do: assigns.id <> "-title"),
      "aria-label" => assigns.aria_label,
      "tabindex" => if(!assigns.inline, do: "-1")
    }

    assigns =
      assigns
      |> assign(:side, side)
      |> assign(
        :root_class,
        cx([
          if(assigns.inline, do: @scrim_inline, else: @scrim_hooked),
          !assigns.inline &&
            if(assigns.overlay, do: "bg-overlay", else: "pointer-events-none bg-transparent")
        ])
      )
      |> assign(:state, if(assigns.open, do: "open", else: "closed"))
      |> assign(
        :panel_class_s,
        cx([
          drawer_surface(drawer_radius(panel_class, assigns.radius), assigns.surface),
          !assigns.overlay && !assigns.inline && "pointer-events-auto",
          assigns.class,
          assigns.panel_class
        ])
      )
      |> assign(:panel_attrs, panel_attrs)
      |> assign(:panel_style, Support.panel_style(assigns.width, nil))
      |> assign(:cfg, cfg)
      |> assign(:hook, if(assigns.inline, do: nil, else: "LedgerUI.Overlay"))
      |> assign(:bottom?, bottom?)
      |> assign(:sheet?, sheet?)
      |> assign(
        :header?,
        assigns.titled? or assigns.header != [] or assigns.back != [] or
          assigns.actions != []
      )
      |> assign(:header_slot, List.first(assigns.header))
      |> assign(:subheader_class, if(assigns.header_rule, do: @subheader_rule, else: @subheader))
      |> assign(:title_class, @title)
      |> assign(:desc_class, @desc)
      |> assign(:body_class_s, cx([@body, assigns.body_class]))
      |> assign(:icon_tone_s, @tones[assigns.icon_tone])
      |> assign(:nest, if(assigns.surface == "nest", do: "nest"))

    assigns =
      settle(assigns, changed0,
        icon_tone_s: [:icon_tone],
        nest: [:surface],
        rest: [:header, :layout],
        title: [],
        title_text: [:rest, :title],
        titled?: [:title_text, :title],
        labelled?: [:rest, :title, :header],
        aria_label: [:rest, :title, :header, :layout, :locale],
        side: [:placement],
        root_class: [:inline, :overlay],
        state: [:open],
        panel_class_s: [
          :side,
          :variant,
          :inline,
          :width,
          :size,
          :overlay,
          :radius,
          :surface,
          :class,
          :panel_class
        ],
        panel_attrs: [:inline, :labelled?, :aria_label, :id],
        panel_style: [:width],
        cfg: [
          :inline,
          :open,
          :overlay,
          :prevent_close,
          :lock_scroll,
          :initial_focus,
          :on_open,
          :on_close,
          :target
        ],
        hook: [:inline],
        bottom?: [:side],
        sheet?: [:titled?, :header, :footer, :floating, :variant, :back, :actions, :subheader],
        header?: [:titled?, :header, :back, :actions],
        header_slot: [:header],
        subheader_class: [:header_rule],
        title_class: [],
        desc_class: [],
        body_class_s: [:body_class]
      )

    ~H"""
    <div
      id={@id}
      data-part="drawer-overlay"
      class={@root_class}
      phx-hook={@hook}
      data-lu-overlay={!@inline && ""}
      data-state={!@inline && @state}
      {@cfg}
      {@rest}
    >
      <div
        data-part="drawer"
        data-surface={@nest}
        data-lu-side={@side}
        class={@panel_class_s}
        {@panel_style}
        {@panel_attrs}
      >
        <div
          :if={@bottom?}
          data-part="drawer-grab"
          class="mx-auto mt-2 mb-0.5 h-1 w-10 rounded-[2px] bg-line-strong"
        >
        </div>
        <.sheet_header
          :if={@header?}
          id={@id <> "-title"}
          id_on_root={@header != []}
          drawer={@id}
          title={@title_text}
          title_tag={@title_tag}
          description={@description}
          description_short={@description_short}
          close_button={@close_button}
          close_label={@close_label}
          close_size={@close_size}
          icon={@icon}
          icon_tone={@icon_tone_s}
          icon_style={@icon_style}
          header_rule={@header_rule and @subheader == []}
          avatar={@avatar}
          class={@header_slot && @header_slot[:class]}
          style={@header_slot && @header_slot[:style]}
        >
          <:back :if={@back != []}>{render_slot(@back)}</:back>
          <:actions :if={@actions != []}>{render_slot(@actions)}</:actions>
          <:content :if={@header != []}>{render_slot(@header)}</:content>
          <:content :if={@header == [] and @title != []}>
            <.title_content
              id={@id <> "-title"}
              title={@title}
              description={@description}
              description_short={@description_short}
              h_class={@title_class}
              p_class={@desc_class}
              tag={@title_tag}
            />
          </:content>
        </.sheet_header>
        <div
          :for={s <- @subheader}
          :if={@sheet?}
          data-part="drawer-subheader"
          class={cx([@subheader_class, s[:class]])}
        >
          {render_slot(s)}
        </div>
        <.sheet_body :if={@sheet?} class={@body_class}>{render_slot(@inner_block)}</.sheet_body>
        <%= if !@sheet? do %>
          {render_slot(@inner_block)}
        <% end %>
        <.sheet_footer :for={f <- @footer} class={f[:class]} align={@footer_align} tone={@footer_tone}>
          {render_slot(f)}
        </.sheet_footer>
      </div>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :open, :boolean, default: false

  attr :layout, :string,
    default: nil,
    values: [nil, "", "page"],
    doc:
      "`page`: the canvas-v2 sheet (a dim overlay + an `aside` panel with `header`, `.bd`, `footer`), shown only while `open` and closed by `on_close` (a LiveView event or `%JS{}`)."

  attr :side, :string, default: "left", values: ["left", "right"]

  attr :placement, :string,
    default: "bottom",
    values: [nil, "", "left", "right", "bottom"],
    doc: "The same as `side`, which it overrides when given."

  attr :size, :string,
    default: nil,
    values: [nil, "", "auto", "sm", "md", "lg", "wide", "xl"],
    doc:
      "`auto`: the panel takes the width of its content (at least the `sm` width, at most the screen minus the margin)."

  attr :width, :any,
    default: nil,
    doc:
      "A width: an integer (px) or a CSS value (`\"56rem\"`), limited to the screen; wins over `size`. Ignored when not a CSS value."

  attr :variant, :string, default: nil, values: [nil, "", "float", "flush"]
  attr :description, :string, default: nil

  attr :description_short, :string,
    default: nil,
    doc:
      "The description under 640px (`sm:hidden`); `description` then shows from 640px up. Without it the description is the same at every width."

  attr :close_button, :boolean, default: true
  attr :close_label, :string, default: nil

  attr :floating, :boolean,
    default: false,
    doc:
      "A sheet that floats with margins around it, the look of `variant=\"float\"`; makes a bare drawer a sheet."

  attr :overlay, :boolean, default: true
  attr :lock_scroll, :boolean, default: false
  attr :prevent_close, :boolean, default: false

  attr :initial_focus, :string,
    default: nil,
    doc:
      "Where the focus starts: `\"title\"`, `\"close\"`, `\"panel\"` or a CSS selector inside the panel (`\"#order-note\"`). Default: see \"Initial focus\"."

  attr :on_open, :any, default: nil
  attr :on_close, :any, default: nil
  attr :target, :any, default: nil

  attr :radius, :string,
    default: "default",
    values: ~w(default lg),
    doc:
      "The corners of a floating panel, a sheet and the `page` layout: `lg` is 18px (default 16px)."

  attr :title_tag, :string,
    default: "h3",
    values: ~w(h1 h2 h3 h4 h5 h6 div p),
    doc: "The element of the title (`h3` by default)."

  attr :surface, :string,
    default: "panel",
    values: ~w(panel nest),
    doc:
      "The panel's background: `panel` (default: the white card of the Panelo board, with a border and `shadow-popover`) or `nest` (the nesting surface). Not with `layout=\"page\"`."

  attr :close_size, :string,
    default: "md",
    values: ~w(md lg),
    doc:
      "`lg`: the × button with 9px corners and an 18px icon (default: `rounded-md`, 16px icon)."

  attr :icon, :string, default: nil, doc: "An icon tile before the title (needs `title`)."

  attr :icon_tone, :string,
    default: "neutral",
    values: ~w(neutral accent success error warning info lime violet)

  attr :icon_style, :string,
    default: "circle",
    values: ~w(circle tile),
    doc: "`tile`: a 40px box with 12px corners and an 18px icon (default: a 36px circle)."

  attr :header_rule, :boolean,
    default: false,
    doc:
      "Opt-in: a `border-b border-line` rule under the header with `pb-3.5` (the canvas' flush drawer). Default: no rule."

  attr :avatar, :string,
    default: nil,
    doc:
      "Initials in a 40px square with 10px corners before the title, as an alternative to `icon` (`icon` wins when both are given)."

  attr :footer_align, :string,
    default: "end",
    values: ~w(end between actions),
    doc:
      "`between`: the first child of the footer goes to the left, the others to the right (\"Cancel\" left, \"Save\" right). " <>
        "`actions`: every `[data-part=button]` child 40px tall with 10px corners, in one line (they shrink, the text ends in an ellipsis " <>
        "when it is in a `<span>`); the child with `data-role=\"danger\"` goes to the left, the others to the right. Default `end`."

  attr :footer_tone, :string,
    default: "tray",
    values: ~w(tray body),
    doc:
      "`body`: the footer without the `bg-tray` band, on the background of the body. Default `tray`."

  attr :class, :any, default: nil, doc: "Merged into the sliding frame."
  attr :panel_class, :any, default: nil
  attr :body_class, :any, default: nil

  attr :inline, :boolean,
    default: false,
    doc: "Static preview: in the page flow, always open, no hook."

  attr :portal, :any,
    default: false,
    doc:
      "Opt-in: `true` teleports the drawer to `body` (`<.portal>`), a string is the CSS selector of the target. " <>
        "Use it when the drawer sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it). " <>
        "Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline`. Default `false`: the HTML is unchanged."

  attr :rest, :global
  slot :actions
  slot :back

  slot :title,
    doc:
      "The sheet's title (the `title=\"...\"` attribute, a plain string, does the same); draws the header."

  slot :footer do
    attr :class, :any
  end

  slot :subheader,
    doc:
      "A fixed area between the header and the body (tabs, a filter): it does not scroll, has the side padding of the body " <>
        "and no vertical padding. Makes a bare drawer a sheet. See \"Fixed area under the header\"." do
    attr :class, :any
  end

  slot :header do
    attr :class, :any
    attr :style, :string
  end

  slot :inner_block, required: true
  @doc "Same as `drawer/1` (same attributes and slots), under the name the design vitrine uses."
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def sheet(assigns), do: drawer(assigns)

  attr :id, :string, default: nil, doc: "The id of the title, for the drawer's `aria-labelledby`."

  attr :id_on_root, :boolean,
    default: false,
    doc:
      "Puts `id` on the header itself instead of on the title (a `:content` that has no title element of its own)."

  attr :drawer, :string,
    default: nil,
    doc: "The id of the drawer the close button closes; the closest one when not given."

  attr :title, :string, default: nil
  attr :description, :string, default: nil
  attr :description_short, :string, default: nil, doc: "The description under 640px."
  attr :close_button, :boolean, default: true
  attr :close_label, :string, default: nil
  attr :close_size, :string, default: "md", values: ~w(md lg)
  attr :icon, :string, default: nil
  attr :icon_tone, :string, default: "neutral"
  attr :icon_style, :string, default: "circle", values: ~w(circle tile)
  attr :title_tag, :string, default: "h3", values: ~w(h1 h2 h3 h4 h5 h6 div p)

  attr :header_rule, :boolean,
    default: false,
    doc: "A `border-b border-line` rule under the header."

  attr :avatar, :string,
    default: nil,
    doc: "Initials in a 40px square (10px corners); `icon` wins."

  attr :class, :any, default: nil
  attr :style, :string, default: nil
  attr :rest, :global

  slot :actions
  slot :back
  slot :content

  @doc """
  The header of a sheet: title and description (or `:content`), a back arrow, buttons and the close ×.
  """
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def sheet_header(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, close_label: "common.close")

    close =
      if assigns.drawer,
        do: LedgerUI.close(assigns.drawer),
        else: JS.remove_class("open", to: {:closest, "[data-lu-overlay]"})

    assigns =
      assigns
      |> assign(:close_js, close)
      |> assign(:header_class, if(assigns.header_rule, do: @header_rule, else: @header))
      |> assign(:title_class, @title)
      |> assign(:desc_class, @desc)
      |> assign(:x_class, if(assigns.close_size == "lg", do: @x_lg, else: @x))
      |> assign(:x_icon, if(assigns.close_size == "lg", do: "base", else: "md"))
      |> assign(:icon_attrs, if(assigns.icon_style == "tile", do: @tile, else: []))
      |> assign(:avatar_class, @avatar_class)
      |> assign(:h3?, assigns.title_tag == "h3")

    assigns =
      settle(assigns, changed0,
        h3?: [:title_tag],
        close_js: [:drawer],
        header_class: [:header_rule],
        title_class: [],
        desc_class: [],
        x_class: [:close_size],
        x_icon: [:close_size],
        icon_attrs: [:icon_style],
        avatar_class: []
      )

    ~H"""
    <div
      id={@id_on_root && @id}
      data-part="drawer-header"
      class={cx([@header_class, @class])}
      {Support.st(@style)}
      {@rest}
    >
      {render_slot(@back)}
      <.icon :if={@icon} name={@icon} boxed tone={@icon_tone} {@icon_attrs} />
      <Avatar.avatar
        :if={@avatar && !@icon}
        initials={@avatar}
        shape="square"
        size="40"
        class={@avatar_class}
      />
      <%= if @content == [] do %>
        <div data-part="drawer-heading">
          <h3 :if={@h3?} id={@id} data-part="drawer-title" class={@title_class}>{@title}</h3>
          <.dynamic_tag
            :if={!@h3?}
            tag_name={@title_tag}
            id={@id}
            data-part="drawer-title"
            class={@title_class}
          >
            {@title}
          </.dynamic_tag>
          <.description_p
            :if={@description}
            class={@desc_class}
            description={@description}
            short={@description_short}
          />
        </div>
      <% else %>
        {render_slot(@content)}
      <% end %>
      {render_slot(@actions)}
      <button
        :if={@close_button}
        data-part="drawer-close"
        aria-label={@close_label}
        class={@x_class}
        type="button"
        phx-click={@close_js}
      >
        <.icon name="x" size={@x_icon} />
      </button>
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The scrolling body of a sheet: it takes the height the header and the footer leave."
  def sheet_body(assigns) do
    changed0 = assigns.__changed__
    assigns = settle(assign(assigns, :body_class, @body), changed0, body_class: [])

    ~H"""
    <div data-part="drawer-body" class={cx([@body_class, @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :align, :string,
    default: "end",
    values: ~w(end between actions),
    doc:
      "`between`: the first child to the left, the others to the right. `actions`: the buttons 40px tall with 10px corners in one line, " <>
        "the one with `data-role=\"danger\"` to the left (see `footer_align` of `drawer/1`)."

  attr :tone, :string,
    default: "tray",
    values: ~w(tray body),
    doc: "`body`: no `bg-tray` band (the background of the body)."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The footer of a sheet: the buttons, aligned to the end on a tinted bar (`tone=\"body\"` drops the tint, `align=\"between\"` puts the first button on the left)."
  def sheet_footer(assigns) do
    changed0 = assigns.__changed__

    assigns =
      settle(assign(assigns, :footer_class, footer_class(assigns.tone, assigns.align)), changed0,
        footer_class: [:tone, :align]
      )

    ~H"""
    <div data-part="drawer-footer" class={cx([@footer_class, @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp page_footer_class("actions"), do: cx([@page_footer_actions, @footer_actions_kids])
  defp page_footer_class(_), do: @page_footer

  defp footer_class(tone, "actions"),
    do:
      cx([
        if(tone == "body", do: @footer_actions_body, else: @footer_actions),
        @footer_actions_kids
      ])

  defp footer_class(tone, align),
    do:
      cx([
        if(tone == "body", do: @footer_body, else: @footer),
        align == "between" && @footer_between,
        @footer_midone
      ])
end
