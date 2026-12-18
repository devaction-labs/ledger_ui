---
name: ledger-ui-workspace-switcher
description: >-
  Working on the Ledger UI component workspace_switcher (workspace_switcher) in the ledger_ui repo: Workspace switcher: the head of a sidebar card, the black logo of the workspace, its name, the up-down chevron and the avatar of the person.
disable-model-invocation: true
---

# LedgerUI.Components.WorkspaceSwitcher

Components: `<.workspace_switcher>`. Source: `lib/ledger_ui/components/workspace_switcher.ex`.

## How it works

Workspace switcher: the head of a sidebar card, the black logo of the workspace, its name, the up-down chevron and the avatar of the person.

- Source: `lib/ledger_ui/components/workspace_switcher.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.WorkspaceSwitcher`).
- Hooks: none, nothing to import in JS.

## Use

Workspace switcher: the head of a sidebar card, the black logo of the workspace, its name, the up-down chevron and the avatar of the person.

    <.workspace_switcher name="DevAction" initials="AN" phx-click={JS.toggle(to: "#workspaces")} />

    <.workspace_switcher name="Northstar" icon="rocket" aria-expanded="false" />

A full-width button (`aria-haspopup="menu"`) of 14px, weight 600: a 24px logo (radius 7, `bg-inverse` with
`text-on-inverse`, an icon of 12px: `icon`, or the `:logo` slot), the `name`, a 14px `updown` in `text-muted`
and, at the end, the avatar (20px, radius 5, tone blue, 9px/600): `initials`, or the `:avatar` slot. The menu
it opens is the app's (a `dropdown/1` or a `popover/1`); the component only draws the trigger.

It is the mark of `sidebar format="card"`: the sidebar draws it itself (`variant="card"`, from its `brand`), or you
put your own in the `:brand_mark` slot. `variant="card"` is the one of the Panelo sidebar head: a 22px logo, the name
in 14.5px and a `chevron-down` (`chevron` changes or, with `nil`, removes it), no padding of its own (the head
has it) and filling the room the collapse button leaves.

## `<.workspace_switcher>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` (required) | `:string` |  |  |
| `icon` | `:string` | `"layers"` | The icon of the logo tile. |
| `initials` | `:string` | `nil` | Shown in the avatar at the end; none without it and without `:avatar`. |
| `variant` | `:string` | `"default"` | `default`, `card` - `card`: the head of `sidebar format="card"` (22px logo, 14.5px name, no padding). |
| `chevron` | `:any` | `:auto` | The icon after the name (default `updown`, `chevron-down` in `card`); `nil` draws none. |
| `label` | `:string` | `nil` | Accessible name of the button (default: the name and "Switch workspace"). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `aria-expanded`, `aria-controls`, `disabled`.

Slots:

- `<:avatar>` - Replaces the initials chip.
- `<:logo>` - Replaces the logo icon.

## Implement / change

- Source: `lib/ledger_ui/components/workspace_switcher.ex`
- Tests:
  - `test/ledger_ui/components/workspace_switcher_test.exs`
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
