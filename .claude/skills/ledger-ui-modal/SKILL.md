---
name: ledger-ui-modal
description: >-
  Working on the Ledger UI component modal (modal) in the ledger_ui repo: Modal dialog for short tasks and confirmations (`<.modal>`).
disable-model-invocation: true
---

# LedgerUI.Components.Modal

Components: `<.modal>`. Source: `lib/ledger_ui/components/modal.ex`.

## How it works

Modal dialog for short tasks and confirmations (`<.modal>`).

- Source: `lib/ledger_ui/components/modal.ex`
- Hooks: `LedgerUI.Overlay`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Modal`).
- Hook `LedgerUI.Overlay` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Modal dialog for short tasks and confirmations (`<.modal>`).

    <.button phx-click={LedgerUI.open("export")}>Export</.button>

    <.modal id="export" title="Export report" description="October 2026" icon="download" size="sm">
      <p>Choose a format.</p>
      <:footer>
        <.button variant="ghost" phx-click={LedgerUI.close("export")}>Cancel</.button>
        <.button variant="primary">Export</.button>
      </:footer>
    </.modal>

The title is either `title="Export report"` or the `<:title>` slot (markup); the footer is `<:footer>`
or `<:actions>`; `show` is `open` under the name of Phoenix's generated `modal`.

Canvas options (all opt-in, the default is unchanged): `radius="xl"` (20px corners), `avatar="AS"`
(initials in a 40px square before the title, as an alternative to `icon`), `footer_align="between"`
(first child of the footer on the left) and `footer_tone="body"` (no `bg-tray` band, the default).

It opens and closes in the browser (`LedgerUI.open/close/toggle("export")`, no round trip),
from the server (`LedgerUI.open(socket, "export")`) or from the `open` assign. The
`LedgerUI.Overlay` hook (`priv/static/ledger_ui/hooks/overlay.js`) keeps the focus inside, closes on
Esc and on a click on the backdrop (unless `prevent_close`), returns the focus to the trigger and
locks the page's scroll. `on_open` / `on_close` run however it opened or closed; as event names
they push `%{"id" => id}` to the LiveView (or `target`).

The `open` class and `data-state` are sticky (LiveView 1.2 `this.js()` commands, set by the hook and by
`LedgerUI.open/close`): a server patch keeps the browser's state, with no `dom:` option in the LiveSocket.

`inline` renders the dialog in the page flow, always visible and without the hook: a static preview.

## Width

`size` picks a fixed width (`xs` 320 px ... `xl` 960 px, `full`). Two ways to take another:

`size="auto"`: the card is as wide as its content (`w-max`), at least the `sm` width (460 px) and
at most the screen minus the backdrop's margin; it scrolls horizontally only when the content
does not fit the screen. The height is the same as always (`max-h`, the body scrolls vertically).

    <.modal id="items" title="Items" size="auto">
      <.table id="items-table" rows={@items}>...</.table>
    </.modal>

`width`: an integer (px) or a CSS value, through the `--lu-panel-w` variable of the card, always
limited to the screen. It wins over `size`. A string with anything but a CSS value (`;`, `{`, `}`,
quotes, `:`) is ignored. `card_style` is merged with the variable.

    <.modal id="wide" title="Report" width={780}>...</.modal>
    <.modal id="wide" title="Report" width="min(90vw, 900px)">...</.modal>

`size="auto"` and `width` also apply to `layout="page"`.

`layout="page"` is the dialog of the app templates: only while `open`, a dim `lu-overlay` and a
`div.lu-modal` (`header`, `.bd`, `footer`) laid over the closest positioned ancestor, no hook;
the page owns the state and the overlay, Esc and × push `on_close`. The `:header` slot is then
the content before the ×. With `phx-submit` or `phx-change` in the attributes the dialog itself
is a `<form>` (so its controls validate and submit); `phx-target` goes to the form.

## `<.modal>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `layout` | `:string` | `nil` | `nil`, ``, `page` - `page`: the canvas-v2 dialog (a dim overlay + a dialog with `header`, `.bd`, `footer`), shown only while `open` and closed by `on_close` (a LiveView event or `%JS{}`). |
| `open` | `:boolean` | `false` | The server's state; the browser can still open and close it. |
| `show` | `:boolean` | `false` | The same as `open` (the name of Phoenix's generated `modal`); either one opens it. |
| `animation` | `:string` | `"fade"` | `fade`, `scale`, `sheet`, `shift-down`, `shift-up` |
| `size` | `:string` | `"lg"` | `auto`, `full`, `lg`, `md`, `sm`, `xl`, `xs` - `auto`: the card takes the width of its content (at least the `sm` width, at most the screen minus the margin). |
| `width` | `:any` | `nil` | A width: an integer (px) or a CSS value (`"56rem"`, `"min(90vw, 900px)"`), limited to the screen. It wins over `size`. A value with anything but a CSS value is ignored. |
| `placement` | `:string` | `"center"` | `bottom`, `bottom-right`, `center`, `top` - Where the card sits in its backdrop. `bottom-right` pins it to the corner (12px margin), as a composer or a chat window. |
| `origin` | `:string` | `"center"` | `bottom`, `center`, `top` |
| `blur` | `:boolean` | `false` |  |
| `backdrop_blur` | `:string` | `"default"` | `default`, `none` - `none`: the dim overlay of `layout="page"` has no `backdrop-blur` (the default blurs 2px). |
| `title_tag` | `:string` | `"h3"` | `h1`, `h2`, `h3`, `h4`, `h5`, `h6`, `div`, `p` - The element of the dialog title (`h3` by default). |
| `backdrop_class` | `:any` | `nil` |  |
| `prevent_close` | `:boolean` | `false` |  |
| `close_button` | `:boolean` | `true` |  |
| `close_variant` | `:string` | `"plain"` | `plain`, `chip` |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `close_label` | `:string` | `nil` |  |
| `role` | `:string` | `"dialog"` | `dialog`, `alertdialog` |
| `description` | `:string` | `nil` |  |
| `body_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` | Merged into the card. |
| `icon` | `:string` | `nil` | An icon tile before the title (needs `title`). |
| `icon_tone` | `:string` | `"neutral"` | `accent`, `error`, `info`, `lime`, `neutral`, `success`, `violet`, `warning` |
| `icon_style` | `:string` | `"circle"` | `circle`, `tile` - `tile`: the icon in a 40px box with 12px corners and an 18px icon (default: a 36px circle). |
| `surface` | `:string` | `"panel"` | `panel`, `nest`, `tray` - The card's background: `panel` (default: the white card of the Panelo board, with a border and `shadow-popover`), `nest` (the nesting surface) or `tray`. |
| `radius` | `:string` | `"default"` | `default`, `lg`, `xl` - `lg`: 18px corners on the card; `xl`: 20px, the canvas' `--radius-xl` (default 16px; not with `size="full"`). |
| `avatar` | `:string` | `nil` | Initials in a 40px square with 10px corners before the title, as an alternative to `icon` (`icon` wins when both are given). |
| `footer_align` | `:string` | `"end"` | `end`, `between` - `between`: the first child of the footer goes to the left, the others to the right. Default `end`. |
| `footer_tone` | `:string` | `"body"` | `body`, `tray` - `body` (default): the buttons at the right on the card itself. `tray`: the footer on a `bg-tray` band with a top rule. |
| `close_size` | `:string` | `"md"` | `md`, `lg` - `lg`: the × button with 9px corners and an 18px icon (default: `rounded-md` and a 16px icon). |
| `card_style` | `:string` | `nil` | Inline style of the card (overrides the `size` width; merged with the `width` variable). |
| `inline` | `:boolean` | `false` | Static preview: in the page flow, always open, no hook. |
| `portal` | `:any` | `false` | Opt-in: `true` teleports the dialog to `body` (`<.portal>`), a string is the CSS selector of the target. Use it when the modal sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it) or inside a `<form>` (the modal that is a form would nest). Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline`. Default `false`: the HTML is unchanged. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - The footer's buttons; the same as `:footer`.
- `<:desc>` - The description as markup (e.g. a `<code>` in mono) instead of the `description` string; the string wins when both are given.
- `<:footer>` - attrs: `class`, `style`
- `<:header>` - attrs: `variant`, `class`, `style`
- `<:inner_block>`
- `<:title>` - The dialog's title (the `title="..."` attribute, a plain string, does the same); draws the header.

## Implement / change

- Source: `lib/ledger_ui/components/modal.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/modal_test.exs`
  - `test/ledger_ui/components/refinement_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/overlay.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
