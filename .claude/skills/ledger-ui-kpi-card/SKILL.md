---
name: ledger-ui-kpi-card
description: >-
  Working on the Ledger UI component kpi_card (kpi_card, kpi_back_item) in the ledger_ui repo: Indicator card.
disable-model-invocation: true
---

# LedgerUI.Components.KpiCard

Components: `<.kpi_card>`, `<.kpi_back_item>`. Source: `lib/ledger_ui/components/kpi_card.ex`.

## How it works

Indicator card. The default look is Panelo (`size="panelo"`): `rounded-[14px]`, 1px `line-card/70` ring (a ring, not a border: the card measures 126px), no shadow, 16px of padding and 12px between its rows; the label is 13px `muted` with a bare 16px icon in ink at 60% (no circle), the figure 26/32 weight 600 (tabular), the delta 12.5px / 500 in `tone-green-fg` or `tone-red-fg` followed by a muted `note`. `spark` draws the 2.5px bar sparkline (`ink` at 15%, the last bar in `ink`) at the right of the figure and the `:ring` slot takes a 28px `progress_ring`.

- Source: `lib/ledger_ui/components/kpi_card.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.KpiCard`).
- Hooks: none, nothing to import in JS.

## Use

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

## `<.kpi_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `subtitle` | `:string` | `nil` | A muted line under the label (`6 zerados`). |
| `value` | `:string` | `nil` | The figure, already formatted. |
| `suffix` | `:string` | `nil` | A small muted text after the figure (`de 29`); `unit` is the bigger one that touches it. |
| `prefix` | `:string` | `nil` | A small prefix before the figure (`$`, `R$`). |
| `unit` | `:string` | `nil` | A smaller suffix beside the figure (`mil`, `%`, `dias`). |
| `delta` | `:string` | `nil` | The change since the last period, already formatted. |
| `compare` | `:string` | `nil` | What the change is measured against (`vs Sep`). |
| `note` | `:string` | `nil` | A muted note after the `delta` (`vs. mês passado`): the Panelo name of `compare` (`note` wins when both are given). |
| `trend` | `:string` | `"up"` | `up`, `down`, `flat` |
| `delta_tone` | `:string` | `nil` | `nil`, `success`, `error`, `neutral` |
| `spark` | `:list` | `[]` | Numbers for the sparkline. |
| `spark_variant` | `:string` | `"backdrop"` | `backdrop`, `corner` - `backdrop`: the faded panel at the right of the body; `corner`: a small 96x30 sparkline at the bottom right, without the end dot. |
| `value_tone` | `:string` | `nil` | `nil`, `warning`, `error` - Colours only the figure (the prefix and the unit stay `muted`). |
| `arrow` | `:boolean` | `true` | `false` leaves out the arrow beside the figure (the delta keeps its triangle). |
| `footer_layout` | `:string` | `"row"` | `row`, `stack` - `row`: the footer items side by side; `stack`: one per line, aligned to the left. |
| `color` | `:string` | `"primary"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` - Kept for the canvas API; the card always follows the accent. |
| `variant` | `:string` | `"canvas"` | `canvas`, `badge` |
| `layout` | `:string` | `"inline"` | `stack`, `inline` |
| `size` | `:string` | `"panelo"` | `panelo`, `default`, `canvas` - `panelo` (default): the Panelo card (radius 14, padding 16, `line-strong` border, no shadow, label with a bare icon, figure 26/32, `delta` + `note`, bar sparkline and the `:ring` slot). `default` and `canvas` are the earlier looks (the `badge` variant and `frame="tray"` also use them). `canvas`: the `lu-kpi` metric of the app canvas (body `16px 18px 14px`, `min-h-[118px]`, label 12.5px muted, figure 32/38, footer without a rule). Not with `frame="tray"`. |
| `on_click` | `:any` | `nil` | Event name or `%JS{}`: a native button over the card (Enter, Space and click). |
| `pressed` | `:boolean` | `nil` | With `on_click`: sets `aria-pressed`; `true` draws the accent border and the 3px ring. |
| `frame` | `:string` | `"none"` | `none`, `tray` - `tray` is the framed look of the app (same as `card`'s `frame`): a `bg-tray` frame, the figure in an inner panel, the footer on the frame without a rule, and a small uppercase label. Only with `tone="default"`. |
| `count` | `:integer` | `nil` | `badge` variant: the figure counts up to this number, in CSS. |
| `progress` | `:integer` | `nil` | 0 to 100: a meter under the figure, in place of the sparkline. |
| `caption` | `:string` | `nil` | A faint line under the figure or the meter. |
| `icon_tone` | `:string` | `"neutral"` | `neutral`, `acc`, `pos`, `neg`, `warn`, `info` - The icon frame: `neutral` is a transparent 36px circle with a 1px `line-strong` ring; the others fill it with the soft tone (only on `tone="default"`). |
| `tone` | `:string` | `"default"` | `default`, `highlight`, `dark`, `positive` - The card's look: `default` (panel), `highlight` (`bg-highlight`, one per screen), `dark` (`bg-inverse`) or `positive` (`bg-pos-soft`). |
| `value_id` | `:string` | `nil` | The `id` of the figure element. |
| `spark_base` | `:string` | `nil` | Internal, set by the card itself when it has `:back`: do not pass it. |
| `gap` | `:boolean` | `true` |  |
| `loading` | `:boolean` | `false` |  |
| `live` | `:boolean` | `false` | A `Live` chip beside the label. |
| `live_label` | `:string` | `nil` |  |
| `open_label` | `:string` | `nil` | `aria-label` of the round arrow button (28px) at the footer's right; no button without it. |
| `on_open` | `:any` | `nil` | Event name or `%JS{}` of the round button. |
| `enter` | `:integer` | `nil` | The position of the card in its group: the card enters with a stagger (`data-lu-enter`, `style="--i: N"`, the `LedgerUI.Enter` hook). Needs an `id`. `nil`: no entry motion. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:back>` - attrs: `title`, `source`, `updated_at` - The back of the card: what the figure means. With it the card turns over (`rotateY`, 500ms) on hover, on keyboard focus and on a tap; `Esc` turns it back. Put `kpi_back_item/1` inside. Do not combine it with `on_click` (a tap triggers the click and does not turn the card) nor with `footer_action` / `on_open` (the front turns away on hover and hides those controls). Give each card a unique `id` when two can have the same label and value.
- `<:detail>` - A row between the figure and the mini chart (`Pior  Apex Indústria  2 de 6`).
- `<:figure>` - (`:value` would clash with the `value` attr.) In place of the figure (a `<.count_up>`); `prefix`, `unit`, `suffix` and the `:status` stay around it.
- `<:foot>` - `size="canvas"`: the whole footer as free content (delta, legend, badges), in place of `delta`, `compare`, `legend` and `open_label`.
- `<:footer>` - A link or caption in the card's footer, after the delta and the comparison.
- `<:footer_action>` - A control (`<.select size="xs">`, a small button) on the last row of the card, at the right, under a `border-line` divider. Not drawn when empty.
- `<:icon>` - An icon before the label: in a tinted chip, or bare (16px, `muted`) with `size="panelo"`.
- `<:label_extra>` - Content at the end of the label row (a small button, a hint).
- `<:legend>` - attrs: `tone`, `label` (required), `shape` - Dots with a text in the footer, one per entry.
- `<:ring>` - `size="panelo"`: at the right of the figure, in place of the bar sparkline (a 28px `<.progress_ring size="xs" />`).
- `<:status>` - Beside the figure (a `<.badge>` such as `Na meta`).
- `<:viz>` - The mini chart under the figure: `tick_strip`, `target_sparkline`, `segment_bar`, `countdown_bar`.

## `<.kpi_back_item>`

One block of the back of a `kpi_card/1` (`:back`): a faint label over at most two lines of text.

    <:back source="Preço de venda − custo" updated_at="atualizado 09:40">
      <.kpi_back_item label="Por que está assim">Desconto acima da tabela em 14 pedidos.</.kpi_back_item>
      <.kpi_back_item label="O que fazer">Revisar a regra de coeficiente.</.kpi_back_item>
    </:back>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/kpi_card.ex`
- Tests:
  - `test/ledger_ui/components/kpi_card_back_test.exs`
  - `test/ledger_ui/components/kpi_card_test.exs`
- Hook files: none
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
