---
name: ledger-ui-icon
description: >-
  Working on the Ledger UI component icon (icon) in the ledger_ui repo: Server-side SVG icons (Hugeicons Stroke Rounded), no JavaScript needed.
disable-model-invocation: true
---

# LedgerUI.Components.Icon

Components: `<.icon>`. Source: `lib/ledger_ui/components/icon.ex`.

## How it works

Server-side SVG icons (Hugeicons Stroke Rounded), no JavaScript needed.

- Source: `lib/ledger_ui/components/icon.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Icon`).
- Hooks: none, nothing to import in JS.

## Use

Server-side SVG icons (Hugeicons Stroke Rounded), no JavaScript needed.

    <.icon name="download" />
    <.icon name="huge-download-01" size="sm" class="text-ink" />
    <.icon name="check-circle" boxed tone="success" />

The SVG is styled only with Tailwind utilities (1.75 stroke; it follows `currentColor`, so it inherits the
surrounding text colour and `text-*` colours it). `size` picks the box: `sm` 14px, `md` 16px, `base` 18px (default), `lg` 22px,
`xl` 28px. Use `size`, not a `size-*` class, to change it: two utilities of one property in a
class list are resolved by the stylesheet, not by their order.

    <svg class="... size-[18px]" viewBox="0 0 24 24" aria-hidden="true" data-icon="download">...</svg>

Every icon is precomputed at compile time from `priv/icons.json` (regenerate it with
`elixir scripts/extract_icons.exs`) as an iodata binary and emitted with `Phoenix.HTML.raw/1`,
so rendering costs one map lookup.

## Names

Dictionary keys (`download`, `chevron-down`, ...) are used as-is. The API's `huge-*` names
are accepted too: `huge-` (or `hugeicons:`) is stripped, then the exact key is tried, then
the key without a trailing `-NN` suffix (`huge-download-01` -> `download-01` -> `download`).
Unknown names render nothing and log a warning (disable with
`config :ledger_ui, warn_unknown_icons: false`).

## Vendored icons

Icons outside the dictionary come from the app's own folder, filled by `mix ledger_ui.icons`
(`get`, `sync`; see `LedgerUI.Icons`):

    config :ledger_ui, :icons_path, "priv/hugeicons"

    <.icon name="huge-invoice-01" />

They are loaded once into `:persistent_term` and render the same markup as the built-in ones.
Order of lookup: a built-in key (exact, after dropping `huge-`), then a vendored file of that
name, then the built-in key without its `-NN` suffix. So a built-in name always wins over a
vendored file of the same name, while `huge-download-01` finds the vendored `download-01.svg`
before settling for the built-in `download`.

## Box

`boxed` wraps the icon in a rounded square box (40px, radius 8px, panel background, 1px `line` border, 20px
icon in `ink`; 48px with `box_size="lg"`). Without `tone` the box is neutral; `tone` colours it (`accent`/`acc`, `success`/`pos`,
`error`/`neg`, `warning`/`warn`, `info`, `lime`, `neutral`). `box_size="lg"` gives the large
box; any number of pixels sets width/height inline. The inner block replaces `name`.

## `<.icon>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` | `:string` | `nil` | Icon name (dictionary key or `huge-*`). |
| `size` | `:string` | `"base"` | `nil`, `base`, `lg`, `md`, `sm`, `xl` - `sm` 14px, `md` 16px, `base` 18px, `lg` 22px, `xl` 28px (`nil` is `base`). |
| `class` | `:any` | `nil` |  |
| `boxed` | `:boolean` | `false` | Wraps the icon in a rounded square box. |
| `tone` | `:string` | `nil` | `nil`, `acc`, `accent`, `error`, `info`, `lime`, `neg`, `neutral`, `pos`, `success`, `violet`, `warn`, `warning` - Box colour (needs `boxed`). |
| `box_size` | `:any` | `nil` | `"lg"` or a size in pixels. |
| `box_class` | `:any` | `nil` |  |
| `box_radius` | `:string` | `"full"` | `full`, `md`, `lg`, `10` - Corners of the box: `full` (round, default), `md` (12px), `lg` (16px) or `10` (10px, the canvas' `.lu-ic`: with `box_size="32"` and `box_icon="18"`). |
| `box_icon` | `:string` | `nil` | `nil`, `16`, `18` - Size of the icon inside the box in pixels (default 20). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - Own SVG inside the box, instead of `name`.

## Implement / change

- Source: `lib/ledger_ui/components/icon.ex`
- Tests:
  - `test/ledger_ui/components/alert_test.exs`
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/fab_test.exs`
  - `test/ledger_ui/components/icon_test.exs`
  - `test/ledger_ui/components/kanban_test.exs`
  - `test/ledger_ui/components/kpi_card_test.exs`
  - `test/ledger_ui/icons_test.exs`
  - `test/ledger_ui/perf/content_w1_test.exs`
  - `test/ledger_ui/perf/icons_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
