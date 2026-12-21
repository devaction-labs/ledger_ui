---
name: ledger-ui-toast
description: >-
  Working on the Ledger UI component toast (toaster, toast_card, status_toast, toast_loop) in the ledger_ui repo: Notifications: the toaster, toasts pushed by the server, and the cards drawn in the page.
disable-model-invocation: true
---

# LedgerUI.Components.Toast

Components: `<.toaster>`, `<.toast_card>`, `<.status_toast>`, `<.toast_loop>`. Source: `lib/ledger_ui/components/toast.ex`.

## How it works

Notifications: the toaster, toasts pushed by the server, and the cards drawn in the page.

- Source: `lib/ledger_ui/components/toast.ex`
- Hooks: `LedgerUI.ToastMore`, `LedgerUI.Toaster`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Toast`).
- Hook `LedgerUI.ToastMore` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.Toaster` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Notifications: the toaster, toasts pushed by the server, and the cards drawn in the page.

Mount the toaster once, in the layout every LiveView renders (it reads the flash):

    <.toaster flash={@flash} />

Then, from the server:

    conn |> put_toast("Saved", color: "success") |> redirect(to: ~p"/orders")
    socket |> put_toast("Saved", color: "success") |> push_navigate(to: ~p"/orders")
    socket |> send_toast("Copied", color: "info", position: "center-top")
    socket |> send_toast("Sending…", id: "nfe-42", kind: :loading)
    socket |> update_toast("nfe-42", replace: true, kind: :success, title: "Sent")
    socket |> dismiss_toast("nfe-42")
    socket |> clear_toasts()

`put_toast/3` goes through the flash (it survives a redirect and the standard `:info`/`:error`
flash messages are drawn too); `send_toast/3` pushes to the page at once. From the browser,
with no round trip (both go through a `ledger:toast` event the toaster hook listens to):

    <button phx-click={show_toast("Copied", color: "info")}>Copy</button>
    <button phx-click={dismiss_toast("nfe-42")}>Hide</button>

Options: `id` (the same id updates a toast in place), `title` (`**object**` is drawn in bold in the
status pill), `description`, `kind` (the format, `:status` or `:card`, or the colour kind `neutral info
success warning error loading`), `status` (`run queue ok err warn`, the status pill; `:run` is the water, `:queue` is the
dashed circle of a task waiting), `color`, `position`, `duration` (ms; `0` or `:infinity` keeps it until
closed), `close`, `timer`, `template` (id of a `<template>` whose first element is shown), `actions`
(`[label:, event:, value:, target:, href:, navigate:, patch:, js:, dismiss:, variant:, color:]`), `aura` (`true :dual :glow`,
with `aura_size`/`aura_color`), `progress` (0..100, also `value`),
`steps`/`step` and `invert` (kept for compatibility: it no longer darkens the toast, the surface is the light one of the Panelo).

## Two formats

  * **status**: the pill (bottom centre by default; the surface is the same in the three kinds: `bg-panel`, 1px `line-strong`
    border, radius 12, `shadow-popover`, 400 x 56, in both themes: tokens only). The lead (18px) is water: a circle with a rim
    that fills in waves, by itself or with `progress` (then "64%" is written after the message); with `status: :queue` it is a
    dashed circle (no water, no animation); the result is a dot with a halo (`ok`, `err`, `warn`). It carries at most one action.
    It goes away in 5 s, 8 s with an action, and stays while it works (`kind: :loading`, `status: :run`, `progress` under 100).
  * **time to close**: a toast with a timer (`duration` > 0) draws it in the close button, as water that drains (full when the
    toast appears, empty when it closes; no bar). The pointer over the stack holds the water and the clock together. A toast
    without a timer (running, `persist_errors`, `duration: 0`) has a plain x.
  * **card**: description, any number of actions, progress and `steps`. It stays while it has actions;
    with `persist_errors` an error or a warning card stays until closed.

`look: "board"` (also `status_toast look="board"`) draws the notice of the app boards instead of the pill: a white
rounded card with an `icon` (`sparkles`, `check-circle`... in the colour of the status; the dot when there is
none), the `title`, the `description` as a dimmed second line and the action as a bold link:

    socket |> send_toast("Draft ready", look: "board", icon: "sparkles", description: "1,284 words", action: [label: "Review", navigate: ~p"/posts/7"])

The pill's action is the `mono` button, `xs` (28px, black on light, white on dark); `variant: :ghost` draws it as text only (no background), the way
"Hide" and "Undo" read in the design. `action:` is one action, `actions:` a list (the pill shows the first):

    socket |> send_toast("Cancelling **PUB-1005279**", status: :queue, action: %{label: "Undo", event: "undo", variant: :ghost})
    socket |> send_toast("Batch **#118** issued", action: [label: "View", href: "/notes"])
    socket |> send_toast("Order **ORD-7** sent", action: [label: "View order", navigate: ~p"/orders/7"])

`href` is a plain link (the page reloads). `navigate:` and `patch:` are LiveView links (`data-phx-link`):
the screen changes with no reload, and the toast closes on the click. They take a path of this site only
(`/orders/7`, `/orders?tab=open`): a URL with a host, `//host`, `javascript:` or a backslash is dropped from
the action. This holds for `send_toast`, `put_toast`, `update_toast`, `show_toast` and the flash. In
`status_toast/1` an `:action` slot takes the same `href`/`navigate`/`patch`; in `toast_card/1` write a
`<.link navigate={...}>` inside the `:action` slot.

In a card with `progress`, `icon` keeps the document-type icon (PDF, NF-e...) and the tile's background fills
from 0 to 100% with the progress (instead of the spinning ring); `update_toast` moves the level.

`kind: :status | :card` forces the format. Otherwise a description, an aura, `steps`, `progress` or
more than one action make a card, and everything else a pill. Each format has its own place:
`<.toaster position="center-bottom" card_position="right-top" />` (`status_position` is the pill's
when it must differ from `position`), and a toast's own `position:` wins.

## Anchored in the content area

By default the stacks sit 16px from the viewport edges. `anchor` is a CSS selector of the content area
(the shell's main panel): the pill is centred in it, `24px` above its bottom edge, and the card sits
`84px` below its top and `24px` from its right edge, placed again on resize. `offset_x` and `offset_top`
(pixels) override those distances (with no `anchor` they inset from the viewport). With either of them a
visible `[data-part=bulk-bar]` lifts the bottom stacks to `92px`, above the bar. Without these attrs
nothing changes.

    <.toaster anchor="[data-part=shell-main]" card_position="right-top" />

## Queue and updates

Each stack shows `max_visible` toasts (three, the blades of the pile); the rest wait in a queue and
come in as the others leave, their time counting from then. The newest is in front, next to the edge;
the ones behind show only a 10px edge on a solid surface (never transparency) and the stack opens
under the pointer, the newest next to the edge. A toast sent with an id already on screen
(or in the queue) updates that toast in place: it keeps its place in the stack and the new message
comes up where the old one was. `update_toast/3` changes only the options it is given; with
`replace: true` it swaps the whole toast (the way a loading toast turns into its result, even in the
other format) and starts its time again:

    socket |> send_toast("Importing **orders.csv**", id: "imp", status: :run, progress: 10)
    socket |> update_toast("imp", progress: 64)
    socket |> update_toast("imp", replace: true, kind: :status, color: :success, title: "Imported **orders.csv**")

One toast can carry several messages. The steps of a process go to the same id; in the status pill
`steps`/`step` show as `2/4` while it works, the water fills, and the result fills the same ball in
its colour (green, yellow, red):

    socket |> send_toast("Validating **NF-e 1234**", id: "nfe", kind: :status, status: :run, steps: 4, step: 1)
    socket |> update_toast("nfe", title: "Signing **NF-e 1234**", step: 2)
    socket |> update_toast("nfe", replace: true, kind: :status, color: :success, title: "**NF-e 1234** authorised")

Repeated events of one kind use `group: true` and one id: each new send shows the latest message and
counts it, instead of stacking another toast:

    socket |> send_toast("New order **#2493**", id: "orders", group: true, action: [label: "View", navigate: "/orders"])

The client side is the `LedgerUI.Toaster` hook (`priv/static/ledger_ui/hooks/toaster.js`).

`toast_card/1` and `status_toast/1` draw the same cards where they are written. For docs and design
reviews, `toast_card progress_loop` fills and counts by itself, and `toast_loop/1` plays the toaster's
loops (toasts piling up, or a loading toast giving way to its answer) with CSS only.

## `<.toaster>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"ledger-toaster"` |  |
| `flash` | `:map` | `%{}` | The `@flash`, where `put_toast/3` leaves its toasts. |
| `position` | `:string` | `"center-bottom"` | `left-top`, `left-bottom`, `center-top`, `center-bottom`, `right-top`, `right-bottom` |
| `duration` | `:integer` | `5000` |  |
| `status_position` | `:string` | `nil` | `nil`, `left-top`, `left-bottom`, `center-top`, `center-bottom`, `right-top`, `right-bottom` - Where the status pill goes; `position` when `nil`. |
| `card_position` | `:string` | `nil` | `nil`, `left-top`, `left-bottom`, `center-top`, `center-bottom`, `right-top`, `right-bottom` - Where the card goes (`"right-top"` is the usual); `position` when `nil`. |
| `max_visible` | `:integer` | `3` | Toasts in view at once, per stack; the rest wait in a queue and enter as the others leave. With `stack` (the blades) three is the most that fits. |
| `stack` | `:boolean` | `true` |  |
| `persist_errors` | `:boolean` | `false` |  |
| `timer` | `:boolean` | `true` |  |
| `invert` | `:boolean` | `false` | Compatibility: it no longer darkens the toasts; they keep the light surface of the Panelo (`bg-panel`, border, ink text) in both themes. |
| `close_label` | `:string` | `nil` |  |
| `loading_label` | `:string` | `nil` |  |
| `more_label` | `:string` | `nil` | The "Show more" button of the toasts the browser draws. |
| `less_label` | `:string` | `nil` | The "Show less" button of the toasts the browser draws. |
| `contained` | `:boolean` | `false` | Draw the toaster inside its parent (a demo panel) instead of over the page. |
| `anchor` | `:string` | `nil` | CSS selector of the content area (`"[data-part=shell-main]"`): the stacks are placed in it instead of the viewport (the pill centred in it at `bottom: 24px`, the card at `top: 84px; right: 24px` of it), and again on resize. Needs the page (not `contained`). |
| `offset_x` | `:integer` | `nil` | Pixels: the inset of the left and right stacks (`24` with an `anchor`, `16` otherwise) and the shift of the centred ones. |
| `offset_top` | `:integer` | `nil` | Pixels: the distance of the top stacks from the top edge (`84` with an `anchor`). |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - Toasts already on screen at render time (a static preview), in the stack.

## `<.toast_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `tone` | `:string` | `"light"` | `light`, `dark` - Compatibility: `dark` no longer darkens the card; it has the same light surface (`bg-panel`, `border-line-strong`, ink text) as `light`, by tokens, in both themes. |
| `kind` | `:string` | `"neutral"` | `neutral`, `primary`, `success`, `warning`, `error`, `info` |
| `icon` | `:string` | `nil` |  |
| `title` (required) | `:string` |  |  |
| `description` | `:string` | `nil` |  |
| `clamp` | `:any` | `2` | Lines of the description before it is cut with an ellipsis and a "Show more" button appears (`1..6`, an integer; `false`: never cut). The whole text is always in the DOM. The `:action` slot waits for the card to open while the text is really cut. |
| `more_label` | `:string` | `nil` | Text of the button that opens the card (default: "Show more"). |
| `less_label` | `:string` | `nil` | Text of the button that closes it (default: "Show less"). |
| `dismissible` | `:boolean` | `true` |  |
| `close_label` | `:string` | `nil` |  |
| `on_dismiss` | `:any` | `nil` |  |
| `busy` | `:boolean` | `false` |  |
| `busy_label` | `:string` | `nil` | Accessible name of the spinner (none when `nil`). |
| `progress` | `:integer` | `nil` |  |
| `progress_state` | `:string` | `"run"` | `run`, `done`, `fail` |
| `progress_loop` | `:boolean` | `false` | Demo: the fill and the % go from 4 to 100 by themselves, in a 5s loop (`lu-fill`/`lu-pct`); it wins over `progress`. |
| `steps` | `:integer` | `nil` | Number of steps: draws one segment per step under the text (the hook's `steps`). |
| `step` | `:integer` | `0` | Steps done; the next segment is the current one (violet, pulsing). `steps` is required. |
| `steps_loop` | `:boolean` | `false` | Demo: the segments advance by themselves, in a 6s loop (up to 5 steps). |
| `aura` | `:string` | `nil` | `nil`, ``, `spin`, `dual`, `glow` |
| `aura_tone` | `:string` | `"accent"` | `accent`, `ai`, `info`, `pos`, `warn`, `neg`, `violet` |
| `aura_width` | `:string` | `"default"` | `xs`, `sm`, `default`, `lg` |
| `aura_shadow` | `:boolean` | `true` |  |
| `aura_style` | `:string` | `nil` | Inline style of the aura wrapper (e.g. a fixed width); it is full width by default. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:action>` - Buttons between the text and the close button.
- `<:icon_tile>` - Replaces the icon inside the tile.

## `<.status_toast>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `state` | `:string` | `"run"` | `run`, `queue`, `ok`, `err`, `warn` |
| `status` | `:string` | `nil` | `nil`, `run`, `queue`, `ok`, `err`, `warn` - The same as `state`; it wins when given. |
| `percent` | `:integer` | `nil` | The real level (0..100) of a running toast: the water of the lead rises to it (500ms) and "64%" is written after the message. Without it the water fills by itself, in a loop. |
| `look` | `:string` | `"default"` | `default`, `board` - `board`: the white card of the app boards (icon or dot, title, dimmed `description`, the action as a bold link). |
| `icon` | `:string` | `nil` | The icon of the `board` look (the dot when `nil`). |
| `description` | `:string` | `nil` | The dimmed second line of the `board` look. |
| `clamp` | `:any` | `2` | Lines of the message before it is cut with an ellipsis and a "Show more" button appears beside it (`1..6`, an integer; `false`: never cut). The whole text is always in the DOM. Not in the `board` look. |
| `more_label` | `:string` | `nil` | Text of the button that opens the toast (default: "Show more"). |
| `less_label` | `:string` | `nil` | Text of the button that closes it (default: "Show less"). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `action`, `action_variant`.

Slots:

- `<:action>` - attrs: `ghost`, `variant`, `on_click`, `id`, `href`, `navigate`, `patch`
- `<:inner_block>`

## `<.toast_loop>`

The loop of the toaster, for docs and design reviews (CSS only, no hook, no behaviour): the toasts
of the `:toast` slots enter and pile up (`mode="stack"`) or swap in place (`mode="swap"`).

    <.toast_loop mode="swap" class="w-[400px]">
      <:toast><.toast_card kind="primary" icon="sparkles" title="Issuing NF-e…" busy /></:toast>
      <:toast><.toast_card kind="success" icon="check-circle" title="NF-e authorised" /></:toast>
    </.toast_loop>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `mode` | `:string` | `"stack"` | `stack`, `swap` - `stack`: up to three toasts come in one after the other and pile up (9s loop); `swap`: the first one (a loading toast) gives way to the second (its answer), in the same place (5s loop). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:toast>` (required) - A toast (`toast_card/1`, `status_toast/1`...): three at most for `stack`, two for `swap`.

## Implement / change

- Source: `lib/ledger_ui/components/toast.ex`
- Tests:
  - `test/ledger_ui/change_tracking_test.exs`
  - `test/ledger_ui/components/board_gaps_026_test.exs`
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/panelo_parity_test.exs`
  - `test/ledger_ui/components/toast_test.exs`
  - `test/ledger_ui/perf/content_w1_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/toast_more.js`
  - `priv/static/ledger_ui/hooks/toaster.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
