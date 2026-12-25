---
name: ledger-ui-input
description: >-
  Working on the Ledger UI component input (input) in the ledger_ui repo: Single-line text field styled only with Tailwind utilities: `outlined`, `filled` or `plain`, `rounded` or `pill`, three sizes, icon, prefix and suffix, states, masks.
disable-model-invocation: true
---

# LedgerUI.Components.Input

Components: `<.input>`. Source: `lib/ledger_ui/components/input.ex`.

## How it works

Single-line text field styled only with Tailwind utilities: `outlined`, `filled` or `plain`, `rounded` or `pill`, three sizes, icon, prefix and suffix, states, masks.

- Source: `lib/ledger_ui/components/input.ex`
- Hooks: `LedgerUI.InputMask`, `LedgerUI.SearchShortcut`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Input`).
- Hook `LedgerUI.InputMask` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.SearchShortcut` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Single-line text field styled only with Tailwind utilities: `outlined`, `filled` or `plain`,
`rounded` or `pill`, three sizes, icon, prefix and suffix, states, masks.

    <.input field={@form[:name]} label="Nome" />
    <.input field={@form[:total]} align="right" label="Total" prefix="R$" suffix="BRL" />
    <.input field={@form[:email]} type="email" variant="filled" size="lg" state="success" help="E-mail verificado" />
    <.input field={@form[:q]} shape="pill" layout="inline" label="Buscar" label_hint="opcional" />

`field={@form[:name]}` fills `id`, `name`, `value` and `errors`. With errors the help line shows
the messages and the box turns red.

To insert a text at the cursor from a button, see `LedgerUI.JS.insert_at_cursor/1`.

## Masks

`mask` formats what is typed (hook `LedgerUI.InputMask`, which needs a stable `id`; it comes
from `field`):

    <.input name="doc" mask="cpf_cnpj" label="CPF ou CNPJ" mask_submit="raw" />
    <.input name="amount" mask="numeral" mask_options={%{thousands: "lakh"}} />
    <.input name="code" mask="blocks" mask_options={%{blocks: [3, 2, 3], delimiter: "-", uppercase: true}} />

| mask | options |
|---|---|
| `blocks` | `blocks`, `delimiter`, `delimiters`, `prefix`, `uppercase`, `lowercase`, `numeric` |
| `credit_card` | `delimiter` |
| `date` | `pattern` (`~w(d m Y)`), `delimiter` |
| `time` | `pattern` (`~w(h m s)`), `delimiter` |
| `phone` | `blocks`, `delimiter` |
| `cpf_cnpj` | none |
| `numeral` | `thousands`, `decimals`, `delimiter`, `decimal_mark`, `positive`, `prefix` |

The input submits the masked text; `mask_submit="raw"` submits the unmasked value through a
hidden input that carries the field's name.

## Slots

`prefix` and `suffix` are text addons (`R$`, `%`, `.com.br`) separated by a divider. The slots
`:leading` and `:trailing` hold a control inside the box (a button, a `kbd`, a clear icon).
`:label_aside` goes at the right of the caption and `:below` between the box and the help line.

## Shortcut

`shortcut` draws a `kbd` at the end of the field and focuses the field when the key is pressed
anywhere on the page (the search of a list):

    <.input type="search" name="q" placeholder="Buscar" shortcut="/" />

The value is a combination as in `hotkey/1` (`"/"`, `"Mod+k"`); modifiers must match exactly, so
`"/"` does not fire with Ctrl, Meta or Alt. The press is ignored while the focus is in another
`input`, `select`, `textarea` or `contenteditable` element, and Esc inside the field takes the
focus out. The field gets `aria-keyshortcuts` and the `kbd` is `aria-hidden`. With several
fields with `shortcut` on one page, only the first visible one (in document order) answers.
The hook (`LedgerUI.SearchShortcut`) sits on the box, so it does not clash with `mask`'s hook;
it needs an `id` (it comes from `field`, or is derived from `name`). Without `shortcut` the
markup is unchanged.

Inside an `input_group` use `variant="plain"`: the group draws the shared border.

## `<.input>`

Renders a text-like `<input>`, with its caption, help and errors when given.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` | A form field: fills id/name/value/errors. |
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `type` | `:string` | `"text"` | `text`, `email`, `password`, `number`, `search`, `tel`, `url`, `date`, `time`, `datetime-local`, `month`, `week`, `color`, `file`, `hidden` |
| `variant` | `:string` | `"outlined"` | `outlined`, `filled`, `plain` |
| `size` | `:string` | `"md"` | `canvas`, `compact`, `lg`, `md`, `sm` - `sm` 32px (8px corners, 16px muted icon, the filters), `md` 36px (10px corners, default), `compact` 38px with 13px text, `lg` 40px (12px corners) and `canvas` 36px (the canvas' `.lu-input`; its label is the canvas' too: 12.5px, 500, `ink-2`). Focus: `focus-ring` border and a 3px `focus` halo; error: `neg` border and a 3px `neg-soft` halo. |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` |
| `align` | `:string` | `"left"` | `left`, `right` |
| `state` | `:string` | `nil` | `nil`, ``, `success`, `error` |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `label_size` | `:string` | `nil` | `nil`, ``, `default`, `canvas` - `canvas`: the label in 12.5px, weight 500, `ink-2`. Default: `canvas` when `size="canvas"`, else the 13px `ink` label. |
| `hint` | `:string` | `nil` | Text at the right of the label (alias: `label_hint`). |
| `label_hint` | `:string` | `nil` |  |
| `hint_align` | `:string` | `"end"` | `end`, `inline` - `inline`: the hint goes muted right after the label, not at the right (default `end`). |
| `optional` | `:boolean` | `false` | Adds "(opcional)" to the label. |
| `required` | `:boolean` | `false` |  |
| `layout` | `:string` | `"stacked"` | `stacked`, `inline` |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `disabled` | `:boolean` | `false` |  |
| `options` | `:list` | `[]` | Suggestions, rendered as the input's `<datalist>`. |
| `icon` | `:string` | `nil` | Icon name at the left of the text. |
| `icon_tone` | `:string` | `"ink"` | `ink`, `muted` - `muted`: the icon is 16px in the muted color (`ink`, the default, is 18px). `size="sm"` is always `muted`. |
| `focus_ring` | `:string` | `"default"` | `default`, `accent` - `accent`: focus shows a 3px `--lu-focus` halo and the accent border instead of the neutral ring. |
| `prefix` | `:string` | `nil` | Text addon before the input (`R$`). |
| `suffix` | `:string` | `nil` | Text addon after the input (`BRL`). |
| `mask` | `:string` | `nil` | `nil`, ``, `blocks`, `credit_card`, `date`, `time`, `phone`, `numeral`, `cpf_cnpj` |
| `mask_options` | `:map` | `%{}` |  |
| `mask_submit` | `:string` | `"formatted"` | `formatted`, `raw` |
| `clear_on_submit` | `:boolean` | `false` |  |
| `shortcut` | `:string` | `nil` | A key that focuses the field (`"/"`); draws a `kbd` at the end. See "Shortcut". |
| `wrapper_class` | `:any` | `nil` | Classes of the field wrapper (caption, box, help). |
| `class` | `:any` | `nil` | Classes of the box. |

Any other HTML/phx attribute goes to the root element, including `accept`, `autocomplete`, `autofocus`, `form`, `list`, `max`, `maxlength`, `min`, `minlength`, `multiple`, `pattern`, `placeholder`, `readonly`, `step`, `inputmode`, `size`.

Slots:

- `<:below>`
- `<:label_aside>`
- `<:leading>` - A control at the start of the box, after the icon.
- `<:trailing>` - A control at the end of the box (a button, a `kbd`).

## Implement / change

- Source: `lib/ledger_ui/components/input.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_026_test.exs`
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/filter_chip_test.exs`
  - `test/ledger_ui/components/input_test.exs`
  - `test/ledger_ui/focus_ring_test.exs`
  - `test/ledger_ui/html_normalizer_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/input_mask.js`
  - `priv/static/ledger_ui/hooks/search_shortcut.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
