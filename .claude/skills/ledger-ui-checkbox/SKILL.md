---
name: ledger-ui-checkbox
description: >-
  Working on the Ledger UI component checkbox (checkbox, checkbox_group) in the ledger_ui repo: `checkbox/1` (the box with label and description) and `checkbox_group/1` (one checkbox per option of a list field).
disable-model-invocation: true
---

# LedgerUI.Components.Checkbox

Components: `<.checkbox>`, `<.checkbox_group>`. Source: `lib/ledger_ui/components/checkbox.ex`.

## How it works

`checkbox/1` (the box with label and description) and `checkbox_group/1` (one checkbox per option of a list field).

- Source: `lib/ledger_ui/components/checkbox.ex`
- Hooks: `LedgerUI.Indeterminate`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Checkbox`).
- Hook `LedgerUI.Indeterminate` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

`checkbox/1` (the box with label and description) and `checkbox_group/1` (one
checkbox per option of a list field).

    <.checkbox name="terms" label="I agree" />
    <.checkbox field={@form[:remember]} label="Remember me" color="primary" />
    <.checkbox name="pro" label="Pro plan" description="Billed yearly" color="primary" checked />
    <.checkbox name="all" label="Select all (3 of 8)" indeterminate />

    <.checkbox_group field={@form[:roles]} label="Roles"
      options={[{"Admin", "admin"}, {"Editor", "editor"}]} />
    <.checkbox_group field={@form[:channels]} variant="chip" color="primary" options={[
      %{label: "E-mail", value: "email", count: 3}, %{label: "WhatsApp", value: "whatsapp"}]} />

Inside a form a named checkbox sends `unchecked_value` through a hidden input when it is off
(`hidden_input={false}` skips it), so the field is always in the params. `indeterminate`
draws the dash of a partial selection (`data-ind`); the `indeterminate` property and
`aria-checked="mixed"` are set by the `LedgerUI.Indeterminate` hook
(`priv/static/ledger_ui/hooks/indeterminate.js`), so the box needs an `id`: it is taken from
`id`, the field, the name or the label. Pass `false` when the box can leave that state; a
click clears the dash.

Extra HTML attributes (`form`, `required`, `phx-click`, `data-*`...) go to the `<input>`.

## `<.checkbox>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `checked` | `:boolean` | `nil` |  |
| `indeterminate` | `:boolean` | `nil` |  |
| `checked_value` | `:string` | `"true"` |  |
| `unchecked_value` | `:string` | `"false"` |  |
| `hidden_input` | `:boolean` | `true` |  |
| `color` | `:string` | `"primary"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `variant` | `:string` | `"basic"` | `basic`, `outline` |
| `filled` | `:boolean` | `false` |  |
| `shape` | `:string` | `"square"` | `square`, `circle` |
| `size` | `:string` | `"md"` | `nil`, `xs`, `sm`, `md`, `lg` |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `description` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `disabled` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | Demo animation (CSS only): the box fills and the tick draws by itself. |
| `wrapper_class` | `:any` | `nil` | Classes of the block that wraps box and errors. |
| `class` | `:any` | `nil` | Classes of the label (the clickable row). |
| `style` | `:string` | `nil` | Inline style of the label, not of the input. |

Any other HTML/phx attribute goes to the root element, including `form`, `required`, `autofocus`.

Slots:

- `<:inner_block>`

## `<.checkbox_group>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `options` | `:list` | `[]` |  |
| `color` | `:string` | `"primary"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `variant` | `:string` | `"basic"` | `basic`, `outline`, `card`, `chip` |
| `filled` | `:boolean` | `false` |  |
| `shape` | `:string` | `"square"` | `square`, `circle` |
| `size` | `:string` | `"md"` | `xs`, `sm`, `md`, `lg` |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `disabled` | `:boolean` | `false` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:checkbox>` - attrs: `value`, `label`, `color`, `disabled`, `description`, `count`, `icon`

## Implement / change

- Source: `lib/ledger_ui/components/checkbox.ex`
- Tests:
  - `test/ledger_ui/components/checkbox_test.exs`
  - `test/ledger_ui/perf/table_checkbox_literal_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/indeterminate.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
