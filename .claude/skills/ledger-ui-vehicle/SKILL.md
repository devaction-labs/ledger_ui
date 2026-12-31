---
name: ledger-ui-vehicle
description: >-
  Working on the Ledger UI component vehicle (vehicle, vehicle_load, vehicle_card) in the ledger_ui repo: A vehicle drawn by its type (`vehicle/1`), the truck with its load bays (`vehicle_load/1`) and the card of a vehicle on a trip (`vehicle_card/1`).
disable-model-invocation: true
---

# LedgerUI.Components.Vehicle

Components: `<.vehicle>`, `<.vehicle_load>`, `<.vehicle_card>`. Source: `lib/ledger_ui/components/vehicle.ex`.

## How it works

A vehicle drawn by its type (`vehicle/1`), the truck with its load bays (`vehicle_load/1`) and the card of a vehicle on a trip (`vehicle_card/1`).

- Source: `lib/ledger_ui/components/vehicle.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Vehicle`).
- Hooks: none, nothing to import in JS.

## Use

A vehicle drawn by its type (`vehicle/1`), the truck with its load bays (`vehicle_load/1`) and the
card of a vehicle on a trip (`vehicle_card/1`).

    <.vehicle type="semi" tone="green" width={220} />
    <.vehicle type="van" view="top" tone="accent" width={20} label="Van QXT-7A09" />

    <.vehicle_load
      id="load"
      type="semi"
      cols={5}
      selected={@bay}
      on_select="select_bay"
      bays={[
        %{id: "A1", weight: "480 kg", detail: "SSA-FEC"},
        %{id: "A2", weight: "500 kg", state: "available"}
      ]}
    />

    <.vehicle_card
      id="v-14672987"
      title="FT-204"
      from="Salvador"
      to="Feira de Santana"
      type="semi"
      status="Em rota"
      status_color="success"
      live
      progress={64}
      selected={@vehicle == "FT-204"}
      on_select={JS.push("select_vehicle", value: %{id: "FT-204"})}
    />

## The drawing

`type` is `semi`, `truck`, `van`, `pickup`, `car`, `motorcycle` or `bus`. `view="side"` is the profile
(it faces left; `facing="right"` mirrors it) and `view="top"` the vehicle seen from above, facing up, which
is what `<.map_tracker>` turns to the direction of the road. `tone` paints the body; the box of a `semi`, a
`truck` and a `motorcycle` stays white. `width` is in pixels and the height follows.

The SVG is drawn on the server, with no image and no hook. Without `label` it is decorative (`aria-hidden`).

## Load bays

Each bay is `%{id, label, weight, detail, state}`; `label` defaults to the `id`, `state` is `"filled"` (the
default), `"available"` or `"blocked"`. They fill the box row by row, `cols` per row, so the number of bays and
of rows comes from your data. With `on_select` (an event name, sent with `%{"id" => id}`, or a function that takes the
id and returns a `JS`) each bay is a button, except the blocked ones. In a box narrower than 720px (460px for the `truck`) the vehicle scrolls
sideways instead of shrinking until the text cannot be read. With more than three rows the `detail` is left out.

## `<.vehicle>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `type` | `:string` | `"truck"` | `semi`, `truck`, `van`, `pickup`, `car`, `motorcycle`, `bus` |
| `view` | `:string` | `"side"` | `side`, `top` |
| `tone` | `:string` | `"white"` | `accent`, `blue`, `chart-1`, `chart-2`, `chart-3`, `chart-4`, `chart-5`, `cyan`, `gray`, `green`, `info`, `neg`, `neutral`, `orange`, `pos`, `red`, `violet`, `warn`, `white`, `yellow` - The colour of the body. |
| `facing` | `:string` | `"left"` | `left`, `right` - For `view="side"`. |
| `width` | `:integer` | `nil` | In pixels; the height follows. `nil` takes the width of the parent. |
| `label` | `:string` | `nil` | The accessible name. Without it the drawing is hidden. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.vehicle_load>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` (required) | `:string` |  |  |
| `type` | `:string` | `"semi"` | `semi`, `truck` |
| `tone` | `:string` | `"white"` | `accent`, `blue`, `chart-1`, `chart-2`, `chart-3`, `chart-4`, `chart-5`, `cyan`, `gray`, `green`, `info`, `neg`, `neutral`, `orange`, `pos`, `red`, `violet`, `warn`, `white`, `yellow` - The colour of the cab. |
| `bays` (required) | `:list` |  | `%{id, label, weight, detail, state}`, row by row. |
| `cols` | `:integer` | `5` | Bays per row. |
| `selected` | `:any` | `nil` | The `id` of the selected bay. |
| `on_select` | `:any` | `nil` | Event sent with `%{"id" => id}`, or a function `fn id -> %JS{} end`. |
| `target` | `:any` | `nil` | `phx-target` of `on_select`. |
| `label` | `:string` | `nil` | The accessible name of the bays (default: "Load"). |
| `available_label` | `:string` | `nil` |  |
| `blocked_label` | `:string` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"`, `"pt_BR"` or `"es"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

## `<.vehicle_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `nil` |  |
| `title` (required) | `:string` |  | The plate, the fleet number or the trip. |
| `from` | `:string` | `nil` |  |
| `to` | `:string` | `nil` |  |
| `type` | `:string` | `"truck"` | `semi`, `truck`, `van`, `pickup`, `car`, `motorcycle`, `bus` |
| `tone` | `:string` | `"white"` | `accent`, `blue`, `chart-1`, `chart-2`, `chart-3`, `chart-4`, `chart-5`, `cyan`, `gray`, `green`, `info`, `neg`, `neutral`, `orange`, `pos`, `red`, `violet`, `warn`, `white`, `yellow` |
| `status` | `:string` | `nil` |  |
| `status_color` | `:string` | `"neutral"` | `neutral`, `primary`, `success`, `error`, `warning`, `info` |
| `live` | `:boolean` | `false` | A pulsing dot in the status. |
| `progress` | `:any` | `nil` | 0 to 100: the bar and the percentage. |
| `selected` | `:boolean` | `false` |  |
| `on_select` | `:any` | `nil` | Event name or `JS`: the whole card becomes a button. Give the event its value with `JS.push/2`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - More lines, under the bar (the ETA, the driver).

## Implement / change

- Source: `lib/ledger_ui/components/vehicle.ex`
- Tests:
  - `test/ledger_ui/components/vehicle_test.exs`
- Hook files: none
- i18n files:
  - `lib/ledger_ui/i18n/en.ex`
  - `lib/ledger_ui/i18n/pt_br.ex`

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
