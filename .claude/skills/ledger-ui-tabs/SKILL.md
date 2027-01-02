---
name: ledger-ui-tabs
description: >-
  Working on the Ledger UI component tabs (tabs) in the ledger_ui repo: Tabs: `line` (also called `underline`), `boxed`, `pill`, `text`, `segmented` and `nav`, plus the `classic` underline tabs with count badges, horizontal or vertical.
disable-model-invocation: true
---

# LedgerUI.Components.Tabs

Components: `<.tabs>`. Source: `lib/ledger_ui/components/tabs.ex`.

## How it works

Tabs: `line` (also called `underline`), `boxed`, `pill`, `text`, `segmented` and `nav`, plus the `classic` underline tabs with count badges, horizontal or vertical. Styled only with Tailwind utilities; the selected tab carries `data-state="on"` (and `aria-selected`) and the utilities read it (`data-[state=on]:text-ink`...).

- Source: `lib/ledger_ui/components/tabs.ex`
- Hooks: `LedgerUI.Tabs`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Tabs`).
- Hook `LedgerUI.Tabs` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Tabs: `line` (also called `underline`), `boxed`, `pill`, `text`, `segmented` and `nav`, plus the `classic` underline tabs
with count badges, horizontal or vertical. Styled only with Tailwind utilities; the selected tab
carries `data-state="on"` (and `aria-selected`) and the utilities read it (`data-[state=on]:text-ink`...).

    <.tabs id="profile" selected="home" on_change="select_tab">
      <:tab name="home">Home</:tab>
      <:tab name="profile" count={4}>Profile</:tab>
      <:panel name="home">...</:panel>
      <:panel name="profile">...</:panel>
    </.tabs>

Switching happens in the browser through the hook `LedgerUI.Tabs`
(`priv/static/ledger_ui/hooks/tabs.js`): click, ←/→ (↑/↓ when vertical), Home and End, no
round trip. A choice made in the browser survives patches; when the server changes
`selected` the server wins. `on_change` (an event name or a `%JS{}`) is pushed with
`%{"id" => id, "value" => name, "tab" => name}`, and every selection dispatches a
bubbling `ledger:change` event with `detail: {id, value, tab}`.

`variant="underline"` (the same as `line`, the Panelo tabs) is 40px tall with a 2px `ink` underline under the
chosen tab, 15px icons and 18px between tabs; the slot `:trailing` puts something at the end of the row (a
date range, the actions), outside the tab order:

    <.tabs id="sales" variant="underline" selected="sales">
      <:tab name="sales"><.icon name="chart-line-data-01" /> Vendas</:tab>
      <:tab name="activity"><.icon name="activity-01" /> Atividade</:tab>
      <:trailing>17 ago – 15 set</:trailing>
    </.tabs>

Tabs with `patch`, `navigate` or `href` are links (`aria-current="page"` when selected).

## Notes on the markup

The server renders the ARIA: `role="tablist"` (+ `aria-orientation` when vertical), tab buttons
with `role="tab"`, `aria-selected`, the roving `tabindex` and `aria-controls` (when there is a
panel); the hook only updates `aria-selected`/`tabindex`/`data-state` as the selection changes.
`color` (`primary`, the default look, or `neutral`) tints the `pill` and `text` variants. Panels
are `role="tabpanel"` boxes that the hook shows/hides; there is no sliding transition,
`transition` is exposed as `data-transition` for apps that style it (and `loop` runs the
canvas demo where the panels come in from the left or from below by themselves). `bordered`, `overlap` and
`grow` are kept for compatibility and have no visual effect.

Under the Midone palette (`data-palette="midone"`) the `boxed` tabs are the Midone tabs: a bordered
list with no fill (`p-[3px]`), the chosen tab the white panel with the item radius (`rounded-sm`).

## A tab that stands for a hidden one

On a tall screen an app may hide a tab by CSS (`class="[@media(min-height:900px)]:hidden"`) and show the content
of two tabs together. When the hidden tab is the chosen one, no tab would look chosen. `covers` on a visible tab
names the tabs it stands for (`covers="b"` or `covers={["b", "c"]}`, names have no space; it is
`data-lu-covers="b c"`, on link tabs too):

    <.tabs id="t" selected="b">
      <:tab name="a" covers="b">A</:tab>
      <:tab name="b" class="[@media(min-height:900px)]:hidden">B</:tab>
      <:panel name="a">...</:panel>
      <:panel name="b">...</:panel>
    </.tabs>

While the chosen tab is `display: none` and a visible tab covers it, the hook marks the one that covers it
(`data-state="on"`, `aria-selected="true"` or `aria-current="page"` on a link, `tabindex="0"`, `data-lu-covering`);
the hidden one keeps `tabindex="-1"`, and the chosen name (the server's, the saved one, the one reported) is still
`b`: back on a low screen `b` is marked again. The panels of the group show together, and `aria-controls` of the
tab that covers lists them. The hook looks again when the window (or the list) changes size. Without `covers`
nothing changes. The arrows, Home and End skip a tab with `display: none`.

Every part carries `data-part`: `tabs`, `tabs-list`, `tab`, `tab-count`, `tabs-panels`, `tabs-panel`.

Additive tab attrs: `role` (pass `nil` to drop it) and `count_tone` (`acc`, `neg`...).

## `<.tabs>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `selected` | `:string` | `nil` |  |
| `variant` | `:string` | `"line"` | `line`, `underline`, `boxed`, `pill`, `text`, `segmented`, `nav`, `classic` |
| `size` | `:string` | `"md"` | `xs`, `sm`, `md` |
| `shape` | `:string` | `"rounded"` | `rounded`, `pill` - Corner shape of the `pill` variant tabs; `pill` is fully round, `rounded` (default) is 8px. |
| `density` | `:string` | `"default"` | `default`, `compact` - `compact`: the `line`, `text` and `classic` tabs are 36px high (`h-9`) with 13px text and 16px between tabs. |
| `count_style` | `:string` | `"badge"` | `badge`, `plain` - `plain`: the count of a tab is plain muted text (no badge, no background). |
| `count_shape` | `:string` | `"pill"` | `pill`, `rounded`, `badge` - `rounded`: the neutral count of a tab has 8px corners instead of the full pill. `badge`: the canvas `lu-tab .lu-badge` (18px high, `px-1.5`, 11px, 6px corners, `bg-sunken`). |
| `color` | `:string` | `nil` | `nil`, `primary`, `neutral` |
| `orientation` | `:string` | `"horizontal"` | `horizontal`, `vertical` |
| `bordered` | `:boolean` | `false` |  |
| `divider` | `:boolean` | `true` | `false` drops the line under the tab list (`border-b`) of the `line` and `classic` variants, e.g. tabs inside a `page_header` that already has its own rule. |
| `overlap` | `:boolean` | `false` |  |
| `grow` | `:boolean` | `false` |  |
| `transition` | `:string` | `"left"` | `left`, `up`, `none` |
| `loop` | `:boolean` | `false` | The canvas demo (`variant="line"`, up to 3 tabs): the indicator slides under the tabs, the tab text follows it and the panels come in (`transition` left or up) every 6s, by themselves. |
| `loop_widths` | `:list` | `~c"nnn"` | `loop`: the widths in px of the tabs (set them yourself, e.g. `class="w-[110px]"`) to place the indicator; the gap is the 22px of the line list. |
| `on_change` | `:any` | `nil` |  |
| `soon_label` | `:string` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `list_class` | `:any` | `nil` |  |
| `panels_class` | `:any` | `nil` |  |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:panel>` - attrs: `name` (required), `class`
- `<:tab>` (required) - attrs: `name`, `active`, `disabled`, `count`, `overdue`, `count_tone`, `patch`, `navigate`, `href`, `replace`, `soon`, `covers`, `role`, `aria-selected`, `title`, `id`, `class`, `phx-click`, `phx-target`, `phx-value-id`, `phx-value-name`
- `<:trailing>` - Something at the end of the tab row (a date range, the actions); not a tab. Horizontal tabs.

## Implement / change

- Source: `lib/ledger_ui/components/tabs.ex`
- Tests:
  - `test/ledger_ui/components/board_gaps_026_test.exs`
  - `test/ledger_ui/components/board_gaps_test.exs`
  - `test/ledger_ui/components/midone_skin_test.exs`
  - `test/ledger_ui/components/tabs_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/tabs.js`
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
