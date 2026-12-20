defmodule LedgerUI.Components.CalendarHeatTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @month ~D[2026-11-01]

  defp data do
    [
      %{date: ~D[2026-11-13], count: 8, avatar: %{name: "Ana Reis"}},
      %{date: ~D[2026-11-14], count: 5},
      %{date: ~D[2026-11-15], count: 7},
      %{date: ~D[2026-11-17], count: 12},
      %{date: ~D[2026-11-18], count: 3},
      %{date: ~D[2026-11-26], count: 1}
    ]
  end

  defp cell(html, iso) do
    [tag] = Regex.run(~r/<[a-z]+ [^>]*data-date="#{iso}"[^>]*>/, html)
    tag
  end

  defp render_heat(extra \\ %{}) do
    assigns = Map.merge(%{month: @month, data: data(), today: ~D[2026-11-13]}, extra)

    rendered_to_string(~H"""
    <.calendar_heat month={@month} data={@data} today={@today} locale="pt_BR" />
    """)
  end

  test "grid roles: header row and one row per week" do
    html = render_heat()
    assert html =~ ~s(role="grid")
    assert html =~ ~s(aria-label="novembro 2026")
    assert length(Regex.scan(~r/role="columnheader"/, html)) == 7
    # header + 5 weeks (Nov 2026 starts on a Sunday: mon-start needs 6 rows)
    assert length(Regex.scan(~r/role="row"/, html)) == 7
    assert length(Regex.scan(~r/role="gridcell"/, html)) == 42
  end

  test "week_start mon puts Seg first and sun puts Dom first" do
    mon = render_heat()
    assert mon =~ ~r/columnheader[^>]*>\s*Seg\s*</
    assert [_ | _] = Regex.scan(~r/data-date="2026-10-26"/, mon)

    assigns = %{month: @month}

    sun =
      rendered_to_string(~H|<.calendar_heat month={@month} week_start="sun" locale="pt_BR" />|)

    assert sun =~ ~r/columnheader[^>]*>\s*Dom\s*</
    # Nov 1 2026 is a Sunday: first cell, 5 weeks
    assert Regex.run(~r/data-date="([^"]+)"/, sun) |> List.last() == "2026-11-01"
    assert length(Regex.scan(~r/role="gridcell"/, sun)) == 35
  end

  test "days from the neighbour months are dashed and faded" do
    html = render_heat()
    assert cell(html, "2026-10-26") =~ "border-dashed opacity-40"
    assert cell(html, "2026-10-26") =~ ~s(data-outside="true")
    refute cell(html, "2026-11-10") =~ "opacity-40"
  end

  test "today is the inverse cell with aria-current" do
    html = render_heat()
    c = cell(html, "2026-11-13")
    assert c =~ "bg-inverse text-on-inverse"
    assert c =~ ~s(aria-current="date")
    assert c =~ ~s(data-today="true")
    assert html =~ "opacity-70"
  end

  test "peak :auto is the highest count, solid accent" do
    html = render_heat()
    c = cell(html, "2026-11-17")
    assert c =~ "bg-accent-500 text-on-accent"
    assert c =~ ~s(data-peak="true")
    assert length(Regex.scan(~r/data-peak="true"/, html)) == 1
    assert html =~ "opacity-[.85]"
  end

  test "peak as a date, and nil for none" do
    assigns = %{month: @month, data: data()}

    html =
      rendered_to_string(
        ~H|<.calendar_heat month={@month} data={@data} peak={~D[2026-11-14]} today={~D[2026-11-01]} />|
      )

    assert cell(html, "2026-11-14") =~ ~s(data-peak="true")
    refute cell(html, "2026-11-17") =~ ~s(data-peak)

    none =
      rendered_to_string(~H|<.calendar_heat month={@month} data={@data} peak={nil} />|)

    refute none =~ "data-peak"
  end

  test "tones by quantile over the counts: 1,3,5,7,8,12 in 3 levels" do
    html = render_heat(%{today: ~D[2026-11-01]})
    # sorted 1 3 5 7 8 12, thresholds at index 2 (5) and 4 (8)
    assert cell(html, "2026-11-26") =~ ~s(data-level="1")
    assert cell(html, "2026-11-18") =~ ~s(data-level="1")
    assert cell(html, "2026-11-14") =~ ~s(data-level="2")
    assert cell(html, "2026-11-15") =~ ~s(data-level="2")
    assert cell(html, "2026-11-13") =~ ~s(data-level="3")
    assert cell(html, "2026-11-17") =~ ~s(data-level="3")
    assert cell(html, "2026-11-14") =~ "_15%,"
    assert cell(html, "2026-11-18") =~ "_7%,"
    assert cell(html, "2026-11-15") =~ "_15%,"
    # a day without data has no tone
    assert cell(html, "2026-11-10") =~ ~s(data-level="0")
    assert cell(html, "2026-11-10") =~ "bg-panel"
  end

  test "levels changes the number of tones" do
    assigns = %{month: @month, data: data()}

    html =
      rendered_to_string(~H|<.calendar_heat month={@month} data={@data} levels={5} peak={nil} />|)

    assert html =~ ~s(data-level="5")
    assert html =~ "_22%,"

    two =
      rendered_to_string(~H|<.calendar_heat month={@month} data={@data} levels={2} peak={nil} />|)

    assert two =~ ~s(data-level="2")
    refute two =~ ~s(data-level="3")
  end

  test "aria-labels in pt_BR and en, singular and plural, and unit_label" do
    html = render_heat()
    assert cell(html, "2026-11-17") =~ ~s(aria-label="17 de novembro: 12 pedidos")
    assert cell(html, "2026-11-26") =~ ~s(aria-label="26 de novembro: 1 pedido")

    assigns = %{month: @month, data: data()}
    en = rendered_to_string(~H|<.calendar_heat month={@month} data={@data} locale="en" />|)
    assert cell(en, "2026-11-17") =~ ~s(aria-label="November 17: 12 orders")
    assert en =~ ~r/columnheader[^>]*>\s*Mon\s*</

    unit =
      rendered_to_string(
        ~H|<.calendar_heat month={@month} data={@data} unit_label="visitas" locale="en" />|
      )

    assert cell(unit, "2026-11-17") =~ ~s(aria-label="November 17: 12 visitas")
  end

  test "without on_select: plain divs, no hook, no click" do
    html = render_heat()
    refute html =~ "phx-click"
    refute html =~ "phx-hook"
    refute html =~ "<button"
    refute html =~ "tabindex"
  end

  test "on_select: buttons with phx-click, phx-value-date, hook and roving tabindex" do
    assigns = %{month: @month, data: data()}

    html =
      rendered_to_string(
        ~H|<.calendar_heat month={@month} data={@data} today={~D[2026-11-13]} on_select="pick_day" />|
      )

    c = cell(html, "2026-11-17")
    assert c =~ "<button"
    assert c =~ ~s(type="button")
    assert c =~ ~s(phx-click="pick_day")
    assert c =~ ~s(phx-value-date="2026-11-17")
    assert html =~ ~s(phx-hook="LedgerUI.Calendar")
    assert html =~ ~s(id="calendar-heat-2026-11")
    assert cell(html, "2026-11-13") =~ ~s(tabindex="0")
    assert c =~ ~s(tabindex="-1")
    assert length(Regex.scan(~r/tabindex="0"/, html)) == 1
  end

  test "roving stop falls back to the first day of the month when today is elsewhere" do
    assigns = %{month: @month}

    html =
      rendered_to_string(
        ~H|<.calendar_heat month={@month} today={~D[2026-01-01]} on_select="pick" />|
      )

    assert cell(html, "2026-11-01") =~ ~s(tabindex="0")
  end

  test "the avatar of a day is 16px and the count follows" do
    html = render_heat()
    assert html =~ "--s:16px"
    assert html =~ "AR"
  end

  test "legend is optional and translated" do
    assigns = %{month: @month}
    off = rendered_to_string(~H|<.calendar_heat month={@month} locale="pt_BR" />|)
    refute off =~ "calendar-heat-legend"

    on = rendered_to_string(~H|<.calendar_heat month={@month} legend locale="pt_BR" />|)
    assert on =~ "calendar-heat-legend"
    assert on =~ "Menos"
    assert on =~ "Mais"

    en = rendered_to_string(~H|<.calendar_heat month={@month} legend locale="en" />|)
    assert en =~ "Less"
  end

  test "accepts the month and dates as ISO strings and a custom id" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.calendar_heat id="freq" month="2026-11-20" data={[%{date: "2026-11-17", count: 2}]} />|
      )

    assert html =~ ~s(id="freq")
    assert cell(html, "2026-11-17") =~ "aria-label"
  end
end
