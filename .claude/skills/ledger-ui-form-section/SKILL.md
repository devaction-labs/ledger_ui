---
name: ledger-ui-form-section
description: >-
  Working on the Ledger UI component form_section (form_section) in the ledger_ui repo: A group of fields under a small title, laid out in a grid.
disable-model-invocation: true
---

# LedgerUI.Components.FormSection

Components: `<.form_section>`. Source: `lib/ledger_ui/components/form_section.ex`.

## How it works

A group of fields under a small title, laid out in a grid.

- Source: `lib/ledger_ui/components/form_section.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.FormSection`).
- Hooks: none, nothing to import in JS.

## Use

A group of fields under a small title, laid out in a grid.

    <.form_section title="Contato">
      <.input field={@form[:email]} label="E-mail" />
      <.input field={@form[:phone]} label="Telefone" />
    </.form_section>

    <.form_section title="Endereco" description="Usado na NF-e" layout="aside" columns={3}>
      <.input field={@form[:zip]} label="CEP" />
    </.form_section>

`stacked` (default) puts the title over the fields and closes the section with a line
(`divider={false}` drops it); `aside` puts the title and description in a column at the left.
The fields go in `columns` columns (two by default). The `:action` slot sits at the right of a
stacked title.

`title_style="label"` (opt-in) is the canvas' `np-fsec`: the title becomes a label (13px, upper case,
`.07em` tracking, muted, weight 500) and the section has a 12px gap, `py-4` and the `border-b`
(the first section of a list has `pt-1`). The default look is unchanged.

    <.form_section title="Contato" title_style="label">...</.form_section>

## `<.form_section>`

Renders a form section; the inner block is its fields.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` (required) | `:string` |  |  |
| `description` | `:string` | `nil` |  |
| `layout` | `:string` | `"stacked"` | `stacked`, `aside` |
| `variant` | `:string` | `nil` | `nil`, `stacked`, `aside` - The same as `layout`; it wins when given. |
| `columns` | `:integer` | `2` | `1`, `2`, `3` |
| `divider` | `:boolean` | `nil` | On by default for `stacked`, off for `aside`. |
| `title_style` | `:string` | `nil` | `nil`, ``, `default`, `label` - `label`: the canvas' `np-fsec` (title as a 13px upper-case muted label, gap 12, `py-4`, first section `pt-1`). Default: unchanged. |
| `id` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - At the right of a stacked title (a link, a toggle).
- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/form_section.ex`
- Tests:
  - `test/ledger_ui/components/form_section_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
