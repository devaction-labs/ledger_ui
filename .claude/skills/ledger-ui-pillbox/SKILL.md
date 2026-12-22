---
name: ledger-ui-pillbox
description: >-
  Working on the Ledger UI component pillbox (pillbox) in the ledger_ui repo: Multiple (or single) choice drawn as pills inside the field, with a searchable list under it.
disable-model-invocation: true
---

# LedgerUI.Components.Pillbox

Components: `<.pillbox>`. Source: `lib/ledger_ui/components/pillbox.ex`.

## How it works

Multiple (or single) choice drawn as pills inside the field, with a searchable list under it. It is the `LedgerUI.Components.Select` listbox (`multiple`, `search="panel"`) and shares its hook, `LedgerUI.Select` (`priv/static/ledger_ui/hooks/select.js`).

- Source: `lib/ledger_ui/components/pillbox.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Pillbox`).
- Hooks: none, nothing to import in JS.

## Use

Multiple (or single) choice drawn as pills inside the field, with a searchable list
under it. It is the `LedgerUI.Components.Select` listbox (`multiple`, `search="panel"`)
and shares its hook, `LedgerUI.Select` (`priv/static/ledger_ui/hooks/select.js`).

    <.pillbox field={@form[:categories]} label="Categories" options={@categories} />
    <.pillbox name="tags" options={@tags} value={@chosen} create create_label="Create" />
    <.pillbox name="branches" options={@branches} value={@chosen} overflow="wrap" />
    <.pillbox name="product_id" value={@product_id} options={@products} multiple={false} />

The pills are submitted as `name[]` (an empty `name[]` first, so an emptied field still
reaches the server); `multiple={false}` submits `name`. Each change fires a bubbling `input`
event for `phx-change`. `readonly` keeps the values in the form but takes the x, the chevron
and the list away; `disabled` also leaves them out of the form.

Options may carry `:count` (a faint mono number at the right of the row) and `:color` /
`:initials` (a person: the pill gets a 22px avatar), `:hint` (a badge at the right of the row) and
`:description` (a second line, `text-xs text-muted`). `search={false}` leaves the filter box out.

## `<.pillbox>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `options` | `:list` | `[]` |  |
| `selected_options` | `:list` | `[]` |  |
| `label` | `:string` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `multiple` | `:boolean` | `true` |  |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `panel_min_width` | `:string` | `nil` | Minimum width of the list (e.g. `"420px"`); by default it is as wide as the field (at least 220px). It never goes past the window. |
| `panel_class` | `:any` | `nil` |  |
| `placeholder` | `:string` | `nil` |  |
| `search_placeholder` | `:string` | `nil` |  |
| `overflow` | `:string` | `"one"` | `one`, `wrap` |
| `create` | `:boolean` | `false` |  |
| `create_label` | `:string` | `nil` |  |
| `create_hint` | `:string` | `"↵"` |  |
| `empty_label` | `:string` | `nil` |  |
| `removable` | `:boolean` | `true` | An x on each pill. `false` draws plain pills (they are still removed from the list). |
| `chevron` | `:boolean` | `true` | The chevron at the end of the field. Without it more pills fit before the `+N`. |
| `clear` | `:boolean` | `false` |  |
| `clear_label` | `:string` | `nil` |  |
| `remove_label` | `:string` | `nil` |  |
| `hidden_label` | `:string` | `nil` |  |
| `readonly` | `:boolean` | `false` |  |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` - Shape of the field; the chips follow it. |
| `disabled` | `:boolean` | `false` |  |
| `search` | `:any` | `"panel"` | `panel`, `none`, `false` - Where the filter box is: `"panel"` (default) or `false` / `"none"` for a list without a search field. |
| `on_search` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the text typed). |
| `debounce` | `:integer` | `300` |  |
| `cache` | `:boolean` | `true` | With `on_search`, the browser keeps the last 20 answers (per text) while the field is mounted: a text already searched shows its answer at once and is still sent to the server, which wins when it replies. `cache={false}` sends every text without showing earlier answers (for results that change all the time). |
| `target` | `:any` | `nil` |  |
| `on_load_more` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the text and the offset). |
| `has_more` | `:boolean` | `false` |  |
| `loading_label` | `:string` | `nil` |  |
| `open` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |
| `remote` | `:map` | `nil` | `@remote.name` of `LedgerUI.Remote.attach/3`: fills `options`, `selected_options`, `on_search`, `on_load_more`, `has_more` and `debounce` (the search is handled by the helper). |
| `option_wrap` | `:boolean` | `false` | `true`: the long label of each option of the list wraps onto more lines and the row grows (at least 34px) instead of ending in an ellipsis. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `form`, `required`.

Slots:

- `<:option>` - Content of a row (receives the normalized option). Without it a row draws the label and, when the option has a `description`, that text under it (`text-xs text-muted`).

## Implement / change

- Source: `lib/ledger_ui/components/pillbox.ex`
- Tests:
  - `test/ledger_ui/components/listbox_aria_test.exs`
  - `test/ledger_ui/components/on_js_test.exs`
  - `test/ledger_ui/components/pillbox_test.exs`
  - `test/ledger_ui/components/select_test.exs`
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
