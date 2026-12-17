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

  `loading` blocks the button (no double submit) with `disabled` (links: `aria-disabled`) plus
  `aria-busy`, hides the label keeping the width and shows a spinner on top. It is not `inert`, so the
  spinner's `role="status"` is announced. `pip` puts the notification dot on the corner.

  To change a measure pick the matching attr (`size`, `shape`): two utilities of one property in a
  class list are resolved by the stylesheet, never by their order, so `class` is for layout
  (`w-full`, `ml-auto`), not for overriding the component's own look.
  """
  use LedgerUI.Component

  # `highlight` (Aurora yellow, one per screen) lives here: the shared palette of `LedgerUI.Color` has no such colour.
  @highlight_vars "[--c:var(--lu-highlight)] [--c-on:var(--lu-highlight-ink)] [--c-soft:color-mix(in_oklab,var(--lu-highlight)_22%,transparent)] [--c-ink:var(--lu-highlight-ink)]"

  # `warn-2` (the Midone `warning`: a second, yellow warning) and `ghost` (the Midone neutral button with
  # no colour, ink text) exist only on the button: their variables are local, `LedgerUI.Color` is unchanged.
  @warn2_vars "[--c:var(--lu-warn-2)] [--c-on:#fff] dark:[--c-on:#0e100f] [--c-soft:color-mix(in_oklab,var(--lu-warn-2)_12%,transparent)] [--c-ink:var(--lu-warn-2)]"
  @ghost_vars "[--c:var(--lu-ink)] [--c-on:var(--lu-bg-page)] [--c-soft:var(--lu-bg-sunken)] [--c-ink:var(--lu-ink)]"

  @colors LedgerUI.Color.names() ++ ["highlight", "warn-2", "ghost"]

  # Midone skin (`data-palette="midone"`): the 7 colours x 4 looks of the template's button. Midone
  # `primary/secondary/success/danger/pending/warning/ghost` = kit `primary/neutral/success/error/warning/warn-2/ghost`;
  # looks `filled/outline/flat/text` = variants `solid/outline/soft/ghost`. Only the three variables that
  # change are redefined (the foreground on the full colour has its own token, dark text in the dark theme).
  @midone_vars %{
    "primary" =>
      "midone:[--c:var(--color-accent)] midone:[--c-on:var(--color-accent-foreground)] midone:[--c-ink:var(--color-accent)]",
    "neutral" =>
      "midone:[--c:var(--lu-neutral)] midone:[--c-on:var(--lu-on-neutral)] midone:[--c-ink:var(--lu-neutral)]",
    "success" =>
      "midone:[--c:var(--lu-pos)] midone:[--c-on:var(--lu-on-pos)] midone:[--c-ink:var(--lu-pos)]",
    "error" =>
      "midone:[--c:var(--lu-neg)] midone:[--c-on:var(--lu-on-neg)] midone:[--c-ink:var(--lu-neg)]",
    "warning" =>
      "midone:[--c:var(--lu-warn)] midone:[--c-on:var(--lu-on-warn)] midone:[--c-ink:var(--lu-warn)]",
    "warn-2" =>
      "midone:[--c:var(--lu-warn-2)] midone:[--c-on:var(--lu-on-warn-2)] midone:[--c-ink:var(--lu-warn-2)]"
  }

  @midone_base "midone:border-0 midone:isolate midone:gap-2 midone:disabled:opacity-50 midone:disabled:pointer-events-none " <>
                 "midone:before:absolute midone:before:-z-1 midone:before:rounded-[inherit] midone:[&_svg]:size-3.5 midone:[&_svg]:stroke-2"

  @midone_filled "midone:bg-(--c) midone:text-(--c-on) midone:shadow-raised midone:focus-visible:shadow-raised midone:active:translate-y-px midone:active:shadow-pressed " <>
                   "midone:not-disabled:hover:brightness-100 midone:before:inset-0 midone:before:bg-linear-to-b midone:before:from-white/8 midone:before:to-white/8 " <>
                   "midone:hover:before:from-white/14 midone:hover:before:to-white/14 midone:dark:before:from-white/12 midone:dark:before:to-transparent " <>
                   "midone:dark:hover:before:from-white/20 midone:dark:hover:before:to-transparent midone:active:before:opacity-0"

  @midone_filled_ghost "midone:bg-panel midone:text-ink midone:shadow-raised midone:focus-visible:shadow-raised midone:active:translate-y-px midone:active:shadow-pressed " <>
                         "midone:not-disabled:hover:brightness-100 midone:before:inset-0 midone:before:bg-linear-to-b midone:before:from-transparent midone:before:to-transparent " <>
                         "midone:hover:before:bg-hover midone:active:before:opacity-0"

  @midone_outline "midone:bg-panel midone:text-(--c-ink) midone:shadow-xs midone:hover:bg-panel midone:focus-visible:shadow-xs midone:before:inset-0 midone:before:border " <>
                    "midone:before:border-[color-mix(in_oklab,var(--c)_30%,transparent)] midone:before:bg-[color-mix(in_oklab,var(--c)_10%,transparent)] " <>
                    "midone:hover:before:bg-[color-mix(in_oklab,var(--c)_15%,transparent)]"

  @midone_outline_ghost "midone:bg-panel midone:text-ink midone:shadow-xs midone:hover:bg-panel midone:focus-visible:shadow-xs midone:before:inset-0 midone:before:border " <>
                          "midone:before:border-line-strong midone:hover:before:bg-hover"

  @midone_flat "midone:bg-(--c) midone:text-(--c-on) midone:hover:bg-(--c) midone:shadow-none midone:focus-visible:shadow-none midone:before:inset-0 midone:hover:before:bg-white/10"

  @midone_flat_ghost "midone:bg-tray midone:text-ink midone:hover:bg-tray midone:shadow-none midone:focus-visible:shadow-none midone:before:inset-0 midone:hover:before:bg-hover"

  @midone_text "midone:bg-transparent midone:text-(--c-ink) midone:hover:bg-hover midone:shadow-none midone:focus-visible:shadow-none midone:before:hidden"

  @midone_text_ghost "midone:bg-transparent midone:text-ink midone:hover:bg-hover midone:shadow-none midone:focus-visible:shadow-none midone:before:hidden"

  @midone_ring "midone:focus-visible:ring-3 midone:focus-visible:ring-focus-ring"

  # the template's sizes sm/md/lg/xl (height and padding already match the kit's): only the font changes
  @midone_sizes %{
    "sm" => "midone:text-xs",
    "md" => "midone:text-sm",
    "lg" => "midone:text-base",
    "xl" => "midone:text-lg"
  }

  # a variant only reads --c, --c-on, --c-soft and --c-ink
  @variants %{
    "solid" => "border-transparent bg-(--c) text-(--c-on) not-disabled:hover:brightness-108",
    "glow" =>
      "border-transparent bg-(--c) text-(--c-on) shadow-[0_6px_18px_-4px_color-mix(in_oklab,var(--c)_60%,transparent)]",
    "outline" =>
      "bg-transparent text-(--c-ink) border-[color-mix(in_oklab,var(--c)_55%,transparent)] hover:bg-(--c-soft)",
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
    "dim" =>
      "border-transparent bg-[color-mix(in_oklab,var(--c)_82%,var(--lu-bg-page))] text-(--c-on) opacity-90"
  }

  # Aurora, `neutral` colour: the default button is the inverse (plum) one, `outline` is the secondary
  # (panel + line-strong ring) and `soft` rests on the tray. Other colours keep the `--c` variants.
  @neutral_variants %{
    "solid" => "border-transparent bg-inverse text-on-inverse not-disabled:hover:brightness-108",
    "outline" => "border-line-strong bg-panel text-ink hover:bg-hover",
    "soft" => "border-transparent bg-tray text-ink hover:bg-sunken"
  }

  # height, padding, width of the square button, font and gap, radius (sm r10, md r12, lg r14, xl r16)
  @sizes %{
    "xs" => {"h-[26px]", "px-2", "w-[26px]", "text-xs gap-1", "rounded-[10px]"},
    "sm" => {"h-8", "px-2.5", "w-8", "text-[13px] gap-1.5", "rounded-[10px]"},
    "md" => {"h-9", "px-3.5", "w-9", "text-sm gap-2", "rounded-md"},
    "lg" => {"h-10", "px-[18px]", "w-10", "text-[15px] gap-2", "rounded-[14px]"},
    "xl" => {"h-12", "px-[22px]", "w-12", "text-base gap-2", "rounded-lg"}
  }

  @base "relative inline-flex items-center justify-center border font-medium leading-none whitespace-nowrap no-underline " <>
          "transition-[background,box-shadow,transform,filter] duration-150 not-disabled:active:translate-y-[.5px] " <>
          "focus-visible:outline-none focus-visible:shadow-focus-control [&_svg]:size-4"

  @spinner_tone %{"solid" => "text-(--c-on)", "glow" => "text-(--c-on)", "dim" => "text-(--c-on)"}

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
  defp color_vars("warn-2"), do: @warn2_vars
  defp color_vars("ghost"), do: @ghost_vars
  defp color_vars(color), do: LedgerUI.Color.vars(color)

  defp base("tint", _weight), do: semibold(@base)
  defp base(_variant, "semibold"), do: semibold(@base)
  defp base(_variant, _weight), do: @base

  defp semibold(base), do: String.replace(base, "font-medium", "font-semibold")

  # The Midone skin of a button: nil outside the four template looks (solid, outline, soft, ghost).
  defp midone(color, variant, size, shape) do
    look = midone_look(color == "ghost", variant)

    look &&
      [
        @midone_base,
        @midone_ring,
        @midone_vars[color],
        look,
        @midone_sizes[size],
        if(shape != "pill", do: "midone:rounded-md")
      ]
  end

  defp midone_look(false, "solid"), do: @midone_filled
  defp midone_look(true, "solid"), do: @midone_filled_ghost
  defp midone_look(false, "outline"), do: @midone_outline
  defp midone_look(true, "outline"), do: @midone_outline_ghost
  defp midone_look(false, "soft"), do: @midone_flat
  defp midone_look(true, "soft"), do: @midone_flat_ghost
  defp midone_look(false, "ghost"), do: @midone_text
  defp midone_look(true, "ghost"), do: @midone_text_ghost
  defp midone_look(_ghost?, _variant), do: nil

  @doc false
  # The class list of a button.
  def classes(color, variant, size, shape, opts \\ []) do
    {h, px, w, text, r} = @sizes[size]

    [
      base(variant, opts[:weight]),
      color_vars(color),
      (color == "neutral" and @neutral_variants[variant]) || @variants[variant],
      variant == "link" &&
        if(color == "neutral", do: "text-accent-content", else: "text-(--c-ink)"),
      h,
      text,
      if(shape == "square", do: [w, "px-0"], else: if(variant == "link", do: "px-1", else: px)),
      if(shape == "pill", do: "rounded-full", else: r),
      midone(color, variant, size, shape),
      if(opts[:loading],
        do: "cursor-progress",
        else:
          "disabled:opacity-45 disabled:cursor-not-allowed aria-disabled:opacity-45 aria-disabled:cursor-not-allowed cursor-pointer"
      )
    ]
  end

  attr :color, :string,
    default: "neutral",
    values: @colors,
    doc:
      "`current` takes the parent's text colour. `neutral` + `solid` is the inverse (plum) button. " <>
        "`highlight` is the Aurora yellow (`bg-highlight`, `text-highlight-ink`): use one per screen."

  attr :variant, :string,
    default: "solid",
    values: Map.keys(@variants),
    doc:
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

  attr :canvas, :boolean,
    default: false,
    doc:
      "The compact toolbar button of the canvas: `size` (`sm`/`lg`) and `appearance` apply, and so does `shape=\"aurora\"`; `color`, `variant` and the other shapes do not."

  attr :appearance, :string,
    default: "default",
    values: ~w(default primary accent soft ghost link danger-soft topbar go),
    doc:
      "Look of the `canvas` button: `default` (panel with a border), `primary` (the inverse, black button), " <>
        "`accent` (the Aurora yellow, `highlight`: one per screen), `soft`, `ghost` (no box), `link` (accent text, no box, underlined on hover), `danger-soft`, `topbar` (the 40x40 top bar button) or `go` " <>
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
      |> assign(:icon_only?, icon_only?)
      |> assign(:icon_size, if(assigns.canvas and assigns.appearance == "go", do: "md"))
      |> assign(:cls, button_classes(assigns, shape, icon_only?))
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
        icon_size: [:canvas, :appearance],
        cls: [
          :canvas,
          :appearance,
          :size,
          :pip,
          :color,
          :variant,
          :weight,
          :shape,
          :icon_only?,
          :loading
        ],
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
      inner_block={@inner_block}
      loading={@loading}
      loading_label={@loading_label}
      auto?={@auto?}
      spinner_tone={@spinner_tone}
      pip={@pip}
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
      inner_block={@inner_block}
      loading={@loading}
      loading_label={@loading_label}
      auto?={@auto?}
      spinner_tone={@spinner_tone}
      pip={@pip}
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
      a.pip && a.appearance != "topbar" && "relative"
    ]

  defp button_classes(a, shape, _icon_only?),
    do: classes(a.color, a.variant, a.size, shape, loading: a.loading, weight: a.weight)

  # no whitespace around the content: a flex container would see it as an item and add a gap
  defp button_content(assigns) do
    ~H"""
    <.icon :if={is_binary(@icon)} name={@icon} size={@icon_size} />{render_slot(@inner_block)}<.icon
      :if={@trailing_icon}
      name={@trailing_icon}
    /><span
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
        "absolute size-[7px] rounded-full bg-neg shadow-[0_0_0_2px_var(--lu-bg-panel)]",
        if(@canvas and @appearance == "topbar", do: "top-2 right-[9px]", else: "top-1.5 right-[7px]")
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
      "relative grid size-10 cursor-pointer place-items-center rounded-lg border border-line bg-panel text-ink-2 hover:bg-hover",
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
