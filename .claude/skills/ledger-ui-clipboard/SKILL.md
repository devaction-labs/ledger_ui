---
name: ledger-ui-clipboard
description: >-
  Working on the Ledger UI component clipboard (clipboard, clipboard_input) in the ledger_ui repo: Copy to clipboard: `clipboard/1`, a button that copies a text, and `clipboard_input/1`, a field with a copy button joined to it.
disable-model-invocation: true
---

# LedgerUI.Components.Clipboard

Components: `<.clipboard>`, `<.clipboard_input>`. Source: `lib/ledger_ui/components/clipboard.ex`.

## How it works

Copy to clipboard: `clipboard/1`, a button that copies a text, and `clipboard_input/1`, a field with a copy button joined to it.

- Source: `lib/ledger_ui/components/clipboard.ex`
- Hooks: `LedgerUI.Clipboard`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Clipboard`).
- Hook `LedgerUI.Clipboard` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Copy to clipboard: `clipboard/1`, a button that copies a text, and `clipboard_input/1`, a
field with a copy button joined to it.

    <.clipboard id="copy-ref" value="LDG-2026-1043" icon>Copiar</.clipboard>
    <.clipboard id="copy-cmd" from="#cmd" icon_only variant="ghost" aria-label="Copiar comando" />
    <.clipboard_input id="api-key" value={@api_key} field_label="Chave de API" readonly />

The buttons are the `button/1` of `color`, `variant` and `size`, styled only with Tailwind
utilities. The hook `LedgerUI.Clipboard` (`priv/static/ledger_ui/hooks/clipboard.js`) does the
copy (`navigator.clipboard`, with a `execCommand` fallback), then for two seconds:

  * turns the button into the copied state (`success` colour, `soft` variant, `data-copied`;
    the class list comes from `data-lu-copied-class`) and shows `copied_label` in place of the
    label (`[data-part=clipboard-label]`) when given;
  * dispatches `ledger:toast` on the page's toaster (`window` if there is none) with `%{message, kind}` (`kind` is `"success"` or
    `"error"`) when a `toast` is set. Pass `toast={nil}` for none;
  * runs `on_copy`: an event name (pushed with `%{"id" => id}`, to `target` if given) or a
    `%JS{}`.

`value` is the text to copy; `from` is a selector whose field value (or text) is copied instead.
`copied` renders the button already in the copied state.

## `<.clipboard>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Needed by the hook. |
| `value` | `:string` | `nil` | The text to copy. |
| `from` | `:string` | `nil` | Selector of the field or element whose text is copied. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `toast` | `:any` | `:default` | Shown after a copy; `nil` or `""` for none. By default the locale's text. |
| `error_toast` | `:string` | `nil` |  |
| `copied` | `:boolean` | `false` | Renders the copied state. |
| `on_copy` | `:any` | `nil` | An event name or a `%JS{}`. |
| `target` | `:any` | `nil` |  |
| `copied_label` | `:string` | `nil` |  |
| `icon` | `:boolean` | `false` | A copy icon before the text (a check while copied). |
| `icon_only` | `:boolean` | `false` | Just the icon; give it an `aria-label`. |
| `color` | `:string` | `"primary"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `variant` | `:string` | `"solid"` | `solid`, `glow`, `outline`, `soft`, `bordered`, `flat`, `ghost` |
| `size` | `:string` | `"md"` | `xs`, `sm`, `md`, `lg`, `xl` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## `<.clipboard_input>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | The id of the input; the button is `<id>-copy`. |
| `name` | `:string` | `nil` |  |
| `value` | `:string` | `nil` |  |
| `placeholder` | `:string` | `nil` |  |
| `label` | `:string` | `nil` | The button's text; by default the locale's. |
| `field_label` | `:string` | `nil` | The label above the field. |
| `leading_icon` | `:string` | `nil` | An icon at the start of the field. |
| `copied_label` | `:string` | `nil` |  |
| `icon` | `:boolean` | `true` | A copy icon before the label. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `toast` | `:any` | `:default` |  |
| `error_toast` | `:string` | `nil` |  |
| `on_copy` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `class` | `:any` | `nil` | Merged into the wrapper. |

Any other HTML/phx attribute goes to the root element, including `readonly`, `disabled`, `autocomplete`, `form`, `phx-debounce`.

## Implement / change

- Source: `lib/ledger_ui/components/clipboard.ex`
- Tests:
  - `test/ledger_ui/components/clipboard_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/clipboard.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
