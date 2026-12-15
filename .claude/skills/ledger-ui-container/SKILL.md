---
name: ledger-ui-container
description: >-
  Working on the Ledger UI component container (container_fixed, container_fluid, container) in the ledger_ui repo: Page containers: `container_fixed/1` centers its content up to the `xl` breakpoint (1280px), `container_fluid/1` fills the width.
disable-model-invocation: true
---

# LedgerUI.Components.Container

Components: `<.container_fixed>`, `<.container_fluid>`, `<.container>`. Source: `lib/ledger_ui/components/container.ex`.

## How it works

Page containers: `container_fixed/1` centers its content up to the `xl` breakpoint (1280px), `container_fluid/1` fills the width. Both keep a 24px gutter.

- Source: `lib/ledger_ui/components/container.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Container`).
- Hooks: none, nothing to import in JS.

## Use

Page containers: `container_fixed/1` centers its content up to the `xl` breakpoint (1280px),
`container_fluid/1` fills the width. Both keep a 24px gutter.

    <.container_fixed>
      <h1>Title</h1>
    </.container_fixed>

The sizing is plain utilities (width 100%, a 24px gutter, `max-w-*` and `mx-auto` for the fixed
one), so a `class` or a `style` of the caller only adds layout to it.

## Preview

`preview` draws the canvas diagram of a container instead of a real one: a hatched bar with
the accent span that shows the width of a `size` (`sm` 640px, `md` 768px, `lg` 1024px, `xl` 1280px,
`2xl` 1536px, `prose` 68ch, `full` 100%). `label` and `width` override the text and the span width;
the slot is ignored. For the documentation and the showcase only.

    <.container_fixed preview size="lg" class="flex-1" />

## `<.container_fixed>`

A centered container, as wide as the `xl` breakpoint at most.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `preview` | `:boolean` | `false` | The canvas diagram of a container. |
| `size` | `:string` | `nil` | `nil`, `2xl`, `full`, `lg`, `md`, `prose`, `sm`, `xl` - With `preview`: the size drawn. |
| `label` | `:string` | `nil` | With `preview`: the text of the bar. |
| `width` | `:string` | `nil` | With `preview`: the width of the bar. |
| `loop` | `:boolean` | `false` | With `preview`: the span breathes between narrow and wide (`--w` is the wide end). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## `<.container_fluid>`

A container as wide as its parent.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `preview` | `:boolean` | `false` | The canvas diagram of a container. |
| `size` | `:string` | `nil` | `nil`, `2xl`, `full`, `lg`, `md`, `prose`, `sm`, `xl` - With `preview`: the size drawn. |
| `label` | `:string` | `nil` | With `preview`: the text of the bar. |
| `width` | `:string` | `nil` | With `preview`: the width of the bar. |
| `loop` | `:boolean` | `false` | With `preview`: the span breathes between narrow and wide (`--w` is the wide end). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## `<.container>`

A centered container with a gutter, sized by `size`.

    <.container size="lg">...</.container>
    <.container size="prose" class="py-10">...</.container>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `size` | `:string` | `nil` | `nil`, `full`, `2xl`, `lg`, `md`, `prose`, `sm`, `xl` - The widest the content gets: `sm` 640px, `md` 768px, `lg` 1024px, `xl` 1280px, `2xl` 1536px, `prose` 68ch, `full` the parent's width. Without it, as `container_fixed/1`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/container.ex`
- Tests:
  - `test/ledger_ui/components/container_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
