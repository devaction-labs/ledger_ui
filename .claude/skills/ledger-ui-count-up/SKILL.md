---
name: ledger-ui-count-up
description: >-
  Working on the Ledger UI component count_up (count_up) in the ledger_ui repo: A figure that counts up to its value when the card around it enters (see `enter` of `kpi_card` and `breakdown_list`).
disable-model-invocation: true
---

# LedgerUI.Components.CountUp

Components: `<.count_up>`. Source: `lib/ledger_ui/components/count_up.ex`.

## How it works

A figure that counts up to its value when the card around it enters (see `enter` of `kpi_card` and `breakdown_list`). The server writes the **final** text, so without JavaScript, with a crawler or with `prefers-reduced-motion` the number is already right in the first paint.

- Source: `lib/ledger_ui/components/count_up.ex`
- Hooks: `LedgerUI.CountUp`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.CountUp`).
- Hook `LedgerUI.CountUp` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A figure that counts up to its value when the card around it enters (see `enter` of `kpi_card`
and `breakdown_list`). The server writes the **final** text, so without JavaScript, with a crawler
or with `prefers-reduced-motion` the number is already right in the first paint.

    <.count_up id="mrr" value={96.3} decimals={1} suffix="%" />
    <.count_up id="rows" value={40_852} locale="pt_BR" />

renders `<span id phx-hook="LedgerUI.CountUp" data-part="count-up" data-value="96.3" data-decimals="1"
data-locale="en" data-suffix="%" class="tabular-nums">96.3%</span>`. The text is `prefix` + the number +
`suffix`, formatted as `new Intl.NumberFormat(locale, {minimumFractionDigits: d, maximumFractionDigits: d})`
does it: `40.852` and `96,3` in `pt_BR`, `40,852` and `96.3` in `en`. `data-value` (and `data-from`) use
the decimal point; the hook formats again in the browser with the same options. When the separators
of the locale are not the built-in ones (a Gettext `.po` that changes `format.decimal_sep` and
`format.thousands_sep`) the span also carries `data-dec` and `data-thou`, and the hook writes those.

`from` is where the count starts (default 0). When `value` changes in a patch the hook counts from the
old value to the new one. Inside a `kpi_card`, give it as the `:figure` slot (`:value` would clash with the `value` attr):

    <.kpi_card id="mrr" enter={0} label="MRR">
      <:figure><.count_up id="mrr-n" value={184_320} prefix="$" /></:figure>
    </.kpi_card>

## `<.count_up>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | The hook needs a stable `id`. |
| `value` (required) | `:any` |  | The final number. |
| `decimals` | `:integer` | `0` | Digits after the separator (always that many). |
| `from` | `:any` | `nil` | Where the count starts (a number); default: 0. |
| `prefix` | `:string` | `nil` | Written before the number (`$`, `R$ `). |
| `suffix` | `:string` | `nil` | Written after the number (`%`, ` mil`). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/count_up.ex`
- Tests:
  - `test/ledger_ui/components/count_up_test.exs`
  - `test/ledger_ui/i18n_formats_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/count_up.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
