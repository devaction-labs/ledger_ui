defmodule LedgerUI.Components.DataListTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "a ul of rows of 40px with a line divider and gap 10" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.data_list id="tasks">
        <.list_row>
          <:title>Revisão do pipeline Q4</:title>
        </.list_row>
      </.data_list>
      """)

    assert html =~ ~r/<ul[^>]*data-part="data-list"[^>]*id="tasks"/
    assert html =~ ~r/<li[^>]*min-h-10[^>]*gap-2.5[^>]*border-b border-line/
    assert html =~ "Revisão do pipeline Q4"
  end

  test "slots are drawn in order: status, identity, title, tags, numbers, owner" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.list_row>
        <:owner>OWNER</:owner>
        <:numbers>NUMBERS</:numbers>
        <:tags>TAGS</:tags>
        <:title sub="· Plano anual">TITLE</:title>
        <:identity>IDENTITY</:identity>
        <:status>STATUS</:status>
      </.list_row>
      """)

    positions =
      for w <- ~w(STATUS IDENTITY TITLE TAGS NUMBERS OWNER), do: :binary.match(html, w) |> elem(0)

    assert positions == Enum.sort(positions)
    assert html =~ "· Plano anual"
    assert html =~ "min-w-0 flex-1 truncate"
  end

  test "parts that were not given are not drawn" do
    assigns = %{}
    html = rendered_to_string(~H|<.list_row>
  <:title>x</:title>
</.list_row>|)

    for p <- ~w(status identity tags numbers owner), do: refute(html =~ ~s(list-row-#{p}))
  end

  test "divider, indent and interactive" do
    assigns = %{}
    html = rendered_to_string(~H|<.list_row divider={false} indent interactive>
  <:title>x</:title>
</.list_row>|)

    refute html =~ "border-b"
    assert html =~ "pl-7"
    assert html =~ "hover:bg-hover"
  end

  test "typography of the ID, time and amount inside the slots" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.list_row>
        <:identity><code>CRM-118</code></:identity>
        <:numbers><b>R$ 48.000</b></:numbers>
      </.list_row>
      """)

    assert html =~ "[&_code]:font-mono"
    assert html =~ "[&_time]:w-[108px]"
    assert html =~ "[&_b]:font-normal"
  end

  describe "active and aside" do
    test "without them the row is the same as before" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.list_row>
          <:title>Titulo</:title>
        </.list_row>
        """)

      refute html =~ "aria-current"
      refute html =~ "bg-inverse"
      refute html =~ "list-row-aside"

      explicit =
        rendered_to_string(~H"""
        <.list_row active={false}>
          <:title>Titulo</:title>
        </.list_row>
        """)

      assert explicit == html
    end

    test "the active row is inverted, has shadow-md and aria-current" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.list_row active>
          <:title sub="sub">Platão</:title>
        </.list_row>
        """)

      assert html =~ ~s(aria-current="true")
      assert html =~ "bg-inverse"
      assert html =~ "text-on-inverse"
      assert html =~ "shadow-md"
      assert html =~ "[&amp;_[data-part]_small]:text-on-inverse/65"
      assert html =~ "[&amp;_[data-part]_b]:bg-on-inverse/16"
    end

    test "the aside does not shrink and the title truncates (active or not)" do
      assigns = %{}

      for active <- [true, false] do
        html =
          rendered_to_string(~H"""
          <.list_row active={active}>
            <:title sub="Contêineres de transporte">Platão</:title>
            <:aside><b>37</b><small>pedidos</small></:aside>
          </.list_row>
          """)

        assert html =~ ~r/data-part="list-row-title"[^>]*class="[^"]*min-w-0[^"]*truncate/
        assert html =~ ~r/data-part="list-row-aside"[^>]*class="[^"]*flex-none/
      end
    end

    test "the aside slot draws the counter and the label at the end" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.list_row>
          <:aside><b>37</b><small>pedidos</small></:aside>
          <:owner>OWNER</:owner>
        </.list_row>
        """)

      assert html =~ ~r/data-part="list-row-aside"[^>]*>\s*<b>37<\/b><small>pedidos<\/small>/
      assert :binary.match(html, "OWNER") < :binary.match(html, "list-row-aside")
    end
  end
end
