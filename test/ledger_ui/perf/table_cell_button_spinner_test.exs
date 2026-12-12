defmodule LedgerUI.Perf.TableCellButtonSpinnerTest do
  # A new text of a `<.table_cell>` sends the text only (not the 450 B of classes), and the auto
  # spinner of a button has a literal class (it no longer travels as a dynamic value).
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import LedgerUI.DiffCase
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias LedgerUI.Components.Button

  defp cell(assigns), do: ~H"<.table_cell>{@text}</.table_cell>"
  defp head_cell(assigns), do: ~H"<.table_cell header>{@text}</.table_cell>"
  defp aligned(assigns), do: ~H|<.table_cell align="right" class={@c}>{@text}</.table_cell>|
  defp btn(assigns), do: ~H|<.button phx-click="go" variant={@v}>{@text}</.button>|

  test "a new text of the default cell sends only the text" do
    json = check(&cell/1, %{text: "A"}, text: "B")
    assert byte_size(json) < 60
    json = check(&head_cell/1, %{text: "A"}, text: "B")
    assert byte_size(json) < 60
    json = check(&aligned/1, %{text: "A", c: "x"}, text: "B")
    assert byte_size(json) < 60
  end

  test "the default cell renders like the dynamic path" do
    lit = html(&cell/1, %{text: "A"})
    dyn = html(&aligned2/1, %{text: "A"})
    assert lit == dyn
    assert lit =~ ~s|class="py-[var(--td-py,12px)]|
    assert lit =~ "whitespace-nowrap"
  end

  # `class={false}` (not nil) hits the dynamic clause
  defp aligned2(assigns), do: ~H|<.table_cell class={false}>{@text}</.table_cell>|

  test "a class or align keeps the dynamic classes" do
    assert html(&aligned/1, %{text: "A", c: "x"}) =~ "text-right tabular-nums"
    assert html(&aligned/1, %{text: "A", c: "x"}) =~ " x"
  end

  defp escape(s), do: s |> String.replace("&", "&amp;") |> String.replace(">", "&gt;")

  test "the auto spinner has a literal class, equal to the old string" do
    for {v, tone} <- [{"solid", "text-(--c-on)"}, {"soft", "text-(--c-ink)"}] do
      out = html(&btn/1, %{text: "Go", v: v})
      assert out =~ ~s(data-part="button-auto-spinner")
      assert out =~ ~s|class="#{escape(Button.auto_spinner_classes())} #{tone}"|
    end
  end

  test "a new label of a button does not send the spinner class" do
    json = check(&btn/1, %{text: "Go", v: "solid"}, text: "Stop")
    assert byte_size(json) < 60
    refute json =~ "lu-spin"
    {first, _} = first(&btn/1, %{text: "Go", v: "solid"})
    assert is_binary(first)
    _ = &rendered_to_string/1
  end
end
