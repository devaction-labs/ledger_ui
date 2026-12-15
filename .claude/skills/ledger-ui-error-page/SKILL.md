---
name: ledger-ui-error-page
description: >-
  Working on the Ledger UI component error_page (error_page, error_state, error_links) in the ledger_ui repo: The canvas's error screens (styled only with Tailwind utilities): the whole page an `ErrorHTML` renders (`error_page/1`), the error inside the app (`error_state/1`) and the list of links under the actions (`error_links/1`).
disable-model-invocation: true
---

# LedgerUI.Components.ErrorPage

Components: `<.error_page>`, `<.error_state>`, `<.error_links>`. Source: `lib/ledger_ui/components/error_page.ex`.

## How it works

The canvas's error screens (styled only with Tailwind utilities): the whole page an `ErrorHTML` renders (`error_page/1`), the error inside the app (`error_state/1`) and the list of links under the actions (`error_links/1`).

- Source: `lib/ledger_ui/components/error_page.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.ErrorPage`).
- Hooks: none, nothing to import in JS.

## Use

The canvas's error screens (styled only with Tailwind utilities): the whole page an `ErrorHTML` renders (`error_page/1`), the error
inside the app (`error_state/1`) and the list of links under the actions (`error_links/1`).

    <.error_page code={404} request_id={@request_id}>
      <:brand><b>Acme</b></:brand>
      <:status href="https://status.acme.com">All systems operational</:status>
      <:actions><.button navigate="/" size="lg">Back home</.button></:actions>
      <.error_links title="Maybe you were looking for">
        <:link navigate="/orders" icon="receipt" description="Every order">Orders</:link>
      </.error_links>
      <:footer><a href="/help">Help center</a></:footer>
    </.error_page>

    <.error_state code={404} title="Order #2499 not found">
      It may have been deleted or belong to another branch.
    </.error_state>

`code` is the HTTP status (or text, `"OFF"` for offline). It picks the colour of the big code
(`tone`: `neutral` 404, `error` 5xx, `warning` 403/429/offline, `accent` 401/419/503) and the
English defaults of `label`, `title` and `description`; pass them translated.

There is no inline handler (a page with CSP `script-src 'self'` and no LiveView is fine): the back link
(`back_label`, a link to `back_href` or `/`, `data-lu-back`) and the copy button of the request id
(`data-lu-error-copy`) are served by delegated click listeners of `ledger_ui.esm.js`, which registers
them when it is imported (`import "ledger_ui"` is enough, no LiveSocket needed; the page must load
that bundle). Without JS the back link just goes to `back_href` and the copy button stays hidden
(it shows once the script has set `data-lu-js` on `<html>`).

## `<.error_page>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `code` (required) | `:any` |  |  |
| `tone` | `:string` | `nil` | `nil`, ``, `neutral`, `error`, `warning`, `accent` |
| `label` | `:string` | `nil` |  |
| `title` | `:string` | `nil` |  |
| `description` | `:string` | `nil` |  |
| `request_id` | `:string` | `nil` |  |
| `request_id_label` | `:string` | `nil` |  |
| `copy_label` | `:string` | `nil` |  |
| `copy` | `:boolean` | `true` |  |
| `back_label` | `:string` | `nil` |  |
| `back_href` | `:string` | `"/"` | Where the back link goes without JS (or with no history to go back to). |
| `art` | `:string` | `"end"` | `end`, `start` - Side of the big code column: `start` puts it on the left (the 404/500 boards). |
| `layout` | `:string` | `"art"` | `art`, `split` - `art` (default) is the dotted column with the outlined code. `split` is the text column with the code as a big solid number over the title and the `:card` (and `:card_below`) in a 420px column on the right, with the header and footer in the 40px / mono look of the 404/500 boards. In `split` the code, the label and the heading are the eyebrow `code · label`, and `art`, `card_layout` and the copy button do not apply. |
| `card_layout` | `:string` | `"overlay"` | `overlay`, `flow` - `overlay` (default) is the decorative card laid over the code (the column is `aria-hidden`). `flow` is a card with real content: in the flow, under the code, and the column is not hidden from assistive tech. |
| `status_style` | `:string` | `"link"` | `link`, `badge` - `badge` draws the status as a soft pill in the tone of its `status` (`ok` positive, `warning`, `down` negative) instead of a plain link. |
| `footer_separator` | `:string` | `"none"` | `none`, `dot`, `slash`, `pipe` - A mark between the links of the `:footer` slot. |
| `footer_leading` | `:string` | `"tight"` | `tight`, `relaxed` - Line height of the `split` footer: `tight` (`text-xs`, 16px) or `relaxed` (20px). |
| `timestamp` | `:string` | `nil` |  |
| `id` | `:string` | `"error-page"` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:brand>`
- `<:card>`
- `<:card_below>` - In the code column, after the `:card` (always in the flow).
- `<:footer>`
- `<:inner_block>`
- `<:status>` - attrs: `href`, `status`, `id`, `class`, `data`

## `<.error_state>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `code` (required) | `:any` |  |  |
| `tone` | `:string` | `nil` | `nil`, ``, `neutral`, `error`, `warning`, `accent` |
| `icon` | `:string` | `nil` |  |
| `compact` | `:boolean` | `false` | The small one: a 72px number in a gradient (ink to line), no icon tile; only the code, the title and the description. |
| `float` | `:boolean` | `false` | The code floats up and down (4s loop). |
| `title` | `:string` | `nil` |  |
| `description` | `:string` | `nil` |  |
| `id` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:inner_block>` - The description, instead of `description`.
- `<:more>` - Under the actions, full width.

## `<.error_links>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:link>` (required) - attrs: `href`, `navigate`, `icon`, `description`

## Implement / change

- Source: `lib/ledger_ui/components/error_page.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/error_page_test.exs`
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
