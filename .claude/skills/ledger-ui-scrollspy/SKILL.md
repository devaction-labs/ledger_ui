---
name: ledger-ui-scrollspy
description: >-
  Working on the Ledger UI component scrollspy (scrollspy) in the ledger_ui repo: A list of links to the sections of the page that marks the section in view.
disable-model-invocation: true
---

# LedgerUI.Components.Scrollspy

Components: `<.scrollspy>`. Source: `lib/ledger_ui/components/scrollspy.ex`.

## How it works

A list of links to the sections of the page that marks the section in view.

- Source: `lib/ledger_ui/components/scrollspy.ex`
- Hooks: `LedgerUI.Scrollspy`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Scrollspy`).
- Hook `LedgerUI.Scrollspy` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A list of links to the sections of the page that marks the section in view.

    <.scrollspy id="settings-nav" offset={96}>
      <:item href="#profile">Profile</:item>
      <:item href="#security">Security</:item>
    </.scrollspy>

The hook `LedgerUI.Scrollspy` (`priv/static/ledger_ui/hooks/scrollspy.js`) watches the elements
the links point at and moves `aria-current="true"` to the link of the
section at the top of the view (`offset` pixels from the top, 120 by default). A click scrolls
to the section smoothly (instantly with `prefers-reduced-motion`). The marked link turns `ink`
and a 2px bar on the left edge slides to it: the hook writes `--spy-y` and `--spy-h` (the
link's offset and height) on the nav and the bar follows them.

The server renders `aria-current="true"` on an item given `active` (the initial
state); the hook only updates it as the page scrolls.

The root is a `<nav>`; wrap it in a grid yourself. `label: nil` omits the `aria-label`.
`demo` is the animated mock (the marker walks over the links by itself: stagger them with
`style="--dl:2s"`), which does not need the hook. Styled only with Tailwind utilities; the parts are
`data-part="scrollspy"` and `"scrollspy-link"`.

## `<.scrollspy>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `label` | `:any` | `:default` |  |
| `offset` | `:integer` | `120` |  |
| `target` | `:string` | `nil` | A selector (`"#doc"`) of the element that scrolls the sections, when it is not the page. |
| `demo` | `:boolean` | `false` | The animated mock: the marker walks over the links, no hook needed. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:item>` (required) - attrs: `href`, `active`, `class`, `style`, `id`

## Implement / change

- Source: `lib/ledger_ui/components/scrollspy.ex`
- Tests:
  - `test/ledger_ui/components/scrollspy_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/scrollspy.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
