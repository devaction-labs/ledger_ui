---
name: ledger-ui-banner
description: >-
  Working on the Ledger UI component banner (banner) in the ledger_ui repo: Banner: a notice card at the top of a page that announces something new and offers one action.
disable-model-invocation: true
---

# LedgerUI.Components.Banner

Components: `<.banner>`. Source: `lib/ledger_ui/components/banner.ex`.

## How it works

Banner: a notice card at the top of a page that announces something new and offers one action.

- Source: `lib/ledger_ui/components/banner.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Banner`).
- Hooks: none, nothing to import in JS.

## Use

Banner: a notice card at the top of a page that announces something new and offers one action.

    <.banner id="assistant-banner" dismissible>
      <b>Assistente</b> responde sobre pipeline e contatos. Tente
      <:example>“Quais negociações travaram esta semana?”</:example>
      <:action><.button size="sm">Perguntar</.button></:action>
    </.banner>

A 48px card with a 14px corner, a `line-strong/70` ring (no border, so the card stays 48px) and 8px of padding: the "Novo" chip (24px,
radius 8, 11.5px / 500, the violet tone, with the `icon`), the text (`text-muted`, a `<b>` is `text-ink` weight 500), an optional
`:example` in a neutral chip (24px, radius 8, ink at 5%, 12.5px), the `:action` slot (a `button size="sm"`, 32px, with a `kbd` of 18x18 and radius 5 if it has a shortcut) on the right
and the ghost close button. `badge={nil}` hides the chip, `icon={nil}` the icon.

`dismissible` draws the close button: it runs `on_dismiss` (an event name or a `JS` command) or, with
only an `id`, hides the banner in the browser (`JS.hide`). Saving that the person closed it is the
app's job (a cookie, a column).

It is a page notice, not the connection state (`connection_banner/1`) nor the "viewing as" bar
(`impersonation_banner/1`), and not an inline `alert/1`.

## `<.banner>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` | Required by the browser-only dismissal. |
| `badge` | `:any` | `:default` | The text of the chip; `nil` hides it. |
| `icon` | `:any` | `"sparkles"` | The icon of the chip; `nil` for none. |
| `dismissible` | `:boolean` | `false` |  |
| `on_dismiss` | `:any` | `nil` | Event name or `%JS{}` run by the close button. |
| `target` | `:any` | `nil` | `phx-target` of `on_dismiss`. |
| `close_label` | `:string` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - The action, on the right.
- `<:example>` - A sample of what to type or click, in a neutral chip.
- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/banner.ex`
- Tests:
  - `test/ledger_ui/components/banner_test.exs`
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
