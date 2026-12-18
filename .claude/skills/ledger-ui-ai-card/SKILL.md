---
name: ledger-ui-ai-card
description: >-
  Working on the Ledger UI component ai_card (ai_card) in the ledger_ui repo: AI card: a short answer of the assistant about a record (a summary of the company, the next step of a deal), with the actions that go with it.
disable-model-invocation: true
---

# LedgerUI.Components.AiCard

Components: `<.ai_card>`. Source: `lib/ledger_ui/components/ai_card.ex`.

## How it works

AI card: a short answer of the assistant about a record (a summary of the company, the next step of a deal), with the actions that go with it. Not the conversation: that is `ai_chat/1`.

- Source: `lib/ledger_ui/components/ai_card.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.AiCard`).
- Hooks: none, nothing to import in JS.

## Use

AI card: a short answer of the assistant about a record (a summary of the company, the next step of a
deal), with the actions that go with it. Not the conversation: that is `ai_chat/1`.

    <.ai_card title="Resumo da conta">
      A Signetum fechou o plano Enterprise em 2 dez. O próximo passo é o kickoff de onboarding.
      <:actions>
        <.button variant="outline" size="sm">Copiar</.button>
        <.button variant="ghost" size="sm">Gerar de novo</.button>
      </:actions>
    </.ai_card>

A card with a 14px corner, a `line-strong` border and 16px of padding. The header is a 24px box with
the `sparkles` icon in the `violet` tone, the title (14/500, default "AI summary" from
`LedgerUI.I18n`) and the optional `:meta` at the end (a time, "há 2 min"). The text is 13.5/20
`text-ink-2`; `:actions` is a row under it. `loading` writes the text as busy (`aria-busy`).

## `<.ai_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` | Default from `LedgerUI.I18n`. |
| `loading` | `:boolean` | `false` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - A row of buttons under the text.
- `<:inner_block>` (required) - The text of the answer.
- `<:meta>` - At the end of the header.

## Implement / change

- Source: `lib/ledger_ui/components/ai_card.ex`
- Tests:
  - `test/ledger_ui/components/ai_card_test.exs`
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
