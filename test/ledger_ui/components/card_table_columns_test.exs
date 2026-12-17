defmodule LedgerUI.Components.CardTableColumnsTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.CardTable

  defp q(doc, selector), do: doc |> LazyHTML.query(selector) |> Enum.to_list()

  defp rows,
    do: [
      %{id: 1, a: "A1", b: "B1", c: "C1", d: "D1", e: "E1"},
      %{id: 2, a: "A2", b: "B2", c: "C2", d: "D2", e: "E2"}
    ]

  defp render_table(state, extra \\ %{}) do
    assigns = Map.merge(%{rows: rows(), state: state}, extra)

    rendered_to_string(~H|<.card_table id="t" rows={@rows} columns_state={@state}>
  <:col :let={r} id="a" label="A" fixed>{r.a}</:col>
  <:col :let={r} id="b" label="B">{r.b}</:col>
  <:col :let={r} id="c" label="C">{r.c}</:col>
  <:col :let={r} id="d" label="D">{r.d}</:col>
  <:col :let={r} id="e" label="E">{r.e}</:col>
</.card_table>|)
  end

  defp heads(html),
    do:
      html
      |> LazyHTML.from_fragment()
      |> q("thead th")
      |> Enum.map(&(&1 |> LazyHTML.text() |> String.trim()))

  defp head_classes(html),
    do:
      html
      |> LazyHTML.from_fragment()
      |> q("thead th")
      |> Enum.map(&(&1 |> LazyHTML.attribute("class") |> List.first()))

  describe "columns_state (#189)" do
    test "without it and without ids the markup is the one of the columns as they are" do
      assigns = %{rows: rows()}

      a = rendered_to_string(~H|<.card_table id="t" rows={@rows}>
  <:col :let={r} label="A">{r.a}</:col>
  <:col :let={r} label="B" priority={1}>{r.b}</:col>
</.card_table>|)

      b = rendered_to_string(~H|<.card_table id="t" rows={@rows} columns_state={nil}>
  <:col :let={r} label="A">{r.a}</:col>
  <:col :let={r} label="B" priority={1}>{r.b}</:col>
</.card_table>|)

      assert a == b
      assert head_classes(a) |> Enum.at(1) =~ "@max-[1180px]:hidden"
    end

    test "ids without columns_state: the default state, priority from the position" do
      html = render_table(nil)
      classes = head_classes(html)
      assert heads(html) == ["A", "B", "C", "D", "E"]
      refute Enum.at(classes, 0) =~ "@max-"
      refute Enum.at(classes, 1) =~ "@max-"
      assert Enum.at(classes, 2) =~ "@max-[720px]:hidden"
      assert Enum.at(classes, 3) =~ "@max-[960px]:hidden"
      assert Enum.at(classes, 4) =~ "@max-[1180px]:hidden"
      assert classes == head_classes(render_table(%{order: [], hidden: []}))
    end

    test "order reorders the columns by id; the fixed one keeps its place" do
      html = render_table(%{order: ["e", "d", "c", "b"], hidden: []})
      assert heads(html) == ["A", "E", "D", "C", "B"]

      # string keys, ids that are not in the template are ignored, the ones left out follow
      html = render_table(%{"order" => ["d", "zzz", "b"], "hidden" => []})
      assert heads(html) == ["A", "D", "B", "C", "E"]
    end

    test "hidden leaves the columns out of the header and of the cells" do
      html = render_table(%{order: [], hidden: ["c", "e"]})
      assert heads(html) == ["A", "B", "D"]
      refute html =~ "C1"
      refute html =~ "E2"
      assert html =~ "D1"
    end

    test "the cut priority comes from the place: the last visible column leaves first" do
      html = render_table(%{order: ["b", "c", "d", "e"], hidden: []})
      classes = head_classes(html)

      # A is fixed: never leaves. E is last: priority 1 (the widest breakpoint, 1180); D 2 (960); C 3 (720)
      assert Enum.at(classes, 0) =~ "text-left"
      refute Enum.at(classes, 0) =~ "@max-"
      refute Enum.at(classes, 1) =~ "@max-"
      assert Enum.at(classes, 2) =~ "@max-[720px]:hidden"
      assert Enum.at(classes, 3) =~ "@max-[960px]:hidden"
      assert Enum.at(classes, 4) =~ "@max-[1180px]:hidden"
    end

    test "a hidden column gives its place to the next one; the priority of the col is ignored" do
      assigns = %{rows: rows(), state: %{order: ["b", "c", "d"], hidden: ["d"]}}

      html = rendered_to_string(~H|<.card_table id="t" rows={@rows} columns_state={@state}>
  <:col :let={r} id="a" label="A" fixed>{r.a}</:col>
  <:col :let={r} id="b" label="B" priority={1}>{r.b}</:col>
  <:col :let={r} id="c" label="C">{r.c}</:col>
  <:col :let={r} id="d" label="D">{r.d}</:col>
</.card_table>|)

      classes = head_classes(html)
      assert heads(html) == ["A", "B", "C"]
      refute Enum.at(classes, 1) =~ "@max-[1180px]:hidden"
      assert Enum.at(classes, 2) =~ "@max-[1180px]:hidden"
    end

    test "a column without id (or fixed) keeps its place and its own priority" do
      assigns = %{rows: rows(), state: %{order: ["c", "b"], hidden: []}}

      html = rendered_to_string(~H|<.card_table id="t" rows={@rows} columns_state={@state}>
  <:col :let={r} label="A">{r.a}</:col>
  <:col :let={r} id="b" label="B">{r.b}</:col>
  <:col :let={r} label="X" priority={3}>{r.d}</:col>
  <:col :let={r} id="c" label="C">{r.c}</:col>
</.card_table>|)

      assert heads(html) == ["A", "C", "X", "B"]
      classes = head_classes(html)
      assert Enum.at(classes, 2) =~ "@max-[720px]:hidden"
      # B is last: priority 1; C is the one before it: priority 2
      assert Enum.at(classes, 3) =~ "@max-[1180px]:hidden"
      assert Enum.at(classes, 1) =~ "@max-[960px]:hidden"
    end

    test "only as many levels as there are breakpoints before the card width" do
      assigns = %{rows: rows(), state: %{order: [], hidden: []}}

      html =
        rendered_to_string(
          ~H|<.card_table id="t" rows={@rows} columns_state={@state} breakpoints={[880, 600]}>
  <:col :let={r} id="a" label="A">{r.a}</:col>
  <:col :let={r} id="b" label="B">{r.b}</:col>
  <:col :let={r} id="c" label="C">{r.c}</:col>
</.card_table>|
        )

      classes = head_classes(html)
      refute Enum.at(classes, 0) =~ "@max-"
      refute Enum.at(classes, 1) =~ "@max-"
      assert Enum.at(classes, 2) =~ "@max-[880px]:hidden"
    end

    test "the loading skeleton follows the state too" do
      assigns = %{rows: rows(), state: %{order: ["c", "b"], hidden: ["d", "e"]}}

      html =
        rendered_to_string(~H|<.card_table id="t" rows={@rows} columns_state={@state} loading>
  <:col :let={r} id="a" label="A" fixed>{r.a}</:col>
  <:col :let={r} id="b" label="B">{r.b}</:col>
  <:col :let={r} id="c" label="C">{r.c}</:col>
  <:col :let={r} id="d" label="D">{r.d}</:col>
</.card_table>|)

      assert html
             |> LazyHTML.from_fragment()
             |> q("th")
             |> Enum.map(&String.trim(LazyHTML.text(&1))) ==
               ["A", "C", "B"]
    end
  end

  describe "card_table_columns/1 (#189)" do
    defp cols,
      do: [
        %{id: "number", label: "Pedido", fixed?: true, visible?: true},
        %{id: "client", label: "Cliente", visible?: true},
        %{id: "issuer", label: "Emissor", visible?: false},
        %{id: "total", label: "Total"}
      ]

    defp render_menu(extra \\ %{}) do
      assigns = Map.merge(%{columns: cols()}, extra)

      rendered_to_string(~H|<.card_table_columns
  id="cols"
  for="orders"
  columns={@columns}
  on_change="columns_changed"
  on_reset="columns_reset"
/>|)
      |> LazyHTML.from_fragment()
    end

    test "a button with the label and a popover with the numbered list" do
      doc = render_menu()
      assert [button] = q(doc, "[data-part=card-table-columns-button]")
      assert LazyHTML.text(button) =~ "Columns"
      assert LazyHTML.attribute(button, "aria-haspopup") == ["dialog"]

      items = q(doc, "[data-part=card-table-columns-item]")

      assert Enum.map(items, &(&1 |> LazyHTML.attribute("data-col-id") |> hd())) ==
               ~w(number client issuer total)

      assert items
             |> Enum.map(
               &(&1
                 |> q("[data-part=card-table-columns-number]")
                 |> hd()
                 |> LazyHTML.text()
                 |> String.trim())
             ) == ~w(1 2 3 4)

      assert Enum.map(items, &(&1 |> LazyHTML.attribute("data-on") |> hd())) ==
               ~w(true true false true)
    end

    test "a fixed column says so and has no switch or handle; the others have both" do
      doc = render_menu()
      [fixed | rest] = q(doc, "[data-part=card-table-columns-item]")
      assert LazyHTML.attribute(fixed, "data-fixed") == ["true"]

      assert fixed
             |> q("[data-part=card-table-columns-fixed]")
             |> hd()
             |> LazyHTML.text()
             |> String.trim() == "fixed"

      assert q(fixed, "[role=switch]") == []
      assert q(fixed, "[data-handle]") == []

      for li <- rest do
        assert [_] = q(li, "[role=switch]")
        assert [_] = q(li, "[data-handle]")
      end

      [_, client, issuer, _] = q(doc, "[data-part=card-table-columns-item]")

      assert client |> q("[role=switch]") |> hd() |> LazyHTML.attribute("aria-checked") == [
               "true"
             ]

      assert issuer |> q("[role=switch]") |> hd() |> LazyHTML.attribute("aria-checked") == [
               "false"
             ]

      assert client |> q("[role=switch]") |> hd() |> LazyHTML.attribute("aria-label") ==
               ["Show column Cliente"]

      assert client |> q("[data-handle]") |> hd() |> LazyHTML.attribute("aria-label") ==
               ["Move column Cliente (Alt + up or down arrow)"]
    end

    test "the hook element carries what the client needs" do
      doc = render_menu()
      assert [menu] = q(doc, "[phx-hook=\"LedgerUI.CardTableColumns\"]")
      assert LazyHTML.attribute(menu, "data-lu-for") == ["orders"]
      assert LazyHTML.attribute(menu, "data-lu-event") == ["columns_changed"]

      assert menu |> LazyHTML.attribute("data-lu-bps") |> hd() |> Jason.decode!() == [
               1180,
               960,
               720,
               520
             ]

      assert LazyHTML.attribute(menu, "data-lu-fit") == [
               "Fits %{n} of %{m} at this width (%{w} px)"
             ]

      assert menu |> q("[data-lu-fit-text]") |> hd() |> LazyHTML.text() |> String.trim() ==
               "Fits 3 of 3 at this width (… px)"

      assert [divider] = q(menu, "[data-part=card-table-columns-divider]")
      assert LazyHTML.attribute(divider, "hidden") == [""]

      assert LazyHTML.text(divider) =~
               "Do not fit at this width · they go to the tooltip and the drawer"
    end

    test "footer: restore default and the note" do
      doc = render_menu()
      assert [reset] = q(doc, "[data-part=card-table-columns-reset]")
      assert LazyHTML.text(reset) =~ "Restore default"
      assert LazyHTML.attribute(reset, "phx-click") == ["columns_reset"]

      assert doc |> q("[data-part=card-table-columns-saved]") |> hd() |> LazyHTML.text() =~
               "Saved for you, on this screen"
    end

    test "without on_reset there is no restore button; target and breakpoints go to the hook" do
      assigns = %{columns: cols()}

      html = rendered_to_string(~H|<.card_table_columns
  id="cols"
  for="orders"
  columns={@columns}
  on_change="chg"
  target="#panel"
  breakpoints={[900, 600]}
  label="Cols"
/>|)
      doc = LazyHTML.from_fragment(html)
      assert q(doc, "[data-part=card-table-columns-reset]") == []
      assert [menu] = q(doc, "[data-part=card-table-columns]")
      assert LazyHTML.attribute(menu, "data-lu-target") == ["#panel"]
      assert menu |> LazyHTML.attribute("data-lu-bps") |> hd() |> Jason.decode!() == [900, 600]
      assert html =~ "Cols"
    end

    test "texts in Portuguese with locale pt_BR" do
      assigns = %{columns: cols()}

      html = rendered_to_string(~H|<.card_table_columns
  id="cols"
  for="orders"
  columns={@columns}
  on_change="chg"
  on_reset="r"
  locale="pt_BR"
/>|)
      assert html =~ "Colunas"
      assert html =~ "Cabem %{n} de %{m} nesta largura (%{w} px)"
      assert html =~ "Não cabem nesta largura · vão para o tooltip e o drawer"
      assert html =~ "Restaurar padrão"
      assert html =~ "Salvo para você, nesta tela"
      assert html =~ "fixa"
    end

    test "the state the menu sends is the one the table takes" do
      html = render_table(%{"order" => ["e", "b", "c", "d"], "hidden" => ["c"]})
      assert heads(html) == ["A", "E", "B", "D"]
    end
  end
end
