defmodule LedgerUI.Components.RingMonthTest do
  use ExUnit.Case, async: true

  import LedgerUI.DiffCase

  alias LedgerUI.Components.RingMonth

  @series [
    %{id: :direct, label: "Venda direta", color: "c1", pending: 3_500},
    %{id: :cd, label: "Reposição do CD", color: "c2", pending: 0},
    %{id: :online, label: "Loja online", color: "c3"}
  ]

  defp days_data(n) do
    for d <- 1..n,
        do: %{direct: 1_000 * d, cd: 500 + d * 10, online: if(rem(d, 3) == 0, do: 300, else: 0)}
  end

  defp base(extra \\ %{}) do
    Map.merge(
      %{
        id: "r",
        days: 30,
        today: 24,
        month: ~D[2026-11-01],
        series: @series,
        days_data: days_data(24),
        last_month: for(d <- 1..30, do: 12_000 + d * 100),
        target: 400_000,
        pace: 400_000,
        format: &Integer.to_string(round(&1)),
        size: 380,
        progress_only: false,
        label: nil,
        labels: %{},
        class: nil,
        rest: %{},
        locale: "pt_BR",
        center: [
          %{__slot__: :center, inner_block: nil, label: "Recebimentos", value: "R$ 1", sub: "76%"}
        ]
      },
      extra
    )
  end

  defp render(assigns), do: html(&RingMonth.ring_month/1, assigns)
  defp doc(assigns), do: assigns |> render() |> LazyHTML.from_fragment()
  defp q(doc, sel), do: LazyHTML.query(doc, sel)
  defp count(doc, sel), do: doc |> q(sel) |> Enum.count()
  defp attr(node, name), do: node |> LazyHTML.attribute(name) |> List.first()

  describe "render and a11y" do
    test "role img with a summary, a hidden table with a row per day" do
      d = doc(base())
      [svg] = q(d, "svg") |> Enum.to_list()
      assert attr(svg, "role") == "img"
      assert attr(svg, "aria-label") =~ "Recebimentos: R$ 1, dia 24 de 30"
      assert attr(svg, "aria-label") =~ "Abaixo do ritmo"
      assert count(d, "table.sr-only tbody tr") == 30
      assert count(d, "table.sr-only thead th") == 6
      assert d |> q("table caption") |> LazyHTML.text() == "Recebimentos"
    end

    test "the labels are 1, 8, 15, 22 and 29 and the day 1 mark is at the top" do
      d = doc(base())

      labels =
        d
        |> q("[data-part=ring-month-day-label]")
        |> Enum.map(&LazyHTML.text/1)
        |> Enum.map(&String.trim/1)

      assert labels == ~w(1 8 15 22 29)
      [mark] = q(d, "[data-part=ring-month-start]") |> Enum.to_list()
      assert attr(mark, "x1") == "160"
    end
  end

  describe "geometry" do
    # a spoke is a vertical path `M160 y1Vy2` in a group rotated by the angle of its day
    defp ys(seg) do
      [_, a, b] = Regex.run(~r/^M160 ([\d.]+)V([\d.]+)$/, attr(seg, "d"))
      {tof(a), tof(b)}
    end

    defp tof(s), do: s |> Float.parse() |> elem(0)

    defp rot(d, day) do
      [g] = d |> q("[data-day='#{day}'] > g") |> Enum.to_list()
      [_, deg] = Regex.run(~r/^rotate\(([\d.]+) 160 160\)$/, attr(g, "transform"))
      tof(deg)
    end

    # day 1: 40/30/30 of the biggest day (100) = 18, 13.5 and 13.5 of the 45 of the spoke: three capsules
    defp stacked do
      data =
        for d <- 1..24,
            do: if(d == 1, do: %{direct: 40, cd: 30, online: 30}, else: %{direct: 100})

      base(%{days_data: data, last_month: []})
    end

    test "one group per day, the stack of day 1 starts at the top, a segment per series with a value" do
      d = doc(stacked())
      assert count(d, "[data-tgt=day]") == 30
      segs = d |> q("[data-day='1'] path[data-n]") |> Enum.to_list()
      assert Enum.map(segs, &attr(&1, "data-n")) == ~w(s1 s2 s3)
      assert rot(d, 1) == 0.0
      assert count(d, "[data-day='3'] path[data-n]") == 1
      # going outwards: y gets smaller
      starts = Enum.map(segs, &(ys(&1) |> elem(0)))
      assert starts == Enum.sort(starts, :desc)
    end

    test "3px of real gap between the segments: the ends retreat 5.5 (capsules of 8px with round caps)" do
      [a, b, c] = stacked() |> doc() |> q("[data-day='1'] path[data-n]") |> Enum.to_list()
      {a1, a2} = ys(a)
      {b1, b2} = ys(b)
      {c1, _} = ys(c)
      # centre line of the first capsule starts at r0 (80) + 5.5
      assert_in_delta 160 - a1, 80 + 5.5, 0.1
      # the end of one and the start of the next are 11 apart: 11 - 2 * 4 (cap) = 3
      assert_in_delta a2 - b1, 11, 0.2
      assert_in_delta b2 - c1, 11, 0.2
    end

    test "a segment too short for a capsule merges into the longest one: no dots, the length of the spoke is kept" do
      # day 1: 90 / 6 / 4 of 100: 40.5 + 2.7 + 1.8 (the two short ones are under 12)
      data =
        for d <- 1..24,
            do: if(d == 1, do: %{direct: 90, cd: 6, online: 4}, else: %{direct: 100})

      d = doc(base(%{days_data: data, last_month: []}))
      [seg] = d |> q("[data-day='1'] path[data-n]") |> Enum.to_list()
      assert attr(seg, "data-n") == "s1"
      {y1, y2} = ys(seg)
      assert_in_delta 160 - y1, 80 + 5.5, 0.1
      assert_in_delta 160 - y2, 80 + 45.0 - 5.5, 0.1

      # the middle one is the longest: it takes what the short ones had, the others stay
      data2 =
        for d <- 1..24,
            do: if(d == 1, do: %{direct: 3, cd: 60, online: 37}, else: %{direct: 100})

      d2 = doc(base(%{days_data: data2, last_month: []}))
      segs = d2 |> q("[data-day='1'] path[data-n]") |> Enum.to_list()
      assert Enum.map(segs, &attr(&1, "data-n")) == ~w(s2 s3)
      {_, y2a} = ys(hd(segs))
      {b1, _} = ys(List.last(segs))
      assert_in_delta y2a - b1, 11, 0.2
      # the day total (3 + 60 + 37 = 100 of 100) still reaches the 45 of the spoke
      {_, ye} = ys(List.last(segs))
      assert_in_delta 160 - ye, 80 + 45.0 - 5.5, 0.1
    end

    test "day 2 is 12 degrees clockwise of day 1 (30 days) and 360/31 with 31 days" do
      assert rot(doc(base()), 2) == 12.0
      d31 = doc(base(%{days: 31, days_data: days_data(24), last_month: []}))
      assert_in_delta rot(d31, 2), 360 / 31, 0.05
    end

    test "future days are grey (data-n x), from the last month; no data, no spoke" do
      d = doc(base())
      [seg] = q(d, "[data-day='25'] path[data-n]") |> Enum.to_list()
      assert attr(seg, "data-n") == "x"
      assert count(doc(base(%{last_month: []})), "[data-day='25'] path[data-n]") == 0
      assert count(doc(base(%{last_month: []})), "[data-day='25'] [data-h]") == 0
    end

    test "the longest day takes the full spoke length" do
      data = for d <- 1..24, do: %{direct: if(d == 5, do: 100, else: 10)}
      d = doc(base(%{last_month: [], days_data: data, series: [hd(@series)]}))
      [seg] = d |> q("[data-day='5'] path[data-n]") |> Enum.to_list()
      {_, y2} = ys(seg)
      assert_in_delta 160 - y2, 125 - 5.5, 0.1
    end

    test "the outer ring: an arc per series with data, a trail for the rest, the pace circle" do
      d = doc(base())
      assert count(d, "[data-tgt=series]") == 3
      assert count(d, "[data-part=ring-month-trail]") == 1
      assert count(d, "[data-part=ring-month-pace]") == 1

      assert count(
               doc(base(%{today: 30, days_data: days_data(30)})),
               "[data-part=ring-month-trail]"
             ) == 0

      assert count(doc(base(%{pace: nil})), "[data-part=ring-month-pace]") == 0
    end

    # clockwise angle from the top of the pace circle, in degrees
    defp pace_deg(d) do
      [c] = d |> q("[data-part=ring-month-pace]") |> Enum.to_list()
      dx = tof(attr(c, "cx")) - 160
      dy = 160 - tof(attr(c, "cy"))
      deg = :math.atan2(dx, dy) * 180 / :math.pi()
      if deg < 0, do: deg + 360, else: deg
    end

    test "the pace circle: the ring has not reached it = Below pace; it has passed it = On pace" do
      elapsed = 360 * 24 / 30

      # the total so far is 317.4 k: a pace of 330 k puts the circle at 288 * 330 / 317.4 = 299 degrees, past the ring
      below = doc(base(%{pace: 330_000}))
      assert summary(base(%{pace: 330_000})) =~ "Abaixo do ritmo"
      assert pace_deg(below) > elapsed

      on = doc(base(%{pace: 1}))
      assert summary(base(%{pace: 1})) =~ "No ritmo"
      assert pace_deg(on) < elapsed
    end

    test "closed month under the pace: the circle stays at the end of the track, it does not wrap to the start" do
      closed = base(%{today: 30, days_data: days_data(30), target: 10_000_000, pace: 10_000_000})
      assert summary(closed) =~ "Abaixo do ritmo"
      [c] = closed |> doc() |> q("[data-part=ring-month-pace]") |> Enum.to_list()
      assert_in_delta tof(attr(c, "cx")), 160, 0.1
      assert_in_delta tof(attr(c, "cy")), 20, 0.1
    end
  end

  describe "the seal" do
    defp summary(assigns),
      do: assigns |> doc() |> q("[data-p=s]") |> LazyHTML.text()

    test "below the pace (warn), on the pace (pos), target met" do
      assert summary(base()) =~ "Abaixo do ritmo"
      assert doc(base()) |> q("[data-p=s] [data-t=warn]") |> Enum.count() == 1
      assert summary(base(%{pace: 1})) =~ "No ritmo"

      assert doc(base(%{pace: 1}))
             |> q("[data-p=s] [data-t=pos]")
             |> Enum.count() == 1

      assert summary(base(%{target: 1})) =~ "Meta batida"
      refute summary(base(%{pace: nil, target: nil})) =~ "ritmo"
    end

    test "english, and overrides by `labels`" do
      assert summary(base(%{locale: "en"})) =~ "Below pace"
      assert summary(base(%{labels: %{below_pace: "Atrasado"}})) =~ "Atrasado"
    end

    test "without the slot, the centre has the formatted total and the % of the target" do
      s = summary(base(%{center: [], target: 100_000}))
      assert s =~ "% de"
    end
  end

  describe "progress_only" do
    test "no spokes, no labels, no hook; the ring and the centre stay" do
      d = doc(base(%{progress_only: true}))
      assert count(d, "[data-tgt=day]") == 0
      assert count(d, "[data-part=ring-month-day-label]") == 0
      assert count(d, "[data-tgt=series]") == 3
      assert count(d, "[phx-hook]") == 0
      assert count(doc(base()), "[phx-hook=\"LedgerUI.RingMonth\"]") == 1
    end
  end

  describe "the centre as tooltip" do
    test "a panel per day with data, per series; today and future days; in transit" do
      d = doc(base())
      assert count(d, "[data-p=d]") == 30
      assert count(d, "[data-p=a]") == 3
      today = d |> q("[data-day='24'] [data-p=d]") |> LazyHTML.text()
      assert today =~ "Ainda contando" and today =~ "ter, 24 nov"

      assert d |> q("[data-day='9'] [data-p=d]") |> LazyHTML.text() =~
               "Venda direta liderou"

      future = d |> q("[data-day='27'] [data-p=d]") |> LazyHTML.text()
      assert future =~ "Previsto" and future =~ "mês passado, mesmo dia"

      assert d |> q("[data-n=s1] [data-p=a]") |> LazyHTML.text() =~
               "3500 em trânsito"

      assert d |> q("[data-n=s2] [data-p=a]") |> LazyHTML.text() =~ "Tudo recebido"
    end

    test "the day change against the same day last month, with the locale decimal" do
      text = doc(base()) |> q("[data-day='9'] [data-p=d]") |> LazyHTML.text()
      assert text =~ ~r/[↑↓] \d+,\d%/

      en =
        doc(base(%{locale: "en"}))
        |> q("[data-day='9'] [data-p=d]")
        |> LazyHTML.text()

      assert (en =~ ~r/[↑↓] \d+\.\d%/ and en =~ "Thu, Nov 9") or en =~ "Mon, Nov 9"
    end

    test "series are marked for the hook (id and tabindex are set by it)" do
      [g | _] = doc(base()) |> q("[data-tgt=series]") |> Enum.to_list()
      assert attr(g, "data-id") == "direct"
      assert attr(g, "tabindex") == nil
    end
  end

  describe "validation" do
    test "clear messages" do
      assert_raise ArgumentError, ~r/`days` must be 28, 29, 30 or 31 \(got 27\)/, fn ->
        render(base(%{days: 27}))
      end

      assert_raise ArgumentError, ~r/`today` must be an integer from 0 to `days` \(30\)/, fn ->
        render(base(%{today: 31}))
      end

      assert_raise ArgumentError, ~r/at most 5 series/, fn ->
        render(base(%{series: for(i <- 1..6, do: %{id: i, label: "s"})}))
      end

      assert_raise ArgumentError, ~r/color "c9"/, fn ->
        render(base(%{series: [%{id: 1, label: "s", color: "c9"}]}))
      end

      assert_raise ArgumentError, ~r/31 entries but `days` is 30/, fn ->
        render(base(%{days_data: days_data(31)}))
      end
    end
  end

  describe "change tracking" do
    test "each source patches without stale output" do
      each_source(&RingMonth.ring_month/1, base(),
        today: 20,
        pace: 100,
        target: 10,
        month: ~D[2026-12-01],
        locale: "en",
        progress_only: true,
        label: "Other",
        size: 240,
        series: [%{id: :direct, label: "X", color: "c4"}, Enum.at(@series, 1), List.last(@series)],
        labels: %{counting: "Hoje"}
      )

      each_source(&RingMonth.ring_month/1, base(),
        days_data: List.update_at(days_data(24), 3, &%{&1 | direct: 9_999}),
        last_month: for(d <- 1..30, do: 5_000 + d)
      )
    end

    test "changing only `today` or one day does not resend the whole SVG" do
      b = base()
      {full, _} = first(&RingMonth.ring_month/1, b)
      today = patch(&RingMonth.ring_month/1, b, today: 23)

      one_day =
        patch(&RingMonth.ring_month/1, b,
          days_data: List.update_at(days_data(24), 3, &%{&1 | direct: 2})
        )

      pace = patch(&RingMonth.ring_month/1, b, pace: 123)

      IO.puts(
        "MEASURE html=#{byte_size(render(b))} first=#{byte_size(full)} today=#{byte_size(today)} one=#{byte_size(one_day)} pace=#{byte_size(pace)}"
      )

      # measured: html 22 KB, first render 23 KB, today 1.1 KB, one day 0.75 KB, pace 205 B
      assert byte_size(render(b)) < 25_000
      assert byte_size(today) < byte_size(full) / 10
      assert byte_size(one_day) < byte_size(full) / 10
      assert byte_size(pace) < byte_size(full) / 5
    end
  end
end
