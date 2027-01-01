---
name: ledger-ui-chart
description: >-
  Working on the Ledger UI component chart (line_chart, donut_chart, waterfall_chart, bar_chart, cohort_heatmap, bar_list, heatmap, chart) in the ledger_ui repo: Charts drawn by the package itself, as SVG (axis labels, grid lines, legend, tooltips, light and dark).
disable-model-invocation: true
---

# LedgerUI.Components.Chart

Components: `<.line_chart>`, `<.donut_chart>`, `<.waterfall_chart>`, `<.bar_chart>`, `<.cohort_heatmap>`, `<.bar_list>`, `<.heatmap>`, `<.chart>`. Source: `lib/ledger_ui/components/chart.ex`.

## How it works

Charts drawn by the package itself, as SVG (axis labels, grid lines, legend, tooltips, light and dark). Styled only with Tailwind utilities: series take their colour from the chart tokens (`--lu-chart-1` ... `--lu-chart-5`, derived from the accent) or from the `color` you give, so a theme recolours them. Old names such as `var(--chart-3)` and `var(--accent)` are read as the `--lu-` tokens.

- Source: `lib/ledger_ui/components/chart.ex`
- Hooks: `LedgerUI.Chart`, `LedgerUI.DonutChart`, `LedgerUI.LineChart`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Chart`).
- Hook `LedgerUI.Chart` is heavy, not in `"ledger_ui/core"`: `import Chart from "ledger_ui/hooks/chart"` and register `"LedgerUI.Chart": Chart` next to `Hooks` (the full `"ledger_ui"` entry includes it).
- Hook `LedgerUI.DonutChart` is heavy, not in `"ledger_ui/core"`: `import DonutChart from "ledger_ui/hooks/donut_chart"` and register `"LedgerUI.DonutChart": DonutChart` next to `Hooks` (the full `"ledger_ui"` entry includes it).
- Hook `LedgerUI.LineChart` is heavy, not in `"ledger_ui/core"`: `import LineChart from "ledger_ui/hooks/line_chart"` and register `"LedgerUI.LineChart": LineChart` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

Charts drawn by the package itself, as SVG (axis labels, grid lines, legend, tooltips, light and
dark). Styled only with Tailwind utilities: series take their colour from the chart tokens
(`--lu-chart-1` ... `--lu-chart-5`, derived from the accent) or from the `color` you give, so a theme
recolours them. Old names such as `var(--chart-3)` and `var(--accent)` are read as the `--lu-` tokens.

The look-alike canvas charts are rendered **on the server**, so they show without JavaScript; a small
hook only adds the hover guide and tooltip:

  * `line_chart/1` (hook `LedgerUI.LineChart`): lines and areas, with head, legend and tooltip.
    The server draws the SVG at `width`; the hook then measures the container (`ResizeObserver`)
    and lays the same geometry out at the real width, so axis text and strokes stay at their CSS
    size on any screen. The lines draw in once on mount (no loop; not with
    `prefers-reduced-motion`). A series with `dash_style: "ghost"` is the dashed comparison one (hollow
    end point). The SVG takes the keyboard: `ArrowLeft`/`ArrowRight` move the guide point by point,
    `Home`/`End` jump to the ends and `Escape` hides it.
  * `donut_chart/1` (hook `LedgerUI.DonutChart`): the ring and its plan rows.
  * `waterfall_chart/1`: floating steps and totals.
  * `bar_chart/1`: the column strip (`lu-bars`). Bars outside the highlight are `line-strong`.
    `inner_labels` writes a tag inside each bar (only when it is 28px or taller), `peak_tag` puts a
    tag over the highlight bar and `overlay` draws a smooth curve over the bars. `shape="capsule"`,
    `pattern="hatched"`, `marker`, `highlight_tone="brand"` and `reference` draw the columns of the
    financial overview.
  * `cohort_heatmap/1`: the retention grid.
  * `bar_list/1` and `heatmap/1`: a ranking over tracks and a grid of dots. `bar_list` has
    `label_position="inside"`: a 38px track with the label and the value inside the bar.

`chart/1` is the generic, options-driven chart (an ApexCharts-shaped subset: `line`, `area`,
`bar`, `donut`/`pie`) drawn by the `LedgerUI.Chart` hook into an element LiveView leaves alone.

Cards, headers and segmented controls around a chart are separate components; these functions
render only the chart (and, for `line_chart/1`, its head and legend).

## `<.line_chart>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `labels` | `:list` | `[]` | X axis labels, one per point. |
| `series` | `:list` | `[]` | `[%{name: .., values: [..], area: bool \| %{opacity: n}, dashed: bool, dash_style: "default" \| "report", color: css, band: %{lower: [..], upper: [..]}, band_opacity: n, band_label: text}]`. A `nil` in `values` is a point without data: the line breaks there (no 0 is drawn), the area does not fill it and the default tooltip shows an em dash. `area: true` is a flat fill of the series colour at 12%; `area: %{opacity: .16}` sets the opacity. `dash_style: "ghost"` is the comparison series of the Panelo chart: dashed `5 5` at 1.5px in `chart-ghost` (the colour when none is given), with a hollow end point (the current series has the solid one), a dashed legend swatch and a `ghost` dot in the tooltip. `dash_style: "report"` draws a dashed series at 2px with a `5 5` dash and its legend dash and hover dot in the series colour. `stroke: "brand"` draws the line in the brand gradient, from `ink` at the left to the accent, with an accent area that fades to nothing (`area: %{opacity: n}` sets its top). `band` is an uncertainty band (same length as `values`, `nil` outside it) drawn behind the lines, with a legend item `band_label` (default: the translated "Uncertainty band"). Without series only the empty container is rendered. |
| `min` | `:any` | `nil` | Lowest value of the axis (default: lowest of the data). |
| `max` | `:any` | `nil` |  |
| `ticks` | `:integer` | `4` | Gaps of the Y axis (`ticks + 1` grid lines). |
| `label_every` | `:integer` | `1` | Draw one X label every N points. |
| `axis_width` | `:integer` | `nil` | Left margin of the plot (room for the Y labels), in px. Default: the width of the longest Y label (at least 46). |
| `axis_side` | `:string` | `"start"` | `start`, `end` - Side of the Y labels: `start` (left) or `end`, flush with the right edge; the margins of the plot follow (`axis_width` is then the right one). |
| `x_focus` | `:string` | `"text"` | `text`, `box` - How the X label of the point in focus (the `pin`, or the one under the pointer) is marked: `text` makes it bold, `box` also draws a bordered box around it. With `box`, a point whose label is not drawn (`label_every`) marks the one before it, e.g. the month of a day. |
| `split` | `:any` | `nil` | `%{at: index, before: "realizado", after: "projeção"}`: a dashed vertical line between the points `at` and `at + 1`, with a text on each side (default: the translated "actual" / "projection"). |
| `bands` | `:list` | `[]` | Vertical bands over the plot, on the X axis: `[%{from: 3, to: 5, tone: "neg"}]`. `from` / `to` are point indexes (inclusive; `from == to` is a band one slot wide); `tone` is `neg`, `warn`, `pos` or `info` (default); `opacity` defaults to `.15`. Drawn behind the lines, as `data-part="line-chart-range"` (not to be confused with the uncertainty `band` of a series). |
| `width` | `:integer` | `nil` | Fixed width of the server-rendered SVG, in px. Default (`nil`): fluid, the chart takes the width of its container from the first paint (the SVG is stretched, its height is `height`, strokes keep their CSS width, and the texts and end points show once the hook has measured the container, so nothing jumps). In the browser the hook re-lays the chart to the measured width of its container, so text and strokes keep their CSS size. |
| `height` | `:integer` | `250` | Height of the chart in CSS pixels (the same on the server and after the hook measured). |
| `label` | `:string` | `nil` | `aria-label` of the SVG. |
| `title` | `:string` | `nil` | Heading of the chart, in the row above it; the legend sits at its right (`legend_position="end"`) or right after it (`"start"`). |
| `head` | `:string` | `nil` | Big figure above the chart (`+$70,320`). |
| `head_size` | `:string` | `"lg"` | `lg`, `md` - `lg`: 30px figure; `md`: 24px (the report card). |
| `sub` | `:string` | `nil` | Muted text after the figure (`since January`). |
| `legend` | `:any` | `:auto` | `:auto` (default; also `true`): legend only with more than one series, with a band legend item or with `legend_note`. `:always`: legend even with a single series. `:never` (or `false`): no legend. The strings `"auto"`, `"always"` and `"never"` are accepted. |
| `legend_position` | `:string` | `"end"` | `end`, `start` - Where the legend goes in the row of `title` / `head`: `end` (default) at the right edge, `start` right after the title. |
| `legend_note` | `:string` | `nil` | Free text in muted after the legend items (same size as the legend), e.g. `"No projection · 7 months of history"`. With `legend: :auto` it makes the legend show; `:never` hides it. |
| `sub_delta` | `:string` | `nil` | A change after the muted text (`+12,4%`), in bold and colored by `sub_delta_tone`. |
| `sub_delta_tone` | `:string` | `"pos"` | `pos`, `neg` |
| `pin` | `:integer` | `nil` | Index whose guide and tooltip stay visible. |
| `axis_format` | `:any` | `&LedgerUI.Components.Chart.kilo/1` | Function of a value for the Y labels. |
| `value_format` | `:any` | `&LedgerUI.Components.Chart.money/1` | Function of a value for the tooltip. |
| `tip` | `:any` | `nil` | Function of an index returning tooltip rows `[[name, value, kind]]`. |
| `tip_title` | `:any` | `nil` | Function of an index returning the tooltip title. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:sub_content>` - Rich content after `sub` (before the delta), e.g. a coloured change in the middle of the text.

## `<.donut_chart>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `segments` | `:list` | `[]` | `[%{name: .., value: number, color: css, display: "$96,900"}]`. Empty: only the container. |
| `center_label` | `:string` | `nil` |  |
| `center_value` | `:string` | `nil` |  |
| `center_upcase` | `:boolean` | `false` | Write the centre label in capitals (`JAN-OUT/2026`). |
| `center_size` | `:string` | `"md"` | `md`, `sm` - `md`: 24px centre value; `sm`: 19px (the report card). |
| `label` | `:string` | `nil` |  |
| `layout` | `:string` | `"stack"` | `stack`, `side` - `stack`: the ring centred, the rows below. `side`: the ring on the left and the rows on the right (they wrap below when there is no room); the rows take the report canvas style. |
| `size` | `:integer` | `180` | Side of the ring, in px. |
| `thickness` | `:integer` | `14` | Stroke width of the ring, in px. |
| `percent_precision` | `:integer` | `1` | Decimals of the share (`0`: `52%`). The separator follows the locale (`52,1%` in `pt_BR`). |
| `rows_style` | `:string` | `nil` | `nil`, `default`, `canvas` - Look of the plan rows: `canvas` is the report one (no divider on the first row, 13px, 7px padding); default: `canvas` with `layout="side"`, `default` otherwise. |
| `rows` | `:boolean` | `true` | Draw the plan rows (name, value and share) under the ring. |
| `loop` | `:boolean` | `false` | The canvas loop: the ring fades in and spins in again every 7s (`mo-donut`, `mo-dspin`). |
| `value_format` | `:any` | `&LedgerUI.Components.Chart.money/1` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.waterfall_chart>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `steps` | `:list` | `[]` | `[%{name:, value:, label:, color:, total: bool}]`: a step moves the running total, `total` starts from zero. |
| `max` | `:integer` | `30000` | Top of the Y axis. |
| `ticks` | `:integer` | `3` | Gaps of the Y axis. |
| `label` | `:string` | `nil` | `aria-label` of the SVG. |
| `axis_format` | `:any` | `&LedgerUI.Components.Chart.wf_axis/1` |  |
| `loop` | `:boolean` | `false` | The canvas demo: the bars grow again and again (`mo-bar`) instead of once. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.bar_chart>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `values` | `:list` | `[]` | One number per bar. |
| `data` | `:list` | `[]` | The bars as `{label, value}` tuples or `%{label:, value:}` maps, in place of `values` and `labels`. |
| `max` | `:any` | `nil` | The value of a full-height bar (the highest value, or 100 when it is lower, by default). |
| `labels` | `:list` | `[]` | Labels in a row under the bars. |
| `titles` | `:list` | `[]` | `title` (hover text) of each bar. |
| `highlight` | `:any` | `:last` | Index of the highlighted bar, or its label (`:last`, `nil` for none). |
| `tones` | `:list` | `[]` | A tone per bar, parallel to the data (`nil` or a missing entry: the default colour): `"warn"` (amber), `"muted"` (sunken with a border), `"pos"`, `"neg"`, `"accent"`, `"soft"` (accent at 55%) or `"hatched"` (diagonal stripes, for what is still open), `"ghost"` (a soft grey that ends in a touch of the accent), `"brand"` (the brand gradient, upright) or a tone colour (`"blue"`...). With `data` maps the same goes in a `tone:` key of each item (`%{label: "Jan", value: 3, tone: "warn"}`); `tones` wins when both are given. A tone beats `highlight` on that bar; the other bars still follow `highlight`. |
| `series` | `:list` | `[]` | Stacked columns: `[%{name: "Mercadorias", values: [..], tone: "yellow"}]`, the first series at the bottom of each column. `values` and `data` are then ignored: a column is as tall as the sum of its series (`max` still sets the full height). `tone` is any of `tones` plus `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` (default `accent`). A zero or `nil` takes no space. Only the `highlight` column is drawn in the tones; the others in `line-strong` (`highlight: nil` colours them all). `titles` and `value_labels` are of the whole column. |
| `legend` | `:boolean` | `false` | Legend of the `series` under the bars (a swatch in the tone of each one and its name). |
| `today` | `:any` | `nil` | Index of the column (or its label) outlined as "today" (2px of `ink`, 2px apart; `data-today`). |
| `value_labels` | `:boolean` | `false` | Writes the value above each bar (`data-part="bar-chart-value"`), formatted by `y_format` (default: the number, with a decimal comma). |
| `shape` | `:string` | `"round"` | `round`, `square`, `soft`, `capsule` - Corners of a bar: `round` (6 at the top, 3 at the base), `square` (2), `soft` (4 at the top, none at the base) or `capsule` (fully round at both ends, 28px wide and centred in its column; the labels go under the columns, and with `value_labels` the one of the highlight is a pill). |
| `pattern` | `:string` | `nil` | `nil`, `hatched` - `hatched`: diagonal stripes over every bar, whatever its tone (the `"hatched"` tone is stripes with no colour under them). |
| `marker` | `:boolean` | `false` | A small light mark at the top of each bar (when it is at least 20px tall). |
| `highlight_tone` | `:string` | `nil` | Tone of the highlight bar, any of `tones` (default `accent`): `"brand"` is the brand gradient. |
| `rest_tone` | `:string` | `nil` | Tone of the bars outside the highlight, any of `tones` (default: `line-strong`), e.g. `"ghost"`. |
| `highlight_wide` | `:boolean` | `false` | The highlight bar is a little wider than the others (42px in a `capsule`, 6px more otherwise). |
| `reference` | `:any` | `nil` | A dashed horizontal line on the scale of the bars: `%{value: 367, label: "Average R$ 367"}`, or a list of them. The label is a tag over the chart. A value over the bars stretches the scale; one outside a scale you fixed (`max`, `y_ticks`) is not drawn. |
| `gap` | `:string` | `"2.5"` | `1`, `1.5`, `2`, `2.5`, `3`, `4` - Space between the bars, in Tailwind steps (`2.5` is 10px, `2` is 8px). |
| `labels_under` | `:boolean` | `false` | Puts each label in a column of the same grid as the bars (centred under its bar) instead of spreading them with `justify-between`. |
| `loop` | `:boolean` | `false` | The canvas loop: the bars grow from the baseline in turn (`mo-bar`, 6s, 80ms apart). |
| `y_axis` | `:boolean` | `false` | Draws value labels to the left, at the bar heights, on "nice" ticks computed from the highest value (or `max`). The top tick is then the full height of the strip. |
| `y_ticks` | `:list` | `nil` | Explicit tick values (`[0, 1, 2]`); implies `y_axis`. The highest tick is the full height of the strip. |
| `y_format` | `:any` | `nil` | Label format of the ticks: a 1-arity function (`&Chart.format_k/1`) or the name of a kit formatter (`"thousands_br"`, `"k"`, `"brl_thousands"`, `"brl_full"`), computed on the server. Default: the number, with a decimal comma. |
| `y_grid` | `:boolean` | `false` | Horizontal grid lines at the ticks (needs `y_axis` or `y_ticks`). |
| `inner_labels` | `:list` | `[]` | One text per bar (`nil` = none), written inside it, centred, in a 12px / 600 tag (`data-part="bar-chart-inner-label"`): `bg-panel` with `ink` on the highlight, hatched and tone bars, `inverse` / `on-inverse` on the neutral (`line-strong`) ones. The tag only shows when the bar is at least 28px tall: the server knows the height of a strip in `px` (the default 140px or `height: "300px"`); with another unit the tag is always drawn. |
| `peak_tag` | `:string` | `nil` | Text of the tag over the highlight bar (`"R$ 24k"`, `data-part="bar-chart-peak-tag"`): 24px tall, 8px radius, `accent` at 18% over `panel`, text `accent-ink` 12.5px / 600. No highlight bar, no tag. |
| `overlay` | `:list` | `[]` | Values (one per bar, on the same scale as the bars) of a smooth curve (cubic) drawn over the bars, in `ink` at 45%, 1.6px (`data-part="bar-chart-overlay"`). It goes through the middle of each bar; with `loop` it is drawn again and again (`mo-draw`), otherwise it is wiped in once like the lines of `line_chart/1`. `nil` entries are skipped. |
| `height` | `:any` | `nil` | CSS height of the strip (`120px`). |
| `width` | `:any` | `nil` | CSS width of the strip. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.cohort_heatmap>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `columns` (required) | `:list` |  | Header labels (`M0`, `M1`...). |
| `rows` (required) | `:list` |  | `[%{label: "Jan", values: [100, 94, nil, ...]}]`; `nil` is an empty cell. |
| `thresholds` | `:list` | `~c"VZ^d"` | Lower bounds of levels 2 to 5. |
| `suffix` | `:string` | `"%"` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.bar_list>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` | The list's `aria-label`. |
| `max` | `:any` | `nil` | The amount of a full track (the largest `amount` by default). |
| `label_position` | `:string` | `"above"` | `above`, `inside` - `above` (default): label and value over a thin track. `inside`: a 38px track with a 10px radius, the bar in `accent` at 22% over `panel`, the label (13.5px / 500) at the left and the value (600, tabular) at the right, both inside. The bar grows from the left (`scale-x`, 80ms apart from row to row; none with `motion-reduce`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:item>` (required) - attrs: `label` (required), `value` (required), `amount` (required)

## `<.heatmap>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"dots"` | `dots`, `grid` - `dots`: the round map of `levels` (activity). `grid`: the hour x day map of the Panelo analytics: 18px cells with a 4px corner, row labels on the right, column labels below, the scale in `accent-500` and a forecast in grey. |
| `levels` | `:list` | `[]` | `dots`: one level per cell, 0 to 4, row by row. |
| `rows` | `:list` | `[]` | `grid`: one list per row, top to bottom, with one number per column, `0..100` (the share of the accent mixed into the empty colour) or `nil` (no data: the empty cell). |
| `row_labels` | `:list` | `[]` | `grid`: the label at the right of each row (`19h`). |
| `col_labels` | `:list` | `[]` | `grid`: the label under each column (`seg 2`). |
| `forecast_from` | `:integer` | `nil` | `grid`: index of the first forecast column; from there the cells are grey (`chart-ghost` over the empty colour) instead of the accent. |
| `columns` | `:integer` | `20` |  |
| `size` | `:integer` | `12` | The cell size in pixels. |
| `shape` | `:string` | `"round"` | `round`, `square` |
| `label` (required) | `:string` |  | What the map shows, for assistive technology. |
| `titles` | `:list` | `nil` | A `title` per cell (row by row). |
| `less` | `:string` | `nil` | Text before the scale; no scale without it. |
| `more` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.chart>`

The generic, options-driven chart: ApexCharts-shaped options drawn as SVG by the `LedgerUI.Chart`
hook (supported subset only; everything else is ignored).

## Stacked bars

`chart: %{type: "bar", stacked: true}` with several series piles the series up, in order, from the
baseline (bottom to top for columns, left to right with `plotOptions: %{bar: %{horizontal: true}}`).
Each segment is its own `rect` with `data-part="chart-stack-segment"` (`data-series`, `data-index`).
Positive values pile up from 0, negative ones down from 0; the axis spans the stack totals (its top is raised to a round step) unless
`yaxis.min`/`max` are given. `plotOptions.bar.borderRadius` rounds only the outermost segment
(default: square).

    <.chart id="seg" options={%{
      chart: %{type: "bar", stacked: true, height: 280},
      series: [%{name: "Loja", data: [12, 18]}, %{name: "Online", data: [7, 9]}],
      xaxis: %{categories: ["Jan", "Fev"]}
    }} />

## Range band on the X axis

`annotations: %{xaxis: [%{x: "Mar", x2: "Mai", tone: "neg", label: %{text: "Ruptura"}}]}` draws a
translucent rectangle (`data-part="chart-band"`, opacity `.15`, `opacity` overrides it) behind the
series. `x`/`x2` are a category (text) or an index (number, fractions allowed); without `x2` the
band covers that one category. On bar charts the band covers whole slots; on line charts it runs
from point to point. `tone` is `neg`, `warn`, `pos` or `info` (default) and uses the theme
tokens; `fillColor` is accepted only as a theme variable (`"var(--lu-chart-3)"`), a loose hex is
ignored. `label.text` is written at the top of the band.

## Column width and per-series area

  * `plotOptions: %{bar: %{columnWidth: "45%"}}` (a percentage of the category slot, a string or a
    number; default `60%`) sets the width of the columns (stacked) or of the group (grouped).
    `maxColumnWidth` is the cap in px (default `40`; `false` removes the cap). Without them the
    columns are `min(slot * 0.6, 40)` wide, as always.
  * `type: "area"` in `chart` fills every series. To fill only some, keep `type: "line"` and mark the
    series: `%{name: "Stock", data: [..], area: true}` (or `type: "area"`). The fill is
    `data-part="chart-area"`.

## Projection bars, whiskers and the "today" line (bar)

  * `plotOptions: %{bar: %{projectedFrom: 7}}` (an index or a category name): from that category on
    the bars (simple and stacked) are translucent (`projectedFillOpacity`, default `.28`) with a dashed
    outline in their own colour (`projectedStrokeDashArray`, default `"3 2"`; `projectedStrokeWidth`,
    default `1.2`), marked `data-projected`.
  * `series[].error: %{lower: [..], upper: [..]}` draws an interval whisker (a stem with two 6px caps,
    `data-part="chart-whisker"`) on the bars that have both limits, only from `projectedFrom` on, and
    the axis grows to fit the upper limits (simple bars).
  * `annotations: %{xaxis: [%{x: 6, split: %{before: "realizado", after: "projeção"}}]}` draws a dashed
    vertical line between the category `x` and the next, with a text on each side (`split: true` uses
    the translated "actual" / "projection"); `line: true` is a line through the category `x`
    (`label.text` writes a text on top). Vertical (column) bars and line charts.
  * `legend: %{projection: true, error: "Faixa"}` adds legend items to the bar chart: the translucent
    swatch and the whisker glyph (`true`: the translated "Projection" / "Uncertainty band").
    With `projection`/`error` (or `legend: %{show: "always"}`) the real series' item, with its name, is
    drawn first, even with a single series; the legend height is reserved above the plot.
  * `yaxis: %{width: 80}` sets the left margin in px; by default it follows the widest Y label
    (46px at least, 70px for horizontal bars).

## Markers, curve and dashes (line and area)

  * `markers: %{size: 4}` draws a circle on every point (`data-part="chart-marker"`); a list
    (`size: [0, 4]`) sets it per series, `0` meaning none.
  * `stroke: %{curve: "straight"}`: `"straight"` or `"smooth"` (the default, as before), one value
    for all series or a list per series (`["straight", "smooth"]`).
  * `stroke: %{dashArray: [0, 6]}` becomes `stroke-dasharray`: a number for all series or a list
    per series; `0` is solid.

## Shared tooltip

With a `tooltip` map in the options (and not `enabled: false`), hovering or focusing a category
shows a vertical guide (a horizontal one for horizontal bars) and a box with the value of each
series at that category, formatted by `tooltip.y.formatter` (a name from the built-in formatters,
given through `formatters: %{"tooltip.y.formatter" => "brl_thousands"}`). A `nil` value shows
"—". `tooltip: %{total: true}` adds a total row (`totalLabel` renames it; handy when stacked).
Without a `tooltip` option nothing is drawn, so existing charts are unchanged.

Accessibility: the SVG becomes focusable (`tabindex="0"`); once focused, the arrow keys move
between categories, `Home`/`End` jump to the first/last one and `Escape` hides the tooltip. The
box is a polite live region (`role="status"`), and the SVG carries a `<desc>` with every value, so
the data is available to assistive technology without hovering. (`line_chart/1`, which is
server-rendered, has the same keys, point by point, and a tooltip that is a polite live region.)

## Few X labels and missing points

`xaxis: %{tickAmount: 5}` writes about 5 category labels (first and last always, the others spread
evenly) instead of all of them; the grid and the data are unchanged. A `nil` in a series' `data`
is a point without data: the line breaks there (nothing is drawn at 0), an area does not fill it,
markers skip it, bars skip it, and the tooltip shows "—" for that series.

## Formatters

Formatters are named, since the options travel as JSON; give them with `formatters`
(`%{"yaxis.labels.formatter" => "k", "tooltip.y.formatter" => "brl_full"}`). Available:

| name | 12000 | 1500 | 1234.56 |
|---|---|---|---|
| `thousands_br` | `12 mil` | `1,5 mil` | `1,2 mil` |
| `k` | `12k` | `1,5k` | `1,2k` |
| `brl_thousands` | `R$ 12 mil` | `R$ 1,5 mil` | `R$ 1,2 mil` |
| `brl_compact` | `R$ 12 mil` | `R$ 1,5 mil` | `R$ 1,2 mil` |
| `brl_full` | `R$ 12.000,00` | `R$ 1.500,00` | `R$ 1.234,56` |

`thousands_br` is the pt-BR compact number without prefix: above 1 million it writes `mi`
(`2600000` -> `2,6 mi`, `40000000` -> `40 mi`), between 1 thousand and 1 million `mil`, below that the
number as is. `brl_compact` is the same with `R$` in front, and also writes `R$ 1,2 bi` (billions).
`brl_thousands` always counts in thousands (`40000000` -> `R$ 40000 mil`): for large values use `brl_compact`.

plus the older `thousands` (`12k`, no rounding), `thousands_round`, `dollars`, `number_br`
(`12.000`), `brl` (`R$ 1234,5`: only swaps the decimal point; use `brl_full` for money),
`percent`, `percent_round`, `round`, `hours`, `minutes` and `none`. For the server-rendered
`line_chart/1` the same exist as functions (`format_thousands_br/1`, `format_k/1`,
`format_brl_thousands/1`, `format_brl_compact/1`, `format_brl_full/1`) to pass as `axis_format` / `value_format`.

## Chart.js engine (optional)

`engine="chartjs"` draws `line`, `area`, `bar`, `donut` and `pie` with [Chart.js](https://www.chartjs.org/)
instead of the kit's SVG. The package does **not** bundle Chart.js: the app loads it and exposes it
as `window.Chart` (`import Chart from "chart.js/auto"; window.Chart = Chart`, or a `<script>` tag). The
hook uses it only when `window.Chart` exists; without it (or for any other chart type) the SVG is
drawn, so the page never breaks. The same options are read (`series`, `xaxis.categories`, `labels`,
`colors`, `stroke`, `markers`, `chart.stacked`, `plotOptions.bar.horizontal`, `yaxis`, formatters);
the tooltip is Chart.js's own and the legend is always the one rendered by the server (`legend`), so
the canvas has none.

Series colours come from the kit tokens: `--lu-series-1` to `--lu-series-5` (under
`data-palette="midone"`: accent, pending = warn, success = pos, warning = warn-2, danger = neg),
or a name in `colors` / `series[].color`: `primary`, `secondary` (neutral), `success`, `pending`,
`warning`, `danger`, or any CSS colour / `var(--lu-...)`. Colours are read when the chart is drawn;
after a theme switch draw again (push `ledger:chart` or patch). Areas and bars use the colour at
15% and 40%, a doughnut slice the colour at 40% with a 1px edge, as the Midone chart does.

    <.chart
      id="sales"
      engine="chartjs"
      options={%{chart: %{type: "area", height: 230}, series: [...], xaxis: %{categories: ~w(Jan Feb)}}}
      legend={[%{label: "This year"}, %{label: "Last year", tone: "secondary", dashed: true}]}
    />

## Options reference

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | DOM id; also what `push_event` payloads target. |
| `options` (required) | `:any` |  | ApexCharts-shaped options, a map (encoded to JSON) or an encoded JSON string. |
| `formatters` | `:map` | `%{}` | Options path to built-in formatter name, e.g. `%{"yaxis.labels.formatter" => "thousands"}`. |
| `table_toggle` | `:any` | `false` | Reserved: a Chart / Table switch (not drawn yet). |
| `summary` | `:boolean` | `false` | Reserved: the cursor summary line (not drawn yet). |
| `on_cursor` | `:string` | `nil` | LiveView event pushed as the cursor moves. |
| `engine` | `:string` | `"svg"` | `svg`, `chartjs` - `"svg"` (the default) draws the SVG of the kit; `"chartjs"` draws with Chart.js when the app provides `window.Chart` (see "Chart.js engine"), else the SVG. |
| `legend` | `:list` | `nil` | Legend drawn by the server under the chart: maps with `:label`, `:series` (1..5, the series colour; default the item's position) or `:tone`, `:value` and `:dashed`. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/chart.ex`
- Tests:
  - `test/ledger_ui/components/chart_engine_test.exs`
  - `test/ledger_ui/components/chart_test.exs`
  - `test/ledger_ui/escape_scan_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/chart.js`
  - `priv/static/ledger_ui/hooks/donut_chart.js`
  - `priv/static/ledger_ui/hooks/line_chart.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
