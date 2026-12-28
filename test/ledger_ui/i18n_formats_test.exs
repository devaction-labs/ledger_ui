defmodule LedgerUI.I18nFormatsTest do
  # Not async: the app config (`:gettext`) and the process locale are global state.
  use ExUnit.Case, async: false
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.DiffCase, only: [html: 2]

  alias LedgerUI.Components.{NumberInput, RingMonth}
  alias LedgerUI.I18n
  alias LedgerUI.TestGettext, as: G

  setup do
    prev = Application.get_env(:ledger_ui, :gettext)
    Application.put_env(:ledger_ui, :gettext, G)
    LedgerUI.put_locale(nil)
    Gettext.put_locale(G, "en")

    on_exit(fn ->
      LedgerUI.put_locale(nil)

      if prev,
        do: Application.put_env(:ledger_ui, :gettext, prev),
        else: Application.delete_env(:ledger_ui, :gettext)
    end)
  end

  describe "ring_month default format" do
    defp ring(locale) do
      assigns = %{
        id: "r",
        days: 30,
        today: 2,
        month: ~D[2026-11-01],
        series: [%{id: :a, label: "A", color: "c1"}],
        days_data: [%{a: 700}, %{a: 800}],
        last_month: [],
        target: nil,
        pace: nil,
        format: nil,
        size: 380,
        progress_only: false,
        label: nil,
        labels: %{},
        class: nil,
        rest: %{},
        locale: locale,
        center: []
      }

      html(&RingMonth.ring_month/1, assigns)
    end

    test "the pt_BR path follows a translated decimal separator" do
      # the .po of pt_BR writes "." as the decimal separator: 1500 is "1.5 mil"
      assert ring("pt_BR") =~ "1.5 mil"
      refute ring("pt_BR") =~ "1,5 mil"
    end

    test "without a translation the pt_BR text is unchanged" do
      Application.delete_env(:ledger_ui, :gettext)
      assert ring("pt_BR") =~ "1,5 mil"
    end
  end

  describe "decimal and thousands separators come as a pair" do
    test "a partial catalog that leaves both with the same character uses the built-in pair" do
      # `it` translates the decimal separator to "," only; the thousands one stays "," (English)
      assert I18n.t("format.decimal_sep", "it") == ","
      assert I18n.t("format.thousands_sep", "it") == ","
      assert I18n.separators("it") == {".", ","}
      assert NumberInput.format_number(1234.5, locale: "it", max_decimals: 2) == "1,234.5"
    end

    test "a separator the caller gives never meets the same character on the other side" do
      seps = &NumberInput.separators/1
      # the translated decimal comma stays: only the thousands separator of `it` was ambiguous
      assert seps.(locale: "it", thousands_separator: ".") == {",", "."}

      assert NumberInput.format_number(1234.5,
               locale: "it",
               thousands_separator: ".",
               max_decimals: 2
             ) == "1.234,5"

      assert seps.(locale: "it", decimal_separator: ",") == {",", "."}
      assert seps.(locale: "en", decimal_separator: ",") == {",", "."}
      assert seps.(locale: "es", thousands_separator: ",") == {".", ","}
      # no collision: the locale's own; both given: the caller's
      assert seps.(locale: "es", thousands_separator: "") == {",", ""}
      assert seps.(locale: "en", thousands_separator: " ") == {".", " "}
      assert seps.(locale: "en", decimal_separator: ",", thousands_separator: " ") == {",", " "}
    end

    test "a consistent catalog is used as it is" do
      assert I18n.separators("fr") == {",", " "}
      assert I18n.separators("es") == {",", "."}
      assert I18n.separators("es_MX") == {".", ","}
      assert NumberInput.format_number(1234.5, locale: "fr", max_decimals: 2) == "1 234,5"
    end

    test "the field gives the hook the same pair" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<NumberInput.number_input name="n" value={1234.5} locale="it" max_decimals={2} />|
        )

      assert html =~ "1,234.5"
      assert html =~ "&quot;dec&quot;:&quot;.&quot;"
      assert html =~ "&quot;thou&quot;:&quot;,&quot;"
    end
  end

  describe "count_up" do
    test "carries the separators of the server when they are not the built-in ones" do
      assigns = %{}

      fr =
        rendered_to_string(
          ~H|<LedgerUI.Components.CountUp.count_up id="a" value={40_852} locale="fr" />|
        )

      assert fr =~ ~s(data-dec=",") and fr =~ ~s(data-thou=" ") and fr =~ ">40 852</span>"

      # the .po of pt_BR writes "." and ","
      pt =
        rendered_to_string(
          ~H|<LedgerUI.Components.CountUp.count_up id="a" value={40_852} locale="pt_BR" />|
        )

      assert pt =~ ~s(data-dec=".") and pt =~ ~s(data-thou=",") and pt =~ ">40,852</span>"

      # an es_MX .po that matches Spanish but not the Spanish pair
      mx =
        rendered_to_string(
          ~H|<LedgerUI.Components.CountUp.count_up id="a" value={40_852} locale="es_MX" />|
        )

      assert mx =~ ~s(data-dec=".") and mx =~ ~s(data-thou=",")
    end
  end

  describe "filter_menu" do
    test "carries the translated date.display_format only when it is not the built-in one" do
      assigns = %{}
      menu = &rendered_to_string(&1)

      it = menu.(~H|<LedgerUI.Components.FilterMenu.filter_menu id="f" locale="it" />|)
      assert it =~ ~s(data-lu-date-format="d.m.Y")

      fr = menu.(~H|<LedgerUI.Components.FilterMenu.filter_menu id="f" locale="fr" />|)
      assert fr =~ ~s(data-lu-date-format="d/m/Y")

      for l <- ["en", "pt_BR", "es", "de"] do
        html = menu.(~H|<LedgerUI.Components.FilterMenu.filter_menu id="f" locale={l} />|)
        refute html =~ "data-lu-date-format", l
      end
    end
  end
end
