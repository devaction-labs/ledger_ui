defmodule LedgerUI.Components.StatusDotTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp dot(status, extra \\ %{}) do
    assigns = Map.merge(%{status: status, locale: nil}, extra)
    rendered_to_string(~H|<.status_dot status={@status} locale={@locale} />|)
  end

  test "the four states, 16px" do
    for s <- ~w(todo progress review done) do
      html = dot(s)
      assert html =~ "size-4"
      assert html =~ "rounded-full"
      assert html =~ ~s(data-status="#{s}")
      assert html =~ ~s(role="img")
    end

    assert dot("todo") =~ "shadow-[inset_0_0_0_1.5px_var(--lu-subtle)]"
    assert dot("progress") =~ "bg-tone-yellow-solid"
    assert dot("progress") =~ "after:h-[1.5px]"
    assert dot("review") =~ "shadow-[inset_0_0_0_1.5px_var(--lu-accent-500)]"
    assert dot("review") =~ "after:bg-accent-500"
    assert dot("done") =~ "bg-tone-green-solid"
    assert dot("done") =~ ~s(data-icon="check")
    refute dot("todo") =~ "data-icon"
  end

  test "accessible name in the locale; label replaces it" do
    assert dot("review", %{locale: "en"}) =~ ~s(aria-label="In review")
    assert dot("done", %{locale: "pt_BR"}) =~ ~s(aria-label="Feito")
    assigns = %{}

    assert rendered_to_string(~H|<.status_dot status="done" label="Concluída" />|) =~
             ~s(aria-label="Concluída")
  end
end
