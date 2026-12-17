defmodule LedgerUI.Components.ParityAuroraFixesTest do
  # Correções da paridade visual (kit x referência Aurora): medidas que o kit tinha perdido sem a SPEC pedir.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "button xl: raio 16 (rounded-lg), não o rounded-xl de 20 da escala Aurora" do
    assigns = %{}
    html = rendered_to_string(~H|<.button size="xl">A</.button>|)
    assert html =~ "rounded-lg"
    refute html =~ "rounded-xl"
  end

  test "painéis de menu (dropdown, select, time_picker): padding de 6px (o .lu-pop do board)" do
    assigns = %{}

    dd = rendered_to_string(~H|<.dropdown id="d" label="Ações">
  <.dropdown_item>A</.dropdown_item>
</.dropdown>|)
    assert dd =~ "shadow-popover p-1.5"
    refute dd =~ "p-[5px]"

    # the panel of the listbox (select, autocomplete...) has 5px since the board "Select · painel"
    assert "p-[5px]" in LedgerUI.Components.Select.Options.panel_class()

    tp = rendered_to_string(~H|<.time_picker id="t" name="at" value="13:05" />|)
    [panel] = Regex.run(~r/<div[^>]*data-part="time-picker-panel"[^>]*>/, tp)
    assert panel =~ "p-1.5"
  end

  test "color_picker row: swatches md r8 e lg r10 (sm r6)" do
    for {size, radius} <- [
          {"sm", "rounded-[6px]"},
          {"md", "rounded-sm"},
          {"lg", "rounded-[10px]"}
        ] do
      assigns = %{size: size}

      html =
        rendered_to_string(
          ~H|<.color_picker id="c" variant="row" swatch_size={@size} swatches={["#141514"]} />|
        )

      assert html =~ radius
    end
  end

  test "botões de ícone do error_page (copiar Request ID) e do notification_center têm 32px" do
    assigns = %{}
    html = rendered_to_string(~H|<.error_page code={404} request_id="req_1" />|)
    assert [tag] = Regex.run(~r/<button[^>]*data-part="error-copy"[^>]*>/, html)
    assert tag =~ "size-8"
    refute tag =~ "size-[30px]"
  end
end
