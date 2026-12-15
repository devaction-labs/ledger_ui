---
name: ledger-ui-breakdown-list
description: >-
  Working on the Ledger UI component breakdown_list (breakdown_list) in the ledger_ui repo: The breakdown of a total by origin: a list of rows, each with an icon in a soft frame of its series colour, the label, its share and a detail, the value and the change with an arrow, then a row with the total.
disable-model-invocation: true
---

# LedgerUI.Components.BreakdownList

Components: `<.breakdown_list>`. Source: `lib/ledger_ui/components/charts/breakdown_list.ex`.

## How it works

The breakdown of a total by origin: a list of rows, each with an icon in a soft frame of its series colour, the label, its share and a detail, the value and the change with an arrow, then a row with the total.

- Source: `lib/ledger_ui/components/charts/breakdown_list.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.BreakdownList`).
- Hooks: none, nothing to import in JS.

## Use

The breakdown of a total by origin: a list of rows, each with an icon in a soft frame of its
series colour, the label, its share and a detail, the value and the change with an arrow, then a
row with the total.

    <.breakdown_list
      label="Origem"
      delta_label="vs mês passado"
      format={&brl/1}
      rows={[
        %{id: "direta", icon: "home", color: "c1", label: "Venda direta", share: 45,
          detail: "R$ 3,5 mil em trânsito", value: 136_000, delta: 0.8},
        %{id: "cd", icon: "package", color: "c2", label: "Reposição do CD", share: 27,
          detail: "R$ 4,3 mil em trânsito", value: 82_600, delta: -9.9}
      ]}
      total={%{label: "Todas as origens", value: 303_600, delta: -3.4}}
    />

A row is `%{id, icon, color, label, share, detail, value, delta}`: `color` is a series colour
(`c1`..`c5`, or `pos`, `warn`, `neg`, `info`, `neutral`) for the frame of the icon; `share` is a
percentage (`45` is `45%`); `detail` follows it after a `·`; `delta` is the change in percent (`0.8`,
`-9.9`), written with its sign in the locale, green and an up arrow when positive, red and a down arrow
when negative; `delta_tone` forces the tone (a cost that fell is `pos`), `delta_text` and `value_text`
replace the written change and value. `format` writes the values (`fn number -> text`; default: the
number in the locale). `total` has `label` (default: `Total`, translated), `value` and `delta`.

## Linked to a `ring_month`

`ring` is the `id` of a `ring_month`; a row with `series: "<id of the series>"` then gets
`data-lu-series`, `tabindex="0"` and a focus ring, and the root `data-lu-ring`. The hook of the ring
does the wiring: hovering or focusing the row lights the series on the ring, and the ring puts
`data-active` on the row (and the row takes `bg-hover`, as it does on `:hover` and `:focus-visible`).
Without `ring` none of this is rendered. `color` of the row is the colour of the series
(`c1`..`c5`: the series palette `--lu-series-N`, the same colours as the series of a `ring_month`).

The rows are an `ul` (`label` names it); the header (`label` on the left, `delta_label` on the right)
and the `:footer` slot sit around it. Meant to live inside a card: it draws no frame.

## `<.breakdown_list>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `rows` (required) | `:list` |  | `[%{id, icon, color, label, share, detail, value, delta, delta_tone, delta_text, value_text}]`. |
| `total` | `:map` | `nil` | `%{label, value, delta, delta_tone, delta_text, value_text}`: the closing row. |
| `ring` | `:string` | `nil` | The `id` of the `ring_month` this list drives: rows with a `series` key light that series on hover or focus. |
| `label` | `:string` | `nil` | Header at the left; also the `aria-label` of the list. |
| `delta_label` | `:string` | `nil` | Header at the right (`vs mês passado`). |
| `format` | `:any` | `nil` | `fn number -> text` for the values. |
| `enter` | `:integer` | `nil` | The position of the list in its group: it enters with a stagger (`data-lu-enter`, `style="--i: N"`, the `LedgerUI.Enter` hook). Needs an `id`. `nil`: no entry motion. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>` - Content under the list (a note, a link).

## Implement / change

- Source: `lib/ledger_ui/components/charts/breakdown_list.ex`
- Tests:
  - `test/ledger_ui/components/breakdown_list_test.exs`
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
