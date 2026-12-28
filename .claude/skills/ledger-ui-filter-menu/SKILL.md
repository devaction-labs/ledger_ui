---
name: ledger-ui-filter-menu
description: >-
  Working on the Ledger UI component filter_menu (filter_menu) in the ledger_ui repo: A filter button that opens a menu of filters: one row per group that opens a second panel to its side with the group's options as checkboxes (or radios), plus flat sections (a sort order) in the same menu.
disable-model-invocation: true
---

# LedgerUI.Components.FilterMenu

Components: `<.filter_menu>`. Source: `lib/ledger_ui/components/filter_menu.ex`.

## How it works

A filter button that opens a menu of filters: one row per group that opens a second panel to its side with the group's options as checkboxes (or radios), plus flat sections (a sort order) in the same menu. Behaviour lives in the `LedgerUI.FilterMenu` hook (`priv/static/ledger_ui/hooks/filter_menu.js`): opening, submenus, keyboard (arrows, Enter, Esc, `ArrowRight` into a submenu) and staging never leave the browser.

- Source: `lib/ledger_ui/components/filter_menu.ex`
- Hooks: `LedgerUI.FilterMenu`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.FilterMenu`).
- Hook `LedgerUI.FilterMenu` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A filter button that opens a menu of filters: one row per group that opens a second panel to
its side with the group's options as checkboxes (or radios), plus flat sections (a sort order)
in the same menu. Behaviour lives in the `LedgerUI.FilterMenu` hook
(`priv/static/ledger_ui/hooks/filter_menu.js`): opening, submenus, keyboard (arrows, Enter,
Esc, `ArrowRight` into a submenu) and staging never leave the browser.

    <.form for={@form} phx-submit="apply_filters">
      <.filter_menu id="orders-filter" label="Filtrar" locale="pt_BR" variant="outline" size="sm"
        groups={[
          %{name: "filter[status]", label: "Status", icon: "checkmark-circle-02",
            value: @filter["status"],
            options: [{"Faturado", "invoiced", 3}, {"Aprovado", "approved", 2}]},
          %{name: "filter[sort]", label: "Ordenar por", caption: "Ordenar por",
            display: :section, type: :single, value: @filter["sort"],
            options: [{"Mais recentes", "recent"}, {"Maior valor", "value"}]}
        ]} />
    </.form>

Every option is a real input (`filter[status][]` for a multiple group, `filter[sort]` for a
single one), so a form posts them. In `mode="apply"` (default) ticks only stage: the group's
row shows how many are staged, Apply shows how many records they leave (the options' `count`,
or `results`), Clear unticks the filter groups and closing the menu any other way takes the
staged values back; the trigger shows how many values are applied (the groups' `value`).
`mode="live"` has no Apply: every tick reaches the form's `phx-change` and `on_change`.

`on_change`, `on_apply` and `on_clear` push `%{"id" => id, "values" => %{group_name => [..] | "x"}}`
to `target`. A `:single` group takes `custom: true` (or the row's text): a last row that
opens two date fields; the value is then `"custom:FROM..TO"` (ISO days), parsed by
`custom_range/1`. A `:group` slot takes the same attributes as a group and your own content
(any checkbox/radio inputs with a `name`, and `data-lu-count` for what Apply counts).

With no groups and no `:group` slot the panel shows a small empty state (`empty_label`, default
"No filters available" / "Nenhum filtro disponível") and hides the Clear/Apply footer.

## Locale

The texts (Filters, Clear, Apply, Custom…, From, To, results, empty state) follow the `locale`
attr (`"en"` or `"pt_BR"`), else the process locale, else `config :ledger_ui, locale:` (see
`LedgerUI.I18n`).

## `<.filter_menu>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `label` | `:string` | `nil` |  |
| `icon` | `:any` | `nil` | Icon before the value (default: the funnel). `false` draws none (a `filter_chip` hides it by itself). |
| `empty_label` | `:string` | `nil` | Text of the empty panel (no groups, no `:group` slot). |
| `groups` | `:list` | `[]` |  |
| `mode` | `:string` | `"apply"` | `apply`, `live` |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `results` | `:integer` | `nil` |  |
| `variant` | `:string` | `"outline"` | `solid`, `glow`, `outline`, `soft`, `bordered`, `flat` |
| `color` | `:string` | `"neutral"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `size` | `:string` | `"md"` | `xs`, `sm`, `md`, `lg`, `xl` |
| `dashed` | `:boolean` | `false` |  |
| `show_count` | `:any` | `true` | `true`, `false`, `multi` - Show the count of applied values in the trigger. `"multi"` shows it only from 2 applied values. `false` never draws it (for a filter chip with its own label); the per-group counts in the open panel stay. |
| `placement` | `:string` | `"bottom-start"` | `bottom`, `bottom-end`, `bottom-start`, `left`, `left-end`, `left-start`, `right`, `right-end`, `right-start`, `top`, `top-end`, `top-start` |
| `open` | `:boolean` | `false` |  |
| `on_change` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the staged values). |
| `on_apply` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the applied values). |
| `on_clear` | `:any` | `nil` | An event name (pushed with `%{"id", "values"}`) or a `%JS{}` (run in the browser). |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:group>` - attrs: `name`, `label`, `icon`, `display`, `type`, `caption`, `custom`, `value`
- `<:trigger>` - The text of the button, as markup (instead of `label`).

## Implement / change

- Source: `lib/ledger_ui/components/filter_menu.ex`
- Tests:
  - `test/ledger_ui/components/filter_chip_test.exs`
  - `test/ledger_ui/components/filter_menu_test.exs`
  - `test/ledger_ui/i18n_formats_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/filter_menu.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
