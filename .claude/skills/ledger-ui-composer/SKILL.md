---
name: ledger-ui-composer
description: >-
  Working on the Ledger UI component composer (composer) in the ledger_ui repo: Composer: the one-line field that starts a post in a feed, with the avatar of who writes.
disable-model-invocation: true
---

# LedgerUI.Components.Composer

Components: `<.composer>`. Source: `lib/ledger_ui/components/composer.ex`.

## How it works

Composer: the one-line field that starts a post in a feed, with the avatar of who writes.

- Source: `lib/ledger_ui/components/composer.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Composer`).
- Hooks: none, nothing to import in JS.

## Use

Composer: the one-line field that starts a post in a feed, with the avatar of who writes.

    <.composer name="update" avatar_name="Alex Nogueira" on_submit="post" />

    <.composer name="update" value={@draft} on_change="draft" on_submit="post">
      <:avatar><.avatar name={@current_user.name} size="22" /></:avatar>
      <:actions><.button size="sm">Publicar</.button></:actions>
    </.composer>

A `<form>` of 44px with a 12px corner and a `border-line-strong` border (the border turns to the
focus ring while the field has the focus): the avatar (22px; `avatar_name`/`avatar_src` or the
`:avatar` slot), a text input with the placeholder "Publicar uma atualização…" (`LedgerUI.I18n`;
`placeholder` replaces it) and the `:actions` slot. `on_submit` / `on_change` are the form events
(`phx-submit` / `phx-change`), `target` their `phx-target`; the other `phx-*` of the input
(`phx-keydown`, `phx-debounce`) go through `rest`.

Not the `ai_composer/1`: that one asks the assistant (context chips, attachments, microphone, send,
stop while an answer streams) and has a multi-line field. The `composer/1` publishes a short update
to people, in one line, like the box at the top of "Atividade recente".

## `<.composer>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `name` | `:string` | `"update"` | Name of the input. |
| `value` | `:string` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `placeholder` | `:string` | `nil` |  |
| `label` | `:string` | `nil` | Accessible name of the input; default from `LedgerUI.I18n`. |
| `avatar_name` | `:string` | `nil` | Name of the avatar on the left. |
| `avatar_src` | `:string` | `nil` |  |
| `on_submit` | `:any` | `nil` | Event name or `%JS{}` of `phx-submit`. |
| `on_change` | `:any` | `nil` | Event name or `%JS{}` of `phx-change`. |
| `target` | `:any` | `nil` | `phx-target` of the form events. |
| `disabled` | `:boolean` | `false` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - After the input (a publish button).
- `<:avatar>` - Replaces `avatar_name` / `avatar_src`.

## Implement / change

- Source: `lib/ledger_ui/components/composer.ex`
- Tests:
  - `test/ledger_ui/components/composer_test.exs`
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
