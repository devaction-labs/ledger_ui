---
name: ledger-ui-card
description: >-
  Working on the Ledger UI component card (card, card_header, card_heading, card_subheading, card_actions, card_body, card_footer, card_bleed) in the ledger_ui repo: The card of the system, styled only with Tailwind utilities: one single surface (`bg-panel`, `rounded-[18px]`, 1px `border-line`, `shadow-xs`), no tray around it.
disable-model-invocation: true
---

# LedgerUI.Components.Card

Components: `<.card>`, `<.card_header>`, `<.card_heading>`, `<.card_subheading>`, `<.card_actions>`, `<.card_body>`, `<.card_footer>`, `<.card_bleed>`. Source: `lib/ledger_ui/components/card.ex`.

## How it works

The card of the system, styled only with Tailwind utilities: one single surface (`bg-panel`, `rounded-[18px]`, 1px `border-line`, `shadow-xs`), no tray around it. The header (title in `text-sm font-semibold text-ink`, never upper-case) is separated from the body by a `border-b`, the footer by a `border-t`; the body has no border of its own. The surface clips its content (`overflow-hidden`), so a table in a `body_padded={false}` body touches the card and its bottom corners are cut by the card. `variant="tray"` (the default) and `variant="panel"` render the same surface (the tray of the older design is gone; both values are kept for compatibility). Other variants (`default`, `flat`, `bordered`, `outline`, `muted`, `soft`, `filled`, `solid`, `glow`, `gradient`, `gradient_outline`, plus the aliases `canvas` = `flat` and `page` = `default`) are plain surfaces; the surface `flat` is the sunken, borderless one (title in a `<b>`, content as given), tinted by `color` or `gradient`.

- Source: `lib/ledger_ui/components/card.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Card`).
- Hooks: none, nothing to import in JS.

## Use

The card of the system, styled only with Tailwind utilities: one single surface (`bg-panel`,
`rounded-[18px]`, 1px `border-line`, `shadow-xs`), no tray around it. The header (title in
`text-sm font-semibold text-ink`, never upper-case) is separated from the body by a `border-b`,
the footer by a `border-t`; the body has no border of its own. The surface clips its content
(`overflow-hidden`), so a table in a `body_padded={false}` body touches the card and its bottom
corners are cut by the card. `variant="tray"` (the default) and `variant="panel"` render the same
surface (the tray of the older design is gone; both values are kept for compatibility). Other variants (`default`, `flat`, `bordered`, `outline`, `muted`, `soft`, `filled`, `solid`,
`glow`, `gradient`, `gradient_outline`, plus the aliases `canvas` = `flat` and `page` = `default`)
are plain surfaces; the surface `flat` is the sunken, borderless one (title in a `<b>`, content as given), tinted by
`color` or `gradient`.

    <.card title="Revenue by plan">
      <:actions><.button size="sm" variant="outline" trailing_icon="huge-arrow-up-right">Plans</.button></:actions>
      ...
      <:footer>trailing 12 mo</:footer>
    </.card>

    <.card variant="solid" color="primary"><:title>Primary</:title>Faturamento</.card>
    <.card variant="gradient" gradient="sky-blue">...</.card>

A `<.progress>` inside a `solid` card has its track in `on-accent` at 18% and its bar in `on-accent`
(the card's own `--c-on`, kept in `--solid-on` because `progress/1` sets its own `--c-on`), so it shows on the filled surface; in the other variants `progress/1` is unchanged.

The title is `title="text"` or the `<:title>` slot (markup, `class` allowed); `<:title_extra>` goes
beside it (a badge, a counter). With `canvas` the card is the bare surface and its content is the
parts `card_header/1`, `card_body/1` and `card_footer/1`:

    <.card canvas>
      <.card_header>
        <.card_heading level={3}>Profile</.card_heading>
        <.card_actions>...</.card_actions>
      </.card_header>
      <.card_body>...</.card_body>
      <.card_footer>All changes saved</.card_footer>
    </.card>

**Table flush with the card (body `p-0`):** on the default card (no `canvas`) pass
`body_padded={false}`; the surface clips (`overflow-hidden`) so the table touches the card and the
bottom corners are cut by it. No `canvas` is needed.

    <.card title="Orders" body_padded={false}>
      <.table id="orders" rows={@orders}>...</.table>
    </.card>

`frame="tray"` is the framed card of the app (a `bg-tray` frame, the header on it with a small
uppercase title and the actions at the right, the body as an inner panel):

    <.card frame="tray" title="Open tasks">
      <:actions><.button size="xs" variant="ghost">All</.button></:actions>
      ...
    </.card>

`navigate`, `patch` or `href` make the whole card a link (a surface), a row that ends in an arrow.
`size` (`xs`/`sm`/`lg`) and `padded={false}` act on the plain surfaces (`padded` is a no-op on the
default card, which has no tray to drop: use `body_padded={false}` for an edge-to-edge body);
`shape="xl"` raises the radius to `rounded-xl` (20px).

## Composed cards (`body`)

`body` turns the card into a header / body / footer composition that is sized, tinted and
rounded by the card itself. Without `body` nothing below applies and the markup is the one above.

    <.card variant="default" body="inset" size="md">
      <:title>Profile</:title>
      <:description>Manage your public details.</:description>
      <:actions><.button size="sm" variant="outline">Edit</.button></:actions>
      <.input name="name" />
      <:footer>All changes saved <.button size="sm">Save</.button></:footer>
    </.card>

  * `variant`: `default` (panel + hairline + shadow, a lighter panel with an inner highlight in dark),
    `muted`, `soft` and `filled` (translucent ink tints, so they adapt to the background under the
    card in light and dark), `outline` (border only, transparent). Any other variant renders as `default`.
  * `variant="flat"`: the panel as the card background, no visible border or shadow: a short list in
    a dashboard, only the panel. Before 0.8 a flat composed card rendered as `default`.
  * `<:meta>` is a secondary text in the title (13px, regular, muted), beside the heading text.
  * `body`: `seamless` (one surface, no divider), `divided` (hairline under a lightly tinted header),
    `separated` (tinted header and footer bands, body on the panel, dividers), and `inset` and
    `flush`, which since the refinement are the standard surface: header with `border-b`, footer with
    `border-t`, a body without border (the inner-panel "tray" look is gone; `flush` is kept as an
    alias of `inset`). `divided` no longer tints the header.
  * `body="inset_panel"`: the body is a panel of its own, a small gap in from the card's edges
    (`--card-gap`), with a corner concentric with the card's. `body="flush_panel"`: the same panel
    running to the card's sides. On a tinted card (`soft`, `muted`, `filled`) the panel is raised; on
    `default` and `flat` it is a recessed well; on `outline` it is a light tint. Header and footer sit on
    the card, without rules, and their text lines up with the text of the panel.

        <.card body="inset_panel" variant="soft">
          <:title>Notifications</:title>
          <:description>Choose what you hear about</:description>
          <.switch name="updates" label="Product updates" />
        </.card>
  * `size` (`xs`, `sm`, `md`, `lg`) sets, through the variables `--card-p` (horizontal padding),
    `--card-py`, `--card-r` (8/12/18/20px), `--card-gap` and the type
    scale, the padding, radius, gap and typography.
    `card_bleed/1` and `card_table`-like content read `--card-p`.
  * `size="canvas"` is the metric of the Aurora canvas (`lu-card` of the Nexus Pro boards), opt-in: radius
    20px, no shadow, one `bg-panel` surface in light and dark (no banded panel), header `min-h-[52px]`
    with `py-3 px-4` and a bottom border, title 14px weight 500 (`tracking-[-.005em]`), `<:meta>` and
    description 12.5px, header actions with a -4px margin when a button is at the end, footer `py-2.5 px-4` at 12.5px with a top
    border. `shape="plain"` gives the canvas radius without Aurora (14px).

        <.card body="inset" size="canvas">
          <:title>Orders</:title>
          <:meta>12 open</:meta>
          <:actions><.button size="sm" variant="ghost">Export</.button></:actions>
          ...
          <:footer>Updated now</:footer>
        </.card>

  * `<:description>` goes under the title. `<:actions>` hang into the header padding: the buttons
    are vertically centred on the first line of the heading without making the header taller and
    their distance to the top and to the side edge is the same. The hang to the side only applies when
    the control at the end is a kit button (alone or inside a wrapper); a `switch` or `segmented`
    stays aligned to the content of the card and centred on the heading line. Use `size="xs"` buttons in `xs`/`sm`
    cards and `size="sm"` buttons in `md`/`lg` cards (the sizes the hang is computed for);
    `<:actions placement="start">` puts them before the heading.
  * `<:bleed>` is content that fills the body edge to edge (an image) up to the rounded corners
    up to the card's rounded corners; the footer keeps its padding.
    With `body="inset_panel"` the image is the panel: the same small gap and its own corner. The caption
    goes in the footer:

        <.card body="inset_panel">
          <:bleed><img src="/images/forest.jpg" alt="Forest path" /></:bleed>
          <:footer>
            <div>
              <.card_heading level={3}>Forest path</.card_heading>
              <.card_subheading>woodscape.png</.card_subheading>
            </div>
            <.button size="sm" variant="ghost" icon="huge-download-01" aria-label="Download" />
          </:footer>
        </.card>

    `<.table bleed wrapper={false}>` inside a `card_body padded={false}` bleeds a table.
  * `canvas` with `body` keeps the parts (`card_header/1`, `card_body/1`, `card_footer/1`) as the content:
    the card applies the same treatments to them. `card_header` and `card_footer` take `padded={false}` to be
    sub-sections inside a body.

The storage stat is plain composition (the figure and the bar are ordinary markup and `progress/1`):

    <.card body="seamless">
      <:title>Storage</:title>
      <:actions><.button size="sm" variant="ghost" icon="more-h" aria-label="More" /></:actions>
      <p class="m-0 font-display text-3xl font-semibold">32 GB <span class="text-sm font-normal text-muted">of 100 GB</span></p>
      <.progress value={32} class="mt-3" />
    </.card>

## `<.card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"tray"` | `tray`, `panel`, `default`, `flat`, `canvas`, `page`, `bordered`, `outline`, `muted`, `soft`, `filled`, `solid`, `glow`, `gradient`, `gradient_outline` |
| `size` | `:string` | `"md"` | `xs`, `sm`, `md`, `lg`, `canvas` - Padding of a surface. `canvas` (composed card only, `body`) is the Aurora canvas metric, see the moduledoc. |
| `color` | `:string` | `"primary"` | `nil`, `primary`, `secondary`, `info`, `success`, `warning`, `error` - Tint of `soft`, `filled`, `solid`, `glow`. |
| `gradient` | `:string` | `"purple-indigo"` | `nil`, `amber-orange`, `fuchsia-pink`, `green-fuchsia`, `purple-indigo`, `sky-blue` |
| `shape` | `:string` | `"rounded"` | `rounded`, `xl`, `plain` - `xl` raises the radius of a surface. `plain` (composed card with `size="canvas"`) is the non-Aurora canvas radius, 14px. |
| `frame` | `:string` | `"none"` | `none`, `tray` - `tray` is the framed look of the app: a `bg-tray` frame with the header on it (small uppercase title, `actions` at the right, no rule under it) and the body as an inner panel. Only the default card (not `canvas`'s bare parts, not `body`, not a link or a plain surface variant). |
| `padded` | `:boolean` | `true` |  |
| `raised` | `:integer` | `nil` | `nil`, `1`, `2` - Cards stacked behind the card, as the Midone Box `raised`: `1` shows one layer under it, `2` two (`before:`/`after:` strips). Works on the default card, the composed card (`body`) and the surface variants; the default card drops its `overflow-hidden` so the layers show. `nil` (default) is the card as always. |
| `loading` | `:boolean` | `false` | Swaps the body (the content, or the `canvas` parts) for skeleton lines while the data has not arrived (a first result, an `assign_async`). Header and footer stay. Not applied to link cards and plain surfaces. |
| `loading_rows` | `:integer` | `3` | Skeleton lines shown by `loading`. |
| `canvas` | `:boolean` | `false` | The bare tray: the content is `card_header/1`, `card_body/1`, `card_footer/1`. |
| `body` | `:string` | `nil` | `nil`, `seamless`, `divided`, `separated`, `inset`, `flush`, `inset_panel`, `flush_panel` - Turns on the composed card (see the moduledoc): how header, body and footer relate. `inset_panel` and `flush_panel` put the body in a panel of its own. `nil` is the card of old. |
| `divider` | `:string` | `"full"` | `full`, `inset` - Reserved (see `body`). |
| `highlight` | `:boolean` | `true` | Reserved (see `body`). |
| `navigate` | `:string` | `nil` |  |
| `patch` | `:string` | `nil` |  |
| `href` | `:string` | `nil` |  |
| `arrow` | `:boolean` | `true` | The chevron of a link card. |
| `body_padded` | `:boolean` | `true` | `false` drops the body panel's 16px padding. |
| `body_class` | `:any` | `nil` | Classes of the body panel (the tray). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `target`, `rel`, `download`, `replace`, `method`.

Slots:

- `<:actions>` - attrs: `placement` - At the end of the header (`placement="start"`: before the heading, composed only).
- `<:bleed>` - Composed cards (`body`): content that fills the body edge to edge (an image).
- `<:description>` - Composed cards (`body`): muted text under the title.
- `<:footer>`
- `<:inner_block>`
- `<:meta>` - Composed cards (`body`): muted secondary text in the title (13px, regular).
- `<:panel>` - The tinted card (`bg-tray`, like `frame="tray"`) with the content on a white panel inside it, whose radius is the box radius minus `0.25rem` (Midone CARD + PANEL). It is the body: the default content is ignored when it is given. Only the default card (not `canvas`, `body` or a link/plain surface).
- `<:title>` - attrs: `class` - The heading as markup (`title="text"` is the same as text).
- `<:title_extra>` - Beside the title (a badge, a counter).

## `<.card_header>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `size` | `:string` | `"md"` | `xs`, `sm`, `md`, `lg`, `xl` - `lg` and `xl` are taller. |
| `padded` | `:boolean` | `true` | `false` drops the padding (a sub-section inside a body). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.card_heading>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `size` | `:string` | `"base"` | `base`, `lg`, `xl` |
| `level` | `:integer` | `2` | `1`, `2`, `3`, `4`, `5`, `6` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.card_subheading>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.card_actions>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.card_body>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `padded` | `:boolean` | `true` | `false` drops the 16px padding (tables, media). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.card_footer>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `align` | `:string` | `nil` | `nil`, `start`, `center`, `end`, `between` |
| `padded` | `:boolean` | `true` | `false` drops the padding (a sub-section inside a body). |
| `size` | `:string` | `nil` | `nil`, `xs`, `sm`, `md`, `lg` - Reserved: no styles in the design. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.card_bleed>`

Content that bleeds to the card's edges (negative margin of the padding `--card-p`, 16px).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/card.ex`
- Tests:
  - `test/ledger_ui/components/card_midone_test.exs`
  - `test/ledger_ui/components/card_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
