defmodule LedgerUI.Components.TableMidoneTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Table
  import LedgerUI.Components.DataTable

  @rows [%{id: 1, n: "a"}, %{id: 2, n: "b"}]

  defp html_of(rendered), do: rendered |> rendered_to_string() |> String.replace("&amp;", "&")

  test "the table follows table.html under midone: 1rem sides, 44px header, box radius" do
    assigns = %{rows: @rows}

    html =
      html_of(~H|<.table id="t" rows={@rows} variant={nil}>
  <:col :let={r} label="N">{r.n}</:col>
</.table>|)

    assert html =~ "midone:[--tpx:1rem]"
    assert html =~ "midone:[--th-py:14px]"
    assert html =~ "midone:rounded-lg"
  end

  test "the default table has no inset or boxed classes" do
    assigns = %{rows: @rows}

    html =
      html_of(~H|<.table id="t" rows={@rows}>
  <:col :let={r} label="N">{r.n}</:col>
</.table>|)

    refute html =~ "calc(100%-2rem)"
    refute html =~ "border-spacing-y-2.5"
  end

  test "variant inset keeps the row lines and the hover fill off the panel edges" do
    assigns = %{rows: @rows}

    html =
      html_of(~H|<.table id="t" rows={@rows} variant="inset">
  <:col :let={r} label="N">{r.n}</:col>
</.table>|)

    assert html =~ "[&_tr]:bg-[length:calc(100%-2rem)_1px]"
    assert html =~ "[&_tr]:bg-[position:1rem_100%]"
    assert html =~ "[&_tbody_td]:before:inset-y-1"
    assert html =~ "[&_tbody_td:first-child]:before:rounded-s-sm"
  end

  test "variant boxed makes every row a card" do
    assigns = %{rows: @rows}

    html =
      html_of(~H|<.table id="t" rows={@rows} variant="boxed">
  <:col :let={r} label="N">{r.n}</:col>
</.table>|)

    assert html =~ "border-spacing-y-2.5!"
    assert html =~ "[&_tbody_td:first-child]:rounded-s-lg"
    assert html =~ "[&_tbody_td:last-child]:rounded-e-lg"
    refute html =~ "rounded-[18px] border border-line bg-panel"
  end

  test "data_table row_variant reaches the table" do
    assigns = %{rows: @rows}

    inset =
      html_of(~H|<.data_table id="d" rows={@rows} row_variant="inset">
  <:col :let={r} label="N">{r.n}</:col>
</.data_table>|)

    boxed =
      html_of(~H|<.data_table id="d" rows={@rows} row_variant="boxed">
  <:col :let={r} label="N">{r.n}</:col>
</.data_table>|)

    plain =
      html_of(~H|<.data_table id="d" rows={@rows}>
  <:col :let={r} label="N">{r.n}</:col>
</.data_table>|)

    assert inset =~ "calc(100%-2rem)"
    assert boxed =~ "border-spacing-y-2.5!"
    refute plain =~ "calc(100%-2rem)"
    refute plain =~ "border-spacing-y-2.5!"
  end
end
