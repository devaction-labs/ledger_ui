---
name: ledger-ui-alert
description: >-
  Working on the Ledger UI component alert (alert) in the ledger_ui repo: Persistent inline notice with colour, variant, shape, accent stripe, actions and a close button.
disable-model-invocation: true
---

# LedgerUI.Components.Alert

Components: `<.alert>`. Source: `lib/ledger_ui/components/alert.ex`.

## How it works

Persistent inline notice with colour, variant, shape, accent stripe, actions and a close button. Styled only with Tailwind utilities (the colour enters as `--c`/`--c-on`/`--c-soft`/`--c-ink`, see `LedgerUI.Color`).

- Source: `lib/ledger_ui/components/alert.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Alert`).
- Hooks: none, nothing to import in JS.

## Use

Persistent inline notice with colour, variant, shape, accent stripe, actions and a close button.
Styled only with Tailwind utilities (the colour enters as `--c`/`--c-on`/`--c-soft`/`--c-ink`, see
`LedgerUI.Color`).

    <.alert color="warning" variant="soft" title="Certificate expires in 12 days"
            description="Renew it to keep issuing.">
      <:icon><.icon name="alert" /></:icon>
      <:action><.button color="warning" variant="soft" size="xs">Renew</.button></:action>
    </.alert>

    <.alert id="saved" color="success" dismissible on_dismiss="hide_notice">Changes saved.</.alert>

`layout="banner"` makes it a full-width strip (no radius, `border-b` only):

    <.alert layout="banner" color="warning" variant="soft">Maintenance tonight at 22:00.</.alert>

`variant="canvas"` (the default) is the white panel with `color="neutral"` and is tinted by the
tone with any other colour (`bg-(--c-soft)`, a 28% border, 30% for primary and warning, icon in
the tone, title in ink), as the board's `.lu-alert.pos/.neg/.warn/.info/.acc`. `color="dark"` is
the inverted box (`bg-(--c) text-(--c-on)`, readable in both themes). The midone skin is unchanged.

`loop` plays the canvas loop of the alert entering (`mo-alin`, CSS only).

`title` is the bold line and `description` the line under it; any other content goes in the
inner block (a `<b>` inside it is bold too). With a `title` or `description` the inner block is
rendered inside the text column, below them and across its whole width (a long text, a list or
a row of buttons), in the same quiet ink as the description on the tinted variants. Without
them the inner block is the alert's text itself. Controls go in `:action`, on the right. The close button hides the alert in the browser (no
round trip) and, with `on_dismiss`, tells the server (`%{"id" => id}`). `dismiss_alert/1` does the
same for a button placed by hand: `<button phx-click={dismiss_alert()}>Later</button>`.

## `<.alert>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `color` | `:string` | `"neutral"` | `nil`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `dark`, `warn-2`, `ghost` |
| `variant` | `:string` | `"canvas"` | `nil`, `canvas`, `solid`, `outline`, `soft`, `bordered`, `ghost` |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill`, `canvas` - `canvas` is the `.lu-alert` of the canvas: 14px corners (`rounded` is 16px, the default). |
| `size` | `:string` | `"md"` | `md`, `sm` - `sm` is the one-line strip (drawers): 12.5px text, `py-2 px-3`, 12px corners, centered icon. The `banner` layout ignores it. |
| `layout` | `:string` | `"box"` | `box`, `banner` - `banner` is a full-width strip: no radius, only a bottom border (`shape` is ignored). Put it at the top of a page or a card. |
| `accent` | `:any` | `nil` | `nil`, ``, `true`, `top`, `left`, `right` - The colored stripe: `top` (or just `accent`), `left`, `right`. |
| `description` | `:string` | `nil` | The line under the title (`title="..."`). |
| `title_tag` | `:string` | `"b"` | `b`, `strong`, `span`, `div`, `p`, `h2`, `h3`, `h4` - The element of the title line (`b`; any other one is semibold too). |
| `body_tag` | `:string` | `"div"` | `div`, `span`, `p` - The element that wraps the body (the default slot) next to a title or description. |
| `dismissible` | `:boolean` | `false` |  |
| `on_dismiss` | `:any` | `nil` | Event name or `%JS{}` run when the alert is closed. |
| `target` | `:any` | `nil` | `phx-target` of `on_dismiss`. |
| `close_label` | `:string` | `nil` |  |
| `open` | `:boolean` | `true` |  |
| `loop` | `:boolean` | `false` | The canvas loop (`mo-alin`): the alert slides in, stays, leaves, forever (demos). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - Controls after the content.
- `<:icon>` - attrs: `boxed` - Icon before the content.
- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/alert.ex`
- Tests:
  - `test/ledger_ui/components/alert_test.exs`
  - `test/ledger_ui/components/board_gaps_test.exs`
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
