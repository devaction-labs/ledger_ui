---
name: ledger-ui-tag
description: >-
  Working on the Ledger UI component tag (tag, tag_group) in the ledger_ui repo: Tags: clickable badges that represent an attribute, a filter or an action.
disable-model-invocation: true
---

# LedgerUI.Components.Tag

Components: `<.tag>`, `<.tag_group>`. Source: `lib/ledger_ui/components/tag.ex`.

## How it works

Tags: clickable badges that represent an attribute, a filter or an action.

- Source: `lib/ledger_ui/components/tag.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Tag`).
- Hooks: none, nothing to import in JS.

## Use

Tags: clickable badges that represent an attribute, a filter or an action.

    <.tag href="#">Default</.tag>
    <.tag navigate={~p"/tags/elixir"} color="primary" shape="pill">Elixir</.tag>
    <.tag color="info" variant="bordered" shape="pill" phx-click="filter">Info</.tag>
    <.tag variant="soft" active={tag in @selected} phx-click="toggle" phx-value-tag={tag}>{tag}</.tag>

    <.tag_group>
      <.tag color="neutral">Primary</.tag>
      <.tag color="primary">55</.tag>
    </.tag_group>

With `href`, `navigate` or `patch` a tag is a link; otherwise a button. `as="span"` (or
`static`) renders a non-interactive `<span>`. `removable` draws the `x` of a removable tag
(give `on_remove` to make it act). With `canvas` the tag is the canvas tag: an optional
colour `swatch` and a remove button; `size="sm"` (24px, 12.5px, `px-2`), `label`/`value` (a
muted label and an ink value, 500), `dashed` (dashed border) and `tone="acc"` (accent text and
icon) cover the applied-filter tags of a report; it never wraps its line. Styled only with Tailwind utilities (the colour enters as
`--c`/`--c-on`/`--c-soft`/`--c-ink`, see `LedgerUI.Color`).

## `<.tag>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `color` | `:string` | `"neutral"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `light` |
| `variant` | `:string` | `"soft"` | `solid`, `soft`, `bordered`, `outline`, `flat` - `soft` (default), `outline` or `solid`; with a `tone` of the eight the look is the tone's (`soft`: bg/border/text, `outline`: border and text on the panel, `solid`: the solid colour). `bordered` and `flat` keep the `color` look. |
| `tint` | `:string` | `nil` | A CSS colour of its own; overrides `color`. |
| `active` | `:boolean` | `false` | Selected state of a filter chip. |
| `count` | `:integer` | `nil` | A small pill with this number after the label. |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill`, `square` |
| `as` | `:string` | `nil` | `nil`, `span` |
| `static` | `:boolean` | `false` |  |
| `type` | `:string` | `"button"` | `button`, `submit`, `reset` |
| `removable` | `:boolean` | `false` | Draws the `x` of a removable tag. |
| `on_remove` | `:any` | `nil` | An event name or `JS` command for the `x`. |
| `remove_label` | `:string` | `nil` |  |
| `canvas` | `:boolean` | `false` | The canvas `lu-tag` (swatch + remove button). |
| `swatch` | `:string` | `nil` | A CSS colour for the canvas tag's square. |
| `size` | `:string` | `"md"` | `sm`, `md` - Canvas tag: `sm` is 24px. |
| `tone` | `:string` | `"neutral"` | `neutral`, `acc`, `accent`, `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - One of the eight tones (`blue green yellow orange violet cyan red gray`) colours the tag (it wins over `color`). Canvas tag: `neutral` and `acc` (accent text) only. |
| `dot` | `:boolean` | `false` | A 6px dot before the label (a category tag); in the `tone`'s solid colour, or the text colour without a tone. |
| `dot_tone` | `:string` | `nil` | `nil`, `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - With `dot`: the tone of the dot alone, the tag staying neutral (the category tag of the Panelo lists: ink 5.5% fill, ink 85% text, a coloured dot). `tone` colours the whole tag and its dot; `dot_tone` wins for the dot. |
| `dashed` | `:boolean` | `false` | Canvas tag: dashed border. |
| `label` | `:string` | `nil` | Canvas tag: a muted label before the value. |
| `value` | `:string` | `nil` | Canvas tag: the value (ink, 500) after the label. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `download`, `name`, `value`, `disabled`.

Slots:

- `<:inner_block>` - The text (required unless a canvas tag has `label`/`value`).

## `<.tag_group>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/tag.ex`
- Tests:
  - `test/ledger_ui/api_consistency_test.exs`
  - `test/ledger_ui/components/tag_test.exs`
  - `test/ledger_ui/focus_ring_test.exs`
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
