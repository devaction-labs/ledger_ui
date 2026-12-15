---
name: ledger-ui-input-group
description: >-
  Working on the Ledger UI component input_group (input_group, input_group_addon) in the ledger_ui repo: Joins inputs, addons, selects and buttons into one row with shared borders.
disable-model-invocation: true
---

# LedgerUI.Components.InputGroup

Components: `<.input_group>`, `<.input_group_addon>`. Source: `lib/ledger_ui/components/input_group.ex`.

## How it works

Joins inputs, addons, selects and buttons into one row with shared borders.

- Source: `lib/ledger_ui/components/input_group.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.InputGroup`).
- Hooks: none, nothing to import in JS.

## Use

Joins inputs, addons, selects and buttons into one row with shared borders.

    <.input_group>
      <.input_group_addon>R$</.input_group_addon>
      <.input name="amount" variant="plain" />
      <.input_group_addon>,00</.input_group_addon>
    </.input_group>

    <.input_group label="Price" size="sm" errors={["must be positive"]}>
      <.input_group_addon variant="filled">$</.input_group_addon>
      <.input name="amount" variant="plain" size="sm" state="error" />
    </.input_group>

The row is a `role="group"` named by the caption (`aria-labelledby`; give each group an `id`
when two share a label). With `errors` (or `state="error"`) every border of the row turns red,
and the row gets `aria-invalid` and an `aria-describedby` that points at the messages.

The group draws the shared border, so an `input/1` inside it takes `variant="plain"`.

## `<.input_group>`

Renders the row; `label` adds a caption above it, `help` and `errors` a line below.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `variant` | `:string` | `"outlined"` | `outlined`, `filled` |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `state` | `:string` | `nil` | `nil`, ``, `success`, `error` |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.input_group_addon>`

A text or icon box at either end (or between the inputs) of an `input_group`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"outline"` | `outline`, `filled` |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/input_group.ex`
- Tests:
  - `test/ledger_ui/components/input_group_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
