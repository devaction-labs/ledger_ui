---
name: ledger-ui-tags-input
description: >-
  Working on the Ledger UI component tags_input (tags_input) in the ledger_ui repo: A tag input: what is typed becomes a tag on Enter, Tab or a comma (pasting a comma separated list creates several); tags are removed with Backspace or their remove button.
disable-model-invocation: true
---

# LedgerUI.Components.TagsInput

Components: `<.tags_input>`. Source: `lib/ledger_ui/components/tags_input.ex`.

## How it works

A tag input: what is typed becomes a tag on Enter, Tab or a comma (pasting a comma separated list creates several); tags are removed with Backspace or their remove button. Behaviour lives in the `LedgerUI.TagsInput` hook (`priv/static/ledger_ui/hooks/tags_input.js`).

- Source: `lib/ledger_ui/components/tags_input.ex`
- Hooks: `LedgerUI.TagsInput`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.TagsInput`).
- Hook `LedgerUI.TagsInput` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A tag input: what is typed becomes a tag on Enter, Tab or a comma (pasting a comma separated
list creates several); tags are removed with Backspace or their remove button. Behaviour lives
in the `LedgerUI.TagsInput` hook (`priv/static/ledger_ui/hooks/tags_input.js`).

    <.tags_input label="Tags" placeholder="Enter tags" field={@form[:tags]} removable />
    <.tags_input name="tags" value={["awesome", "neat"]} removable restore_on_backspace />
    <.tags_input name="tags" value="clear,items" clearable max={5} />

`value` is a list of strings or a comma separated string. The tags are submitted as `name[]`
(plus an empty `name[]`, so an empty list still reaches the server) through a hidden
`<select multiple>`, and each change fires a bubbling `input` event for `phx-change`.
`suggestions` (or `options`) are offered in the list while typing; with `create={false}` only
listed options can be chosen and `on_search` pushes `%{"id" => id, "query" => text}` to
`target` (or the LiveView), which answers by re-rendering `options`.

## `<.tags_input>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `placeholder` | `:string` | `nil` |  |
| `suggestions` | `:list` | `[]` |  |
| `options` | `:list` | `nil` |  |
| `selected_options` | `:list` | `[]` |  |
| `create` | `:boolean` | `true` |  |
| `on_search` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the text typed). |
| `debounce` | `:integer` | `300` |  |
| `removable` | `:boolean` | `false` |  |
| `clearable` | `:boolean` | `false` |  |
| `clear_label` | `:string` | `nil` |  |
| `remove_label` | `:string` | `nil` |  |
| `create_label` | `:string` | `nil` |  |
| `persist` | `:boolean` | `true` |  |
| `restore_on_backspace` | `:boolean` | `false` |  |
| `create_hint` | `:string` | `nil` |  |
| `max` | `:integer` | `nil` |  |
| `counter` | `:boolean` | `true` |  |
| `limit_placeholder` | `:string` | `nil` |  |
| `create_position` | `:string` | `"top"` | `top`, `bottom` |
| `compact` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | Demo animation (CSS only): the last tag fades in and `loop_text` is typed after it, over and over. |
| `loop_text` | `:string` | `nil` | The text typed by `loop`. |
| `no_results` | `:string` | `nil` |  |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` - Shape of the field; the tags follow it. |
| `disabled` | `:boolean` | `false` |  |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `form`.

Slots:

- `<:item>`
- `<:option>`

## Implement / change

- Source: `lib/ledger_ui/components/tags_input.ex`
- Tests:
  - `test/ledger_ui/components/listbox_aria_test.exs`
  - `test/ledger_ui/components/option_class_test.exs`
  - `test/ledger_ui/components/tags_input_test.exs`
  - `test/ledger_ui/perf/select_tags_patch_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/tags_input.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
