---
name: ledger-ui-contribution-chart
description: >-
  Working on the Ledger UI component contribution_chart (contribution_chart) in the ledger_ui repo: Contribution chart: the year of activity as a grid of weeks (7 rows, one column per week, filled column by column), with the summary figures above and the scale under it.
disable-model-invocation: true
---

# LedgerUI.Components.ContributionChart

Components: `<.contribution_chart>`. Source: `lib/ledger_ui/components/contribution_chart.ex`.

## How it works

Contribution chart: the year of activity as a grid of weeks (7 rows, one column per week, filled column by column), with the summary figures above and the scale under it. Drawn on the server as plain HTML.

- Source: `lib/ledger_ui/components/contribution_chart.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ContributionChart`).
- Hooks: none, nothing to import in JS.

## Use

Contribution chart: the year of activity as a grid of weeks (7 rows, one column per week, filled
column by column), with the summary figures above and the scale under it. Drawn on the server as
plain HTML.

    <.contribution_chart
      label="Contribuições de 16 nov 2025 a 20 nov 2026"
      levels={@levels}
      stats={[
        %{label: "Total no ano", value: "1.036", unit: "contribuições", note: "16 nov 2025 — 20 nov 2026"},
        %{label: "Dia mais ativo", value: "45", unit: "contribuições", note: "16 jan"}
      ]}
      note="Como as contribuições são contadas"
    />

`levels` has one number per day, `0` to `4`, in order (the first day of the first week first); the
last week may be incomplete. `titles` is the `title` of each day. The cells are the empty colour
(`line`) mixed with `tone` (`green` by default, a tone of the kit: `bg-tone-*-solid`) at 25, 50, 75 and 100%.
`stats` are the summary figures (`value` in 24px semibold with the `unit` beside it, a muted
`label` above and `note` below). `note` is the text at the bottom left;
the scale "Less ... More" is translated (`less`, `more`). The header (title, calendar and 3D
switch) belongs to the card around the chart.

## `<.contribution_chart>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `levels` (required) | `:list` |  | One level per day, `0` to `4`, week after week. |
| `titles` | `:list` | `nil` | A `title` per day. |
| `stats` | `:list` | `[]` | `[%{label: .., value: .., unit: .., note: ..}]`: the summary figures above the grid. |
| `tone` | `:string` | `"green"` | `green`, `blue`, `violet`, `orange`, `gray` |
| `note` | `:string` | `nil` | Text at the bottom left of the grid. |
| `label` (required) | `:string` |  | What the chart shows, for assistive technology (`role="img"`). |
| `less` | `:string` | `nil` | Text before the scale (default: the translated "Less"). |
| `more` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/contribution_chart.ex`
- Tests:
  - `test/ledger_ui/components/contribution_chart_test.exs`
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
