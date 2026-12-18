defmodule LedgerUI.Components.TaskTableTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp groups do
    [
      %{
        id: "discovery",
        label: "Discovery",
        tone: "blue",
        count: 14,
        page: 1,
        page_size: 5,
        total: 14,
        rows: [
          %{
            id: "T-101",
            status: "progress",
            priority: %{tone: "blue", label: "Normal"},
            title: "Test the team permissions",
            subtasks: 12,
            label: "Discovery",
            date: "3 jan",
            assignee: %{name: "Ana Nogueira", tone: "blue"}
          },
          %{id: "T-102", status: "done", title: "Plan the referral flow"}
        ]
      },
      %{
        id: "prototype",
        label: "Prototype",
        tone: "violet",
        count: 49,
        page: 10,
        page_size: 5,
        total: 49,
        rows: []
      }
    ]
  end

  defp render(extra \\ []) do
    assigns = %{groups: groups(), extra: extra}

    rendered_to_string(~H"""
    <.task_table
      id="signetum"
      title="Signetum"
      tone="orange"
      count={143}
      groups={@groups}
      on_page="group_page"
      {@extra}
    >
      <:filters>CHIPS-ROW</:filters>
      <:actions>ACTIONS</:actions>
    </.task_table>
    """)
  end

  test "the panel: colour square, name, visibility icon, count, filters and actions" do
    html = render()
    assert html =~ ~r/<section[^>]*id="signetum"[^>]*data-variant="overview"/
    assert html =~ "bg-tone-orange-solid"
    assert html =~ "Signetum"
    assert html =~ ~s(data-icon="eye")
    assert html =~ ~s(aria-label="Visible to the team")
    assert html =~ ~r/data-part="task-table-count"[^>]*>143</
    assert html =~ "CHIPS-ROW"
    assert html =~ "ACTIONS"
    assert html =~ "rounded-lg"
  end

  test "a group is # LABEL in its tone with a counter" do
    html = render()
    assert html =~ ~r/text-tone-blue-solid">#<\/span>\s*<span>Discovery/
    assert html =~ ~r/text-tone-violet-solid">#<\/span>\s*<span>Prototype/
    assert html =~ "uppercase"
    assert html =~ "tracking-[.06em]"
  end

  test "group actions are drawn only when their event is given" do
    refute render() =~ ~s(data-icon="eye-off")

    html = render(on_group_hide: "hide", on_group_sort: "sort", on_group_more: "more")

    for {icon, ev} <- [{"eye-off", "hide"}, {"sort", "sort"}, {"more-h", "more"}] do
      assert html =~ ~s(data-icon="#{icon}")
      assert html =~ ~s(phx-click="#{ev}")
    end

    assert html =~ ~s(phx-value-group="discovery")
    assert html =~ ~s(aria-label="Hide group")
  end

  test "a row is 38px in a thin card: status, priority, title, subtasks, label, date, assignee" do
    html = render()
    assert html =~ "h-[38px]"
    assert html =~ "rounded-md border border-line bg-panel"
    assert html =~ ~s(data-status="progress")
    assert html =~ ~s(data-part="task-priority")
    assert html =~ ~r/data-part="task-priority".*data-icon="flag"/s
    refute html =~ "bookmark"
    assert html =~ "text-tone-blue-solid"
    assert html =~ "Test the team permissions"
    assert html =~ ~s(title="12 subtasks")
    assert html =~ "# Discovery"
    assert html =~ "3 jan"
    assert html =~ ~s(aria-label="Ana Nogueira")

    order = [
      "data-status",
      "task-priority",
      "Test the team",
      "task-subtasks",
      "task-label",
      "task-date",
      "task-assignee"
    ]

    positions = for m <- order, do: elem(:binary.match(html, m), 0)
    assert positions == Enum.sort(positions)
  end

  test "optional parts and an unassigned task" do
    html = render()
    assert html =~ "Plan the referral flow"
    assert html =~ "Unassigned"
    assert html =~ "border-dashed"
  end

  test "the pager of a group: range, page of pages and the events" do
    html = render()
    assert html =~ "1–5 of 14"
    assert html =~ "1 / 3"
    assert html =~ "46–49 of 49"
    assert html =~ "10 / 10"

    assert html =~
             ~r/phx-click="group_page"[^>]*phx-value-group="discovery"[^>]*phx-value-page="2"/

    # the first page cannot go back, the last cannot go forward
    assert html =~ ~r/<button[^>]*aria-label="Previous page"[^>]*disabled/
    assert html =~ ~r/<button[^>]*aria-label="Next page"[^>]*disabled/
  end

  test "on_row makes the rows buttons with the id" do
    html = render(on_row: "open")
    assert html =~ ~r/role="button"[^>]*phx-click="open"[^>]*phx-value-id="T-101"/
    refute render() =~ ~s(role="button" tabindex)
  end

  test "Portuguese" do
    html = render(locale: "pt_BR")
    assert html =~ "1–5 de 14"
    assert html =~ "Sem responsável"
    assert html =~ "12 subtarefas"
    assert html =~ "Página anterior"
  end
end
