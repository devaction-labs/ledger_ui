defmodule LedgerUI.Components.ShellFloatingTest do
  # `shell/1` with `layout="floating"` (rail | submenu | floating page | aside).
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  def page(assigns),
    do: ~H"""
    <.shell layout="floating" id="app" aside_label="Detalhes">
      <:rail>
        <.main_sidebar current="/inbox">
          <:item navigate="/inbox" icon="mail" label="Entrada" count={3} count_tone="warn" />
        </.main_sidebar>
      </:rail>
      <:submenu :if={@with_submenu}>
        <.sub_nav title="Entrada">
          <p>itens</p>
        </.sub_nav>
      </:submenu>
      <:aside :if={@with_aside}>
        <p>detalhes</p>
      </:aside>
      <p>corpo</p>
    </.shell>
    """

  defp html(assigns),
    do: rendered_to_string(page(Map.merge(%{with_submenu: true, with_aside: true}, assigns)))

  test "draws the rail, the sub menu, the floating page and the aside" do
    h = html(%{})

    assert h =~ ~s(data-layout="floating")
    assert h =~ ~s(data-part="shell-rail")
    assert h =~ ~s(data-part="main-sidebar")
    assert h =~ "w-[236px]"
    assert h =~ ~s(data-part="shell-submenu")
    assert h =~ ~s(data-part="shell-main")
    assert h =~ "rounded-[18px]"
    assert h =~ "shadow-sm"
    assert h =~ "md:py-2 md:pr-2"
    assert h =~ ~s(<aside data-part="shell-aside" aria-label="Detalhes")
    assert h =~ "corpo"
    refute h =~ ~s(phx-hook="LedgerUI.Shell")
  end

  test "without :submenu and :aside there is no column" do
    h = html(%{with_submenu: false, with_aside: false})

    refute h =~ ~s(data-part="shell-submenu")
    refute h =~ "<aside"
  end

  test "the :rail slot is required" do
    assert_raise ArgumentError, ~r/needs the :rail slot/, fn ->
      assigns = %{}
      rendered_to_string(~H|<.shell layout="floating">x</.shell>|)
    end
  end

  test "the preview is the rail wireframe" do
    assigns = %{}
    h = rendered_to_string(~H|<.shell variant="preview" layout="floating" />|)
    assert h =~ ~s(data-part="shell-wire-rail")
  end
end
