---
name: ledger-ui-switch
description: >-
  Working on the Ledger UI component switch (switch) in the ledger_ui repo: A switch: a checkbox drawn as a track and thumb, for an effect that is immediate.
disable-model-invocation: true
---

# LedgerUI.Components.Switch

Components: `<.switch>`. Source: `lib/ledger_ui/components/switch.ex`.

## How it works

A switch: a checkbox drawn as a track and thumb, for an effect that is immediate.

- Source: `lib/ledger_ui/components/switch.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Switch`).
- Hooks: none, nothing to import in JS.

## Use

A switch: a checkbox drawn as a track and thumb, for an effect that is immediate.

    <.switch name="notify" label="Notifications" color="primary" />
    <.switch field={@form[:public]} label="Public" variant="outline" color="success" filled />
    <.switch name="dense" size="sm" shape="pill" thumb_inset={4} checked />
    <.switch name="email" label="Email" label_position="left" wrapper_class="w-full justify-between" />

With a `name` (or `field`) the switch holds a real, visually hidden checkbox (so the form,
the keyboard and `phx-change` work) and, like `checkbox/1`, sends `unchecked_value` through a
hidden input when off. The checkbox carries `role="switch"` and the track follows its `:checked`
state (`peer-checked:`), so it flips in the browser with no round trip and no JS; the label has no role.
Without a name there is no checkbox: a `<button type="button" role="switch">` is the switch and the
click target, and `aria-checked` flips with `Phoenix.LiveView.JS`.

`shape` is `squircle` (the default look) or `pill`. `thumb_inset` (2..6 px) puts the thumb away
from the edge: the higher, the smaller it is; left `nil` it is 3px. Extra
HTML attributes go to the `<input>` (or to the button when there is no name).

## `<.switch>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `checked` | `:boolean` | `nil` |  |
| `checked_value` | `:string` | `"true"` |  |
| `unchecked_value` | `:string` | `"false"` |  |
| `hidden_input` | `:boolean` | `true` |  |
| `color` | `:string` | `"primary"` | `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `variant` | `:string` | `"basic"` | `basic`, `outline` |
| `filled` | `:boolean` | `false` |  |
| `shape` | `:string` | `"squircle"` | `pill`, `squircle` |
| `size` | `:string` | `"md"` | `sm`, `md`, `slim`, `lg` - Track size: `sm` 28x16, `md` 32x18 (default), `slim` 36x20 (round, 2px inset: the 16px knob of the canvas) and `lg` 46x28. |
| `knob` | `:string` | `"white"` | `white`, `panel` - `panel`: the knob takes the panel colour (with a softer shadow), so it shows on the light track of `color="neutral"` in the dark theme. Solid variant only. |
| `thumb_inset` | `:integer` | `nil` | `nil`, `2`, `3`, `4`, `5`, `6` |
| `label` | `:string` | `nil` |  |
| `label_position` | `:string` | `"right"` | `right`, `left` |
| `label_class` | `:any` | `nil` |  |
| `description` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `disabled` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | Demo animation (CSS only): the switch turns on and off by itself. |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `form`, `required`.

Slots:

- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/switch.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/card_test.exs`
  - `test/ledger_ui/components/switch_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
