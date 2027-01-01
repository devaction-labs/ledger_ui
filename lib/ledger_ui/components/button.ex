defmodule LedgerUI.Components.Button do
  @moduledoc """
  Buttons, styled only with Tailwind utilities: `button/1` (which also covers the icon-only, top bar
  (`appearance="topbar"`) and round "go" (`appearance="go"`) buttons), `button_group/1` and
  `insight_button/1`.

      <.button>Export report</.button>
      <.button color="primary" variant="soft" size="sm">Save</.button>
      <.button color="error" variant="outline" shape="pill">Delete</.button>
      <.button color="primary" variant="soft" icon="huge-sparkles" aria-label="IA" />
      <.button navigate={~p"/orders"} variant="ghost">Orders</.button>
      <.button color="primary" loading={@saving}>Saving</.button>
      <.button canvas size="sm" appearance="primary">Confirm</.button>
      <.button variant="link" size="sm">Clear all</.button>
      <.button variant="outline" icon="huge-bell" pip aria-label="Notifications" />

      <.button_group shape="pill">
        <.button variant="outline" size="sm">Day</.button>
        <.button variant="outline" size="sm">Week</.button>
      </.button_group>

      <.button canvas appearance="topbar" icon="notification-03" pip aria-label="Notifications" />
      <.button canvas appearance="go" icon="arrow-right" aria-label="Send" />

  The colour enters as four local variables (`--c`, `--c-on`, `--c-soft`, `--c-ink`, see
  `LedgerUI.Color`) and each variant only reads those: 10 colours x 9 variants without a
  combinatorics of classes. The default `color="neutral" variant="solid"` is the black button of the
  system. `color="current"` follows the text colour of the parent.

  With `href`, `navigate` or `patch` a link is rendered that looks the same. Without content and with
  `icon`, the button is icon-only (`shape="square"`); `icon` also accepts `true` (square button whose
  content is the slot, e.g. an inline SVG).

  `variant="brand"` is the brand fill, for the main action of a screen: the gradient of the tokens
  `--lu-fill-brand` / `--lu-on-fill-brand` (from `inverse` to the accent, light and dark), the one `segmented
  selected_style="brand"` and `sidebar active_style="brand"` use. `color` does not apply to it. An app changes the
  ends (`--lu-fill-brand-from`, `--lu-fill-brand-to`) or the whole fill.

  `trailing_style="circle"` (and `leading_style="circle"`) puts the icon in a circle at the end of the
  button; `justify="between"` sends it to the far side when the button is wider than its content:

      <.button variant="brand" shape="pill" class="w-full" justify="between"
        trailing_icon="arrow-up-right" trailing_style="circle">Transfer</.button>

  `loading` blocks the button (no double submit) with `disabled` (links: `aria-disabled`) plus
  `aria-busy`, hides the label keeping the width and shows a spinner on top. It is not `inert`, so the
  spinner's `role="status"` is announced. `pip` puts the notification dot on the corner.

  With `data-palette="midone"` the button is the template's: `variant` `solid` (relief and sheen, `shadow-raised`,
  pressed `shadow-pressed`), `outline`, `soft` (the flat look) and `ghost` (the text look), in the colours
  `primary`, `neutral` (secondary), `success`, `error`, `warning` (pending), `warn-2` (warning) and `ghost` (the
  panel button); sizes `sm`/`md`/`lg`/`xl`. `warn-2` and `ghost` are button colours only. The other variants and
  colours keep their look. Without the palette nothing changes.

  To change a measure pick the matching attr (`size`, `shape`): two utilities of one property in a
  class list are resolved by the stylesheet, never by their order, so `class` is for layout
  (`w-full`, `ml-auto`), not for overriding the component's own look.
  """
  use LedgerUI.Component

  # `highlight` (Aurora yellow, one per screen) lives here: the shared palette of `LedgerUI.Color` has no such colour.
  @highlight_vars "[--c:var(--lu-highlight)] [--c-on:var(--lu-highlight-ink)] [--c-soft:color-mix(in_oklab,var(--lu-highlight)_22%,transparent)] [--c-ink:var(--lu-highlight-ink)]"

  # The names of the Panelo direction: `accent` is `primary` (the blue accent) and `danger` is `error`.
  @color_aliases %{"accent" => "primary", "danger" => "error"}

  @colors LedgerUI.Color.names() ++
            ["highlight", "accent", "danger" | LedgerUI.Midone.extra_colors()]

  # Midone skin (`data-palette="midone"`): the 7 colours x 4 looks of the template's button, see
  # `LedgerUI.Midone`. The template's sizes sm/md/lg/xl only change the font (height and padding match the kit's).
  @midone_base "midone:border-0 midone:gap-2 midone:disabled:opacity-50 midone:disabled:pointer-events-none " <>
                 "midone:[&_svg]:size-3.5 midone:[&_svg]:stroke-2 midone:focus-visible:ring-3 midone:focus-visible:ring-focus-ring"

  @midone_sizes %{
    "sm" => "midone:text-xs",
    "md" => "midone:text-sm",
    "lg" => "midone:text-base",
    "xl" => "midone:text-lg"
  }

  # the focus ring keeps the shadow of the look under it
  @midone_focus %{
    "solid" => "midone:focus-visible:shadow-raised",
    "outline" => "midone:focus-visible:shadow-xs",
    "soft" => "midone:focus-visible:shadow-none",
    "ghost" => "midone:focus-visible:shadow-none"
  }

  # a variant only reads --c, --c-on, --c-soft and --c-ink
  @variants %{
    "solid" => "border-transparent bg-(--c) text-(--c-on) not-disabled:hover:brightness-108",
    "glow" =>
      "border-transparent bg-(--c) text-(--c-on) shadow-[0_6px_18px_-4px_color-mix(in_oklab,var(--c)_60%,transparent)]",
    "outline" => "border-line-strong bg-panel text-(--c-ink) hover:bg-hover",
    "soft" =>
      "border-transparent bg-(--c-soft) text-(--c-ink) hover:bg-[color-mix(in_oklab,var(--c)_18%,var(--lu-bg-panel))]",
    "bordered" =>
      "bg-(--c-soft) text-(--c-ink) border-[color-mix(in_oklab,var(--c)_35%,transparent)]",
    "flat" =>
      "border-transparent bg-[color-mix(in_oklab,var(--c)_9%,transparent)] text-(--c-ink)",
    "glass" =>
      "bg-[color-mix(in_oklab,var(--c)_14%,rgba(255,255,255,.35))] text-(--c-ink) border-white/45 backdrop-blur-[10px] shadow-[inset_0_1px_0_rgba(255,255,255,.5)]",
    "tint" =>
      "border-[color-mix(in_oklab,var(--c)_30%,transparent)] bg-[color-mix(in_oklab,var(--c-soft)_40%,transparent)] text-(--c-ink) hover:bg-(--c-soft)",
    "ghost" => "border-transparent bg-transparent text-(--c-ink) hover:bg-(--c-soft)",
    "link" => "border-transparent bg-transparent shadow-none underline-offset-2 hover:underline",
    # the hover slides the stops of the gradient (more of the accent): a brightness filter would lower the contrast
    "brand" =>
      "border-transparent bg-fill-brand text-(--c-on) inset-shadow-[0_0_0_1px_var(--lu-fill-brand-edge)] " <>
        "not-disabled:not-aria-disabled:hover:bg-[length:160%_100%]",
    "dim" =>
      "border-transparent bg-[color-mix(in_oklab,var(--c)_82%,var(--lu-bg-page))] text-(--c-on) opacity-90"
  }

  # Aurora, `neutral` colour: the default button is the inverse (plum) one, `outline` is the secondary
  # (panel + line-strong ring) and `soft` rests on the tray. Other colours keep the `--c` variants.
  @neutral_variants %{
    "solid" => "border-transparent bg-inverse text-on-inverse not-disabled:hover:brightness-108",
    "outline" => "border-line-strong bg-panel text-ink hover:bg-hover",
    "soft" => "border-transparent bg-tray text-ink hover:bg-sunken",
    "ghost" => "border-transparent bg-transparent text-ink-2 hover:bg-hover hover:text-ink",
    "link" =>
      "border-transparent bg-transparent text-muted shadow-none underline-offset-2 hover:text-ink hover:underline"
  }

  # the icon-only ghost button rests in `text-muted` (the icon buttons of a toolbar)
  @neutral_icon_ghost "border-transparent bg-transparent text-muted hover:bg-hover hover:text-ink"

  # the icon-only outline button (the Panelo icon button): panel with a `line-strong` 70% border
  @neutral_icon_outline "border-line-card/70 bg-panel text-ink transition-colors duration-150 hover:bg-hover"

  # `mono` is the black/white button of the Panelo direction: the same look as `neutral`
  @mono_colors ["neutral", "mono"]

  # height, padding, width of the square button, font and gap, radius: the Panelo scale (xs 28 r8,
  # sm 32 r8, md 36 r10, lg 40 r10; 13px/500, lg 14px; the board draws the lg button with r10)
  @sizes %{
    "xs" => {"h-7", "px-2.5", "w-7", "text-[13px] gap-1.5", "rounded-sm"},
    "sm" => {"h-8", "px-3", "w-8", "text-[13px] gap-1.5", "rounded-sm"},
    "md" => {"h-9", "px-3.5", "w-9", "text-[13px] gap-1.5", "rounded-md"},
    "lg" => {"h-10", "px-4", "w-10", "text-sm gap-1.5", "rounded-md"},
    "xl" => {"h-12", "px-[22px]", "w-12", "text-base gap-2", "rounded-lg"}
  }

  @base "relative inline-flex items-center justify-center border font-medium leading-none whitespace-nowrap no-underline " <>
          "transition-[background,box-shadow,transform,filter] duration-150 not-disabled:active:translate-y-[.5px] " <>
          "focus-visible:outline-none focus-visible:shadow-focus-control [&_svg]:size-[15px]"

  # `brand` has a fill of its own: the local colours are the ones of the token, whatever the `color`
  @brand_vars "[--c:var(--lu-fill-brand-to)] [--c-on:var(--lu-on-fill-brand)]"

  # the icon in a circle: its box and icon by button size, and the padding that leaves the same room on its three sides
  @circles %{
    "xs" => %{box: "size-5 [&>svg]:size-3!", start: "pl-[3px]", end: "pr-[3px]"},
    "sm" => %{box: "size-6 [&>svg]:size-3.5!", start: "pl-[3px]", end: "pr-[3px]"},
    "md" => %{box: "size-[26px]", start: "pl-1", end: "pr-1"},
    "lg" => %{box: "size-[30px]", start: "pl-1", end: "pr-1"},
    "xl" => %{box: "size-9 [&>svg]:size-4!", start: "pl-[5px]", end: "pr-[5px]"}
  }
  @one_side %{
    "px-2.5" => {"pl-2.5", "pr-2.5"},
    "px-3" => {"pl-3", "pr-3"},
    "px-3.5" => {"pl-3.5", "pr-3.5"},
    "px-4" => {"pl-4", "pr-4"},
    "px-[22px]" => {"pl-[22px]", "pr-[22px]"},
    "px-2" => {"pl-2", "pr-2"}
  }

  # it leaves with the label while the button loads
  @circle "grid flex-none place-items-center rounded-full [[aria-busy=true]>&]:opacity-0 [.phx-click-loading>&]:opacity-0 [.phx-submit-loading>&]:opacity-0"
  # a filled button takes a veil of its own text colour, the others a quiet box
  @circle_filled "bg-[color-mix(in_oklab,currentColor_18%,transparent)] inset-ring inset-ring-[color-mix(in_oklab,currentColor_26%,transparent)]"
  @circle_soft "bg-panel"
  @circle_plain "bg-sunken inset-ring inset-ring-line-strong"
  @circle_brand "bg-fill-brand text-on-fill-brand inset-ring inset-ring-(--lu-fill-brand-edge)"
  @circle_white "bg-white text-[#17181a]"

  @spinner_tone %{
    "brand" => "text-(--c-on)",
    "solid" => "text-(--c-on)",
    "glow" => "text-(--c-on)",
    "dim" => "text-(--c-on)"
  }

  @link_attrs ~w(href navigate patch)a

  # Automatic loading: LiveView puts `phx-click-loading` on the clicked element and
  # `phx-submit-loading` on the submit button while the server has not answered. Those classes
  # hide the label (same width), reveal the spinner that is always in the markup and block clicks.
  @auto_loading "[&.phx-click-loading]:pointer-events-none [&.phx-click-loading]:cursor-progress [&.phx-click-loading]:text-transparent! " <>
                  "[&.phx-submit-loading]:pointer-events-none [&.phx-submit-loading]:cursor-progress [&.phx-submit-loading]:text-transparent!"

  @auto_spinner "absolute size-4 rounded-full border-[2.4px] border-[color-mix(in_oklab,currentColor_18%,transparent)] border-t-current " <>
                  "animate-[lu-spin_.7s_linear_infinite] opacity-0 " <>
                  "[.phx-click-loading>&]:opacity-100 [.phx-submit-loading>&]:opacity-100"

  @doc false
  def auto_loading_classes, do: @auto_loading

  @doc false
  def auto_spinner_classes, do: @auto_spinner

  @doc false
  # An element reacts to the LiveView loading classes when it fires an event (`phx-click`, submit).
  def auto_loading?(rest, type \\ "button") do
    not is_nil(rest[:"phx-click"]) or type == "submit"
  end

  def colors, do: @colors
  def variants, do: Map.keys(@variants)
  def sizes, do: Map.keys(@sizes)

  defp color_vars("highlight"), do: @highlight_vars
  defp color_vars(color), do: LedgerUI.Midone.color_vars(color)

  defp base("tint", _weight), do: semibold(@base)
  defp base(_variant, "semibold"), do: semibold(@base)
  defp base(_variant, _weight), do: @base

  defp semibold(base), do: String.replace(base, "font-medium", "font-semibold")

  # The Midone skin of a button: nil outside the four template looks (solid, outline, soft, ghost).
  defp midone(color, variant, size, shape) do
    look = LedgerUI.Midone.look(color, variant, true)

    look &&
      [
        @midone_base,
        @midone_focus[variant],
        LedgerUI.Midone.vars(color),
        look,
        @midone_sizes[size],
        if(shape != "pill", do: "midone:rounded-md")
      ]
  end

  @doc false
  # The class list of a button.
  def classes(color, variant, size, shape, opts \\ []) do
    {h, px, w, text, r} = @sizes[size]
    color = @color_aliases[color] || color
    neutral? = variant != "brand" and color in @mono_colors
    px = if(variant == "link", do: "px-2", else: px)

    [
      base(variant, opts[:weight]) |> justify(opts[:justify]),
      if(variant == "brand", do: @brand_vars, else: color_vars(color)),
      neutral_look(neutral?, variant, shape) || @variants[variant],
      variant == "link" && !neutral? && "text-(--c-ink)",
      h,
      text,
      if(shape == "square",
        do: [w, "px-0"],
        else: padding(px, size, opts[:leading], opts[:trailing])
      ),
      if(shape == "pill", do: "rounded-full", else: r),
      midone(color, variant, size, shape),
      if(opts[:loading],
        do: "cursor-progress",
        else:
          "disabled:opacity-45 disabled:cursor-not-allowed aria-disabled:opacity-45 aria-disabled:cursor-not-allowed cursor-pointer"
      )
    ]
  end

  defp justify(base, "between"), do: String.replace(base, "justify-center", "justify-start")
  defp justify(base, _), do: base

  # a side with a circle is as tight as the room over and under the circle
  defp padding(px, _size, false, false), do: px
  defp padding(px, _size, nil, nil), do: px

  defp padding(px, size, leading, trailing) do
    {left, right} = @one_side[px]
    c = @circles[size]
    [if(leading, do: c.start, else: left), if(trailing, do: c.end, else: right)]
  end

  # The class of the circle of an icon, `nil` when the icon has none. `end?`: the last thing of the button.
  defp circle_class("circle", %{canvas: false} = a, end?) do
    [
      @circle,
      @circles[a.size].box,
      circle_look(a.circle_tone, a.variant),
      a.justify == "between" && if(end?, do: "ml-auto", else: a.trailing_icon == nil && "mr-auto")
    ]
  end

  defp circle_class(_style, _assigns, _end?), do: nil

  defp circle_look("brand", _variant), do: @circle_brand
  defp circle_look("white", _variant), do: @circle_white
  defp circle_look(_, variant) when variant in ~w(brand solid glow dim), do: @circle_filled
  defp circle_look(_, variant) when variant in ~w(soft bordered flat tint), do: @circle_soft
  defp circle_look(_, _variant), do: @circle_plain

  defp neutral_look(false, _variant, _shape), do: nil
  defp neutral_look(true, "ghost", "square"), do: @neutral_icon_ghost
  defp neutral_look(true, "outline", "square"), do: @neutral_icon_outline
  defp neutral_look(true, variant, _shape), do: @neutral_variants[variant]

  attr :color, :string,
    default: "neutral",
    values: @colors,
    doc:
      "`current` takes the parent's text colour. `neutral` + `solid` is the inverse (black/white) button; " <>
        "`mono` is the same look, the main action of the Panelo direction. `accent` is `primary` (blue, " <>
        "for the \"selection\" action of a screen) and `danger` is `error`. " <>
        "`highlight` is the Aurora yellow (`bg-highlight`, `text-highlight-ink`): use one per screen."

  attr :variant, :string,
    default: "solid",
    values: Map.keys(@variants),
    doc:
      "`brand` is the brand gradient (`--lu-fill-brand`), for the main action; `color` does not apply. " <>
        "`tint` is the soft outline: a 30% `--c` border over a 40% `--c-soft` fill, `--c-ink` text, semibold (with `color=\"primary\"`: `border-accent-500/30 bg-accent-soft/40 text-accent-content`)."

  attr :weight, :string,
    default: "medium",
    values: ~w(medium semibold),
    doc:
      "Font weight of the label; `semibold` also on the `link` variant. `variant=\"tint\"` is always semibold."

  attr :size, :string, default: "md", values: Map.keys(@sizes)

  attr :shape, :string,
    default: nil,
    values: [nil, "rounded", "pill", "square", "aurora"],
    doc:
      "`square` is the icon-only button; without `shape` it is chosen from `icon` and the content. " <>
        "`aurora` only applies to `canvas`: radius 12 on every size (the default canvas `sm` is 8)."

  attr :icon, :any,
    default: nil,
    doc:
      "An icon name (`\"huge-plus\"`, `\"plus\"`): that icon before the label; without content the " <>
        "button is icon-only. `true`: a square button holding only the slot (pass `aria-label`)."

  attr :trailing_icon, :string, default: nil, doc: "An icon name after the label."

  attr :trailing_style, :string,
    default: "plain",
    values: ~w(plain circle),
    doc:
      "`circle`: `trailing_icon` sits in a circle that stands out from the button, close to its edge. Every `variant`; not the `canvas` button."

  attr :leading_style, :string,
    default: "plain",
    values: ~w(plain circle),
    doc: "The same circle for `icon`, before the label (not in an icon-only button)."

  attr :circle_tone, :string,
    default: "auto",
    values: ~w(auto brand white),
    doc:
      "The fill of the circles: `auto` follows the variant (a veil of the text colour on a filled button, `sunken` or `panel` on the others), `brand` is the brand gradient (on an `outline` button) and `white` is solid white (on a `brand` one)."

  attr :justify, :string,
    default: "center",
    values: ~w(center between),
    doc:
      "`between`: in a button wider than its content (`class=\"w-full\"`), the label stays at the start and the trailing icon goes to the far end (with only a leading circle, the label goes)."

  attr :canvas, :boolean,
    default: false,
    doc:
      "The compact toolbar button of the canvas: `size` (`sm`/`lg`) and `appearance` apply, and so does `shape=\"aurora\"`; `color`, `variant` and the other shapes do not."

  attr :appearance, :string,
    default: "default",
    values: ~w(default primary accent soft ghost link danger-soft topbar go),
    doc:
      "Look of the `canvas` button: `default` (panel with a border), `primary` (the inverse, black button), " <>
        "`accent` (the Aurora yellow, `highlight`: one per screen), `soft`, `ghost` (no box), `link` (accent text, no box, underlined on hover), `danger-soft`, `topbar` (the 36x36 top bar button) or `go` " <>
        "(the 30px round accent arrow). `topbar` and `go` have a fixed size: `size` is ignored."

  attr :part, :string,
    default: "button",
    doc: ~s|The `data-part` of the element (`"icon-button"` for the canvas icon buttons).|

  attr :type, :string, default: "button", values: ~w(button submit reset)
  attr :disabled, :boolean, default: false

  attr :loading, :boolean,
    default: false,
    doc:
      "Disables the button (no clicks), marks it `aria-busy`, shows a spinner (announced: not `inert`)."

  attr :auto_loading, :boolean,
    default: true,
    doc:
      "A button that fires `phx-click` (or is `type=\"submit\"`) shows a spinner, hides the label and " <>
        "ignores clicks while LiveView waits for the server (`phx-click-loading` / `phx-submit-loading`), " <>
        "without `phx-disable-with`. `false` opts out. Links and buttons without events are unchanged."

  attr :pip, :boolean, default: false, doc: "The notification dot on the corner."

  attr :dot, :boolean,
    default: false,
    doc:
      "Same as `pip`: the red (`neg`) dot on the corner of an icon button, with a 2px ring in the background colour."

  attr :kbd, :string,
    default: nil,
    doc: ~s|A shortcut drawn inside the button, after the label (`kbd="K"`), as a small key.|

  attr :loading_label, :string, default: nil, doc: "Read by screen readers for the spinner."
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(href navigate patch method download target rel replace form name value)

  slot :inner_block

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def button(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, loading_label: "button.loading")

    icon_only? = assigns.icon == true or (is_binary(assigns.icon) and assigns.inner_block == [])
    shape = assigns.shape || if(icon_only?, do: "square", else: "rounded")

    assigns =
      assigns
      |> assign(:pip?, assigns.pip or assigns.dot)
      |> assign(:kbd_cls, kbd_class(assigns.variant))
      |> assign(:icon_only?, icon_only?)
      |> assign(:icon_size, if(assigns.canvas and assigns.appearance == "go", do: "md"))
      |> assign(:cls, button_classes(assigns, shape, icon_only?))
      |> assign(
        :leading_cls,
        if(!icon_only? and is_binary(assigns.icon),
          do: circle_class(assigns.leading_style, assigns, false)
        )
      )
      |> assign(:trailing_cls, trailing_class(assigns))
      |> assign(:link?, Enum.any?(@link_attrs, &Map.has_key?(assigns.rest, &1)))
      |> assign(:link_rest, link_rest(assigns.rest))
      |> assign(:auto_cls, @auto_loading)
      |> assign(:spinner_tone, @spinner_tone[assigns.variant] || "text-(--c-ink)")
      |> assign(
        :auto?,
        assigns.auto_loading and not assigns.loading and
          not Enum.any?(@link_attrs, &Map.has_key?(assigns.rest, &1)) and
          auto_loading?(assigns.rest, assigns.type)
      )

    # A new label (the slot) must not send the classes again. The slot is not a source: whether the
    # button has content is fixed by the call site.
    assigns =
      settle(assigns, changed0,
        icon_only?: [:icon],
        pip?: [:pip, :dot],
        icon_size: [:canvas, :appearance],
        cls: [
          :canvas,
          :appearance,
          :size,
          :pip,
          :dot,
          :color,
          :variant,
          :weight,
          :shape,
          :icon_only?,
          :loading,
          :icon,
          :trailing_icon,
          :leading_style,
          :trailing_style,
          :justify
        ],
        leading_cls: [
          :leading_style,
          :icon,
          :trailing_icon,
          :canvas,
          :size,
          :circle_tone,
          :variant,
          :justify
        ],
        trailing_cls: [
          :trailing_style,
          :trailing_icon,
          :canvas,
          :size,
          :circle_tone,
          :variant,
          :justify
        ],
        kbd_cls: [:variant],
        link?: [:rest],
        link_rest: [:rest],
        auto_cls: [],
        spinner_tone: [:variant],
        auto?: [:auto_loading, :loading, :rest, :type]
      )

    ~H"""
    <a
      :if={@link?}
      data-part={@part}
      class={[@cls, @loading && "text-transparent! pointer-events-none", @class]}
      aria-disabled={(@disabled || @loading) && "true"}
      aria-busy={@loading && "true"}
      {@link_rest}
    ><.button_content
      icon={@icon}
      icon_size={@icon_size}
      trailing_icon={@trailing_icon}
      leading_cls={@leading_cls}
      trailing_cls={@trailing_cls}
      trailing_style={@trailing_style}
      inner_block={@inner_block}
      loading={@loading}
      loading_label={@loading_label}
      auto?={@auto?}
      spinner_tone={@spinner_tone}
      pip={@pip?}
      kbd={@kbd}
      kbd_cls={@kbd_cls}
      canvas={@canvas}
      appearance={@appearance}
    /></a>
    <button
      :if={!@link?}
      data-part={@part}
      type={@type}
      class={[@cls, @loading && "text-transparent!", @auto? && @auto_cls, @class]}
      disabled={@disabled || @loading}
      aria-busy={@loading && "true"}
      {@rest}
    ><.button_content
      icon={@icon}
      icon_size={@icon_size}
      trailing_icon={@trailing_icon}
      leading_cls={@leading_cls}
      trailing_cls={@trailing_cls}
      trailing_style={@trailing_style}
      inner_block={@inner_block}
      loading={@loading}
      loading_label={@loading_label}
      auto?={@auto?}
      spinner_tone={@spinner_tone}
      pip={@pip?}
      kbd={@kbd}
      kbd_cls={@kbd_cls}
      canvas={@canvas}
      appearance={@appearance}
    /></button>
    """
  end

  # The attributes of the `<a>` that `<.link>` would render (see `LedgerUI.LinkAttrs`).
  defp link_rest(rest),
    do:
      if(Enum.any?(@link_attrs, &Map.has_key?(rest, &1)),
        do:
          LedgerUI.LinkAttrs.resolve(rest, ["data-part", "class", "aria-disabled", "aria-busy"]),
        else: %{}
      )

  defp button_classes(%{canvas: true} = a, _shape, icon_only?),
    do: [
      canvas_classes(a.size, a.appearance, icon_only?, a.shape == "aurora"),
      (a.pip or a.dot) && a.appearance != "topbar" && "relative"
    ]

  defp button_classes(a, shape, icon_only?),
    do:
      classes(a.color, a.variant, a.size, shape,
        loading: a.loading,
        weight: a.weight,
        justify: a.justify,
        leading: a.leading_style == "circle" and is_binary(a.icon) and not icon_only?,
        trailing: a.trailing_style == "circle" and a.trailing_icon != nil
      )

  # a plain trailing icon keeps no wrapper; with `between` it still goes to the far end
  defp trailing_class(%{trailing_icon: nil}), do: nil
  defp trailing_class(%{canvas: true}), do: nil
  defp trailing_class(%{trailing_style: "circle"} = a), do: circle_class("circle", a, true)
  defp trailing_class(%{justify: "between"}), do: "ml-auto grid flex-none place-items-center"
  defp trailing_class(_), do: nil

  # the shortcut key: on a filled button it is a translucent chip of the text colour, elsewhere a sunken one
  @kbd "ml-0.5 inline-flex h-[18px] min-w-[18px] items-center justify-center rounded-[5px] px-[5px] text-[11px] font-medium"
  @kbd_filled @kbd <> " bg-[color-mix(in_oklab,var(--c-on)_15%,transparent)] text-(--c-on)"
  @kbd_plain @kbd <> " bg-sunken text-muted"

  defp kbd_class(variant) when variant in ["solid", "glow", "dim", "brand"], do: @kbd_filled
  defp kbd_class(_variant), do: @kbd_plain

  # no whitespace around the content: a flex container would see it as an item and add a gap
  defp button_content(assigns) do
    ~H"""
    <.icon :if={is_binary(@icon) and !@leading_cls} name={@icon} size={@icon_size} /><span
      :if={@leading_cls}
      data-part="button-circle"
      class={@leading_cls}
    ><.icon name={@icon} /></span>{render_slot(@inner_block)}<.icon
      :if={@trailing_icon && !@trailing_cls}
      name={@trailing_icon}
    /><span
      :if={@trailing_cls}
      data-part={if @trailing_style == "circle", do: "button-circle", else: "button-trailing"}
      class={@trailing_cls}
    ><.icon name={@trailing_icon} /></span><kbd :if={@kbd} data-part="button-kbd" class={@kbd_cls}>{@kbd}</kbd><span
      :if={@loading}
      data-part="button-spinner"
      role="status"
      aria-label={@loading_label}
      class={[
        "absolute size-4 rounded-full border-[2.4px] border-[color-mix(in_oklab,currentColor_18%,transparent)] border-t-current animate-[lu-spin_.7s_linear_infinite]",
        @spinner_tone
      ]}
    ></span><span
      :if={@auto? and @spinner_tone == "text-(--c-on)"}
      data-part="button-auto-spinner"
      aria-hidden="true"
      class="absolute size-4 rounded-full border-[2.4px] border-[color-mix(in_oklab,currentColor_18%,transparent)] border-t-current animate-[lu-spin_.7s_linear_infinite] opacity-0 [.phx-click-loading&gt;&amp;]:opacity-100 [.phx-submit-loading&gt;&amp;]:opacity-100 text-(--c-on)"
    ></span><span
      :if={@auto? and @spinner_tone != "text-(--c-on)"}
      data-part="button-auto-spinner"
      aria-hidden="true"
      class="absolute size-4 rounded-full border-[2.4px] border-[color-mix(in_oklab,currentColor_18%,transparent)] border-t-current animate-[lu-spin_.7s_linear_infinite] opacity-0 [.phx-click-loading&gt;&amp;]:opacity-100 [.phx-submit-loading&gt;&amp;]:opacity-100 text-(--c-ink)"
    ></span><span
      :if={@pip}
      data-part="button-pip"
      class={[
        "absolute size-1.5 rounded-full bg-neg shadow-[0_0_0_2px_var(--lu-bg-panel)]",
        "top-[7px] right-[7px]"
      ]}
    ></span>
    """
  end

  # ---------------------------------------------------------------------------
  # canvas toolbar button (`lu-btn`)

  @canvas_looks %{
    "default" => "border-line-strong bg-panel text-ink shadow-none hover:bg-hover",
    "primary" =>
      "border-inverse bg-inverse text-on-inverse shadow-none hover:bg-[color-mix(in_oklab,var(--lu-inverse)_86%,var(--lu-bg-page))]",
    "accent" =>
      "border-highlight bg-highlight text-highlight-ink shadow-none hover:brightness-108",
    "soft" => "border-transparent bg-sunken shadow-none text-ink hover:bg-selected",
    "ghost" =>
      "border-transparent bg-transparent shadow-none text-ink-2 hover:bg-hover hover:text-ink",
    "link" =>
      "border-transparent bg-transparent shadow-none text-accent-content underline-offset-2 hover:underline",
    "ghost-neg" =>
      "border-transparent bg-transparent shadow-none text-neg hover:bg-hover hover:text-neg",
    "danger-soft" => "border-transparent bg-neg-soft text-neg shadow-none hover:bg-neg-soft"
  }

  # fixed geometry: `size` does not apply
  @fixed_looks %{
    "topbar" =>
      "relative grid size-9 cursor-pointer place-items-center rounded-md border border-line-card/70 bg-panel text-ink transition-colors duration-150 hover:bg-hover",
    "go" =>
      "inline-grid size-[30px] cursor-pointer place-items-center rounded-full border-0 bg-accent-500 text-white " <>
        "shadow-[0_4px_10px_color-mix(in_oklab,var(--lu-accent-500)_45%,transparent),inset_0_1px_0_rgba(255,255,255,.3)]"
  }

  # height, width of the icon-only button, horizontal padding, font + gap, radius (ledger.css `.lu-btn`:
  # sm 30px r8, md 36px r12, lg 44px r12)
  @canvas_sizes %{
    "sm" => {"h-[30px]", "w-[30px]", "px-2.5", "text-[13px] gap-1.5", "rounded-[8px]"},
    "md" => {"h-9", "w-9", "px-3.5", "text-sm gap-2", "rounded-md"},
    "lg" => {"h-11", "w-11", "px-[18px]", "text-[15px] gap-2", "rounded-md"}
  }

  @canvas_base "inline-flex items-center justify-center border font-medium leading-none whitespace-nowrap no-underline cursor-pointer " <>
                 "transition-[background,border-color,box-shadow,transform] duration-150 not-disabled:active:translate-y-[.5px] " <>
                 "focus-visible:outline-none focus-visible:shadow-focus-control [&_svg]:size-4 " <>
                 "disabled:opacity-45 disabled:cursor-not-allowed disabled:translate-y-0"

  @doc false
  # The class list of a canvas button (`<.button canvas>`): for hooks that build the button in JS and need its classes.
  # `aurora?` (`shape="aurora"`): radius 12 on every size (np.css `.np-aurora .lu-btn`).
  def canvas_classes(size, appearance \\ "default", icon? \\ false, aurora? \\ false)

  def canvas_classes(_size, appearance, _icon?, _aurora?)
      when is_map_key(@fixed_looks, appearance),
      do: @fixed_looks[appearance]

  def canvas_classes(size, look, icon?, aurora?) do
    {h, w, px, rest, r} = @canvas_sizes[size] || @canvas_sizes["md"]
    px = if(look == "link", do: "px-1", else: px)
    r = if(aurora?, do: "rounded-md", else: r)
    [@canvas_base, @canvas_looks[look], h, rest, r, if(icon?, do: [w, "px-0"], else: px)]
  end

  @doc """
  Joins buttons side by side into one segmented control (corners only at the ends).

      <.button_group>
        <.button variant="outline" size="sm">Day</.button>
        <.button variant="soft" size="sm">Month</.button>
      </.button_group>
  """
  attr :shape, :string, default: "rounded", values: ["rounded", "pill"]
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def button_group(assigns) do
    ~H"""
    <div
      data-part="button-group"
      role="group"
      class={[
        "inline-flex *:rounded-none [&>*+*]:-ml-px",
        @shape == "pill" && "*:first:rounded-l-full *:last:rounded-r-full",
        @shape != "pill" && "*:first:rounded-l-md *:last:rounded-r-md",
        @class
      ]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :count, :any, default: nil, doc: "The number in the square badge."

  attr :icon, :string,
    default: nil,
    doc: "Icon name shown in the badge box instead of the count. Wins over `count`."

  attr :type, :string, default: "button", values: ~w(button submit reset)
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(href navigate patch method download target rel replace form name value)

  slot :inner_block, required: true

  @doc """
  The top bar pill with a count badge (`New AI insights`).

  With `href`, `navigate` or `patch` it renders a link (`<.link>`, no `type`) with the same look.
  `icon` replaces the count inside the same square box; if `icon` and `count` are both given, `icon`
  wins.

      <.insight_button count={3}>New AI insights</.insight_button>
      <.insight_button navigate={~p"/insights"} icon="huge-sparkles">AI suggestions</.insight_button>
  """
  def insight_button(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:cls, [
        "inline-flex h-10 cursor-pointer items-center gap-2.5 rounded-md border border-line-strong bg-panel pr-3.5 pl-1.5 text-sm text-ink-2",
        assigns.class
      ])
      |> assign(:link?, Enum.any?(@link_attrs, &Map.has_key?(assigns.rest, &1)))

    assigns = settle(assigns, changed0, cls: [:class], link?: [:rest])

    ~H"""
    <.link :if={@link?} data-part="insight-button" class={@cls} {@rest}><.insight_content
      icon={@icon}
      count={@count}
      inner_block={@inner_block}
    /></.link>
    <button :if={!@link?} data-part="insight-button" type={@type} class={@cls} {@rest}><.insight_content
      icon={@icon}
      count={@count}
      inner_block={@inner_block}
    /></button>
    """
  end

  # no whitespace around the content: a flex container would see it as an item and add a gap
  defp insight_content(assigns) do
    ~H"""
    <span
      :if={@icon}
      data-part="insight-button-icon"
      class="grid size-7 place-items-center rounded-md bg-sunken text-ink"
    ><.icon name={@icon} size="base" /></span><span
      :if={!@icon && @count}
      data-part="insight-button-count"
      class="grid size-7 place-items-center rounded-md bg-sunken font-semibold text-ink"
    >{@count}</span>{render_slot(@inner_block)}
    """
  end
end
