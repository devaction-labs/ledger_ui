defmodule LedgerUI.Components.MidoneSkinTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Navbar, only: [navbar_crumbs: 1]
  import LedgerUI.Components.Segmented
  import LedgerUI.Components.Tabs
  import LedgerUI.Components.Accordion
  import LedgerUI.Components.Pagination

  @items [
    %{label: "A", href: "/a"},
    %{label: "B", href: "/b"},
    %{label: "C", href: "/c"},
    %{label: "D", href: "/d"},
    %{label: "E"}
  ]

  describe "navbar_crumbs max" do
    test "nil shows every crumb and no menu" do
      assigns = %{items: @items}
      html = rendered_to_string(~H|<.navbar_crumbs items={@items} />|)
      refute html =~ "navbar-crumbs-more"
      assert html =~ ">B<"
      assert html =~ ">C<"
    end

    test "folds the middle into a … menu, keeping the first and the last max - 2" do
      assigns = %{items: @items}
      html = rendered_to_string(~H|<.navbar_crumbs items={@items} max={3} id="nc" />|)

      assert html =~ ~s(data-part="navbar-crumbs-more")
      assert html =~ "nc-more"
      assert html =~ ~s(aria-label="Show hidden steps")
      assert html =~ "…"
      # first crumb, then the hidden ones inside the menu, then the last
      assert html =~ ~s(aria-current="page")
      assert html =~ ">E<"
      assert html =~ ">A<"
      assert html =~ ~r/>\s*B\s*</
      assert html =~ ~r/>\s*C\s*</
    end

    test "a short path is not folded" do
      assigns = %{items: Enum.take(@items, 3)}
      html = rendered_to_string(~H|<.navbar_crumbs items={@items} max={4} />|)
      refute html =~ "navbar-crumbs-more"
    end
  end

  test "segmented: bordered track and item radius under midone" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.segmented id="r" value="a" options={~w(a b)} />|)

    assert html =~ "midone:border midone:border-line midone:bg-transparent"
    assert html =~ "p-[3px]"
    assert html =~ "aria-pressed:bg-panel"
    assert html =~ "midone:rounded-sm"
  end

  test "tabs boxed: bordered list and item radius under midone" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.tabs id="t" variant="boxed" selected="a">
        <:tab name="a">A</:tab>
        <:tab name="b">B</:tab>
      </.tabs>
      """)

    assert html =~ "midone:border midone:border-line midone:bg-transparent"
    assert html =~ "midone:rounded-sm"
  end

  test "accordion: box radius, roomier header under midone" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.accordion id="a" variant="bordered">
        <.accordion_item id="a-1" title="T">x</.accordion_item>
      </.accordion>
      """)

    assert html =~ "midone:*:rounded-lg"
    assert html =~ "midone:py-4"
  end

  test "pagination: item radius under midone" do
    assigns = %{}
    html = rendered_to_string(~H|<.pagination page={2} pages={5} shape="rounded" />|)
    assert html =~ "midone:rounded-sm"
  end
end
