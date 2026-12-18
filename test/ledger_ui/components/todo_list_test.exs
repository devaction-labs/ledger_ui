defmodule LedgerUI.Components.TodoListTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @groups [
    %{
      id: "week",
      title: "Esta semana",
      tone: "cyan",
      items: [
        %{id: 1, title: "Texto da página de preços"},
        %{id: 2, title: "Notas do teste de usabilidade", done: true}
      ]
    },
    %{id: "me", title: "Pessoal", open: false, items: []}
  ]

  test "colored foldable groups with checkboxes" do
    assigns = %{groups: @groups}
    html = rendered_to_string(~H|<.todo_list id="t" groups={@groups} locale="pt_BR" />|)

    assert html =~ ~s(id="t-week")
    assert html =~ "text-tone-cyan-fg"
    assert html =~ "<details"
    assert length(Regex.scan(~r/<details[^>]* open/, html)) == 1
    assert html =~ ~s(role="checkbox")
    assert html =~ ~s(aria-checked="true")
    assert html =~ ~s(aria-checked="false")
    assert html =~ "border-[1.5px]"
    assert html =~ "bg-accent-500"
    assert html =~ "line-through"
    assert html =~ "h-[30px]"
    assert html =~ "text-[13.5px]"
    # no handlers: the boxes are disabled and there is no add row
    assert html =~ ~r/role="checkbox"[^>]*\sdisabled[\s>]/
    refute html =~ "todo-add"
  end

  test "events: toggle and add" do
    assigns = %{groups: @groups}

    html =
      rendered_to_string(
        ~H|<.todo_list id="t" groups={@groups} on_toggle="tg" on_add="ad" locale="pt_BR" />|
      )

    assert html =~ ~s(phx-click="tg")
    assert html =~ ~s(phx-value-id="1")
    assert html =~ ~s(phx-value-group="week")
    assert html =~ ~s(phx-value-done="true")
    assert html =~ ~s(phx-value-done="false")
    assert html =~ ~s(phx-click="ad")
    assert html =~ "A fazer"
    refute html =~ ~r/role="checkbox"[^>]*\sdisabled[\s>]/
  end

  test "english add text and add_label" do
    assigns = %{groups: @groups}

    assert rendered_to_string(~H|<.todo_list id="t" groups={@groups} on_add="ad" locale="en" />|) =~
             "To do"

    assert rendered_to_string(
             ~H|<.todo_list id="t" groups={@groups} on_add="ad" add_label="Nova" />|
           ) =~ "Nova"
  end
end
