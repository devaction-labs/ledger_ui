---
name: ledger-ui-scroll-area
description: >-
  Working on the Ledger UI component scroll_area (scroll_area) in the ledger_ui repo: A box that scrolls with a thin scrollbar (6px, transparent track).
disable-model-invocation: true
---

# LedgerUI.Components.ScrollArea

Components: `<.scroll_area>`. Source: `lib/ledger_ui/components/scroll_area.ex`.

## How it works

A box that scrolls with a thin scrollbar (6px, transparent track). For long menus, lists in a card, the body of a panel. The height comes from `class` or an inline `style`.

- Source: `lib/ledger_ui/components/scroll_area.ex`
- Hooks: `LedgerUI.ScrollBottom`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ScrollArea`).
- Hook `LedgerUI.ScrollBottom` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A box that scrolls with a thin scrollbar (6px, transparent track). For long menus, lists in a
card, the body of a panel. The height comes from `class` or an inline `style`.

    <.scroll_area style="max-height:16rem">...</.scroll_area>
    <.scroll_area focusable label="Release notes" style="max-height:16rem">...</.scroll_area>

`stick_bottom` keeps a list that grows at its end (a chat) scrolled to its last item, unless the
reader scrolled up: it mounts the `LedgerUI.ScrollBottom` hook (needs a stable `id`).

## `variant`

  * `"plain"` (default): the bare scrolling box.
  * `"panel"`: the canvas card that scrolls: border, background and radius of a panel.
  * `"preview"`: the canvas picture of a scroll area: a frame that clips the content and
    draws the scrollbar thumb (vertical or horizontal, animated) according to `orientation`;
    `scrollbar` `hover` fades the thumb out and `hidden` takes it away. The content is
    whatever the slot holds (the canvas wraps it in an animated `animate-[mo-scroll_…]` /
    `animate-[mo-scrollx_…]`). For the documentation and the showcase only.

## `<.scroll_area>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"plain"` | `plain`, `panel`, `preview` |
| `orientation` | `:string` | `"vertical"` | `both`, `horizontal`, `vertical` |
| `scrollbar` | `:string` | `"hover"` | `always`, `hidden`, `hover` |
| `focusable` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `stick_bottom` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/scroll_area.ex`
- Tests:
  - `test/ledger_ui/components/scroll_area_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/scroll_bottom.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
