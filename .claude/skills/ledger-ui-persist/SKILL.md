---
name: ledger-ui-persist
description: >-
  Working on the Ledger UI component persist (persist) in the ledger_ui repo: `persist/1`: keeps a piece of LiveView state in the browser and gives it back when it mounts.
disable-model-invocation: true
---

# LedgerUI.Components.Persist

Components: `<.persist>`. Source: `lib/ledger_ui/components/persist.ex`.

## How it works

`persist/1`: keeps a piece of LiveView state in the browser and gives it back when it mounts.

- Source: `lib/ledger_ui/components/persist.ex`
- Hooks: `LedgerUI.Persist`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Persist`).
- Hook `LedgerUI.Persist` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

`persist/1`: keeps a piece of LiveView state in the browser and gives it back when it mounts.

    <.persist
      id="agent-widget"
      key="agent_widget"
      storage="session"
      value={%{open: @open?, conversation_id: @cid}}
      on_restore="aw_restore"
    />

    def handle_event("aw_restore", %{"value" => %{"open" => open?, "conversation_id" => cid}}, socket),
      do: {:noreply, assign(socket, open?: open?, cid: cid)}

Renders a hidden element; the hook `LedgerUI.Persist` (`priv/static/ledger_ui/hooks/persist.js`)
writes `value` (as JSON) under `key` in `sessionStorage` or `localStorage` (`storage`) on every
`mounted` and `updated`, unless it did not change.

On mount, when something is saved under `key` and it differs from the current `value`, the hook
pushes `on_restore` with `%{"value" => saved}` **before** writing, and does not write the current
value over it (the server's reply, `updated`, writes the restored one). So the saved value
survives a `push_navigate`: the next mount restores it. A value that is not valid JSON is
ignored (and overwritten by the next write). Storage that is blocked or full is ignored too.

> #### Not a place for secrets {: .warning}
> The value stays in the browser (readable by any script of the page and by the user, and in
> `localStorage` it outlives the tab). Do not put tokens, passwords or personal data in it, and
> do not trust it: it is user input when it comes back through `on_restore`, so validate it in
> the `handle_event`.

`target` is the `phx-target` of `on_restore` (a selector or `@myself`). Give each persisted state
its own `id` and `key`.

## `<.persist>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Needed by the hook. |
| `key` (required) | `:string` |  | The storage key. |
| `value` (required) | `:any` |  | Anything that encodes to JSON. |
| `storage` | `:string` | `"session"` | `session`, `local` |
| `on_restore` | `:string` | `nil` | Event pushed with `%{"value" => saved}`. |
| `target` | `:any` | `nil` | `phx-target` of `on_restore`. |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/persist.ex`
- Tests:
  - `test/ledger_ui/components/persist_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/persist.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
