---
name: ledger-ui-cash-timer
description: >-
  Working on the Ledger UI component cash_timer (cash_timer) in the ledger_ui repo: Status card of a cash register shift: an icon in the colour of the state, a title and a line, the time the register has been open (ticking in the browser) and a balance, a difference or an action.
disable-model-invocation: true
---

# LedgerUI.Components.CashTimer

Components: `<.cash_timer>`. Source: `lib/ledger_ui/components/cash_timer.ex`.

## How it works

Status card of a cash register shift: an icon in the colour of the state, a title and a line, the time the register has been open (ticking in the browser) and a balance, a difference or an action.

- Source: `lib/ledger_ui/components/cash_timer.ex`
- Hooks: `LedgerUI.Timer`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.CashTimer`).
- Hook `LedgerUI.Timer` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Status card of a cash register shift: an icon in the colour of the state, a title and a line, the
time the register has been open (ticking in the browser) and a balance, a difference or an action.

    <.cash_timer id="register-2" state="open" title="Caixa 2 aberto" subtitle="desde 08:00 · Marina"
      elapsed={24_130} amount="R$ 6.412,30" />

    <.cash_timer id="register-2" state="closed" title="Caixa 2 fechado" subtitle="ontem às 18:04">
      <:action><.button color="mono" size="sm">Abrir caixa</.button></:action>
    </.cash_timer>

    <.cash_timer id="check-2" state="alert" title="Conferência do caixa 2" difference="− R$ 12,50">
      <:stat label="Esperado">R$ 6.412,30</:stat>
      <:stat label="Contado">R$ 6.399,80</:stat>
    </.cash_timer>

`state` styles the card (`closed` dimmed, `alert` ringed in amber; the `difference` takes the
amber); the icon tile is always the accent colour. `elapsed` (seconds) shows the clock, which counts up in the browser with the
`LedgerUI.Timer` hook while the state is `open` and `running`; a new `elapsed` from the server
resets it. `amount_label` (default `"Em caixa"`) names the balance. Styled only with Tailwind
utilities.

## `<.cash_timer>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `state` | `:string` | `"open"` | `open`, `closed`, `alert` |
| `title` (required) | `:string` |  |  |
| `subtitle` | `:string` | `nil` |  |
| `elapsed` | `:integer` | `nil` | Seconds the register has been open: shows the clock. |
| `running` | `:boolean` | `true` |  |
| `static` | `:boolean` | `false` | No hook: the open clock stays on `elapsed` (it only blinks), as in the canvas samples. |
| `amount` | `:string` | `nil` |  |
| `amount_label` | `:string` | `nil` |  |
| `difference` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - A button at the right.
- `<:stat>` - attrs: `label` - A figure in the row under the head.

## Implement / change

- Source: `lib/ledger_ui/components/cash_timer.ex`
- Tests:
  - `test/ledger_ui/components/cash_timer_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/timer.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
