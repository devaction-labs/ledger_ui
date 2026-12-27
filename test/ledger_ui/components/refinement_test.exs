defmodule LedgerUI.Components.RefinementTest do
  use ExUnit.Case, async: true
  use LedgerUI
  import Phoenix.Component
  import Phoenix.LiveViewTest

  alias LedgerUI.Components.Modal.Support

  defp class_of(html, selector) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query(selector)
    |> LazyHTML.attribute("class")
    |> hd()
  end

  describe "a panel appears with the motion of the select" do
    for {name, selector} <- [
          date_picker: "#x-pop",
          datetime_picker: "#x-pop",
          time_picker: "#x-pop",
          autocomplete: "[data-part=autocomplete-panel]",
          phone_input: "[data-part=phone-panel]"
        ] do
      test "#{name}" do
        html =
          render_component(&panel/1, name: unquote(name))

        assert class_of(html, unquote(selector)) =~ Support.open_class()
      end
    end

    test "an inline calendar does not animate" do
      assigns = %{}
      html = rendered_to_string(~H|<.date_picker id="x" name="d" inline />|)
      refute class_of(html, "#x-pop") =~ "starting:"
    end

    test "a side panel only fades: its hook reads the rectangle to flip it" do
      refute Support.open_fade_class() =~ "scale"
    end
  end

  describe "the click area of a small control is at least 24px" do
    test "bare checkbox: 24px, and the input stays out of the positioned layer (drag grip of a table)" do
      assigns = %{}
      html = rendered_to_string(~H|<.checkbox id="x" name="c" aria-label="Row" />|)
      assert class_of(html, "input[type=checkbox]") =~ "before:size-6"
      refute "relative" in String.split(class_of(html, "input[type=checkbox]"))
    end

    test "remove button of a chip: 14px + 2 x 5px" do
      assigns = %{}
      html = rendered_to_string(~H|<.chip label="Ana" on_remove="remove" />|)
      assert class_of(html, "[data-part=chip-remove]") =~ "before:-inset-[5px]"
    end
  end

  def panel(%{name: :date_picker} = assigns), do: ~H|<.date_picker id="x" name="d" />|
  def panel(%{name: :datetime_picker} = assigns), do: ~H|<.datetime_picker id="x" name="d" />|
  def panel(%{name: :time_picker} = assigns), do: ~H|<.time_picker id="x" name="d" />|

  def panel(%{name: :autocomplete} = assigns),
    do: ~H|<.autocomplete id="x" name="d" options={["Ana"]} />|

  def panel(%{name: :phone_input} = assigns), do: ~H|<.phone_input id="x" name="d" />|
end
