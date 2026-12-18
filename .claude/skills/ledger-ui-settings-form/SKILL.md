---
name: ledger-ui-settings-form
description: >-
  Working on the Ledger UI component settings_form (settings_form) in the ledger_ui repo: Settings form: a settings page in one card, as rows of a label on the left and its control on the right.
disable-model-invocation: true
---

# LedgerUI.Components.SettingsForm

Components: `<.settings_form>`. Source: `lib/ledger_ui/components/settings_form.ex`.

## How it works

Settings form: a settings page in one card, as rows of a label on the left and its control on the right.

- Source: `lib/ledger_ui/components/settings_form.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.SettingsForm`).
- Hooks: none, nothing to import in JS.

## Use

Settings form: a settings page in one card, as rows of a label on the left and its control on the right.

    <.settings_form title="Aparência" on_cancel="cancel" phx-submit="save">
      <:row label="Logo da empresa" help="Atualize o logo da empresa.">
        <.button variant="outline" size="sm">Substituir logo</.button>
      </:row>
      <:row label="Sidebar transparente" help="Deixa a sidebar do desktop transparente.">
        <.switch name="transparent" checked />
      </:row>
    </.settings_form>

A `<form>` in a card (`bg-panel`, 18px corner, `border-line-strong`, 24px of padding): the title
(20px, weight 600) with an optional `:actions` slot beside it, then the rows. A row is a grid of
300px for the label (weight 500, the `help` under it in 13px `text-muted`) and the rest for the
control (`:row` is a slot with `label` and `help` attributes, its body is the control), a 22px
padding and a `border-line` divider. Under 768px the row is one column.

The footer is "Cancel" and "Save changes" (right-aligned, `sm` buttons; the second submits the form).
`on_cancel` is the event or `JS` command of Cancel; without it the Cancel button is not drawn.
The `:footer` slot replaces both buttons, and `footer={false}` removes the footer.

Use it with `brand_swatches/1`, `theme_cards/1`, `switch/1` and `select/1` as the controls.

## `<.settings_form>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` |  |
| `footer` | `:boolean` | `true` | `false` draws no footer at all. |
| `cancel_label` | `:string` | `nil` |  |
| `save_label` | `:string` | `nil` |  |
| `on_cancel` | `:any` | `nil` | Event name or `%JS{}` of the Cancel button. |
| `target` | `:any` | `nil` | `phx-target` of `on_cancel`. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element, including `action`, `method`, `novalidate`.

Slots:

- `<:actions>` - Beside the title (a ghost icon button).
- `<:footer_actions>` - Replaces the Cancel and Save buttons.
- `<:row>` (required) - attrs: `label` (required), `help`, `class`

## Implement / change

- Source: `lib/ledger_ui/components/settings_form.ex`
- Tests:
  - `test/ledger_ui/components/settings_form_test.exs`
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
