---
name: ledger-ui-view-switcher
description: >-
  Working on the Ledger UI component view_switcher (view_switcher) in the ledger_ui repo: The views of a collection (List, Board, Table...) as a segmented control, with an optional "+ View" menu to add one and a menu of saved views.
disable-model-invocation: true
---

# LedgerUI.Components.ViewSwitcher

Components: `<.view_switcher>`. Source: `lib/ledger_ui/components/view_switcher.ex`.

## How it works

The views of a collection (List, Board, Table...) as a segmented control, with an optional "+ View" menu to add one and a menu of saved views. Styled only with Tailwind utilities; every part carries `data-part` (`view-switcher`, `view-switcher-seg`, `view-switcher-view`, `view-switcher-count`, `view-switcher-saved`, `view-switcher-add`).

- Source: `lib/ledger_ui/components/view_switcher.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ViewSwitcher`).
- Hooks: none, nothing to import in JS.

## Use

The views of a collection (List, Board, Table...) as a segmented control, with an
optional "+ View" menu to add one and a menu of saved views. Styled only with Tailwind
utilities; every part carries `data-part` (`view-switcher`, `view-switcher-seg`,
`view-switcher-view`, `view-switcher-count`, `view-switcher-saved`, `view-switcher-add`).

    <.view_switcher
      id="invoice-views"
      value={@view}
      on_change="set_view"
      on_add="add_view"
      views={[%{label: "List", value: "list", icon: "list"}, %{label: "Board", value: "board", icon: "kanban"}]}
      options={[%{label: "Table", value: "table", icon: "table", description: "Table view"}]}
    />

`views` are maps with `:label`, `:value` and optionally `:icon`, `:count`, `:disabled`,
`:patch`/`:navigate`/`:href` (a link, `aria-current="page"` when chosen); plain strings
stand for `%{label: s, value: s}`. A tab sends `on_change` with `%{"view" => value}`.

`options` are the views the menu offers (`:label`, `:value`, `:icon`, `:description`, `:added`,
`:disabled`); choosing one sends `on_add` with `%{"view" => value}`. The menu is a
`dropdown/1` with id `"#{id}-add"`. `saved` (same shape) adds a menu of saved views
(`on_saved`, `saved_value`, `saved_label`).

Without `options` and `saved` the root is the segmented control itself; otherwise a row wraps
it. The chosen view is read from `aria-current="page"` (links) or `aria-pressed` (buttons); the menu
triggers carry `aria-haspopup`/`aria-expanded`/`aria-controls` (rendered by `dropdown/1`).
`data-lu-single` is set on the control when a `value` is chosen (the legacy script then moves
`aria-pressed` on click, before the server answers).

## `<.view_switcher>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `value` | `:any` | `nil` |  |
| `current` | `:any` | `nil` | Alias of `value`. |
| `views` | `:list` | `[]` |  |
| `options` | `:list` | `[]` |  |
| `saved` | `:list` | `[]` |  |
| `saved_value` | `:any` | `nil` |  |
| `saved_label` | `:string` | `nil` |  |
| `on_change` | `:any` | `nil` |  |
| `on_add` | `:any` | `nil` |  |
| `on_saved` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `add_label` | `:string` | `nil` |  |
| `menu_title` | `:string` | `nil` |  |
| `stretch` | `:boolean` | `false` | The views share the width of the control equally (each `flex-1`, content centered). |
| `loop` | `:boolean` | `false` | The canvas demo animation: a highlight slides over the views, 6s per round. It implies `stretch`. |
| `columns` | `:integer` | `2` | `1`, `2` |
| `placement` | `:string` | `"bottom-start"` | `bottom-start`, `bottom`, `bottom-end`, `top-start`, `top`, `top-end`, `left-start`, `left`, `left-end`, `right-start`, `right`, `right-end` - Where the menu opens, as in `dropdown/1`. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/view_switcher.ex`
- Tests:
  - `test/ledger_ui/api_consistency_test.exs`
  - `test/ledger_ui/components/view_switcher_test.exs`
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
