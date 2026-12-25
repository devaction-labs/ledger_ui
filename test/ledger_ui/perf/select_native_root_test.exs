defmodule LedgerUI.Perf.SelectNativeRootTest do
  # `<.select native>` draws `<option>` and `<optgroup>` as plain tags of the `<select>`, never one
  # function component per option (#302). A component with a single root tag is a root in the diff
  # (`"r":1`) and the client gives each one a new `data-phx-id` when the row of a stream is rendered
  # again: morphdom then swaps the options and the select falls back to the first one.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import LedgerUI.DiffCase

  defp s_flat(assigns) do
    ~H"""
    <.select native id="s" name="s" options={@options} value={@value} />
    """
  end

  defp s_mixed(assigns) do
    ~H"""
    <.select native id="s" name="s" prompt="Any" options={@options} value={@value} />
    """
  end

  defp roots(json), do: json |> String.split(~s("r":1)) |> length() |> Kernel.-(1)

  @flat ~w(a b c d)
  @mixed ["loose1", {"Group A", ["a1", "a2"]}, "loose2", {"Group B", ["b1", "b2"]}, "loose3"]

  describe "no option is a root in the diff" do
    test "flat options" do
      {json, _} = first(&s_flat/1, %{options: @flat, value: "b"})
      assert roots(json) == 0
    end

    test "loose options and groups mixed" do
      {json, _} = first(&s_mixed/1, %{options: @mixed, value: "a2"})
      assert roots(json) == 0
    end

    test "a change of the value is a correct patch and still no root" do
      b = %{options: @flat, value: "b"}
      assert roots(check(&s_flat/1, b, value: "c")) == 0
      each_source(&s_flat/1, b, value: "d", options: ~w(a b c x))

      m = %{options: @mixed, value: "a2"}
      assert roots(check(&s_mixed/1, m, value: "b1")) == 0
      each_source(&s_mixed/1, m, value: "loose3", options: ["z", {"Group A", ["a1", "q"]}])
    end
  end

  describe "order and selection" do
    test "loose options and groups keep their order, with value, selected and disabled" do
      opts = [
        "loose1",
        {"Group A", ["a1", "a2"]},
        %{label: "Off", value: "off", disabled: true},
        {"Group B", ["b1", "b2"]},
        "loose3"
      ]

      {_, html} = first(&s_mixed/1, %{options: opts, value: "b2"})

      order =
        Regex.scan(
          ~r/<optgroup label="([^"]+)"|<option value="([^"]*)"/,
          html,
          capture: :all_but_first
        )
        |> Enum.map(fn [a | rest] -> if a == "", do: hd(rest), else: "G:" <> a end)

      assert order == [
               "",
               "loose1",
               "G:Group A",
               "a1",
               "a2",
               "off",
               "G:Group B",
               "b1",
               "b2",
               "loose3"
             ]

      assert html =~ ~r/<option value="b2" selected/
      assert html =~ ~r/<option value="off"[^>]*disabled/
      assert length(Regex.scan(~r/<option [^>]*selected/, html)) == 1
      assert html =~ ~r/<option value="">\s*Any/
    end

    test "selection of a loose option and of one inside a group" do
      {_, html} = first(&s_mixed/1, %{options: @mixed, value: "loose2"})
      assert html =~ ~r/<option value="loose2" selected/
      refute html =~ ~r/<option value="a1" selected/

      {_, html} = first(&s_mixed/1, %{options: @mixed, value: "a1"})
      assert html =~ ~r/<option value="a1" selected/
      refute html =~ ~r/<option value="loose2" selected/
    end

    test "a group inside a group becomes the next group, in order" do
      tags = fn options, value ->
        {_, html} = first(&s_flat/1, %{options: options, value: value})

        assert length(Regex.scan(~r/<option [^>]*selected/, html)) == 1
        assert html =~ ~r/<option value="#{value}" selected/
        refute html =~ ~r/<optgroup[^>]*>(?:(?!<\/optgroup>).)*<optgroup/s

        ~r/<optgroup label="([^"]+)"|<option value="([^"]*)"/
        |> Regex.scan(html, capture: :all_but_first)
        |> Enum.map(fn [a | rest] -> if a == "", do: hd(rest), else: "G:" <> a end)
      end

      assert tags.([{"Outer", [{"Inner", ["a", "b"]}]}], "b") == ["G:Outer", "G:Inner", "a", "b"]

      nested = [{"O", ["z", {"I", ["a", {"Deep", ["c"]}]}, "y"]}, "x"]

      assert tags.(nested, "c") == ["G:O", "z", "G:I", "a", "G:Deep", "c", "G:O", "y", "x"]
      each_source(&s_flat/1, %{options: nested, value: "c"}, value: "y", options: ["c", "d"])
    end
  end
end
