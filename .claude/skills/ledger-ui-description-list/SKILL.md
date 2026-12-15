---
name: ledger-ui-description-list
description: >-
  Working on the Ledger UI component description_list (description_list) in the ledger_ui repo: Label and value pairs in a grid, as the canvas description list: the label small and faint, the value in the ink colour.
disable-model-invocation: true
---

# LedgerUI.Components.DescriptionList

Components: `<.description_list>`. Source: `lib/ledger_ui/components/description_list.ex`.

## How it works

Label and value pairs in a grid, as the canvas description list: the label small and faint, the value in the ink colour. For the short data of a detail (an order, a client). Styled only with Tailwind utilities.

- Source: `lib/ledger_ui/components/description_list.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.DescriptionList`).
- Hooks: none, nothing to import in JS.

## Use

Label and value pairs in a grid, as the canvas description list: the label small and faint, the
value in the ink colour. For the short data of a detail (an order, a client). Styled only with
Tailwind utilities.

    <.description_list cols={2}>
      <:item label="Razão social">Mercadinho Bom Preço Ltda</:item>
      <:item label="CNPJ" mono>12.345.678/0001-90</:item>
    </.description_list>

`cols` is 1 to 4. `layout="inline"` puts the label at the left and the value at the right. An
item with no content shows `empty` ("—"). An item takes `id`, `class` and `style` for its
`<dd>`, and `wrapper_id`, `wrapper_class` and `wrapper_style` for the `<div>` around the pair.

`divider` (inline layout) is `"all"` (the default: a line under every item), `"between"` (no
line under the last item of each column) or `"none"`. With `"between"` or `"none"` the spacing is
symmetric: `py-2.5` per item (`pt-2.5`/`pb-2.5`), the first row with no top padding, the last row with no bottom
padding, and no row gap. Which items are last is worked out on the server from the item count
and `cols` (items fill the grid by row), so it does not depend on the inner markup.

    <.description_list layout="inline" cols={1} divider="between">
      <:item label="Emitente">Fabmed</:item>
      <:item label="Empenho" mono>2026NE000123</:item>
    </.description_list>

## `<.description_list>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `cols` | `:integer` | `2` | `1`, `2`, `3`, `4` |
| `layout` | `:string` | `"stacked"` | `stacked`, `inline` |
| `divider` | `:string` | `"all"` | `all`, `between`, `none` - Inline layout lines: under every item (`all`), under all but the last of each column (`between`) or none. Anything but `all` also makes the spacing symmetric. |
| `variant` | `:string` | `nil` | `nil`, `stacked`, `inline` - The same as `layout`; it wins when given. |
| `density` | `:string` | `"default"` | `default`, `relaxed` - `relaxed`: 12.5px labels, regular-weight values, 4px between label and value and 16px between rows (stacked layout). |
| `empty` | `:string` | `"—"` |  |
| `class` | `:any` | `nil` |  |
| `style` | `:string` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:item>` (required) - attrs: `label`, `title`, `mono`, `id`, `class`, `style`, `wrapper_id`, `wrapper_class`, `wrapper_style` - A pair: `label`, and the value as content.

## Implement / change

- Source: `lib/ledger_ui/components/description_list.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/description_list_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
