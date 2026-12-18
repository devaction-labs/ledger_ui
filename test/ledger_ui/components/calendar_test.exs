defmodule LedgerUI.Components.CalendarTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Calendar

  @events [
    %{id: 1, title: "Coelba", date: ~D[2026-10-15], color: "error"},
    %{
      id: 2,
      title: "Visit",
      subtitle: "Santa Mônica",
      date: ~D[2026-10-19],
      start: "10:00",
      end: "11:00"
    }
  ]

  test "month: title, chips with the tone of the color, today marked" do
    assigns = %{events: @events}

    html =
      rendered_to_string(
        ~H|<.calendar id="c" date={~D[2026-10-15]} today={~D[2026-10-19]} events={@events} />|
      )

    assert html =~ "October 2026"
    assert html =~ ~r/class="[^"]*bg-neg-soft text-neg[^"]*"[^>]*>\s*Coelba/
    assert html =~ "bg-inverse px-[5px] font-semibold text-on-inverse"
    assert html =~ ">Sun<"
  end

  test "events become buttons only with on_event; toolbar disabled without handlers" do
    assigns = %{events: @events}

    html = rendered_to_string(~H|<.calendar id="c" date={~D[2026-10-15]} events={@events} />|)
    refute html =~ ~s(phx-value-event)
    assert html =~ ~r/aria-label="Previous"[^>]*disabled/

    html =
      rendered_to_string(~H|<.calendar
  id="c"
  date={~D[2026-10-15]}
  events={@events}
  on_event="ev"
  on_navigate="nav"
  on_view="view"
  on_select="sel"
/>|)

    assert html =~ ~s(phx-click="ev")
    assert html =~ ~s(phx-value-event="1")
    assert html =~ ~s(phx-value-date="2026-09-01")
    assert html =~ ~s(phx-value-view="week")
    assert html =~ ~s(phx-hook="LedgerUI.Calendar")
    assert html =~ ~s(role="grid")
    refute html =~ ~r/aria-label="Previous"[^>]*\sdisabled[\s>]/
  end

  test "crowded days collapse into a more button" do
    assigns = %{
      events: for(i <- 1..5, do: %{title: "E#{i}", date: ~D[2026-10-15]})
    }

    html =
      rendered_to_string(
        ~H|<.calendar id="c" date={~D[2026-10-15]} events={@events} max_events={3} on_select="s" />|
      )

    assert html =~ "+2 more"
    refute html =~ ">E4<"
  end

  test "week view: timed events sit in their hour, others in the all-day row" do
    assigns = %{events: [%{id: 3, title: "Prazo", date: ~D[2026-10-20]} | @events]}

    html =
      rendered_to_string(~H|<.calendar
  id="c"
  view="week"
  date={~D[2026-10-19]}
  events={@events}
  week_start={1}
  show_weekends={false}
/>|)

    assert html =~ "All day"
    assert html =~ "10 – 11"
    assert html =~ "Mon 19"
    refute html =~ "Sat 24"
    assert html =~ ~r/>\s*8:00\s*</
  end

  test "week view: 64px hours, pastel tone cards positioned by the minute, today in neg" do
    assigns = %{
      events: [
        %{
          id: 1,
          title: "Standup",
          date: ~D[2026-12-14],
          start: "08:30",
          end: "09:30",
          tone: "blue"
        },
        %{id: 2, title: "Inbox zero", date: ~D[2026-12-15], start: "09:00", color: "neutral"},
        %{id: 3, title: "Café", date: ~D[2026-12-15], start: "11:45", end: "12:30", tone: "red"},
        %{id: 4, title: "Prazo", date: ~D[2026-12-16]}
      ]
    }

    html =
      rendered_to_string(~H|<.calendar
  id="c"
  view="week"
  date={~D[2026-12-16]}
  today={~D[2026-12-18]}
  now="14:12"
  week_start={1}
  day_start={8}
  day_end={16}
  events={@events}
  locale="pt_BR"
/>|)

    assert html =~ "grid-template-columns:52px repeat(7,1fr)"
    assert html =~ "h-16"
    assert html =~ ~r/>\s*8h\s*</
    assert html =~ "8:30 – 9:30"
    assert html =~ "top:34px;height:60px"
    assert html =~ "top:2px;height:28px"
    assert html =~ "top:50px;height:44px"
    assert html =~ "bg-tone-blue-bg"
    assert html =~ "bg-tone-gray-bg"
    assert html =~ "bg-tone-red-bg"
    assert html =~ "rounded-[7px]"
    refute html =~ "border-l-[3px]"
    assert html =~ ~r/text-neg uppercase|uppercase[^"]*text-neg|font-semibold text-neg/
    assert html =~ "Dez 2026"
    assert html =~ "/ S51"
    assert html =~ "Dia todo"
    assert html =~ ~s(data-part="calendar-now")
    assert html =~ "top:13px"
    assert html =~ "bg-neg"
  end

  test "week view: no all-day row without all-day events; today button and toolbar order" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.calendar
  id="c"
  view="week"
  date={~D[2026-12-16]}
  today={~D[2026-12-18]}
  on_navigate="nav"
  on_view="vw"
/>|)

    refute html =~ "All day"
    refute html =~ ~s(data-part="calendar-now")
    assert html =~ ~s(data-part="calendar-today")
    assert html =~ ~s(phx-value-date="2026-12-18")
    assert [d, w, m] = Regex.scan(~r/data-v="(\w+)"/, html) |> Enum.map(&List.last/1)
    assert {d, w, m} == {"day", "week", "month"}
  end

  test "variant booking: day header with count, 3px tone border, 8:00 hours" do
    assigns = %{
      events: [
        %{
          id: 1,
          title: "08:00–09:00 Elena",
          subtitle: "Yoga",
          date: ~D[2026-12-15],
          start: "08:00",
          end: "09:00",
          tone: "green"
        },
        %{
          id: 2,
          title: "13:00–14:00 Walk…",
          subtitle: "Yoga · Faltou",
          date: ~D[2026-12-18],
          start: "13:00",
          end: "14:00",
          tone: "yellow"
        }
      ]
    }

    html =
      rendered_to_string(~H|<.calendar
  id="b"
  view="week"
  variant="booking"
  date={~D[2026-12-16]}
  today={~D[2026-12-18]}
  week_start={1}
  show_weekends={false}
  day_start={8}
  day_end={15}
  events={@events}
  locale="pt_BR"
/>|)

    assert html =~ "grid-template-columns:52px repeat(5,1fr)"
    assert html =~ "1 agend."
    assert html =~ "0 agend."
    assert html =~ "bg-accent-500"
    assert html =~ "size-[26px]"
    assert html =~ ~r/>\s*seg\s*</
    assert html =~ "border-l-[3px]"
    assert html =~ "border-l-tone-green-solid"
    assert html =~ "border-l-tone-yellow-solid"
    assert html =~ "bg-tone-green-bg"
    assert html =~ "rounded-[4px_7px_7px_4px]"
    assert html =~ ~r/>\s*8:00\s*</
    assert html =~ "08:00–09:00 Elena"
    assert html =~ "Yoga"
    assert html =~ "Yoga · Faltou"
    # the time is the title's: no extra time row
    refute html =~ ~r/block text-muted">\s*08:00–09:00/
  end

  test "event slot and on_event on a block" do
    assigns = %{
      events: [%{id: 9, title: "A", date: ~D[2026-12-14], start: "09:00", end: "10:00"}]
    }

    html =
      rendered_to_string(
        ~H|<.calendar id="c" view="day" date={~D[2026-12-14]} events={@events} on_event="ev">
  <:event :let={e}>[{e.title}]</:event>
</.calendar>|
      )

    assert html =~ "[A]"
    assert html =~ ~s(phx-value-event="9")
  end

  test "day view has a single column" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.calendar id="c" view="day" date={~D[2026-10-19]} locale="pt_BR" />|)

    assert html =~ "grid-template-columns:52px repeat(1,1fr)"
    assert html =~ "Seg 19"
  end

  test "mini: dot marks, selected, range and outside days" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.calendar
  id="m"
  variant="mini"
  header={false}
  card={false}
  date={~D[2026-11-01]}
  today={~D[2026-11-10]}
  selected={~D[2026-11-12]}
  range={{~D[2026-11-20], ~D[2026-11-22]}}
  events={[%{title: "x", date: ~D[2026-11-05]}]}
/>|)

    assert html =~ ~s(data-part="calendar-grid")
    assert html =~ ~r/class="[^"]*after:bg-accent-500[^"]*"[^>]*>\s*5\s*</

    assert html =~
             ~r/class="[^"]*shadow-\[inset_0_0_0_1px_var\(--lu-line-strong\)\][^"]*"[^>]*>\s*10\s*</

    assert html =~ ~r/class="[^"]*bg-inverse[^"]*"[^>]*>\s*12\s*</
    assert html =~ ~r/class="[^"]*rounded-l-\[8px\] rounded-r-none[^"]*"[^>]*>\s*20\s*</

    assert html =~
             ~r/class="[^"]*bg-accent-soft(?: midone:\S+)* rounded-none[^"]*"[^>]*>\s*21\s*</

    assert html =~ ~r/class="[^"]*rounded-r-\[8px\] rounded-l-none[^"]*"[^>]*>\s*22\s*</
    refute html =~ "border-line bg-panel p-3.5"
  end

  test "mini tint marks, legend, months_shown and day ids" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.calendar
  id="m"
  variant="mini"
  marks="tint"
  months_shown={2}
  locale="pt_BR"
  date={~D[2026-11-01]}
  day_id="day"
  legend={[{"Receber", "success"}]}
  events={[%{title: "x", date: ~D[2026-11-05], color: "success"}]}
/>|)

    assert html =~ "Novembro 2026"
    assert html =~ "Dezembro 2026"
    assert html =~ "bg-pos-soft"
    assert html =~ ~s(id="day-2026-11-05")
    assert html =~ "Receber"
  end

  test "mini days are buttons only with on_select (and marked ones when asked)" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.calendar
  id="m"
  variant="mini"
  date={~D[2026-11-01]}
  on_select="pick"
  interactive_marked_only
  events={[%{title: "x", date: ~D[2026-11-05]}]}
/>|)

    assert length(Regex.scan(~r/role="button"/, html)) == 1
    assert html =~ ~s(phx-value-date="2026-11-05")
  end

  test "calendar_range/3" do
    assert calendar_range("month", ~D[2026-10-15]) == {~D[2026-09-27], ~D[2026-10-31]}

    assert calendar_range("week", ~D[2026-10-15], week_start: 1) ==
             {~D[2026-10-12], ~D[2026-10-18]}

    assert calendar_range("day", ~D[2026-10-15]) == {~D[2026-10-15], ~D[2026-10-15]}
  end

  test "event slot replaces the chip content" do
    assigns = %{events: @events}

    html =
      rendered_to_string(~H"""
      <.calendar id="c" date={~D[2026-10-15]} events={@events}>
        <:event :let={e}>[{e.title}]</:event>
      </.calendar>
      """)

    assert html =~ "[Coelba]"
  end

  describe "due_calendar" do
    test "status from the date, badges and amounts" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.due_calendar
  today={~D[2026-10-19]}
  locale="pt_BR"
  currency="R$ "
  items={[
    %{date: ~D[2026-10-18], title: "A", subtitle: "s", amount: 4280},
    %{date: ~D[2026-10-19], title: "B", amount: 3500.5},
    %{date: ~D[2026-10-21], title: "C", amount: "txt"}
  ]}
/>|)

      assert html =~ ~r/class="[^"]*bg-neg-soft text-neg[^"]*"[^>]*>Vencida/
      assert html =~ ~r/class="[^"]*bg-accent-soft text-accent-content[^"]*"[^>]*>Hoje/
      assert html =~ ~r/class="[^"]*bg-sunken text-ink-2[^"]*"[^>]*>Agendada/
      assert html =~ "R$ 4.280"
      assert html =~ "R$ 3.500,50"
      assert html =~ ">txt<"
      assert html =~ "bg-inverse text-on-inverse"
    end

    test "explicit status wins" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.due_calendar
  today={~D[2026-10-19]}
  items={[%{date: ~D[2026-10-21], title: "A", status: "overdue", status_label: "Late"}]}
/>|)

      assert html =~ ~r/class="[^"]*bg-neg-soft text-neg[^"]*"[^>]*>Late/
    end

    test "animated: staged rows, blinking overdue badge, lowercase weekday, warn today" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.due_calendar
  animated
  today={~D[2026-10-19]}
  items={[%{date: ~D[2026-10-18], title: "A"}, %{date: ~D[2026-10-19], title: "B"}]}
/>|)

      assert html =~ "animate-[mo-stg_6s"
      assert html =~ "animate-[mo-blink_1.4s_ease-in-out_infinite]"
      assert html =~ "--dl:0.4s"
      assert html =~ "bg-warn-soft text-warn"
      assert html =~ ~r/opacity-75">sun</
    end
  end
end
