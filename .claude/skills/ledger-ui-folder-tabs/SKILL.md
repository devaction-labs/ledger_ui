---
name: ledger-ui-folder-tabs
description: >-
  Working on the Ledger UI component folder_tabs (folder_tabs) in the ledger_ui repo: Folder tabs (Aurora): every tab is an SVG shaped like a folder tab (rounded top, the right side sloping down in a curve), overlapping the next one.
disable-model-invocation: true
---

# LedgerUI.Components.FolderTabs

Components: `<.folder_tabs>`. Source: `lib/ledger_ui/components/folder_tabs.ex`.

## How it works

Folder tabs (Aurora): every tab is an SVG shaped like a folder tab (rounded top, the right side sloping down in a curve), overlapping the next one. The active tab takes the colour of the panel and merges with it (the panel loses its top-left corner); the inactive ones are solid colours that fade (a tone for the first one, a translucent one for the others, and a lighter one on hover, all `color-mix` of `bg-panel` and `ink` evaluated where the tab is drawn). From the second inactive tab onward the tone is translucent (`ink` 5% over transparent) and the tab is clipped by the curve of the previous one).

- Source: `lib/ledger_ui/components/folder_tabs.ex`
- Hooks: `LedgerUI.FolderTabsFit`, `LedgerUI.Tabs`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.FolderTabs`).
- Hook `LedgerUI.FolderTabsFit` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.
- Hook `LedgerUI.Tabs` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Folder tabs (Aurora): every tab is an SVG shaped like a folder tab (rounded top, the right side
sloping down in a curve), overlapping the next one. The active tab takes the colour of the panel
and merges with it (the panel loses its top-left corner); the inactive ones are solid colours that
fade (a tone for the first one, a translucent one for the others, and a lighter one on hover,
all `color-mix` of `bg-panel` and `ink` evaluated where the tab is drawn). From the second
inactive tab onward the tone is translucent (`ink` 5% over transparent) and the tab is clipped
by the curve of the previous one).

    <.folder_tabs id="painel" active={@tab} size="md" max={3} on_change="tab">
      <:tab id="geral" label="Visão geral" count={12} icon="map" />
      <:tab id="receita" label="Receita" />
      <:content>...</:content>
    </.folder_tabs>

`active` is the id of the active tab (the first one when missing). The content is the one of the
active tab, rendered by the server in the single `:content` slot (`role="tabpanel"`); the app
changes it when `active` changes.

## Changing tab

  * `on_change` (an event name): each tab is a `button` with `phx-click` and `phx-value-tab=<id>`
    (the event arrives as `%{"tab" => id}`); `target` is the `phx-target`. A `%JS{}` raises, as in
    the other components: the event carries the id of the tab.
  * `patch` on the `:tab`: the tab is a link (`<a>`, live patch) and `active` follows the URL.

Both can be used together. Switching never reloads the page.

## Keeping the chosen tab (`persist`)

With `patch` the tab is in the URL and comes back with it. With `on_change` alone the tab is UI
state that the server forgets when the user leaves the page. `persist` keeps it in the browser:
the hook stores the id of the active tab in `sessionStorage`, per route and per `id`
(`lu:tabs:<location.pathname>:<id>`, the storage of `LedgerUI.Persist`), and when the page is
mounted again with another tab active it clicks the saved one, so the `on_change` event arrives
as if the user had chosen it:

    <.folder_tabs id="painel" active={@tab} on_change="tab" persist>

    def handle_event("tab", %{"tab" => id}, socket), do: {:noreply, assign(socket, :tab, id)}

The first render shows the tab the server chose and the saved one replaces it on connect, so
keep `mount/3` cheap for the default tab. A saved tab that no longer exists is ignored. `persist`
does nothing when a `:tab` has `patch` (the URL already is the state). `data-lu-storage="local"`
on the component keeps it in `localStorage` instead.

## View transition

The active tab carries `view-transition-name: lu-tab`, so in a page that runs View Transitions
on navigation the tab slides to its new place instead of blinking. A view transition name must
be unique in the page: with two `folder_tabs` visible at once, give `view_transition={false}`
to all but one.

## Size, overflow

  * `size="md"` (default): 270×54 tabs, overlap -46px, 52px of left padding. `size="sm"`: 220×44,
    -38px, 40px. The `sm` path is the one of the Aurora board (the same curve, narrower).
  * `max`: the number of tabs that show. The others go into a `+N` button that opens a
    `dropdown` of the remaining tabs. When the active tab is among them, it takes the place of the
    last visible tab (the tab it replaces goes to the menu), so the active tab is always seen.

## Fitting the container (`max={:auto}`)

The tabs have a fixed width, so a strip wider than its container would push the page into a
horizontal scroll. `max={:auto}` makes the strip follow the container, in two steps (opt-in: without
it the HTML and the layout are the same as always):

  1. **Shrink.** The tabs get the same, smaller width (`--ft-w`), down to a minimum (`sm`: 160px,
     `md`: 210px, enough for ~8 characters of label; the label is truncated with an ellipsis).
     The outline is drawn in three pieces: the rounded left corner and the sloping right edge keep
     their size and only the straight middle stretches, so the curves (and the clip each tab
     gets from the previous one) stay exact at any width.
  2. **Overflow.** When the tabs do not fit even at the minimum, the last ones go into the `+N`
     menu (the same menu as `max`). The active tab is always visible: when it is one of the last,
     it takes the place of the last visible tab.

The server renders every tab and one (hidden) menu entry per tab; the hook `LedgerUI.FolderTabsFit`
(a `ResizeObserver` on the bar) measures and toggles `hidden`, so the choice follows the width of
the container without a round trip and also when it changes (a sidebar opening). The tab list
clips what does not fit (`overflow-x-clip`) and the root has `min-w-0`, so the strip never causes a
horizontal scroll in the parent, not even before the hook runs. Needs the hook (the `ledger_ui`
entries register it); an integer `max` keeps working as before.

## Markup, keyboard

The ARIA is rendered by the server: `role="tablist"` with `role="tab"` children
(`aria-selected`, roving `tabindex`, `aria-controls` when there is a `:content`) and a
`role="tabpanel"` labelled by the active tab. The SVG is `aria-hidden`. The keyboard is the hook
`LedgerUI.Tabs` (the one of `tabs/1`): ←/→ move and activate (`click` on the tab, which pushes the
event or follows the link), Home and End go to the first and the last. A bubbling `ledger:change`
event is dispatched as in `tabs/1`.

Parts: `folder-tabs`, `folder-tabs-list`, `folder-tab`, `folder-tab-count`, `folder-tabs-more`,
`folder-tabs-panel`. The colours are `bg-panel`, `ink` and `focus-ring`.

## `<.folder_tabs>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `active` | `:string` | `nil` | The id of the active tab (the first one when `nil` or unknown). |
| `size` | `:string` | `"md"` | `md`, `sm` - `md`: 270×54 tabs. `sm`: 220×44. |
| `max` | `:any` | `nil` | How many tabs show; the rest go into the `+N` menu (the active tab always shows, in the place of the last visible one). `nil`: all of them. `:auto`: the tabs shrink to a minimum width and the ones that still do not fit go into the menu, following the width of the container (see "Fitting the container"). |
| `on_change` | `:string` | `nil` | Event name sent on click, with `phx-value-tab=<id>` (`%{"tab" => id}`). Not a `%JS{}`: the event carries the id. |
| `target` | `:any` | `nil` | The `phx-target` of the `on_change` event. |
| `persist` | `:boolean` | `false` | Keeps the active tab in `sessionStorage` per route and restores it when the page is mounted again (tabs without `patch`; see "Keeping the chosen tab"). |
| `view_transition` | `:boolean` | `true` | `view-transition-name: lu-tab` on the active tab. `false` when another `folder_tabs` of the page already has it (the name must be unique). |
| `label` | `:string` | `nil` | The accessible name of the tab list (`aria-label`). |
| `class` | `:any` | `nil` | Merged into the root. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:content>` - The content of the active tab (the `tabpanel`).
- `<:tab>` (required) - attrs: `id` (required), `label` (required), `count`, `icon`, `patch`

## Implement / change

- Source: `lib/ledger_ui/components/folder_tabs.ex`
- Tests:
  - `test/ledger_ui/components/folder_tabs_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/folder_tabs_fit.js`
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
