---
name: ledger-ui-tool
description: >-
  Working on the Ledger UI component tool (tool, tool_approval) in the ledger_ui repo: A tool call an agent makes (running a command, reading a file), from input to output, as a line of a `LedgerUI.Components.Trace.trace/1`: a plain line while it runs, a step that opens on its output once it has one, red when it fails.
disable-model-invocation: true
---

# LedgerUI.Components.Tool

Components: `<.tool>`, `<.tool_approval>`. Source: `lib/ledger_ui/components/tool.ex`.

## How it works

A tool call an agent makes (running a command, reading a file), from input to output, as a line of a `LedgerUI.Components.Trace.trace/1`: a plain line while it runs, a step that opens on its output once it has one, red when it fails. A call that waits for the user is a `tool_approval/1` card with Deny and Approve.

- Source: `lib/ledger_ui/components/tool.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Tool`).
- Hooks: none, nothing to import in JS.

## Use

A tool call an agent makes (running a command, reading a file), from input to output, as a line
of a `LedgerUI.Components.Trace.trace/1`: a plain line while it runs, a step that opens on its
output once it has one, red when it fails. A call that waits for the user is a
`tool_approval/1` card with Deny and Approve.

    <.trace>
      <.tool id="t1" state="running" subject="pnpm install" />
      <.tool id="t2" state="done" subject="node --version" output="v24.18.0" />
      <.tool id="t3" state="error" subject="pnpm lint" output={@stderr} />
    </.trace>

## States

| `state`   | line                | title (en / pt_BR)                  |
|-----------|---------------------|-------------------------------------|
| `running` | `running` (spinner) | Running ... / Rodando ...           |
| `waiting` | `pending` (faded)   | Waiting to run ... / Aguardando ... |
| `done`    | plain               | Ran ... / Rodou ...                 |
| `error`   | `error` (red)       | Failed to run ... / Falhou ao rodar ... |
| `denied`  | plain               | Denied ... / Negado ...             |

`verbs` overrides them per state (`verbs={%{done: "Read", running: "Reading"}}`) and `title`
replaces the whole title. `subject` is drawn as code.

`variant="panel"` draws the call as a panel (tool icon, title, state badge or spinner) instead
of a line of a trace; `input` / `output` are only shown by the `line` variant.

## `<.tool>`

One tool call, as a line of a `trace/1` (or a panel).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  | Names the output block. |
| `state` | `:string` | `"done"` | `running`, `waiting`, `done`, `error`, `denied` |
| `subject` | `:string` | `nil` | What the tool acted on, drawn as code. |
| `title` | `:string` | `nil` | The whole title, in place of verb and subject. |
| `verbs` | `:map` | `%{}` | Verbs per state (atom keys), over the `locale` ones. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `icon` | `:string` | `"terminal"` |  |
| `description` | `:any` | `nil` |  |
| `input` | `:string` | `nil` |  |
| `output` | `:string` | `nil` |  |
| `open` | `:boolean` | `false` |  |
| `variant` | `:string` | `"line"` | `line`, `panel` |
| `indicator` | `:string` | `"badge"` | `badge`, `ring` - `panel` only: the state badge, or a spinner while `running`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.tool_approval>`

A tool call that waits for the user: the question, the input and Deny / Approve.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `subject` | `:string` | `nil` | What would run, drawn as code in the question. |
| `title` | `:string` | `nil` | The question, in place of "Run `subject`?". |
| `description` | `:string` | `nil` |  |
| `input` | `:string` | `nil` |  |
| `icon` | `:string` | `"terminal"` |  |
| `value` | `:any` | `nil` | Sent with both events. |
| `on_approve` | `:any` | `nil` |  |
| `on_deny` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `approve_label` | `:string` | `nil` |  |
| `deny_label` | `:string` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/tool.ex`
- Tests:
  - `test/ledger_ui/components/tool_test.exs`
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
