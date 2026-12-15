---
name: ledger-ui-flow
description: >-
  Working on the Ledger UI component flow (flow, flow_section, flow_chips, flow_chip, flow_panel_head, flow_panel_tabs, flow_panel_body, flow_panel_foot, flow_inspector) in the ledger_ui repo: Workflow editor: steps on a dotted board joined by connections that carry the condition of each branch, a toolbar at the bottom and the configuration panel of a step on the right.
disable-model-invocation: true
---

# LedgerUI.Components.Flow

Components: `<.flow>`, `<.flow_section>`, `<.flow_chips>`, `<.flow_chip>`, `<.flow_panel_head>`, `<.flow_panel_tabs>`, `<.flow_panel_body>`, `<.flow_panel_foot>`, `<.flow_inspector>`. Source: `lib/ledger_ui/components/flow.ex`.

## How it works

Workflow editor: steps on a dotted board joined by connections that carry the condition of each branch, a toolbar at the bottom and the configuration panel of a step on the right.

- Source: `lib/ledger_ui/components/flow.ex`
- Hooks: `LedgerUI.Flow`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Flow`).
- Hook `LedgerUI.Flow` is heavy, not in `"ledger_ui/core"`: `import Flow from "ledger_ui/hooks/flow"` and register `"LedgerUI.Flow": Flow` next to `Hooks` (the full `"ledger_ui"` entry includes it).

## Use

Workflow editor: steps on a dotted board joined by connections that carry the condition of each
branch, a toolbar at the bottom and the configuration panel of a step on the right.

    <.flow id="triage" edges={@edges} on_add="add_node" on_move="move_node" aria-label="Triage" class="h-[640px]">
      <:node id="in" kind="Trigger" kind_icon="mail" icon="mail" title="Invoice received">
        <.flow_section label="Event">An invoice arrives at the inbox.</.flow_section>
      </:node>
      <:node id="gate" kind="Approval" icon="shield" title="Approval" selected />
      <:toolbar><.button color="primary" size="md">Add node</.button></:toolbar>
      <:panel label="Approval">
        <.flow_panel_head icon="shield" title="Approval" on_close="close_panel" />
        <.flow_panel_body>…fields…</.flow_panel_body>
      </:panel>
    </.flow>

## Layout

The server lays the steps out (no measuring): `edges` is a list of maps with `from` and `to`
(node ids) and optionally `label` and `status` (`"done"` green, `"error"` red; an edge into the
`selected` node takes the accent). A node's row is its depth along the edges, a parent is centred
over its children, and every connection is an SVG path drawn in the gap above its target with the
`label` on it. Without `edges` the nodes are a free grid, four to a row. Rows are
200px tall plus a gap, so keep a step's card about that size; the `LedgerUI.Flow` hook redraws
the connections from the real node boxes.

## Dragging

With `on_move` the nodes can be dragged on the board (pointer events); a drop pushes
`%{"id" => id, "x" => x, "y" => y}` (to `target` when given). Keep the positions on the server
and pass them back as the `x`/`y` of the `:node`; the connections follow while dragging.

Events: `on_add` (the + button under nodes with no outgoing edge, `phx-value-id` of the node),
`on_move` (a node was dragged).

## The editor board (`variant="compact"`)

The board of the automation editor: 228px cards (kind line with an icon box, title, two lines of text,
metrics), tight rows (16px between rows, 48px under a branch, 52px under a labelled connection), connections
drawn as curves with a pill label on them, no frame around the board, a `zoom` control at the bottom left
and the `:panel` slot rendered as it is, so it takes a `flow_inspector/1`. A card's `status` is `done` (a
check), `waiting` or `error` (a coloured ring and a badge with its `status_label`), `running` or `skipped`.
`:stage` places extra content in stage pixels, `:overlay` over the board.

`node_width` and `node_top` size the cards and the space above the first row (the empty flow of the boards uses
`node_width={260} node_top={64}`). With `on_add`, `add_style="dashed"` draws the `+` of each leaf as a dashed
round button 40px under the card, joined to it by a 1px line, instead of the solid button stuck to the card.

    <.flow id="auto" variant="compact" zoom edges={@edges}>
      <:node id="t" kind="Trigger" icon="zap" tone="info" title="New request" status="done"
             metrics={[%{label: "runs", value: "21/wk"}]}>
        A customer opens a request in the portal.
      </:node>
      <:panel label="Step"><.flow_inspector kicker="Agent" title="Understand">fields</.flow_inspector></:panel>
    </.flow>

## Branching in the browser

With `steps` (the kinds of step a person may add) every card gets a `+` at its bottom, right and
left edges. A click opens the menu "Add step"; the chosen kind becomes a new card next to that
edge, joined by a connection. A kind with `branches` (a condition) also opens one empty
"Caminho ..." card per branch, each with its labelled connection; a click on an empty card opens
the menu to fill it. Cards are dragged without a round trip, a click selects one and `Delete`
removes it. Everything happens in the `LedgerUI.Flow` hook from `<template>`s rendered here
(so the classes come from this module); `on_branch` is pushed with
`%{"id" => new, "kind" => kind, "from" => id, "side" => "b" | "r" | "l"}` when set.

    <.flow id="auto" steps={[
      %{key: "acao", label: "Ação", title: "Atualizar pedido", sub: "Ação · ERP", icon: "zap", tone: "acc"},
      %{key: "cond", label: "Condição", title: "Valor acima de R$ 1.000?", sub: "Condição", icon: "filter", tone: "warn",
        branches: [%{label: "Sim", tone: "pos"}, %{label: "Não", tone: "neg"}]}
    ]}>
      <:node id="a" title="Pagamento falhou" icon="zap" />
    </.flow>

## `<.flow>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `edges` | `:list` | `[]` |  |
| `on_add` | `:any` | `nil` |  |
| `steps` | `:list` | `[]` | Kinds of step the `+` handles add in the browser: maps with `:key`, `:label`, `:title`, `:sub`, `:icon`, `:tone` (`acc`, `pos`, `neg`, `warn`, `info`, `lime`) and optionally `:branches` (`[%{label: "Sim", tone: "pos"}]`). |
| `on_branch` | `:string` | `nil` | Event pushed after a step is added in the browser (`id`, `kind`, `from`, `side`). |
| `menu_label` | `:string` | `nil` |  |
| `ghost_label` | `:string` | `nil` |  |
| `branch_label` | `:string` | `nil` |  |
| `on_move` | `:string` | `nil` | Event pushed when a node is dragged (`id`, `x`, `y`). |
| `target` | `:any` | `nil` | `phx-target` of `on_move`. |
| `add_label` | `:string` | `nil` |  |
| `node_width` | `:integer` | `nil` | Width of a step card in pixels (default 300; 228 with `variant="compact"`). |
| `node_top` | `:integer` | `nil` | Space above the first row in pixels (default 40; 24 with `variant="compact"`). The boards of the editor use 24 and the empty flow 64. |
| `add_style` | `:string` | `"solid"` | `solid`, `dashed` - How `on_add` draws the `+` of a leaf in `variant="compact"`: `solid` is the button stuck to the card; `dashed` is the dashed round `+` 40px below the card, joined to it by a 1px line (the editor boards). |
| `variant` | `:string` | `"default"` | `default`, `compact` - `compact` is the board of the automation editor: 228px cards with a kind line, title, two lines of text and metrics, tight rows joined by curves with pill labels, no frame around the board, and the panel slot rendered as it is (see `flow_inspector/1`). |
| `zoom` | `:boolean` | `false` | A zoom control at the bottom left of the board (out, the percentage, in, fit); the `LedgerUI.Flow` hook scales the stage between 50% and 200%. |
| `zoom_out_label` | `:string` | `nil` |  |
| `zoom_in_label` | `:string` | `nil` |  |
| `fit_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - Buttons beside the selected node; the node id is the slot argument.
- `<:hint>` - attrs: `title`, `left`, `top`, `width`, `class`
- `<:node>` (required) - attrs: `id` (required), `title`, `icon`, `kind`, `kind_icon`, `tone`, `status`, `status_label`, `selected`, `class`, `metrics`, `x`, `y`
- `<:overlay>` - Extra content placed over the board, outside the scrolling stage (menus, empty hints).
- `<:panel>` - attrs: `label`
- `<:stage>` - Extra content placed inside the stage (absolute, in stage pixels).
- `<:toolbar>`

## `<.flow_section>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.flow_chips>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.flow_chip>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.flow_panel_head>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` (required) | `:string` |  |  |
| `icon` | `:string` | `nil` |  |
| `on_close` | `:any` | `nil` |  |
| `close_label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

## `<.flow_panel_tabs>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.flow_panel_body>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.flow_panel_foot>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.flow_inspector>`

The inspector of a step for `<.flow variant="compact">`: a 400px column with the kicker and title,
an optional tab bar, the fields and a footer bar. `body_scroll` lets a long body scroll instead of being cut,
and `tabs_pad` (`sm`, `md`) pads the sides of the tab list (20px in the boards).

    <.flow_inspector kicker="Agent" title="Understand the request">
      <:tabs><.tabs ...>...</.tabs></:tabs>
      fields
      <:footer>Edited 4 min ago <.button class="ml-auto">Save</.button></:footer>
    </.flow_inspector>

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `kicker` | `:string` | `nil` | Small mono line above the title (the kind of step). |
| `title` (required) | `:string` |  |  |
| `body_scroll` | `:boolean` | `false` | The body scrolls (`overflow-auto`) when the fields are taller than the column, instead of being cut (`overflow-hidden`). |
| `tabs_pad` | `:string` | `"none"` | `none`, `sm`, `md` - Horizontal padding of the tab bar of the `:tabs` slot: `none` (default), `sm` (16px) or `md` (20px, the editor boards). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:footer>` - The bar at the bottom (a `bg-tray` strip with a top border).
- `<:inner_block>` (required) - The fields (the scrolling body, 20px padding, 16px gaps).
- `<:tabs>` - The tab bar under the title (`<.tabs>`).

## Implement / change

- Source: `lib/ledger_ui/components/flow.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_026_test.exs`
  - `test/ledger_ui/components/flow_test.exs`
  - `test/ledger_ui/escape_scan_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/flow.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
