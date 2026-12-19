---
name: ledger-ui-illustration
description: >-
  Working on the Ledger UI component illustration (illustration, empty_box, summit, scene) in the ledger_ui repo: Light illustrations for empty states and result screens, drawn with the theme tokens (or inline SVG), so the package needs no static images.
disable-model-invocation: true
---

# LedgerUI.Components.Illustration

Components: `<.illustration>`, `<.empty_box>`, `<.summit>`, `<.scene>`. Source: `lib/ledger_ui/components/illustration.ex`.

## How it works

Light illustrations for empty states and result screens, drawn with the theme tokens (or inline SVG), so the package needs no static images. The sketch and the girl with the box are styled only with Tailwind utilities.

- Source: `lib/ledger_ui/components/illustration.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Illustration`).
- Hooks: none, nothing to import in JS.

## Use

Light illustrations for empty states and result screens, drawn with the theme tokens (or
inline SVG), so the package needs no static images. The sketch and the girl with the box are
styled only with Tailwind utilities.

    <.illustration name="empty" />
    <.illustration name="success" />
    <.empty_box class="h-28" />
    <.summit class="h-48 w-full" />
    <.scene name="voyage" />

  * `illustration/1`: a small card sketch with a round icon badge, in five states:
    `empty`, `success`, `error`, `search` and `offline`. `empty-inbox` is accepted for
    `empty`. `tone` and `icon` override the preset.
  * `empty_box/1`: a girl with a box, for an empty area.
  * `summit/1`: the landscape of `hero_card` and `auth_art` (`svg[data-part=summit]`), cropped to fill its box.
  * `scene/1`: portrait scenes (`voyage`, `lighthouse`, `balloons`, `aurora`, viewBox 300x500) for the
    picture half of `auth_split`, and the landscape `secure` scene (viewBox 400x300) of
    `auth_split variant="panel"`: a statement card, a shield with a padlock, a seal and a "2 etapas" block.
    See `scene/1`.

An illustration always comes with a title and a sentence; never alone.

## `<.illustration>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` | `:string` | `"empty"` | `empty`, `empty-inbox`, `error`, `offline`, `search`, `success` |
| `tone` | `:string` | `nil` | `nil`, `primary`, `neutral`, `success`, `error`, `info`, `warning` - Overrides the preset's colour. |
| `color` | `:string` | `nil` | `nil`, `primary`, `neutral`, `success`, `error`, `info`, `warning` - The same as `tone`; `tone` wins when both are given. |
| `icon` | `:string` | `nil` | Overrides the preset's icon. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.empty_box>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `"h-36"` | Sets the size; the width follows the height. |
| `label` | `:string` | `nil` | The accessible name; default: the locale's "Empty". |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.summit>`

The summit landscape of the design: sky, sun, stars, three ridges and a dotted trail, painted with
the `--lu-hero-*` tokens (light, dark and `crepusculo`, defined by the theme: no host class needed).
It fills its box, cropping the sides (give it a size: `class="size-full"`). The groups keep the
short names `sun`, `sun-c`, `st`, `m1`..`m3` and `ln` as hooks for animations. Decorative: `aria-hidden`. This is the only drawing of it: `hero_summit/1` and `auth_art/1` render it.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"hs"` | Prefix of the SVG's gradient ids (`hs-sky`...); give each summit on a page its own. |
| `tone` | `:string` | `"teal"` | Kept for compatibility and ignored: the palette follows the theme (`--lu-hero-*`); free-form, not an enum. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.scene>`

A drawn scene, only inline SVG. `voyage`, `lighthouse`, `balloons` and `aurora` are portrait pictures
with fixed colours (viewBox `0 0 300 500`).

`secure` is the scene of `auth_split variant="panel"` (viewBox `0 0 400 300`, so size it with a class such
as `h-[300px] w-[400px]`): a statement card (masked balance and three rows), a shield in an accent gradient
with a padlock, a green seal with a check, a dashed orbit with two dots and a "2 etapas" block with six
dots. It is painted only with `color-mix` of the theme tokens (no hex), so it follows the theme (light,
dark, palette), and it loops a 7s cycle written in the generated CSS (`lu-scene-secure-*` keyframes): a
scan band runs down the card, the padlock closes, the seal pops and the six dots appear one by one. With
`prefers-reduced-motion` everything stays still in the final state (padlock closed, no scan band, orbit
dots hidden). Give each `secure` on a page its own `id`.

    <.scene name="secure" id="login-scene" class="h-[300px] w-[400px]" />

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  | `voyage`, `lighthouse`, `balloons`, `aurora`, `secure` |
| `position` | `:string` | `"xMidYMid"` | Where the crop holds (`preserveAspectRatio`): `xMidYMax` keeps the bottom, `xMinYMid` the left. |
| `label` | `:string` | `""` | Read by screen readers; leave empty for decoration. |
| `class` | `:any` | `"h-full w-full"` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/illustration.ex`
- Tests:
  - `test/ledger_ui/components/illustration_test.exs`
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
