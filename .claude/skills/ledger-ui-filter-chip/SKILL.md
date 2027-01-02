---
name: ledger-ui-filter-chip
description: >-
  Working on the Ledger UI component filter_chip (filter_chip) in the ledger_ui repo: A filter chip with its label inside: "Status  Todos ▾".
disable-model-invocation: true
---

# LedgerUI.Components.FilterChip

Components: `<.filter_chip>`. Source: `lib/ledger_ui/components/filter_chip.ex`.

## How it works

A filter chip with its label inside: "Status  Todos ▾". A 32px box with an 8px corner (`rounded-sm`), the label at the left in 13px `muted` and, after it, the control that picks the value (an `<.input>`, a `<.select>`, an `<.autocomplete>`, a `<.date_picker>` or a `<.filter_menu>`) with no frame of its own.

- Source: `lib/ledger_ui/components/filter_chip.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.FilterChip`).
- Hooks: none, nothing to import in JS.

## Use

A filter chip with its label inside: "Status  Todos ▾". A 32px box with an 8px corner (`rounded-sm`), the
label at the left in 13px `muted` and, after it, the control that picks the value (an `<.input>`, a `<.select>`,
an `<.autocomplete>`, a `<.date_picker>` or a `<.filter_menu>`) with no frame of its own.

    <.filter_chip label="Status">
      <.filter_menu id="status-filter" label="Todos" groups={@groups} />
    </.filter_chip>

    <.filter_chip label="Cliente" for="client-q"><.input id="client-q" name="q" placeholder="Buscar" /></.filter_chip>

The chip draws the only border, surface and focus ring (`focus-within`, and `border-neg` when the control
inside is `aria-invalid`). The control is stripped by selectors on its `data-part`
(`input`, `autocomplete-control`, `select-control`, native `select`) or on the trigger of the `filter_menu` (`data-lu-trigger`): height 30px,
no border, no background, no shadow, no horizontal padding, no radius, 13px text. They are `!` utilities, so they
win over the size, variant and state classes of the control, whichever the order of the CSS. The control keeps
its own width (`class="w-40"` on the control, or `class` on the chip to give the box a width).

With a `filter_menu` inside the chip does not shrink (`flex-none`, through `has-[...]`, so it also wins over a
`flex-1` in `class`) and the trigger reads "Todos ⌄": the icon before the value (the funnel, or an `icon`) is
hidden, and one chevron is drawn after it (and after the count). The count of the trigger
(`[data-part=filter-count]`) shows only from 2 chosen values (`Análise, Autorizado  2`): with 1 value the chip
hides it. Pass `show_count="multi"` (or `{false}`) to the `filter_menu` to have the menu itself do it. The counts
of the groups in the open panel stay.

The root is `data-part="filter-field"` (`filter-chip` is the item of `filter_chips/1`) and the label
`filter-field-label`.

It is not `filter_chips/1` (plural): that one is the row of toggle chips that narrows a list (a label, an owner),
each one a button; this one is a field with a label, one chip per filter, and the value lives in its control.

`for` is the `id` of the control: the label becomes a `<label for>` (a click on it focuses the control); without it
the label is a `<span>`. The root is a `role="group"` named by the label.

## `<.filter_chip>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  | The text inside the chip, at the left, 13px `muted`. |
| `for` | `:string` | `nil` | The `id` of the control: the label becomes a `<label for>`. |
| `class` | `:any` | `nil` | Layout (a width, `flex-1`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - The control: `<.input>`, `<.select>`, `<.autocomplete>`, `<.date_picker>` or `<.filter_menu>`.

## Implement / change

- Source: `lib/ledger_ui/components/filter_chip.ex`
- Tests:
  - `test/ledger_ui/components/filter_chip_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
