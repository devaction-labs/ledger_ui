defmodule LedgerUI.Components.NextUpTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @items [
    %{title: "Demo do sprint 22", meta: "Hoje · 15:00", tag: "em 2 h", tone: "blue"},
    %{title: "Crítica de design com a Signetum", meta: "Qui 12 nov · 10:30"},
    %{title: "Standup", meta: "Dias úteis · 9:30", icon: "clock", navigate: "/agenda"}
  ]

  test "card with title, rows, meta and tag" do
    assigns = %{items: @items}
    html = rendered_to_string(~H|<.next_up items={@items} locale="pt_BR" />|)

    for c <- ["rounded-lg", "border-line-strong", "p-4", "bg-panel", "size-8", "font-medium"],
        do: assert(html =~ c)

    assert html =~ "A seguir"
    assert html =~ "Demo do sprint 22"
    assert html =~ "Hoje · 15:00"
    assert html =~ "em 2 h"
    assert html =~ "text-muted"
    assert length(Regex.scan(~r/data-part="next-up-item"/, html)) == 3
  end

  test "english title, own title and a link row" do
    assigns = %{items: @items}
    assert rendered_to_string(~H|<.next_up items={@items} locale="en" />|) =~ "Up next"
    assert rendered_to_string(~H|<.next_up items={@items} title="Hoje" />|) =~ ">Hoje<"

    html = rendered_to_string(~H|<.next_up items={@items} />|)
    assert length(Regex.scan(~r/<a /, html)) == 1
    assert html =~ ~s(href="/agenda")
  end
end
