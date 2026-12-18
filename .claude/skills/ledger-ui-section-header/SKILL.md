---
name: ledger-ui-section-header
description: >-
  Working on the Ledger UI component section_header (section_header) in the ledger_ui repo: Section header: the title of a block of a page, with its counter, a line of facts and an action.
disable-model-invocation: true
---

# LedgerUI.Components.SectionHeader

Components: `<.section_header>`. Source: `lib/ledger_ui/components/section_header.ex`.

## How it works

Section header: the title of a block of a page, with its counter, a line of facts and an action.

- Source: `lib/ledger_ui/components/section_header.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.SectionHeader`).
- Hooks: none, nothing to import in JS.

## Use

Section header: the title of a block of a page, with its counter, a line of facts and an action.

    <.section_header title="Agenda de hoje" count={2} action_label="Todas as tarefas" navigate={~p"/tasks"} />

    <.section_header title="Pipeline" count={7} action_label="Ver todos" navigate={~p"/deals"}>
      <:meta><b>R$ 171 mil</b> em aberto · <b>R$ 54 mil</b> ganhos</:meta>
    </.section_header>

A row of at least 40px: the title (14/20, weight 500), a `counter/1` (`count`), the `:meta` slot in
13px `text-muted` where every `<b>` is a number in `text-ink` (weight 400), and the action on the right
(32px, 8px of padding, radius 8, 13px `text-muted` with a 14px arrow): a link when `href`, `navigate` or `patch` is given, a button when
only `on_action` is. The `:actions` slot replaces that link with anything (a `button`, a menu).
`level` is the heading level (`h2` by default).

## `<.section_header>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` (required) | `:string` |  |  |
| `level` | `:string` | `"h2"` | `h2`, `h3`, `h4` |
| `count` | `:any` | `nil` | Shown in a `counter/1` after the title. |
| `action_label` | `:string` | `nil` | The text of the action on the right. |
| `href` | `:string` | `nil` | Makes the action a link. |
| `navigate` | `:string` | `nil` |  |
| `patch` | `:string` | `nil` |  |
| `on_action` | `:any` | `nil` | An event name or `JS` command; the action is a button. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - Replaces the action link.
- `<:meta>` - Facts after the counter; `<b>` is a number (`text-ink`).

## Implement / change

- Source: `lib/ledger_ui/components/section_header.ex`
- Tests:
  - `test/ledger_ui/components/section_header_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
