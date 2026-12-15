---
name: ledger-ui-hero-card
description: >-
  Working on the Ledger UI component hero_card (hero_card, hero_summit) in the ledger_ui repo: The hero card: the welcome or the insight at the top of a page.
disable-model-invocation: true
---

# LedgerUI.Components.HeroCard

Components: `<.hero_card>`, `<.hero_summit>`. Source: `lib/ledger_ui/components/hero_card.ex`.

## How it works

The hero card: the welcome or the insight at the top of a page. The text on the left (an eyebrow (mono, 11.5px, upper-case) with an optional ink icon, the title, the description, a goal meter or a list of steps, and the actions) and a landscape on the right that fades into the card.

- Source: `lib/ledger_ui/components/hero_card.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.HeroCard`).
- Hooks: none, nothing to import in JS.

## Use

The hero card: the welcome or the insight at the top of a page. The text on the left (an
eyebrow (mono, 11.5px, upper-case) with an optional ink icon, the title, the description, a goal meter or a
list of steps, and the actions) and a landscape on the right that fades into the card.

    <.hero_card eyebrow="Bem-vindo de volta" title="Metas do trimestre" description="Alinhe a equipe.">
      <:actions>
        <.button color="mono" size="lg"><.icon name="plus" />Novo pedido</.button>
      </:actions>
    </.hero_card>

    <.hero_card
      eyebrow="Bom dia, Alex"
      title="Novembro está 12% acima de outubro"
      meta="Meta de novembro"
      meta_value="R$ 184 mil de R$ 250 mil"
      meter={74}
      animated
    />

    <.hero_card
      eyebrow="Configuração"
      title="Falta pouco para emitir sua primeira NF-e"
      picture="none"
      steps={[
        %{label: "Empresa", state: "done"},
        %{label: "Série e numeração", state: "current"},
        %{label: "Teste"}
      ]}
    />

The picture on the right is the summit landscape (`picture="summit"`, drawn with the `--lu-hero-*`
tokens, so it follows the theme), an `<img>` (`src`), the `:art` slot (your own SVG) or nothing
(`picture="none"`). `size="lg"` makes the card taller; `variant="panel"` puts it on the panel color
instead of the soft gray (with a 1px `border-line` and `shadow-xs`, like a card) and `variant="ai"` is the soft card with the violet eyebrow (suggestions
from the assistant). `animated` adds the canvas loop: the text rises, the landscape breathes and
the meter fills (`lu-hero-*` keyframes). Styled only with Tailwind utilities.

`hero_summit/1` is the landscape on its own, for other surfaces. Give each one on the page its
own `id` (the gradient ids derive from it).

## `<.hero_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `eyebrow` | `:string` | `nil` | The small mono caps line above the title. |
| `title` (required) | `:string` |  |  |
| `description` | `:string` | `nil` |  |
| `src` | `:string` | `nil` | The picture on the right (replaces the landscape). |
| `alt` | `:string` | `""` |  |
| `position` | `:string` | `"center"` | The crop of the picture: any CSS `object-position` (free-form). |
| `picture` | `:string` | `"summit"` | `summit`, `none` - The picture when there is no `src` nor `:art` slot. |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` - `sm` is the compact card of the portal (radius 20, no minimum height, 24px title, the text at most 60% wide). |
| `layout` | `:string` | `"default"` | `default`, `split` - `split`: the picture takes 46% of the card and the text 62% (description up to 50ch, title up to 26ch). |
| `icon_tone` | `:string` | `"ink"` | `ink`, `accent` - The color of the `:icon` before the eyebrow (the `ai` variant stays violet). |
| `variant` | `:string` | `"soft"` | `soft`, `panel`, `ai` |
| `heading` | `:string` | `"h2"` | `h1`, `h2`, `h3` |
| `meta` | `:string` | `nil` | The label of the goal line (needs `meta_value`). |
| `meta_value` | `:string` | `nil` | The figures of the goal line, already formatted. |
| `meter` | `:integer` | `nil` | Goal progress, 0 to 100: draws the bar under `meta`. |
| `steps` | `:list` | `[]` | Chips of a checklist: `%{label: "Empresa", state: "done" \| "current" \| "todo"}`. |
| `animated` | `:boolean` | `false` | The canvas loop (`mo-hero`). |
| `id` | `:string` | `nil` | Names the card (`aria-labelledby`) and prefixes the art. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:art>` - The picture as markup (an SVG), instead of `src`.
- `<:dots>` - A row (carousel dots) under the actions, 8px below them.
- `<:icon>` - An icon before the eyebrow.
- `<:inner_block>` - Under the description: a note, a form, anything of your own.

## `<.hero_summit>`

The landscape of `hero_card/1`: a thin delegate to `LedgerUI.Components.Illustration.summit/1`
(`svg.lu-summit` painted with the `--hero-*` tokens). Decorative: `aria-hidden`.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"hs"` | Prefix of the gradient ids (`hs-sky`...): one per summit on a page. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/hero_card.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/hero_card_test.exs`
  - `test/ledger_ui/components/illustration_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
