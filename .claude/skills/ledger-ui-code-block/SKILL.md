---
name: ledger-ui-code-block
description: >-
  Working on the Ledger UI component code_block (code_block) in the ledger_ui repo: Code, terminal output, logs and diffs in a dark card (the same dark palette in every theme), styled only with Tailwind utilities: an optional header with a title and a copy button, line numbers, wrapping, added, removed and highlighted lines, and a small size for tool output inside a `LedgerUI.Components.Trace.trace/1`.
disable-model-invocation: true
---

# LedgerUI.Components.CodeBlock

Components: `<.code_block>`. Source: `lib/ledger_ui/components/code_block.ex`.

## How it works

Code, terminal output, logs and diffs in a dark card (the same dark palette in every theme), styled only with Tailwind utilities: an optional header with a title and a copy button, line numbers, wrapping, added, removed and highlighted lines, and a small size for tool output inside a `LedgerUI.Components.Trace.trace/1`.

- Source: `lib/ledger_ui/components/code_block.ex`
- Hooks: `LedgerUI.CodeBlock`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.CodeBlock`).
- Hook `LedgerUI.CodeBlock` is heavy, not in `"ledger_ui/core"`: `import CodeBlock from "ledger_ui/hooks/code_block"` and register `"LedgerUI.CodeBlock": CodeBlock` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

Code, terminal output, logs and diffs in a dark card (the same dark palette in every theme),
styled only with Tailwind utilities: an optional header with a title and a copy button, line
numbers, wrapping, added, removed and highlighted lines, and a small size for tool output inside
a `LedgerUI.Components.Trace.trace/1`.

    <.code_block id="install" title="Terminal" icon="terminal" code={@output} line_numbers wrap />

`code` is a string split into lines. `lines` is a list instead, each a string or a map with
`:text` (or `:html`, already safe HTML) and `:variant` (`"added"`, `"removed"`, `"highlighted"`):

    <.code_block id="diff" title="mix.exs" lines={[
      "defp deps do",
      %{text: ~s(  {:phoenix, "~> 1.7"},), variant: "removed"},
      %{text: ~s(  {:phoenix, "~> 1.8"},), variant: "added"},
      "end"
    ]} />

## Syntax highlighting

`language` (`"elixir"`, `"js"`) highlights the text of each line on the server, one colour
utility per token (keyword, string/atom, comment, function/module, number); see `highlight/2`. No client library is involved. Without `language` the text is
only escaped. The block (`:inner_block`) can also hold your own safe HTML, drawn as is.

## Copy

`copy` adds a button (hook `LedgerUI.CodeBlock`, file `priv/static/ledger_ui/hooks/code_block.js`)
that copies the code without line numbers. It needs the `id`.

## `<.code_block>`

Renders the code block.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `code` | `:string` | `nil` | The code, split into lines. |
| `lines` | `:list` | `nil` | Strings or maps with `:text` (or `:html`) and `:variant` (added, removed, highlighted). |
| `language` | `:string` | `nil` | Highlights each line server-side: `elixir`, `js`. |
| `highlight` | `:list` | `[]` | Line numbers drawn highlighted. |
| `title` | `:string` | `nil` |  |
| `icon` | `:string` | `nil` |  |
| `copy` | `:boolean` | `false` |  |
| `copy_label` | `:string` | `nil` |  |
| `copy_text` | `:string` | `nil` | What the copy button copies; the code itself when `nil`. |
| `line_numbers` | `:boolean` | `false` |  |
| `start_line` | `:integer` | `1` |  |
| `wrap` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | The canvas loop: the lines appear one after the other (0.35s apart) and fade out, forever. |
| `max_height` | `:integer` | `nil` |  |
| `size` | `:string` | `"default"` | `default`, `sm` |
| `variant` | `:string` | `"default"` | `default`, `destructive` |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - Buttons next to the copy button, in the header.
- `<:footer>` - A row under the code.
- `<:inner_block>` - Code as safe HTML (highlighted), drawn as is.

## Implement / change

- Source: `lib/ledger_ui/components/code_block.ex`
- Tests:
  - `test/ledger_ui/components/code_block_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/code_block.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
