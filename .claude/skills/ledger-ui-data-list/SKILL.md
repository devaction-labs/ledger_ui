---
name: ledger-ui-data-list
description: >-
  Working on the Ledger UI component data_list (data_list, list_row) in the ledger_ui repo: Data list: rows of 40px with a divider, the list of tasks, deals and contacts of the Panelo screens.
disable-model-invocation: true
---

# LedgerUI.Components.DataList

Components: `<.data_list>`, `<.list_row>`. Source: `lib/ledger_ui/components/data_list.ex`.

## How it works

Data list: rows of 40px with a divider, the list of tasks, deals and contacts of the Panelo screens.

- Source: `lib/ledger_ui/components/data_list.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.DataList`).
- Hooks: none, nothing to import in JS.

## Use

Data list: rows of 40px with a divider, the list of tasks, deals and contacts of the Panelo screens.

    <.data_list>
      <.list_row>
        <:status><.status_dot status="progress" /></:status>
        <:identity><time>10:00 – 10:45</time></:identity>
        <:title>Revisão do pipeline Q4</:title>
        <:tags><.tag canvas size="sm">Pipeline</.tag></:tags>
        <:owner><.avatar name="Fernando Pinto" size="22" /></:owner>
      </.list_row>
    </.data_list>

    <.list_row>
      <:status><.status_dot status="review" /></:status>
      <:identity><code>N-104</code></:identity>
      <:title sub="· Plano anual">Signetum</:title>
      <:numbers><time>30 set</time><b>R$ 48.000</b></:numbers>
      <:owner><.avatar name="Alex Nogueira" size="22" /></:owner>
    </.list_row>

`data_list/1` is the `<ul>`; `list_row/1` is a `<li>` at least 40px high, `gap-2.5`, with a
`border-line-strong/60` divider (`divider={false}` drops it, `indent` moves the row 28px in: a sub-task).
The slots are drawn in this order whatever the order in the template: `:status` (a `status_dot/1`
or a checkbox), `:identity` (an avatar, an ID, a time), `:title` (grows and truncates; `sub` is the
muted complement, a `<b>` inside it is weight 500), `:tags`, `:numbers`, `:owner`. Inside
`:identity` a `<time>` is a 108px muted column and a `<code>` is the mono ID (12px muted); inside
`:numbers` a `<code>` is the ID, a `<time>` or `<small>` a muted date (12.5px) and a `<b>` the amount (14px,
weight 400, `text-ink`). Group the rows with `group_chip/1` and `day_label/1`, one `data_list`
per group.

`active` marks the row that is selected (the one open on the map, the current one): it is inverted
(`bg-inverse`, `text-on-inverse`, the muted texts at 65%), gets `shadow-md`, `rounded-xl` and `px-3.5`,
and carries `aria-current="true"`; only that row changes, so give it `active={@selected == id}`.
`:aside` is the end of the row (after `:owner`; it never shrinks, so the `:title` truncates instead of running under it): a `<b>` is the counter (a small tag, `on-inverse` at 16% in the
active row) and a `<small>` the muted label beside it.

    <.list_row active={@selected == "platao"}>
      <:identity><.avatar name="Platão Contêineres" size="36" /></:identity>
      <:title sub="Contêineres de transporte">Platão Contêineres</:title>
      <:aside><b>37</b><small>pedidos</small></:aside>
    </.list_row>

It accepts `phx-update="stream"`: `<.data_list id="tasks" phx-update="stream">` with the rows
given `id={id}` and `:for={{id, task} <- @streams.tasks}`. `interactive` (a row that is a link or a
button) paints `bg-hover` on hover.

## `<.data_list>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.list_row>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `divider` | `:boolean` | `true` | The `border-line` line under the row. |
| `indent` | `:boolean` | `false` | 28px to the left: a sub-task. |
| `active` | `:boolean` | `false` | The selected row: `bg-inverse`, `text-on-inverse`, `shadow-md`, `aria-current="true"`. |
| `interactive` | `:boolean` | `false` | Pointer and `bg-hover` on hover (a row that opens something). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:aside>` - The end of the row: a `<b>` counter (a small tag) and a `<small>` muted label (`37` `pedidos`).
- `<:identity>`
- `<:numbers>`
- `<:owner>`
- `<:status>`
- `<:tags>`
- `<:title>` - attrs: `sub`

## Implement / change

- Source: `lib/ledger_ui/components/data_list.ex`
- Tests:
  - `test/ledger_ui/components/data_list_test.exs`
- Hook files: none
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
