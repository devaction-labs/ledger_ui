defmodule LedgerUI.Components.FilterChip do
  @moduledoc """
  A filter chip with its label inside: "Status  Todos ▾". A 32px box with an 8px corner (`rounded-sm`), the
  label at the left in 13px `muted` and, after it, the control that picks the value (an `<.input>`, a `<.select>`,
  an `<.autocomplete>`, a `<.date_picker>` or a `<.filter_menu>`) with no frame of its own.

      <.filter_chip label="Status">
        <.filter_menu id="status-filter" label="Todos" groups={@groups} />
      </.filter_chip>

      <.filter_chip label="Cliente" for="client-q"><.input id="client-q" name="q" placeholder="Buscar" /></.filter_chip>

  The chip draws the only border, surface and focus ring (`focus-within`, and `border-neg` when the control
  inside is `aria-invalid`). The control is stripped by selectors on its `data-part`
  (`input`, `autocomplete-control`, `select-control`, native `select`) or on the trigger of the `filter_menu` (`data-lu-trigger`): height 30px,
  no border, no background, no shadow, no horizontal padding, no radius, 13px text. They are `!` utilities, so they
  win over the size, variant and state classes of the control, whichever the order of the CSS. The control keeps
  its own width (`class="w-40"` on the control, or `class` on the chip to give the box a width).

  With a `filter_menu` inside the chip does not shrink (`flex-none`, through `has-[...]`, so it also wins over a
  `flex-1` in `class`) and the trigger reads "Todos ⌄": the icon before the value (the funnel, or an `icon`) is
  hidden, and one chevron is drawn after it (and after the count). The count of the trigger
  (`[data-part=filter-count]`) shows only from 2 chosen values (`Análise, Autorizado  2`): with 1 value the chip
  hides it. Pass `show_count="multi"` (or `{false}`) to the `filter_menu` to have the menu itself do it. The counts
  of the groups in the open panel stay.

  The root is `data-part="filter-field"` (`filter-chip` is the item of `filter_chips/1`) and the label
  `filter-field-label`.

  It is not `filter_chips/1` (plural): that one is the row of toggle chips that narrows a list (a label, an owner),
  each one a button; this one is a field with a label, one chip per filter, and the value lives in its control.

  `for` is the `id` of the control: the label becomes a `<label for>` (a click on it focuses the control); without it
  the label is a `<span>`. The root is a `role="group"` named by the label.
  """
  use LedgerUI.Component

  # the box: 32px, 8px corner, the one border and focus ring
  @chip "inline-flex h-8 items-center gap-1.5 rounded-sm border border-line-strong bg-panel pr-2 pl-2.5 text-[13px] text-ink focus-within:border-focus-ring focus-within:shadow-focus-control has-[[aria-invalid=true]]:border-neg has-[[data-part=filter-menu]]:flex-none"

  # the control inside (the box of an input, the box of a select, the trigger of a filter_menu); `!` so the frame of the control never comes back (size, variant, state and hover classes of the kit)
  @inner "[&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:h-[30px]! [&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:min-h-0! [&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:border-0! [&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:bg-transparent! [&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:px-0! [&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:shadow-none! [&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:rounded-none! [&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:text-[13px]! [&_:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:text-ink!"

  # what is around the box: an autocomplete shrinks with the chip, a date_picker has no gap for its (hidden) values,
  # and a value that does not fit ends in an ellipsis
  @around "[&_[data-part=autocomplete]]:min-w-0! [&_[data-part=date-picker]]:gap-0! [&_input]:text-ellipsis"

  # the filter_menu trigger (the mask `url()` has no quotes: an escaped quote in this source keeps Tailwind from extracting the class): no icon before the value, one chevron after it, the count only from 2 values
  @menu "[&_[data-lu-trigger]>svg:first-child]:hidden! [&_[data-lu-trigger]_[data-part=filter-count][data-lu-n='1']]:hidden! [&_[data-lu-trigger]]:after:content-[''] [&_[data-lu-trigger]]:after:size-4 [&_[data-lu-trigger]]:after:shrink-0 [&_[data-lu-trigger]]:after:bg-current [&_[data-lu-trigger]]:after:[mask:url(data:image/svg+xml,%3Csvg%20xmlns=%27http://www.w3.org/2000/svg%27%20viewBox=%270%200%2024%2024%27%20fill=%27none%27%20stroke=%27black%27%20stroke-width=%272%27%20stroke-linecap=%27round%27%20stroke-linejoin=%27round%27%3E%3Cpath%20d=%27m6%209%206%206%206-6%27/%3E%3C/svg%3E)_center/contain_no-repeat]"

  attr :label, :string,
    required: true,
    doc: "The text inside the chip, at the left, 13px `muted`."

  attr :for, :string,
    default: nil,
    doc: "The `id` of the control: the label becomes a `<label for>`."

  attr :class, :any, default: nil, doc: "Layout (a width, `flex-1`)."
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc:
      "The control: `<.input>`, `<.select>`, `<.autocomplete>`, `<.date_picker>` or `<.filter_menu>`."

  def filter_chip(assigns) do
    ~H"""
    <div
      data-part="filter-field"
      role="group"
      aria-label={@label}
      class={[chip_class(), @class]}
      {@rest}
    >
      <label
        :if={@for}
        data-part="filter-field-label"
        for={@for}
        class="shrink-0 whitespace-nowrap text-muted"
      >{@label}</label>
      <span :if={!@for} data-part="filter-field-label" class="shrink-0 whitespace-nowrap text-muted">{@label}</span>
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp chip_class, do: cx([@chip, @inner, @around, @menu])
end
