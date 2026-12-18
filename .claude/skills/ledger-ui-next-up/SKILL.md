---
name: ledger-ui-next-up
description: >-
  Working on the Ledger UI component next_up (next_up) in the ledger_ui repo: Next up: the card that lists what comes next on the calendar of a person.
disable-model-invocation: true
---

# LedgerUI.Components.NextUp

Components: `<.next_up>`. Source: `lib/ledger_ui/components/next_up.ex`.

## How it works

Next up: the card that lists what comes next on the calendar of a person.

- Source: `lib/ledger_ui/components/next_up.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.NextUp`).
- Hooks: none, nothing to import in JS.

## Use

Next up: the card that lists what comes next on the calendar of a person.

    <.next_up items={[
      %{title: "Demo do sprint 22", meta: "Hoje · 15:00", tag: "em 2 h", tone: "blue"},
      %{title: "Crítica de design com a Signetum", meta: "Qui 12 nov · 10:30"},
      %{title: "Standup", meta: "Dias úteis · 9:30", icon: "clock"}
    ]} />

A card (14px corner, 16px padding, `line-strong` border, no shadow) with the title ("Up next" /
"A seguir", `title` replaces it) and one row per item: a 32px box with an icon (`icon`, the
calendar by default), the item `:title` in 500, the `:meta` line in `text-muted` 12.5px and, at the
end, an optional `:tag` (a `tag/1` in the item `:tone`, blue by default). An item may carry
`:href` or `:navigate` to turn the row into a link; without those keys the row is a plain list item.

## `<.next_up>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` | The heading; default from `LedgerUI.I18n`. |
| `items` (required) | `:list` |  | Maps with `:title` and optionally `:meta`, `:tag`, `:tone`, `:icon`, `:href`, `:navigate`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/next_up.ex`
- Tests:
  - `test/ledger_ui/components/next_up_test.exs`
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
