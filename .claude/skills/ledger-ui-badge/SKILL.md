---
name: ledger-ui-badge
description: >-
  Working on the Ledger UI component badge (badge, count, delta) in the ledger_ui repo: Badges: `color` x `variant` x `size` x `shape`, with a dot, an icon or a remove button.
disable-model-invocation: true
---

# LedgerUI.Components.Badge

Components: `<.badge>`, `<.count>`, `<.delta>`. Source: `lib/ledger_ui/components/badge.ex`.

## How it works

Badges: `color` x `variant` x `size` x `shape`, with a dot, an icon or a remove button. Styled only with Tailwind utilities (the colour enters as `--c`/`--c-on`/`--c-soft`/`--c-ink`, see `LedgerUI.Color`).

- Source: `lib/ledger_ui/components/badge.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Badge`).
- Hooks: none, nothing to import in JS.

## Use

Badges: `color` x `variant` x `size` x `shape`, with a dot, an icon or a remove button. Styled only
with Tailwind utilities (the colour enters as `--c`/`--c-on`/`--c-soft`/`--c-ink`, see
`LedgerUI.Color`).

    <.badge>Default</.badge>
    <.badge color="success" shape="pill">Paid</.badge>
    <.badge color="primary" variant="outline" icon="huge-sparkles">3 new</.badge>
    <.badge color="primary" variant="soft" dot>Online</.badge>
    <.badge on_remove={JS.hide()}>Filter</.badge>

With `canvas` the badge is the compact canvas badge (tinted by `color`: `primary`, `success`,
`error`, `warning`, `info`, `lime`; `variant` `solid`/`outline`; `size` `sm`/`lg`), which is what tables
and KPI rows use.

## `<.badge>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `color` | `:string` | `"neutral"` | `current`, `dark`, `error`, `info`, `light`, `lime`, `mono`, `neutral`, `primary`, `secondary`, `success`, `warning`, `white`, `warn-2`, `ghost` - `warn-2` (yellow) and `ghost` (ink on the panel) are the extra colours of the Midone skin; outside it they are a plain tint. |
| `variant` | `:string` | `"soft"` | `bordered`, `flat`, `ghost`, `glow`, `outline`, `soft`, `solid` - With `data-palette="midone"`: `solid` = filled, `outline`, `soft` = flat, `ghost` = text; the others keep their look. |
| `tone` | `:string` | `nil` | `nil`, `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - One of the eight tones (`blue green yellow orange violet cyan red gray`): wins over `color`, and `variant` picks `soft` (default, bg/border/text of the tone), `outline` or `solid`. The older names (`pos`, `neg`, `warn`, `info`...) are the `color`s. |
| `size` | `:string` | `"md"` | `lg`, `md`, `sm`, `xl`, `xs` |
| `shape` | `:string` | `"rounded"` | `pill`, `rounded`, `square` - `rounded` is 8px; `pill` only on request. |
| `icon` | `:string` | `nil` | An icon name before the content. |
| `dot` | `:any` | `false` | A dot before the content; with a `tone` it is the tone's solid colour. `"live"` pulses. |
| `canvas` | `:boolean` | `false` | The compact canvas badge. |
| `on_remove` | `:any` | `nil` | An event name or a `JS` command: adds a remove button after the content. |
| `id` | `:string` | `nil` |  |
| `target` | `:any` | `nil` | The `phx-target` of `on_remove` when it is an event. |
| `remove_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.count>`

The little counter box (18px, rounded 5px) for unread items and pending work.

    <.count>23</.count>
    <.count tone="warning">8</.count>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `tone` | `:string` | `"error"` | `error`, `info`, `primary`, `success`, `warning` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.delta>`

A variation with its arrow: `up` or `down`, green or red by meaning.

    <.delta trend="up">8.8%</.delta>
    <.delta trend="up" tone="error">0.4 pts</.delta>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `trend` | `:string` | `"up"` | `up`, `down` |
| `tone` | `:string` | `nil` | `nil`, `error`, `neutral`, `success` - The colour: `success` (green), `error` (red) or `neutral`. Defaults to green for `up` and red for `down`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/badge.ex`
- Tests:
  - `test/ledger_ui/components/badge_test.exs`
  - `test/ledger_ui/skill_test.exs`
  - `test/ledger_ui/wrap_test.exs`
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
