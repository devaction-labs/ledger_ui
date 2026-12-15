---
name: ledger-ui-phone-input
description: >-
  Working on the Ledger UI component phone_input (phone_input) in the ledger_ui repo: A phone number field with a country picker: a button at the left with the ISO code and the calling code (`BR +55`), and the number input.
disable-model-invocation: true
---

# LedgerUI.Components.PhoneInput

Components: `<.phone_input>`. Source: `lib/ledger_ui/components/phone_input.ex`.

## How it works

A phone number field with a country picker: a button at the left with the ISO code and the calling code (`BR +55`), and the number input. The number is written in the national format of the country as it is typed (`(11) 91234-5678`); what the form submits is the E.164 number (`+5511912345678`).

- Source: `lib/ledger_ui/components/phone_input.ex`
- Hooks: `LedgerUI.PhoneInput`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.PhoneInput`).
- Hook `LedgerUI.PhoneInput` is heavy, not in `"ledger_ui/core"`: `import PhoneInput from "ledger_ui/hooks/phone_input"` and register `"LedgerUI.PhoneInput": PhoneInput` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

A phone number field with a country picker: a button at the left with the ISO code and the
calling code (`BR +55`), and the number input. The number is written in the national format of
the country as it is typed (`(11) 91234-5678`); what the form submits is the E.164 number
(`+5511912345678`).

    <.phone_input field={@form[:phone]} label="Telefone" />
    <.phone_input name="phone" country="US" label="Phone number" />
    <.phone_input field={@form[:phone]} country="PT" country_order={~w(PT BR)} />
    <.phone_input field={@form[:phone]} countries={~w(BR PT AR UY)} clearable />
    <.phone_input name="phone" value="+5511912345678" size="lg" variant="filled" />

`country` is the country the field starts with (`"BR"` by default); a `value` in E.164 selects
its own country. The picker is a searchable list (by name in Portuguese or English, ISO code or
calling code); `country_order` lists the countries shown first, `countries` limits the list and
`except` removes some. ISO codes are shown instead of flag emoji unless `flags` is set.

A hidden input with the field's name carries the E.164 number (empty while there are no
digits) and fires a bubbling `input` event when it changes, so `phx-change` runs; the visible
input has no name. `phx-debounce` and `phx-throttle` go to the hidden input.

## Formatting is not validation

The format only helps reading. Validate on the server with
`LedgerUI.Components.PhoneInput.Format.e164/2`:

    case LedgerUI.Components.PhoneInput.Format.e164(params["phone"], "BR") do
      {:ok, e164} -> e164
      {:error, reason} -> reason
    end

The list is not in the HTML: the markup carries only the ISO codes the field offers, in order
(`data-lu-countries`), and the hook builds the rows when it mounts from the country data shipped
once in `priv/static/ledger_ui/lib/phone_countries.js` (generated from `Format` by
`mix run scripts/gen_phone_countries.exs`). Without JS the field shows the selected country and
takes the number.

The behaviour lives in the `LedgerUI.PhoneInput` hook (`phone_input.js`), so the field needs a
stable `id` (from `field` or `name`).

## `<.phone_input>`

Renders the phone input.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `country` | `:string` | `"BR"` |  |
| `country_order` | `:list` | `[]` |  |
| `countries` | `:list` | `[]` |  |
| `except` | `:list` | `[]` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`: the texts and the country names. Default: the process locale, the app config; the country names are Portuguese when none is set (the texts, English). |
| `flags` | `:boolean` | `false` |  |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `state` | `:string` | `nil` | `nil`, ``, `success`, `error` |
| `disabled` | `:boolean` | `false` |  |
| `variant` | `:string` | `"outlined"` | `outlined`, `filled` |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` |
| `clearable` | `:boolean` | `false` |  |
| `clear_label` | `:string` | `nil` |  |
| `picker_label` | `:string` | `nil` |  |
| `search_placeholder` | `:string` | `nil` |  |
| `no_results` | `:string` | `nil` |  |
| `on_country_change` | `:string` | `nil` | An event name (a `%JS{}` raises: the event carries the country and its dial code). |
| `target` | `:any` | `nil` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `style` | `:string` | `nil` | Inline style of the box (e.g. a width). |

Any other HTML/phx attribute goes to the root element, including `autocomplete`, `autofocus`, `form`, `placeholder`, `readonly`, `required`.

## Implement / change

- Source: `lib/ledger_ui/components/phone_input.ex`
- Tests:
  - `test/ledger_ui/components/phone_input_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/phone_input.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
