---
name: ledger-ui-select
description: >-
  Working on the Ledger UI component select (select, listbox) in the ledger_ui repo: Select: the styled native `<select>` (`native`) and a searchable listbox driven by the `LedgerUI.Select` hook (`priv/static/ledger_ui/hooks/select.js`).
disable-model-invocation: true
---

# LedgerUI.Components.Select

Components: `<.select>`, `<.listbox>`. Source: `lib/ledger_ui/components/select.ex`.

## How it works

Select: the styled native `<select>` (`native`) and a searchable listbox driven by the `LedgerUI.Select` hook (`priv/static/ledger_ui/hooks/select.js`).

- Source: `lib/ledger_ui/components/select.ex`
- Hooks: `LedgerUI.Select`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Select`).
- Hook `LedgerUI.Select` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Select: the styled native `<select>` (`native`) and a searchable listbox driven by the
`LedgerUI.Select` hook (`priv/static/ledger_ui/hooks/select.js`).

    <.select native label="Type" options={~w(Wedding Birthday Other)} />
    <.select field={@form[:plan]} options={["Pro", "Scale", "Starter"]} />
    <.select field={@form[:states]} options={@states} multiple removable clearable />
    <.select field={@form[:author]} options={@authors} on_search="search_authors" target={@myself}>
      <:option :let={author}>{author.label} · {author.data.job}</:option>
    </.select>

Options are strings, `{label, value}` tuples, maps or `{group, options}` (see
`LedgerUI.Components.Select.Options`).

The listbox submits through a hidden `<select>` named like the field (`name[]` when
`multiple`) and fires a bubbling `input` event when the choice changes, so a surrounding
`phx-change` runs. Opening, closing, keyboard and filtering never leave the browser; a
value sent by the server wins over the one in the browser.

**Width:** the root is `w-[260px]` by default (`size="xs"` is `w-fit`: as wide as its content, so it sits at the end of a flex row, e.g. in the `:footer_action` of `kpi_card`, with no wrapper). In a form or a grid pass `class="w-full"` so the
control and the panel take the whole column (like the inputs next to it):

    <.select field={@form[:status]} options={@statuses} multiple class="w-full" />

**Search:** `search` is `"auto"` by default: the filter box is in the control for a single
select and at the top of the panel (focused when it opens) when `multiple`, where the
control is taken by the chips and the `+N`. `"control"`, `"panel"` and `"none"` are kept as
given.

**Height:** with `overflow="count"` (default) a `multiple` control has the height of an
input of the same `size` with 0, 1 or many chips; `overflow="wrap"` grows with the chips.

`on_search` pushes `%{"id" => id, "query" => text}` (after `debounce` ms) and
`on_load_more` pushes `%{"id" => id, "query" => text, "offset" => n}` to `target` or the
LiveView. Both are event names: a `%Phoenix.LiveView.JS{}` cannot receive the text, so `on_search`
raises an `ArgumentError` for one.

## `<.select>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `label_hint` | `:string` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `options` | `:list` | `[]` |  |
| `prompt` | `:string` | `nil` |  |
| `placeholder` | `:string` | `nil` |  |
| `multiple` | `:boolean` | `false` |  |
| `disabled` | `:boolean` | `false` |  |
| `native` | `:boolean` | `false` |  |
| `variant` | `:string` | `"outline"` | `outline`, `filled` |
| `size` | `:string` | `"md"` | `xs`, `sm`, `compact`, `md`, `lg`, `canvas` - Box height: `xs` 28px with 8px corners, a compact control (a card footer) whose root is as wide as its content (`w-fit`, no 260px), `sm` 32px with 9px corners (the filter trigger), `compact` 38px (the portal filters), `md` 36px (default), `lg` 40px with 12px corners, `canvas` 36px and the canvas' label (12.5px, 500, `ink-2`). |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` |
| `inline` | `:boolean` | `false` |  |
| `icon` | `:string` | `nil` | An icon before the text. |
| `removable` | `:boolean` | `false` |  |
| `clearable` | `:boolean` | `false` |  |
| `clear_label` | `:string` | `nil` |  |
| `remove_label` | `:string` | `nil` |  |
| `create` | `:boolean` | `false` |  |
| `create_label` | `:string` | `nil` |  |
| `create_hint` | `:string` | `nil` |  |
| `persist` | `:boolean` | `true` |  |
| `restore_on_backspace` | `:boolean` | `false` |  |
| `max` | `:integer` | `nil` |  |
| `overflow` | `:string` | `"count"` | `count`, `wrap` |
| `footer` | `:boolean` | `false` |  |
| `footer_count` | `:string` | `nil` |  |
| `footer_hint` | `:string` | `nil` |  |
| `more_label` | `:string` | `nil` |  |
| `no_results` | `:string` | `nil` |  |
| `no_match` | `:string` | `nil` | The empty row while a text is typed: `%{what}` (the `label`, lowercase) and `%{q}` (the text). Not used when `no_results` is given. |
| `search` | `:any` | `"auto"` | `auto`, `control`, `panel`, `none`, `:auto`, `true`, `false` - Where the filter box is: `"auto"` is `panel` when `multiple` and `control` otherwise. `:auto` puts it at the top of the panel (focused when it opens) only with more than 8 options; `true` always at the top of the panel; `false` none. |
| `search_placeholder` | `:string` | `nil` |  |
| `panel_min_width` | `:string` | `nil` | Minimum width of the list (e.g. `"420px"`); by default it is as wide as the field (at least 220px). It never goes past the window. |
| `panel_class` | `:any` | `nil` |  |
| `on_search` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the text typed). |
| `debounce` | `:integer` | `300` |  |
| `cache` | `:boolean` | `true` | With `on_search`, the browser keeps the last 20 answers (per text) while the field is mounted: a text already searched shows its answer at once and is still sent to the server, which wins when it replies. `cache={false}` sends every text without showing earlier answers (for results that change all the time). |
| `target` | `:any` | `nil` |  |
| `on_load_more` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the text and the offset). |
| `has_more` | `:boolean` | `false` |  |
| `loading_label` | `:string` | `nil` |  |
| `open` | `:boolean` | `false` | Renders the list open (static previews). |
| `class` | `:any` | `nil` |  |
| `remote` | `:map` | `nil` | `@remote.name` of `LedgerUI.Remote.attach/3`: fills `options`, `selected_options`, `on_search`, `on_load_more`, `has_more` and `debounce` (the search is handled by the helper). |
| `truncate` | `:boolean` | `true` | `false`: the chosen text of a single select wraps instead of ending in an ellipsis, and the box grows with it (at least the height of `size`). |
| `option_wrap` | `:boolean` | `false` | `true`: the long label of each option of the list wraps onto more lines and the row grows (at least 34px) instead of ending in an ellipsis. No effect on `native`. Not the same as `truncate`, which is about the chosen value in the field. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `form`, `autocomplete`, `required`.

Slots:

- `<:below>`
- `<:item>`
- `<:label_aside>`
- `<:option>` - The content of a row. A single select (without `:item`) also draws the chosen value with it (a leading dot, an icon...).
- `<:suffix>`

## `<.listbox>`

A static list of choices (the open panel of a select, without the trigger): the chosen row is
bold with a check, a `disabled` option is dimmed and a `hint` goes at the right.

    <.listbox value="pro" class="w-[280px]" options={[
      {"Pro", "pro"}, "Scale", "Starter",
      {"", [%{label: "Enterprise", hint: "Soon", disabled: true}]}]} />

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `options` (required) | `:list` |  | Options as in `select/1`; a `{label, [options]}` group is set apart by a divider (its label is drawn when not empty). |
| `value` | `:any` | `nil` | The chosen value (or list of values): its row is bold with a check. |
| `label` | `:string` | `nil` | Accessible name of the list. |
| `class` | `:any` | `nil` | Layout classes of the panel (`w-[280px]`). |

Slots:

- `<:option>` - Content of a row (receives the normalized option).

## Implement / change

- Source: `lib/ledger_ui/components/select.ex`
- Tests:
  - `test/ledger_ui/change_tracking_test.exs`
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/bulk_bar_test.exs`
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/filter_chip_test.exs`
  - `test/ledger_ui/components/listbox_aria_test.exs`
  - `test/ledger_ui/components/on_js_test.exs`
  - `test/ledger_ui/components/option_class_test.exs`
  - `test/ledger_ui/components/panelo_controls_test.exs`
  - `test/ledger_ui/components/parity_aurora_fixes_test.exs`
  - `test/ledger_ui/components/pillbox_test.exs`
  - `test/ledger_ui/components/select_test.exs`
  - `test/ledger_ui/perf/options_normalize_test.exs`
  - `test/ledger_ui/perf/select_tags_patch_test.exs`
  - `test/ledger_ui/perf/tooltip_select_diff_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/select.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
