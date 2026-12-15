---
name: ledger-ui-connection-banner
description: >-
  Working on the Ledger UI component connection_banner (connection_banner) in the ledger_ui repo: The notice of a lost connection.
disable-model-invocation: true
---

# LedgerUI.Components.ConnectionBanner

Components: `<.connection_banner>`. Source: `lib/ledger_ui/components/connection_banner.ex`.

## How it works

The notice of a lost connection. By default it is the silent reconnection of the Aurora shell: a small dark strip that only shows while `<html>` has `data-lu-offline`.

- Source: `lib/ledger_ui/components/connection_banner.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ConnectionBanner`).
- Hooks: none, nothing to import in JS.

## Use

The notice of a lost connection. By default it is the silent reconnection of the Aurora shell: a
small dark strip that only shows while `<html>` has `data-lu-offline`.

    <.connection_banner />
    <.connection_banner position="top" reconnecting_label="Sem conexão…" />

The client (`ledger_ui/base.js`, part of `import {Hooks, DOM} from "ledger_ui"`) waits 3s after the
connection drops before it writes `data-lu-offline="re"` ("Reconnecting…"), so a short drop shows
nothing; when the server is back the attribute turns to `"on"` ("Connected") for 1.5s and goes
away. No toaster needed.

It is fixed at the bottom centre of the window (`position="top"`: the top); `position="inline"` leaves
it where it is written, for a wrapper that places it (the foot of the main panel, for example). Put it
inside the LiveView: its `phx-disconnected` / `phx-connected` bindings dispatch the `phx:disconnected`
and `phx:connected` events the client also listens to. LiveView's own `.phx-error` /
`.phx-client-error` classes are yours to leave unstyled.

## The immediate toast (`variant="toast"`)

`variant="toast"` is the notice this component drew by default before the silent reconnection: as
soon as the LiveView socket drops the toaster shows a `loading` toast with the ring of light
(`aura`), and removes it when the socket is back. No grace period and no "connected" state.

    <.connection_banner variant="toast" />
    <.connection_banner variant="toast" title="Sem conexão" description="Tentando reconectar..." />

`position="top"` or `"bottom"` puts that toast at the top or the bottom centre (the toaster's own place
when omitted). Put it once in the root layout, next to the `<.toaster>` (it needs one on the page).
It draws nothing by itself and has no JavaScript of its own: `phx-disconnected` runs `show_toast/2`
and `phx-connected` runs `dismiss_toast/1` (see `LedgerUI.Components.Toast`). `title`, `description`
and `color` are read only by this variant.

## Preview

With `preview` it draws the strip of each state instead (for docs and design reviews; it has no
behaviour): `state` is `off` (no connection), `re` (reconnecting, with a turning ring), `on`
(connected) or `cycle` (the three in turn, in a 9s loop).

    <.connection_banner preview state="off" label="Sem conexão" />
    <.connection_banner preview state="cycle" />

## `<.connection_banner>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"ledger-connection-banner"` |  |
| `title` | `:string` | `nil` | Only with `variant="toast"` (and `preview`). |
| `description` | `:string` | `nil` | Only with `variant="toast"`. |
| `color` | `:string` | `"warning"` | `assistant`, `primary`, `secondary`, `info`, `success`, `warning`, `error` - Only with `variant="toast"`: the light of the ring. |
| `variant` | `:string` | `"banner"` | `banner`, `toast` - `banner` (default): the quiet strip, shown only under `[data-lu-offline]` (3s of grace, then "reconnecting" and "connected"). `toast`: a toast of the toaster, as soon as the socket drops. |
| `position` | `:string` | `nil` | `nil`, `top`, `bottom`, `inline` - The strip is fixed at the `bottom` (default) or `top` centre, or `inline` (where it is written). With `variant="toast"`: `top` (`center-top`) or `bottom` (`center-bottom`); the toaster's own when `nil`. |
| `reconnecting_label` | `:string` | `nil` | The text while reconnecting (not with `variant="toast"`). |
| `connected_label` | `:string` | `nil` | The text shown for 1.5s when the connection is back (not with `variant="toast"`). |
| `preview` | `:boolean` | `false` | Draw the strip of `state` where it is written (no hooks, no toast). |
| `state` | `:string` | `"off"` | `off`, `re`, `on`, `cycle` - Only with `preview`: lost, reconnecting, connected, or all three in a loop. |
| `label` | `:string` | `nil` | Only with `preview`: the text of the strip (default by state; not for `cycle`). |
| `cycle_labels` | `:list` | `nil` | Only with `preview` and `state="cycle"`: the three texts, in order. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/connection_banner.ex`
- Tests:
  - `test/ledger_ui/components/connection_banner_test.exs`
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
