---
name: ledger-ui-kanban
description: >-
  Working on the Ledger UI component kanban (kanban, kanban_column, kanban_card, kanban_lost) in the ledger_ui repo: Kanban board: a row of tinted columns holding cards that are dragged between them.
disable-model-invocation: true
---

# LedgerUI.Components.Kanban

Components: `<.kanban>`, `<.kanban_column>`, `<.kanban_card>`, `<.kanban_lost>`. Source: `lib/ledger_ui/components/kanban.ex`.

## How it works

Kanban board: a row of tinted columns holding cards that are dragged between them.

- Source: `lib/ledger_ui/components/kanban.ex`
- Hooks: `LedgerUI.Sortable`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Kanban`).
- Hook `LedgerUI.Sortable` is heavy, not in `"ledger_ui/core"`: `import Sortable from "ledger_ui/hooks/sortable"` and register `"LedgerUI.Sortable": Sortable` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

Kanban board: a row of tinted columns holding cards that are dragged between them.

    <.kanban id="funnel" event="move" aria-label="Sales funnel" style="--cols:3">
      <.kanban_column id="col-open" list="open" label="Open" count={length(@open)} color="primary">
        <.kanban_card :for={card <- @open} id={"card-#{card.id}"} item={card.id}>
          <b>{card.title}</b>
        </.kanban_card>
        <:empty>Drop here</:empty>
      </.kanban_column>
      <.kanban_lost label="Lost" count={3} list="lost" />
    </.kanban>

Styled only with Tailwind utilities. The board is one `LedgerUI.Sortable` hook
(`priv/static/ledger_ui/hooks/sortable.js`): columns (`data-part="kanban-column"`) are lists,
cards (`data-part="kanban-card"`) are items, and a drop pushes `event` (to `target` when given) with
`%{"id" => item, "from" => list, "to" => list, "index" => position}`. Nothing is moved in the
browser: the server's render is the new order. `data-list`/`data-id` are only rendered when
`list`/`item` are given; the hook falls back to the element ids.

## The Panelo card

The column is a `bg-tray` tray (14px corner, 10px padding, 10px between cards, no border) and the card
a `bg-panel` box with a `border-line-strong` border, a 12px corner, no shadow and 12px of padding.
`kanban_card/1` can draw the whole card from its own parts: a top row (`:badges` and the `:menu` button
at the right), `title`, `description` (two lines), `:meta` lines, `:subtasks`, and a footer with
`:avatars` and `:counts`; the inner block still holds anything else. `tone` of `kanban_column/1` puts
the 10px square of a tone before the column name.

    <.kanban_column id="col-prosp" list="prosp" label="Prospecção" count={5} tone="blue">
      <.kanban_card id="card-118" item="118" title="Revisão do pipeline Q4"
        description="Passar a previsão do Q4 negócio a negócio com os executivos de conta.">
        <:badges><.tag canvas size="sm">Em revisão</.tag></:badges>
        <:menu><.icon name="more-h" /></:menu>
        <:meta><.icon name="calendar" />17 set</:meta>
        <:avatars><.avatar_group size="22"><.avatar name="Alex Nogueira" size="22" /></.avatar_group></:avatars>
        <:counts><span><.icon name="message" />1</span></:counts>
      </.kanban_card>
    </.kanban_column>

`drop_label` and `drop_tone` of `kanban_column/1` dress the dashed slot that shows where a dragged card lands
(`drop_label="Drop in Doing" drop_tone="pos"`); `radius="md"` of `kanban_card/1` rounds the card to 8px
instead of the 12px default.

A column with a `limit` turns its pill and bar red (`data-wip="exceeded"`) when `count` goes over
it. The board is `role="group"` when it has an `aria-label`. `--cols` in `style` sets the grid
columns; without it the columns are 272px wide in a row that scrolls sideways (`fluid` shares
the width instead).

## Long columns: scroll and infinite load

A column grows with its cards. `scroll` on `kanban_column/1` makes the column itself the scroll box
(thin scrollbar): the header, meta and progress stay fixed (sticky), only the cards scroll, and the drop
slot and the edge auto-scroll of the hook keep working. Its height is `--lu-kanban-max-h` (set it with a
`style` on a layout wrapper, e.g. `style="--lu-kanban-max-h: calc(100dvh - 12rem)"`; default
`calc(100dvh - 14rem)`). `height="fill"` on `kanban/1` makes the board take the height of its container
(`h-full min-h-0`; give the container a height, e.g. a flex column) and the columns `100%` of it.

`more` adds, after the cards, a sentinel with `phx-viewport-bottom={on_more}` (LiveView watches the nearest
scrolling ancestor: the column when it scrolls, the page otherwise) and a "Carregar mais" button as the
click/keyboard fallback; `loading` swaps the button for a loading row while the app fetches. The sentinel
is not a card (no `data-id`), so the hook never drags it and the drop slot lands before it.

    <div class="h-[calc(100dvh-8rem)]">
      <.kanban id="board" event="move" height="fill">
        <.kanban_column id="col-open" list="open" label="Open" count={@open_total} scroll
          more={@open_more?} on_more="load_more" more_target={@myself} loading={@loading == "open"}>
          <.kanban_card :for={c <- @open} id={"card-#{c.id}"} item={c.id}><b>{c.title}</b></.kanban_card>
        </.kanban_column>
      </.kanban>
    </div>

The same hook sorts any list: put `phx-hook="LedgerUI.Sortable"` on it with `data-list`,
`data-event`, `data-group`, `data-handle`, `data-axis`, `data-target`, `data-disabled`; items
carry `data-id`.

## `<.kanban>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `event` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `group` | `:string` | `nil` |  |
| `disabled` | `:boolean` | `false` |  |
| `local` | `:boolean` | `false` | The board moves the dropped card itself (and the counters), besides pushing `event`. |
| `fluid` | `:boolean` | `false` |  |
| `height` | `:string` | `"auto"` | `auto`, `fill` - `auto` is the height of the content; `fill` takes the height of the container (`h-full min-h-0`, one row of `minmax(0,1fr)`) and caps its `scroll` columns at 100% of it. |
| `active` | `:string` | `nil` | Phone mode: the column shown below 640px. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.kanban_column>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `list` | `:string` | `nil` |  |
| `label` (required) | `:string` |  |  |
| `count` | `:any` | `nil` |  |
| `count_label` | `:string` | `nil` |  |
| `over_limit` | `:boolean` | `false` |  |
| `hint` | `:string` | `"empty"` | `empty`, `always` |
| `active` | `:boolean` | `false` |  |
| `color` | `:string` | `nil` | `nil`, `neutral`, `info`, `warning`, `primary`, `accent`, `success` |
| `tone` | `:string` | `nil` | `nil`, `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - A 10px square of this tone before the label (`tone-*-solid`), as in the Panelo board. Not the bar at the top of the column (`color`). |
| `limit` | `:integer` | `nil` |  |
| `meta` | `:string` | `nil` |  |
| `total` | `:string` | `nil` |  |
| `progress` | `:integer` | `nil` |  |
| `disabled` | `:boolean` | `false` |  |
| `scroll` | `:boolean` | `false` | The column scrolls its cards (thin scrollbar) up to `--lu-kanban-max-h` (default `calc(100dvh - 14rem)`) or, in a `height="fill"` board, up to the board; the header stays fixed. |
| `more` | `:boolean` | `false` | Renders the load-more sentinel after the cards (`phx-viewport-bottom={on_more}` plus a button). |
| `on_more` | `:any` | `nil` | Event name (or `%JS{}`) of the sentinel: sent when it reaches the bottom of the scroll box and on click. |
| `more_target` | `:any` | `nil` | `phx-target` of `on_more`. |
| `loading` | `:boolean` | `false` | With `more`: shows the loading row instead of the button while the app fetches the next page. |
| `more_label` | `:string` | `nil` | Text of the load-more button; default from `LedgerUI.I18n` ("Carregar mais" / "Load more"). |
| `loading_label` | `:string` | `nil` | Text of the loading row; default from `LedgerUI.I18n` ("Carregando" / "Loading"). |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `drop_label` | `:string` | `nil` | The text of the dashed slot that shows where a dragged card lands in this column (e.g. `"Drop in Doing"`); `nil` leaves the slot empty. |
| `drop_tone` | `:string` | `nil` | `nil`, `pos`, `neg`, `warn`, `info` - Colour of that slot: border, text and a light tint; `nil` is the neutral dashed box. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:empty>` - attrs: `title`, `icon`
- `<:footer>`
- `<:icon>`
- `<:inner_block>`

## `<.kanban_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `item` | `:any` | `nil` |  |
| `risk` | `:boolean` | `false` |  |
| `dense` | `:boolean` | `false` |  |
| `grip` | `:boolean` | `false` |  |
| `radius` | `:string` | `"lg"` | `md`, `lg` - `lg` is the 12px corner of the Panelo board (`rounded-[12px]`), the default; `md` is 8px (`rounded-sm`). |
| `title` | `:string` | `nil` | The title of the card (14/20, weight 500), after the top row. |
| `description` | `:string` | `nil` | Under the title, 13px `text-muted`, clamped to two lines. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>`
- `<:avatars>` - The footer, at the left: an `avatar_group`. The footer has a `border-line` top.
- `<:badges>` - The top row: tags or badges (`tag`, `badge`), at the left.
- `<:counts>` - The footer, at the right: counts of comments and attachments.
- `<:inner_block>` - Free content, after the description and before the meta lines.
- `<:menu>` - The top row, at the right in `text-muted`: the "more" button of the card.
- `<:meta>` - A line of 13px `text-muted` (a date, a place), 14px icons. Repeatable.
- `<:subtasks>` - The line that opens the subtasks ("Ver 2 subtarefas · 1/2").

## `<.kanban_lost>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `count` | `:integer` | `nil` |  |
| `meta` | `:string` | `nil` |  |
| `list` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:icon>`

## Implement / change

- Source: `lib/ledger_ui/components/kanban.ex`
- Tests:
  - `test/ledger_ui/components/kanban_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/sortable.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
