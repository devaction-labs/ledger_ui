defmodule LedgerUI.Components.BrandSwatchesTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "one radio per color, the chosen one checked, round 26px swatches" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.brand_swatches name="brand" value="#4062E0" colors={~w(#0a0a0a #4062e0)} locale="en" />
      """)

    assert length(Regex.scan(~r/type="radio"/, html)) == 2
    assert html =~ ~r/value="#4062e0"[^>]*checked/
    refute html =~ ~r/value="#0a0a0a"[^>]*checked/
    assert html =~ "size-[26px] rounded-full"

    assert html =~
             "peer-checked:shadow-[0_0_0_2px_var(--lu-bg-panel),0_0_0_4px_var(--lu-accent-500)]"

    assert html =~ ~s(style="background:#4062e0")
  end

  test "custom hex field and preview; custom={false} leaves them out; labels" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.brand_swatches
        name="brand"
        value="#4062e0"
        colors={[%{value: "#4062e0", label: "Azul"}]}
        locale="pt_BR"
      />
      """)

    assert html =~ ~s(aria-label="Azul")
    assert html =~ "Cor personalizada:"
    assert html =~ ~s(name="brand_custom")
    assert html =~ ~s(value="4062e0")
    assert html =~ "brand-swatches-preview"

    html =
      rendered_to_string(~H|<.brand_swatches name="b" colors={~w(#fff)} custom={false} />|)

    refute html =~ "brand-swatches-custom"
  end
end
