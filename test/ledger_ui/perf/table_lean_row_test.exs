defmodule LedgerUI.Perf.TableLeanRowTest do
  # A table with no selection, edit, panel, expand, group, card layout, peek, actions, column style
  # or copy draws its rows with `trow_lean/1`: the `<tr>` and one `<td class>` per column, inline,
  # instead of the cells component with its branches (#127 follow-up, first-load size). Same HTML,
  # fewer bytes. A table that uses any of those features must keep the full row.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import LedgerUI.DiffCase
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias LedgerUI.HTMLNormalizer
  alias Phoenix.LiveView.Diff
  alias Phoenix.LiveView.LiveStream

  defp rows(n \\ 3),
    do:
      for(i <- 1..n, do: %{id: i, name: "Customer #{i}", s: Enum.at(~w(Paid Pending), rem(i, 2))})

  # The lean row.
  defp t_lean(assigns) do
    ~H"""
    <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"}>
      <:col :let={r} label="ID">{r.id}</:col>
      <:col :let={r} label="Customer" class="font-medium">{r.name}</:col>
      <:col :let={r} label="Status" align="right" priority={0}>{r.s}</:col>
    </.table>
    """
  end

  # The same table with `row_editing`: `edit?` is on, so the row is the full one, and no row is
  # being edited, so its markup must be the lean one's.
  defp t_full(assigns) do
    ~H"""
    <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"} row_editing={fn _ -> false end}>
      <:col :let={r} label="ID">{r.id}</:col>
      <:col :let={r} label="Customer" class="font-medium">{r.name}</:col>
      <:col :let={r} label="Status" align="right" priority={0}>{r.s}</:col>
      <:edit :let={r}>{r.name}</:edit>
    </.table>
    """
  end

  defp t_options(assigns) do
    ~H"""
    <.table
      id="t"
      rows={@rows}
      row_id={&"r-#{&1.id}"}
      row_class={fn r -> r.id == 2 && "bg-hover" end}
      row_attrs={fn r -> %{"data-kind" => r.s, class: "extra"} end}
      row_click={fn r -> "open-#{r.id}" end}
      hoverable
      compact
    >
      <:col :let={r} label="ID">{r.id}</:col>
      <:col :let={r} label="Customer">{r.name}</:col>
      <:empty>nothing</:empty>
    </.table>
    """
  end

  defp t_options_full(assigns) do
    ~H"""
    <.table
      id="t"
      rows={@rows}
      row_id={&"r-#{&1.id}"}
      row_class={fn r -> r.id == 2 && "bg-hover" end}
      row_attrs={fn r -> %{"data-kind" => r.s, class: "extra"} end}
      row_click={fn r -> "open-#{r.id}" end}
      row_editing={fn _ -> false end}
      hoverable
      compact
    >
      <:col :let={r} label="ID">{r.id}</:col>
      <:col :let={r} label="Customer">{r.name}</:col>
      <:edit :let={r}>{r.name}</:edit>
      <:empty>nothing</:empty>
    </.table>
    """
  end

  defp t_no_id(assigns) do
    ~H"""
    <.table id="t" rows={@rows}>
      <:col :let={r} label="ID">{r.id}</:col>
      <:col :let={r} label="Customer" truncate>{r.name}</:col>
    </.table>
    """
  end

  defp t_no_id_full(assigns) do
    ~H"""
    <.table id="t" rows={@rows} row_editing={fn _ -> false end}>
      <:col :let={r} label="ID">{r.id}</:col>
      <:col :let={r} label="Customer" truncate>{r.name}</:col>
      <:edit :let={r}>{r.name}</:edit>
    </.table>
    """
  end

  defp t_click_event(assigns) do
    ~H"""
    <.table
      id="t"
      rows={@rows}
      row_id={&"r-#{&1.id}"}
      row_click={fn r -> "open-#{r.id}" end}
      row_click_event
      row_key={& &1.id}
    >
      <:col :let={r} label="ID">{r.id}</:col>
    </.table>
    """
  end

  defp t_click_event_full(assigns) do
    ~H"""
    <.table
      id="t"
      rows={@rows}
      row_id={&"r-#{&1.id}"}
      row_click={fn r -> "open-#{r.id}" end}
      row_click_event
      row_key={& &1.id}
      row_editing={fn _ -> false end}
    >
      <:col :let={r} label="ID">{r.id}</:col>
      <:edit :let={r}>{r.name}</:edit>
    </.table>
    """
  end

  # The markup of the rows, whitespace between the tags aside.
  defp body(fun, assigns) do
    html = fun |> html(Map.put_new(assigns, :rows, rows())) |> HTMLNormalizer.normalize()
    [_, rest] = String.split(html, "<tbody", parts: 2)
    [rest, _] = String.split(rest, "</tbody>", parts: 2)
    rest |> String.replace(~r/\s+/, " ") |> String.replace(~r/> | </, fn s -> String.trim(s) end)
  end

  defp first_bytes(fun, assigns) do
    {json, _html} = first(fun, assigns)
    byte_size(json)
  end

  describe "the lean row is the full row" do
    test "plain columns, row_id, column class and align" do
      assert body(&t_lean/1, %{}) == body(&t_full/1, %{})
      assert body(&t_lean/1, %{}) =~ ~s(data-part="table-row")
    end

    test "row_class, row_attrs, row_click, hoverable, compact and the empty slot" do
      assert body(&t_options/1, %{}) == body(&t_options_full/1, %{})
      assert body(&t_options/1, %{}) =~ ~s(phx-click="open-2")
      assert body(&t_options/1, %{}) =~ "bg-hover"
      assert body(&t_options/1, %{}) =~ ~s(data-kind="Paid")
      assert body(&t_options/1, %{rows: []}) == body(&t_options_full/1, %{rows: []})
      assert body(&t_options/1, %{rows: []}) =~ "nothing"
    end

    test "rows with no id" do
      assert body(&t_no_id/1, %{}) == body(&t_no_id_full/1, %{})
      refute body(&t_no_id/1, %{}) =~ ~s(<tr id=)
    end

    test "row_click as an event carries the id of the row" do
      assert body(&t_click_event/1, %{}) == body(&t_click_event_full/1, %{})
      assert body(&t_click_event/1, %{}) =~ ~s(phx-value-id="1")
    end

    test "it is really the lean path that is smaller" do
      many = rows(30)
      assert first_bytes(&t_lean/1, %{rows: many}) < first_bytes(&t_full/1, %{rows: many})
    end

    test "the cell content follows the row on a patch" do
      base = %{rows: rows()}
      changed = List.update_at(base.rows, 1, &%{&1 | name: "Renamed", s: "Paid"})
      json = check(&t_lean/1, base, rows: changed)
      assert json =~ "Renamed"
      refute json =~ "Customer 1"
      refute json =~ "font-medium"
    end
  end

  # What makes the row not lean: each one is still drawn, with the full row.
  describe "features that keep the full row" do
    defp markup(fun, assigns \\ %{}),
      do: fun |> html(Map.put_new(assigns, :rows, rows())) |> rendered_row()

    defp rendered_row(html) do
      [_, rest] = String.split(html, "<tbody", parts: 2)
      rest
    end

    defp t_select(assigns) do
      ~H"""
      <.table
        id="t"
        rows={@rows}
        row_id={&"r-#{&1.id}"}
        on_select="sel"
        selected={["2"]}
        row_key={&to_string(&1.id)}
      >
        <:col :let={r} label="ID">{r.id}</:col>
      </.table>
      """
    end

    test "selection: the checkbox cell, aria-selected and the selected class" do
      html = markup(&t_select/1)
      assert html =~ ~s(type="checkbox")
      assert html =~ ~s(aria-selected="true")
      assert html =~ ~s(aria-selected="false")
    end

    test "edit: the row being edited is the edit cell" do
      html =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"} row_editing={&(&1.id == 2)}>
              <:col :let={r} label="ID">{r.id}</:col>
              <:edit :let={r}>editing-{r.name}</:edit>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert html =~ "editing-Customer 2"
      assert html =~ ~s(data-editing="true")
      refute html =~ "editing-Customer 1"
    end

    test "panel (details) and expand: the extra rows" do
      panel =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"} details>
              <:col :let={r} label="ID">{r.id}</:col>
              <:detail :let={r} label="Status">{r.s}</:detail>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert panel =~ ~s(data-ct-row)
      assert panel =~ ~s(aria-controls="r-1-panel")

      expand =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"}>
              <:col :let={r} label="ID">{r.id}</:col>
              <:expand :let={%{row: r}}>more-{r.name}</:expand>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert expand =~ "more-Customer 1"
      assert expand =~ ~s(r-1-detail)
    end

    test "row_groups: one tbody per row" do
      html =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"} row_groups>
              <:col :let={r} label="ID">{r.id}</:col>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert html =~ ~s(id="r-1-row")
      assert length(String.split(html, "<tbody")) > 3
    end

    test "peek: the data-peek-col of the cells and the hidden tooltip content" do
      html =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"} row_peek>
              <:col :let={r} label="ID">{r.id}</:col>
              <:col :let={r} label="Status" priority={1}>{r.s}</:col>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert html =~ ~s(data-peek-col="1")
      assert html =~ ~s(data-part="table-peek-data")
      assert html =~ ~s(tabindex="0")
    end

    test "action column: the 40px cell" do
      html =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"}>
              <:col :let={r} label="ID">{r.id}</:col>
              <:action :let={r}>act-{r.id}</:action>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert html =~ "act-2"
      assert html =~ ~s(style="width:40px")
    end

    test "column style (width, style): the style attribute of the cell" do
      html =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"}>
              <:col :let={r} label="ID" style="color:red">{r.id}</:col>
              <:col :let={r} label="Status" width="minmax(120px,1fr)">{r.s}</:col>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert html =~ ~s(style="color:red")
      assert html =~ "min-width:120px"
    end

    test "copy: the copy cell" do
      html =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"}>
              <:col :let={r} label="ID" copy={& &1.name}>{r.id}</:col>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert html =~ ~s(data-part="table-copy-value")
    end

    test "card layout (card_below and a column with a role): the role of the cells" do
      html =
        html(
          fn assigns ->
            ~H"""
            <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"} card_below={520}>
              <:col :let={r} label="ID" role="title">{r.id}</:col>
              <:col :let={r} label="Status">{r.s}</:col>
            </.table>
            """
          end,
          %{rows: rows()}
        )

      assert html =~ ~s(role="cell")
      assert html =~ ~s(role="row")
    end

    test "a card_table with its own status and click keeps them" do
      html =
        html(
          fn assigns ->
            ~H"""
            <.card_table id="t" rows={@rows} row_id={&"r-#{&1.id}"} on_row_click="open">
              <:col :let={r} label="ID">{r.id}</:col>
            </.card_table>
            """
          end,
          %{rows: rows()}
        )

      assert html =~ ~s(phx-click="open")
      assert html =~ "data-ct-act"
    end
  end

  describe "streams" do
    defp t_stream(assigns) do
      ~H"""
      <.table id="t" rows={@rows} row_id={fn {id, _} -> id end} row_item={&elem(&1, 1)}>
        <:col :let={r} label="ID">{r.id}</:col>
        <:col :let={r} label="Customer">{r.name}</:col>
      </.table>
      """
    end

    defp stream(rows), do: LiveStream.new(:rows, 1, rows, [])

    test "the rows of a stream are the lean ones and an insert sends one row" do
      base = %{rows: stream(rows()), __changed__: nil}
      {first, prints, comps} = full_render(&t_stream/1, %{rows: stream(rows())})
      html = rendered_to_string(t_stream(base))
      assert html =~ ~s(id="rows-1")
      assert html =~ "Customer 3"
      assert Jason.encode!(first) =~ "Customer 3"

      next = %{
        rows: stream([%{id: 4, name: "Customer 4", s: "Paid"}]),
        __changed__: %{rows: true}
      }

      {patch, _, _} = Diff.render(%Phoenix.LiveView.Socket{}, t_stream(next), prints, comps)
      json = Jason.encode!(patch)
      assert json =~ "Customer 4"
      refute json =~ "Customer 3"
    end
  end

  describe "size of the first render" do
    defp t_plain(assigns) do
      ~H"""
      <.table id="t" rows={@rows} row_id={&"r-#{&1.id}"}>
        <:col :let={r} label="ID">{r.id}</:col>
        <:col :let={r} label="Customer">{r.name}</:col>
        <:col :let={r} label="Status">{r.s}</:col>
        <:col :let={r} label="Amount" align="right">{"$#{r.id * 37}.00"}</:col>
      </.table>
      """
    end

    test "500 plain rows: 284,311 B before the lean row, 176,710 B with it" do
      {json, _html} = first(&t_plain/1, %{rows: rows(500)})
      IO.puts("table first render, 500 plain rows: #{byte_size(json)} B")
      assert byte_size(json) < 190_000
    end
  end
end
