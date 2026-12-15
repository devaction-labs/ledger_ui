---
name: ledger-ui-pill-select
description: >-
  Working on the Ledger UI component pill_select (pill_select) in the ledger_ui repo: A quick filter of chips where the chosen ones take the accent: one choice by default, several with `multiple`.
disable-model-invocation: true
---

# LedgerUI.Components.PillSelect

Components: `<.pill_select>`. Source: `lib/ledger_ui/components/pill_select.ex`.

## How it works

A quick filter of chips where the chosen ones take the accent: one choice by default, several with `multiple`.

- Source: `lib/ledger_ui/components/pill_select.ex`
- Hooks: `LedgerUI.PillSelect`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.PillSelect`).
- Hook `LedgerUI.PillSelect` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A quick filter of chips where the chosen ones take the accent: one choice by default, several
with `multiple`.

    <.pill_select field={@form[:canal]} options={["Todos", "Balcão", "Online"]} />
    <.pill_select field={@form[:categorias]} multiple options={~w(Tintas Básico Ferramentas)} />
    <.pill_select name="canal" value="todos" options={[
      %{label: "Todos", value: "todos", count: 128},
      %{label: "Balcão", value: "balcao", count: 64}
    ]} />

Options are strings, `{label, value}` tuples or maps with `:label`, `:value`, `:count` and
`:disabled`. Each pill is a chip button (`aria-pressed` draws the chosen one) and the choice is made in the
browser by the `LedgerUI.PillSelect` hook; the values travel in hidden inputs (`name`, or
`name[]` with `multiple`, preceded by an empty one so an emptied choice still reaches the
server) that fire a bubbling `input` event, so the form's `phx-change` runs. Without a form,
`on_change` is pushed on each click with `%{"id" => id, "value" => value}` to `target`.

`on_change` is an event name or a `%Phoenix.LiveView.JS{}` (as in `segmented`): the JS is run on each
click, without the value (put it in the command, or read it from the hidden inputs).

## `<.pill_select>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `options` (required) | `:list` |  |  |
| `multiple` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `disabled` | `:boolean` | `false` |  |
| `on_change` | `:any` | `nil` | An event name (pushed with `%{"id" => id, "value" => value}`) or a `%JS{}` to run on a click. |
| `target` | `:any` | `nil` |  |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` - `pill` makes the chips fully round. |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `form`.

## Implement / change

- Source: `lib/ledger_ui/components/pill_select.ex`
- Tests:
  - `test/ledger_ui/components/on_js_test.exs`
  - `test/ledger_ui/components/pill_select_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/pill_select.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
