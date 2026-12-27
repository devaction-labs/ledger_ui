defmodule LedgerUI.Components.Alert do
  @moduledoc """
  Persistent inline notice with colour, variant, shape, accent stripe, actions and a close button.
  Styled only with Tailwind utilities (the colour enters as `--c`/`--c-on`/`--c-soft`/`--c-ink`, see
  `LedgerUI.Color`).

      <.alert color="warning" variant="soft" title="Certificate expires in 12 days"
              description="Renew it to keep issuing.">
        <:icon><.icon name="alert" /></:icon>
        <:action><.button color="warning" variant="soft" size="xs">Renew</.button></:action>
      </.alert>

      <.alert id="saved" color="success" dismissible on_dismiss="hide_notice">Changes saved.</.alert>

  `layout="banner"` makes it a full-width strip (no radius, `border-b` only):

      <.alert layout="banner" color="warning" variant="soft">Maintenance tonight at 22:00.</.alert>

  `variant="canvas"` (the default) is the white panel with `color="neutral"` and is tinted by the
  tone with any other colour (`bg-(--c-soft)`, a 28% border, 30% for primary and warning, icon in
  the tone, title in ink), as the board's `.lu-alert.pos/.neg/.warn/.info/.acc`. `color="dark"` is
  the inverted box (`bg-(--c) text-(--c-on)`, readable in both themes). The midone skin is unchanged.

  `loop` plays the canvas loop of the alert entering (`mo-alin`, CSS only).

  `title` is the bold line and `description` the line under it; any other content goes in the
  inner block (a `<b>` inside it is bold too). With a `title` or `description` the inner block is
  rendered inside the text column, below them and across its whole width (a long text, a list or
  a row of buttons), in the same quiet ink as the description on the tinted variants. Without
  them the inner block is the alert's text itself. Controls go in `:action`, on the right. The close button hides the alert in the browser (no
  round trip) and, with `on_dismiss`, tells the server (`%{"id" => id}`). `dismiss_alert/1` does the
  same for a button placed by hand: `<button phx-click={dismiss_alert()}>Later</button>`.
  """
  use LedgerUI.Component

  @colors ~w(neutral primary secondary info success warning error dark) ++
            LedgerUI.Midone.extra_colors()
  @variants ~w(canvas solid outline soft bordered ghost)

  # one utility per property: the variant decides background, text and border colour
  @variant_cls %{
    "canvas" => "border-line bg-panel text-ink [&>svg]:text-(--c-ink)",
    "solid" => "border-transparent bg-(--c) text-(--c-on)",
    "outline" => "border-[color-mix(in_oklab,var(--c)_55%,transparent)] text-(--c-ink)",
    "soft" => "border-transparent bg-(--c-soft) text-(--c-ink)",
    "bordered" =>
      "border-[color-mix(in_oklab,var(--c)_35%,transparent)] bg-(--c-soft) text-(--c-ink)",
    "ghost" => "border-transparent bg-transparent text-(--c-ink)"
  }

  # Midone skin: the template's alert is a box in the button's colours and looks (`LedgerUI.Midone`):
  # `solid` = filled, `outline`, `soft` = flat, `ghost` = text; `canvas` (the default) is the template's
  # ghost-colour filled box (panel, ink, relief). The close button floats on the corner.
  @midone_box "midone:relative midone:border-0 midone:has-[>[data-part=alert-close]]:pe-14"
  @midone_round "midone:rounded-(--lu-radius-lg) midone:px-5 midone:py-4"

  @midone_close "midone:absolute midone:end-3 midone:top-3 midone:flex midone:size-7 midone:items-center midone:justify-center midone:rounded-sm midone:p-0 " <>
                  "midone:hover:bg-current/10 midone:hover:opacity-100 midone:focus-visible:ring-3 midone:focus-visible:ring-current/20"

  # the lines under the title keep the colour of the box (80%), not the quiet ink
  @midone_text "midone:gap-1 midone:[&>:not([data-part=alert-title])]:text-inherit midone:[&>:not([data-part=alert-title])]:opacity-80"

  # the line under the title is a quieter ink on the tinted variants (and on a toned `canvas`)
  @quiet ~w(outline soft bordered)

  @accent %{
    nil => nil,
    "" => "shadow-[inset_0_3px_0_var(--c)]",
    true => "shadow-[inset_0_3px_0_var(--c)]",
    "top" => "shadow-[inset_0_3px_0_var(--c)]",
    "left" => "shadow-[inset_3px_0_0_var(--c)]",
    "right" => "shadow-[inset_-3px_0_0_var(--c)]"
  }

  # `border-0` of the preflight is undone by the native 1px 6px of the original button
  @close "relative before:absolute before:-inset-1 before:content-[''] cursor-pointer border-0 bg-transparent px-1.5 py-px text-inherit opacity-70 transition-[opacity,background-color] duration-150 #{@midone_close}"

  attr :id, :string, default: nil
  attr :color, :string, default: "neutral", values: [nil | @colors]
  attr :variant, :string, default: "canvas", values: [nil | @variants]

  attr :shape, :string,
    default: "rounded",
    values: ~w(rounded pill canvas),
    doc:
      "`canvas` is the `.lu-alert` of the canvas: 14px corners (`rounded` is 16px, the default)."

  attr :size, :string,
    default: "md",
    values: ~w(md sm),
    doc:
      "`sm` is the one-line strip (drawers): 12.5px text, `py-2 px-3`, 12px corners, centered icon. " <>
        "The `banner` layout ignores it."

  attr :layout, :string,
    default: "box",
    values: ~w(box banner),
    doc:
      "`banner` is a full-width strip: no radius, only a bottom border (`shape` is ignored). Put it at the top of a page or a card."

  attr :accent, :any,
    default: nil,
    values: [nil, "", true, "top", "left", "right"],
    doc: "The colored stripe: `top` (or just `accent`), `left`, `right`."

  attr :description, :string,
    default: nil,
    doc: "The line under the title (`title=\"...\"`)."

  attr :title_tag, :string,
    default: "b",
    values: ~w(b strong span div p h2 h3 h4),
    doc: "The element of the title line (`b`; any other one is semibold too)."

  attr :body_tag, :string,
    default: "div",
    values: ~w(div span p),
    doc: "The element that wraps the body (the default slot) next to a title or description."

  attr :dismissible, :boolean, default: false
  attr :on_dismiss, :any, default: nil, doc: "Event name or `%JS{}` run when the alert is closed."
  attr :target, :any, default: nil, doc: "`phx-target` of `on_dismiss`."
  attr :close_label, :string, default: nil
  attr :open, :boolean, default: true

  attr :loop, :boolean,
    default: false,
    doc: "The canvas loop (`mo-alin`): the alert slides in, stays, leaves, forever (demos)."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :action, doc: "Controls after the content."

  slot :icon, doc: "Icon before the content." do
    attr :boxed, :boolean
  end

  slot :inner_block

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def alert(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, close_label: "common.close")

    # `title` is a global HTML attribute, so it arrives in `rest`: here it is the bold line
    {title, rest} = Map.pop(assigns.rest, :title)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:title_text, title)
      |> assign(
        :classes,
        cx([
          "flex gap-3",
          if(assigns.size == "sm" and assigns.layout != "banner",
            do: "text-[12.5px] leading-[18px]",
            else: "text-sm leading-5"
          ),
          "[&_b]:font-semibold midone:[&_b]:font-medium",
          shape_cls(assigns.layout, assigns.shape, assigns.size),
          assigns.color && LedgerUI.Midone.color_vars(assigns.color),
          assigns.variant && variant_cls(assigns.variant, assigns.color),
          @midone_box,
          midone_look(assigns),
          !assigns.variant && "border-transparent",
          assigns.color && @accent[assigns.accent],
          assigns.loop &&
            "animate-[mo-alin_6s_cubic-bezier(.2,.8,.2,1)_infinite] motion-reduce:animate-none"
        ])
      )
      |> assign(:quiet?, quiet?(assigns.variant, assigns.color))
      |> assign(:attrs, Map.put_new(rest, :role, "alert"))
      |> assign(:close_cls, @close)
      |> assign(:midone_text, @midone_text)
      |> assign(:dismiss_js, dismiss_js(assigns))

    # A new title, description or body must not send the classes again (`rest` is listed first:
    # it only counts as changed when the caller changed it, not because the title was taken out).
    assigns =
      settle(assigns, changed0,
        rest: [],
        title_text: [:rest],
        classes: [:layout, :shape, :size, :color, :variant, :accent, :loop],
        quiet?: [:variant, :color],
        attrs: [:rest],
        close_cls: [],
        midone_text: [],
        dismiss_js: [:dismissible, :on_dismiss, :id, :target]
      )

    # with a title/description the inner block goes inside the text column (nil when it is blank,
    # e.g. only `:action` slots); without them it is the alert's text, rendered as a sibling
    assigns = assign_body(assigns)

    ~H"""
    <div id={@id} data-part="alert" class={[@classes, @class]} hidden={!@open} {@attrs}>
      <%= for icon <- @icon do %>
        <span
          :if={icon[:boxed]}
          data-part="alert-icon"
          class="inline-grid size-8 flex-none place-items-center rounded-md bg-sunken text-ink-2"
        >{render_slot(icon)}</span>
        <%= if !icon[:boxed] do %>
          {render_slot(icon)}
        <% end %>
      <% end %>
      <div
        :if={@title_text || @description}
        data-part="alert-text"
        class={["flex min-w-0 flex-1 flex-col gap-0.5", @midone_text]}
      >
        <b :if={@title_text && @title_tag == "b"} data-part="alert-title">{@title_text}</b><.dynamic_tag
          :if={@title_text && @title_tag != "b"}
          tag_name={@title_tag}
          data-part="alert-title"
          class="font-semibold midone:font-medium"
        >
          {@title_text}
        </.dynamic_tag><span
          :if={@description}
          data-part="alert-description"
          class={@quiet? && "text-ink-2"}
        >{@description}</span><div
          :if={@body && @body_tag == "div"}
          data-part="alert-body"
          class={@quiet? && "text-ink-2"}
        >
          {@body}
        </div><.dynamic_tag
          :if={@body && @body_tag != "div"}
          tag_name={@body_tag}
          data-part="alert-body"
          class={@quiet? && "text-ink-2"}
        >
          {@body}
        </.dynamic_tag>
      </div>
      {@bare_body}
      {render_slot(@action)}
      <button
        :if={@dismissible}
        type="button"
        data-part="alert-close"
        class={@close_cls}
        aria-label={@close_label}
        phx-click={@dismiss_js}
      >
        <.icon name="x" size="md" />
      </button>
    </div>
    """
  end

  # `canvas` is the white panel for `neutral`/nil; with a tone it is tinted like the board's
  # `.lu-alert.acc/.pos/.neg/.warn/.info`: soft background, 28% border (30% for primary and warning),
  # icon in the tone, title in ink. `dark` is the inverted box (`--c`/`--c-on`, which flip with the theme: 18:1 in light, 16:1 in dark).
  defp variant_cls("canvas", color) do
    case LedgerUI.Color.resolve(color) do
      c when c in [nil, "neutral"] ->
        @variant_cls["canvas"]

      "dark" ->
        "border-transparent bg-(--c) text-(--c-on) [&>svg]:text-(--c-on)"

      c ->
        "#{canvas_border(c)} bg-(--c-soft) text-ink [&>svg]:text-(--c-ink)"
    end
  end

  defp variant_cls(variant, _color), do: @variant_cls[variant]

  defp canvas_border(c) when c in ["primary", "warning"],
    do: "border-[color-mix(in_oklab,var(--c)_30%,transparent)]"

  defp canvas_border(_), do: "border-[color-mix(in_oklab,var(--c)_28%,transparent)]"

  # the lines under the title are quieter on the tinted variants, canvas included when it has a tone
  defp quiet?("canvas", color), do: LedgerUI.Color.resolve(color) not in [nil, "neutral", "dark"]
  defp quiet?(variant, _color), do: variant in @quiet

  defp midone_look(%{variant: nil}), do: nil

  defp midone_look(%{variant: variant, color: color} = a) do
    {color, variant} = if(variant == "canvas", do: {"ghost", "solid"}, else: {color, variant})
    look = LedgerUI.Midone.look(color, variant)

    look &&
      [
        LedgerUI.Midone.vars(color),
        look,
        a.layout != "banner" && a.shape != "pill" && @midone_round
      ]
  end

  defp shape_cls("banner", _, _),
    do: "w-full items-center rounded-none border-x-0 border-t-0 border-b px-6 py-3"

  defp shape_cls(_, "pill", "sm"), do: "items-center rounded-full border px-3 py-2"
  defp shape_cls(_, _, "sm"), do: "items-center rounded-[12px] border px-3 py-2"
  defp shape_cls(_, "pill", _), do: "items-center rounded-full border px-[18px] py-2.5"
  defp shape_cls(_, "canvas", _), do: "items-start rounded-[14px] border px-3.5 py-3"
  defp shape_cls(_, _, _), do: "items-start rounded-lg border px-3.5 py-3"

  defp assign_body(%{title_text: title, description: description} = assigns)
       when not is_nil(title) or not is_nil(description) do
    body = slot_content(assigns)
    blank? = body |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary() |> String.trim() == ""

    assigns |> assign(:body, if(!blank?, do: body)) |> assign(:bare_body, nil)
  end

  defp assign_body(assigns) do
    assigns |> assign(:body, nil) |> assign(:bare_body, slot_content(assigns))
  end

  defp slot_content(assigns), do: ~H"{render_slot(@inner_block)}"

  defp dismiss_js(%{dismissible: false}), do: nil

  defp dismiss_js(%{on_dismiss: on_dismiss, id: id, target: target}) do
    hide = dismiss_alert()

    case on_dismiss do
      nil -> hide
      %JS{} = js -> JS.concat(hide, js)
      event when is_binary(event) -> JS.push(hide, event, value: %{id: id}, target: target)
    end
  end

  @doc """
  JS command that fades out and hides the alert around the element that runs it.

      <button phx-click={dismiss_alert()}>Remind me later</button>
  """
  @spec dismiss_alert(JS.t()) :: JS.t()
  def dismiss_alert(js \\ %JS{}) do
    JS.hide(js,
      to: {:closest, "[data-part=alert]"},
      transition: {"transition-opacity duration-200", "opacity-100", "opacity-0"},
      time: 200
    )
  end
end
