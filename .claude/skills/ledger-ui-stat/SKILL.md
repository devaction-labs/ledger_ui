---
name: ledger-ui-stat
description: >-
  Working on the Ledger UI component stat (stat_item, stat_group) in the ledger_ui repo: Short figures side by side: the label over the number, a divider between them, inside a card, a sunken strip or a bare row.
disable-model-invocation: true
---

# LedgerUI.Components.Stat

Components: `<.stat_item>`, `<.stat_group>`. Source: `lib/ledger_ui/components/stat.ex`.

## How it works

Short figures side by side: the label over the number, a divider between them, inside a card, a sunken strip or a bare row.

- Source: `lib/ledger_ui/components/stat.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Stat`).
- Hooks: none, nothing to import in JS.

## Use

Short figures side by side: the label over the number, a divider between them, inside a card, a
sunken strip or a bare row.

    <.stat_group>
      <.stat_item label="Subtotal" value="R$ 3.240" />
      <.stat_item label="Desconto" value="− R$ 120" />
      <.stat_item label="Total" value="R$ 3.120" tone="accent" />
    </.stat_group>

    <.stat_group animated>
      <.stat_item
        icon="huge-wallet"
        label="Faturamento"
        value="R$ 184.320"
        change="12,4%"
        note="vs. outubro"
        sparkline={[0, 3.5, 2.3, 6.1, 5.2, 8.7, 11, 9.8, 13.3, 15.1, 17.7, 22]}
      />
    </.stat_group>

The vitrine names work as aliases: `delta` (`change`), `hint` (`note`), `goal` (`meter`), `spark`
(`sparkline`) and `delta_tone` (`change_tone`, with `good`/`bad`).

`stat_item/1` carries everything a figure can say: a `unit` (`dias`, `un`), a `change` with its
direction (`trend`) and tone (good or bad news), a `note` under the figure, a goal `meter` and a
`sparkline` (a list of numbers). `tone="accent"` highlights the total of a strip and `size="sm"`
sets a word (`Boleto`) instead of a number. `stat_group` draws the strip: `card` (the default) frames it,
`card={false}` leaves a bare row, `variant="sunken"` fills it with the sunken background, and
`animated` adds the canvas loop: the figures rise, the lines draw and the changes pop in. Styled
only with Tailwind utilities; the figure is 32px (`text-[32px]`, tabular), the label plain text with an `ink` icon and the sparkline drawn at `opacity-55`; the card frame is `rounded-[18px]` with a 1px `border-line` and `shadow-xs` (inside a `data-surface="nest"` frame, the `default` strip is raised: `bg-raised`, `border-line-raised`, `shadow-raised`, `rounded-2xl`; the items have no surface of their own, `sunken`, `tile` and the bare row stay as they are); the group exposes `data-variant`, `data-card` and `data-animated`,
which the items read with `group-data-[...]/stats:` variants.

`stat_group variant="tile"` lays loose tiles out in a grid instead of a strip: `cols` (1..4,
default 2) columns, a 10px gap, every item a sunken block (radius `md`, 12 x 14px padding) with
its label in plain text (never upper-case), a 32px figure and the `note` under it (the "numbers" of a
report). `card` does not apply; `<.stat_item tone="accent">` paints the figure in the accent ink.
The grid is as many columns as `cols`: pass 1 for a narrow panel.

    <.stat_group variant="tile" cols={2}>
      <.stat_item tone="accent" label="Projeção 2027" value="R$ 2,90 mi" note="faixa de R$ 2,64 mi a R$ 3,16 mi" />
      <.stat_item label="Contra 2026" value="+14,1%" note="2026: R$ 2,54 mi" />
    </.stat_group>

`stat_group variant="canvas"` is the row of metrics of the app canvas (`lu-kpi`): a grid of `cols` columns
with a 14px gap, every item its own card (`rounded-[18px]`, 1px `border-line`, `shadow-xs`, body
`16px 18px 14px`, `min-h-[118px]`, label 12.5px muted, figure 32/38 at `-.03em`, `prefix`/`unit` 16/20).
`highlight_first` paints the first item in `bg-highlight` with `text-highlight-ink` (the `--lu-highlight`
/ `--lu-highlight-ink` tokens, `#f7d53f` / `#3b3216` in the kit's themes). `card` does not apply.

    <.stat_group variant="canvas" cols={4} highlight_first>
      <.stat_item label="MRR" prefix="R$" value="184,3" unit="mil" delta="8,8%" note="vs set" />
      <.stat_item label="Churn" value="2,1" unit="%" delta="0,4 pt" trend="down" />
    </.stat_group>

`badge` puts a small caps badge beside the label (`badge_tone` is a `LedgerUI.Color` name, `primary`
by default; `badge_dot` adds a dot, `"live"` pulses it: `<.stat_item badge="Ao vivo" badge_dot="live" .../>`).
For free content use `<:label_badge>`, which replaces the text. `prefix` is a small raised mark before the
figure (`R$`). Without them the markup does not change.

`value_id` sets the `id` of the figure element (to update or test it). The default slot is free
content after the figure and its charts; `<:footer>` is a last line (a link, a caption).

## `<.stat_item>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `value` (required) | `:string` |  | The figure, already formatted. |
| `unit` | `:string` | `nil` | A smaller faint suffix beside the figure. |
| `icon` | `:string` | `nil` | An icon name before the label. |
| `tone` | `:string` | `"default"` | `default`, `accent` |
| `size` | `:string` | `"md"` | `default`, `md`, `sm` - `sm` sets a word instead of a number. |
| `delta` | `:string` | `nil` | The variation, already formatted (`12,4%`). |
| `change` | `:string` | `nil` | Alias of `delta`. |
| `trend` | `:string` | `"up"` | `up`, `down`, `flat` - The arrow of `delta`. |
| `delta_tone` | `:string` | `nil` | `nil`, `good`, `bad`, `pos`, `neg`, `flat` - Good (`good`/`pos`) or bad (`bad`/`neg`) news; by default good, or flat when `trend` is flat. |
| `change_tone` | `:string` | `nil` | `nil`, `pos`, `neg`, `flat` - Alias of `delta_tone`. |
| `hint` | `:string` | `nil` | The faint line under the figure (`vs. outubro`). |
| `note` | `:string` | `nil` | Alias of `hint`. |
| `goal` | `:integer` | `nil` | Goal progress, 0..100: draws the bar. |
| `meter` | `:integer` | `nil` | Alias of `goal`. |
| `goal_label` | `:string` | `nil` | The line under the goal bar. |
| `spark` | `:list` | `nil` | Numbers of a trend (at least two); the last one is the dot. |
| `sparkline` | `:list` | `nil` | Alias of `spark`. |
| `spark_tone` | `:string` | `"accent"` | `accent`, `acc`, `pos`, `muted`, `mut` |
| `sparkline_tone` | `:string` | `nil` | `nil`, `accent`, `acc`, `pos`, `muted`, `mut` - Alias of `spark_tone`. |
| `badge` | `:string` | `nil` | A badge beside the label (`Ao vivo`). |
| `badge_tone` | `:string` | `"primary"` | `current`, `dark`, `error`, `info`, `light`, `lime`, `mono`, `neutral`, `primary`, `secondary`, `success`, `warning`, `white` - The colour of the badge. |
| `badge_dot` | `:any` | `false` | A dot in the badge; `"live"` makes it pulse. |
| `prefix` | `:string` | `nil` | A small raised mark before the figure (`R$`). |
| `value_id` | `:string` | `nil` | The `id` of the figure element. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>` - A last line of the item (a link, a caption), after everything else.
- `<:inner_block>` - Free content under the figure, its changes and its charts.
- `<:label_badge>` - Free content for the badge beside the label (instead of `badge`).

## `<.stat_group>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `card` | `:boolean` | `true` | Frames the strip; `false` leaves a bare row. |
| `variant` | `:string` | `"default"` | `default`, `sunken`, `tile`, `canvas` |
| `cols` | `:integer` | `2` | `1`, `2`, `3`, `4` - `tile` and `canvas`: the columns of the grid. |
| `highlight_first` | `:boolean` | `false` | `canvas` only: the first item in `bg-highlight` / `text-highlight-ink`. |
| `animated` | `:boolean` | `false` | The canvas loop: figures rise, lines draw, changes pop in. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/stat.ex`
- Tests:
  - `test/ledger_ui/components/card_midone_test.exs`
  - `test/ledger_ui/components/stat_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
