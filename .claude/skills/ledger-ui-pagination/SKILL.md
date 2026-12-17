---
name: ledger-ui-pagination
description: >-
  Working on the Ledger UI component pagination (pagination) in the ledger_ui repo: Pagination: the canvas pager (`shape` `canvas`, `rounded` or `pill`) or the classic bar of buttons (`shape="classic"`), in three sizes.
disable-model-invocation: true
---

# LedgerUI.Components.Pagination

Components: `<.pagination>`. Source: `lib/ledger_ui/components/pagination.ex`.

## How it works

Pagination: the canvas pager (`shape` `canvas`, `rounded` or `pill`) or the classic bar of buttons (`shape="classic"`), in three sizes. Styled only with Tailwind utilities; every part carries `data-part` (`pagination`, `pagination-page`, `pagination-arrow`, `pagination-ellipsis`, `pagination-footer`, `pagination-summary`, `pagination-size`...).

- Source: `lib/ledger_ui/components/pagination.ex`
- Hooks: none (JS commands only).

## Install

- Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
- Components: `use LedgerUI` imports them (or `import LedgerUI.Components.Pagination`).
- Hooks: none, nothing to import in JS.

## Use

Pagination: the canvas pager (`shape` `canvas`, `rounded` or `pill`) or the classic bar of
buttons (`shape="classic"`), in three sizes. Styled only with Tailwind utilities; every part
carries `data-part` (`pagination`, `pagination-page`, `pagination-arrow`, `pagination-ellipsis`,
`pagination-footer`, `pagination-summary`, `pagination-size`...).

    <.pagination page={@page} total_pages={10} patch={&"/orders?page=#{&1}"} />
    <.pagination page={@page} total_pages={10} on_change="paginate" shape="pill" />

Each page is a link when `patch`, `navigate` or `href` is given (a function from the page number
to a path); otherwise a button pushing `on_change` with `%{"page" => "3"}` (to `target`). With
neither, the pager is display-only (plain `span`s). Pages far from the current one collapse
into `…`: `siblings` pages on each side of the current one and `boundaries` at each end.

A list footer: `total_entries` and `page_size` add the "Showing 1–15 of 128" summary (and work
out `total_pages`), `page_sizes` a rows-per-page select in its own `<form>` pushing
`on_page_size` with `%{"page_size" => "30"}`. With a summary, a select or an `:aside` the root
is a `lu-row` around the pages.

The canvas shapes style `> span`, so interactive pages are `span`s holding the
button or link. `summary` defaults to "Showing %{first}–%{last} of %{total}" when
`total_entries` is given; an explicit `summary` is shown as-is without it.
Accessibility, rendered server-side: the current page carries `aria-current="page"` (on the
link/button, or on the `span` when the pager is display-only), every page and arrow has an
`aria-label` (`page_label`, `prev_label`, `next_label`), the summary is `role="status"`.
`shape="rounded"` follows the canvas: 8px corners on the pages and arrows and, with `total_entries`
and no `summary`, the short summary "1–8 of 120 <summary_label>" (`pagination.summary_short`). It has
no page size select unless `page_sizes` is given.
`shape="classic"` is an addition to the README.

`shape="compact"` is the pager of long lists: the previous arrow, `page / total` in mono and the
next arrow (no page numbers), e.g. `‹ 1 / 8.775 ›`. With one page both arrows are disabled
(`aria-disabled="true"`). The current page text carries `aria-current="page"`.

Numbers in the summary and in the compact pager use the thousands separator of the locale
(`105.299` in `pt_BR`, `105,299` in `en`). Without `summary` the summary is the translated
`pagination.summary` ("Mostrando 1–15 de 128" in `pt_BR`). To put text from the app in front
(`1 selecionado ·`) write it in the `summary` template: `summary="1 selecionado · %{shown} de %{total}"`.

`page_size_at` places the page size select: `end` (default, after the pages), `summary` (right
after the summary) or `before` (before the pages). With an `id`, the select's form is
`"#{id}-size-form"` and the select `"#{id}-page-size"`.

## `<.pagination>`

| Attr | Type | Default | Values / notes |
|---|---|---|---|
| `page` (required) | `:integer` |  |  |
| `total_pages` | `:integer` | `nil` |  |
| `total_entries` | `:integer` | `nil` |  |
| `page_size` | `:integer` | `nil` |  |
| `page_sizes` | `:list` | `[]` |  |
| `on_page_size` | `:any` | `nil` |  |
| `summary` | `:string` | `nil` |  |
| `summary_label` | `:string` | `nil` | `shape="rounded"` with `total_entries`: the noun after the short summary ("1–8 of 120 orders"); the template can use `%{label}`. |
| `page_size_label` | `:string` | `nil` |  |
| `page_size_aria` | `:string` | `nil` |  |
| `siblings` | `:integer` | `1` |  |
| `boundaries` | `:integer` | `1` |  |
| `patch` | `:any` | `nil` |  |
| `navigate` | `:any` | `nil` |  |
| `href` | `:any` | `nil` |  |
| `on_change` | `:any` | `nil` |  |
| `target` | `:any` | `nil` |  |
| `divided` | `:boolean` | `false` |  |
| `loop` | `:boolean` | `false` | The animated mock: pages 1-4 take the current look in turn (give `page={0}`). |
| `shape` | `:string` | `"canvas"` | `canvas`, `rounded`, `pill`, `classic`, `compact` |
| `variant` | `:string` | `nil` | `nil`, `canvas`, `rounded`, `pill`, `classic`, `compact` - The same as `shape`; it wins when given. |
| `size` | `:string` | `"md"` | `sm`, `md`, `lg` |
| `arrows` | `:boolean` | `true` |  |
| `page_size_at` | `:string` | `"end"` | `end`, `summary`, `before` - Where the page size select goes: `end` (after the pages), `summary` (right after the summary) or `before` (before the pages). |
| `arrows_at` | `:string` | `"end"` | `end`, `sides` - Where the arrows go in the canvas pager: `end` (the bundle: both after the pages) or `sides` (previous before the pages, next after them, as in the classic bar). |
| `prev_label` | `:string` | `nil` |  |
| `next_label` | `:string` | `nil` |  |
| `page_label` | `:string` | `nil` |  |
| `page_attrs` | `:any` | `nil` | Function from a page number (or `:ellipsis`) to extra attrs (`%{style: ..., class: ...}`) of its item, e.g. for staggered animations. |
| `class` | `:any` | `nil` |  |
| `locale` | `:string` | `nil` | `"en"` or `"pt_BR"`; default: the process locale, the app config, `"en"` (see `LedgerUI.I18n`). |

Any other HTML/phx attribute goes to the root element.

Slots:

- `<:aside>`

## Implement / change

- Source: `lib/ledger_ui/components/pagination.ex`
- Tests:
  - `test/ledger_ui/components/midone_skin_test.exs`
  - `test/ledger_ui/components/pagination_test.exs`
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
