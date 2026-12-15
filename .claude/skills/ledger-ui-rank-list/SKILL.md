---
name: ledger-ui-rank-list
description: >-
  Working on the Ledger UI component rank_list (rank_list) in the ledger_ui repo: A ranking of items with a thumb: name, `value · units` and the change in percent with a trend arrow, under a header (title, subtitle and an action such as "See all") and over a footer ("8 of 12 categories").
disable-model-invocation: true
---

# LedgerUI.Components.RankList

Components: `<.rank_list>`. Source: `lib/ledger_ui/components/charts/rank_list.ex`.

## How it works

A ranking of items with a thumb: name, `value · units` and the change in percent with a trend arrow, under a header (title, subtitle and an action such as "See all") and over a footer ("8 of 12 categories").

- Source: `lib/ledger_ui/components/charts/rank_list.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.RankList`).
- Hooks: none, nothing to import in JS.

## Use

A ranking of items with a thumb: name, `value · units` and the change in percent with a trend
arrow, under a header (title, subtitle and an action such as "See all") and over a footer
("8 of 12 categories").

    <.rank_list
      title="Principais categorias"
      subtitle="Receita, 4 semanas até 22 nov"
      format={&brl/1}
      units_label="un"
      footer="8 de 12 categorias · R$ 1,4 mi"
      note="vs 4 semanas anteriores"
      rows={[
        %{id: "cafe", icon: "package", color: "#8a5a3c", label: "Café", value: 238_800, units: 5191, delta: 45.5},
        %{id: "audio", icon: "monitor", color: "#2f6f8f", label: "Áudio", value: 212_700, units: 1558, delta: -12.0}
      ]}
    >
      <:action><.button size="sm" variant="outline">Ver todas</.button></:action>
    </.rank_list>

A row is `%{id, icon, color, label, value, units, detail, delta, delta_tone}`: the thumb is the `icon`
(or the first letter of the `label`) over `color`, a CSS colour (`#8a5a3c`, `var(--lu-chart-2)`;
default `inverse`); the second line is `value · units units_label`, or `detail` as it is; `delta` is the
change in percent, drawn without sign beside a trend arrow (a small arrow, `↗` green when positive, `↘` red when negative), `delta_tone` forces the tone. `format` writes `value` (default:
the number in the locale).

It is a card (`rounded-[18px]`, `border-line`, `bg-panel`); `bare` leaves out the frame, the
header and footer keep their padding. The rows are an `ul` named by `title`.

## `<.rank_list>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `rows` (required) | `:list` |  | `[%{id, icon, color, label, value, units, detail, delta, delta_tone}]`. |
| `title` | `:string` | `nil` |  |
| `subtitle` | `:string` | `nil` |  |
| `format` | `:any` | `nil` | `fn number -> text` for `value`. |
| `units_label` | `:string` | `nil` | Written after `units` (`un`); default: the translated `units`. |
| `delta_decimals` | `:integer` | `1` | Decimal places of the change (`12,0%`). |
| `footer` | `:string` | `nil` | Text at the left of the footer (`8 de 12 categorias`). |
| `note` | `:string` | `nil` | Text at the right of the footer. |
| `bare` | `:boolean` | `false` | `true` leaves out the card frame. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - Beside the header's title (a `See all` button).

## Implement / change

- Source: `lib/ledger_ui/components/charts/rank_list.ex`
- Tests:
  - `test/ledger_ui/components/rank_list_test.exs`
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
