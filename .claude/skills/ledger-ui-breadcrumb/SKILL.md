---
name: ledger-ui-breadcrumb
description: >-
  Working on the Ledger UI component breadcrumb (breadcrumb) in the ledger_ui repo: The trail of pages above the current one; the last `:item` is the current page.
disable-model-invocation: true
---

# LedgerUI.Components.Breadcrumb

Components: `<.breadcrumb>`. Source: `lib/ledger_ui/components/breadcrumb.ex`.

## How it works

The trail of pages above the current one; the last `:item` is the current page.

- Source: `lib/ledger_ui/components/breadcrumb.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Breadcrumb`).
- Hooks: none, nothing to import in JS.

## Use

The trail of pages above the current one; the last `:item` is the current page.

    <.breadcrumb>
      <:item navigate={~p"/customers"}>Customers</:item>
      <:item>Casa das Tintas</:item>
    </.breadcrumb>

An item with `href`, `navigate` or `patch` is a link; one with `phx-click` is a link-looking
button; the others are plain text. `nil`/`false` destinations count as absent. Any other attr
of the item (`phx-target`, `phx-value-*`, `id`, `data-*`, `aria-*`) goes to the link.

`max_items` collapses a long trail: it keeps the first step and the last `max_items - 2`, and
the ones in between become a "…" button opening a `dropdown/1` (id `"#{id}-more"`).

The last step is rendered with `aria-current="page"`; the "…" trigger is a `role="button"`
with `aria-label`, `aria-haspopup`, `aria-expanded` and `aria-controls` (from `dropdown/1`).

`variant` is `canvas` (compact, the current step on a sunken chip, links get a hover chip),
`plain` or `bordered` (every step in a bordered box, no separator). The default is `nil`, the
plain trail, which `plain` repeats. The `:separator` slot replaces the default `/`.

Styled only with Tailwind utilities; every part carries `data-part` (`breadcrumb`,
`breadcrumb-link`, `breadcrumb-current`, `breadcrumb-text`, `breadcrumb-separator`,
`breadcrumb-more`).

Additions to the README: the item attr `icon` (an icon drawn before the step, outside the
link) and `style` (on the current step, or on a span wrapping a link and its separator, for
staggered animations).

## `<.breadcrumb>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `nil` | `nil`, `canvas`, `plain`, `bordered` |
| `label` | `:string` | `nil` |  |
| `max_items` | `:integer` | `nil` |  |
| `loop` | `:boolean` | `false` | The canvas demo animation: the steps come in one after the other, 0.5s apart, every 6s (each step takes a `--dl` delay). |
| `more_label` | `:string` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:item>` (required) - attrs: `href`, `navigate`, `patch`, `class`, `icon`, `style`, `title`, `id`, `phx-click`, `phx-target`, `phx-value-id`
- `<:separator>`

## Implement / change

- Source: `lib/ledger_ui/components/breadcrumb.ex`
- Tests:
  - `test/ledger_ui/components/breadcrumb_test.exs`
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
