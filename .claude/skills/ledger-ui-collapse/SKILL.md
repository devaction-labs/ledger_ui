---
name: ledger-ui-collapse
description: >-
  Working on the Ledger UI component collapse (collapse, collapse_text) in the ledger_ui repo: A section that opens and closes under its trigger (`<.collapse>`) and a text clamped to a few lines with a "show more" link (`<.collapse_text>`).
disable-model-invocation: true
---

# LedgerUI.Components.Collapse

Components: `<.collapse>`, `<.collapse_text>`. Source: `lib/ledger_ui/components/collapse.ex`.

## How it works

A section that opens and closes under its trigger (`<.collapse>`) and a text clamped to a few lines with a "show more" link (`<.collapse_text>`).

- Source: `lib/ledger_ui/components/collapse.ex`
- Hooks: `LedgerUI.Collapse`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Collapse`).
- Hook `LedgerUI.Collapse` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A section that opens and closes under its trigger (`<.collapse>`) and a text clamped to a few
lines with a "show more" link (`<.collapse_text>`).

    <.collapse id="details">
      <:trigger>Shipping details</:trigger>
      <p>Ships in two days.</p>
    </.collapse>

    <.collapse id="files" open chevron="down" variant="section">
      <:trigger>My files</:trigger>
      ...
    </.collapse>

    <.collapse_text id="desc" lines={2} more="Show more" less="Show less">
      Long text...
    </.collapse_text>

`collapse` is a native `<details>`: the trigger works with the mouse and the keyboard and the
browser owns `open`; when the server changes `open`, the server wins. `LedgerUI.open/close/toggle("id")`
open and close it too. `on_open` / `on_close` run on every toggle (an event name pushes
`%{"id" => id}` to the LiveView or `target`; a `%JS{}` is run as is). The `LedgerUI.Collapse` hook
(`priv/static/ledger_ui/hooks/collapse.js`) provides the events and the chevron's turn.

`variant` is the design canvas section by default; `classic` (or `nil`) leaves the trigger to its
`class`; `framed`, `flat` and `section` are the other ready-made looks.

## `<.collapse>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `chevron` | `:string` | `nil` | `nil`, ``, `down`, `right` |
| `variant` | `:string` | `"canvas"` | `nil`, ``, `classic`, `framed`, `flat`, `section`, `canvas` |
| `panel_class` | `:any` | `nil` |  |
| `chevron_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)
- `<:trigger>` (required) - attrs: `class`, `style`

## `<.collapse_text>`

A text clamped to `lines` lines, with a link under it that shows the rest and hides it again.
Works in the browser (no event to the server); the link has `aria-expanded` and `aria-controls`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `lines` | `:integer` | `2` |  |
| `open` | `:boolean` | `false` |  |
| `more` | `:string` | `nil` |  |
| `less` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `text_class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/collapse.ex`
- Tests:
  - `test/ledger_ui/components/collapse_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/collapse.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
