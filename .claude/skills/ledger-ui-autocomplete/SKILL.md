---
name: ledger-ui-autocomplete
description: >-
  Working on the Ledger UI component autocomplete (autocomplete) in the ledger_ui repo: A text input with a list of suggestions under it.
disable-model-invocation: true
---

# LedgerUI.Components.Autocomplete

Components: `<.autocomplete>`. Source: `lib/ledger_ui/components/autocomplete.ex`.

## How it works

A text input with a list of suggestions under it. The person types, the list narrows (or the server searches) and choosing a suggestion sets the field. Behaviour lives in the `LedgerUI.Autocomplete` hook (`priv/static/ledger_ui/hooks/autocomplete.js`).

- Source: `lib/ledger_ui/components/autocomplete.ex`
- Hooks: `LedgerUI.Autocomplete`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Autocomplete`).
- Hook `LedgerUI.Autocomplete` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A text input with a list of suggestions under it. The person types, the list narrows (or the
server searches) and choosing a suggestion sets the field. Behaviour lives in the
`LedgerUI.Autocomplete` hook (`priv/static/ledger_ui/hooks/autocomplete.js`).

    <.autocomplete field={@form[:customer_id]} label="Customer" options={@customers}
                   on_search="search_customers" placeholder="Pick a customer" clearable />

    <.autocomplete field={@form[:city]} options={["Salvador", "Santos"]} free_text />

The choice is submitted through a hidden input named like the field; the visible input only
shows the label. A bubbling `input` event fires from the hidden input, so a surrounding
`phx-change` runs. With `free_text` the typed text is the value.

Without `on_search` the list filters itself on the client (ignoring case and accents). With it
the hook pushes `%{"id" => id, "query" => text}` (after `debounce` ms and `search_threshold`
characters) to `target` or the LiveView, shows `loading_text` until the reply and the server
answers by re-rendering `options`. Options may carry `:hint` (a dimmed note at the right),
`:icon`, `:initials` (an avatar, `:tone` `"t1"`..`"t5"` picks its color, else taken from the label) and `:disabled`.

## `<.autocomplete>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `label_hint` | `:string` | `nil` | Muted text beside the label (`opcional`). |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `options` | `:list` | `[]` |  |
| `placeholder` | `:string` | `nil` |  |
| `disabled` | `:boolean` | `false` |  |
| `display_value` | `:string` | `nil` |  |
| `free_text` | `:boolean` | `false` |  |
| `on_search` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the text typed). |
| `debounce` | `:integer` | `300` |  |
| `cache` | `:boolean` | `true` | With `on_search`, the browser keeps the last 20 answers (per text) while the field is mounted: a text already searched shows its answer at once and is still sent to the server, which wins when it replies. `cache={false}` sends every text without showing earlier answers (for results that change all the time). |
| `search_threshold` | `:integer` | `0` |  |
| `target` | `:any` | `nil` |  |
| `open_on_focus` | `:boolean` | `false` |  |
| `clearable` | `:boolean` | `false` |  |
| `clear_label` | `:string` | `nil` |  |
| `no_results` | `:string` | `nil` |  |
| `loading_text` | `:string` | `nil` |  |
| `create` | `:string` | `nil` |  |
| `on_create` | `:any` | `nil` |  |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `open` | `:boolean` | `false` | Renders the list open (static previews). |
| `class` | `:any` | `nil` |  |
| `remote` | `:map` | `nil` | `@remote.name` of `LedgerUI.Remote.attach/3`: fills `options`, `on_search`, `debounce` and, for a value no longer in the options, `display_value`. |
| `option_wrap` | `:boolean` | `false` | `true`: the long label of each option of the list wraps onto more lines and the row grows (at least 34px), as in `select` and `pillbox`. The field keeps its size. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `autofocus`, `form`, `required`.

Slots:

- `<:option>`
- `<:prefix>`

## Implement / change

- Source: `lib/ledger_ui/components/autocomplete.ex`
- Tests:
  - `test/ledger_ui/components/autocomplete_test.exs`
  - `test/ledger_ui/components/filter_chip_test.exs`
  - `test/ledger_ui/components/listbox_aria_test.exs`
  - `test/ledger_ui/components/option_class_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/autocomplete.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
