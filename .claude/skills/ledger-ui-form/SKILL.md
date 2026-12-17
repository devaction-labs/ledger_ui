---
name: ledger-ui-form
description: >-
  Working on the Ledger UI component form (label, error, help_text, field) in the ledger_ui repo: The pieces Ledger UI's forms are made of: a caption (`label/1`), a help line (`help_text/1`), an error line (`error/1`) and the `field/1` wrapper that puts them around any control.
disable-model-invocation: true
---

# LedgerUI.Components.Form

Components: `<.label>`, `<.error>`, `<.help_text>`, `<.field>`. Source: `lib/ledger_ui/components/form.ex`.

## How it works

The pieces Ledger UI's forms are made of: a caption (`label/1`), a help line (`help_text/1`), an error line (`error/1`) and the `field/1` wrapper that puts them around any control.

- Source: `lib/ledger_ui/components/form.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Form`).
- Hooks: none, nothing to import in JS.

## Use

The pieces Ledger UI's forms are made of: a caption (`label/1`), a help line (`help_text/1`),
an error line (`error/1`) and the `field/1` wrapper that puts them around any control.

    <.label for="email">Email</.label>
    <.help_text>We never share it.</.help_text>
    <.error>can't be blank</.error>

    <.field label="Country" help="Where you live" errors={@form[:country].errors}>
      <select>…</select>
    </.field>

`input/1`, `textarea/1`, `otp_input/1`, `phone_input/1` and the groups already render their own
field, so `field/1` is for the controls Ledger UI does not draw (a native `<select>`, a
third-party widget).

## Translating errors

The errors a `field` brings (`{msg, opts}`) are shown with `%{key}` interpolated. To translate
them (Gettext...), set `config :ledger_ui, :error_translator, {Mod, :fun}`: `Mod.fun({msg, opts})`
returns the text. Strings given by hand in `errors={[...]}` are never translated.

## `<.label>`

A caption for the control with the id `for`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `for` | `:string` | `nil` |  |
| `size` | `:string` | `nil` | `nil`, ``, `default`, `canvas` - `canvas`: 12.5px, weight 500, `ink-2` (the canvas' `.lu-label`). Default: 13px `ink`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.error>`

A validation message in the small red text. It has `role="alert"`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.help_text>`

The small line under a control. `state="success"` paints it green (with a check-circle icon)
and `state="error"` red.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `state` | `:string` | `nil` | `nil`, ``, `success`, `error` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.field>`

Wraps a control with its caption, help line and errors.

With `as="label"` (default) the whole block is a `<label>`, so a click on the caption focuses
the control. When there are errors they replace the help line.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` | Takes the errors from a form field. |
| `id` | `:string` | `nil` | The id of the control, for the caption's `for`. |
| `label` | `:string` | `nil` |  |
| `label_class` | `:any` | `nil` |  |
| `label_hint` | `:string` | `nil` |  |
| `optional` | `:boolean` | `false` | Adds "(opcional)" to the caption. |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `state` | `:string` | `nil` | `nil`, ``, `success`, `error` |
| `as` | `:string` | `"label"` | `label`, `div` |
| `layout` | `:string` | `"stacked"` | `stacked`, `inline` |
| `required` | `:boolean` | `false` | Adds the red asterisk to the caption. |
| `label_size` | `:string` | `nil` | `nil`, ``, `default`, `canvas` - `canvas`: the caption in 12.5px, weight 500, `ink-2` (the canvas' `.lu-label`). |
| `hint_align` | `:string` | `"end"` | `end`, `inline` - Where `label_hint` goes: `end` (default, pushed to the right) or `inline` (muted, right after the caption; with `required`: "Name * obrigatorio"). |
| `label_id` | `:string` | `nil` | Id of the caption (for `aria-labelledby`). |
| `msg_id` | `:string` | `nil` | Id of the first help/error line (`aria-describedby`). |
| `class` | `:any` | `nil` |  |
| `bare` | `:boolean` | `false` | With nothing to show around the control (no caption, help, errors) render it alone. |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:aside>` - At the right of the help/error line (a character counter).
- `<:below>` - Between the control and the help line (strength bars).
- `<:inner_block>` (required)
- `<:label_aside>` - At the right of the caption (a "Forgot?" link): the caption and this sit in one row.

## Implement / change

- Source: `lib/ledger_ui/components/form.ex`
- Tests:
  - `test/ledger_ui/components/form_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
