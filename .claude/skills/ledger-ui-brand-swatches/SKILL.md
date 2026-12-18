---
name: ledger-ui-brand-swatches
description: >-
  Working on the Ledger UI component brand_swatches (brand_swatches) in the ledger_ui repo: Brand swatches: the color picker of an appearance page, a row of round swatches and a field for a custom hex.
disable-model-invocation: true
---

# LedgerUI.Components.BrandSwatches

Components: `<.brand_swatches>`. Source: `lib/ledger_ui/components/brand_swatches.ex`.

## How it works

Brand swatches: the color picker of an appearance page, a row of round swatches and a field for a custom hex.

- Source: `lib/ledger_ui/components/brand_swatches.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.BrandSwatches`).
- Hooks: none, nothing to import in JS.

## Use

Brand swatches: the color picker of an appearance page, a row of round swatches and a field for a custom hex.

    <.brand_swatches
      name="brand"
      value="#4062e0"
      colors={~w(#0a0a0a #a37bfa #4711bb #4062e0 #05a0c6 #00a1a3 #11c27b)}
    />

Native radio inputs (`name`, one per color), so the choice needs no JavaScript and reaches the form
as `brand=#4062e0`. A swatch is 26px and round; the chosen one has a 2px gap and a 2px ring in
`accent-500` (`peer-checked`). `colors` takes CSS colors (they are data of the app, the brand colors
of its customers) or `%{value, label}` maps; the label is the accessible name (the color itself
without it).

With `custom` (default) the line "Custom color:" follows: a `# FFFFFF` field of 32px (`name` +
`_custom`) and a round preview of `value` (the chosen color, so a form with `phx-change` keeps it in
step). What a typed hex means (it wins over the swatches, or it only fills in the preview) is the app's decision.

## `<.brand_swatches>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  | The radio group name; the custom field is `name <> "_custom"`. |
| `colors` (required) | `:list` |  |  |
| `value` | `:string` | `nil` | The chosen color (one of `colors`, or a custom hex). |
| `custom` | `:boolean` | `true` | Draws the custom hex field and the preview. |
| `custom_label` | `:string` | `nil` |  |
| `hex_label` | `:string` | `nil` | Accessible name of the hex field. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/brand_swatches.ex`
- Tests:
  - `test/ledger_ui/components/brand_swatches_test.exs`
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
