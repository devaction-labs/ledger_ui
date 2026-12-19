---
name: ledger-ui-password-input
description: >-
  Working on the Ledger UI component password_input (password_input) in the ledger_ui repo: A password field with the eye button that shows what was typed.
disable-model-invocation: true
---

# LedgerUI.Components.PasswordInput

Components: `<.password_input>`. Source: `lib/ledger_ui/components/password_input.ex`.

## How it works

A password field with the eye button that shows what was typed.

- Source: `lib/ledger_ui/components/password_input.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.PasswordInput`).
- Hooks: none, nothing to import in JS.

## Use

A password field with the eye button that shows what was typed.

    <.password_input name="password" placeholder="Enter password" />
    <.password_input field={@form[:password]} label="Senha" autocomplete="new-password" />

It is an `input/1` of `type="password"` (it takes every attr of `input/1`) with a lock at the
start and an eye at the end. The button flips the `type` between `password` and `text`, swaps
the icon and the accessible name with `Phoenix.LiveView.JS`, so it needs no hook.

## `<.password_input>`

Renders the field and the eye.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` | Defaults to the field id, then `name`; characters that break a CSS selector are replaced. |
| `icon` | `:any` | `"lock"` | A Hugeicons name for the icon at the start of the field; `nil` draws none. |
| `icon_tone` | `:string` | `"ink"` | `ink`, `muted` - See `input/1`. |
| `focus_ring` | `:string` | `"default"` | `default`, `accent` - See `input/1`. |
| `show_label` | `:string` | `nil` |  |
| `hide_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `placeholder` | `:string` | `nil` |  |
| `disabled` | `:boolean` | `false` |  |
| `size` | `:string` | `"md"` | `sm`, `md`, `compact`, `lg` |
| `variant` | `:string` | `"outlined"` | `outlined`, `filled`, `plain` |
| `state` | `:string` | `nil` | `nil`, ``, `success`, `error` |
| `visible` | `:boolean` | `false` | Starts with the text shown (the eye crossed out); the button hides it. |
| `loop` | `:boolean` | `false` | Demo animation (CSS only): the dots and the text of `value` swap by themselves. The field is `type="text"` and the dots are drawn over it. |
| `strength` | `:string` | `nil` | `nil`, `weak`, `fair`, `good`, `strong` - Draws the strength meter (1 to 4 bars) under the field; scoring the password is yours. |
| `autocomplete` | `:string` | `nil` |  |
| `required` | `:boolean` | `nil` |  |
| `minlength` | `:integer` | `nil` |  |
| `maxlength` | `:integer` | `nil` |  |
| `form` | `:string` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `label_hint`, `layout`, `wrapper_class`, `shape`, `align`, `readonly`.

Slots:

- `<:below>`
- `<:label_aside>`

## Implement / change

- Source: `lib/ledger_ui/components/password_input.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/password_input_test.exs`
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
