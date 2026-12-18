defmodule LedgerUI.Components.SettingsFormTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "card with title, rows of 300px label and control, and the footer" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.settings_form title="Aparência" on_cancel="cancel" locale="pt_BR" phx-submit="save">
        <:row label="Logo da empresa" help="Atualize o logo.">CTRL-A</:row>
        <:row label="Sidebar transparente">CTRL-B</:row>
      </.settings_form>
      """)

    assert html =~ ~r/<form[^>]*rounded-xl[^>]*border-line-strong[^>]*bg-panel[^>]*p-6/
    assert html =~ ~r/<h2[^>]*text-xl[^>]*font-semibold[^>]*>Aparência/
    assert html =~ "grid-cols-[300px_1fr]"
    assert html =~ "border-line"
    assert html =~ ~r/font-medium[^>]*>Logo da empresa<\/b>/
    assert html =~ ~r/text-muted[^>]*>Atualize o logo\./
    assert html =~ "CTRL-A" and html =~ "CTRL-B"
    assert html =~ ~s(phx-submit="save")
    assert html =~ ~r/phx-click="cancel"[^>]*>\s*Cancelar/
    assert html =~ ~r/type="submit"[^>]*>\s*Salvar alterações/
    assert length(String.split(html, "settings-row\"")) == 3
  end

  test "no on_cancel draws no Cancel; footer={false} and the slot" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.settings_form locale="en">
  <:row label="A">x</:row>
</.settings_form>|)

    refute html =~ "Cancel"
    assert html =~ "Save changes"

    html =
      rendered_to_string(~H|<.settings_form footer={false}>
  <:row label="A">x</:row>
</.settings_form>|)

    refute html =~ "settings-form-footer"

    html =
      rendered_to_string(~H"""
      <.settings_form on_cancel="c">
        <:row label="A">x</:row>
        <:footer_actions>MEU-RODAPE</:footer_actions>
      </.settings_form>
      """)

    assert html =~ "MEU-RODAPE"
    refute html =~ "Cancel"
  end
end
