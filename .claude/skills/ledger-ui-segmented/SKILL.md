---
name: ledger-ui-segmented
description: >-
  Working on the Ledger UI component segmented (segmented) in the ledger_ui repo: A segmented control: a row of toggle buttons where exactly one is chosen.
disable-model-invocation: true
---

# LedgerUI.Components.Segmented

Components: `<.segmented>`. Source: `lib/ledger_ui/components/segmented.ex`.

## How it works

A segmented control: a row of toggle buttons where exactly one is chosen.

- Source: `lib/ledger_ui/components/segmented.ex`
- Hooks: `LedgerUI.Segmented`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Segmented`).
- Hook `LedgerUI.Segmented` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

A segmented control: a row of toggle buttons where exactly one is chosen.

    <.segmented id="range" value={@range} on_change="set-range" options={~w(day month year)} />
    <.segmented field={@form[:view]} options={[{"List", "list"}, {"Board", "board"}]} />

    <.segmented id="view" value="board" options={[
      %{label: "Board", value: "board", icon: "kanban"},
      %{label: "All", value: "all", count: 128}
    ]} />

Options are strings, `{label, value}` tuples or maps with `:label`, `:value`, `:icon`, `:count`,
`:disabled`, `:title` (the button's `title` and `aria-label`) and `:icon_only` (hides the text;
an empty `label` with an `icon` does the same). It is a `role="group"` (see `role`) of buttons
with `aria-pressed`, which is what the chosen look reads; with `role="tablist"` the buttons are
`role="tab"` and carry `aria-selected` instead.

Under the Midone palette (`data-palette="midone"`) the track is a bordered line with `p-[3px]` (no
fill) and the chosen segment is the white panel with the item radius (`rounded-sm`, 7px).

`icons` is the icons-only control (the chart type of a report): square buttons (as tall as the
`size`), a centred icon and no text; give each option an `icon` and a `title`:

    <.segmented id="chart" icons size="sm" role="tablist" label="Chart type" value="line" options={[
      %{value: "bar", icon: "download", title: "Bars"},
      %{value: "line", icon: "file", title: "Line"}
    ]} />

The choice is made in
the browser (hook `LedgerUI.Segmented`, `priv/static/ledger_ui/hooks/segmented.js`): a new
`value` from the server wins, a patch that does not change it leaves the person's choice
alone, arrow keys/Home/End move the focus (one segment is in the Tab order).

With a `name` (or `field`) the control submits through a hidden input that fires `input`, so a
form's `phx-change` runs. `on_change` is an event name (pushed with
`%{"id" => id, "value" => value}` to `target`) or a `%JS{}`.

## `<.segmented>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `name` | `:string` | `nil` |  |
| `value` | `:any` | `nil` |  |
| `field` | `{:struct, Phoenix.HTML.FormField}` | `nil` |  |
| `options` | `:list` | `[]` | Strings, `{label, value}` tuples or maps; or write `<:option>` slots. |
| `label` | `:string` | `nil` |  |
| `help` | `:string` | `nil` |  |
| `errors` | `:list` | `[]` |  |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` |
| `full` | `:boolean` | `false` |  |
| `radius` | `:string` | `"default"` | `default`, `tight` - `tight`: 7px corners on the segments (default 8px). |
| `pad` | `:string` | `"default"` | `default`, `roomy` - `roomy`: 10px side padding on the `sm` segments (default 9px). |
| `surface` | `:string` | `"tray"` | `tray`, `sunken` - The track's background: `tray` (default) or `sunken` (the canvas control). |
| `selected_style` | `:string` | `"default"` | `default`, `brand` - The chosen segment: `default` is the light panel, `brand` the brand gradient (`--lu-fill-brand`), the fill of `button variant="brand"`. It slides to the new choice either way. |
| `nowrap` | `:boolean` | `false` | `whitespace-nowrap` on the segments: a label never wraps in a narrow container. |
| `count_style` | `:string` | `"badge"` | `badge`, `plain` - The `count` of an option: a `badge` (a gray pill) or `plain` text at 70% opacity. |
| `icons` | `:boolean` | `false` | Icons-only control: square buttons (width = height of `size`), a centred icon, no text. |
| `stretch` | `:boolean` | `false` | The canvas form of a full-width control: `width:100%` on the group, `flex:1` per button. |
| `role` | `:string` | `"group"` | `group` (default) or what the surface needs. |
| `disabled` | `:boolean` | `false` |  |
| `on_change` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `wrapper_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `form`.

Slots:

- `<:option>` - attrs: `value`, `label`, `icon`, `count`, `disabled`, `selected`, `title`, `icon_only` - One segment, its content the label (instead of `options`). `value` defaults to the position; `selected` chooses it when `value` is not given.

## Implement / change

- Source: `lib/ledger_ui/components/segmented.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/canvas_gaps_test.exs`
  - `test/ledger_ui/components/card_test.exs`
  - `test/ledger_ui/components/midone_skin_test.exs`
  - `test/ledger_ui/components/segmented_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/segmented.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
