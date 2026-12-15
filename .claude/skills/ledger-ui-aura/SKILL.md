---
name: ledger-ui-aura
description: >-
  Working on the Ledger UI component aura (aura) in the ledger_ui repo: Ring of light that runs along the border of any element while something works in the background.
disable-model-invocation: true
---

# LedgerUI.Components.Aura

Components: `<.aura>`. Source: `lib/ledger_ui/components/aura.ex`.

## How it works

Ring of light that runs along the border of any element while something works in the background. Styled only with Tailwind utilities; the light is a `::before` cone that turns (`lu-aura-spin`).

- Source: `lib/ledger_ui/components/aura.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Aura`).
- Hooks: none, nothing to import in JS.

## Use

Ring of light that runs along the border of any element while something works in the background.
Styled only with Tailwind utilities; the light is a `::before` cone that turns (`lu-aura-spin`).

    <.aura tone="ai"><.toast_card title="Reading the invoice" /></.aura>
    <.aura tone="ai" radius="pill" width="sm"><button>Summarize</button></.aura>
    <.aura mode="glow" tone="warn" shadow>…needs you…</.aura>

`mode` is `spin` (a light turns while it works), `dual` (two colours, a result is ready) or
`glow` (pulses when it needs the person). `tone` picks the light (`ai` is the assistant's teal
and violet).

## `<.aura>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `mode` | `:string` | `"spin"` | `spin`, `dual`, `glow` |
| `motion` | `:string` | `nil` | `nil`, `spin`, `dual`, `glow` - Alias of `mode`. |
| `tone` | `:string` | `"accent"` | `accent`, `ai`, `info`, `pos`, `warn`, `neg`, `violet`, `error`, `success`, `warning` |
| `width` | `:string` | `"default"` | `xs`, `sm`, `default`, `lg` |
| `radius` | `:string` | `"default"` | `default`, `pill`, `r12` |
| `shadow` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/aura.ex`
- Tests:
  - `test/ledger_ui/components/aura_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
