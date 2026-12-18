defmodule LedgerUI.Components.DataTableTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.DataTable

  test "advanced card with footer and pager" do
    assigns = %{rows: [%{n: "a"}]}

    html =
      rendered_to_string(~H|<.data_table
  id="d"
  rows={@rows}
  total={100}
  page={2}
  page_size={10}
  on_page="go"
  on_search="q"
  pager="pill"
>
  <:title>Users</:title>
  <:col :let={r} label="N">{r.n}</:col>
</.data_table>|)

    assert html =~ ~s(data-part="data-table-header")
    assert html =~ "11 - 20 of 100 entries"
    assert html =~ "bg-accent-600"
    assert html =~ ~s(data-part="data-table-pager")
    assert html =~ "phx-value-page=\"3\""
    assert html =~ "d-search-form"
  end

  test "head and num reach the table (#197)" do
    assigns = %{rows: [%{n: 1}]}

    html =
      rendered_to_string(
        ~H|<.data_table id="d" rows={@rows} total={1} page={1} page_size={10} head="canvas">
  <:col :let={r} label="N" num>{r.n}</:col>
</.data_table>|
      )

    assert html =~ "[--th-py:10px]"
    assert html =~ "text-right tabular-nums font-sans text-ink-2"
  end

  test "grid variant summary" do
    assigns = %{rows: []}

    html =
      rendered_to_string(
        ~H|<.data_table id="g" variant="grid" rows={@rows} total={15} on_page="go">
  <:col label="N">x</:col>
</.data_table>|
      )

    assert html =~ "[--tbr:1px_solid_var(--lu-line)]"
    assert html =~ "Showing 1 to 10 of 15 results"
  end

  test "pager gaps and pages shape" do
    assigns = %{}
    html = rendered_to_string(~H|<.data_table_pager page={5} pages={20} />|)
    assert html =~ "…"
    html = rendered_to_string(~H|<.data_table_pager page={1} pages={3} shape="pages" />|)
    assert html =~ "tabular-nums"
    assert html =~ ~s(aria-current="page")

    links =
      rendered_to_string(~H|<.data_table_pager page={2} pages={3} page_path={&"/p/#{&1}"} />|)

    assert links =~ ~s(href="/p/3")
  end

  test "toolbar chips" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.table_toolbar filters={[%{id: "a", label: "A"}]} on_clear="c" on_remove_filter="r" />|
      )

    assert html =~ ~s(data-part="table-filter-chip")
    assert html =~ "Limpar tudo"
  end

  test "col forwards grow, wrap and min" do
    assigns = %{rows: [%{n: "a"}]}

    html = rendered_to_string(~H|<.data_table id="d" rows={@rows}>
  <:col :let={r} label="N" grow={1} wrap="truncate" min="8rem">{r.n}</:col>
  <:col :let={r} label="M">{r.n}</:col>
</.data_table>|)
    assert html =~ "w-full"
    assert html =~ "text-ellipsis"
    assert html =~ "--cmin:8rem"
  end

  describe "records table" do
    defp records(extra \\ []) do
      assigns = %{
        rows: [
          %{id: 1, n: "Northwind", cursor: nil},
          %{id: 2, n: "Brightwater", cursor: %{name: "Rara", tone: "violet"}}
        ],
        extra: extra
      }

      plain(~H|<.data_table
  id="deals"
  rows={@rows}
  row_id={&"deal-#{&1.id}"}
  row_key={& &1.id}
  total={128}
  page={1}
  page_size={16}
  on_page="page"
  on_select="select"
  on_select_all="select_all"
  selected={[2]}
  on_reorder="reorder"
  views={[%{id: "all", label: "All records", icon: "list"}, %{id: "hot", label: "High priority"}]}
  view="all"
  on_view="view"
  on_view_add="view_add"
  tools={~w(filter order export)}
  on_tool="tool"
  on_search="search"
  dividers
  reorder
  presence
  pager="compact"
  {@extra}
>
  <:header>Growth partnerships</:header>
  <:col :let={d} label="Company" icon="building">
    {d.n}<.data_table_presence :if={d.cursor} name={d.cursor.name} tone={d.cursor.tone} />
  </:col>
</.data_table>|)
    end

    test "views are underline tabs; the plus tab sends its event and does not select" do
      html = records()

      assert html =~ ~s(id="deals-views")
      assert html =~ "All records"
      assert html =~ ~s(data-icon="list")
      assert html =~ ~s(data-on-change="view")
      assert html =~ ~s(phx-click="view_add")
      assert html =~ ~s(title="New view")
      # the "+" tab is not a role=tab: the hook ignores it
      refute html =~ ~r/id="deals-views-tab-__add"[^>]*role="tab"/
      assert html =~ "data-[state=on]:after:bg-ink"
    end

    test "tools are text buttons that send on_tool with their name, the search sits beside them" do
      html = records()

      for {tool, text} <- [{"filter", "Filter"}, {"order", "Sort"}, {"export", "Export"}] do
        assert html =~ ~s(data-tool="#{tool}")
        assert html =~ ~s(phx-value-tool="#{tool}")
        assert html =~ text
      end

      assert html =~ "deals-search-form"
      # with views the search is not in the title bar too
      assert length(Regex.scan(~r/id="deals-search"/, html)) == 1
    end

    test "tools and views in Portuguese" do
      html = records(locale: "pt_BR")
      assert html =~ "Ordenar"
      assert html =~ "Exportar"
      assert html =~ "Nova view"
      assert html =~ "1 selecionado · 16 de 128 registros"
      assert html =~ "Anterior"
    end

    test "the type icon goes before the label of the column header" do
      html = records()
      assert html =~ ~s(data-part="table-head-label")
      assert html =~ ~r/data-icon="building".*Company/s
    end

    test "dividers: vertical rules in line, 40px rows and 12px of padding" do
      html = records()
      assert html =~ "[&_table]:[--tbr:1px_solid_var(--lu-line)]"
      assert html =~ "[&_td]:h-10"
      assert html =~ "[&_table]:[--tpx:12px]"
      refute records_plain() =~ "[--tbr:1px_solid_var(--lu-line)]"
    end

    test "reorder: hook, event, row ids, handle on the checkbox and the drop line" do
      html = records()
      assert html =~ ~s(phx-hook="LedgerUI.DataTableReorder")
      assert html =~ ~s(data-event="reorder")
      assert html =~ ~s(data-id="1")
      assert html =~ ~s(data-id="2")
      assert html =~ "data-lu-grip"
      assert html =~ ~s(data-part="table-grip")
      assert html =~ "cursor-grab"
      assert html =~ "[tr:hover_&]:opacity-100"
      assert html =~ "[tr[aria-selected=true]_&]:opacity-100"
      refute html =~ "before:cursor-grab"
      assert html =~ "[&[data-drop=before]>td]"
      assert html =~ ~s(title="Drag to reorder")
    end

    test "a selected row is tinted and aria-selected; the summary counts the selection" do
      html = records()
      assert html =~ ~r/id="deal-2"[^<]*aria-selected="true"/
      assert html =~ ~r/id="deal-1"[^<]*aria-selected="false"/
      assert html =~ "1 selected · 16 of 128 records"
    end

    test "presence: outline in the colour of the person with the name on a tag" do
      html = records()
      assert html =~ ~s(data-part="data-table-presence")
      assert html =~ "border-tone-violet-solid"
      assert html =~ "bg-tone-violet-solid"
      assert html =~ ">Rara</b>"
      assert html =~ "[&_tbody_td]:relative"
    end

    test "compact pager: Previous 1 / 8 Next, the first page has Previous disabled" do
      html = records()
      assert html =~ "1 / 8"
      assert html =~ ~r/<button[^>]*disabled[^>]*>\s*Previous/s
      assert html =~ ~r/phx-click="page"[^>]*phx-value-page="2"/
    end

    test "header slot is drawn above the views" do
      html = records()
      {a, _} = :binary.match(html, "Growth partnerships")
      {b, _} = :binary.match(html, "deals-views")
      assert a < b
    end

    test "none of it is on by default" do
      html = records_plain()
      refute html =~ "LedgerUI.DataTableReorder"
      refute html =~ "data-part=\"data-table-views\""
      refute html =~ "data-lu-grip"
      refute html =~ "data-part=\"data-table-type\""
    end

    # the classes have `&`, `>` and `'`, which the HTML escapes
    defp plain(rendered) do
      rendered
      |> rendered_to_string()
      |> String.replace(["&amp;", "&gt;", "&#39;"], fn
        "&amp;" -> "&"
        "&gt;" -> ">"
        "&#39;" -> "'"
      end)
    end

    defp records_plain do
      assigns = %{rows: [%{id: 1, n: "a"}]}

      plain(~H|<.data_table id="p" rows={@rows} on_select="s" row_key={& &1.id}>
  <:col :let={r} label="N">{r.n}</:col>
</.data_table>|)
    end
  end
end
