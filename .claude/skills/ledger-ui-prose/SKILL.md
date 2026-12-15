---
name: ledger-ui-prose
description: >-
  Working on the Ledger UI component prose (prose) in the ledger_ui repo: Typography for rendered text you do not control the markup of: a Markdown body, a task description, an article.
disable-model-invocation: true
---

# LedgerUI.Components.Prose

Components: `<.prose>`. Source: `lib/ledger_ui/components/prose.ex`.

## How it works

Typography for rendered text you do not control the markup of: a Markdown body, a task description, an article. The wrapper styles the elements inside it (`h1`-`h4`, `p`, `ul`, `ol`, `blockquote`, `code`, `pre`, `table`, `hr`, `a`, `img`) with theme tokens only (`ink`, `ink-2`, `muted`, `line`, `accent`), so it follows the theme and the palette; no class is needed on the content.

- Source: `lib/ledger_ui/components/prose.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Prose`).
- Hooks: none, nothing to import in JS.

## Use

Typography for rendered text you do not control the markup of: a Markdown body, a task
description, an article. The wrapper styles the elements inside it (`h1`-`h4`, `p`, `ul`, `ol`,
`blockquote`, `code`, `pre`, `table`, `hr`, `a`, `img`) with theme tokens only (`ink`, `ink-2`,
`muted`, `line`, `accent`), so it follows the theme and the palette; no class is needed on the
content.

    <.prose>{raw(@task.description_html)}</.prose>
    <.prose size="lg" tag="article">{raw(@post.body_html)}</.prose>

`size` is the scale: `base` (a 14.5px text in drawers, cards and task bodies) or `lg` (the
article of the blog boards: an 18px text on a 30px line, `h2` of 26px, the quote in the display
font). Escape what you do not trust before it gets here (`raw/1` is yours to call).

## `<.prose>`

The wrapper that styles the HTML inside it (see the module).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `size` | `:string` | `"base"` | `base`, `lg` - The scale: `base` (14.5px text) or `lg` (the 18px article of the blog boards). |
| `tag` | `:string` | `"div"` | `div`, `article`, `section` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/prose.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
