---
name: ledger-ui-scroll-target
description: >-
  Working on the Ledger UI component scroll_target (scroll_target) in the ledger_ui repo: `scroll_target/1`: scrolls smoothly to a block when the server changes `target`.
disable-model-invocation: true
---

# LedgerUI.Components.ScrollTarget

Components: `<.scroll_target>`. Source: `lib/ledger_ui/components/scroll_target.ex`.

## How it works

`scroll_target/1`: scrolls smoothly to a block when the server changes `target`.

- Source: `lib/ledger_ui/components/scroll_target.ex`
- Hooks: `LedgerUI.ScrollTarget`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ScrollTarget`).
- Hook `LedgerUI.ScrollTarget` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

`scroll_target/1`: scrolls smoothly to a block when the server changes `target`.

    <.scroll_target id="purchase-detail-1" target={@focus} block="nearest" />

    <section data-block="contracts">...</section>
    <section data-block="alternatives">...</section>

Renders a hidden element; the hook `LedgerUI.ScrollTarget`
(`priv/static/ledger_ui/hooks/scroll_target.js`) scrolls to `[data-block="<target>"]` once each
time `target` changes (also when it mounts with one). A re-render with the same `target` does
not scroll; `nil` or `""` does nothing. With `prefers-reduced-motion: reduce` the scroll is
instant. A `target` with no matching element does nothing.

`block` is where the element lands (`start`, `center`, `end`, `nearest`).

## Scope

By default the block is searched in the whole document (the first `[data-block=...]`). Set
`scope` to a CSS selector to search only inside that container, so two panels that use the
same block names do not clash:

    <.scroll_target id="st-1" target={@focus} scope="#purchase-detail-1" />

## From the server

`LedgerUI.scroll_to(socket, selector, opts)` scrolls to any selector, once, with no component
(`block:` and `scope:` as above):

    {:noreply, LedgerUI.scroll_to(socket, ~s([data-block="contracts"]), block: "start")}

## `<.scroll_target>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Needed by the hook. |
| `target` | `:string` | `nil` | Value of `data-block` to scroll to; scrolls on change. |
| `block` | `:string` | `"nearest"` | `start`, `center`, `end`, `nearest` |
| `scope` | `:string` | `nil` | Selector of the container searched; the whole document when `nil`. |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/scroll_target.ex`
- Tests:
  - `test/ledger_ui/components/scroll_target_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/scroll_target.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
