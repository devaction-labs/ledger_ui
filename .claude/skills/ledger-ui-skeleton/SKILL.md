---
name: ledger-ui-skeleton
description: >-
  Working on the Ledger UI component skeleton (skeleton, skeleton_group) in the ledger_ui repo: Loading placeholder that mirrors the final layout.
disable-model-invocation: true
---

# LedgerUI.Components.Skeleton

Components: `<.skeleton>`, `<.skeleton_group>`. Source: `lib/ledger_ui/components/skeleton.ex`.

## How it works

Loading placeholder that mirrors the final layout. Styled only with Tailwind utilities; the size comes from `class` (a block is 12px high until a `h-*` class says otherwise).

- Source: `lib/ledger_ui/components/skeleton.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Skeleton`).
- Hooks: none, nothing to import in JS.

## Use

Loading placeholder that mirrors the final layout. Styled only with Tailwind utilities; the
size comes from `class` (a block is 12px high until a `h-*` class says otherwise).

    <.skeleton class="h-3 w-40" animation="wave" />
    <.skeleton shape="circle" class="size-10" />

    <.skeleton_group label="Loading orders">
      <.skeleton class="w-3/5" />
    </.skeleton_group>

`skeleton_group` with `loop` and a `:loaded` slot plays the canvas loop: the placeholder, then the
content that arrives, in turn (CSS only).

## Table placeholder

`variant="table"` draws `rows` x `cols` blocks as a table-like grid (a `skeleton_group`, announced
to screen readers). Use it while a list has no first result, e.g. with `assign_async`:

    <.async_result :let={orders} assign={@orders}>
      <:loading><.skeleton variant="table" rows={5} cols={4} /></:loading>
      <:failed :let={_reason}>Could not load</:failed>
      <.table ...>...</.table>
    </.async_result>

`animation={nil}` (or `"none"`) draws a still block; `tag="span"` draws a span (inside a flex
column). `shape` is the corner: the base block has the small radius, so `"rounded"` (or `nil`)
keeps it.

## `<.skeleton>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `animation` | `:string` | `"wave"` | `nil`, `wave`, `pulse`, `none` |
| `variant` | `:string` | `"canvas"` | `canvas`, `lineone`, `table` - `table` draws a `rows` x `cols` grid of blocks (see the moduledoc). |
| `rows` | `:integer` | `5` | `variant="table"`: number of rows. |
| `cols` | `:integer` | `4` | `variant="table"`: number of columns. |
| `shape` | `:string` | `nil` | `nil`, `rounded`, `pill`, `circle`, `square`, `lg` |
| `tag` | `:string` | `"div"` | `div`, `span` - The element drawn. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.skeleton_group>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` | Read by screen readers; not drawn. |
| `loop` | `:boolean` | `false` | The canvas loop (`lu-sw-a`/`lu-sw-b`): the placeholder, then the `:loaded` content, forever (demos). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)
- `<:loaded>` - With `loop`: the content that replaces the placeholder.

## Implement / change

- Source: `lib/ledger_ui/components/skeleton.ex`
- Tests:
  - `test/ledger_ui/components/skeleton_test.exs`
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
