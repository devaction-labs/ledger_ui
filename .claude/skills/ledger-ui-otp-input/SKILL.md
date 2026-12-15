---
name: ledger-ui-otp-input
description: >-
  Working on the Ledger UI component otp_input (otp_input) in the ledger_ui repo: A one-time code made of single-character boxes.
disable-model-invocation: true
---

# LedgerUI.Components.OtpInput

Components: `<.otp_input>`. Source: `lib/ledger_ui/components/otp_input.ex`.

## How it works

A one-time code made of single-character boxes.

- Source: `lib/ledger_ui/components/otp_input.ex`
- Hooks: `LedgerUI.Otp`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.OtpInput`).
- Hook `LedgerUI.Otp` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A one-time code made of single-character boxes.

    <.otp_input field={@form[:code]} label="Codigo de 6 digitos" />
    <.otp_input name="pin" length={4} mask autofocus />
    <.otp_input field={@form[:code]} separator={3} on_complete="verify" />
    <.otp_input name="invite" mode="alphanumeric" length={8} size="lg" />

Typing fills a box and moves to the next, Backspace on an empty box goes back and empties the
previous one, the arrows, Home and End move between boxes, and a paste or an autofill spreads
its characters over the boxes. Characters the `mode` does not allow are dropped.

The boxes have no `name`: a hidden input named like the field carries the joined code and fires
a bubbling `input` event whenever it changes, so a surrounding `phx-change` receives
`%{"name" => "482913"}` (a partial code while it is typed). A `value` the server sends later
wins over the one in the browser (render `value=""` to clear a rejected code).

`on_complete` is an event name or a `%JS{}`; it is sent to `target` (or the LiveView) each time
the code changes while every box is filled, with `%{"id" => id, "name" => name, "value" => code}`.

The behaviour lives in the `LedgerUI.Otp` hook (file `otp.js`), so the component needs a stable
`id` (from `field` or `name`).

With `autofocus` the box that takes the focus first (the first empty one) is rendered with
`data-on`, so the ring and the caret show before the hook runs (the hook moves that attribute).

## `<.otp_input>`

Renders the boxes, with their caption, help and errors when given.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `state` | `:string` | `nil` | `nil`, ``, `success`, `error` |
| `length` | `:integer` | `6` |  |
| `mode` | `:string` | `"numeric"` | `numeric`, `alphanumeric` |
| `size` | `:string` | `nil` | `nil`, `sm`, `md`, `lg`, `fill` - A box is 38x44 (`sm`), 46x54 (`md`, default) or 54x62 (`lg`). `fill`: the boxes share the width of the row (56px tall, 12px corners, 24px display font). |
| `mask` | `:boolean` | `false` |  |
| `disabled` | `:boolean` | `false` |  |
| `autofocus` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | Demo animation (CSS only): the digits of `value` appear in sequence, each box taking the ring in turn. The boxes stay empty. |
| `separator` | `:any` | `nil` |  |
| `on_complete` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `aria_label` | `:string` | `nil` |  |
| `digit_label` | `:string` | `nil` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/otp_input.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/otp_input_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/otp.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
