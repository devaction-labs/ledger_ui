---
name: ledger-ui-activity-feed
description: >-
  Working on the Ledger UI component activity_feed (activity_feed, activity_item) in the ledger_ui repo: Activity feed: who did what, when, with the quote or the tags that go with it.
disable-model-invocation: true
---

# LedgerUI.Components.ActivityFeed

Components: `<.activity_feed>`, `<.activity_item>`. Source: `lib/ledger_ui/components/activity_feed.ex`.

## How it works

Activity feed: who did what, when, with the quote or the tags that go with it.

- Source: `lib/ledger_ui/components/activity_feed.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ActivityFeed`).
- Hooks: none, nothing to import in JS.

## Use

Activity feed: who did what, when, with the quote or the tags that go with it.

    <.activity_feed>
      <.activity_item avatar_name="Fernando Pinto" time="12 min">
        <b>Fernando Pinto</b> comentou em <b>Revisão do pipeline Q4</b>
        <:quote>Subi os números reais do Q3.</:quote>
      </.activity_item>
      <.activity_item avatar_name="Carlos André" time="1 h">
        <b>Carlos André</b> moveu <b>Igreja Campo Limpo · SGE</b> para Proposta
        <:tags>
          <.tag canvas size="sm">Proposta</.tag>
          <.tag canvas size="sm">R$ 24.000</.tag>
        </:tags>
      </.activity_item>
    </.activity_feed>

`activity_feed/1` is the `<ul>` (named by `label`, default "Recent activity"); `activity_item/1` is a
`<li>` with the avatar (28px: `avatar_name`/`avatar_src` or the `:avatar` slot) and the text in 12.5/18
`text-muted`, where every `<b>` (the names) is weight 500 in `text-ink`. `time` is written after the text
as " · time". `:quote` is a `bg-tray/60` box (10px corner, an inner 1px ring `line-strong/50`, 13/20 `text-ink`) and
`:tags` a wrapping row of tags. Items are 10px apart, split by a `border-line` divider
(`divider={false}` on the last one). Put a `composer/1` above it for the box that starts a post.
It takes `phx-update="stream"` as `data_list/1` does.

## `<.activity_feed>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` | `:string` | `nil` | Accessible name; default from `LedgerUI.I18n`. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.activity_item>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `avatar_name` | `:string` | `nil` |  |
| `avatar_src` | `:string` | `nil` |  |
| `time` | `:string` | `nil` | When, written after the text ("12 min", "ontem"). |
| `divider` | `:boolean` | `true` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:avatar>` - Replaces `avatar_name` / `avatar_src`.
- `<:inner_block>` (required) - The sentence; a `<b>` is a name or an object.
- `<:quote>` - A quoted comment.
- `<:tags>` - Tags under the sentence.

## Implement / change

- Source: `lib/ledger_ui/components/activity_feed.ex`
- Tests:
  - `test/ledger_ui/components/activity_feed_test.exs`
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
