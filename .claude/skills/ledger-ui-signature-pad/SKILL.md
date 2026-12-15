---
name: ledger-ui-signature-pad
description: >-
  Working on the Ledger UI component signature_pad (signature_pad) in the ledger_ui repo: A signature field: sign with a finger, a pen or the mouse (pointer events), or type a name that is set in a handwriting font.
disable-model-invocation: true
---

# LedgerUI.Components.SignaturePad

Components: `<.signature_pad>`. Source: `lib/ledger_ui/components/signature_pad.ex`.

## How it works

A signature field: sign with a finger, a pen or the mouse (pointer events), or type a name that is set in a handwriting font. The signature leaves as SVG text.

- Source: `lib/ledger_ui/components/signature_pad.ex`
- Hooks: `LedgerUI.SignaturePad`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.SignaturePad`).
- Hook `LedgerUI.SignaturePad` is heavy, not in `"ledger_ui/core"`: `import SignaturePad from "ledger_ui/hooks/signature_pad"` and register `"LedgerUI.SignaturePad": SignaturePad` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

A signature field: sign with a finger, a pen or the mouse (pointer events), or type a name
that is set in a handwriting font. The signature leaves as SVG text.

    <.signature_pad field={@form[:signature]} label="Signature" />
    <.signature_pad name="receipt" mode="type" text="Marcos Oliveira" locale="pt_BR" />
    <.signature_pad name="sign" modes={["draw"]} height={220} />

The form gets the SVG (`<svg xmlns=... viewBox="0 0 W H"><path .../></svg>`, `""` while the pad
is empty) through a hidden input named like the field, and every stroke, typed letter or Clear
fires a bubbling `input` event from it. The drawing surface is client-owned
(`phx-update="ignore"
      role="img"
      aria-label={@l.signature_area}`); the hook `LedgerUI.SignaturePad`
(`priv/static/ledger_ui/hooks/signature_pad.js`) redraws it when the server sends another
`value`. Show a saved signature elsewhere as an image, never as raw markup:

    <img src={"data:image/svg+xml;base64," <> Base.encode64(@signature)} alt="Signature" />

`confirm` (a label) and `on_confirm` add a "confirm" button to the footer, as in the design.

## `<.signature_pad>`

Renders the signature pad.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:string` |  |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `mode` | `:string` | `"draw"` | `draw`, `type` |
| `modes` | `:list` | `["draw", "type"]` |  |
| `text` | `:string` | `""` |  |
| `name_input` | `:boolean` | `true` | Show the field to type the name in `type` mode. `false` draws the typed `text` alone in the surface (a read-only display, as in the design's canvas). |
| `ink` | `:string` | `"#0F172A"` |  |
| `height` | `:integer` | `170` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `labels` | `:map` | `%{}` |  |
| `disabled` | `:boolean` | `false` |  |
| `variant` | `:string` | `"canvas"` | `canvas`, `classic` |
| `footer` | `:boolean` | `true` |  |
| `confirm` | `:string` | `nil` | Label of a confirm button in the footer. |
| `on_confirm` | `:any` | `nil` | An event name (pushed with `%{"id", "value"}`) or a `%JS{}` (run in the browser). |
| `on_change` | `:any` | `nil` | An event name (pushed with `%{"id", "value"}`) or a `%JS{}` (run in the browser). |
| `target` | `:any` | `nil` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/signature_pad.ex`
- Tests: none yet; add `signature_pad_test.exs` in `test/ledger_ui/components/`.
- Hook files:
  - `priv/static/ledger_ui/hooks/signature_pad.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
