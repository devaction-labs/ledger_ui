---
name: ledger-ui-pixel-card
description: >-
  Working on the Ledger UI component pixel_card (pixel_card) in the ledger_ui repo: The pixel card: a card to choose from (a model, a module, an integration) that, on hover or keyboard focus, lights up a matrix of pixels in its top right corner, in the card's colour.
disable-model-invocation: true
---

# LedgerUI.Components.PixelCard

Components: `<.pixel_card>`. Source: `lib/ledger_ui/components/pixel_card.ex`.

## How it works

The pixel card: a card to choose from (a model, a module, an integration) that, on hover or keyboard focus, lights up a matrix of pixels in its top right corner, in the card's colour.

- Source: `lib/ledger_ui/components/pixel_card.ex`
- Hooks: `LedgerUI.PixelCard`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.PixelCard`).
- Hook `LedgerUI.PixelCard` is heavy, not in `"ledger_ui/core"`: `import PixelCard from "ledger_ui/hooks/pixel_card"` and register `"LedgerUI.PixelCard": PixelCard` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

The pixel card: a card to choose from (a model, a module, an integration) that, on hover or
keyboard focus, lights up a matrix of pixels in its top right corner, in the card's colour.

    <.pixel_card navigate={~p"/novo/loja"} color="red" icon="huge-shopping-cart-01"
      title="Loja" description="PDV, estoque, NFC-e" />
    <.pixel_card phx-click="pick" phx-value-id="agenda" color="ink" icon="huge-calendar-03"
      title="Agenda" description="Horários e lembretes" />

With `href`, `navigate` or `patch` the card is a link; with none it is a
`<button type="button">` that takes `phx-click` and the other events through `rest`. The
keyboard focus does what the hover does: the pixels, the stronger outline and the arrow
(`arrow={false}` leaves the arrow out).

`color` takes a palette name (`red`, `rose`, `green`, `teal`, `blue`, `violet`, `amber`,
`ink`); without it the card takes the accent. Any other colour goes through the `--px`
custom property (`style="--px: #f97316"`).

The pixel matrix is drawn by the `LedgerUI.PixelCard` hook (three random opacity patterns that
swap in steps) the first time the pointer enters or the focus reaches the card (at once with `lit`
or `loop`), and its cells animate only while the card is hovered, focused or `lit`: a page full of
cards costs nothing at rest. Its classes come from the server (`data-lu-grid-class`, `data-lu-cell-class`), since
the stylesheet only knows the utilities written in this module. The hook needs a DOM id: pass `id`,
or it is derived from the title. Styled only with Tailwind utilities.

## `<.pixel_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` | The hook's DOM id; derived from the title when omitted. |
| `title` (required) | `:string` |  | The bold name of the option. |
| `description` | `:string` | `nil` | The muted line under the name. |
| `icon` | `:string` | `nil` | An icon, drawn white in a round chip of the colour. |
| `color` | `:string` | `nil` | `nil`, `red`, `rose`, `green`, `teal`, `blue`, `violet`, `amber`, `ink` |
| `arrow` | `:boolean` | `true` | The arrow that appears on hover. |
| `lit` | `:boolean` | `false` | Shows the hover/focus state (border, matrix, arrow) without the pointer. |
| `loop` | `:boolean` | `false` | Plays the hover (border, pixels, arrow) in a loop, as the canvas demo does. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `disabled`.

Slots:

- `<:inner_block>` - Extra content under the description.

## Implement / change

- Source: `lib/ledger_ui/components/pixel_card.ex`
- Tests:
  - `test/ledger_ui/components/pixel_card_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/pixel_card.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
