---
name: ledger-ui-command-palette
description: >-
  Working on the Ledger UI component command_palette (command_palette, command_palette_dialog, command_pill) in the ledger_ui repo: A dialog opened with Ctrl K (or `LedgerUI.open/1`) where the person types, narrows the results by scope and jumps to a page or runs an action from the keyboard (`<.command_palette>`).
disable-model-invocation: true
---

# LedgerUI.Components.CommandPalette

Components: `<.command_palette>`, `<.command_palette_dialog>`, `<.command_pill>`. Source: `lib/ledger_ui/components/command_palette.ex`.

## How it works

A dialog opened with Ctrl K (or `LedgerUI.open/1`) where the person types, narrows the results by scope and jumps to a page or runs an action from the keyboard (`<.command_palette>`).

- Source: `lib/ledger_ui/components/command_palette.ex`
- Hooks: `LedgerUI.Overlay`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.CommandPalette`).
- Hook `LedgerUI.Overlay` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A dialog opened with Ctrl K (or `LedgerUI.open/1`) where the person types, narrows the results
by scope and jumps to a page or runs an action from the keyboard (`<.command_palette>`).

    <.command_palette
      id="palette"
      scopes={[{"All", "all"}, {"Pages", "pages"}, {"Actions", "actions"}]}
      items={[
        %{group: "Go to", scope: "pages", label: "Orders", icon: "cart", navigate: "/orders", keys: ["G", "O"]},
        %{group: "Actions", scope: "actions", label: "New order", icon: "plus", value: "new-order"}
      ]}
      assistant={%{label: "Ask the assistant: “%{query}”", sub: "Answers with your data"}}
      on_select="palette-select"
    />

    <.button phx-click={LedgerUI.open("palette")}>Search</.button>

The palette is a modal: `LedgerUI.open/close/toggle`, `open`, `on_open` and `on_close` work as for
`LedgerUI.Components.Modal`, and `shortcut` toggles it from anywhere. The items are filtered in the
browser by label, `sub` and `keywords` (ignoring case and accents) and by scope; with `on_search`
the server filters instead. Arrows move the active row, Enter presses it, Ctrl Enter opens a link
in a new tab and Esc closes. The behaviour comes from the `LedgerUI.Overlay` hook
(`priv/static/ledger_ui/hooks/overlay.js`); the ARIA is rendered by the server: the card is a
`role="dialog"` (`aria-modal`, `aria-label`), the input a `role="combobox"` with
`aria-controls`/`aria-expanded`/`aria-autocomplete`, the list a `role="listbox"` and the rows
`role="option"` with stable ids (`"#{id}-opt-N"`); the hook only moves `aria-selected` and
`aria-activedescendant`. The static previews (`inline`/`bare`) keep the design's `menuitem` rows.

Each item is a map with `label` (required) and optionally `value` (what `on_select` receives),
`sub`, `icon`, `avatar` (`%{initials: "CD", tint: "#d97a1e"}`), `keys` (key names on the right),
`count` (a badge), `group`, `scope`, `keywords`, `style` and one of `navigate`, `patch` or `href`.

Events (`on_select`: `%{"id", "value", "new_tab"}`, `on_assistant`: `%{"id", "query"}`,
`on_search`: `%{"id", "query", "scope"}`, `on_open`/`on_close`: `%{"id"}`) take an event name or a
`%JS{}` and go to `target` when given.

## `defer_items`: a lighter page

The rows are the heaviest part of the palette (about 2.8 KB of HTML per item, sent in every mount
even when the palette is closed; 40 items are ~116 KB). With `defer_items` the server sends only
the shell, one compact JSON with the items (label, link, icon name, scope...) and one `<template>`
per distinct icon (not per item); the hook builds the rows in the browser when the palette opens,
so the filter, the keyboard and the highlight work as before. Use it when the palette sits in the
layout and holds many items (a navigation index); a palette with a few items gains nothing.
`item_icon` is not available in this mode (with the slot the rows are rendered by the server as
usual). The default is `false` and renders exactly the same HTML as before.

    <.command_palette id="palette" items={@pages} defer_items />

`inline` renders the dialog over its own in-page scrim (a static preview, always open, no hook);
`bare` renders only the `lu-cmd` card.

## `<.command_palette>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `placeholder` | `:string` | `nil` |  |
| `scopes` | `:list` | `[]` |  |
| `scopes_label` | `:string` | `nil` |  |
| `items` | `:list` | `[]` |  |
| `empty` | `:string` | `nil` |  |
| `assistant` | `:map` | `nil` |  |
| `assistant_mode` | `:string` | `"no_match"` | `no_match`, `always` |
| `on_select` | `:any` | `nil` |  |
| `on_assistant` | `:any` | `nil` |  |
| `on_search` | `:string` | `nil` |  |
| `debounce` | `:integer` | `200` |  |
| `query` | `:string` | `""` |  |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `shortcut` | `:any` | `"Mod+k"` |  |
| `variant` | `:string` | `"palette"` | `palette`, `filter`, `field`, `canvas`, `classic`, `spotlight`, `trigger` - `palette` (the default; `canvas` is its old name): the 560px card with 14px corners, a 48px search row with a divider, 11px uppercase group titles, 32px rows with the active one on `bg-hover` and the `↵`/`Esc` keys. `filter`: the 40px filter field with the AI icon (`sparkles`) that narrows a list ("Search or filter contacts…"), a 360px card with 12px corners. `field`: only the filter field, flat, 40px, 100% wide, 12px corners, `line-strong` border, `sparkles` icon and a real `<input name="query">` (no card, list or keys): the same field as `.inp.lg` of the Panelo screens; it filters your list on the server with `on_search` (a `phx-keyup` event whose `"value"` is the text, `debounce` ms, plus `target`) and shows `query`; other attributes (`phx-change` inside your own form, `name`, `autocomplete`) go to the input. `trigger`: only the command button of the sidebar (32px, 9px corners, `ink` 3% fill, `line-strong` 70% ring, 13.5px `muted` 80% label, 12px `subtle` shortcut): a `<button>` with the `search` icon, `label` and `kbd`; open the palette with `phx-click={LedgerUI.open("palette")}`. `spotlight`: the 640px card with 20px corners, the opening 110px from the top, a roomy search row (17px text, `esc` key), rows of 60px with the icon on a 30px tile and the `sub` under the label, mono group titles and no footer. |
| `hints` | `:boolean` | `true` |  |
| `highlight` | `:string` | `"always"` | `always`, `typed` |
| `hint_navigate` | `:string` | `nil` |  |
| `hint_open` | `:string` | `nil` |  |
| `hint_new_tab` | `:any` | `nil` |  |
| `hint_close` | `:string` | `nil` |  |
| `state` | `:string` | `nil` | `nil`, `no_match` - `"no_match"` draws only the empty-result card (the `empty` text and the assistant row, which the hook shows when nothing matches), a static preview. |
| `class` | `:any` | `nil` |  |
| `list_style` | `:string` | `nil` | Inline style of the list (replaces the variant padding). |
| `inline` | `:boolean` | `false` | Static preview over an in-page scrim: always open, no hook. |
| `bare` | `:boolean` | `false` | Only the `lu-cmd` card, always open, no hook. |
| `defer_items` | `:boolean` | `false` | Opt-in: do not render the rows on the server (each one weighs ~2.8 KB of HTML in every mount, open or not); the hook builds them in the browser, the first time the palette opens, from a compact JSON and one `<template>` per distinct icon. Opening stays instant, the local filter, the keyboard and the highlight work as before. The `item_icon` slot is not available then (with the slot the rows are rendered by the server as usual); `inline` and `bare` ignore it. Default `false`: the HTML is unchanged. |
| `portal` | `:any` | `false` | Opt-in: `true` teleports the palette to `body` (`<.portal>`), a string is the CSS selector of the target. Use it when the palette sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it). Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline` and `bare`. Default `false`: the HTML is unchanged. |
| `kbd` | `:any` | `"/"` | `variant="trigger"`: the shortcut drawn at the end of the button (12px, `subtle`); `false` hides it. |
| `icon` | `:string` | `"search"` | `variant="trigger"`: the icon at the start of the button (`search`; the `command` icon for a "⌘" shortcut, as in the Panelo sidebar). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>`
- `<:item_icon>`

## `<.command_palette_dialog>`

Same as `command_palette/1` (same attributes and slots), under the name the design vitrine uses.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `placeholder` | `:string` | `nil` |  |
| `scopes` | `:list` | `[]` |  |
| `scopes_label` | `:string` | `nil` |  |
| `items` | `:list` | `[]` |  |
| `empty` | `:string` | `nil` |  |
| `assistant` | `:map` | `nil` |  |
| `assistant_mode` | `:string` | `"no_match"` | `no_match`, `always` |
| `on_select` | `:any` | `nil` |  |
| `on_assistant` | `:any` | `nil` |  |
| `on_search` | `:string` | `nil` |  |
| `debounce` | `:integer` | `200` |  |
| `query` | `:string` | `""` |  |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `shortcut` | `:any` | `"Mod+k"` |  |
| `variant` | `:string` | `"palette"` | `palette`, `filter`, `field`, `canvas`, `classic`, `spotlight` |
| `hints` | `:boolean` | `true` |  |
| `highlight` | `:string` | `"always"` | `always`, `typed` |
| `hint_navigate` | `:string` | `nil` |  |
| `hint_open` | `:string` | `nil` |  |
| `hint_new_tab` | `:any` | `nil` |  |
| `hint_close` | `:string` | `nil` |  |
| `state` | `:string` | `nil` | `nil`, `no_match` - `"no_match"` draws only the empty-result card (the `empty` text and the assistant row, which the hook shows when nothing matches), a static preview. |
| `class` | `:any` | `nil` |  |
| `list_style` | `:string` | `nil` | Inline style of the list (replaces the variant padding). |
| `inline` | `:boolean` | `false` | Static preview over an in-page scrim: always open, no hook. |
| `bare` | `:boolean` | `false` | Only the `lu-cmd` card, always open, no hook. |
| `defer_items` | `:boolean` | `false` | See `command_palette/1`: the rows are built by the hook, not rendered by the server. |
| `portal` | `:any` | `false` | Opt-in: `true` teleports the palette to `body` (`<.portal>`), a string is the CSS selector of the target. Use it when the palette sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it). Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline` and `bare`. Default `false`: the HTML is unchanged. |
| `kbd` | `:any` | `"/"` | See `command_palette/1`: the shortcut of `variant="trigger"`. |
| `icon` | `:string` | `"search"` | See `command_palette/1`: the icon of `variant="trigger"`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>`
- `<:item_icon>`

## `<.command_pill>`

The search pill that opens a `command_palette/1` (the trigger of the Midone template): a round
button with the search icon and the shortcut. It works under any palette.

    <.command_pill for="palette" />
    <.command_palette id="palette" items={@pages} />

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `for` (required) | `:string` |  | The `id` of the `command_palette/1` it opens. |
| `hint` | `:string` | `"⌘K"` | The keys shown next to the icon; `nil` hides them. |
| `label` | `:string` | `nil` | The accessible name (default: "Search", from `LedgerUI.I18n`). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/command_palette.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/command_palette_test.exs`
  - `test/ledger_ui/perf/optin_test.exs`
  - `test/ledger_ui/vitrine_api_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/overlay.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
