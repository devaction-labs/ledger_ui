---
name: ledger-ui-live-badge
description: >-
  Working on the Ledger UI component live_badge (live_badge) in the ledger_ui repo: Live badge: the small red tag with a pulsing dot that says a page or a block is live.
disable-model-invocation: true
---

# LedgerUI.Components.LiveBadge

Components: `<.live_badge>`. Source: `lib/ledger_ui/components/live_badge.ex`.

## How it works

Live badge: the small red tag with a pulsing dot that says a page or a block is live.

- Source: `lib/ledger_ui/components/live_badge.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.LiveBadge`).
- Hooks: none, nothing to import in JS.

## Use

Live badge: the small red tag with a pulsing dot that says a page or a block is live.

    <.live_badge />
    <.live_badge label="On air" />
    <.live_badge tone="green" pulse={false} />

A 24px box with an 8px corner, the soft face of a tone (`red` by default: `bg-tone-red-bg` and
`text-tone-red-fg`), 12.5px text and a 6px dot in the solid colour of the tone. The dot pulses
(`animate-pulse`, only without `prefers-reduced-motion`) unless `pulse={false}`. The text is
"Live" / "Ao vivo" (`LedgerUI.I18n`); `label` or the inner block replace it. It is a plain
`<span>`: it has no state of its own, the page decides when to show it.

## `<.live_badge>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` | The text; default from `LedgerUI.I18n` ("Live"). |
| `tone` | `:string` | `"red"` | `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - One of the eight tones. |
| `pulse` | `:boolean` | `true` | Pulses the dot. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - Replaces the text.

## Implement / change

- Source: `lib/ledger_ui/components/live_badge.ex`
- Tests:
  - `test/ledger_ui/components/live_badge_test.exs`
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
