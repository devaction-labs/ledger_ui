# `Decimal` is not a dependency of the package: a stand-in with the one function the cards read.
unless Code.ensure_loaded?(Decimal) do
  defmodule Decimal do
    @moduledoc false
    defstruct [:v]
    def new(v), do: %__MODULE__{v: v}
    def to_float(%__MODULE__{v: v}), do: v * 1.0
  end
end

defmodule LedgerUI.Components.TopCardTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.TopCard

  alias Phoenix.LiveView.JS

  defp html(fun), do: fun.(%{}) |> rendered_to_string()

  @bands [
    %{key: "a", label: "Not due", value: 60, text: "R$ 60", tone: "pos"},
    %{key: "b", label: "Late", value: 40, text: "R$ 40", tone: "warn"}
  ]

  describe "top_card" do
    test "frame, title, value, status and legend" do
      h =
        html(fn assigns ->
          ~H"""
          <.top_card
            id="t"
            title="Total"
            tag="8"
            value="R$ 10"
            status="+1%"
            status_tone="pos"
            legend="Next 6 months"
          >
            <p>body</p>
            <:actions><button>Period</button></:actions>
          </.top_card>
          """
        end)

      assert h =~ ~s(<section id="t")
      assert h =~ ~s(aria-labelledby="t-title")
      assert h =~ ~s(<h2 id="t-title")
      assert h =~ "rounded-[12px] border border-line-strong bg-panel shadow-xs"
      assert h =~ "px-4 py-[18px] sm:px-6 sm:py-[22px]"
      assert h =~ "min-h-[38px]"
      assert h =~ ~s(data-part="top-card-value")
      assert h =~ "text-[32px]/10 sm:text-[36px]/11"
      assert h =~ "tabular-nums"
      assert h =~ ~s(data-tone="pos")
      assert h =~ "bg-tone-green-bg"
      assert h =~ "Next 6 months"
      assert h =~ "<p>body</p>"
      assert h =~ ~s(data-part="top-card-actions")
      assert h =~ "Period"
      refute h =~ "aria-busy"
    end

    test "size md, heading and title tone" do
      h =
        html(fn assigns ->
          ~H|<.top_card id="t" title="Total" value="1" size="md" heading="h3" title_tone="strong" />|
        end)

      assert h =~ ~s(<h3 id="t-title")
      assert h =~ "p-4 sm:p-5"
      assert h =~ "min-h-[22px]"
      assert h =~ "text-[28px]/9"
      assert h =~ "text-base/6 font-semibold text-ink"
    end

    test "no value row without a value; an unknown status tone is neutral" do
      h = html(fn assigns -> ~H|<.top_card id="t" title="Total" />| end)
      refute h =~ ~s(data-part="top-card-value")

      h =
        html(fn assigns ->
          ~H|<.top_card id="t" title="T" value="1" status="x" status_tone="bogus" />|
        end)

      assert h =~ "text-ink-2"
    end

    test "loading: busy, skeleton, screen reader text in both locales, title kept for the name" do
      h = html(fn assigns -> ~H|<.top_card id="t" title="Total" value="1" loading />| end)
      assert h =~ ~s(aria-busy="true")
      assert h =~ "animate-pulse"
      assert h =~ "motion-reduce:animate-none"
      assert h =~ ~s(<span class="sr-only">Loading</span>)
      assert h =~ ~r/<h2 id="t-title" class="sr-only">\s*Total/
      refute h =~ ~s(data-part="top-card-value")

      h = html(fn assigns -> ~H|<.top_card id="t" title="Total" loading locale="pt_BR" />| end)
      assert h =~ "Carregando"
    end
  end

  describe "count_card" do
    test "rows as a list, with the button at the right" do
      h =
        html(fn assigns ->
          ~H"""
          <.count_card id="c" label="Missing" count={3}>
            <:row id="r1" title="Sale to PE" note="2 orders"><button>Create</button></:row>
            <:row id="r2" title="Other"><button>Create</button></:row>
          </.count_card>
          """
        end)

      assert h =~ "<ul"
      assert h =~ ~s(<li id="r1")
      assert h =~ "Sale to PE"
      assert h =~ "2 orders"
      assert h =~ "border-t border-line-strong"
      refute h =~ "border-b"
      refute h =~ "Nothing pending"
      assert h =~ ~s(aria-labelledby="c-title")
    end

    test "zero and no rows: the empty text with a check; a count without rows: only the number" do
      h = html(fn assigns -> ~H|<.count_card id="c" label="Missing" count={0} />| end)
      assert h =~ "Nothing pending"
      assert h =~ "text-pos"

      h =
        html(fn assigns ->
          ~H|<.count_card id="c" label="Missing" count={0} locale="pt_BR" />|
        end)

      assert h =~ "Nada pendente"

      h = html(fn assigns -> ~H|<.count_card id="c" label="M" count="0" empty="All done" />| end)
      assert h =~ "All done"

      h = html(fn assigns -> ~H|<.count_card id="c" label="Missing" count={4} />| end)
      refute h =~ "Nothing pending"
      refute h =~ "<ul"
      refute h =~ "border-t"
    end

    test "loading keeps the shape" do
      h = html(fn assigns -> ~H|<.count_card id="c" label="Missing" count={4} loading />| end)
      assert h =~ ~s(aria-busy="true")
      assert h =~ "count-card-skeleton"
    end
  end

  describe "split_card" do
    test "bar, rows as buttons with aria-pressed, shares and selection" do
      h =
        html(fn assigns ->
          ~H|<.split_card id="s" title="Due" value="R$ 100" bands={bands()} selected="b" on_select="pick" />|
        end)

      assert h =~ ~s(aria-hidden="true")
      assert h =~ ~s(data-part="split-card-bar")
      assert h =~ "h-3 gap-0.5"
      assert h =~ ~s(<button type="button" id="s-band-0")
      assert h =~ ~s(aria-pressed="false")
      assert h =~ ~s(aria-pressed="true")
      assert h =~ ~s(phx-click="pick")
      assert h =~ ~s(phx-value-key="b")
      assert h =~ "60.0%"
      assert h =~ "40.0%"
      assert h =~ "opacity-[.28]"
      assert h =~ "flex:60 1 0"
      refute h =~ "outline-ink"
    end

    test "percent in the locale with one decimal" do
      h =
        html(fn assigns ->
          ~H|<.split_card id="s" title="D" value="1" bands={bands()} locale="pt_BR" />|
        end)

      assert h =~ "60,0%"
      assert h =~ "40,0%"
    end

    test "without on_select the rows are divs" do
      h = html(fn assigns -> ~H|<.split_card id="s" title="D" value="1" bands={bands()} />| end)
      assert h =~ ~s(<div id="s-band-0")
      refute h =~ "<button"
      refute h =~ "phx-click"
    end

    test "on_select as a %JS{} and a target" do
      h =
        html(fn assigns ->
          ~H|<.split_card id="s" title="D" value="1" bands={bands()} on_select={JS.push("pick")} target="#x" />|
        end)

      assert h =~ "phx-click"
      assert h =~ "pick"
      assert h =~ ~s(phx-target="#x")
    end

    test "Decimal values, a share that replaces the percentage, and a tiny part" do
      bands = [
        %{key: "a", label: "A", value: Decimal.new(999_999), text: "big", tone: "violet"},
        %{key: "b", label: "B", value: Decimal.new(1), text: "tiny", tone: "brand", share: nil},
        %{key: "c", label: "C", value: 0, text: "none", tone: "neutral", share: "n/a"}
      ]

      assigns = %{bands: bands}

      h = html(fn _ -> ~H|<.split_card id="s" title="D" value="1" bands={@bands} />| end)
      assert h =~ "bg-violet"
      assert h =~ "bg-fill-brand"
      assert h =~ "&lt;0.1%"
      assert h =~ "n/a"
      # a part of zero has no segment
      assert length(Regex.scan(~r/data-part="bar-fill"/, h)) == 2
      _ = assigns
    end

    test "sum of zero: one neutral segment, neutral marks, rows not clickable" do
      bands = [
        %{key: "a", label: "A", value: 0, text: "R$ 0", tone: "pos"},
        %{key: "b", label: "B", value: Decimal.new(0), text: "R$ 0", tone: "neg"}
      ]

      assigns = %{bands: bands}

      h =
        html(fn _ ->
          ~H|<.split_card id="s" title="D" value="0" bands={@bands} selected="a" on_select="pick" />|
        end)

      assert h =~ "0.0%"
      assert length(Regex.scan(~r/data-part="bar-fill"/, h)) == 1
      refute h =~ "<button"
      refute h =~ "phx-click"
      refute h =~ "bg-mark-pos"
      refute h =~ "opacity-[.28]"
    end

    test "an unknown tone is neutral; negative values have no segment" do
      bands = [
        %{key: "a", label: "A", value: 5, text: "5", tone: "weird"},
        %{key: "b", label: "B", value: -3, text: "-3", tone: "pos"}
      ]

      assigns = %{bands: bands}
      h = html(fn _ -> ~H|<.split_card id="s" title="D" value="1" bands={@bands} />| end)
      assert h =~ ~s(data-tone="neutral")
      assert length(Regex.scan(~r/data-part="bar-fill"/, h)) == 1
      assert h =~ "100.0%"
    end

    test "long names truncate, with a title" do
      h = html(fn assigns -> ~H|<.split_card id="s" title="D" value="1" bands={bands()} />| end)
      assert h =~ "min-w-0 flex-[1_1_6rem] truncate"
      assert h =~ ~s(title="Not due")
      assert h =~ "whitespace-nowrap"
    end

    test "loading" do
      h =
        html(fn assigns ->
          ~H|<.split_card id="s" title="D" value="1" bands={bands()} loading />|
        end)

      assert h =~ "split-card-skeleton"
      assert h =~ ~s(aria-busy="true")
      refute h =~ "split-card-bar"
    end
  end

  describe "total_chart" do
    test "columns as buttons, active pressed, value of the active shown" do
      h =
        html(fn assigns ->
          ~H|<.total_chart id="t" label="Total" value="R$ 10" columns={cols()} active="b" on_select="pick" />|
        end)

      assert h =~ ~s(role="group" aria-label="Total")
      assert h =~ ~s(aria-label="January: R$ 10k")
      assert h =~ ~s(phx-value-key="b")
      assert h =~ ~s(aria-pressed="true")
      assert h =~ ~s(aria-pressed="false")
      assert h =~ "min-h-(--h)"
      assert h =~ "--h:176px"
      assert h =~ "bg-accent-500"
      assert h =~ ~s(<span aria-hidden="true" class="sm:hidden">Jan</span>)
    end

    test "without active the highest is in accent but nothing is pressed" do
      h =
        html(fn assigns ->
          ~H|<.total_chart id="t" label="T" value="1" columns={cols()} on_select="pick" />|
        end)

      assert h =~ "bg-accent-500"
      refute h =~ ~s(aria-pressed="true")
    end

    test "without on_select there are no buttons; on_select as %JS{}" do
      h = html(fn assigns -> ~H|<.total_chart id="t" label="T" value="1" columns={cols()} />| end)
      refute h =~ "<button"
      assert h =~ ~s(role="img")

      h =
        html(fn assigns ->
          ~H|<.total_chart id="t" label="T" value="1" columns={cols()} on_select={JS.push("pick")} target="#x" />|
        end)

      assert h =~ "phx-click"
      assert h =~ ~s(phx-target="#x")
    end

    test "Decimal values and the heights" do
      assigns = %{
        cols: [
          %{key: "a", label: "A", value: Decimal.new(50)},
          %{key: "b", label: "B", value: Decimal.new(100)}
        ]
      }

      h =
        html(fn _ ->
          ~H|<.total_chart id="t" label="T" value="1" columns={@cols} locale="pt_BR" />|
        end)

      assert h =~ "calc((100% - 24px)*0.5000)"
      assert h =~ "calc((100% - 24px)*1.0000)"
      assert h =~ "A: 50"
    end

    test "no columns: the empty text in both locales; loading" do
      h = html(fn assigns -> ~H|<.total_chart id="t" label="T" value="0" />| end)
      assert h =~ "No data in the period"
      h = html(fn assigns -> ~H|<.total_chart id="t" label="T" value="0" locale="pt_BR" />| end)
      assert h =~ "Sem dados no período"
      h = html(fn assigns -> ~H|<.total_chart id="t" label="T" value="0" empty="Nothing" />| end)
      assert h =~ "Nothing"

      h =
        html(fn assigns ->
          ~H|<.total_chart id="t" label="T" value="0" columns={cols()} loading />|
        end)

      assert h =~ "total-chart-skeleton"
      assert h =~ ~s(aria-busy="true")
    end

    test "actions and height" do
      h =
        html(fn assigns ->
          ~H"""
          <.total_chart id="t" label="T" value="1" columns={cols()} height="210px">
            <:actions><button>Period</button></:actions>
          </.total_chart>
          """
        end)

      assert h =~ "Period"
      assert h =~ "--h:210px"
    end
  end

  defp bands, do: @bands

  defp cols do
    [
      %{key: "a", label: "January", short: "Jan", value: 10_000, text: "R$ 10k"},
      %{key: "b", label: "February", short: "Feb", value: 5_000, text: "R$ 5k"}
    ]
  end

  test "the value of the first and the last column grows inwards, not out of the card" do
    assigns = %{cols: for(i <- 1..3, do: %{key: "#{i}", label: "L#{i}", value: i, text: "T#{i}"})}

    html = rendered_to_string(~H|<.total_chart id="t" label="L" value="1" columns={@cols} />|)
    assert html =~ ~r/left-0 min-w-full[^>]*>\s*T1</
    assert html =~ ~r/left-1\/2 -translate-x-1\/2[^>]*>\s*T2</
    assert html =~ ~r/right-0 min-w-full[^>]*>\s*T3</
  end

  test "the segments fill the bar with fractional values" do
    assigns = %{
      bands: [
        %{key: "a", label: "A", value: 0.001, text: "a"},
        %{key: "b", label: "B", value: 0.003, text: "b"}
      ]
    }

    html = rendered_to_string(~H|<.split_card id="s" title="T" value="1" bands={@bands} />|)
    assert html =~ "flex:25 1 0"
    assert html =~ "flex:75 1 0"
  end

  test "a column without a key is selected by its label" do
    assigns = %{cols: [%{label: "A", value: 10}, %{label: "B", value: 5}]}

    html =
      rendered_to_string(
        ~H|<.total_chart id="t" label="L" value="1" columns={@cols} active="B" on_select="x" />|
      )

    assert html =~ ~r/id="t-col-1"[^>]*aria-pressed="true"/
    assert html =~ ~r/id="t-col-0"[^>]*aria-pressed="false"/
  end

  test "in a narrow card the figures of a band and the button of a row go to a second line" do
    assigns = %{}

    split =
      rendered_to_string(
        ~H|<.split_card id="s" title="T" value="1" bands={[%{key: "a", label: "A", value: 1, text: "R$ 1"}]} />|
      )

    assert split =~ ~r/data-part="split-card-band" class="[^"]*flex-wrap/
    assert split =~ ~r/flex-\[1_1_6rem\][^>]*>A</
    assert split =~ ~r/data-part="split-card-figures".*R\$ 1.*100[.,]0%/s

    count = rendered_to_string(~H|<.count_card id="c" label="L" count={1}>
  <:row title="T">b</:row>
</.count_card>|)
    assert count =~ ~r/<li[^>]*flex-wrap/
    assert count =~ "flex-[1_1_8rem]"
  end
end
