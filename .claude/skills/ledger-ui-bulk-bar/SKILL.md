---
name: ledger-ui-bulk-bar
description: >-
  Working on the Ledger UI component bulk_bar (bulk_bar) in the ledger_ui repo: The bar of bulk actions for a table with selection: how many are selected, optional fields, buttons for the actions and a close that clears the selection.
disable-model-invocation: true
---

# LedgerUI.Components.BulkBar

Components: `<.bulk_bar>`. Source: `lib/ledger_ui/components/bulk_bar.ex`.

## How it works

The bar of bulk actions for a table with selection: how many are selected, optional fields, buttons for the actions and a close that clears the selection. It shows only while `count` is above zero.

- Source: `lib/ledger_ui/components/bulk_bar.ex`
- Hooks: `LedgerUI.BulkBar`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.BulkBar`).
- Hook `LedgerUI.BulkBar` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

The bar of bulk actions for a table with selection: how many are selected, optional fields,
buttons for the actions and a close that clears the selection. It shows only while `count` is
above zero.

    <.bulk_bar
      id="orders-bulk"
      count={@count}
      label="selecionado"
      label_plural="selecionados"
      total={@total}
      on_select_all="select_all"
      on_clear="clear_selection"
    >
      <:action icon="file" phx-click="issue">Emitir NF-e</:action>
      <:action icon="download" phx-click="export">Exportar</:action>
      <:action variant="danger" icon="trash" phx-click="delete" confirm="Excluir 3 pedidos?"
        confirm_text="Os rascunhos somem para todos." confirm_label="Excluir" cancel_label="Cancelar">
        Excluir
      </:action>
    </.bulk_bar>

Texts come from outside (`label`, `label_plural`, `select_all_label` with `%{total}`,
`clear_label`); nothing is pluralized here.

## Looks

  * `inverse` (default), `soft` and `solid`: the selection pill (dark, accent-soft and accent).
  * `inline`: the strip at the top of a table (a panel tinted with the accent, no wrap), in
    this order: an indeterminate checkbox that clears the selection, the count, "select all", a
    rule, the `:field`s, the actions, a rule and a close (`clear_label` as `aria-label` and
    `title`; only with `on_clear`). Every `:action` is a ghost button (no border); `danger` (or
    `neg`) is ghost with the negative colour (`data-neg`). A `:field` is ghost too: the strip
    strips border, fill and shadow from the buttons inside it (not from `role="menuitem"`), so a
    dropdown toggle looks ghost; if the control is not a plain button, pass `variant="ghost"`
    to the inner `<.button>`.

  * `float` (the canvas template's bar): a dark pill absolutely positioned at the
    bottom center of the closest positioned ancestor (the app shell), with the count, one
    `:action` per button (`variant="danger"` is red and set apart by a rule) and the close. It
    ignores `floating`, `progress` and the `confirm` of an action (the action runs at once).

An `:action` takes `variant` `default`, `primary`, `danger`, `ghost` or `neg` in every look
(`ghost` is the same as `default`, `neg` the same as `danger`: the pills keep their ghost
buttons, the `danger` one set apart by a rule).

`canvas` (default `false`) gives the `inverse`/`soft`/`solid` pill the canvas look (`np-bulkf`):
a leading indeterminate checkbox (accent-500, a dash; it clears the selection, `check_label` as
`aria-label`), rules between the count/"select all", the fields/actions and the close, "select
all" in accent-300, a `danger` action with the negative colour and no line wrap. The close
button has `clear_label` as `title` in every look.

A floating pill is centred at `left: 50%` plus `margin-left: var(--lu-bulk-offset, 0px)`. `offset` (an
integer, in px) sets that variable on the bar, so the app can centre it in the content area
(`offset={136}` beside a 272px sidebar, `offset={-74}` with the assistant panel open); an app
can also set `--lu-bulk-offset` in its own CSS. Default: `0`, the bar stays at the viewport centre.

`offset="auto"` centres the pill on the main area of the `shell` with CSS only: it sits at
`left: calc(50% + (var(--lu-sidebar-w, 0px) - var(--lu-aside-w, 0px)) / 2)`, and the shell sets
`--lu-sidebar-w` to the current width of its menu (open, closed or collapsed; see
`LedgerUI.Components.Shell`). A right panel the app docks sets `--lu-aside-w`. Outside a shell
both fall back to `0px`: the plain centre.

`floating` (default) pins a pill to the bottom center of the viewport; `floating={false}` lays
it out where it is (a bar inside a card or a toolbar). `progress`/`progress_max` turn the bar
into a progress bar while a bulk action runs. Esc runs `on_clear` (`phx-window-keydown`).

An `:action` with `confirm` opens a small card first (above the bar when floating, below
otherwise); only its confirm button runs the action's `phx-click`. A `disabled` action keeps the
focus (`aria-disabled`) and renders no `phx-*` attributes.

## Optimistic count (`for`)

`for` is the DOM id of the `<.table>`/`<.card_table>` the bar belongs to. The table sends a
`lu:selection` DOM event on each click of a checkbox (`detail: {id, count, delta, ids}`: `count`
and `ids` are the checked rows of the page, `delta` how many rows differ from what the server
last rendered); the bar (`LedgerUI.BulkBar` hook) shows `count + delta` in the browser at once:
it appears with the first selection, its text follows and it hides when the last one is
cleared. The server prevails: its `count` is what the bar rebuilds from on every patch, and when
the server answered and kept the old selection the table settles back and so does the bar. Where
the server confirms the number already shown nothing is touched (no flicker).

Without `for` nothing changes: the bar renders only while `count` is above zero. With `for` it is
always rendered, `hidden` (and `data-lu-empty`) while `count` is zero, so the browser has
something to show. Its count text is the one of `label`/`label_plural` (`data-lu-one`,
`data-lu-many`); the "select all" link and the progress state come from the server only.

Styled only with Tailwind utilities.

## `<.bulk_bar>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `for` | `:string` | `nil` | DOM id of the table this bar belongs to: the bar shows the table's selection at once (`lu:selection`), the server's `count` confirms or corrects it. Always rendered (`hidden` at zero). |
| `count` (required) | `:integer` |  | How many are selected; the bar shows only above zero. |
| `label` | `:string` | `nil` | The text after the count, for one selected. |
| `label_plural` | `:string` | `nil` |  |
| `total` | `:integer` | `nil` | How many there are in all (every page). |
| `select_all_label` | `:string` | `nil` |  |
| `on_clear` | `:any` | `nil` |  |
| `on_select_all` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `clear_label` | `:string` | `nil` |  |
| `check_label` | `:string` | `nil` | `aria-label` of the `inline` checkbox. |
| `show_esc` | `:boolean` | `false` |  |
| `variant` | `:string` | `"inverse"` | `inverse`, `soft`, `solid`, `inline`, `float` |
| `floating` | `:boolean` | `true` |  |
| `canvas` | `:boolean` | `false` | Canvas look of the pill (checkbox, rules, accent-300 select all, negative danger). |
| `offset` | `:any` | `nil` | Horizontal shift of the floating pill: an integer in px (`--lu-bulk-offset`), or `"auto"` to centre it on the shell's main area; default 0. |
| `progress` | `:integer` | `nil` |  |
| `progress_max` | `:integer` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - attrs: `variant`, `disabled`, `icon`, `confirm`, `confirm_text`, `confirm_label`, `cancel_label`, `id`, `title`, `aria-label`, `phx-click`, `phx-target`, `phx-disable-with`, `phx-value-id` - A button.
- `<:field>` - A control (a select, an input) in the bar.

## Implement / change

- Source: `lib/ledger_ui/components/bulk_bar.ex`
- Tests:
  - `test/ledger_ui/components/bulk_bar_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/bulk_bar.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
