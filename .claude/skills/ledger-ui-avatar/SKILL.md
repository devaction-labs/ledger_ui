---
name: ledger-ui-avatar
description: >-
  Working on the Ledger UI component avatar (avatar, avatar_group) in the ledger_ui repo: Avatars: an image or initials in a rounded square, a circle, a squircle or any mask shape, with a status dot, a gradient ring, and stacked in groups.
disable-model-invocation: true
---

# LedgerUI.Components.Avatar

Components: `<.avatar>`, `<.avatar_group>`. Source: `lib/ledger_ui/components/avatar.ex`.

## How it works

Avatars: an image or initials in a rounded square, a circle, a squircle or any mask shape, with a status dot, a gradient ring, and stacked in groups.

- Source: `lib/ledger_ui/components/avatar.ex`
- Hooks: `LedgerUI.AvatarMore`

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Avatar`).
- Hook `LedgerUI.AvatarMore` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.

## Use

Avatars: an image or initials in a rounded square, a circle, a squircle or any mask shape, with a
status dot, a gradient ring, and stacked in groups.

    <.avatar name="Ana Souza" color="auto" size="md" status="online" />
    <.avatar initials="jd" color="info" variant="soft" />
    <.avatar src="/images/jane.jpg" alt="Jane" gradient="sky-blue" size="lg" />
    <.avatar kind="assistant" size="md" />

    <.avatar_group more={3} size="sm">
      <.avatar :for={user <- @users} name={user.name} color="auto" size="sm" ring />
    </.avatar_group>

Without `color` or `tone` the avatar is the Panelo one: a rounded square (radius 25%: 7px at 28px), initials 9px/600, the initials in 600 on a pastel
tone picked by the name (the same name, the same tone); `tone` (`blue green yellow orange violet
cyan red gray`) chooses it. `size` takes the names (`3xs` 16px, `2xs` 20px, `xs` 24px, `xs-plus`
26px, `sm` 22px, `md` 28px (default), `lg` 32px, `xl` 56px, `2xl` 72px) or any number of pixels
(`"44"`). A `color` (`neutral`, `primary`...) keeps the filled look. The legacy palette of the canvas is available with `color` `t1`..`t5`
(pastel tones), and `color="none"` leaves only the base face. `variant="mono"` is the dense
table avatar: initials in the mono font on a ring. Styled only with Tailwind utilities.

## `<.avatar>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `src` | `:string` | `nil` |  |
| `alt` | `:string` | `nil` | The picture's text; the `name` when not given. |
| `initials` | `:string` | `nil` | Shown (upper-cased) when there is no `src`. |
| `name` | `:string` | `nil` | Gives the initials (first and last word) and `color="auto"` (a palette colour picked by the name, the same for the same name; with `variant="soft"` it is the pastel tone). |
| `icon` | `:string` | `nil` | An icon drawn on the sunken face. |
| `kind` | `:string` | `nil` | `nil`, `company`, `customer`, `supplier`, `assistant`, `invite` |
| `size` | `:any` | `"md"` | A size name or a number of pixels (`40`, `"40"`). Free-form: the names are a convenience, any pixel count works. |
| `shape` | `:string` | `"rounded"` | `circle`, `square`, `rounded`, `squircle`, `reuleaux-triangle`, `diamond`, `hexagon`, `hexagon-2`, `octagon`, `star`, `star-2`, `heart` - `rounded` (default) is the Panelo square with radius 25% (7px at 28px, 5px at 20px); `circle` only on request. |
| `tint` | `:string` | `nil` | CSS color for the initials' background (white text). |
| `background` | `:string` | `nil` | Any CSS `background` for the face (white text). |
| `tone` | `:string` | `nil` | `nil`, `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - A pastel tone for the face (`bg-tone-*-bg` with `text-tone-*-fg`). Without `tone` and `color` it is picked from the name. |
| `color` | `:string` | `nil` | `nil`, `auto`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error`, `t1`, `t2`, `t3`, `t4`, `t5`, `none` - A filled colour (`neutral` is the black face). `nil` (default): the pastel `tone`, or one picked from the name. |
| `variant` | `:string` | `"solid"` | `solid`, `soft`, `bordered`, `skeleton`, `mono` |
| `status` | `:any` | `nil` | Presence (`online`, `away`, `busy`, `offline`) or a tone; `nil`/`false` shows no dot. |
| `status_position` | `:string` | `nil` | `nil`, `bottom-left`, `bottom-right`, `top-left`, `top-right` |
| `ping` | `:boolean` | `false` | Animates the status dot. |
| `ring` | `:any` | `false` | `true`, `1`, `2` or `4`. |
| `speak` | `:boolean` | `false` | Speaking: a 2px page-colour gap, a 4px accent ring that pulses (`mo-speak`). |
| `ring_color` | `:string` | `nil` | `nil`, `white`, `panel`, `neutral`, `primary`, `secondary`, `info`, `success`, `warning`, `error` |
| `face_class` | `:any` | `nil` |  |
| `gradient` | `:string` | `nil` | `nil`, `sky-blue`, `amber-orange`, `pink-rose`, `purple-orange`, `green-fuchsia`, `purple-indigo`, `fuchsia-pink` |
| `style` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - Replaces the initials (an icon, a counter).

## `<.avatar_group>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `pulse` | `:boolean` | `false` |  |
| `overlap` | `:string` | `"5"` | `5`, `2`, `3`, `7`, `auto` - How much the avatars overlap: `5` (default) is 5px; `2` and `auto` are 28% of the size, `3` and `7` add a px gap. |
| `people` | `:list` | `nil` | The people as maps (`%{name: "Ana Nogueira", src: nil, tone: "blue"}`; `:initials` also works): the group draws one avatar per person, the first `max` of them. Use the slot for anything else. |
| `max` | `:integer` | `nil` | With `people`: shows this many avatars and the rest as `+N` (violet). With `id` the `+N` opens the list of the others. |
| `more` | `:integer` | `nil` | Draws a "+N" avatar at the end. |
| `hidden` | `:list` | `nil` | The people that did not fit (maps with `:name`, optional `:src`). Needs `id`. |
| `id` | `:string` | `nil` |  |
| `size` | `:any` | `"md"` | An avatar size name or a number of pixels (free-form, like `avatar` `size`). |
| `spread` | `:boolean` | `false` |  |
| `ring_color` | `:string` | `"white"` | `white`, `panel` |
| `label` | `:string` | `nil` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>`

## Implement / change

- Source: `lib/ledger_ui/components/avatar.ex`
- Tests:
  - `test/ledger_ui/components/avatar_test.exs`
- Hook files:
  - `priv/static/ledger_ui/hooks/avatar_more.js`
- i18n files: none, this module has no `LedgerUI.I18n` texts

Steps (details in `CONVENTIONS.md`):

1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `mix run scripts/gen_skills.exs` to refresh the skills.
