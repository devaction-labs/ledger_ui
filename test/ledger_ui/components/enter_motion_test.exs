defmodule LedgerUI.Components.EnterMotionTest do
  # The entry motion: `enter` of `kpi_card` and `breakdown_list`, and the marks the charts carry for the CSS
  # (`--n` of the ticks, `bar-fill`, `pathLength`, `--d` of the spokes). Only attributes are added.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]
  import LedgerUI.DiffCase

  alias LedgerUI.HTMLNormalizer

  defp r(assigns), do: rendered_to_string(assigns)
  defp n(html), do: HTMLNormalizer.normalize(html)

  @rows [
    %{id: "d", icon: "home", color: "c1", label: "Direta", share: 45, value: 136_000, delta: 0.8},
    %{id: "c", icon: "package", color: "c2", label: "CD", share: 27, value: 82_600, delta: -9.9}
  ]

  describe "kpi_card enter" do
    test "nil is the HTML of today" do
      assigns = %{none: nil}

      without =
        r(
          ~H|<.kpi_card id="k" label="MRR" value="1" delta="2%" progress={40} style="color:red" />|
        )

      with_nil =
        r(
          ~H|<.kpi_card id="k" label="MRR" value="1" delta="2%" progress={40} style="color:red" enter={@none} />|
        )

      assert n(without) == n(with_nil)
      refute without =~ "data-lu-enter"
      refute without =~ "phx-hook"
    end

    test "a number writes the contract attributes on the root" do
      assigns = %{}
      html = r(~H|<.kpi_card id="k" label="MRR" value="1" enter={3} />|)
      assert html =~ ~r/<section[^>]*\sdata-lu-enter[\s>]/
      assert html =~ ~s(style="--i: 3")
      assert html =~ ~s(phx-hook="LedgerUI.Enter")
      assert html =~ ~s(id="k")
      assert html =~ ~s(data-part="kpi-card")
    end

    test "the style of the caller follows --i" do
      assigns = %{}
      html = r(~H|<.kpi_card id="k" label="MRR" value="1" enter={0} style="color:red" />|)
      assert html =~ ~s(style="--i: 0; color:red")
    end

    test "only attributes are added (the rest is the same)" do
      assigns = %{}
      base = r(~H|<.kpi_card id="k" label="MRR" value="1" delta="2%" spark={[1, 3, 2]} />|)

      entered =
        r(~H|<.kpi_card id="k" label="MRR" value="1" delta="2%" spark={[1, 3, 2]} enter={2} />|)

      stripped =
        entered
        |> String.replace(" data-lu-enter", "")
        |> String.replace(~s( style="--i: 2"), "")
        |> String.replace(~s( phx-hook="LedgerUI.Enter"), "")

      assert n(stripped) == n(base)
    end

    test "without an id it raises" do
      assigns = %{}

      assert_raise ArgumentError, ~r/kpi_card: `enter` needs an `id`/, fn ->
        r(~H|<.kpi_card label="MRR" value="1" enter={1} />|)
      end
    end

    test "the :figure slot takes the place of the figure and keeps the rest of kpi-value" do
      assigns = %{}

      html =
        r(~H"""
        <.kpi_card id="k" label="Taxa" prefix="~" unit="%" suffix="de 29">
          <:figure><.count_up id="k-n" value={96.3} decimals={1} locale="pt_BR" /></:figure>
          <:status>ok</:status>
        </.kpi_card>
        """)

      assert html =~ ~s(data-part="kpi-prefix")
      assert html =~ ">96,3</span>"
      assert html =~ ~s(data-part="kpi-unit")
      assert html =~ ~s(data-part="kpi-suffix")
      assert html =~ ~s(data-part="kpi-status")
      refute html =~ ~s(data-part="kpi-number")
    end

    test "the :figure slot with a value tone keeps the kpi-number frame; the badge variant takes it too" do
      assigns = %{}

      toned =
        r(~H"""
        <.kpi_card id="k" label="L" value_tone="error">
          <:figure><.count_up id="k-n" value={5} locale="en" /></:figure>
        </.kpi_card>
        """)

      assert toned =~ ~r/data-part="kpi-number"[^>]*><span[^>]*data-part="count-up"/

      badge =
        r(~H"""
        <.kpi_card id="k" label="L" variant="badge" count={9}>
          <:figure><.count_up id="k-n" value={5} locale="en" /></:figure>
        </.kpi_card>
        """)

      assert badge =~ ~s(data-part="count-up")
      refute badge =~ ~s(data-part="kpi-count")
      refute badge =~ ~s(data-part="kpi-number")
    end

    test "without the slot the badge variant is as before" do
      assigns = %{}
      html = r(~H|<.kpi_card id="k" label="L" variant="badge" count={9} />|)
      assert html =~ ~s(data-part="kpi-count")
    end

    defp kcard(assigns),
      do: ~H|<.kpi_card id={@id} label="L" value="1" enter={@enter} style={@style} />|

    test "tracking: the root attributes follow enter, id and the style" do
      each_source(&kcard/1, %{id: "k", enter: 1, style: nil},
        enter: 2,
        id: "j",
        style: "color:red"
      )
    end
  end

  describe "breakdown_list enter" do
    test "nil is the HTML of today" do
      assigns = %{rows: @rows, none: nil}
      a = r(~H|<.breakdown_list id="b" rows={@rows} label="Origem" />|)
      b = r(~H|<.breakdown_list id="b" rows={@rows} label="Origem" enter={@none} />|)
      assert n(a) == n(b)
      refute a =~ "data-lu-enter"
    end

    test "a number writes the contract attributes on the root" do
      assigns = %{rows: @rows}
      html = r(~H|<.breakdown_list id="b" rows={@rows} enter={5} class="x" />|)
      assert html =~ ~r/<div[^>]*\sdata-lu-enter[\s>]/
      assert html =~ ~s(style="--i: 5")
      assert html =~ ~s(phx-hook="LedgerUI.Enter")
      assert html =~ ~s(data-part="breakdown-list")
    end

    test "without an id it raises" do
      assigns = %{rows: @rows}

      assert_raise ArgumentError, ~r/breakdown_list: `enter` needs an `id`/, fn ->
        r(~H|<.breakdown_list rows={@rows} enter={0} />|)
      end
    end

    defp blist(assigns), do: ~H|<.breakdown_list id={@id} rows={@rows} enter={@enter} />|

    test "tracking" do
      each_source(&blist/1, %{id: "b", rows: @rows, enter: 1}, enter: 2, id: "c")
    end
  end

  describe "ring_month enter" do
    test "nil is the HTML of today (interactive and compact)" do
      assigns = %{none: nil}
      a = r(~H|<.ring_month id="rg" days={30} today={10} />|)
      b = r(~H|<.ring_month id="rg" days={30} today={10} enter={@none} />|)
      assert n(a) == n(b)
      refute a =~ "data-lu-enter"
      assert a =~ ~s(phx-hook="LedgerUI.RingMonth")
      c = r(~H|<.ring_month id="rg" days={30} today={10} progress_only />|)
      d = r(~H|<.ring_month id="rg" days={30} today={10} progress_only enter={@none} />|)
      assert n(c) == n(d)
      refute c =~ "phx-hook"
    end

    test "the interactive ring keeps its hook (which runs the entry)" do
      assigns = %{}
      html = r(~H|<.ring_month id="rg" days={30} today={10} enter={2} style="color:red" />|)
      assert html =~ ~r/<div[^>]*\sdata-lu-enter[\s>]/
      assert html =~ ~s(style="--i: 2; width:320px; color:red")
      assert length(Regex.scan(~r/ style=/, String.split(html, ">") |> hd())) == 1
      assert html =~ ~s(phx-hook="LedgerUI.RingMonth")
      refute html =~ "LedgerUI.Enter"
      assert length(Regex.scan(~r/phx-hook=/, html)) == 1
    end

    test "the compact ring (progress_only) gets the Enter hook" do
      assigns = %{}
      html = r(~H|<.ring_month id="rg" days={30} today={10} progress_only enter={0} />|)
      assert html =~ ~r/<div[^>]*\sdata-lu-enter[\s>]/
      assert html =~ ~s(style="--i: 0; width:320px")
      assert html =~ ~s(phx-hook="LedgerUI.Enter")
    end

    test "without an id it raises" do
      assigns = %{}

      assert_raise ArgumentError, ~r/ring_month: `enter` needs an `id`/, fn ->
        r(~H|<.ring_month id="" days={30} today={10} enter={1} />|)
      end
    end
  end

  describe "charts" do
    test "tick_strip: --n is the index of each tick" do
      assigns = %{}
      html = r(~H|<.tick_strip items={~w(pos warn neg)} />|)
      assert html =~ ~r/data-part="tick"[^>]*style="--n: 0"/
      assert html =~ ~s(style="--n: 1")
      assert html =~ ~s(style="--n: 2")
      refute html =~ ~s(style="--n: 3")
    end

    test "segment_bar and countdown_bar fills are bar-fill" do
      assigns = %{}

      seg =
        r(~H|<.segment_bar segments={[%{value: 3, tone: "neg"}, %{value: 1, tone: "warn"}]} />|)

      assert length(Regex.scan(~r/data-part="bar-fill"/, seg)) == 2
      refute seg =~ ~s(data-part="segment")

      cd = r(~H|<.countdown_bar value={0.5} />|)
      assert cd =~ ~s(data-part="bar-fill")
      refute cd =~ "countdown-fill"
    end

    test "target_sparkline: pathLength only on the line" do
      assigns = %{}
      html = r(~H|<.target_sparkline id="t" values={[1, 3, 2]} target={2} />|)
      assert length(Regex.scan(~r/pathLength="1"/, html)) == 1
      assert html =~ ~r/data-part="target-sparkline-line"[^>]*pathLength="1"/
    end

    test "ring_month: pathLength on the arcs and the trail, --d on each spoke" do
      assigns = %{}

      html =
        r(~H"""
        <.ring_month
          id="rg"
          days={30}
          today={10}
          series={[%{id: :a, label: "A", color: "c1"}]}
          days_data={[%{a: 100}, %{a: 200}]}
        />
        """)

      assert html =~ ~r/data-part="ring-month-trail"[^>]*pathLength="1"/
      assert html =~ ~r/<g data-tgt="series"[^>]*><path d="[^"]*" pathLength="1"/
      # the hit area has none
      assert html =~ ~r/<path data-h d="[^"]*"><\/path>/
      days = Regex.scan(~r/<g data-tgt="day" data-day="(\d+)" style="--d: (\d+)"/, html)
      assert length(days) == 30

      assert Enum.all?(days, fn [_, day, d] ->
               String.to_integer(day) - 1 == String.to_integer(d)
             end)
    end

    test "ring_month: the centre without count is as before" do
      assigns = %{}

      html =
        r(~H"""
        <.ring_month id="rg" days={30} today={10} progress_only>
          <:center label="Total" value="R$ 1" />
        </.ring_month>
        """)

      assert html =~ "<b>R$ 1</b>"
      refute html =~ "count-up"
    end

    test "ring_month: count in the centre counts up; id derived from the ring" do
      assigns = %{}

      html =
        r(~H"""
        <.ring_month id="rg" days={30} today={10} locale="en" progress_only>
          <:center label="Total" count={40_852} prefix="R$ " />
        </.ring_month>
        """)

      assert html =~ ~r/<b><span[^>]*id="rg-count"/
      assert html =~ ">R$ 40,852</span>"
      assert html =~ ~s(data-prefix="R$ ")
      assert html =~ ~s(data-decimals="0")
      assert length(Regex.scan(~r/count-up/, html)) == 1
    end
  end
end
