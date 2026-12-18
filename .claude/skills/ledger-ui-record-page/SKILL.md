---
name: ledger-ui-record-page
description: >-
  Working on the Ledger UI component record_page (record_page, record_timeline, record_group, record_event, record_card, record_toggle, record_label, record_fields, record_field, record_activity) in the ledger_ui repo: Record page: the sheet of one company or one contact, with its header, a timeline grouped by day or period and the panel of details (the blocks "Ficha da empresa" and "Ficha do contato" of the Panelo direction).
disable-model-invocation: true
---

# LedgerUI.Components.RecordPage

Components: `<.record_page>`, `<.record_timeline>`, `<.record_group>`, `<.record_event>`, `<.record_card>`, `<.record_toggle>`, `<.record_label>`, `<.record_fields>`, `<.record_field>`, `<.record_activity>`. Source: `lib/ledger_ui/components/record_page.ex`.

## How it works

Record page: the sheet of one company or one contact, with its header, a timeline grouped by day or period and the panel of details (the blocks "Ficha da empresa" and "Ficha do contato" of the Panelo direction).

- Source: `lib/ledger_ui/components/record_page.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.RecordPage`).
- Hooks: none, nothing to import in JS.

## Use

Record page: the sheet of one company or one contact, with its header, a timeline grouped by day or
period and the panel of details (the blocks "Ficha da empresa" and "Ficha do contato" of the Panelo
direction).

A company (`variant="company"`, the default): a header with a logo, the name, a line of facts and the
context chips; the `:tabs` row; the timeline (the inner block); and, in a column of 300px at the right
separated by a divider, the `:details` panel.

    <.record_page title="Signetum" subtitle="Ferramentas dev · Feira de Santana, BA">
      <:chips>
        <.tag as="span" tone="green" variant="soft">Muito forte com Livia Saris</.tag>
      </:chips>
      <:tabs>
        <.tabs id="company-tabs" variant="underline" selected="activity">
          <:tab name="activity">Atividade</:tab>
          <:tab name="mails" count={3}>E-mails</:tab>
        </.tabs>
      </:tabs>

      <.record_timeline>
        <.record_group label="Próximas" tone="orange">
          <.record_event icon="calendar" tone="orange" time="Amanhã">
            <b>7 pessoas</b> foram convidadas para uma reunião
            <:card><.record_card>Signetum × NexusPro: planejamento do rollout</.record_card></:card>
          </.record_event>
        </.record_group>
      </.record_timeline>

      <:details>
        <.record_fields>
          <.record_field icon="globe" label="Domínio">signetum.com.br</.record_field>
        </.record_fields>
        <.record_label>Sobre</.record_label>
        <p>A Signetum entrega assinatura e gestão fiscal para PMEs.</p>
      </:details>
    </.record_page>

A contact (`variant="contact"`): the header is a card with the `:avatar`, the name, the role and the
`:actions` bar; below it three columns (`:left`, the inner block and `:right`, 300px · fluid · 300px)
of `panel_card/1`.

    <.record_page variant="contact" title="Michael Ekström" subtitle="Cofundador na Lumora · Nova York">
      <:avatar><.avatar name="Michael Ekström" size="32" shape="rounded" /></:avatar>
      <:actions><.button variant="outline">Editar</.button></:actions>
      <:left>...<.panel_card /></:left>
      <.segmented id="contact-view" value="activity" options={[...]} class="w-full" />
      <:right>...</:right>
    </.record_page>

The timeline is built with `record_timeline/1` (the column), `record_group/1` (the period: a tag, a
line and a chevron), `record_event/1` (a boxed icon in the tone of the type, the people, the sentence
with the names in weight 500, the time and, below, a `record_card/1`) and `record_toggle/1` ("Mostrar 3
atividades futuras"). The details use `record_fields/1` with `record_field/1` (icon, label and value)
and `record_label/1` (the small upper case title of a block). `record_activity/1` is the row of the
activity list of a contact: an icon in a box of the tone, the type, the date and the text.

Every part carries `data-part`: `record-page`, `record-header`, `record-details`, `record-timeline`,
`record-group`, `record-event`, `record-card`, `record-fields`, `record-field`, `record-label` and
`record-activity`.

## `<.record_page>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `variant` | `:string` | `"company"` | `company`, `contact` |
| `title` (required) | `:string` |  | The name of the company or of the person. |
| `subtitle` | `:string` | `nil` | The line under the name (the sector and the city, the role). |
| `icon` | `:string` | `"building"` | `company`: the icon of the logo box (without the `:logo` slot). |
| `details_title` | `:string` | `nil` | `company`: the title of the details panel; default from `LedgerUI.I18n`. |
| `details_label` | `:string` | `nil` | `company`: the accessible name of the details panel. |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"` (see `LedgerUI.I18n`). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:actions>` - `contact`: the action bar at the right of the header.
- `<:avatar>` - `contact`: the avatar of the header.
- `<:chips>` - `company`: the context chips at the right of the header (connection, last contact).
- `<:details>` - `company`: the panel of the right column.
- `<:inner_block>` (required) - `company`: the timeline. `contact`: the center column.
- `<:left>` - `contact`: the left column (300px), cards of `panel_card/1`.
- `<:logo>` - `company`: replaces the logo box (40px, 10px corner, black).
- `<:right>` - `contact`: the right column (300px).
- `<:tabs>` - `company`: the row of tabs under the header (`tabs variant="underline"`).

## `<.record_timeline>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - `record_group/1`s, `record_event/1`s.

## `<.record_group>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  | The period: "Próximas", "Esta semana", "Ontem". |
| `tone` | `:string` | `"gray"` | `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - The events of the period.

## `<.record_event>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `icon` | `:string` | `nil` | The icon of the type of the event (in a 22px box of the tone). |
| `tone` | `:string` | `"blue"` | `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` - The colour of the type: a meeting orange, a file blue, an e-mail violet. |
| `time` | `:string` | `nil` | "Amanhã", "2 h atrás"; at the right of the row. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:card>` - A `record_card/1` under the sentence (a meeting, a comment, an e-mail).
- `<:inner_block>` (required) - The sentence; a `<b>` is a name or an object (weight 500).
- `<:people>` - An `avatar` (20px) or an `avatar_group` before the sentence.

## `<.record_card>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.record_toggle>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `type`, `disabled`.

Slots:

- `<:inner_block>` (required)

## `<.record_label>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `meta` | `:string` | `nil` | A fact at the right, not in upper case ("Fechado 2 dez"). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.record_fields>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required) - `record_field/1`s.

## `<.record_field>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `label` (required) | `:string` |  |  |
| `icon` | `:string` | `nil` |  |

Slots:

- `<:inner_block>` (required) - The value (text, tags, an avatar and a name).

## `<.record_activity>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `icon` (required) | `:string` |  |  |
| `tone` | `:string` | `"violet"` | `blue`, `green`, `yellow`, `orange`, `violet`, `cyan`, `red`, `gray` |
| `title` (required) | `:string` |  | The type: "Chamada", "Reunião". |
| `meta` | `:string` | `nil` | The date, after the type. |
| `divider` | `:boolean` | `true` |  |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` - The text of the activity.

## Implement / change

- Source: `lib/ledger_ui/components/record_page.ex`
- Tests:
  - `test/ledger_ui/components/record_page_test.exs`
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
