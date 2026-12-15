---
name: ledger-ui-palette
description: >-
  Working on the Ledger UI component palette (palette) in the ledger_ui repo: Swatches of the kit palette: the accent scale, warm-neutral base, status signals and chart series.
disable-model-invocation: true
---

# LedgerUI.Components.Palette

Components: `<.palette>`. Source: `lib/ledger_ui/components/palette.ex`.

## How it works

Swatches of the kit palette: the accent scale, warm-neutral base, status signals and chart series. Colours are read from the tokens (`var(--lu-ink)`, `bg-accent-500`), so the swatches follow the theme (light, dark, any palette and any `--color-accent`).

- Source: `lib/ledger_ui/components/palette.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Palette`).
- Hooks: none, nothing to import in JS.

## Use

Swatches of the kit palette: the accent scale, warm-neutral base, status signals and chart
series. Colours are read from the tokens (`var(--lu-ink)`, `bg-accent-500`), so the swatches
follow the theme (light, dark, any palette and any `--color-accent`).

    <.palette variant="ramp" />
    <.palette variant="chips" scale="gray" />
    <.palette
      cols={6}
      colors={[
        %{token: "--bg-page", name: "Página", light: "#ffffff", dark: "#0e100f"},
        %{token: "--ink", name: "Ink", light: "#141514", dark: "#f2f3f2"}
      ]}
    />

## Variants

  * `swatches` (default): a grid of cards, one per entry of `colors` with the colour, its name,
    the token and (when given) the `light` and `dark` hex values. `cols` is the number of
    columns. `token` is a kit token (`"--bg-page"` or `"--lu-bg-page"`, both read
    `var(--lu-bg-page)`).
  * `ramp`: the full `scale` (`accent` by default, or `gray`) as a strip of labelled steps
    (`steps`, `50..900` by default), the label turning white from step 400.
  * `chips`: the same scale as a row of small rounded chips, appearing one after the other.

Styled only with Tailwind utilities.

## `<.palette>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"swatches"` | `swatches`, `ramp`, `chips` |
| `colors` | `:list` | `[]` | `swatches`: maps with `:token` (`"--bg-page"`), `:name`, `:light`, `:dark`. |
| `cols` | `:integer` | `6` | `swatches`: number of columns. |
| `scale` | `:string` | `"accent"` | `accent`, `gray` - `ramp` and `chips`: the colour scale (the theme's `accent`, or `gray`). |
| `steps` | `:list` | `["50", "100", "200", "300", "400", "500", "600", "700", "800", "900"]` | `ramp` and `chips`: the steps of the scale. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/palette.ex`
- Tests:
  - `test/ledger_ui/components/palette_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
