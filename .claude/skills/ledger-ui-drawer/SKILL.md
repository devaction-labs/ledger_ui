---
name: ledger-ui-drawer
description: >-
  Working on the Ledger UI component drawer (drawer, sheet, sheet_header, sheet_body, sheet_footer) in the ledger_ui repo: Side panel (`<.drawer>`) and its sheet parts (`<.sheet_header>`, `<.sheet_body>`, `<.sheet_footer>`).
disable-model-invocation: true
---

# LedgerUI.Components.Drawer

Components: `<.drawer>`, `<.sheet>`, `<.sheet_header>`, `<.sheet_body>`, `<.sheet_footer>`. Source: `lib/ledger_ui/components/drawer.ex`.

## How it works

Side panel (`<.drawer>`) and its sheet parts (`<.sheet_header>`, `<.sheet_body>`, `<.sheet_footer>`).

- Source: `lib/ledger_ui/components/drawer.ex`
- Hooks: `LedgerUI.Overlay`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Drawer`).
- Hook `LedgerUI.Overlay` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Side panel (`<.drawer>`) and its sheet parts (`<.sheet_header>`, `<.sheet_body>`, `<.sheet_footer>`).

    <.drawer id="customer" placement="right" size="md" title="New customer" description="Who buys from you.">
      <.form for={@form} id="customer-form" phx-submit="save">...</.form>
      <:footer>
        <.button variant="ghost" phx-click={LedgerUI.close("customer")}>Cancel</.button>
        <.button type="submit" form="customer-form" variant="primary">Save</.button>
      </:footer>
    </.drawer>

The title is either `title="New customer"` or the `<:title>` slot (markup).

A bare drawer is a sliding frame for a menu; with `title`, `:header` or `:footer` (or `variant`)
it is a sheet: header, scrolling body and fixed footer. `placement="bottom"` is the phone's
sheet (rounded top, grab handle). It opens and closes like `LedgerUI.Components.Modal`
(`LedgerUI.open/close/toggle`, `open`, `on_open`, `on_close`) through the `LedgerUI.Overlay` hook;
by default it does not lock the page's scroll (`lock_scroll`).

Keep `class` and `panel_class` free of `transform`, `filter` and `contain`, so a modal rendered
inside the drawer still covers the whole viewport.

`layout="page"` is the sheet of the app templates: it renders only while `open`, as a dim
`lu-overlay` and an `aside.lu-drawer` laid over the closest positioned ancestor (the app shell),
with no hook; the page owns the state. The overlay, the Esc key and the × push `on_close`. The
`:header` slot is then the content before the ×, `:footer` the `<footer>`:

    <.drawer :if={@order} id="order" layout="page" open on_close="close_order">
      <:header><div><h3>Pedido #2495</h3><p>Criado hoje</p></div></:header>
      ...body...
      <:footer><.button>Imprimir</.button></:footer>
    </.drawer>

`inline` renders it in the page flow (a static preview, always open, without the hook).

## Canvas header and footer (opt-in)

Defaults are unchanged. For the canvas' flush drawer: `header_rule` draws a `border-b border-line`
under the header (`pb-3.5`); `footer_align="between"` puts the first child of the footer on the left
and the others on the right; `footer_tone="body"` drops the `bg-tray` band; `avatar="AS"` shows the
initials in a 40px square (10px corners) before the title, as an alternative to `icon`. Not for `layout="page"`.

    <.drawer id="d" variant="flush" placement="right" title="Order" avatar="AS" header_rule footer_align="between" footer_tone="body">
      ...
      <:footer>
        <.button variant="ghost">Cancel</.button>
        <.button variant="primary">Save</.button>
      </:footer>
    </.drawer>

## Fixed area under the header

`<:subheader>` (in `drawer/1` and `sheet/1`, and with `layout="page"`) is a fixed area between the
header and the body: tabs of a form, a filter, a summary. It does not scroll (`flex-none`), has the
side padding of the body of that layout and no vertical padding (the content sets its own), and
takes `class`. Having it makes a bare drawer a sheet; a `placement="bottom"` one has it too.

With `header_rule` the rule is drawn under the fixed area (`border-b border-line` on it), not between
the header and it, and the header loses its own `pb-3.5` rule. Tabs of the `line` kind in there use
`divider={false}`: the tab's own mark then sits on the rule. Without `header_rule` there is no rule.

    <.drawer id="customer" placement="right" title="New customer" description="Who buys from you."
             description_short="Who buys" header_rule>
      <:subheader>
        <.tabs id="customer-tabs" selected="data" variant="line" divider={false}>
          <:tab name="data">Data</:tab>
          <:tab name="address">Address</:tab>
          <:tab name="contacts">Contacts</:tab>
        </.tabs>
      </:subheader>
      ...the form of the selected tab, it scrolls...
    </.drawer>

`description_short` (`drawer/1`, `sheet/1`, `sheet_header/1`) is the description under 640px: with both,
the `<p data-part="drawer-description">` has two `<span>`, the short one `sm:hidden` and the full one
`max-sm:hidden`. Without it the HTML is the same as before.

## Footer of actions

`footer_align="actions"` (also `align="actions"` of `sheet_footer/1`, and with `layout="page"`) is the footer of a
decision: the `[data-part=button]` children are all 40px tall with 10px corners, in one line whatever the width
(they shrink; put the text in a `<span>` and it ends in an ellipsis). The child with `data-role="danger"` goes to
the left, the others to the right; without one, all go right. Write it first, so the Tab order follows what is seen. Write the destructive one as a text button
(`variant="ghost"` in the error colour):

    <.drawer id="rule" title="Rule" footer_align="actions">
      ...
      <:footer>
        <.button variant="ghost" color="error" data-role="danger"><span>End</span></.button>
        <.button variant="outline"><span>Simulate</span></.button>
        <.button variant="solid"><span>Change rule</span></.button>
      </:footer>
    </.drawer>

## Initial focus

An open sheet never starts on a button: an Enter right after it opens must not run an action ("Cancel the
order"). The focus goes to the element with `autofocus`, else to the first field of the panel, else to the panel
itself (the next Tab takes the first button). A bare drawer (a menu, not a sheet) starts on its first link. `initial_focus` picks another place: `"title"`, `"close"`, `"panel"` or a CSS selector:

    <.drawer id="order" title="Order" initial_focus="title">...</.drawer>
    <.drawer id="order" title="Order" initial_focus="#order-note">...</.drawer>

With `layout="page"` (no hook) the default is the panel.

## Width

`size` picks a fixed width (`sm` 400 px, `md`, `lg`, `wide` 800 px, `xl` 1080 px). Two ways to take another:

`size="auto"`: the panel is as wide as its content (`w-max`), at least the `sm` width and at most
the screen minus the margin of the drawer; the body scrolls horizontally only when the content
does not fit the screen. The panel keeps its full height and the body scrolls vertically.

    <.drawer id="order" placement="right" size="auto" title="Order">
      <.card_table id="items" rows={@items}>...</.card_table>
    </.drawer>

`width`: an integer (px) or a CSS value, through the `--lu-panel-w` variable of the panel, always
limited to the screen. It wins over `size`. A string with anything but a CSS value (`;`, `{`,
`}`, quotes, `:`) is ignored.

    <.drawer id="order" placement="right" width={900} title="Order">...</.drawer>
    <.drawer id="order" placement="right" width="min(90vw, 900px)" title="Order">...</.drawer>

Both apply to side drawers (not to `placement="bottom"`, which is as wide as the screen), and
to `layout="page"`. `sheet/1` takes the same; note that its `placement` is `bottom` by default.

## `<.drawer>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `layout` | `:string` | `nil` | `nil`, ``, `page` - `page`: the canvas-v2 sheet (a dim overlay + an `aside` panel with `header`, `.bd`, `footer`), shown only while `open` and closed by `on_close` (a LiveView event or `%JS{}`). |
| `side` | `:string` | `"left"` | `left`, `right` |
| `placement` | `:string` | `nil` | `nil`, ``, `left`, `right`, `bottom` - The same as `side`, which it overrides when given. |
| `size` | `:string` | `nil` | `nil`, ``, `auto`, `sm`, `md`, `lg`, `wide`, `xl` - `auto`: the panel takes the width of its content (at least the `sm` width, at most the screen minus the margin). |
| `width` | `:any` | `nil` | A width: an integer (px) or a CSS value (`"56rem"`), limited to the screen; wins over `size`. Ignored when not a CSS value. |
| `variant` | `:string` | `nil` | `nil`, ``, `float`, `flush` |
| `description` | `:string` | `nil` |  |
| `description_short` | `:string` | `nil` | The description under 640px (`sm:hidden`); `description` then shows from 640px up. Without it the description is the same at every width. |
| `close_button` | `:boolean` | `true` |  |
| `close_label` | `:string` | `nil` |  |
| `floating` | `:boolean` | `false` | A sheet that floats with margins around it, the look of `variant="float"`; makes a bare drawer a sheet. |
| `overlay` | `:boolean` | `true` |  |
| `lock_scroll` | `:boolean` | `false` |  |
| `prevent_close` | `:boolean` | `false` |  |
| `initial_focus` | `:string` | `nil` | Where the focus starts: `"title"`, `"close"`, `"panel"` or a CSS selector inside the panel (`"#order-note"`). Default: see "Initial focus". |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `radius` | `:string` | `"default"` | `default`, `lg` - The corners of a floating panel, a sheet and the `page` layout: `lg` is 18px (default 16px). |
| `title_tag` | `:string` | `"h3"` | `h1`, `h2`, `h3`, `h4`, `h5`, `h6`, `div`, `p` - The element of the title (`h3` by default). |
| `surface` | `:string` | `"panel"` | `panel`, `nest` - The panel's background: `panel` (default: the white card of the Panelo board, with a border and `shadow-popover`) or `nest` (the nesting surface). Not with `layout="page"`. |
| `close_size` | `:string` | `"md"` | `md`, `lg` - `lg`: the × button with 9px corners and an 18px icon (default: `rounded-md`, 16px icon). |
| `icon` | `:string` | `nil` | An icon tile before the title (needs `title`). |
| `icon_tone` | `:string` | `"neutral"` | `neutral`, `accent`, `success`, `error`, `warning`, `info`, `lime`, `violet` |
| `icon_style` | `:string` | `"circle"` | `circle`, `tile` - `tile`: a 40px box with 12px corners and an 18px icon (default: a 36px circle). |
| `header_rule` | `:boolean` | `false` | Opt-in: a `border-b border-line` rule under the header with `pb-3.5` (the canvas' flush drawer). Default: no rule. |
| `avatar` | `:string` | `nil` | Initials in a 40px square with 10px corners before the title, as an alternative to `icon` (`icon` wins when both are given). |
| `footer_align` | `:string` | `"end"` | `end`, `between`, `actions` - `between`: the first child of the footer goes to the left, the others to the right ("Cancel" left, "Save" right). `actions`: every `[data-part=button]` child 40px tall with 10px corners, in one line (they shrink, the text ends in an ellipsis when it is in a `<span>`); the child with `data-role="danger"` goes to the left, the others to the right. Default `end`. |
| `footer_tone` | `:string` | `"tray"` | `tray`, `body` - `body`: the footer without the `bg-tray` band, on the background of the body. Default `tray`. |
| `class` | `:any` | `nil` | Merged into the sliding frame. |
| `panel_class` | `:any` | `nil` |  |
| `body_class` | `:any` | `nil` |  |
| `inline` | `:boolean` | `false` | Static preview: in the page flow, always open, no hook. |
| `portal` | `:any` | `false` | Opt-in: `true` teleports the drawer to `body` (`<.portal>`), a string is the CSS selector of the target. Use it when the drawer sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it). Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline`. Default `false`: the HTML is unchanged. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:back>`
- `<:footer>` - attrs: `class`
- `<:header>` - attrs: `class`, `style`
- `<:inner_block>` (required)
- `<:subheader>` - attrs: `class` - A fixed area between the header and the body (tabs, a filter): it does not scroll, has the side padding of the body and no vertical padding. Makes a bare drawer a sheet. See "Fixed area under the header".
- `<:title>` - The sheet's title (the `title="..."` attribute, a plain string, does the same); draws the header.

## `<.sheet>`

Same as `drawer/1` (same attributes and slots), under the name the design vitrine uses.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `open` | `:boolean` | `false` |  |
| `layout` | `:string` | `nil` | `nil`, ``, `page` - `page`: the canvas-v2 sheet (a dim overlay + an `aside` panel with `header`, `.bd`, `footer`), shown only while `open` and closed by `on_close` (a LiveView event or `%JS{}`). |
| `side` | `:string` | `"left"` | `left`, `right` |
| `placement` | `:string` | `"bottom"` | `nil`, ``, `left`, `right`, `bottom` - The same as `side`, which it overrides when given. |
| `size` | `:string` | `nil` | `nil`, ``, `auto`, `sm`, `md`, `lg`, `wide`, `xl` - `auto`: the panel takes the width of its content (at least the `sm` width, at most the screen minus the margin). |
| `width` | `:any` | `nil` | A width: an integer (px) or a CSS value (`"56rem"`), limited to the screen; wins over `size`. Ignored when not a CSS value. |
| `variant` | `:string` | `nil` | `nil`, ``, `float`, `flush` |
| `description` | `:string` | `nil` |  |
| `description_short` | `:string` | `nil` | The description under 640px (`sm:hidden`); `description` then shows from 640px up. Without it the description is the same at every width. |
| `close_button` | `:boolean` | `true` |  |
| `close_label` | `:string` | `nil` |  |
| `floating` | `:boolean` | `false` | A sheet that floats with margins around it, the look of `variant="float"`; makes a bare drawer a sheet. |
| `overlay` | `:boolean` | `true` |  |
| `lock_scroll` | `:boolean` | `false` |  |
| `prevent_close` | `:boolean` | `false` |  |
| `initial_focus` | `:string` | `nil` | Where the focus starts: `"title"`, `"close"`, `"panel"` or a CSS selector inside the panel (`"#order-note"`). Default: see "Initial focus". |
| `on_open` | `:any` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `radius` | `:string` | `"default"` | `default`, `lg` - The corners of a floating panel, a sheet and the `page` layout: `lg` is 18px (default 16px). |
| `title_tag` | `:string` | `"h3"` | `h1`, `h2`, `h3`, `h4`, `h5`, `h6`, `div`, `p` - The element of the title (`h3` by default). |
| `surface` | `:string` | `"panel"` | `panel`, `nest` - The panel's background: `panel` (default: the white card of the Panelo board, with a border and `shadow-popover`) or `nest` (the nesting surface). Not with `layout="page"`. |
| `close_size` | `:string` | `"md"` | `md`, `lg` - `lg`: the × button with 9px corners and an 18px icon (default: `rounded-md`, 16px icon). |
| `icon` | `:string` | `nil` | An icon tile before the title (needs `title`). |
| `icon_tone` | `:string` | `"neutral"` | `neutral`, `accent`, `success`, `error`, `warning`, `info`, `lime`, `violet` |
| `icon_style` | `:string` | `"circle"` | `circle`, `tile` - `tile`: a 40px box with 12px corners and an 18px icon (default: a 36px circle). |
| `header_rule` | `:boolean` | `false` | Opt-in: a `border-b border-line` rule under the header with `pb-3.5` (the canvas' flush drawer). Default: no rule. |
| `avatar` | `:string` | `nil` | Initials in a 40px square with 10px corners before the title, as an alternative to `icon` (`icon` wins when both are given). |
| `footer_align` | `:string` | `"end"` | `end`, `between`, `actions` - `between`: the first child of the footer goes to the left, the others to the right ("Cancel" left, "Save" right). `actions`: every `[data-part=button]` child 40px tall with 10px corners, in one line (they shrink, the text ends in an ellipsis when it is in a `<span>`); the child with `data-role="danger"` goes to the left, the others to the right. Default `end`. |
| `footer_tone` | `:string` | `"tray"` | `tray`, `body` - `body`: the footer without the `bg-tray` band, on the background of the body. Default `tray`. |
| `class` | `:any` | `nil` | Merged into the sliding frame. |
| `panel_class` | `:any` | `nil` |  |
| `body_class` | `:any` | `nil` |  |
| `inline` | `:boolean` | `false` | Static preview: in the page flow, always open, no hook. |
| `portal` | `:any` | `false` | Opt-in: `true` teleports the drawer to `body` (`<.portal>`), a string is the CSS selector of the target. Use it when the drawer sits inside an ancestor with `transform`, `filter` or `contain` (that makes `fixed` relative to it). Needs `[data-phx-teleported-src]{display:contents}` in the CSS. Ignored by `inline`. Default `false`: the HTML is unchanged. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:back>`
- `<:footer>` - attrs: `class`
- `<:header>` - attrs: `class`, `style`
- `<:inner_block>` (required)
- `<:subheader>` - attrs: `class` - A fixed area between the header and the body (tabs, a filter): it does not scroll, has the side padding of the body and no vertical padding. Makes a bare drawer a sheet. See "Fixed area under the header".
- `<:title>` - The sheet's title (the `title="..."` attribute, a plain string, does the same); draws the header.

## `<.sheet_header>`

The header of a sheet: title and description (or `:content`), a back arrow, buttons and the close ×.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` | The id of the title, for the drawer's `aria-labelledby`. |
| `id_on_root` | `:boolean` | `false` | Puts `id` on the header itself instead of on the title (a `:content` that has no title element of its own). |
| `drawer` | `:string` | `nil` | The id of the drawer the close button closes; the closest one when not given. |
| `title` | `:string` | `nil` |  |
| `description` | `:string` | `nil` |  |
| `description_short` | `:string` | `nil` | The description under 640px. |
| `close_button` | `:boolean` | `true` |  |
| `close_label` | `:string` | `nil` |  |
| `close_size` | `:string` | `"md"` | `md`, `lg` |
| `icon` | `:string` | `nil` |  |
| `icon_tone` | `:string` | `"neutral"` |  |
| `icon_style` | `:string` | `"circle"` | `circle`, `tile` |
| `title_tag` | `:string` | `"h3"` | `h1`, `h2`, `h3`, `h4`, `h5`, `h6`, `div`, `p` |
| `header_rule` | `:boolean` | `false` | A `border-b border-line` rule under the header. |
| `avatar` | `:string` | `nil` | Initials in a 40px square (10px corners); `icon` wins. |
| `class` | `:any` | `nil` |  |
| `style` | `:string` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:back>`
- `<:content>`

## `<.sheet_body>`

The scrolling body of a sheet: it takes the height the header and the footer leave.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.sheet_footer>`

The footer of a sheet: the buttons, aligned to the end on a tinted bar (`tone="body"` drops the tint, `align="between"` puts the first button on the left).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `align` | `:string` | `"end"` | `end`, `between`, `actions` - `between`: the first child to the left, the others to the right. `actions`: the buttons 40px tall with 10px corners in one line, the one with `data-role="danger"` to the left (see `footer_align` of `drawer/1`). |
| `tone` | `:string` | `"tray"` | `tray`, `body` - `body`: no `bg-tray` band (the background of the body). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/drawer.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/drawer_test.exs`
  - `test/ledger_ui/vitrine_api_test.exs`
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
