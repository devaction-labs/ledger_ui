---
name: ledger-ui-image-input
description: >-
  Working on the Ledger UI component image_input (image_input) in the ledger_ui repo: An image field: the picture (an avatar, a logo) in a round or rounded frame, with an edit overlay and a small button to remove or revert it.
disable-model-invocation: true
---

# LedgerUI.Components.ImageInput

Components: `<.image_input>`. Source: `lib/ledger_ui/components/image_input.ex`.

## How it works

An image field: the picture (an avatar, a logo) in a round or rounded frame, with an edit overlay and a small button to remove or revert it.

- Source: `lib/ledger_ui/components/image_input.ex`
- Hooks: `LedgerUI.ImageInput`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ImageInput`).
- Hook `LedgerUI.ImageInput` is heavy, not in `"ledger_ui/core"`: `import ImageInput from "ledger_ui/hooks/image_input"` and register `"LedgerUI.ImageInput": ImageInput` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

An image field: the picture (an avatar, a logo) in a round or rounded frame, with an edit
overlay and a small button to remove or revert it.

    <.image_input name="avatar" value={@user.avatar_url} size="lg" />
    <.image_input name="logo" value="/images/logo.png" shape="rounded" />

With a `name` the frame is a file picker: clicking the picture opens the chooser, the chosen
file shows at once and the button puts the first picture back or, with nothing chosen, empties
the field and sets the hidden `<name>_remove` input to `1`. The behaviour lives in the
`LedgerUI.ImageInput` hook (`priv/static/ledger_ui/hooks/image_input.js`).

Without a `name` it is only the frame: `initials` draws a filled
frame with letters, `hover` forces the edit overlay and `progress` draws the upload ring.

Deviations from the README: `size` has no default (`nil` is the design's 88px frame with a
large icon, same as `md`) and `shape` accepts `square` (the design's default radius) and
`wide` too.

## `<.image_input>`

Renders the image field.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` | The name of the file input; `<name>_remove` is the hidden one. |
| `value` | `:string` | `nil` | The address of the picture it holds now. |
| `accept` | `:string` | `".png,.jpg,.jpeg,.webp"` |  |
| `size` | `:string` | `nil` | `nil`, `lg`, `md`, `sm`, `xl` |
| `shape` | `:string` | `"circle"` | `circle`, `rounded`, `square`, `wide` |
| `label` | `:string` | `nil` |  |
| `remove_label` | `:string` | `nil` |  |
| `initials` | `:string` | `nil` | Letters on a filled frame when there is no picture. |
| `hover` | `:boolean` | `false` | Draws the edit overlay (the hover state). |
| `loop` | `:string` | `nil` | `nil`, `hover`, `ring` - Animated demo of a state: `hover` loops the edit overlay, `ring` loops the upload ring. |
| `progress` | `:integer` | `nil` | An upload ring, 0 to 100. |
| `disabled` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/image_input.ex`
- Tests:
  - `test/ledger_ui/components/loop_demo_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/image_input.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
