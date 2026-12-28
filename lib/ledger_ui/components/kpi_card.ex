defmodule LedgerUI.Components.KpiCard do
  @moduledoc """
  Indicator card. The default look is Panelo (`size="panelo"`): `rounded-[14px]`, 1px `line-card/70` ring (a ring, not a border: the card measures 126px), no shadow, 16px of padding and 12px between its rows; the label is 13px `muted` with a bare
  16px icon in ink at 60% (no circle), the figure 26/32 weight 600 (tabular), the delta 12.5px / 500 in `tone-green-fg` or `tone-red-fg`
  followed by a muted `note`. `spark` draws the 2.5px bar sparkline (`ink` at 15%, the last bar in `ink`)
  at the right of the figure and the `:ring` slot takes a 28px `progress_ring`.

      <.kpi_card id="sent" label="E-mails enviados" value="1.251" delta="+8,2%" note="vs. mês passado"
        spark={[12, 18, 14, 20, 16, 24, 18, 22, 26, 20, 24, 28]}>
        <:icon><.icon name="mail" /></:icon>
      </.kpi_card>

      <.kpi_card label="Ticket médio" value="R$ 5.589" delta="−3,1%" trend="down" note="vs. mês passado">
        <:ring><.progress_ring size="xs" segments={[%{value: 40, tone: "blue"}, %{value: 35, tone: "yellow"}]} /></:ring>
      </.kpi_card>

  `:footer_action` is a control at the right of the LAST row of the card (under the delta row, if there is
  one), under a `border-line` divider (`mt-auto`, so it sits at the bottom whatever the height of the card);
  nothing is drawn without it. `<.select size="xs">` is as wide as its content, so it sits at the right with
  no wrapper:

      <.kpi_card label="Pedidos" value="43" delta="+12%">
        <:footer_action><.select size="xs" name="kind" options={["Leilão", "Spot"]} /></:footer_action>
      </.kpi_card>

  A solid card (`<.card variant="solid" color="primary">`, see `LedgerUI.Components.Card`) takes a `<.progress>`
  with the track in `on-accent` at 18% and the bar in `on-accent`.

  The other sizes keep the earlier looks: `size="default"` and `size="canvas"` (below), and the `badge`
  variant and `frame="tray"` always use them. The text below describes `size="default"`:

  (one card surface: `rounded-[18px]`, 1px `border-line`, `shadow-xs`, footer under a `border-t`; the label is plain text, never upper-case; the icon is a 36px round frame with a 1px `line-strong` ring and an `ink-2` icon): a big tabular figure (32px, weight 500), its unit in `subtle` and a coloured delta in the footer.

      <.kpi_card label="MRR" value="184,320" prefix="$" delta="8.8%" compare="vs $169,460 in Sep"
        live spark={@mrr_series} open_label="Open" on_open="open_report" />

      <.kpi_card label="Churn rate" value="2.1" unit="%" delta="0.4 pts" trend="up" delta_tone="error" />

  The colour of the delta follows the meaning, not the direction: churn going up is `error`
  (a red arrow pointing up). `trend` draws the arrow (`up`, `down`, `flat`), `delta_tone` colours it
  and defaults from `trend` (up `success`, down `error`, flat `neutral`).

  ## Variants

    * `canvas` (default): the reference card. The sparkline sits at the right (`spark`), the delta is
      a coloured figure with a small triangle and the arrow an icon.
    * `badge`: the compact card of the dashboards, with the delta in a badge and the arrow as a
      glyph (`↗`, `↘`, `→`); pair it with `count` for a figure that counts up (CSS only).

  `tone` paints the whole card: `default` (panel), `highlight` (`bg-highlight`, texts in
  `highlight-ink`; one per screen), `dark` (`bg-inverse`, texts in `on-inverse`) and `positive`
  (`bg-pos-soft`). On the three tinted tones the delta and the arrow take the text colour of the
  card and `icon_tone` is ignored (the icon keeps its ring). The round arrow button (28px,
  `bg-inverse`) shows when `open_label` is given.

  With an `<:icon>`, `layout="stack"` puts the icon chip before the label and `"inline"` puts it
  beside the label and the figure.

  The sparkline is drawn on the server (see `LedgerUI.Components.Sparkline`). The gradient of its
  fill takes its id from `id` (derived from the card's content when not given). Styled only with
  Tailwind utilities; the figure fades in once on mount.

  ## Mini charts and status (the operation panel)

  `subtitle` is a muted line under the label (`6 zerados`) and `suffix` a small text after the figure
  (`de 29`, `25 nov, 08:00`). Four slots add the rest of the card:

    * `:status` goes beside the figure (a `<.badge>` such as `Na meta`);
    * `:detail` is a row between the figure and the chart (`Pior  Apex Indústria  2 de 6`);
    * `:viz` is the mini chart at the bottom of the body (`tick_strip`, `target_sparkline`,
      `segment_bar`, `countdown_bar`);
    * `:legend` (repeatable; `tone`, `label`, `shape`) writes dots with a text in the footer, before the
      `:footer` slot.

      <.kpi_card label="SKUs em estoque" subtitle="6 zerados" value="23" suffix="de 29">
        <:icon><.icon name="layers" /></:icon>
        <:viz><.tick_strip items={@skus} by={&(&1.status)} /></:viz>
        <:legend tone="pos" label="15 em estoque" />
        <:legend tone="warn" label="8 baixos" />
        <:legend tone="neg" label="6 zerados" />
      </.kpi_card>

  ## Canvas metric (`size="canvas"`)

  Opt-in: `size="canvas"` takes the numbers of the app canvas (`lu-kpi`): body `16px 18px 14px` with a
  118px minimum height, the label 12.5px / 500 in `muted`, the figure 32/38 (weight 500, `-.03em`), the
  `prefix` and the `unit` 16/20, and the footer without a rule (`0 18px 14px`, 12.5px). The `:foot`
  slot is then the whole footer (free content: delta, legend, badges), in place of `delta`, `compare`,
  `legend` and `open_label`. `spark` draws the 96x30 sparkline at the bottom right (12px from the edges, no end dot, `spark_variant` is ignored). The default size does not change.

  With `on_click` the card holds a native `<button data-part="kpi-click">` laid over it (`aria-label` is the
  `label`), so Enter and Space work with no hook and no scroll; the footer stays above it, so its own
  buttons and links keep working. `pressed` sets `aria-pressed` on that button and, when true, an accent border (`accent` at 55%) and a 3px ring. Focus shows the
  focus ring. The first card of a grid can be the highlight one with `tone="highlight"`
  (`--lu-highlight` / `--lu-highlight-ink`).

      <.kpi_card size="canvas" label="MRR" prefix="R$" value="184,3" unit="mil" spark={@series}
        on_click="filter" pressed={@filter == :mrr}>
        <:foot><span class="text-pos">+8,8%</span> vs set</:foot>
      </.kpi_card>

  The canvas hides the sparkline while the assistant panel is open; the kit has no selector for that
  state, so the app hides it with its own rule (for example `class="in-[.app-agent]:[&_[data-spark]]:hidden"`).

  `color` is kept for the API of the canvas; the card follows the accent (its arrow, sparkline and
  round button), as the design does.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Badge
  alias LedgerUI.Components.OpsFormat, as: F
  alias LedgerUI.Components.Sparkline

  @colors ~w(neutral primary secondary info success warning error)
  @arrows %{"up" => "↗", "down" => "↘", "flat" => "→"}
  @arrow_icons %{"up" => "arrow-up-right", "down" => "arrow-up-right", "flat" => "arrow-right"}
  # the canvas has no down-right icon: the up-right one turned a quarter
  @arrow_turn %{"up" => nil, "down" => "rotate-90", "flat" => nil}
  @badge_colors %{"success" => "success", "error" => "error", "neutral" => "neutral"}
  @tones [nil, "success", "error", "neutral"]

  @tones_ui ~w(default highlight dark positive)
  @card_base "flex min-w-0 flex-col overflow-hidden rounded-[18px] border"
  @card_panelo "flex min-h-[124px] min-w-0 flex-col gap-3 overflow-hidden rounded-[14px] ring-1 p-4"
  @card_tone_panelo %{
    "default" => "ring-line-card/70 bg-panel",
    "highlight" => "ring-transparent bg-highlight text-highlight-ink",
    "dark" => "ring-transparent bg-inverse text-on-inverse",
    "positive" => "ring-transparent bg-pos-soft text-ink"
  }
  @body_panelo "relative flex min-w-0 flex-1 flex-col gap-3 overflow-hidden"
  @footer_panelo "flex flex-wrap items-center gap-1 text-[12.5px] leading-[1.5]"
  @label_panelo "flex items-center gap-2 text-[13px] leading-[1.5]"
  @icon_panelo "inline-flex flex-none text-ink/60 [&_svg]:size-4"
  @value_panelo "flex items-start gap-0.5 font-sans font-semibold tracking-[-.025em] tabular-nums " <>
                  "animate-[mo-kpi_7s_cubic-bezier(.2,.8,.2,1)] motion-reduce:animate-none"
  @value_size_panelo "text-[26px] leading-8"
  @affix_panelo "static mt-0.5 align-top text-base leading-5 font-medium tracking-normal"
  @card_tone %{
    "default" => "border-line bg-panel shadow-xs",
    "highlight" => "border-transparent bg-highlight text-highlight-ink shadow-xs",
    "dark" => "border-transparent bg-inverse text-on-inverse shadow-xs",
    "positive" => "border-transparent bg-pos-soft text-ink shadow-xs"
  }
  @label_tone %{
    "default" => "text-ink-2",
    "highlight" => "text-highlight-ink",
    "dark" => "text-on-inverse/75",
    "positive" => "text-ink-2"
  }
  @value_ink %{
    "default" => "text-ink",
    "highlight" => nil,
    "dark" => nil,
    "positive" => "text-ink"
  }
  @affix_tone %{
    "default" => "text-muted",
    "highlight" => "text-highlight-ink/50",
    "dark" => "text-on-inverse/50",
    "positive" => "text-muted"
  }
  @footer_tone %{
    "default" => "border-line text-muted",
    "highlight" => "border-current/15 text-highlight-ink/70",
    "dark" => "border-current/15 text-on-inverse/70",
    "positive" => "border-current/10 text-ink-2"
  }
  @footer_tone_canvas %{
    "default" => "text-muted",
    "highlight" => "text-highlight-ink/70",
    "dark" => "text-on-inverse/70",
    "positive" => "text-ink-2"
  }
  @ring_tone %{
    "default" => "border-line-strong text-ink-2",
    "highlight" => "border-highlight-ink/25 text-highlight-ink",
    "dark" => "border-on-inverse/25 text-on-inverse",
    "positive" => "border-line-strong text-ink-2"
  }
  @go_tone %{
    "default" => "bg-inverse text-on-inverse",
    "highlight" => "bg-white text-highlight-ink",
    "dark" => "bg-on-inverse text-inverse",
    "positive" => "bg-inverse text-on-inverse"
  }
  @body "relative flex min-w-0 flex-1 flex-col gap-2.5 overflow-hidden px-4 py-4"
  @card_tray "flex min-w-0 flex-col gap-1.5 overflow-hidden rounded-[18px] border border-line bg-tray p-1.5"
  @body_tray "relative flex min-w-0 flex-1 flex-col gap-2.5 overflow-hidden rounded-xl border border-line bg-panel px-4 py-4 shadow-xs"
  @footer_tray "flex flex-wrap items-center gap-2 px-2.5 pt-1 pb-1.5 text-[13px] text-muted"
  @footer_tray_stack "flex flex-col items-start gap-2 px-2.5 pt-1 pb-1.5 text-[13px] text-muted"
  @label_tray "flex items-center gap-2 text-[11px] leading-4 font-semibold tracking-[.08em] uppercase"
  @body_canvas "relative flex min-h-[118px] min-w-0 flex-1 flex-col gap-2.5 overflow-hidden px-[18px] pt-4 pb-3.5"
  @footer_canvas "flex flex-wrap items-center gap-2 px-[18px] pb-3.5 text-[12.5px]"
  @click "cursor-pointer outline-none transition-[border-color,box-shadow] duration-150 hover:border-line-strong has-focus-visible:shadow-focus-control"
  @pressed "border-[color-mix(in_oklab,var(--lu-accent)_55%,transparent)]! shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-accent)_14%,transparent)]!"
  @footer "flex flex-wrap items-center gap-2 border-t px-4 py-3 text-[13px]"
  @footer_stack "flex flex-col items-start gap-2 border-t px-4 py-3 text-[13px]"
  @value_tones %{nil => nil, "warning" => "text-warn", "error" => "text-neg"}
  @label "flex items-center gap-2 text-[13px] font-medium"
  @value "flex items-start gap-0.5 font-display font-medium tracking-[-.03em] tabular-nums " <>
           "animate-[mo-kpi_7s_cubic-bezier(.2,.8,.2,1)] motion-reduce:animate-none"
  # with a `suffix` or a `:status` the figure sits on the baseline of its small text
  @value_baseline String.replace(@value, "items-start", "items-baseline")
  @value_size "text-[32px] leading-[1.1]"
  @value_size_canvas "text-[32px] leading-[38px]"
  @affix_canvas "static mt-0.5 align-top text-base leading-5 font-medium tracking-normal"
  @subtitle_tone %{
    "default" => "text-muted",
    "highlight" => "text-highlight-ink/70",
    "dark" => "text-on-inverse/60",
    "positive" => "text-ink-2"
  }
  @legend_shape %{"tick" => "h-2.5 w-[3px] rounded-xs", "dot" => "size-1.5 rounded-full"}
  @affix "static mt-0.5 align-top text-xl leading-6 font-medium tracking-normal"
  @chip "inline-grid size-9 flex-none place-items-center rounded-full border [&_svg]:size-[18px]"
  # soft tones keep a filled frame; `neutral` is the ring over the card
  @chips %{
    "neutral" => nil,
    "acc" => "border-transparent bg-accent-soft text-ink",
    "pos" => "border-transparent bg-pos-soft text-ink",
    "neg" => "border-transparent bg-neg-soft text-ink",
    "warn" => "border-transparent bg-warn-soft text-ink",
    "info" => "border-transparent bg-info-soft text-ink"
  }
  @delta "inline-flex items-center gap-[3px] text-[13px] font-semibold tabular-nums before:content-['']"
  # the triangle of the delta: an up (good or bad), a down, or an empty box when flat
  @tri_up "before:mb-px before:border-x-4 before:border-t-0 before:border-b-[6px] before:border-x-transparent before:border-b-current"
  @tri_down "before:border-x-4 before:border-t-[6px] before:border-b-0 before:border-x-transparent before:border-t-current"
  @tri_flat "before:border-4 before:border-transparent"
  @count "after:[counter-reset:n_var(--lu-n)] after:content-[var(--pre,'')_counter(n)_var(--suf,'')] " <>
           "animate-[mo-count_5s_cubic-bezier(.2,.8,.2,1)_infinite] motion-reduce:animate-none"
  @skel "h-3 rounded-sm bg-[linear-gradient(90deg,var(--lu-bg-sunken)_25%,var(--lu-bg-hover)_50%,var(--lu-bg-sunken)_75%)] " <>
          "bg-[length:200%_100%] animate-[lu-shim_1.4s_linear_infinite] motion-reduce:animate-none"
  @live "inline-flex h-[18px] items-center gap-[5px] rounded-sm bg-accent-soft px-1.5 text-[11px] leading-none " <>
          "font-semibold whitespace-nowrap text-accent-content tabular-nums"
  @live_dot "inline-block size-[7px] flex-none rounded-full bg-accent-500 " <>
              "shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-accent-500)_22%,transparent)] " <>
              "animate-[mo-blink_1.4s_ease-in-out_infinite] motion-reduce:animate-none"
  @go "inline-grid size-7 cursor-pointer place-items-center rounded-full border-0"
  # the back of the card (`:back`): one dark palette in every theme, like the status toast and the code block
  # Every class is written whole: Tailwind reads this text and does not see a class built with `<>` or `Enum`.
  @flip %{
    wrap:
      "group/flip relative grid min-h-[184px] min-w-0 rounded-[18px] perspective-[1100px] outline-none " <>
        "focus-visible:shadow-focus-control",
    inner:
      "grid h-full transform-3d transition-transform duration-500 ease-[cubic-bezier(.2,.8,.2,1)] " <>
        "group-hover/flip:rotate-y-180 group-focus-visible/flip:rotate-y-180 " <>
        "pointer-coarse:group-data-flipped/flip:rotate-y-180 group-data-front/flip:rotate-y-0! " <>
        "motion-reduce:transform-none! motion-reduce:transition-none",
    front:
      "relative min-w-0 [grid-area:1/1] backface-hidden *:data-[part=kpi-card]:h-full " <>
        "motion-reduce:transition-opacity motion-reduce:duration-200 " <>
        "motion-reduce:group-hover/flip:opacity-0 motion-reduce:group-focus-visible/flip:opacity-0 " <>
        "motion-reduce:pointer-coarse:group-data-flipped/flip:opacity-0 " <>
        "motion-reduce:group-data-front/flip:opacity-100!",
    back:
      "pointer-events-none flex min-h-0 min-w-0 flex-col gap-2 overflow-hidden rounded-[18px] [grid-area:1/1] " <>
        "border border-white/10 bg-[#141918] px-[18px] pt-3.5 pb-2.5 text-[#eef2f0] shadow-xs " <>
        "backface-hidden rotate-y-180 contain-size " <>
        "motion-reduce:rotate-y-0 motion-reduce:opacity-0 motion-reduce:transition-opacity motion-reduce:duration-200 " <>
        "motion-reduce:group-hover/flip:opacity-100 motion-reduce:group-focus-visible/flip:opacity-100 " <>
        "motion-reduce:pointer-coarse:group-data-flipped/flip:opacity-100 " <>
        "motion-reduce:group-data-front/flip:opacity-0!",
    hint:
      "pointer-events-none absolute top-3 right-3 inline-grid size-[22px] place-items-center rounded-full " <>
        "border border-line bg-panel text-muted [&_svg]:size-3",
    title:
      "m-0 flex items-center justify-between gap-3 font-mono text-[11px] leading-[14px] font-medium " <>
        "tracking-[.08em] whitespace-nowrap text-[#5fd3b4] uppercase",
    foot:
      "m-0 mt-auto flex justify-between gap-2.5 border-t border-white/10 pt-2 font-mono text-[11px] " <>
        "leading-[14px] whitespace-nowrap text-[#eef2f0]/60"
  }

  attr :id, :string, default: nil
  attr :label, :string, default: nil

  attr :subtitle, :string,
    default: nil,
    doc: "A muted line under the label (`6 zerados`)."

  attr :value, :string, default: nil, doc: "The figure, already formatted."

  attr :suffix, :string,
    default: nil,
    doc:
      "A small muted text after the figure (`de 29`); `unit` is the bigger one that touches it."

  attr :prefix, :string, default: nil, doc: "A small prefix before the figure (`$`, `R$`)."

  attr :unit, :string,
    default: nil,
    doc: "A smaller suffix beside the figure (`mil`, `%`, `dias`)."

  attr :delta, :string, default: nil, doc: "The change since the last period, already formatted."
  attr :compare, :string, default: nil, doc: "What the change is measured against (`vs Sep`)."

  attr :note, :string,
    default: nil,
    doc:
      "A muted note after the `delta` (`vs. mês passado`): the Panelo name of `compare` (`note` wins when both are given)."

  attr :trend, :string, default: "up", values: ~w(up down flat)
  attr :delta_tone, :string, default: nil, values: @tones
  attr :spark, :list, default: [], doc: "Numbers for the sparkline."

  attr :spark_variant, :string,
    default: "backdrop",
    values: ~w(backdrop corner),
    doc:
      "`backdrop`: the faded panel at the right of the body; `corner`: a small 96x30 sparkline at the bottom right, without the end dot."

  attr :value_tone, :string,
    default: nil,
    values: [nil, "warning", "error"],
    doc: "Colours only the figure (the prefix and the unit stay `muted`)."

  attr :arrow, :boolean,
    default: true,
    doc: "`false` leaves out the arrow beside the figure (the delta keeps its triangle)."

  attr :footer_layout, :string,
    default: "row",
    values: ~w(row stack),
    doc: "`row`: the footer items side by side; `stack`: one per line, aligned to the left."

  attr :color, :string,
    default: "primary",
    values: @colors,
    doc: "Kept for the canvas API; the card always follows the accent."

  attr :variant, :string, default: "canvas", values: ~w(canvas badge)
  attr :layout, :string, default: "inline", values: ~w(stack inline)

  attr :size, :string,
    default: "panelo",
    values: ~w(panelo default canvas),
    doc:
      "`panelo` (default): the Panelo card (radius 14, padding 16, `line-strong` border, no shadow, label with a bare icon, figure 26/32, `delta` + `note`, bar sparkline and the `:ring` slot). `default` and `canvas` are the earlier looks (the `badge` variant and `frame=\"tray\"` also use them). `canvas`: the `lu-kpi` metric of the app canvas (body `16px 18px 14px`, `min-h-[118px]`, label 12.5px muted, figure 32/38, footer without a rule). Not with `frame=\"tray\"`."

  attr :on_click, :any,
    default: nil,
    doc: "Event name or `%JS{}`: a native button over the card (Enter, Space and click)."

  attr :pressed, :boolean,
    default: nil,
    doc: "With `on_click`: sets `aria-pressed`; `true` draws the accent border and the 3px ring."

  attr :frame, :string,
    default: "none",
    values: ~w(none tray),
    doc:
      "`tray` is the framed look of the app (same as `card`'s `frame`): a `bg-tray` frame, the figure in an inner panel, the footer on the frame without a rule, and a small uppercase label. Only with `tone=\"default\"`."

  attr :count, :integer,
    default: nil,
    doc: "`badge` variant: the figure counts up to this number, in CSS."

  attr :progress, :integer,
    default: nil,
    doc: "0 to 100: a meter under the figure, in place of the sparkline."

  attr :caption, :string, default: nil, doc: "A faint line under the figure or the meter."

  attr :icon_tone, :string,
    default: "neutral",
    values: ~w(neutral acc pos neg warn info),
    doc:
      "The icon frame: `neutral` is a transparent 36px circle with a 1px `line-strong` ring; the others fill it with the soft tone (only on `tone=\"default\"`)."

  attr :tone, :string,
    default: "default",
    values: @tones_ui,
    doc:
      "The card's look: `default` (panel), `highlight` (`bg-highlight`, one per screen), `dark` (`bg-inverse`) or `positive` (`bg-pos-soft`)."

  attr :value_id, :string, default: nil, doc: "The `id` of the figure element."

  attr :spark_base, :string,
    default: nil,
    doc: "Internal, set by the card itself when it has `:back`: do not pass it."

  attr :gap, :boolean, default: true
  attr :loading, :boolean, default: false
  attr :live, :boolean, default: false, doc: "A `Live` chip beside the label."
  attr :live_label, :string, default: nil

  attr :open_label, :string,
    default: nil,
    doc:
      "`aria-label` of the round arrow button (28px) at the footer's right; no button without it."

  attr :on_open, :any, default: nil, doc: "Event name or `%JS{}` of the round button."

  attr :enter, :integer,
    default: nil,
    doc:
      "The position of the card in its group: the card enters with a stagger (`data-lu-enter`, `style=\"--i: N\"`, the `LedgerUI.Enter` hook). Needs an `id`. `nil`: no entry motion."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :figure,
    doc:
      "(`:value` would clash with the `value` attr.) In place of the figure (a `<.count_up>`); `prefix`, `unit`, `suffix` and the `:status` stay around it."

  slot :icon,
    doc:
      "An icon before the label: in a tinted chip, or bare (16px, `muted`) with `size=\"panelo\"`."

  slot :ring,
    doc:
      "`size=\"panelo\"`: at the right of the figure, in place of the bar sparkline (a 28px `<.progress_ring size=\"xs\" />`)."

  slot :label_extra, doc: "Content at the end of the label row (a small button, a hint)."

  slot :footer_action,
    doc:
      "A control (`<.select size=\"xs\">`, a small button) on the last row of the card, at the right, under a `border-line` divider. Not drawn when empty."

  slot :footer,
    doc: "A link or caption in the card's footer, after the delta and the comparison."

  slot :foot,
    doc:
      "`size=\"canvas\"`: the whole footer as free content (delta, legend, badges), in place of `delta`, `compare`, `legend` and `open_label`."

  slot :status, doc: "Beside the figure (a `<.badge>` such as `Na meta`)."

  slot :detail,
    doc: "A row between the figure and the mini chart (`Pior  Apex Indústria  2 de 6`)."

  slot :viz,
    doc:
      "The mini chart under the figure: `tick_strip`, `target_sparkline`, `segment_bar`, `countdown_bar`."

  slot :legend, doc: "Dots with a text in the footer, one per entry." do
    attr :tone, :string,
      doc: "`pos`, `warn`, `neg`, `info`, `neutral` or `c1`..`c5` (default `neutral`)."

    attr :label, :string, required: true
    attr :shape, :string, values: ~w(tick dot), doc: "`tick` (default, 3x10px) or `dot` (6px)."
  end

  slot :back,
    doc:
      "The back of the card: what the figure means. With it the card turns over (`rotateY`, 500ms) on hover, on keyboard focus and on a tap; `Esc` turns it back. Put `kpi_back_item/1` inside. Do not combine it with `on_click` (a tap triggers the click and does not turn the card) nor with `footer_action` / `on_open` (the front turns away on hover and hides those controls). Give each card a unique `id` when two can have the same label and value." do
    attr :title, :string,
      doc: "The title of the back (default: \"Reading\" / \"Leitura do indicador\")."

    attr :source, :string, doc: "Where the figure comes from, at the bottom left."
    attr :updated_at, :string, doc: "When it was updated, already formatted, at the bottom right."
  end

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def kpi_card(%{loading: true} = assigns) do
    assigns = I18n.texts(assigns, live_label: "kpi_card.live")

    tray? = assigns.frame == "tray" and assigns.tone == "default"

    assigns =
      assign(assigns,
        card:
          cond do
            tray? -> @card_tray
            assigns.size == "panelo" -> cx([@card_panelo, @card_tone_panelo[assigns.tone]])
            true -> cx([@card_base, @card_tone[assigns.tone]])
          end,
        body: if(tray?, do: @body_tray, else: @body),
        skel: @skel
      )

    ~H"""
    <section
      data-part="kpi-card"
      class={cx([@card, @class])}
      aria-busy="true"
      {@rest}
    >
      <div data-part="kpi-body" class={@body}>
        <span data-part="kpi-skeleton" class={@skel} style="width:40%"></span>
        <span data-part="kpi-skeleton" class={@skel} style="width:60%;height:32px"></span>
      </div>
    </section>
    """
  end

  def kpi_card(%{back: [back | _]} = assigns) do
    changed0 = Map.get(assigns, :__changed__)
    bid = if assigns.id, do: assigns.id <> "-back", else: "lu-kpi-back-" <> back_hash(assigns)

    assigns =
      assign(assigns,
        front: %{
          assigns
          | back: [],
            class: nil,
            rest: %{},
            id: nil,
            enter: nil,
            spark_base: assigns.id
        },
        wrap_rest: F.enter_rest(assigns.rest, assigns.enter, assigns.id, "kpi_card"),
        bid: bid,
        back_title: back[:title] || I18n.t("kpi_card.back_title", assigns.locale),
        back_source: back[:source],
        back_updated: back[:updated_at],
        back_slot: back,
        hint_label: I18n.t("kpi_card.back_hint", assigns.locale),
        flip_classes: @flip
      )

    # `front` is the whole card, so it stays changed; the back follows what it reads. The two texts
    # read the locale: without the `locale` attr that is the process locale (`put_locale/1`), which
    # the assigns do not show, so they are not settled then and go every time (a few bytes).
    by_locale =
      if assigns.locale, do: [back_title: [:back, :locale], hint_label: [:locale]], else: []

    assigns =
      settle(
        assigns,
        changed0,
        [
          wrap_rest: [:rest, :enter, :id],
          bid: [:id, :label, :value],
          back_source: [:back],
          back_updated: [:back],
          back_slot: [:back],
          flip_classes: []
        ] ++ by_locale
      )

    ~H"""
    <div
      id={@id}
      data-part="kpi-flip"
      class={cx([@flip_classes.wrap, @class])}
      tabindex="0"
      aria-describedby={@bid}
      phx-click={JS.toggle_attribute({"data-flipped", "true"})}
      phx-keydown={JS.set_attribute({"data-front", "true"})}
      phx-key="Escape"
      phx-blur={JS.remove_attribute("data-front") |> JS.remove_attribute("data-flipped")}
      {@wrap_rest}
    >
      <div data-part="kpi-flip-inner" class={@flip_classes.inner}>
        <div data-part="kpi-front" class={@flip_classes.front}>
          {kpi_card(@front)}
          <span
            data-part="kpi-flip-hint"
            title={@hint_label}
            aria-hidden="true"
            class={@flip_classes.hint}
          >
            <.icon name="refresh" size="sm" />
          </span>
        </div>
        <div id={@bid} data-part="kpi-back" class={@flip_classes.back}>
          <p data-part="kpi-back-title" class={@flip_classes.title}>
            <span class="flex-none">{@back_title}</span>
            <span :if={@label} class="min-w-0 truncate text-[#eef2f0]/60">{@label}</span>
          </p>
          <dl data-part="kpi-back-items" class="m-0 grid gap-2">{render_slot(@back_slot)}</dl>
          <p
            :if={@back_source || @back_updated}
            data-part="kpi-back-foot"
            class={@flip_classes.foot}
          >
            <span class="min-w-0 truncate">{@back_source}</span>
            <span class="flex-none">{@back_updated}</span>
          </p>
        </div>
      </div>
    </div>
    """
  end

  def kpi_card(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, live_label: "kpi_card.live")

    dtone = assigns.delta_tone || default_tone(assigns.trend)
    ui = assigns.tone
    tinted? = ui != "default"
    tray? = assigns.frame == "tray" and not tinted?
    badge? = assigns.variant == "badge"
    icon? = assigns.icon != []
    inline? = icon? and assigns.layout == "inline"
    canvas? = assigns.size == "canvas" and not tray?
    panelo? = assigns.size == "panelo" and not tray? and not badge?
    clickable? = assigns.on_click != nil

    # `:foot` is the whole footer: it takes the place of the footer slot and silences the rest.
    assigns =
      if canvas? and assigns.foot != [],
        do:
          assign(assigns,
            delta: nil,
            compare: nil,
            legend: [],
            open_label: nil,
            footer: assigns.foot
          ),
        else: assigns

    assigns =
      assigns
      |> assign(:canvas?, canvas?)
      |> assign(:panelo?, panelo?)
      |> assign(:clickable?, clickable?)
      |> assign(
        :classes,
        cx([
          cond do
            tray? -> @card_tray
            panelo? -> [@card_panelo, @card_tone_panelo[ui]]
            true -> [@card_base, @card_tone[ui]]
          end,
          clickable? && @click,
          clickable? && assigns.pressed == true && @pressed,
          assigns.class
        ])
      )
      |> assign(:dtone, dtone)
      |> assign(:badge?, badge?)
      |> assign(:inline?, inline?)
      |> assign(:body, body_class(tray?, canvas?, panelo?))
      |> assign(
        :footer_class,
        cx([
          footer_class(assigns.footer_layout, tray?, ui, canvas?, panelo?),
          clickable? && "relative z-10"
        ])
      )
      |> assign(:stack?, assigns.footer_layout == "stack")
      |> assign(:tone_class, @value_tones[assigns.value_tone])
      |> assign(:dot?, assigns.spark_variant != "corner")
      |> assign(
        :label_class,
        cx([
          cond do
            tray? -> @label_tray
            panelo? -> @label_panelo
            true -> @label
          end,
          if(panelo? and ui == "default", do: "text-muted", else: @label_tone[ui]),
          canvas? && ui == "default" && "text-[12.5px]! text-muted!"
        ])
      )
      |> assign(
        :arr_class,
        cx([
          "mt-0.5 ml-1",
          cond do
            tinted? -> "text-current"
            dtone == "error" -> "text-neg"
            true -> "text-accent-500"
          end
        ])
      )
      |> assign(:glyph, @arrows[assigns.trend])
      |> assign(:arrow_icon, @arrow_icons[assigns.trend])
      |> assign(:arrow_turn, @arrow_turn[assigns.trend])
      |> assign(:badge_color, @badge_colors[dtone])
      |> assign(:delta_class, delta_class(assigns.trend, dtone, tinted?, panelo?))
      |> assign(:chip, if(panelo?, do: @icon_panelo, else: @chip))
      |> assign(
        :chip_tone,
        cond do
          panelo? -> nil
          true -> (not tinted? && @chips[assigns.icon_tone]) || @ring_tone[ui]
        end
      )
      |> assign(
        :v_class,
        cx([
          cond do
            panelo? -> @value_panelo
            assigns.suffix != nil or assigns.status != [] -> @value_baseline
            true -> @value
          end,
          cond do
            panelo? -> @value_size_panelo
            canvas? -> @value_size_canvas
            true -> @value_size
          end,
          @value_ink[ui]
        ])
      )
      |> assign(:subtitle_class, @subtitle_tone[ui])
      |> assign(:legend_items, legend_items(assigns.legend))
      |> assign(
        :affix,
        cx([
          cond do
            panelo? -> @affix_panelo
            canvas? -> @affix_canvas
            true -> @affix
          end,
          @affix_tone[ui]
        ])
      )
      |> assign(:click_layer, if(clickable?, do: click_layer(assigns)))
      |> assign(
        :footer?,
        assigns.delta != nil or assigns.compare != nil or assigns.note != nil or
          assigns.open_label != nil or assigns.footer != [] or assigns.legend != []
      )
      |> assign(:spark_id, spark_id(assigns))
      |> assign(:spark?, assigns.spark != [] and assigns.progress == nil)
      |> assign(:progress_style, "width:#{assigns.progress || 0}%")
      |> assign(:count_class, @count)
      |> assign(:live_class, @live)
      |> assign(:live_dot, @live_dot)
      |> assign(:go, cx([@go, @go_tone[ui]]))
      |> assign(:root_rest, F.enter_rest(assigns.rest, assigns.enter, assigns.id, "kpi_card"))

    # A new value, label or slot must not send the classes again.
    assigns =
      settle(assigns, changed0,
        canvas?: [:size, :frame, :tone],
        panelo?: [:size, :frame, :tone, :variant],
        clickable?: [:on_click],
        click_layer: [:on_click, :pressed, :label],
        classes: [:class, :tone, :frame, :on_click, :pressed, :size, :variant],
        dtone: [:delta_tone, :trend],
        badge?: [:variant],
        inline?: [:icon, :layout],
        body: [:frame, :tone, :size, :variant],
        footer_class: [:footer_layout, :tone, :frame, :size, :on_click, :variant],
        stack?: [:footer_layout],
        tone_class: [:value_tone],
        dot?: [:spark_variant],
        label_class: [:tone, :frame, :size, :variant],
        arr_class: [:dtone, :tone],
        glyph: [:trend],
        arrow_icon: [:trend],
        arrow_turn: [:trend],
        badge_color: [:dtone],
        delta_class: [:trend, :dtone, :tone, :size, :frame, :variant],
        chip: [:size, :frame, :variant],
        chip_tone: [:icon_tone, :tone, :size, :frame, :variant],
        v_class: [:tone, :suffix, :status, :size, :frame, :variant],
        subtitle_class: [:tone],
        legend_items: [:legend],
        affix: [:tone, :size, :frame, :variant],
        footer?: [:delta, :compare, :note, :open_label, :footer, :legend, :foot, :size, :frame],
        spark_id: [:id, :spark_base, :label, :value],
        spark?: [:spark, :progress],
        progress_style: [:progress],
        count_class: [],
        live_class: [],
        live_dot: [],
        go: [:tone],
        root_rest: [:rest, :enter, :id]
      )

    ~H"""
    <section
      id={@id}
      data-part="kpi-card"
      data-size={(@canvas? && "canvas") || (@panelo? && "panelo")}
      class={@classes}
      {@root_rest}
    >
      <div data-part="kpi-body" class={@body}>
        <Sparkline.sparkline
          :if={@spark? and not @panelo?}
          id={@spark_id}
          values={@spark}
          color="primary"
          variant={if @canvas?, do: "canvas", else: @spark_variant}
          dot={@dot? and not @canvas?}
          data-spark=""
        />
        <div
          :if={@badge? and @inline?}
          data-part="kpi-inline"
          class="flex flex-wrap items-center gap-3"
        >
          <span data-part="kpi-icon" class={cx([@chip, @chip_tone])}>{render_slot(@icon)}</span>
          <div data-part="kpi-text" class="flex flex-col gap-1">
            <span data-part="kpi-label" class={@label_class}>{@label}<span
              :if={@label_extra != []}
              data-part="kpi-label-extra"
              class="ml-auto"
            >{render_slot(@label_extra)}</span></span>
            <.figure
              affix={@affix}
              arr_class={@arr_class}
              arrow={@arrow}
              arrow_icon={@arrow_icon}
              arrow_turn={@arrow_turn}
              badge?={@badge?}
              count={@count}
              count_class={@count_class}
              delta={@delta}
              glyph={@glyph}
              prefix={@prefix}
              tone_class={@tone_class}
              unit={@unit}
              suffix={@suffix}
              status={@status}
              v_class={@v_class}
              value={@value}
              figure={@figure}
              value_id={@value_id}
            />
          </div>
        </div>
        <%= if @badge? and not @inline? do %>
          <span data-part="kpi-label" class={@label_class}>
            <span :if={@icon != []} data-part="kpi-icon" class={cx([@chip, @chip_tone])}>{render_slot(@icon)}</span>{@label}<span
              :if={@label_extra != []}
              data-part="kpi-label-extra"
              class="ml-auto"
            >{render_slot(@label_extra)}</span>
          </span>
          <.figure
            affix={@affix}
            arr_class={@arr_class}
            arrow={@arrow}
            arrow_icon={@arrow_icon}
            arrow_turn={@arrow_turn}
            badge?={@badge?}
            count={@count}
            count_class={@count_class}
            delta={@delta}
            glyph={@glyph}
            prefix={@prefix}
            tone_class={@tone_class}
            unit={@unit}
            suffix={@suffix}
            status={@status}
            v_class={@v_class}
            value={@value}
            figure={@figure}
            value_id={@value_id}
          />
        <% end %>
        <div
          :if={not @badge?}
          data-part="kpi-main"
          class={[
            "relative flex flex-col",
            cond do
              !@gap -> "gap-0"
              @panelo? -> "gap-3"
              true -> "gap-2.5"
            end,
            @viz != [] && "flex-1"
          ]}
        >
          <span data-part="kpi-label" class={@label_class}>
            <span :if={@icon != []} data-part="kpi-icon" class={cx([@chip, @chip_tone])}>{render_slot(@icon)}</span>{if !@subtitle,
              do: @label}<span
              :if={@subtitle}
              data-part="kpi-heading"
              class="flex min-w-0 flex-col"
            ><span data-part="kpi-title" class="text-sm text-ink">{@label}</span><span
              data-part="kpi-subtitle"
              class={["text-[12.5px] leading-4 font-normal", @subtitle_class]}
            >{@subtitle}</span></span><span
              :if={@live}
              data-part="kpi-live"
              class={@live_class}
            ><span data-part="kpi-live-dot" class={@live_dot}></span>{@live_label}</span><span
              :if={@label_extra != []}
              data-part="kpi-label-extra"
              class="ml-auto"
            >{render_slot(@label_extra)}</span>
          </span>
          <.figure
            :if={not @panelo?}
            affix={@affix}
            arr_class={@arr_class}
            arrow={@arrow}
            arrow_icon={@arrow_icon}
            arrow_turn={@arrow_turn}
            badge?={@badge?}
            count={@count}
            count_class={@count_class}
            delta={@delta}
            glyph={@glyph}
            prefix={@prefix}
            tone_class={@tone_class}
            unit={@unit}
            suffix={@suffix}
            status={@status}
            v_class={@v_class}
            value={@value}
            figure={@figure}
            value_id={@value_id}
          /><div
            :if={@panelo?}
            data-part="kpi-row"
            class="flex items-end justify-between gap-3"
          >
            <.figure
              affix={@affix}
              arr_class={@arr_class}
              arrow={false}
              arrow_icon={@arrow_icon}
              arrow_turn={@arrow_turn}
              badge?={@badge?}
              count={@count}
              count_class={@count_class}
              delta={@delta}
              glyph={@glyph}
              prefix={@prefix}
              tone_class={@tone_class}
              unit={@unit}
              suffix={@suffix}
              status={@status}
              v_class={@v_class}
              value={@value}
              figure={@figure}
              value_id={@value_id}
            />
            <Sparkline.sparkline
              :if={@spark? and @ring == []}
              id={@spark_id}
              values={@spark}
              variant="bars"
              data-spark=""
            />
            <span :if={@ring != []} data-part="kpi-ring" class="inline-flex flex-none">{render_slot(
              @ring
            )}</span>
          </div>
          <div
            :if={@progress}
            data-part="kpi-meter"
            class="h-2 overflow-hidden rounded-xs bg-sunken"
            role="progressbar"
            aria-valuemin="0"
            aria-valuemax="100"
            aria-valuenow={@progress}
          >
            <i
              data-part="kpi-meter-bar"
              class="block h-full rounded-xs bg-accent-500"
              style={@progress_style}
            ></i>
          </div>
          <span :if={@caption} data-part="kpi-caption" class="text-xs leading-4 text-muted">{@caption}</span><span
            :if={@detail != []}
            data-part="kpi-detail"
            class="flex items-center gap-2 text-[13px] text-muted"
          >{render_slot(@detail)}</span><span
            :if={@viz != []}
            data-part="kpi-viz"
            class="mt-auto flex items-end"
          >{render_slot(@viz)}</span>
        </div>
      </div>
      <div :if={@footer?} data-part="kpi-footer" class={@footer_class}>
        <%= if @badge? do %>
          <Badge.badge :if={@delta} canvas color={@badge_color}>{@delta}</Badge.badge>
        <% else %>
          <span :if={@delta} data-part="kpi-delta" class={@delta_class}>{@delta}</span>
        <% end %>
        <span :if={@note || @compare} data-part="kpi-compare">{@note || @compare}</span><span
          :if={@legend != []}
          data-part="kpi-legend"
          class="flex flex-wrap items-center gap-x-3.5 gap-y-1 text-xs"
        >
          <span
            :for={l <- @legend_items}
            :key={l.key}
            data-part="kpi-legend-item"
            class="inline-flex items-center gap-1.5"
          >
            <i data-part="kpi-legend-mark" data-tone={l.tone} class={l.mark}></i>{l.label}
          </span>
        </span>
        {render_slot(@footer)}
        <span :if={@open_label && !@stack?} class="min-w-0 flex-1"></span>
        <button
          :if={@open_label}
          data-part="kpi-open"
          aria-label={@open_label}
          class={if @stack?, do: [@go, "self-end"], else: @go}
          type="button"
          phx-click={@on_open}
        >
          <.icon name="arrow-right" size="sm" />
        </button>
      </div><div
        :if={@footer_action != []}
        data-part="kpi-footer-action"
        class="mt-auto flex items-center justify-end gap-2 border-t border-line pt-3"
      >
        {render_slot(@footer_action)}
      </div>{@click_layer}
    </section>
    """
  end

  # The native button laid over the card (a rendered value, so the default markup gets no new node).
  defp click_layer(assigns) do
    ~H"""
    <button
      type="button"
      data-part="kpi-click"
      aria-label={@label}
      aria-pressed={@pressed != nil && to_string(@pressed)}
      phx-click={@on_click}
      class="absolute inset-0 size-full cursor-pointer rounded-[inherit] border-0 bg-transparent p-0 outline-none"
    ></button>
    """
  end

  defp body_class(true, _canvas?, _panelo?), do: @body_tray
  defp body_class(false, _canvas?, true), do: @body_panelo
  defp body_class(false, true, false), do: @body_canvas
  defp body_class(false, false, false), do: @body

  defp footer_class(layout, true, _ui, _canvas?, _panelo?),
    do: if(layout == "stack", do: @footer_tray_stack, else: @footer_tray)

  defp footer_class(_layout, false, ui, _canvas?, true),
    do: cx([@footer_panelo, @footer_tone_canvas[ui]])

  defp footer_class(_layout, false, ui, true, false),
    do: cx([@footer_canvas, @footer_tone_canvas[ui]])

  defp footer_class(layout, false, ui, false, false) do
    cx([
      if(layout == "stack", do: @footer_stack, else: @footer),
      @footer_tone[ui]
    ])
  end

  # The big number with its prefix, unit and arrow.
  defp figure(assigns) do
    ~H"""
    <span data-part="kpi-value" id={if !@badge?, do: @value_id} class={@v_class}>
      <%= if @badge? do %>
        <sup data-part="kpi-prefix" class={@affix}>{@prefix}</sup><b
          :if={@count && @figure == []}
          data-part="kpi-count"
          class={cx(["font-semibold", @count_class, @tone_class])}
          style={"--to:#{@count}"}
        ></b><b
          :if={!@count && @figure == []}
          data-part="kpi-number"
          id={@value_id}
          class={cx(["font-semibold", @tone_class])}
        >{@value}</b>{render_slot(@figure)}<span
          data-part="kpi-unit"
          class={@affix}
        >{@unit}</span><span :if={@arrow} data-part="kpi-arrow" class={[@arr_class, "text-[18px]"]}>{@glyph}</span>
      <% else %>
        <sup :if={@prefix} data-part="kpi-prefix" class={@affix}>{@prefix}</sup><.number
          value={@value}
          figure={@figure}
          tone_class={@tone_class}
        /><span
          :if={@unit}
          data-part="kpi-unit"
          class={@affix}
        >{@unit}</span><span :if={@delta != nil and @arrow} data-part="kpi-arrow" class={@arr_class}><.icon
          name={@arrow_icon}
          size="md"
          class={@arrow_turn}
        /></span><span
          :if={@suffix}
          data-part="kpi-suffix"
          class="ml-1.5 font-sans text-[13px] leading-none font-normal tracking-normal text-muted"
        >{@suffix}</span><span
          :if={@status != []}
          data-part="kpi-status"
          class="ml-2 inline-flex self-center font-sans text-base leading-none font-normal tracking-normal"
        >{render_slot(@status)}</span>
      <% end %>
    </span>
    """
  end

  # The figure of the canvas card; bare text unless a tone asks for a span.
  defp number(%{figure: [_ | _]} = assigns) do
    ~H|<span :if={@tone_class} data-part="kpi-number" class={@tone_class}>{render_slot(@figure)}</span>{if !@tone_class,
  do: render_slot(@figure)}|
  end

  defp number(assigns) do
    ~H|<span :if={@tone_class} data-part="kpi-number" class={@tone_class}>{@value}</span>{if !@tone_class,
  do: @value}|
  end

  defp legend_items(legend) do
    legend
    |> Enum.with_index()
    |> Enum.map(fn {l, i} ->
      tone = F.tone(l[:tone])

      %{
        key: i,
        tone: tone,
        label: l.label,
        mark: cx([@legend_shape[l[:shape] || "tick"] || @legend_shape["tick"], F.bg(tone)])
      }
    end)
  end

  defp default_tone("up"), do: "success"
  defp default_tone("down"), do: "error"
  defp default_tone(_), do: "neutral"

  # the colour and the triangle of the delta: good news is green (up) or red (down), bad news up is red
  # on a tinted card the delta takes the card's text colour (the green and red do not hold on it)
  defp delta_class(_trend, dtone, tinted?, true) do
    cx([
      "text-[12.5px] font-medium tabular-nums",
      !tinted? && dtone == "success" && "text-tone-green-fg",
      !tinted? && dtone == "error" && "text-tone-red-fg"
    ])
  end

  defp delta_class(trend, dtone, tinted?, false), do: delta_class(trend, dtone, tinted?)

  defp delta_class("flat", _, _), do: cx([@delta, @tri_flat])
  defp delta_class(_, "neutral", _), do: cx([@delta, @tri_flat])
  defp delta_class(_, "success", tinted?), do: cx([@delta, !tinted? && "text-pos", @tri_up])

  defp delta_class("down", "error", tinted?),
    do: cx([@delta, !tinted? && "text-neg", @tri_down])

  defp delta_class(_, "error", tinted?), do: cx([@delta, !tinted? && "text-neg", @tri_up])

  @doc """
  One block of the back of a `kpi_card/1` (`:back`): a faint label over at most two lines of text.

      <:back source="Preço de venda − custo" updated_at="atualizado 09:40">
        <.kpi_back_item label="Por que está assim">Desconto acima da tabela em 14 pedidos.</.kpi_back_item>
        <.kpi_back_item label="O que fazer">Revisar a regra de coeficiente.</.kpi_back_item>
      </:back>
  """
  attr :label, :string, required: true
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def kpi_back_item(assigns) do
    ~H"""
    <div data-part="kpi-back-item" class={@class} {@rest}>
      <dt class="text-[11.5px] leading-[14px] text-[#eef2f0]/60">{@label}</dt>
      <dd class="m-0 mt-px line-clamp-2 text-[13px] leading-[17px]">{render_slot(@inner_block)}</dd>
    </div>
    """
  end

  defp back_hash(a), do: Integer.to_string(:erlang.phash2({a.label, a.value}))

  # `spark_base` is the id of the wrapper when the card has `:back` (its front is drawn without an id). Internal: set only by the `:back` clause.
  defp spark_id(a) do
    case a.spark_base || a.id do
      nil -> "lu-kpi-" <> Integer.to_string(:erlang.phash2({a.label, a.value}))
      id -> id <> "-spark"
    end
  end
end
