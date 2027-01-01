---
name: ledger-ui-segment-bar
description: >-
  Working on the Ledger UI component segment_bar (segment_bar) in the ledger_ui repo: A thin bar split into segments, each as wide as its share of the total and tinted by its tone: how many items of a KPI are out of stock, on order...
disable-model-invocation: true
---

# LedgerUI.Components.SegmentBar

Components: `<.segment_bar>`. Source: `lib/ledger_ui/components/charts/segment_bar.ex`.

## How it works

A thin bar split into segments, each as wide as its share of the total and tinted by its tone: how many items of a KPI are out of stock, on order... Rounded segments with a small gap.

- Source: `lib/ledger_ui/components/charts/segment_bar.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.SegmentBar`).
- Hooks: none, nothing to import in JS.

## Use

A thin bar split into segments, each as wide as its share of the total and tinted by its tone:
how many items of a KPI are out of stock, on order... Rounded segments with a small gap.

    <.segment_bar segments={[
      %{value: 3, tone: "neg", label: "sem estoque"},
      %{value: 3, tone: "warn", label: "em encomenda"}
    ]} />

A segment is `%{value: number, tone: tone, label: text, title: text}`. `tone` is `pos`, `warn`,
`neg`, `info`, `neutral`, `c1`..`c5` or `brand`, the brand gradient (the long names `success`, `warning`, `error` work too);
a segment of value 0 is left out. The bar is `role="img"` with an `aria-label` made from the
segments (`3 sem estoque, 3 em encomenda`; without a `label` the tone word, translated); `label`
replaces it.

`pattern="hatched"`, `marker` and `track="framed"` are the finish of `progress/1`: still stripes
over the segments, a light mark at the end of the first one (or of the ones with `marker: true`) and
a bordered track with 3px of room.

## `<.segment_bar>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `segments` (required) | `:list` |  | `[%{value: number, tone: tone, label: text, title: text, marker: boolean}]`. |
| `label` | `:string` | `nil` | The `aria-label`; default: made from the segments. |
| `pattern` | `:string` | `nil` | `nil`, `hatched` - `hatched`: still diagonal stripes over every segment. |
| `marker` | `:boolean` | `false` | A light mark at the end of the first segment (a segment takes `marker:` too). |
| `track` | `:string` | `"plain"` | `plain`, `framed` - `framed`: an 18px `bg-panel` track with a border and 3px of room around the segments, which become 12px pills. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/charts/segment_bar.ex`
- Tests:
  - `test/ledger_ui/components/segment_bar_test.exs`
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
