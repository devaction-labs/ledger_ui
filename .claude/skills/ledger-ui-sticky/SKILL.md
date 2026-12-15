---
name: ledger-ui-sticky
description: >-
  Working on the Ledger UI component sticky (sticky) in the ledger_ui repo: A block that sticks to the top of the page and takes classes while the page is scrolled: a header that gets an edge, a bar that gets a shadow.
disable-model-invocation: true
---

# LedgerUI.Components.Sticky

Components: `<.sticky>`. Source: `lib/ledger_ui/components/sticky.ex`.

## How it works

A block that sticks to the top of the page and takes classes while the page is scrolled: a header that gets an edge, a bar that gets a shadow.

- Source: `lib/ledger_ui/components/sticky.ex`
- Hooks: `LedgerUI.Sticky`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Sticky`).
- Hook `LedgerUI.Sticky` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A block that sticks to the top of the page and takes classes while the page is scrolled: a header
that gets an edge, a bar that gets a shadow.

    <.sticky id="page-bar" stuck_class="shadow-md">...</.sticky>

The hook `LedgerUI.Sticky` (`priv/static/ledger_ui/hooks/sticky.js`) adds `stuck_class` and sets
`data-stuck` once the page is scrolled past `offset` pixels, and takes them off when it is back.
The block is `sticky top-0`; without a `stuck_class` it draws a 1px bottom line while stuck.

## Preview

`preview` draws the canvas picture of the behavior: a frame with the `:header` slot on a
translucent bar and the content scrolling under it (`body_class` / `body_style` go to the content, for
the scrolling animation). No hook. For the documentation and the showcase only.

    <.sticky id="demo" preview body_class="animate-[mo-scroll_8s_ease-in-out_infinite]" body_style="--sy:-160px">
      <:header>Orders today</:header>
      <i style="width:90%"></i>
    </.sticky>

## `<.sticky>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `offset` | `:integer` | `0` | Pixels the page scrolls before the block counts as stuck. |
| `stuck_class` | `:string` | `nil` | Classes added while stuck. Without it the hook draws a 1px bottom line. |
| `preview` | `:boolean` | `false` | The canvas picture of a sticky header. |
| `body_class` | `:string` | `nil` | With `preview`: extra classes of the content. |
| `body_style` | `:string` | `nil` | With `preview`: the style of the content. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:header>` - With `preview`: the content of the bar.
- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/sticky.ex`
- Tests:
  - `test/ledger_ui/components/sticky_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/sticky.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
