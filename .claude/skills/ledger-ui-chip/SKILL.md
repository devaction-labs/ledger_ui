---
name: ledger-ui-chip
description: >-
  Working on the Ledger UI component chip (chip) in the ledger_ui repo: The chip: a small tag for a quick filter, an applied filter or a selected person.
disable-model-invocation: true
---

# LedgerUI.Components.Chip

Components: `<.chip>`. Source: `lib/ledger_ui/components/chip.ex`.

## How it works

The chip: a small tag for a quick filter, an applied filter or a selected person.

- Source: `lib/ledger_ui/components/chip.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Chip`).
- Hooks: none, nothing to import in JS.

## Use

The chip: a small tag for a quick filter, an applied filter or a selected person.

    <.chip>Hoje</.chip>
    <.chip selected={@pro?} phx-click="toggle" value="pro">Pro</.chip>
    <.chip selected={false} count={12}>Atrasados</.chip>
    <.chip dashed icon="plus">Filtro</.chip>
    <.chip label="Situação: Aprovação" on_remove={JS.hide(to: "#c1")} id="c1" />
    <.chip avatar="Marina Costa" on_remove="remove_person" id="p-1">Marina Costa</.chip>
    <.chip patch={~p"/extract?account=1"} label="Conta 1" />
    <.chip label="Aberta" remove_patch={~p"/tasks"} />

  * a plain chip is a `<span>`; with `selected` (`true`/`false`) it is a toggle button
    (`aria-pressed`, the chosen state is the inverse colour) that flips in the browser unless
    you give it a `phx-click`; `dashed` and `phx-click` make it a button too;
  * with `href`, `navigate` or `patch` it is a link and has no x;
  * `on_remove` (an event name, pushed with `%{"id" => id}` to `target`, or a `JS` command)
    adds the x button; `remove_patch` makes the x a `patch` link instead;
  * `size` is the height: `sm` 24px (chips inside a field), `md` 30px (default), `lg` 32px
    (`<.chip size="lg">`), `xs` 22px; padding, font and icon stay the same.

## `<.chip>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` |  |
| `selected` | `:boolean` | `nil` | `true`/`false` makes the chip a toggle. |
| `dashed` | `:boolean` | `false` |  |
| `tone` | `:string` | `nil` | `nil`, `default`, `acc`, `accent` |
| `size` | `:string` | `"md"` | `xs`, `sm`, `md`, `lg` - Height: 22px, 24px, 30px or 32px. |
| `icon_size` | `:string` | `"default"` | `default`, `15` - `15`: the icon in 15px (default 16px). |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` - `rounded` (8px, default) or `pill` (fully round). |
| `density` | `:string` | `"default"` | `default`, `roomy` - `roomy`: 12px side padding and the count in 13px at 70% opacity in every state (the portal filters). |
| `icon` | `:string` | `nil` |  |
| `count` | `:any` | `nil` |  |
| `avatar` | `:string` | `nil` |  |
| `avatar_color` | `:string` | `nil` |  |
| `avatar_src` | `:string` | `nil` |  |
| `on_remove` | `:any` | `nil` |  |
| `remove_patch` | `:string` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `remove_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `href`, `navigate`, `patch`, `method`, `download`, `value`, `disabled`.

Slots:

- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/chip.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/chip_test.exs`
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
