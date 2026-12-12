defmodule LedgerUI.Perf.TooltipSelectDiffTest do
  # tip_host / tooltip_tip: a new inner block does not send the constants again; select: the id of the
  # option rows is part of the row entry, so a change of the field does not send every row again.
  use ExUnit.Case, async: true
  use Phoenix.Component
  import LedgerUI.DiffCase
  import LedgerUI.Components.Tooltip
  import LedgerUI.Components.Select

  defp t_host(assigns) do
    ~H"""
    <.tip_host id="th">{@content}</.tip_host>
    """
  end

  defp t_tip(assigns) do
    ~H"""
    <.tooltip_tip color={@color} arrow="bottom">{@content}</.tooltip_tip>
    """
  end

  defp t_select(assigns) do
    ~H"""
    <.select id={@id} name="s" value={@value} options={@options} />
    """
  end

  describe "tip_host" do
    test "changing the content sends neither the tip classes nor the float class" do
      patch = patch(&t_host/1, %{content: "a"}, content: "b")
      assert byte_size(patch) < 60
      refute patch =~ "bg-tip"
      refute patch =~ "data-lu"
    end

    test "the first render carries the classes of every colour" do
      {_json, html} = first(&t_host/1, %{content: "a"})
      assert html =~ "data-lu-tip-classes="
      assert html =~ "data-lu-float-class="
      assert html =~ "bg-tip"
    end

    test "every source" do
      check(&t_host/1, %{content: "a"}, content: "b")
    end
  end

  describe "tooltip_tip" do
    test "changing the content does not send the classes again" do
      patch = patch(&t_tip/1, %{color: "primary", content: "a"}, content: "b")
      assert byte_size(patch) < 60
      refute patch =~ "bg-"
    end

    test "changing the colour sends the classes" do
      assert check(&t_tip/1, %{color: "primary", content: "a"}, color: "error") =~ "--lu-neg"
    end
  end

  describe "select option ids" do
    @options for i <- 1..200, do: {"Option #{i}", "o#{i}"}
    @base %{id: "s", value: "o1", options: @options}

    test "the value change sends the rows that change, not the ids of all" do
      patch = patch(&t_select/1, @base, value: "o2")
      refute patch =~ "-pop-o"
      assert byte_size(patch) < 1_000
    end

    # a form event hands a new `field` (the id derives from it, so `pop_id` counts as changed)
    defp form_field(value), do: Phoenix.Component.to_form(%{"s" => value}, as: :f)[:s]

    defp t_field(assigns) do
      ~H"""
      <.select field={@field} options={@options} />
      """
    end

    test "a new field (form event) does not send the id of the 200 rows again" do
      base = %{field: form_field("o1"), options: @options}
      patch = patch(&t_field/1, base, field: form_field("o2"))
      # Before: 200 `id` attributes, ~4.3 KB, on each event of the form
      refute patch =~ "-pop-o"
      assert byte_size(patch) < 2_000
    end

    test "the ids still follow the id of the field" do
      patch = check(&t_select/1, @base, id: "other")
      assert patch =~ "other-pop-o"
    end

    test "value change keeps the patch equal to a fresh render" do
      check(&t_select/1, @base, value: "o7")
    end

    test "groups" do
      opts = [{"G", [{"A", "a"}, {"B", "b"}]}, {"C", "c"}]
      check(&t_select/1, %{@base | options: opts, value: "a"}, value: "c")
      check(&t_select/1, %{@base | options: opts, value: "a"}, id: "z")
    end
  end
end
