---
name: ledger-ui-top-card
description: >-
  Working on the Ledger UI component top_card (top_card, count_card, split_card, total_chart) in the ledger_ui repo: The cards at the top of a board: `top_card/1`, the frame the other three share, and on it `count_card/1` (a count with the rows that make it up), `split_card/1` (a value split in bands, each a button) and `total_chart/1` (a value and its columns).
disable-model-invocation: true
---

# LedgerUI.Components.TopCard

Components: `<.top_card>`, `<.count_card>`, `<.split_card>`, `<.total_chart>`. Source: `lib/ledger_ui/components/top_card.ex`.

## How it works

The cards at the top of a board: `top_card/1`, the frame the other three share, and on it `count_card/1` (a count with the rows that make it up), `split_card/1` (a value split in bands, each a button) and `total_chart/1` (a value and its columns).

- Source: `lib/ledger_ui/components/top_card.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.TopCard`).
- Hooks: none, nothing to import in JS.

## Use

The cards at the top of a board: `top_card/1`, the frame the other three share, and on it `count_card/1`
(a count with the rows that make it up), `split_card/1` (a value split in bands, each a button) and
`total_chart/1` (a value and its columns).

    <.count_card id="missing" label="Sales without a rule" count={3}>
      <:row id="missing-1" title="Sale to PE" note="2 orders waiting">
        <.button size="sm" variant="outline" phx-click="open_missing">Create rule</.button>
      </:row>
    </.count_card>

    <.split_card
      id="ageing"
      title="Due dates"
      tag="8 invoices"
      value="R$ 62,350.00"
      status="late"
      status_tone="neg"
      bands={[
        %{key: "current", label: "Not due", value: 45_240.5, text: "R$ 45,240.50", tone: "brand"},
        %{key: "late", label: "Up to 15 days", value: Decimal.new("14050"), text: "R$ 14,050.00", tone: "warn"}
      ]}
      selected="late"
      on_select="select_band"
    />

    <.total_chart
      id="receivable"
      label="Total receivable"
      value="R$ 107,590.50"
      status="+8.4%"
      status_tone="pos"
      columns={[
        %{key: "jan", label: "January", short: "Jan", value: 18_900, text: "R$ 18.9k"},
        %{key: "feb", label: "February", short: "Feb", value: 14_240, text: "R$ 14.2k"}
      ]}
      active="jan"
      on_select="select_column"
    />

All four take `id` (required), `size`, `heading` (the level of the title, `h2` by default), `loading`, `class`
and the global attributes; the `<section>` is labelled by its title (`aria-labelledby`).

`size="lg"` (default) is the frame of the top cards: 22px by 24px of room (18 by 16 below `sm`), a header at
least 38px tall and a 36/44 value (32/40 below `sm`). `size="md"` is the compact one of the design canvas:
20px of room (16 below `sm`), a header of 22px with a 13px title and a 28/36 value.

`loading` fills the card with a skeleton of its shape, marks it `aria-busy` and writes a screen reader text
(`top_card.loading`); the pulse stops with `prefers-reduced-motion`.

A number of a band or a column is a number or a `Decimal` (`Decimal` is not a dependency of the package: it is
read through its `to_float/1`).

## `<.top_card>`

The frame of the top cards. See the moduledoc.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `title` (required) | `:string` |  | The title, the accessible name of the section. |
| `size` | `:string` | `"lg"` | `lg`, `md` - `lg`: the frame of the top cards. `md`: the compact one of the canvas. |
| `title_tone` | `:string` | `"muted"` | `muted`, `strong` - `muted`: a discreet title. `strong`: 16px / 600 in `text-ink`. |
| `tag` | `:string` | `nil` | A small tinted badge beside the title. |
| `value` | `:any` | `nil` | The big value, already formatted (text or number). Too long, it breaks instead of overflowing. |
| `status` | `:string` | `nil` | The status badge beside the value. |
| `status_tone` | `:string` | `"neutral"` | `pos`, `warn`, `neg`, `info`, `neutral` - An unknown tone is read as `neutral`. |
| `legend` | `:string` | `nil` | A quiet line under the value. |
| `heading` | `:string` | `"h2"` | `h1`, `h2`, `h3`, `h4` - The element of the title. |
| `loading` | `:boolean` | `false` | A skeleton in place of the title and the value (the body is yours to replace). |
| `loading_label` | `:string` | `nil` | The screen reader text while `loading`. Default: translated (`top_card.loading`). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - At the right of the header (a period selector...); wraps below the title on a phone.
- `<:inner_block>` - The body under the value.

## `<.count_card>`

A count with the rows that make it up. See the moduledoc.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `label` (required) | `:string` |  | The title of the card. |
| `count` (required) | `:any` |  | The big number (an integer or a text). |
| `size` | `:string` | `"lg"` | `lg`, `md` |
| `heading` | `:string` | `"h2"` | `h1`, `h2`, `h3`, `h4` |
| `loading` | `:boolean` | `false` |  |
| `empty` | `:string` | `nil` | The text when the count is zero and there are no rows (with a check mark). Default: translated (`count_card.empty`). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:row>` - attrs: `title` (required), `note`, `id` - A line of the list: the button goes in the slot, at the right of the title and the note.

## `<.split_card>`

A value split in bands. See the moduledoc.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `title` (required) | `:string` |  |  |
| `size` | `:string` | `"lg"` | `lg`, `md` |
| `title_tone` | `:string` | `"muted"` | `muted`, `strong` |
| `heading` | `:string` | `"h2"` | `h1`, `h2`, `h3`, `h4` |
| `tag` | `:string` | `nil` | A small badge beside the title. |
| `legend` | `:string` | `nil` | A quiet line under the value. |
| `value` (required) | `:any` |  | The big value, already formatted. |
| `status` | `:string` | `nil` |  |
| `status_tone` | `:string` | `"neutral"` | `pos`, `warn`, `neg`, `info`, `neutral` |
| `bands` (required) | `:list` |  | `[%{key:, label:, value:, text:, tone:, share:}]`: `value` is a number or a `Decimal` (what decides the width of the band), `text` the value as written, `tone` one of `pos warn neg info neutral ink c1`..`c5 violet brand` (another is `neutral`) and `share` an optional percentage (a number) or text that replaces the computed one. |
| `selected` | `:string` | `nil` | The `key` of the selected band; the others of the bar fade. |
| `on_select` | `:any` | `nil` | An event name or a `%JS{}` run when a band (its row or its segment) is clicked, with `phx-value-key`. Without it the rows are plain `<div>`s. |
| `target` | `:any` | `nil` | `phx-target` of `on_select`. |
| `loading` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.total_chart>`

A value and its columns. See the moduledoc.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `label` (required) | `:string` |  | The title of the card (and the name of the chart). |
| `size` | `:string` | `"lg"` | `lg`, `md` |
| `title_tone` | `:string` | `"muted"` | `muted`, `strong` |
| `heading` | `:string` | `"h2"` | `h1`, `h2`, `h3`, `h4` |
| `value` (required) | `:any` |  | The big value, already formatted. |
| `status` | `:string` | `nil` |  |
| `status_tone` | `:string` | `"neutral"` | `pos`, `warn`, `neg`, `info`, `neutral` |
| `legend` | `:string` | `nil` |  |
| `columns` | `:list` | `[]` | `[%{key:, label:, short:, value:, text:}]`: `value` is a number or a `Decimal` (the height), `text` the value as written (above the column and in its `aria-label`), `short` the label shown below `sm`. Empty: the `empty` text. |
| `active` | `:string` | `nil` | The `key` of the active column (`aria-pressed`, the accent colour and its value shown). Without one the highest column is the one in accent, but none is pressed. |
| `on_select` | `:any` | `nil` | An event name or a `%JS{}` run when a column is clicked, with `phx-value-key`. Without it the columns are not buttons. |
| `target` | `:any` | `nil` | `phx-target` of `on_select`. |
| `height` | `:string` | `"176px"` | The least height of the chart (CSS). |
| `empty` | `:string` | `nil` | The text when there are no `columns`. Default: translated (`total_chart.empty`). |
| `loading` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - At the right of the title (a period selector).

## Implement / change

- Source: `lib/ledger_ui/components/top_card.ex`
- Tests:
  - `test/ledger_ui/components/top_card_test.exs`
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
