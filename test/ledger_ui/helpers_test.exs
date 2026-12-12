defmodule LedgerUI.HelpersTest do
  use ExUnit.Case, async: true
  doctest LedgerUI.Helpers
  import LedgerUI.Helpers

  test "cx/1 joins and drops empties" do
    assert cx(["a", nil, false, "", {"b", true}, {"c", nil}, [:d]]) == "a b d"
    assert cx(nil) == ""
  end

  # the implementation before the shortcut for clean strings
  defp old_cx(list), do: list |> old_flatten() |> Enum.join(" ")
  defp old_flatten(list) when is_list(list), do: Enum.flat_map(list, &old_flatten/1)

  defp old_flatten({class, cond}),
    do: if(cond in [nil, false], do: [], else: old_flatten(class))

  defp old_flatten(class) when is_binary(class),
    do: :binary.split(class, [" ", "\n", "\t", "\r"], [:global, :trim_all])

  defp old_flatten(class) when is_atom(class) and class not in [nil, true, false],
    do: [Atom.to_string(class)]

  defp old_flatten(_), do: []

  test "cx/1 gives the same string as the version without the shortcut" do
    strings = [
      "",
      " ",
      "  ",
      "a",
      "a b",
      "a  b",
      " a",
      "a ",
      " a ",
      "a\nb",
      "a\tb",
      "a\r\nb",
      "\n",
      "a b\n",
      "flex items-center [&_kbd]:font-mono",
      "w-[calc(100%-1rem)] hover:bg-(--c)",
      "é ü",
      "a\u00A0b c"
    ]

    cases =
      [nil, false, true, :atom, 12, [], [nil], [[]], {"x", true}, {"x y", false}, {"x  y", 1}] ++
        strings ++
        Enum.map(strings, &{&1, true}) ++
        [strings, [strings, [nil, {"a  b", true}, [:d, " e "]]], Enum.map(strings, &[&1, "z"])]

    for input <- cases, wrapped <- [input, [input], ["k", input, "m"]] do
      assert cx(wrapped) == old_cx(wrapped), "cx(#{inspect(wrapped)})"
    end
  end

  test "bool_attr/1" do
    assert bool_attr(1) == "true"
    assert bool_attr(false) == "false"
  end
end
