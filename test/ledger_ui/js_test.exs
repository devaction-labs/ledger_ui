defmodule LedgerUI.JSTest do
  use ExUnit.Case, async: true

  alias Phoenix.LiveView.JS

  test "insert_at_cursor/1 is a dispatch of lu:insert with the text in detail" do
    js = LedgerUI.JS.insert_at_cursor(to: "#msg", text: "{{cliente.nome}}")

    assert js ==
             JS.dispatch(%JS{}, "lu:insert", to: "#msg", detail: %{"text" => "{{cliente.nome}}"})

    assert [
             [
               "dispatch",
               %{event: "lu:insert", to: "#msg", detail: %{"text" => "{{cliente.nome}}"}}
             ]
           ] =
             js.ops
             |> Enum.map(fn [op, args] -> [op, args] end)
  end

  test "chains after other commands" do
    js = JS.push("used") |> LedgerUI.JS.insert_at_cursor(to: "#msg", text: "x")
    assert [["push", _], ["dispatch", %{event: "lu:insert"}]] = js.ops
  end

  test "a module with alias Phoenix.LiveView.JS still compiles and calls it by full name" do
    [{mod, _}] =
      Code.compile_string("""
      defmodule LedgerUI.JSTest.Alias do
        alias Phoenix.LiveView.JS
        def go, do: JS.push("a") |> LedgerUI.JS.insert_at_cursor(to: "#t", text: "y")
      end
      """)

    assert %JS{} = mod.go()
  end

  test "text may be empty and keeps special characters" do
    assert %JS{ops: [["dispatch", %{detail: %{"text" => ""}}]]} =
             LedgerUI.JS.insert_at_cursor(to: "#a", text: "")

    assert %JS{ops: [["dispatch", %{detail: %{"text" => "\"<b>'\n"}}]]} =
             LedgerUI.JS.insert_at_cursor(to: "#a", text: "\"<b>'\n")
  end

  test "errors: missing, wrong type and unknown keys" do
    assert_raise ArgumentError, ~r/requires `to:`/, fn ->
      LedgerUI.JS.insert_at_cursor(text: "x")
    end

    assert_raise ArgumentError, ~r/requires `to:`/, fn ->
      LedgerUI.JS.insert_at_cursor(to: nil, text: "x")
    end

    assert_raise ArgumentError, ~r/requires `text:`/, fn ->
      LedgerUI.JS.insert_at_cursor(to: "#a")
    end

    assert_raise ArgumentError, ~r/requires `text:`/, fn ->
      LedgerUI.JS.insert_at_cursor(to: "#a", text: 1)
    end

    assert_raise ArgumentError, ~r/unknown option.*:foo/, fn ->
      LedgerUI.JS.insert_at_cursor(to: "#a", text: "x", foo: 1)
    end

    assert_raise ArgumentError, ~r/keyword list/, fn -> LedgerUI.JS.insert_at_cursor([1]) end
  end
end
