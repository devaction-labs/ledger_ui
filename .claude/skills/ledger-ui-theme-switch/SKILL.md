---
name: ledger-ui-theme-switch
description: >-
  Working on the Ledger UI component theme_switch (theme_switch, theme_script, theme_toggle) in the ledger_ui repo: The light / dark / system choice.
disable-model-invocation: true
---

# LedgerUI.Components.ThemeSwitch

Components: `<.theme_switch>`, `<.theme_script>`, `<.theme_toggle>`. Source: `lib/ledger_ui/components/theme_switch.ex`.

## How it works

The light / dark / system choice.

- Source: `lib/ledger_ui/components/theme_switch.ex`
- Hooks: `LedgerUI.ThemeSwitch`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ThemeSwitch`).
- Hook `LedgerUI.ThemeSwitch` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

The light / dark / system choice.

    <.theme_switch id="theme" />
    <.theme_switch id="theme" variant="icons" size="sm" />
    <.theme_switch id="theme" variant="switch" />
    <.theme_switch id="theme" system={false} light_label="Claro" dark_label="Escuro" />
    <.theme_switch id="theme" variant="switch" value="dark"><:icon><.icon name="moon" /></:icon></.theme_switch>

`variant` is `"segmented"` (a track with the chosen icon raised), `"icons"` (the same without the
track, round), `"switch"` (a toggle: on is dark) or `"cards"` (a radiogroup of cards, each with a
small preview of the mode: light, dark, and the two halves side by side for system; the preview
carries its own `data-theme`, so it shows the mode right whatever the page is, in the active palette). `size="sm"` is the compact one;
`system={false}` leaves only light and dark.

## What it does

The `LedgerUI.ThemeSwitch` hook (`priv/static/ledger_ui/hooks/theme_switch.js`) reads the stored
choice (`localStorage["theme"]`: `"light"`, `"dark"` or `"system"`), puts the resolved mode on
`<html data-theme="light|dark">` (the choice itself on `data-theme-choice`), keeps `on`,
`aria-checked` and `tabindex` in step, and makes the markup a `radiogroup` of `radio`s (arrow keys
move the choice) or a `switch`. "System" follows `prefers-color-scheme` live. Every switch on the
page listens to the `ledger:theme` window event and follows.

The mode is apart from the palette (`<html data-palette="panelo|ledger|classic|crepusculo">`, chosen with
`theme_picker/1`): every palette has a light and a dark token set, so any mode works with any palette.

Put `<.theme_script />` in the root layout `<head>` so the first paint already has the mode and the palette.

The server renders the light choice (or the one given by `value`); the hook owns the state. The labels travel as
`data-lu-light|dark|system|label` (read by the hook, which turns them into accessible names).

## `<.theme_switch>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `variant` | `:string` | `"segmented"` | `segmented`, `icons`, `switch`, `cards` |
| `size` | `:string` | `"md"` | `md`, `sm` |
| `system` | `:boolean` | `true` |  |
| `labels` | `:boolean` | `false` | `segmented`: the track takes the full width and every choice shows its text (Light, Dark, System) next to the icon. |
| `value` | `:string` | `nil` | `nil`, `light`, `dark`, `system` - The choice drawn on the server when nothing is stored yet (`nil`: light, then the hook decides). It is only the initial state: it does not change the page mode by itself. |
| `light_label` | `:string` | `nil` |  |
| `dark_label` | `:string` | `nil` |  |
| `system_label` | `:string` | `nil` |  |
| `label` | `:string` | `nil` | Names the group (default "Theme") or the switch (default "Dark mode"). |
| `loop` | `:boolean` | `false` | The demo motion: the raised choice (or the thumb) slides on its own. For the showcase. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:icon>` - `variant="switch"`: what sits beside the track (an icon) instead of the `dark_label` text.

## `<.theme_script>`

Inline script for the root layout `<head>`: applies the stored mode (`data-theme`) and palette
(`data-palette`) before the first paint, so there is no flash. It is plain and synchronous on
purpose (it must block rendering).

    <head>
      <.theme_script />
    </head>

With a strict CSP (`script-src 'nonce-...'`) the browser blocks an inline script that has no
nonce, and the page flashes the wrong mode on first paint. Pass the request nonce:

    <.theme_script nonce={assigns[:csp_nonce]} />

renders `<script nonce="...">`. Without `nonce` the output is the same as always. Other
attributes (`rest`) go to the `<script>` as well.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `theme` | `:string` | `nil` | The named palette when the user chose none (`config :ledger_ui, :theme`). |
| `default` | `:string` | `"system"` | `light`, `dark`, `system` - The mode when nothing is stored. |
| `nonce` | `:string` | `nil` | The CSP nonce put on the `<script>` (`script-src 'nonce-...'`). Omitted when `nil`. |

Any other HTML/phx attribute goes to the root element.

## `<.theme_toggle>`

A single button that flips light and dark: a moon in light mode, a sun in dark (both are in the
markup, the `dark:` variant shows the right one). It shares the storage and the `ledger:theme` event with `theme_switch/1`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"theme-toggle"` |  |
| `radius` | `:string` | `"default"` | `default`, `lg` - `lg`: 12px corners. |
| `icon` | `:string` | `"auto"` | `auto`, `moon` - `auto` shows a moon in light mode and a sun in dark; `moon` always shows the moon. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/theme_switch.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/theme_switch_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/theme_switch.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
