defmodule LedgerUI.Components.AutocompleteTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Autocomplete
  alias Phoenix.LiveView.JS

  defp ff(params), do: to_form(params, as: "f")

  test "shows the chosen label and submits the value through a hidden input" do
    assigns = %{f: ff(%{"city" => "ssa"})}

    html =
      rendered_to_string(~H"""
      <.autocomplete field={@f[:city]} options={[{"Salvador", "ssa"}, {"Santos", "snt"}]} label="City" />
      """)

    assert html =~ ~s(phx-hook="LedgerUI.Autocomplete")
    assert html =~ ~s(value="Salvador")
    assert html =~ ~s(<input type="hidden" name="f[city]" value="ssa")
    assert html =~ ~r/data-part="listbox-option"[^>]*aria-selected="true"/
    assert html =~ ~s(role="listbox")
    assert html =~ "City"
  end

  test "display_value stands in for a value that is not among the options" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.autocomplete name="c" value="9" display_value="Acme" options={[]} />|
      )

    assert html =~ ~s(value="Acme")
  end

  test "free_text uses the typed text as value" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.autocomplete name="city" value="Lisbon" options={~w(a)} free_text />|
      )

    assert html =~ ~s(data-lu-free)
    assert html =~ ~s(name="city" value="Lisbon")
  end

  test "cache is on by default and cache={false} writes the opt-out" do
    assigns = %{}

    on = rendered_to_string(~H|<.autocomplete name="c" options={[]} on_search="find" />|)
    refute on =~ "data-lu-cache"

    off =
      rendered_to_string(
        ~H|<.autocomplete name="c" options={[]} on_search="find" cache={false} />|
      )

    assert off =~ ~s(data-lu-cache="false")
  end

  test "server search, create row and events" do
    assigns = %{js: JS.push("created")}

    html =
      rendered_to_string(~H"""
      <.autocomplete
        name="c"
        options={[]}
        on_search="find"
        debounce={150}
        search_threshold={2}
        create="Add “%{query}”"
        on_create="new_customer"
        target="#box"
        clearable
        open_on_focus
      />
      """)

    assert html =~ ~s(data-lu-on-search="find")
    assert html =~ ~s(data-lu-debounce="150")
    assert html =~ ~s(data-lu-threshold="2")
    assert html =~ ~s(data-lu-create=)
    assert html =~ ~s(data-lu-on-create="new_customer")
    assert html =~ "data-lu-open-on-focus"
    assert html =~ "data-lu-clear"
    assert html =~ ~s(role="status")

    html =
      rendered_to_string(~H|<.autocomplete name="c" options={[]} create="x" on_create={@js} />|)

    assert html =~ ~s(data-lu-on-create="[[&quot;push&quot;)
  end

  test "hint, icon, initials and disabled options" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.autocomplete
        name="c"
        size="lg"
        options={[
          %{label: "Ana Souza", value: "1", hint: "ana@x", initials: "AS"},
          %{label: "Off", value: "2", disabled: true, icon: "building"}
        ]}
      />
      """)

    assert html =~ ~r/data-part="listbox-option-right"[^>]*>\s*ana@x\s*<\/span>/
    assert html =~ ~s(data-part="person-avatar")
    assert html =~ ~s(aria-disabled="true")
    assert html =~ "h-10"
  end

  test "an option's :tone picks the avatar color" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.autocomplete
        id="ac-tone"
        name="c"
        options={[%{label: "Ana Souza", value: "1", initials: "AS", tone: "t3"}]}
      />
      """)

    assert html =~ "bg-[#e3e6fb]"
  end

  test "option_wrap puts the wrap classes on the panel and leaves the field and the rows alone" do
    assigns = %{long: "FUNDO MUNICIPAL DE SAÚDE DE SÃO JOÃO DA BOA VISTA"}
    off = rendered_to_string(~H|<.autocomplete id="a" name="a" options={[@long]} />|)
    on = rendered_to_string(~H|<.autocomplete id="a" name="a" options={[@long]} option_wrap />|)

    for c <-
          ~w([&amp;_[data-part=listbox-option]]:h-auto! [&amp;_[data-part=listbox-option]]:min-h-[34px] [&amp;_[data-lu-lbl]]:whitespace-normal [&amp;_[data-lu-lbl]]:[overflow-wrap:anywhere]) do
      refute off =~ c
      assert on =~ c
    end

    assert off =~ "[&amp;_[data-lu-lbl]]:truncate"
    refute on =~ "[&amp;_[data-lu-lbl]]:truncate"
    refute on =~ "option_wrap"
    strip = &String.replace(&1, ~r/class="[^"]*"/, "")
    assert strip.(on) == strip.(off)
    field = &(&1 |> String.split(~s(id="a-list")) |> hd())
    assert field.(on) == field.(off)
  end

  test "label_hint sits beside the label, muted, as in input" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.autocomplete id="c" name="c" label="Cliente" label_hint="opcional" options={["A"]} />
      """)

    assert html =~ ~r|data-part="label-hint" class="[^"]*text-muted">opcional</span>|
    assert html =~ "Cliente"

    plain =
      rendered_to_string(~H|<.autocomplete id="c" name="c" label="Cliente" options={["A"]} />|)

    refute plain =~ "label-hint"
  end

  test "required: the asterisk after the label, `required` stays on the input (#394)" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.autocomplete id="a" name="n" options={~w(a b)} label="City" required />|
      )

    assert html =~ ~s(City<span data-part="label-required" class="text-neg">*</span>)

    assert html =~ ~r/<input[^>]*data-part="autocomplete-input"[^>]*\srequired/ or
             html =~ ~r/<input[^>]*\srequired[^>]*data-part="autocomplete-input"/

    plain =
      rendered_to_string(~H|<.autocomplete id="a" name="n" options={~w(a b)} label="City" />|)

    refute plain =~ "label-required"

    nolabel = rendered_to_string(~H|<.autocomplete id="a" name="n" options={~w(a b)} required />|)
    refute nolabel =~ "label-required"
  end
end
