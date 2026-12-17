defmodule LedgerUI.Midone do
  @moduledoc false
  # Shared pieces of the Midone skin (`data-palette="midone"`, variant `midone:`) for the template's
  # "colour x look" family (button, badge, alert). Nothing here is read without the palette: every class
  # carries the `midone:` variant, so the default HTML only grows by inert classes.
  #
  # Midone `primary/secondary/success/danger/pending/warning/ghost` = kit colours
  # `primary/neutral/success/error/warning/warn-2/ghost`; the looks `filled/outline/flat/text` = the
  # variants `solid/outline/soft/ghost`.

  # `warn-2` (the Midone `warning`, yellow) and `ghost` (no colour: ink text on the panel) are not in
  # `LedgerUI.Color`; their variables are local to the components that accept them.
  @warn2_vars "[--c:var(--lu-warn-2)] [--c-on:#fff] dark:[--c-on:#0e100f] [--c-soft:color-mix(in_oklab,var(--lu-warn-2)_12%,transparent)] [--c-ink:var(--lu-warn-2)]"
  @ghost_vars "[--c:var(--lu-ink)] [--c-on:var(--lu-bg-page)] [--c-soft:var(--lu-bg-sunken)] [--c-ink:var(--lu-ink)]"

  @doc "The colours added to `LedgerUI.Color.names/0` by the components that have a Midone look."
  def extra_colors, do: ["warn-2", "ghost"]

  @doc "The base variables of `color`: `LedgerUI.Color.vars/1` plus `warn-2` and `ghost`."
  def color_vars("warn-2"), do: @warn2_vars
  def color_vars("ghost"), do: @ghost_vars
  def color_vars(color), do: LedgerUI.Color.vars(color)

  # Only the variables that change are redefined: the foreground on the full colour has its own token
  # (dark text in the dark theme) and the coloured text is the full colour itself.
  @vars %{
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

  @doc "The `midone:` variable overrides of `color` (nil for the colours the template does not have)."
  def vars(color), do: @vars[color]

  @sheen "midone:before:absolute midone:before:-z-1 midone:before:rounded-[inherit] midone:before:inset-0 midone:before:bg-linear-to-b"

  @doc """
  The look classes of `variant` (`solid`, `outline`, `soft`, `ghost`; nil for the others) for `color`.
  `interactive?` adds the hover and pressed states (buttons).
  """
  def look(color, variant, interactive? \\ false)

  def look(color, "solid", i?) do
    ghost? = color == "ghost"

    [
      "midone:isolate midone:shadow-raised #{@sheen}",
      if(ghost?,
        do:
          "midone:bg-panel midone:text-ink midone:before:from-transparent midone:before:to-transparent",
        else:
          "midone:bg-(--c) midone:text-(--c-on) midone:before:from-white/8 midone:before:to-white/8 midone:dark:before:from-white/12 midone:dark:before:to-transparent"
      ),
      i? &&
        [
          "midone:active:translate-y-px midone:active:shadow-pressed midone:active:before:opacity-0 midone:not-disabled:hover:brightness-100",
          if(ghost?,
            do: "midone:hover:before:bg-hover",
            else:
              "midone:hover:before:from-white/14 midone:hover:before:to-white/14 midone:dark:hover:before:from-white/20 midone:dark:hover:before:to-transparent"
          )
        ]
    ]
  end

  def look(color, "outline", i?) do
    ghost? = color == "ghost"

    [
      "midone:isolate midone:bg-panel midone:shadow-xs midone:before:absolute midone:before:-z-1 midone:before:rounded-[inherit] midone:before:inset-0 midone:before:border",
      if(ghost?,
        do: "midone:text-ink midone:before:border-line-strong",
        else:
          "midone:text-(--c-ink) midone:before:border-[color-mix(in_oklab,var(--c)_30%,transparent)] midone:before:bg-[color-mix(in_oklab,var(--c)_10%,transparent)]"
      ),
      i? &&
        [
          "midone:hover:bg-panel",
          if(ghost?,
            do: "midone:hover:before:bg-hover",
            else: "midone:hover:before:bg-[color-mix(in_oklab,var(--c)_15%,transparent)]"
          )
        ]
    ]
  end

  def look(color, "soft", i?) do
    ghost? = color == "ghost"

    [
      "midone:isolate midone:shadow-none",
      # the layer only paints on hover (buttons): a badge, which is not interactive, does not carry it
      i? &&
        "midone:before:absolute midone:before:-z-1 midone:before:rounded-[inherit] midone:before:inset-0",
      if(ghost?,
        do: "midone:bg-tray midone:text-ink",
        else: "midone:bg-(--c) midone:text-(--c-on)"
      ),
      i? &&
        [
          if(ghost?, do: "midone:hover:bg-tray", else: "midone:hover:bg-(--c)"),
          if(ghost?, do: "midone:hover:before:bg-hover", else: "midone:hover:before:bg-white/10")
        ]
    ]
  end

  def look(color, "ghost", i?) do
    [
      "midone:isolate midone:shadow-none midone:bg-transparent midone:before:hidden",
      if(color == "ghost", do: "midone:text-ink", else: "midone:text-(--c-ink)"),
      i? && "midone:hover:bg-hover"
    ]
  end

  def look(_color, _variant, _i?), do: nil
end
