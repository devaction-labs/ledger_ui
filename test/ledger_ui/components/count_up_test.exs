defmodule LedgerUI.Components.CountUpTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp r(assigns), do: rendered_to_string(assigns)

  test "the text is the final value, in the locale of Intl.NumberFormat" do
    assigns = %{}
    pt = r(~H|<.count_up id="a" value={40_852} locale="pt_BR" />|)
    en = r(~H|<.count_up id="a" value={40_852} locale="en" />|)
    assert pt =~ ~r/>40\.852<\/span>/
    assert en =~ ~r/>40,852<\/span>/

    assert r(~H|<.count_up id="a" value={96.3} decimals={1} locale="pt_BR" />|) =~ ">96,3</span>"
    assert r(~H|<.count_up id="a" value={96.3} decimals={1} locale="en" />|) =~ ">96.3</span>"
  end

  test "decimals are always written, and the value is rounded to them" do
    assigns = %{}
    assert r(~H|<.count_up id="a" value={12} decimals={2} locale="en" />|) =~ ">12.00</span>"

    assert r(~H|<.count_up id="a" value={1234.567} decimals={1} locale="en" />|) =~
             ">1,234.6</span>"

    assert r(~H|<.count_up id="a" value={99.6} locale="en" />|) =~ ">100</span>"

    assert r(~H|<.count_up id="a" value={-1234.5} decimals={1} locale="en" />|) =~
             ">-1,234.5</span>"

    assert r(~H|<.count_up id="a" value={0} locale="en" />|) =~ ">0</span>"
  end

  test "prefix and suffix are part of the text and of the data-*" do
    assigns = %{}

    html =
      r(~H|<.count_up id="a" value={96.3} decimals={1} prefix="R$ " suffix="%" locale="pt_BR" />|)

    assert html =~ ">R$ 96,3%</span>"
    assert html =~ ~s(data-prefix="R$ ")
    assert html =~ ~s(data-suffix="%")

    plain = r(~H|<.count_up id="a" value={1} locale="en" />|)
    refute plain =~ "data-prefix"
    refute plain =~ "data-suffix"
    refute plain =~ "data-from"
  end

  test "the contract: hook, data-part, data-value with a decimal point, decimals, locale, from" do
    assigns = %{}

    html =
      r(~H|<.count_up id="mrr" value={96.3} decimals={1} from={90} locale="pt_BR" class="x" />|)

    assert html =~ ~s(id="mrr")
    assert html =~ ~s(phx-hook="LedgerUI.CountUp")
    assert html =~ ~s(data-part="count-up")
    assert html =~ ~s(data-value="96.3")
    assert html =~ ~s(data-decimals="1")
    assert html =~ ~s(data-locale="pt-BR")
    assert html =~ ~s(data-from="90")
    assert html =~ ~s(class="tabular-nums x")

    assert r(~H|<.count_up id="a" value={40_852} locale="en" />|) =~ ~s(data-value="40852")
    assert r(~H|<.count_up id="a" value={40_852.0} locale="en" />|) =~ ~s(data-value="40852")
    assert r(~H|<.count_up id="a" value={1} locale="en" />|) =~ ~s(data-locale="en")
    assert r(~H|<.count_up id="a" value={1} decimals={0} locale="en" />|) =~ ~s(data-decimals="0")
  end

  test "no data-dec/data-thou for the built-in separators" do
    assigns = %{}

    for l <- ["en", "pt_BR", "es"] do
      html = r(~H|<.count_up id="a" value={40_852} locale={l} />|)
      refute html =~ "data-dec="
      refute html =~ "data-thou="
    end
  end

  test "the locale falls back to the process locale" do
    assigns = %{}
    LedgerUI.I18n.put_locale("pt_BR")
    html = r(~H|<.count_up id="a" value={40_852} />|)
    LedgerUI.I18n.put_locale(nil)
    assert html =~ ">40.852</span>"
    assert html =~ ~s(data-locale="pt-BR")
  end

  test "HTML without JS carries the final value: alone, in a kpi_card and in the ring centre" do
    assigns = %{}
    alone = r(~H|<.count_up id="a" value={96.3} decimals={1} suffix="%" locale="pt_BR" />|)
    assert alone =~ ">96,3%</span>"

    card =
      r(~H"""
      <.kpi_card id="k" enter={0} label="MRR" locale="pt_BR">
        <:figure><.count_up id="k-n" value={40_852} locale="pt_BR" /></:figure>
      </.kpi_card>
      """)

    assert card =~
             ~r/data-part="kpi-value"[^>]*>\s*<span[^>]*data-part="count-up"[^>]*>40\.852<\/span>/

    refute card =~ ~s(data-part="kpi-number")

    ring =
      r(~H"""
      <.ring_month
        id="rg"
        days={30}
        today={10}
        locale="pt_BR"
        series={[%{id: :a, label: "A", color: "c1"}]}
        days_data={[%{a: 100}]}
      >
        <:center label="Total" count={96.3} decimals={1} suffix="%" />
      </.ring_month>
      """)

    assert ring =~ ~r/<b><span[^>]*id="rg-count"[^>]*>96,3%<\/span><\/b>/
    assert ring =~ ~s(phx-hook="LedgerUI.CountUp")
    assert ring =~ ~s(data-value="96.3")
    assert ring =~ "96,3%"
    assert ring =~ ~s(aria-label=")
  end
end
