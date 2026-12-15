---
name: ledger-ui-mask
description: >-
  Working on the Ledger UI component mask (mask) in the ledger_ui repo: Crops its content to one of nine mask shapes: `squircle`, `reuleaux-triangle`, `diamond`, `hexagon`, `hexagon-2`, `octagon`, `star`, `star-2` and `heart`.
disable-model-invocation: true
---

# LedgerUI.Components.Mask

Components: `<.mask>`. Source: `lib/ledger_ui/components/mask.ex`.

## How it works

Crops its content to one of nine mask shapes: `squircle`, `reuleaux-triangle`, `diamond`, `hexagon`, `hexagon-2`, `octagon`, `star`, `star-2` and `heart`.

- Source: `lib/ledger_ui/components/mask.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Mask`).
- Hooks: none, nothing to import in JS.

## Use

Crops its content to one of nine mask shapes: `squircle`, `reuleaux-triangle`, `diamond`,
`hexagon`, `hexagon-2`, `octagon`, `star`, `star-2` and `heart`.

    <.mask shape="heart" src="/images/avatar.jpg" alt="Jane" size="64" />
    <.mask shape="hexagon" size="56"><span>JD</span></.mask>
    <.mask shape="star" label="Favorite" size="32" />

With `src` it renders the masked image; otherwise a block holding the inner content. The block
keeps its inner content readable by screen readers; give it a `label` when the shape itself
carries the meaning (`role="img"` and `aria-label`). The size is `size` (pixels, or an
`LedgerUI.Components.Avatar` size name); paint it with `style="background: ..."`.

It is drawn with the face of the avatar (`LedgerUI.Components.Avatar`), so it is styled only with
Tailwind utilities.

## `<.mask>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `shape` | `:string` | `"squircle"` | `squircle`, `reuleaux-triangle`, `diamond`, `hexagon`, `hexagon-2`, `octagon`, `star`, `star-2`, `heart` |
| `src` | `:string` | `nil` |  |
| `alt` | `:string` | `""` |  |
| `label` | `:string` | `nil` | Names a block mask for assistive technology. |
| `size` | `:string` | `"64"` | Pixels or an avatar size name (free-form: any pixel count). |
| `style` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/mask.ex`
- Tests:
  - `test/ledger_ui/components/mask_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
