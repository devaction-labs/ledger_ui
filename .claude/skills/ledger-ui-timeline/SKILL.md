---
name: ledger-ui-timeline
description: >-
  Working on the Ledger UI component timeline (timeline, timeline_item, timeline_event, timeline_day) in the ledger_ui repo: Events down a line, each marked by a filled, outlined, icon or avatar point.
disable-model-invocation: true
---

# LedgerUI.Components.Timeline

Components: `<.timeline>`, `<.timeline_item>`, `<.timeline_event>`, `<.timeline_day>`. Source: `lib/ledger_ui/components/timeline.ex`.

## How it works

Events down a line, each marked by a filled, outlined, icon or avatar point.

- Source: `lib/ledger_ui/components/timeline.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Timeline`).
- Hooks: none, nothing to import in JS.

## Use

Events down a line, each marked by a filled, outlined, icon or avatar point.

    <.timeline marker="icon" size="lg">
      <.timeline_item title="NF-e autorizada" description="Protocolo 129 2611" time="14:02" color="success">
        <:point><.icon name="check" size="sm" /></:point>
      </.timeline_item>
    </.timeline>

The items can come from a list or a stream through `rows` and the `:item` slot, which gets
`{dom_id, row}` (given a stream, the list renders with `phx-update="stream"` and needs an `id`):

    <.timeline id="events" rows={@streams.events}>
      <:item :let={{id, event}}>
        <.timeline_item id={id} title={event.title} time={event.ago} color={event.color} />
      </:item>
    </.timeline>

`variant="canvas"` is a list of `timeline_event`s, each with a boxed icon tile, a title over a
subtitle and the time at the right.

Styled only with Tailwind utilities. The marker look (`solid`, `outline`, `icon`, `avatar`, `dot`)
belongs to the whole line, so it is set on the timeline with `marker` (the root carries
`data-lu-marker` and the items read it through `group-data-[lu-marker=...]/tl:`); the item's
`variant` only decides what its point holds. `loop` plays the canvas loop (`mo-stg`): each item
fades in, stays and leaves, staggered by its own `--dl` delay (`style="--dl:0.6s"`).

## `<.timeline>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `line_space` | `:boolean` | `false` | Leaves a gap between the points and the line. |
| `size` | `:string` | `"md"` | `md`, `lg`, `xl`, `2xl` |
| `density` | `:string` | `"default"` | `default`, `compact` |
| `variant` | `:string` | `"line"` | `line`, `canvas` |
| `marker` | `:string` | `"solid"` | `solid`, `outline`, `icon`, `avatar`, `dot`, `ring` - The look of the points of a `line` timeline. `ring` is a 9px dot ringed with the panel color, so the line seems to pass behind it. |
| `item_layout` | `:string` | `"stacked"` | `stacked`, `inline` - The `layout` of the points given as `items` data. |
| `loop` | `:boolean` | `false` | The canvas loop (`mo-stg`): the items fade in one after the other, forever. |
| `items` | `:list` | `[]` | Points as data, before the inner block: maps with `:title` and optionally `:time`, `:description`, `:color`, `:variant` (`solid`, `outline`, `icon`, `avatar`) and `:ping`, one `timeline_item/1` each. |
| `id` | `:string` | `nil` | Required with a stream. |
| `rows` | `:any` | `nil` | A list or a stream of rows rendered by the `:item` slot. |
| `row_id` | `:any` | `nil` | A function from a row to its DOM id, for a plain list. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`
- `<:item>` - Renders one row; gets `{dom_id, row}`.

## `<.timeline_item>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` |  |
| `time` | `:string` | `nil` |  |
| `description` | `:string` | `nil` |  |
| `color` | `:string` | `"neutral"` | `accent`, `dark`, `error`, `info`, `neutral`, `primary`, `secondary`, `success`, `warning` |
| `variant` | `:string` | `"solid"` | `solid`, `outline`, `icon`, `avatar` |
| `layout` | `:string` | `"stacked"` | `stacked`, `inline` - `inline`: the time (mono 12px) sits right of the title and the description is 13px, instead of the time under them. |
| `point_class` | `:any` | `nil` |  |
| `ping` | `:boolean` | `false` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:details>` - The description with markup; replaces `description`.
- `<:inner_block>`
- `<:point>` - What the point shows, usually an icon.

## `<.timeline_event>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` |  |
| `subtitle` | `:string` | `nil` |  |
| `time` | `:string` | `nil` |  |
| `tone` | `:string` | `"default"` | `acc`, `accent`, `default`, `error`, `info`, `neg`, `pos`, `success`, `warn`, `warning` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:icon>` - The icon inside the tile.
- `<:inner_block>` - Free content after the title and the subtitle.

## `<.timeline_day>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## Implement / change

- Source: `lib/ledger_ui/components/timeline.ex`
- Tests:
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/timeline_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
