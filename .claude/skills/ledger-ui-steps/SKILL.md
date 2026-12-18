---
name: ledger-ui-steps
description: >-
  Working on the Ledger UI component steps (steps, stepper) in the ledger_ui repo: Steps: numbered or plain points joined by a line (`steps/1`) and the progress stepper of a wizard (`stepper/1`).
disable-model-invocation: true
---

# LedgerUI.Components.Steps

Components: `<.steps>`, `<.stepper>`. Source: `lib/ledger_ui/components/steps.ex`.

## How it works

Steps: numbered or plain points joined by a line (`steps/1`) and the progress stepper of a wizard (`stepper/1`). Both draw the canvas steps; `stepper variant="classic"` is the old bar of numbered squares. Styled only with Tailwind utilities; the colour enters as `--c`, `--c-on` and `--c-ink` (see `LedgerUI.Color`; `accent` is `primary`) and every part carries `data-part` (`steps`, `step`, `step-marker`, `step-label`, `step-sub`, `step-line`).

- Source: `lib/ledger_ui/components/steps.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Steps`).
- Hooks: none, nothing to import in JS.

## Use

Steps: numbered or plain points joined by a line (`steps/1`) and the progress stepper of a
wizard (`stepper/1`). Both draw the canvas steps; `stepper variant="classic"` is the old bar of
numbered squares. Styled only with Tailwind utilities; the colour enters as `--c`, `--c-on` and
`--c-ink` (see `LedgerUI.Color`; `accent` is `primary`) and every part carries `data-part`
(`steps`, `step`, `step-marker`, `step-label`, `step-sub`, `step-line`).

    <.stepper current={2}>
      <:step label="Account" sub="Tax id and address" />
      <:step label="Plan" />
      <:step label="Payment" />
    </.stepper>

    <.steps color="primary" size="sm">
      <:step label="Cart" state="done">1</:step>
      <:step label="Shipping" state="current">2</:step>
    </.steps>

`current` is the 0-based index of the step being worked on: the ones before are `done`, the
ones after `todo`; with `error` the current one is flagged. A step's own `state` wins. The
marker of a step is, in order: its `marker` text, its `icon`, a check when `done` (numbers for
the `xs`/`sm` dots), `!` when `error`, else its number.

Notes:

  * `color` and `size` on `stepper/1` are additions to the README (the canvas previews vary them).
  * Accessibility is rendered server-side: the root is `role="list"`, each step `role="listitem"`;
    the current (or flagged) one has `aria-current="step"` and, on `stepper/1`, every step has
    an `aria-label` with its label and its state name (`state_names`, e.g. "Company, Completed").
    A `:step` takes `style` (animation delays) and any other attribute.
  * The kit CSS classes the README mentions (`steps`, `step-primary`) are replaced by utilities.

## `<.steps>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `color` | `:string` | `"neutral"` | `neutral`, `primary`, `secondary`, `accent`, `info`, `success`, `warning`, `error` |
| `orientation` | `:string` | `"horizontal"` | `horizontal`, `vertical` |
| `size` | `:string` | `"md"` | `xs`, `sm`, `md`, `lg` |
| `line_space` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:step>` (required) - attrs: `label`, `color`, `ping`, `current`, `state`, `class`, `style`

## `<.stepper>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `orientation` | `:string` | `"horizontal"` | `horizontal`, `vertical` |
| `current` | `:integer` | `nil` |  |
| `error` | `:boolean` | `false` |  |
| `variant` | `:string` | `"canvas"` | `canvas`, `classic`, `inline`, `list` - `list`: the steps of a sign up on a dark panel (`auth_split`'s `:panel` slot), an `<ol>` of 38px rows (radius 9) with an 18px round number; the current one is a light row (`bg-on-inverse`, weight 500), the others `on-inverse` at 6% and the done ones show a check. It takes the colours of the inverse scope it is in, so put it in the `:panel` slot or in an element with `data-theme="light"` and `bg-inverse`. `inline`: the wizard bar of the app boards, an `<ol>` of 24px markers (a check on the inverse colour when done, a ringed one when current) and the label beside each, joined by 40px lines. |
| `state_names` | `:map` | `nil` | State name (`current`, `done`, `error`, `todo`) to the text of the `aria-label`; default: the locale's. |
| `color` | `:string` | `nil` | `nil`, `neutral`, `primary`, `secondary`, `accent`, `info`, `success`, `warning`, `error` |
| `size` | `:string` | `nil` | `nil`, `xs`, `sm`, `md`, `lg` |
| `loop` | `:boolean` | `false` | The animated mock: the steps fill in turn (stagger them with `style="--dl:1.4s"`); the states are not drawn. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:step>` (required) - attrs: `label`, `sub`, `state`, `marker`, `icon`, `class`, `style`

## Implement / change

- Source: `lib/ledger_ui/components/steps.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/steps_test.exs`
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
