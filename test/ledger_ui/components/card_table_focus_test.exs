defmodule LedgerUI.Components.CardTableFocusTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.CardTable

  alias Phoenix.LiveView.JS

  defp q(doc, selector), do: doc |> LazyHTML.query(selector) |> Enum.to_list()

  defp rows,
    do: [
      %{id: 1, n: "ORD-1", c: "Ana", t: "10", i: "Acme"},
      %{id: 2, n: "ORD-2", c: "Bia", t: "20", i: "Foo"}
    ]

  describe "peek (#188)" do
    test "off by default: the markup has no tooltip data and no extra hook" do
      assigns = %{rows: rows()}

      html = rendered_to_string(~H|<.card_table id="c" rows={@rows}>
  <:col :let={r} label="N">{r.n}</:col>
  <:col :let={r} label="I" priority={1}>{r.i}</:col>
</.card_table>|)

      refute html =~ "data-lu-peek"
      refute html =~ "data-peek"
      refute html =~ "table-peek-data"
      refute html =~ "data-ct-act"
    end

    test "peek puts the data of the columns that may leave in the first cell of every row" do
      assigns = %{rows: rows()}

      html = rendered_to_string(~H|<.card_table id="c" rows={@rows} peek>
  <:col :let={r} label="N">{r.n}</:col>
  <:col :let={r} label="Emissor" priority={2}>{r.i}</:col>
  <:col :let={r} label="Total" priority={1}>{r.t}</:col>
  <:peek_extra :let={r}>Atualizado {r.c}</:peek_extra>
</.card_table>|)

      doc = LazyHTML.from_fragment(html)
      assert [table] = q(doc, "table#c")
      assert LazyHTML.attribute(table, "data-lu-peek") == ["cursor"]
      assert [classes] = LazyHTML.attribute(table, "data-lu-peek-classes")
      assert %{"box" => box, "key" => _, "value" => _} = Jason.decode!(classes)
      assert box =~ "bg-tip"
      assert box =~ "pointer-events-none"
      assert html =~ ~s(phx-hook="LedgerUI.CardTable")

      # one hidden block per row, in the first cell, one entry per column that may leave
      assert length(q(doc, "[data-part=table-peek-data]")) == 2
      [first | _] = q(doc, "[data-part=table-peek-data]")
      assert LazyHTML.attribute(first, "hidden") == [""]

      assert first
             |> q("[data-peek-col]")
             |> Enum.flat_map(&LazyHTML.attribute(&1, "data-peek-col")) == ["1", "2"]

      assert LazyHTML.text(first) =~ "Emissor"
      assert LazyHTML.text(first) =~ "Acme"

      assert first |> q("[data-peek-extra]") |> Enum.map_join(&LazyHTML.text/1) =~
               "Atualizado Ana"

      # the cells of those columns carry their index; the rows are focusable
      tds = q(doc, "tbody tr:first-child > td[data-peek-col]")
      assert Enum.flat_map(tds, &LazyHTML.attribute(&1, "data-peek-col")) == ["1", "2"]

      assert Enum.all?(
               q(doc, "tbody tr[data-part=table-row]"),
               &(LazyHTML.attribute(&1, "tabindex") == ["0"])
             )
    end

    test "peek=\"cursor\" is the same; anything else is off" do
      assigns = %{rows: rows()}

      on = rendered_to_string(~H|<.card_table id="c" rows={@rows} peek="cursor" row_panel={false}>
  <:col :let={r} label="N">{r.n}</:col>
  <:col :let={r} label="I" priority={1}>{r.i}</:col>
</.card_table>|)

      assert on =~ ~s(data-lu-peek="cursor")

      off = rendered_to_string(~H|<.card_table id="c" rows={@rows} peek={false}>
  <:col :let={r} label="N">{r.n}</:col>
</.card_table>|)

      refute off =~ "data-lu-peek"
    end

    test "peek without a panel: no panel row, no data-ct-row, the hook stays for the tooltip" do
      assigns = %{rows: rows()}

      html = rendered_to_string(~H|<.card_table id="c" rows={@rows} peek row_panel={false}>
  <:col :let={r} label="N">{r.n}</:col>
  <:col :let={r} label="I" priority={1}>{r.i}</:col>
</.card_table>|)

      refute html =~ ~s(data-part="table-panel-row")
      refute html =~ "data-ct-row"
      refute html =~ "aria-expanded"
      assert html =~ ~s(phx-hook="LedgerUI.CardTable")
      assert html =~ "focus-visible:outline-focus-ring"
    end
  end

  describe "row_panel and on_row_click (#188)" do
    test "row_panel is on by default and turns the panel off" do
      assigns = %{rows: rows()}

      with_panel = rendered_to_string(~H|<.card_table id="c" rows={@rows}>
  <:col :let={r} label="N">{r.n}</:col>
  <:col :let={r} label="I" priority={1}>{r.i}</:col>
</.card_table>|)

      assert with_panel =~ ~s(data-part="table-panel-row")
      assert with_panel =~ "data-ct-row"

      without = rendered_to_string(~H|<.card_table id="c" rows={@rows} row_panel={false}>
  <:col :let={r} label="N">{r.n}</:col>
  <:col :let={r} label="I" priority={1}>{r.i}</:col>
</.card_table>|)

      refute without =~ ~s(data-part="table-panel-row")
      refute without =~ "data-ct-row"
      refute without =~ "phx-hook"
    end

    test "on_row_click as an event: phx-click, the id in phx-value-id, the target and the keyboard" do
      assigns = %{rows: rows()}

      html = rendered_to_string(~H|<.card_table
  id="c"
  rows={@rows}
  row_panel={false}
  on_row_click="open"
  target="#me"
  row_key={& &1.id}
>
  <:col :let={r} label="N">{r.n}</:col>
</.card_table>|)

      doc = LazyHTML.from_fragment(html)
      [r1, r2] = q(doc, "tbody tr[data-part=table-row]")
      assert LazyHTML.attribute(r1, "phx-click") == ["open"]
      assert LazyHTML.attribute(r1, "phx-value-id") == ["1"]
      assert LazyHTML.attribute(r2, "phx-value-id") == ["2"]
      assert LazyHTML.attribute(r1, "phx-target") == ["#me"]
      assert LazyHTML.attribute(r1, "tabindex") == ["0"]
      assert LazyHTML.attribute(r1, "data-ct-act") == [""]
      assert [class] = LazyHTML.attribute(r1, "class")
      assert class =~ "cursor-pointer"
      assert html =~ ~s(phx-hook="LedgerUI.CardTable")
    end

    test "on_row_click with a %JS{} and with a function" do
      assigns = %{rows: rows()}

      js =
        rendered_to_string(
          ~H|<.card_table id="c" rows={@rows} row_panel={false} on_row_click={JS.navigate("/x")}>
  <:col :let={r} label="N">{r.n}</:col>
</.card_table>|
        )

      assert js =~ ~s(phx-click="[[&quot;navigate&quot;)
      refute js =~ "phx-value-id"

      fun = rendered_to_string(~H|<.card_table
  id="c"
  rows={@rows}
  row_panel={false}
  on_row_click={fn r -> JS.push("pick", value: %{n: r.n}) end}
>
  <:col :let={r} label="N">{r.n}</:col>
</.card_table>|)

      assert fun =~ "pick"
      assert fun =~ "ORD-1"
      assert fun =~ "ORD-2"
    end

    test "with the panel on, a row click still opens the panel and the row has the event" do
      assigns = %{rows: rows()}

      html =
        rendered_to_string(
          ~H|<.card_table id="c" rows={@rows} on_row_click="open" row_key={& &1.id}>
  <:col :let={r} label="N">{r.n}</:col>
  <:col :let={r} label="I" priority={1}>{r.i}</:col>
</.card_table>|
        )

      doc = LazyHTML.from_fragment(html)
      [r1 | _] = q(doc, "tbody tr[data-part=table-row]")
      assert LazyHTML.attribute(r1, "phx-click") == ["open"]
      assert LazyHTML.attribute(r1, "data-ct-row") == [""]
      assert LazyHTML.attribute(r1, "data-ct-act") == [""]
      assert LazyHTML.attribute(r1, "tabindex") == ["0"]
    end
  end
end
