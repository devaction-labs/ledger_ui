---
name: ledger-ui-kpi-strip
description: >-
  Working on the Ledger UI component kpi_strip (kpi_strip) in the ledger_ui repo: A strip of key figures split by dividers: an icon, the label, a large value and a delta with an arrow (the "general report" row of a dashboard).
disable-model-invocation: true
---

# LedgerUI.Components.KpiStrip

Components: `<.kpi_strip>`. Source: `lib/ledger_ui/components/kpi_strip.ex`.

## How it works

A strip of key figures split by dividers: an icon, the label, a large value and a delta with an arrow (the "general report" row of a dashboard). Styled only with Tailwind utilities and the kit tokens, so it works in any palette; under `data-palette="midone"` it takes the Midone look (bare icon, the frame one step smaller than the box around it, no frame inside a card body, a tighter block).

- Source: `lib/ledger_ui/components/kpi_strip.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.KpiStrip`).
- Hooks: none, nothing to import in JS.

## Use

A strip of key figures split by dividers: an icon, the label, a large value and a delta with an
arrow (the "general report" row of a dashboard). Styled only with Tailwind utilities and the
kit tokens, so it works in any palette; under `data-palette="midone"` it takes the Midone look
(bare icon, the frame one step smaller than the box around it, no frame inside a card body, a tighter block).

    <.kpi_strip items={[
      %{icon: "wallet", label: "Item sales", value: "$724,091", delta: "12.4%", note: "vs last month"},
      %{icon: "clock", label: "Pending", value: "1,304", delta: "-4.1%", icon_tone: "pending"}
    ]} />

Each item is a map (or keyword list):

  * `:label` and `:value`: the text and the large figure.
  * `:icon`: an icon name (see `LedgerUI.Components.Icon`); `:icon_tone` colours it
    (`primary`, the default, `secondary`, `success`, `pending`, `warning`, `danger`).
  * `:delta`: the change, as text (`"12.4%"`). The arrow points up (`pos`) unless `:trend` is
    `"down"` (`neg`) or the text starts with `-`; `:delta_tone` (`"pos"`, `"neg"`, `"warn"`, `"neutral"` or its older name `"muted"`) overrides it.
  * `:note`: the small text after the delta (`"vs last month"`).

`delta_position="label"` moves the change to the line of the label, at its right, and
`delta_style="pill"` draws it as a tag on the soft fill of its tone: with no arrow unless the item has
a `:trend`, so it also holds a plain text (`%{delta: "12 months", delta_tone: "neutral"}`).
`surface="sunken"` is the strip that goes inside a card: a `bg-sunken` box, lines from edge to edge
and two figures side by side on a phone.

    <.kpi_strip surface="sunken" delta_position="label" delta_style="pill" items={[
      %{label: "Income", value: "$64,200", delta: "+8.4%"},
      %{label: "Expenses", value: "$61,813", delta: "+3.1%", delta_tone: "neg"}
    ]} />

`cols` is the widest layout (2, 3 or 4; 4 by default): the strip folds into fewer columns on
narrow screens and the dividers follow. The icon sits in a soft circle (`icon_shape="circle"`)
or bare (`"plain"`; under midone it is always bare).

Parts: `data-part` `kpi-strip`, `kpi-item`, `kpi-icon`, `kpi-label`, `kpi-value`, `kpi-delta`, `kpi-note`.

## `<.kpi_strip>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `items` (required) | `:list` |  | Maps with `:icon`, `:label`, `:value`, `:delta`, `:note`. |
| `cols` | `:string` | `"4"` | `2`, `3`, `4` |
| `icon_shape` | `:string` | `"circle"` | `circle`, `plain` |
| `frame` | `:boolean` | `true` | `false` leaves out the border, background and shadow (for a panel of your own). Under midone the frame is also left out inside a card body. |
| `surface` | `:string` | `"panel"` | `panel`, `sunken` - `sunken`: a `bg-sunken` strip with dividers from edge to edge and a tighter block (20px figures), to sit inside a card. With `frame={false}` only the grid and the dividers stay. |
| `delta_position` | `:string` | `"value"` | `value`, `label` - Where the change goes: under the value, or in the line of the label, at its right. |
| `delta_style` | `:string` | `"text"` | `text`, `pill` - `pill`: a tag on the soft fill of the tone (`pos`, `neg`, `warn`, `neutral`); the arrow only shows when the item has a `:trend`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/kpi_strip.ex`
- Tests:
  - `test/ledger_ui/components/kpi_strip_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
