defmodule LedgerUI.Components.DataList do
  @moduledoc """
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
  """
  use LedgerUI.Component

  # inverted row; the muted texts and the counter follow the inverse ink
  @active_class "rounded-xl bg-inverse px-3.5 text-on-inverse shadow-md [&_[data-part]_b]:bg-on-inverse/16 [&_[data-part]_code]:text-on-inverse/65 [&_[data-part]_small]:text-on-inverse/65 [&_[data-part]_time]:text-on-inverse/65"

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def data_list(assigns) do
    ~H"""
    <ul data-part="data-list" class={["m-0 list-none p-0", @class]} {@rest}>
      {render_slot(@inner_block)}
    </ul>
    """
  end

  attr :divider, :boolean, default: true, doc: "The `border-line` line under the row."
  attr :indent, :boolean, default: false, doc: "28px to the left: a sub-task."

  attr :active, :boolean,
    default: false,
    doc:
      "The selected row: `bg-inverse`, `text-on-inverse`, `shadow-md`, `aria-current=\"true\"`."

  attr :interactive, :boolean,
    default: false,
    doc: "Pointer and `bg-hover` on hover (a row that opens something)."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :status
  slot :identity

  slot :title do
    attr :sub, :string, doc: "A muted complement after the title."
  end

  slot :tags
  slot :numbers
  slot :owner

  slot :aside,
    doc:
      "The end of the row: a `<b>` counter (a small tag) and a `<small>` muted label (`37` `pedidos`)."

  def list_row(assigns) do
    ~H"""
    <li
      data-part="list-row"
      class={[
        "flex min-h-10 items-center gap-2.5 py-2 text-sm leading-5 text-ink",
        @divider && "border-b border-line-strong/60",
        @indent && "pl-7",
        @interactive && "cursor-pointer hover:bg-hover",
        @active && active_class(),
        @class
      ]}
      aria-current={@active && "true"}
      {@rest}
    >
      <span :if={@status != []} data-part="list-row-status" class="contents">
        {render_slot(@status)}
      </span>
      <span
        :if={@identity != []}
        data-part="list-row-identity"
        class="contents [&_code]:flex-none [&_code]:font-mono [&_code]:text-xs [&_code]:text-muted [&_time]:w-[108px] [&_time]:flex-none [&_time]:text-[13px] [&_time]:text-muted"
      >
        {render_slot(@identity)}
      </span>
      <span
        :for={t <- @title}
        data-part="list-row-title"
        class="min-w-0 flex-1 truncate [&_b]:font-medium"
      >
        {render_slot(t)}<small :if={t[:sub]} class="ml-1.5 text-[13px] text-muted">{t[:sub]}</small>
      </span>
      <span :if={@title == []} class="flex-1"></span>
      <span :if={@tags != []} data-part="list-row-tags" class="contents">
        {render_slot(@tags)}
      </span>
      <span
        :if={@numbers != []}
        data-part="list-row-numbers"
        class="contents [&_b]:flex-none [&_b]:text-sm [&_b]:font-normal [&_b]:text-ink [&_b]:tabular-nums [&_code]:flex-none [&_code]:font-mono [&_code]:text-xs [&_code]:text-muted [&_small]:flex-none [&_small]:text-[12.5px] [&_small]:text-muted [&_time]:flex-none [&_time]:text-[12.5px] [&_time]:text-muted"
      >
        {render_slot(@numbers)}
      </span>
      <span :if={@owner != []} data-part="list-row-owner" class="contents">
        {render_slot(@owner)}
      </span>
      <span
        :if={@aside != []}
        data-part="list-row-aside"
        class="flex flex-none items-center gap-2.5 [&_b]:flex-none [&_b]:rounded-md [&_b]:bg-sunken [&_b]:px-1.5 [&_b]:text-xs [&_b]:leading-5 [&_b]:font-medium [&_b]:tabular-nums [&_small]:flex-none [&_small]:text-xs [&_small]:text-muted"
      >
        {render_slot(@aside)}
      </span>
    </li>
    """
  end

  defp active_class, do: @active_class
end
