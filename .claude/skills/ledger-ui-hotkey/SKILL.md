---
name: ledger-ui-hotkey
description: >-
  Working on the Ledger UI component hotkey (hotkey) in the ledger_ui repo: `hotkey/1`: a global keyboard shortcut that pushes an event to the LiveView or runs a `%JS{}`.
disable-model-invocation: true
---

# LedgerUI.Components.Hotkey

Components: `<.hotkey>`. Source: `lib/ledger_ui/components/hotkey.ex`.

## How it works

`hotkey/1`: a global keyboard shortcut that pushes an event to the LiveView or runs a `%JS{}`.

- Source: `lib/ledger_ui/components/hotkey.ex`
- Hooks: `LedgerUI.Hotkey`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Hotkey`).
- Hook `LedgerUI.Hotkey` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

`hotkey/1`: a global keyboard shortcut that pushes an event to the LiveView or runs a `%JS{}`.

    <.hotkey id="aw-hotkey" keys="Mod+j" on_press={JS.push("aw_toggle")} />
    <.hotkey id="new-chat" keys="Mod+Shift+k, Alt+n" on_press="new_conversation" target={@myself} />
    <.hotkey id="save" keys="Mod+s" on_press="save" in_inputs />

Renders a hidden element; the hook `LedgerUI.Hotkey` (`priv/static/ledger_ui/hooks/hotkey.js`)
listens to `keydown` on the document and removes the listener when the element leaves the DOM.

`keys` is one or more combinations separated by commas. A combination is modifiers and a key
joined by `+`: `Mod`, `Ctrl`, `Cmd` (or `Meta`), `Alt`, `Shift`, then the key (`j`, `Enter`,
`Escape`, `ArrowUp`, `/`, `Space`...). `Mod` is Cmd on macOS and Ctrl elsewhere. The modifiers
must match exactly (`Mod+j` does not fire on `Mod+Shift+j`).

A combination with spaces is a sequence, pressed one key after the other (each within a second of
the one before): `keys="g c"` fires on `c` right after `g`, and `on_press` gets `"g c"`. The
items of `sidebar/1` take the same syntax in their `hotkey` and need no `hotkey/1`.

A press while the focus is in an `input`, `select`, `textarea` or `contenteditable` element is
ignored, unless `in_inputs` is set. A matching press calls `preventDefault`, so the browser's own
shortcut (Ctrl+J opens the downloads in Chrome) does not run.

`on_press` is an event name, pushed with `%{"key" => combination}` (to `target` when given: a
selector or a component id, as for `phx-target`), or a `%JS{}` run on the element
(`JS.push("evt", target: @myself)` carries its own target).

## `<.hotkey>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Needed by the hook. |
| `keys` (required) | `:string` |  | Combinations separated by commas, e.g. `"Mod+j, Mod+Shift+k"`; a space makes a sequence: `"g c"`. |
| `on_press` (required) | `:any` |  | An event name or a `%JS{}`. |
| `target` | `:any` | `nil` | `phx-target` of the event name (a selector or `@myself`). |
| `in_inputs` | `:boolean` | `false` | Also fires while typing in a field. |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/hotkey.ex`
- Tests:
  - `test/ledger_ui/components/hotkey_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/hotkey.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
