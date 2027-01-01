---
name: ledger-ui-button
description: >-
  Working on the Ledger UI component button (button, button_group, insight_button) in the ledger_ui repo: Buttons, styled only with Tailwind utilities: `button/1` (which also covers the icon-only, top bar (`appearance="topbar"`) and round "go" (`appearance="go"`) buttons), `button_group/1` and `insight_button/1`.
disable-model-invocation: true
---

# LedgerUI.Components.Button

Components: `<.button>`, `<.button_group>`, `<.insight_button>`. Source: `lib/ledger_ui/components/button.ex`.

## How it works

Buttons, styled only with Tailwind utilities: `button/1` (which also covers the icon-only, top bar (`appearance="topbar"`) and round "go" (`appearance="go"`) buttons), `button_group/1` and `insight_button/1`.

- Source: `lib/ledger_ui/components/button.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Button`).
- Hooks: none, nothing to import in JS.

## Use

Buttons, styled only with Tailwind utilities: `button/1` (which also covers the icon-only, top bar
(`appearance="topbar"`) and round "go" (`appearance="go"`) buttons), `button_group/1` and
`insight_button/1`.

    <.button>Export report</.button>
    <.button color="primary" variant="soft" size="sm">Save</.button>
    <.button color="error" variant="outline" shape="pill">Delete</.button>
    <.button color="primary" variant="soft" icon="huge-sparkles" aria-label="IA" />
    <.button navigate={~p"/orders"} variant="ghost">Orders</.button>
    <.button color="primary" loading={@saving}>Saving</.button>
    <.button canvas size="sm" appearance="primary">Confirm</.button>
    <.button variant="link" size="sm">Clear all</.button>
    <.button variant="outline" icon="huge-bell" pip aria-label="Notifications" />

    <.button_group shape="pill">
      <.button variant="outline" size="sm">Day</.button>
      <.button variant="outline" size="sm">Week</.button>
    </.button_group>

    <.button canvas appearance="topbar" icon="notification-03" pip aria-label="Notifications" />
    <.button canvas appearance="go" icon="arrow-right" aria-label="Send" />

The colour enters as four local variables (`--c`, `--c-on`, `--c-soft`, `--c-ink`, see
`LedgerUI.Color`) and each variant only reads those: 10 colours x 9 variants without a
combinatorics of classes. The default `color="neutral" variant="solid"` is the black button of the
system. `color="current"` follows the text colour of the parent.

With `href`, `navigate` or `patch` a link is rendered that looks the same. Without content and with
`icon`, the button is icon-only (`shape="square"`); `icon` also accepts `true` (square button whose
content is the slot, e.g. an inline SVG).

`variant="brand"` is the brand fill, for the main action of a screen: the gradient of the tokens
`--lu-fill-brand` / `--lu-on-fill-brand` (from `inverse` to the accent, light and dark), the one `segmented
selected_style="brand"` and `sidebar active_style="brand"` use. `color` does not apply to it. An app changes the
ends (`--lu-fill-brand-from`, `--lu-fill-brand-to`) or the whole fill.

`trailing_style="circle"` (and `leading_style="circle"`) puts the icon in a circle at the end of the
button; `justify="between"` sends it to the far side when the button is wider than its content:

    <.button variant="brand" shape="pill" class="w-full" justify="between"
      trailing_icon="arrow-up-right" trailing_style="circle">Transfer</.button>

`loading` blocks the button (no double submit) with `disabled` (links: `aria-disabled`) plus
`aria-busy`, hides the label keeping the width and shows a spinner on top. It is not `inert`, so the
spinner's `role="status"` is announced. `pip` puts the notification dot on the corner.

With `data-palette="midone"` the button is the template's: `variant` `solid` (relief and sheen, `shadow-raised`,
pressed `shadow-pressed`), `outline`, `soft` (the flat look) and `ghost` (the text look), in the colours
`primary`, `neutral` (secondary), `success`, `error`, `warning` (pending), `warn-2` (warning) and `ghost` (the
panel button); sizes `sm`/`md`/`lg`/`xl`. `warn-2` and `ghost` are button colours only. The other variants and
colours keep their look. Without the palette nothing changes.

To change a measure pick the matching attr (`size`, `shape`): two utilities of one property in a
class list are resolved by the stylesheet, never by their order, so `class` is for layout
(`w-full`, `ml-auto`), not for overriding the component's own look.

## `<.button>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `color` | `:string` | `"neutral"` | `current`, `dark`, `error`, `info`, `light`, `lime`, `mono`, `neutral`, `primary`, `secondary`, `success`, `warning`, `white`, `highlight`, `accent`, `danger`, `warn-2`, `ghost` - `current` takes the parent's text colour. `neutral` + `solid` is the inverse (black/white) button; `mono` is the same look, the main action of the Panelo direction. `accent` is `primary` (blue, for the "selection" action of a screen) and `danger` is `error`. `highlight` is the Aurora yellow (`bg-highlight`, `text-highlight-ink`): use one per screen. |
| `variant` | `:string` | `"solid"` | `bordered`, `brand`, `dim`, `flat`, `ghost`, `glass`, `glow`, `link`, `outline`, `soft`, `solid`, `tint` - `brand` is the brand gradient (`--lu-fill-brand`), for the main action; `color` does not apply. `tint` is the soft outline: a 30% `--c` border over a 40% `--c-soft` fill, `--c-ink` text, semibold (with `color="primary"`: `border-accent-500/30 bg-accent-soft/40 text-accent-content`). |
| `weight` | `:string` | `"medium"` | `medium`, `semibold` - Font weight of the label; `semibold` also on the `link` variant. `variant="tint"` is always semibold. |
| `size` | `:string` | `"md"` | `lg`, `md`, `sm`, `xl`, `xs` |
| `shape` | `:string` | `nil` | `nil`, `rounded`, `pill`, `square`, `aurora` - `square` is the icon-only button; without `shape` it is chosen from `icon` and the content. `aurora` only applies to `canvas`: radius 12 on every size (the default canvas `sm` is 8). |
| `icon` | `:any` | `nil` | An icon name (`"huge-plus"`, `"plus"`): that icon before the label; without content the button is icon-only. `true`: a square button holding only the slot (pass `aria-label`). |
| `trailing_icon` | `:string` | `nil` | An icon name after the label. |
| `trailing_style` | `:string` | `"plain"` | `plain`, `circle` - `circle`: `trailing_icon` sits in a circle that stands out from the button, close to its edge. Every `variant`; not the `canvas` button. |
| `leading_style` | `:string` | `"plain"` | `plain`, `circle` - The same circle for `icon`, before the label (not in an icon-only button). |
| `circle_tone` | `:string` | `"auto"` | `auto`, `brand`, `white` - The fill of the circles: `auto` follows the variant (a veil of the text colour on a filled button, `sunken` or `panel` on the others), `brand` is the brand gradient (on an `outline` button) and `white` is solid white (on a `brand` one). |
| `justify` | `:string` | `"center"` | `center`, `between` - `between`: in a button wider than its content (`class="w-full"`), the label stays at the start and the trailing icon goes to the far end (with only a leading circle, the label goes). |
| `canvas` | `:boolean` | `false` | The compact toolbar button of the canvas: `size` (`sm`/`lg`) and `appearance` apply, and so does `shape="aurora"`; `color`, `variant` and the other shapes do not. |
| `appearance` | `:string` | `"default"` | `default`, `primary`, `accent`, `soft`, `ghost`, `link`, `danger-soft`, `topbar`, `go` - Look of the `canvas` button: `default` (panel with a border), `primary` (the inverse, black button), `accent` (the Aurora yellow, `highlight`: one per screen), `soft`, `ghost` (no box), `link` (accent text, no box, underlined on hover), `danger-soft`, `topbar` (the 36x36 top bar button) or `go` (the 30px round accent arrow). `topbar` and `go` have a fixed size: `size` is ignored. |
| `part` | `:string` | `"button"` | The `data-part` of the element (`"icon-button"` for the canvas icon buttons). |
| `type` | `:string` | `"button"` | `button`, `submit`, `reset` |
| `disabled` | `:boolean` | `false` |  |
| `loading` | `:boolean` | `false` | Disables the button (no clicks), marks it `aria-busy`, shows a spinner (announced: not `inert`). |
| `auto_loading` | `:boolean` | `true` | A button that fires `phx-click` (or is `type="submit"`) shows a spinner, hides the label and ignores clicks while LiveView waits for the server (`phx-click-loading` / `phx-submit-loading`), without `phx-disable-with`. `false` opts out. Links and buttons without events are unchanged. |
| `pip` | `:boolean` | `false` | The notification dot on the corner. |
| `dot` | `:boolean` | `false` | Same as `pip`: the red (`neg`) dot on the corner of an icon button, with a 2px ring in the background colour. |
| `kbd` | `:string` | `nil` | A shortcut drawn inside the button, after the label (`kbd="K"`), as a small key. |
| `loading_label` | `:string` | `nil` | Read by screen readers for the spinner. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `download`, `target`, `rel`, `replace`, `form`, `name`, `value`.

Slots:

- `<:inner_block>`

## `<.button_group>`

Joins buttons side by side into one segmented control (corners only at the ends).

    <.button_group>
      <.button variant="outline" size="sm">Day</.button>
      <.button variant="soft" size="sm">Month</.button>
    </.button_group>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.insight_button>`

The top bar pill with a count badge (`New AI insights`).

With `href`, `navigate` or `patch` it renders a link (`<.link>`, no `type`) with the same look.
`icon` replaces the count inside the same square box; if `icon` and `count` are both given, `icon`
wins.

    <.insight_button count={3}>New AI insights</.insight_button>
    <.insight_button navigate={~p"/insights"} icon="huge-sparkles">AI suggestions</.insight_button>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `count` | `:any` | `nil` | The number in the square badge. |
| `icon` | `:string` | `nil` | Icon name shown in the badge box instead of the count. Wins over `count`. |
| `type` | `:string` | `"button"` | `button`, `submit`, `reset` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `download`, `target`, `rel`, `replace`, `form`, `name`, `value`.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/button.ex`
- Tests:
  - `test/ledger_ui/api_consistency_test.exs`
  - `test/ledger_ui/components/button_test.exs`
  - `test/ledger_ui/components/card_test.exs`
  - `test/ledger_ui/focus_ring_test.exs`
  - `test/ledger_ui/perf/optin_test.exs`
  - `test/ledger_ui/perf/table_cell_button_spinner_test.exs`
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
