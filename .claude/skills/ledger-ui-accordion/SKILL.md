---
name: ledger-ui-accordion
description: >-
  Working on the Ledger UI component accordion (accordion, accordion_item) in the ledger_ui repo: A list of sections that open under their titles (`<.accordion>` with `<.accordion_item>`).
disable-model-invocation: true
---

# LedgerUI.Components.Accordion

Components: `<.accordion>`, `<.accordion_item>`. Source: `lib/ledger_ui/components/accordion.ex`.

## How it works

A list of sections that open under their titles (`<.accordion>` with `<.accordion_item>`).

- Source: `lib/ledger_ui/components/accordion.ex`
- Hooks: `LedgerUI.Collapse`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Accordion`).
- Hook `LedgerUI.Collapse` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A list of sections that open under their titles (`<.accordion>` with `<.accordion_item>`).

    <.accordion id="faq" variant="bordered">
      <.accordion_item id="faq-1" title="Accordion Item 1" open>
        <p>Lorem ipsum dolor sit amet.</p>
      </.accordion_item>
      <.accordion_item id="faq-2" title="Accordion Item 2">...</.accordion_item>
    </.accordion>

    <.accordion id="help" variant="primary" color="warning">...</.accordion>

Variants: `canvas` (default), `basic`, `border-bottom`, `bordered`, `divided`, `primary` and
`advanced` (a `:header` of your own per item, with the chevron at its end). `color` tints the
`primary` style. One section is open at a time; `multiple` lets them open independently.

The browser owns which sections are open (the `LedgerUI.Collapse` hook,
`priv/static/ledger_ui/hooks/collapse.js`); the server's `open` wins when it changes,
`LedgerUI.open/close/toggle("faq-1")` work and `on_open` / `on_close` push `%{"id" => item_id}`
when they are event names. The ARIA is rendered by the server: the header is a `role="button"`
with `tabindex="0"`, `aria-expanded` and `aria-controls`, the body a `role="region"` labelled by
the header; the hook only updates `aria-expanded`.

## `<.accordion>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `variant` | `:string` | `"canvas"` | `advanced`, `basic`, `border-bottom`, `bordered`, `canvas`, `divided`, `primary` |
| `color` | `:string` | `"primary"` | `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `multiple` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - `accordion_item/1`s, after the `<:item>`s.
- `<:item>` - attrs: `title`, `open`, `id`, `class` - A section, its content the body: one `accordion_item/1`, with the id `<id>-<position>`.

## `<.accordion_item>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `title` | `:string` | `nil` |  |
| `open` | `:boolean` | `false` |  |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `toggle_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `trigger_class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:header>`
- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/accordion.ex`
- Tests:
  - `test/ledger_ui/components/accordion_test.exs`
  - `test/ledger_ui/components/midone_skin_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/collapse.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
