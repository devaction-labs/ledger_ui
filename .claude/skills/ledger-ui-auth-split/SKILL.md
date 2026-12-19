---
name: ledger-ui-auth-split
description: >-
  Working on the Ledger UI component auth_split (auth_split, auth_page, auth_art, oauth_button, auth_sent, auth_alert, auth_submit) in the ledger_ui repo: The sign in and sign up screen in two halves, as the canvas draws it: on the left a centered column (the brand mark, the title and subtitle, the `:providers` buttons and the divider, the form and a line under it) and, on the right, either a picture filling its half with a testimonial over its lower part or the `:aside` panel (tray background, content centered: a badge, a headline, a KPI card).
disable-model-invocation: true
---

# LedgerUI.Components.AuthSplit

Components: `<.auth_split>`, `<.auth_page>`, `<.auth_art>`, `<.oauth_button>`, `<.auth_sent>`, `<.auth_alert>`, `<.auth_submit>`. Source: `lib/ledger_ui/components/auth_split.ex`.

## How it works

The sign in and sign up screen in two halves, as the canvas draws it: on the left a centered column (the brand mark, the title and subtitle, the `:providers` buttons and the divider, the form and a line under it) and, on the right, either a picture filling its half with a testimonial over its lower part or the `:aside` panel (tray background, content centered: a badge, a headline, a KPI card).

- Source: `lib/ledger_ui/components/auth_split.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.AuthSplit`).
- Hooks: none, nothing to import in JS.

## Use

The sign in and sign up screen in two halves, as the canvas draws it: on the left a centered column (the
brand mark, the title and subtitle, the `:providers` buttons and the divider, the form and a line under
it) and, on the right, either a picture filling its half with a testimonial over its lower part or the
`:aside` panel (tray background, content centered: a badge, a headline, a KPI card).

    <.auth_split title="Criar conta" subtitle="Preencha seus dados." src={~p"/images/auth.jpg"}>
      <:brand><img src={~p"/images/logo.svg"} width="28" /> Acme</:brand>
      <:providers>
        <.oauth_button provider="google" href={~p"/auth/google"}>Google</.oauth_button>
      </:providers>
      <.form for={@form} phx-submit="save">...</.form>
      <:quote author="Marina Costa" role="Gerente" rating={5}>Em uma semana a equipe inteira estava usando.</:quote>
      <:footer>Já tem conta? <.link navigate={~p"/users/log-in"}>Entrar</.link></:footer>
    </.auth_split>

The picture is `src` or the `:art` slot; without either and without `:aside`, the form takes the
whole card. The `:panel` slot puts a flat black panel on the left (the Panelo sign up: the brand, a headline and
`<.stepper variant="list">`); then the form half has `padding 60px 80px` and a centered title.
`variant`: `card` (default, the framed app) or `full` (the whole screen). The
`:brand` slot is the content of the 40px brand tile (`brand_href` makes it a link); `oauth_button`
takes `block` for the full-width provider button of the canvas.
For the canvas-v2 screen (brand tile, tinted art with floating cards) see `auth_page/1` and
`auth_art/1`. Under 1024px the right half goes away. The other states of the screen: `auth_sent/1` (link sent),
`auth_alert/1` (errors) and `auth_submit/1` (sending).

`variant="panel"` is the split card with the art panel: see `auth_split/1`.

## `<.auth_split>`

The sign in / sign up / recovery screen in two halves (see the moduledoc for `card` and `full`).

## `variant="panel"`

The split card of the canvas (page 16.1, second row): the page is `bg-app` with the content centered, a
strip (`:top`) and a line (`:page_footer`) OUTSIDE the card, and a 1040px card (`max-width: 100%`) in two
columns, `480px | 1fr`. The art panel is on the LEFT, inside the card (rounded, `bg-sunken`, dotted
background, the scene, the `:art_title` and the `:art_text`); the form is on the right (title, `subtitle`,
`:providers` and the divider, the form, `:footer`). Under 1024px the art panel goes away and the card is
one column; the strip and the line stay. The card is flat: a 1px ring and `shadow-md`, no glow.

The art is the `secure` scene (`LedgerUI.Components.Illustration.scene/1`); an `:art` slot replaces it.
`src` and `:quote` do not apply to `panel` (nor `:brand`, `:aside` and `:panel`, which belong to `card` and
`full`): the brand goes in the `:top` strip. `form_width` is the max width of the form (default 380).

    <.auth_split variant="panel" title="Bem-vindo de volta" subtitle="Entre no painel da Bom Preço Distribuidora.">
      <:top>
        <.logo name="Ledger" tone="mono" size={28} />
        <span>Novo por aqui? <.link navigate={~p"/users/register"}>Criar conta</.link></span>
      </:top>
      <:providers>
        <.oauth_button provider="google" block>Entrar com Google</.oauth_button>
      </:providers>
      ...form...
      <:art_title>Sua empresa protegida em cada acesso.</:art_title>
      <:art_text>Verificação em duas etapas, conexão criptografada e registro de cada entrada.</:art_text>
      <:art_chip top="238px" left="0">
        <span class="grid size-[30px] place-items-center rounded-[8px] bg-pos-soft text-pos">
          <.icon name="shield" size="sm" />
        </span>
        <span><b>Conexão protegida</b><small>criptografada · TLS 1.3</small></span>
      </:art_chip>
      <:page_footer>
        Ao entrar, você concorda com os <a href="/termos">termos</a> e a <a href="/privacidade">política de privacidade</a>.
      </:page_footer>
    </.auth_split>

`:lead` is the content above the title (the "Voltar para o login" link, or the 44px icon tile of the code
screen). The chip's icon sits in a 30px tile in `pos-soft` / `pos` (`shield`, `lock`, `key`, `check-circle` in the
four flows); its `<b>` is the 14px title and its `<small>` the muted line. Inside the form,
`<.button color="mono" size="lg" class="w-full">` is the main button, and a row with the checkbox and a
link (`justify-between`) is the "Manter conectado / Esqueci a senha" line.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `title` | `:string` | `nil` | Plain title; the `:heading` slot replaces it. |
| `subtitle` | `:string` | `nil` |  |
| `src` | `:string` | `nil` |  |
| `alt` | `:string` | `""` |  |
| `variant` | `:string` | `"card"` | `card`, `full`, `panel` - `card` (the framed app), `full` (the whole screen) or `panel` (the split card with the art panel on the left, see `auth_split/1`). With `panel`, `src`, `:quote`, `:brand`, `:aside` and `:panel` do not apply. |
| `glow` | `:boolean` | `false` | Deprecated: the canvas has no glow; ignored. |
| `divider_label` | `:string` | `nil` |  |
| `brand_href` | `:string` | `nil` | Makes the brand mark a link. |
| `form_width` | `:integer` | `nil` | The width of the form column in px (default 360). Sets `--lu-auth-form-w` on the form column. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:art>`
- `<:art_chip>` - attrs: `top`, `right`, `left`, `bottom` - `variant="panel"` only: a floating card over the scene (like the `:chip` of `auth_art/1`), placed inside the 400x300 stage with `top`/`left`/`right`/`bottom`. It fades in at 40% of the 7s cycle of the `secure` scene.
- `<:art_text>` - `variant="panel"` only: the paragraph under the `:art_title`.
- `<:art_title>` - `variant="panel"` only: the `<h2>` under the scene, in the art panel.
- `<:aside>`
- `<:brand>`
- `<:footer>`
- `<:heading>` - The title with markup (highlight, `<br>`); replaces `title`.
- `<:inner_block>` (required)
- `<:lead>` - `variant="panel"` only: what sits ABOVE the title, in the form column (the back link of the recovery screen, the 44px icon of the code screen). The column's 16px gap separates it from the title.
- `<:page_footer>` - The bottom of the form half (terms, privacy, help), small muted text. With `variant="panel"`: a centered line OUTSIDE the card, below it.
- `<:panel>` - A flat black panel on the left half (the same in both themes; no gradient, no texture): the brand, a title and `stepper variant="list"`. Its content is centered; it goes away under 1024px. With it the form half centers its title (20px) and the subtitle.
- `<:providers>`
- `<:quote>` - attrs: `author`, `role`, `rating` - The testimonial over the picture. It does not apply to `variant="panel"`.
- `<:top>` - A strip over the form half (brand on the left, a link on the right). With `variant="panel"`: a strip OUTSIDE the card, above it, 1040px wide.

## `<.auth_page>`

The sign in / sign up / recovery screen of the canvas: on the left the brand, a
centered column (max 380px, `inner_block`) and a footer line; on the right the rounded art
(`:art`, see `auth_art/1`). It fills its parent (`height: 100%`), so give the parent the screen's
height.

    <.auth_page brand="Ledger">
      <h1>Entrar no Ledger</h1>
      <p class="sub">Pedidos, notas e financeiro num lugar só.</p>
      ...fields...
      <:footer><span>© 2026 Acme</span><span>Privacidade · Termos</span></:footer>
      <:art><.auth_art id="login-art">...</.auth_art></:art>
    </.auth_page>

With `on_submit` or `on_change` the column is a `<form>` (the layout is the same), so the fields
validate and submit through LiveView.

Inside the column use `<h1>`, `<p class="sub">` and a `<div class="or">ou com e-mail</div>`
divider: the column styles them with descendant utilities. Under 1024px there is one column and the
art goes away.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `brand` | `:string` | `"Ledger"` | The product name beside the mark. |
| `mark` | `:string` | `"L"` | The letter (or text) inside the brand tile. |
| `form_id` | `:string` | `nil` | Id of the column's `<form>` (with `on_submit`/`on_change`). Default: the `id` of the page plus `-form`; with `on_change` and no id at all the form gets `phx-ignore-missing-id`. |
| `on_submit` | `:any` | `nil` | Makes the column a `<form>` with this `phx-submit`. |
| `on_change` | `:any` | `nil` | Makes the column a `<form>` with this `phx-change`. |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:art>` - The right half; usually `auth_art/1`.
- `<:footer>` - The line under the column: one `<span>` per side (copyright, links).
- `<:inner_block>` (required) - The form column: title, fields, buttons.

## `<.auth_art>`

The art half of `auth_page/1`: the mountain landscape (`Illustration.summit/1`), floating `:chip`
cards and a glass `:quote`. The landscape paints with the `--lu-hero-*` tokens, so it follows the
theme (light, dark, palette).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `id` | `:string` | `"auth-art"` | Prefix of the SVG's gradient ids; one per page. |
| `tone` | `:string` | `"teal"` | Kept for compatibility and ignored: the palette follows the theme (free-form, not an enum). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:chip>` - attrs: `top`, `right`, `left`, `bottom` - A floating card over the picture (`top`, `right` in px or any CSS length).
- `<:quote>` - attrs: `author` (required), `role`, `initials`, `tone` - The glass testimonial at the bottom.

## `<.oauth_button>`

A sign in button for an identity provider: the icon and the label, as a link (`href`) or a button.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `provider` | `:string` | `nil` | `nil`, ``, `google`, `apple`, `github` |
| `href` | `:string` | `nil` |  |
| `block` | `:boolean` | `false` | The full-width provider button (`size="lg"`, the whole row). |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `type`, `disabled`, `form`, `name`, `value`.

Slots:

- `<:icon>`
- `<:inner_block>` (required)

## `<.auth_sent>`

The "link sent" block: a tile with a mail icon and the message beside it (`role="status"`).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:icon>`
- `<:inner_block>` (required)

## `<.auth_alert>`

The notice on top of a form with errors: a cross icon and the message (`role="alert"`).

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:inner_block>` (required)

## `<.auth_submit>`

The form's submit button, full width and accent. With `loading` it disables itself and shows the spinner.

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `loading` | `:boolean` | `false` |  |
| `loading_label` | `:string` | `nil` |  |
| `type` | `:string` | `"submit"` | `button`, `submit`, `reset` |
| `class` | `:any` | `nil` |  |

Any other HTML/phx attribute goes to the root element, including `disabled`, `form`, `name`, `value`.

Slots:

- `<:inner_block>` (required)

## Implement / change

- Source: `lib/ledger_ui/components/auth_split.ex`
- Tests:
  - `test/ledger_ui/api_consistency_test.exs`
  - `test/ledger_ui/components/auth_split_test.exs`
  - `test/ledger_ui/components/illustration_test.exs`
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
