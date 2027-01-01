---
name: ledger-ui-progress
description: >-
  Working on the Ledger UI component progress (progress, progress_stack, stacked_bar, progress_row, progress_bar, progress_ring) in the ledger_ui repo: Progress bar (`progress/1`), the stacked bar of parts of a total (`progress_stack/1`, also `stacked_bar/1`), the labelled row of the Panelo dashboards (`progress_row/1`) and the ring (`progress_ring/1`).
disable-model-invocation: true
---

# LedgerUI.Components.Progress

Components: `<.progress>`, `<.progress_stack>`, `<.stacked_bar>`, `<.progress_row>`, `<.progress_bar>`, `<.progress_ring>`. Source: `lib/ledger_ui/components/progress.ex`.

## How it works

Progress bar (`progress/1`), the stacked bar of parts of a total (`progress_stack/1`, also `stacked_bar/1`), the labelled row of the Panelo dashboards (`progress_row/1`) and the ring (`progress_ring/1`). Styled only with Tailwind utilities (the colour enters as `--c`/`--c-on`, see `LedgerUI.Color`).

- Source: `lib/ledger_ui/components/progress.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Progress`).
- Hooks: none, nothing to import in JS.

## Use

Progress bar (`progress/1`), the stacked bar of parts of a total (`progress_stack/1`, also
`stacked_bar/1`), the labelled row of the Panelo dashboards (`progress_row/1`) and the ring
(`progress_ring/1`). Styled
only with Tailwind utilities (the colour enters as `--c`/`--c-on`, see `LedgerUI.Color`).

    <.progress value={64} color="primary" />
    <.progress value={92} size="xl" label="92%" />
    <.progress indeterminate color="info" />
    <.progress_stack label="Sales by channel">
      <:segment value={46} label="Counter" />
      <:segment value={33} label="Online" />
    </.progress_stack>
    <.progress_ring value={64} />
    <.progress_ring size="xs" segments={[%{value: 40, tone: "blue"}, %{value: 35, tone: "yellow"}]} />
    <.progress_row label="Lead" value={100} note="248 negócios" amount="R$ 694.400" />

`variant` and `size` default to the Panelo bar: 6px, radius 3, a `bg-sunken` track and an
`accent-500` fill (`color` left out; a `color` brings the earlier tinted track, and `size="md"` the 8px bar). `label` is the accessible name
(`role="progressbar"`, with `aria-valuenow`); with `size="xl"` it is drawn inside the bar
instead. `active` runs stripes over the bar, `indeterminate` slides it, with `shine` it is a
light that passes; `loop` fills the bar and empties it again (`mo-fillw`, CSS only).

`variant="brand"` fills the bar with the brand gradient (`--lu-fill-brand`). `pattern="hatched"` lays
still stripes over the fill, `marker` draws a light mark at its end and `track="framed"` puts the bar
in a bordered track with 3px of room; the three work alone or together, and in `progress_stack/1` too:

    <.progress value={34} size="lg" variant="brand" pattern="hatched" marker track="framed" label="Limit" />
    <.progress_stack pattern="hatched" marker track="framed" label="Revenue by source">
      <:segment value={58} tone="brand" label="Services" />
      <:segment value={28} tone="violet" label="Products" />
    </.progress_stack>

## `<.progress>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `value` | `:any` | `0` | A number between 0 and `max`. |
| `max` | `:any` | `100` |  |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `white` - `nil` (default): the accent fill on a `bg-sunken` track (Panelo). |
| `variant` | `:string` | `nil` | `nil`, `solid`, `soft`, `gradient`, `brand` - `gradient` goes from a light accent to `color`; `brand` is the brand gradient (`--lu-fill-brand`), whatever the `color`. |
| `pattern` | `:string` | `nil` | `nil`, `hatched` - `hatched`: still diagonal stripes over the fill, in any `color` and `variant` (`active` is the moving ones and wins). |
| `marker` | `:boolean` | `false` | A light mark at the end of the fill (not on an empty or `indeterminate` bar). |
| `track` | `:string` | `"plain"` | `plain`, `framed` - `framed`: a `bg-panel` track with a border and 3px of room around the fill (the bar keeps the height of `size`, the track is 6px taller). |
| `size` | `:string` | `nil` | `nil`, `sm`, `md`, `lg`, `xl` - `nil` is the 6px bar; `sm` 4px, `md` 8px, `lg` 12px, `xl` 18px. |
| `height` | `:string` | `nil` | `nil`, ``, `1`, `1.5`, `2`, `3`, `4` |
| `active` | `:boolean` | `false` |  |
| `indeterminate` | `:boolean` | `false` |  |
| `shine` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | The canvas loop (`mo-fillw`): the bar fills up to `value`, then empties, forever (demos). |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `bar_class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.progress_stack>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `max` | `:any` | `100` |  |
| `label` | `:string` | `nil` |  |
| `pattern` | `:string` | `nil` | `nil`, `hatched` - `hatched`: still diagonal stripes over every segment. |
| `marker` | `:boolean` | `false` | A light mark at the end of the first segment (a segment takes `marker` too). |
| `track` | `:string` | `"plain"` | `plain`, `framed` - `framed`: an 18px `bg-panel` track with a border and 3px of room around the segments, which become 12px pills. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:segment>` (required) - attrs: `value` (required), `tone`, `color`, `label`, `marker`

## `<.stacked_bar>`

The stacked bar of the Panelo board: 6px, radius 3, the solid tones of the palette with a 2px gap
between segments. Same attributes and slots as `progress_stack/1` (this is that component under
the name of the board).

    <.stacked_bar label="Pipeline por etapa">
      <:segment value={34} tone="blue" label="Lead" />
      <:segment value={26} tone="yellow" label="Proposta" />
      <:segment value={22} tone="neutral" label="Negociação" />
      <:segment value={18} tone="green" label="Fechado" />
    </.stacked_bar>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `max` | `:any` | `100` |  |
| `label` | `:string` | `nil` |  |
| `pattern` | `:string` | `nil` | `nil`, `hatched` - `hatched`: still diagonal stripes over every segment. |
| `marker` | `:boolean` | `false` | A light mark at the end of the first segment (a segment takes `marker` too). |
| `track` | `:string` | `"plain"` | `plain`, `framed` - `framed`: an 18px `bg-panel` track with a border and 3px of room around the segments, which become 12px pills. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:segment>` (required) - attrs: `value` (required), `tone`, `color`, `label`, `marker`

## `<.progress_row>`

A row of the Panelo dashboards: name (140px), a 6px bar that takes the rest, a muted note
(96px, right) and a value in weight 500 (84px, right).

    <.progress_row label="Lead" value={100} note="248 negócios" amount="R$ 694.400" />

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  | The name at the left (`Lead`). |
| `value` | `:any` | `0` | Fill of the bar, `0..max`. Ignored when the row has an inner block (a `stacked_bar`). |
| `max` | `:any` | `100` |  |
| `note` | `:string` | `nil` | Muted figure at the right of the bar (`248 negócios`). |
| `amount` | `:string` | `nil` | The value in weight 500, at the far right (`R$ 694.400`). |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `white` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - Replaces the bar (a `<.stacked_bar>`).

## `<.progress_bar>`

Same as `progress/1` (same attributes and slots), under the name the design vitrine uses.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `value` | `:any` | `0` | A number between 0 and `max`. |
| `max` | `:any` | `100` |  |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `white` |
| `variant` | `:string` | `nil` | `nil`, `solid`, `soft`, `gradient`, `brand` |
| `pattern` | `:string` | `nil` | `nil`, `hatched` |
| `marker` | `:boolean` | `false` |  |
| `track` | `:string` | `"plain"` | `plain`, `framed` |
| `size` | `:string` | `nil` | `nil`, `sm`, `md`, `lg`, `xl` |
| `height` | `:string` | `nil` | `nil`, ``, `1`, `1.5`, `2`, `3`, `4` |
| `active` | `:boolean` | `false` |  |
| `indeterminate` | `:boolean` | `false` |  |
| `shine` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `bar_class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.progress_ring>`

Circular progress: a conic arc around a hole with the value in the centre.

    <.progress_ring value={64} />
    <.progress_ring value={3} max={4} label="3/4" color="success" size="lg" />

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `value` | `:any` | `0` | A number between 0 and `max`. |
| `max` | `:any` | `100` |  |
| `size` | `:string` | `"md"` | `xs`, `sm`, `md`, `lg` - Ring diameter: 28 (`xs`, the ring of the `kpi_card`), 40, 56 or 72px. |
| `segments` | `:list` | `nil` | `[%{value: n, tone: "blue"}]`: one arc per entry, one after the other, in the solid tone (`blue`..`gray`, or `accent`, the default), on a `bg-sunken` track; `value` counts against `max`. Draws the SVG ring of the Panelo board (stroke 4, no label); `size="xs"` without `segments` draws `value` the same way. |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `white` - Colour of the arc; `nil` is the accent. |
| `label` | `:string` | `nil` | Text in the centre. Defaults to the percentage; `""` leaves the centre empty. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/progress.ex`
- Tests:
  - `test/ledger_ui/components/card_test.exs`
  - `test/ledger_ui/components/progress_test.exs`
  - `test/ledger_ui/escape_scan_test.exs`
  - `test/ledger_ui/vitrine_api_test.exs`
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
