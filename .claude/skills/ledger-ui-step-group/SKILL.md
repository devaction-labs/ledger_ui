---
name: ledger-ui-step-group
description: >-
  Working on the Ledger UI component step_group (step_group, step_group_line) in the ledger_ui repo: A framed card for processes in steps (a build, a deploy, issuing an invoice, an import).
disable-model-invocation: true
---

# LedgerUI.Components.StepGroup

Components: `<.step_group>`, `<.step_group_line>`. Source: `lib/ledger_ui/components/step_group.ex`.

## How it works

A framed card for processes in steps (a build, a deploy, issuing an invoice, an import).

- Source: `lib/ledger_ui/components/step_group.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.StepGroup`).
- Hooks: none, nothing to import in JS.

## Use

A framed card for processes in steps (a build, a deploy, issuing an invoice, an import).

    <.step_group id="deploy" title="Deploy logs" status={:running} duration="1m 04s">
      <:step title="Preparing environment" status={:ok} result="12s" />
      <:step title="Updating the stack" status={:running} result="Running…" open>
        <.step_group_line n={1} at="09:41:02" tone="dim">Connecting</.step_group_line>
        <.step_group_line n={2} at="09:41:04" tone="err">Rejected</.step_group_line>
      </:step>
      <:step title="Routing traffic" status={:waiting} result="Waiting" />
    </.step_group>

`status` is one of `:ok`, `:running`, `:waiting`, `:failed`, `:skipped` and `:canceled`.

The content of a `:step` is its log (`step_group_line/1` lines). A step with a log is a
`<button>` that opens and closes the log; a step without one is a plain row. Without a
`title` the card is just the list of steps (no header, nothing to collapse).

Collapsing the card and opening a log happen in the browser (`Phoenix.LiveView.JS`), with no
round trip; `collapsed` and `open` set where the state starts. `loop` plays the canvas loop
(`mo-stg`): the rows fade in one after the other (each row's own `--dl` delay, e.g.
`style="--dl:0.7s"`), forever. Styled only with Tailwind utilities.

## `<.step_group>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` | Required with a `title` (the collapse button needs it). |
| `title` | `:string` | `nil` |  |
| `status` | `:atom` | `:waiting` | `:ok`, `:running`, `:waiting`, `:failed`, `:skipped`, `:canceled` |
| `duration` | `:string` | `nil` |  |
| `collapsed` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | The canvas loop (`mo-stg`): the rows fade in one by one. |
| `steps` | `:list` | `[]` | The steps as data, instead of `<:step>` slots: maps with `:title` and optionally `:status`, `:result`, `:id`. (No log: use the slots for that.) |
| `current` | `:integer` | `nil` | With `steps`: the position (from 1) of the step in progress; the ones before it are `:ok`, the ones after `:waiting` (unless a step has its own `:status`). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:step>` - attrs: `title`, `status`, `result`, `open`, `id`, `class`, `style` - One step; its content is its log.

## `<.step_group_line>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `n` (required) | `:integer` |  | The line number. |
| `at` | `:string` | `nil` | The time of the line. |
| `tone` | `:string` | `nil` | `nil`, `dim`, `err`, `error`, `ok`, `success` |

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/step_group.ex`
- Tests:
  - `test/ledger_ui/components/step_group_test.exs`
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
