---
name: ledger-ui-textarea
description: >-
  Working on the Ledger UI component textarea (textarea) in the ledger_ui repo: Multi-line text field: `outlined`, `filled` or `plain`, fixed or resizable, with a live character counter, autogrow, `{{token}}` highlighting and optional header/footer bars.
disable-model-invocation: true
---

# LedgerUI.Components.Textarea

Components: `<.textarea>`. Source: `lib/ledger_ui/components/textarea.ex`.

## How it works

Multi-line text field: `outlined`, `filled` or `plain`, fixed or resizable, with a live character counter, autogrow, `{{token}}` highlighting and optional header/footer bars.

- Source: `lib/ledger_ui/components/textarea.ex`
- Hooks: `LedgerUI.Textarea`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Textarea`).
- Hook `LedgerUI.Textarea` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Multi-line text field: `outlined`, `filled` or `plain`, fixed or resizable, with a live
character counter, autogrow, `{{token}}` highlighting and optional header/footer bars.

    <.textarea field={@form[:bio]} label="Bio" variant="filled" resizable />
    <.textarea name="note" maxlength={200} counter autogrow max_rows={8} />
    <.textarea name="why" counter min_length={20} counter_format="%{count} de %{max}" />
    <.textarea name="msg" tokens value="A fatura {{fatura.numero}} esta atrasada." />

    <.textarea name="post" rows={5}>
      <:header><span class="text-xs text-muted">Variaveis</span></:header>
      <:footer><span>toolbar</span></:footer>
    </.textarea>

With `counter`, `maxlength` is a soft limit: the counter warns from 90% and turns red past it,
and the browser does not refuse the characters (validate on the server).

To insert a text at the cursor from a button (a variable list), with no server round trip,
use `LedgerUI.JS.insert_at_cursor/1` (the field needs an `id`):

    <button type="button" phx-click={LedgerUI.JS.insert_at_cursor(to: "#msg", text: "{{cliente.nome}}")}>
      Nome
    </button>

The text replaces the selection, the field gets the focus and an `input` event (for `phx-change`).

The counter (`counter`), `autogrow` and `tokens` run in the `LedgerUI.Textarea` hook, which
needs a stable `id` (it comes from `field`, or `name`). The counter updates while typing, without
the server. A plain textarea needs no hook.

## `<.textarea>`

Renders a `<textarea>` inside its frame, with its caption, help and errors.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `rows` | `:integer` | `nil` | Lines shown. Without it the field is the design's 84px (`min-height`); more lines make it taller. |
| `variant` | `:string` | `"outlined"` | `outlined`, `filled`, `plain` |
| `size` | `:string` | `nil` | `nil`, `sm`, `compact`, `md`, `lg` - Text size and minimum height: `sm` 64px, `compact` 60px (the same text as `sm`), `md` 84px (default), `lg` 84px. |
| `resizable` | `:boolean` | `false` |  |
| `counter` | `:boolean` | `false` |  |
| `counter_format` | `:string` | `"%{count} / %{max}"` |  |
| `counter_align` | `:string` | `"end"` | `end`, `start` |
| `min_length` | `:integer` | `nil` |  |
| `autogrow` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | Demo animation (CSS only, needs `counter`): the counter counts up (12, 168, 196, warning colours). `value` is not counted. |
| `max_rows` | `:integer` | `nil` |  |
| `tokens` | `:boolean` | `false` |  |
| `state` | `:string` | `nil` | `nil`, ``, `success`, `error` |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `label_hint` | `:string` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `disabled` | `:boolean` | `false` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `frame_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config; the minimum-length counter is Portuguese when none is set. |

Any other HTML/phx attribute goes to the root element, including `autocomplete`, `autofocus`, `cols`, `form`, `maxlength`, `minlength`, `placeholder`, `readonly`, `required`, `wrap`.

Slots:

- `<:footer>` - Content below the text, laid out as a row (`ml-auto` sends an item to the end).
- `<:header>` - Content above the text, laid out as a row.

## Implement / change

- Source: `lib/ledger_ui/components/textarea.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/panelo_controls_test.exs`
  - `test/ledger_ui/components/textarea_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/textarea.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
