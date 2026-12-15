---
name: ledger-ui-trace
description: >-
  Working on the Ledger UI component trace (trace, trace_line, trace_step) in the ledger_ui repo: What an agent did, one line per step: an icon, a title that truncates, an optional description (a count, a duration, a diff) and a status.
disable-model-invocation: true
---

# LedgerUI.Components.Trace

Components: `<.trace>`, `<.trace_line>`, `<.trace_step>`. Source: `lib/ledger_ui/components/trace.ex`.

## How it works

What an agent did, one line per step: an icon, a title that truncates, an optional description (a count, a duration, a diff) and a status. A step can open to show its output, link somewhere, or group the steps under it.

- Source: `lib/ledger_ui/components/trace.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Trace`).
- Hooks: none, nothing to import in JS.

## Use

What an agent did, one line per step: an icon, a title that truncates, an optional description
(a count, a duration, a diff) and a status. A step can open to show its output, link somewhere,
or group the steps under it.

    <.trace>
      <.trace_line icon="brain" title="Thought for 5s" />
      <.trace_line icon="terminal" description="0.4s">Ran <code>pnpm --version</code></.trace_line>
      <.trace_step icon="terminal" title="Ran node --version" open>
        <pre>v24.18.0</pre>
      </.trace_step>
      <.trace_line icon="terminal" status="error">Failed to run <code>pnpm install</code></.trace_line>
    </.trace>

`trace_line/1` also draws a timing waterfall: pass `bar` (`%{start: 18, width: 30, color:
"var(--lu-accent-400)", delay: "0.6s"}`, percentages of the total), `duration` (at the end) and
`depth` (indent) to show spans.

`trace_step/1` is a native `<details>`: the line is its summary and the block shows under it.

## `<.trace>`

The list of steps.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `spans` | `:list` | `[]` | Lines as data, before the inner block: maps with `:title` (or `:name`) and optionally `:icon`, `:description`, `:status`, `:duration`, `:depth` and the bar (`:start`, `:width`, `:color`, `:delay`, percentages of the total). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## `<.trace_line>`

One step: icon, title, description and status; a link with `href`, `navigate` or `patch`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `icon` | `:string` | `nil` | A `huge-*` icon name. |
| `title` | `:string` | `nil` | The title; or pass it as the block. |
| `description` | `:any` | `nil` | Secondary text after the title: a count, a duration, a diff. |
| `status` | `:string` | `nil` | `nil`, ``, `running`, `error`, `pending` |
| `end_icon` | `:string` | `nil` |  |
| `href` | `:string` | `nil` |  |
| `navigate` | `:string` | `nil` |  |
| `patch` | `:string` | `nil` |  |
| `depth` | `:integer` | `0` | Indent level (18px each). |
| `bar` | `:map` | `nil` | `%{start, width, color, delay}`: a span bar (percentages). |
| `duration` | `:string` | `nil` | Text at the end of the row (a time). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `target`, `rel`, `download`.

Slots:

- `<:inner_block>`

## `<.trace_step>`

A step that opens: the line is the summary and the block shows under it.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `icon` | `:string` | `nil` |  |
| `title` | `:string` | `nil` |  |
| `description` | `:any` | `nil` |  |
| `status` | `:string` | `nil` | `nil`, ``, `running`, `error`, `pending` |
| `open` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)
- `<:summary>` - The title with markup, in place of `title`.

## Implement / change

- Source: `lib/ledger_ui/components/trace.ex`
- Tests:
  - `test/ledger_ui/components/trace_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
