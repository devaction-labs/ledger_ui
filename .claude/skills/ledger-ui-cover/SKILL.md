---
name: ledger-ui-cover
description: >-
  Working on the Ledger UI component cover (cover, cover_card) in the ledger_ui repo: The canvas cover: a wide band in the accent gradient (or a quiet surface) that heads a profile or a page, with a title on it, or a record's avatar overlapping its lower edge.
disable-model-invocation: true
---

# LedgerUI.Components.Cover

Components: `<.cover>`, `<.cover_card>`. Source: `lib/ledger_ui/components/cover.ex`.

## How it works

The canvas cover: a wide band in the accent gradient (or a quiet surface) that heads a profile or a page, with a title on it, or a record's avatar overlapping its lower edge.

- Source: `lib/ledger_ui/components/cover.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Cover`).
- Hooks: none, nothing to import in JS.

## Use

The canvas cover: a wide band in the accent gradient (or a quiet surface) that heads a profile
or a page, with a title on it, or a record's avatar overlapping its lower edge.

    <.cover title="Distribuidora Sertão" />

    <.cover height={110} title="Distribuidora Sertão" subtitle="Cliente desde 2021">
      <:avatar><.avatar name="Distribuidora Sertão" tint="#1a7f4b" size="64" shape="rounded" /></:avatar>
    </.cover>

    <.cover tone="neutral" height={120} />

`tone` is `accent` (the accent gradient, white text) or `neutral` (the sunken surface). `src`
lays a picture over the band. Without `:avatar` the `title` is written on the band, at the
bottom; with it, the avatar overlaps the band's lower edge with the `title` and `subtitle`
beside it. The inner block goes on the band (actions, a badge). Styled only with Tailwind utilities.

## `<.cover>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `tone` | `:string` | `"accent"` | `accent`, `neutral` |
| `height` | `:integer` | `180` | The band's height in pixels. |
| `src` | `:string` | `nil` | A picture that covers the band. |
| `title` | `:string` | `nil` |  |
| `subtitle` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:avatar>` - An avatar that overlaps the band's lower edge.
- `<:inner_block>` - Content on the band.

## `<.cover_card>`

Same as `cover/1` (same attributes and slots), under the name the design vitrine uses.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `tone` | `:string` | `"accent"` | `accent`, `neutral` |
| `height` | `:integer` | `180` | The band's height in pixels. |
| `src` | `:string` | `nil` | A picture that covers the band. |
| `title` | `:string` | `nil` |  |
| `subtitle` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:avatar>` - An avatar that overlaps the band's lower edge.
- `<:inner_block>` - Content on the band.

## Implement / change

- Source: `lib/ledger_ui/components/cover.ex`
- Tests:
  - `test/ledger_ui/components/cover_test.exs`
  - `test/ledger_ui/vitrine_api_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
