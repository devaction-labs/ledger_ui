---
name: ledger-ui-carousel
description: >-
  Working on the Ledger UI component carousel (carousel, carousel_slide) in the ledger_ui repo: Carousels without Swiper: slides on a track, and the `LedgerUI.Carousel` hook for arrows, pagination, autoplay, keyboard, swipe and effects.
disable-model-invocation: true
---

# LedgerUI.Components.Carousel

Components: `<.carousel>`, `<.carousel_slide>`. Source: `lib/ledger_ui/components/carousel.ex`.

## How it works

Carousels without Swiper: slides on a track, and the `LedgerUI.Carousel` hook for arrows, pagination, autoplay, keyboard, swipe and effects.

- Source: `lib/ledger_ui/components/carousel.ex`
- Hooks: `LedgerUI.Carousel`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Carousel`).
- Hook `LedgerUI.Carousel` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Carousels without Swiper: slides on a track, and the `LedgerUI.Carousel` hook for arrows,
pagination, autoplay, keyboard, swipe and effects.

    <.carousel id="gallery" navigation slides={3}>
      <.carousel_slide><img class="h-full w-full object-cover" src="/a.jpg" alt="" /></.carousel_slide>
      <.carousel_slide>...</.carousel_slide>
      <.carousel_slide>...</.carousel_slide>
    </.carousel>

    <.carousel id="promo" pagination="bullets" slides={3} autoplay={2000} loop>...</.carousel>
    <.carousel id="flip" effect="flip" navigation>...</.carousel>

`effect` is `slide` (the scrolling track), `fade`, `flip`, `cube`, `cards`, `coverflow` or
`creative`. `pagination` is `bullets`, `fraction`, `progress` or `scrollbar`; it is rendered
on the server, so give the number of `slides` (or one `:thumb` slot per slide). `:thumb` slots
draw a row of thumbnails under the track that pick the slide.

The server's slide is `index`; the person moves freely in the browser, and their slide survives
patches. `on_change` (an event name or `%JS{}`) runs when the slide changes; an event name is
pushed with `%{"id" => id, "index" => index}` to `target`. From the server,
`push_event(socket, "ledger:carousel", %{id: "gallery", index: 2})` moves it.

The component renders the track and, as its siblings, the pagination and the thumbnails.
The bullets are `<i role="button" tabindex="0" aria-label=...>` rendered by the server; the hook only moves `aria-current` and the slides' `aria-hidden`.
Configuration that is not the default travels in `data-*` attributes of the track's root, which
carries `phx-hook="LedgerUI.Carousel"` (`data-lu-effect` and `data-lu-direction` say what to draw). Styled
only with Tailwind utilities; the bullets and thumbnails read `aria-current`.

## `<.carousel>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `index` | `:integer` | `0` | The active slide, zero-based. |
| `effect` | `:string` | `"slide"` | `slide`, `fade`, `flip`, `cube`, `cards`, `coverflow`, `creative` |
| `direction` | `:string` | `"horizontal"` | `horizontal`, `vertical` |
| `navigation` | `:any` | `false` | `true`, `false`, `inside`, `outside` - The previous and next arrows. |
| `pagination` | `:string` | `nil` | `nil`, `bullets`, `fraction`, `progress`, `scrollbar` |
| `slides` | `:integer` | `nil` | How many slides there are, for the pagination (the `:thumb` count when omitted). |
| `autoplay` | `:integer` | `nil` | Milliseconds between slides; pauses on hover. |
| `loop` | `:boolean` | `false` |  |
| `demo` | `:boolean` | `false` | The canvas CSS loop (no hook): `slide` scrolls its track (`mo-car`, 9s), `fade` cross-fades the slides (`mo-fade3`, delay `--dl` on each slide: 0s, 3s, 6s), and the bullets light up in turn (`mo-cdot`). |
| `gap` | `:integer` | `nil` | Pixels between slides. |
| `zoom` | `:integer` | `nil` | Double-click zoom ratio. |
| `on_change` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `prev_label` | `:string` | `nil` |  |
| `next_label` | `:string` | `nil` |  |
| `bullet_label` | `:string` | `nil` |  |
| `label` | `:string` | `nil` |  |
| `variant` | `:string` | `"canvas"` | `canvas`, `classic` |
| `thumb_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:background>` - Behind the track, for a parallax background.
- `<:inner_block>` (required)
- `<:thumb>` - A thumbnail per slide, in order.

## `<.carousel_slide>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/carousel.ex`
- Tests:
  - `test/ledger_ui/components/carousel_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/carousel.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
