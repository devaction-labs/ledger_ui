defmodule LedgerUI.I18nGettextTest do
  # Not async: the app config (`:gettext`, `:locale`), the Gettext locale and the process dictionary
  # are global state.
  use ExUnit.Case, async: false
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.{Pagination, DatePicker, Calendar, CountUp}

  alias LedgerUI.I18n
  alias LedgerUI.TestGettext, as: G

  setup do
    prev = for k <- [:locale, :gettext], do: {k, Application.get_env(:ledger_ui, k)}
    Application.delete_env(:ledger_ui, :locale)
    Application.delete_env(:ledger_ui, :gettext)
    LedgerUI.put_locale(nil)
    Gettext.put_locale(G, "en")

    on_exit(fn ->
      LedgerUI.put_locale(nil)
      Gettext.put_locale(G, "en")

      for {k, v} <- prev do
        if v,
          do: Application.put_env(:ledger_ui, k, v),
          else: Application.delete_env(:ledger_ui, k)
      end
    end)
  end

  defp gettext!, do: Application.put_env(:ledger_ui, :gettext, G)

  defp html(rendered), do: rendered |> rendered_to_string() |> String.replace(~r/\s+/, " ")

  describe "built-in Spanish" do
    test "es, es-MX, es_AR and es-419 are es; locales/0 lists the three" do
      for l <- ["es", "es-MX", "es_AR", "es-419", "ES", :es] do
        assert I18n.normalize(l) == "es"
      end

      assert I18n.locales() == ["en", "pt_BR", "es"]
      assert I18n.normalize("fr") == "en"
      assert I18n.t("common.close", "es-MX") == "Cerrar"
    end

    for {name, mod} <- [es: LedgerUI.I18n.Es, pt_BR: LedgerUI.I18n.PtBR] do
      test "#{name} has exactly the keys, placeholders and list sizes of en" do
        en = LedgerUI.I18n.En.messages()
        other = unquote(mod).messages()
        assert Enum.sort(Map.keys(en)) -- Enum.sort(Map.keys(other)) == []
        assert Enum.sort(Map.keys(other)) -- Enum.sort(Map.keys(en)) == []

        bad =
          for {k, e} <- en, o = other[k], reduce: [] do
            acc -> acc ++ problems(k, e, o)
          end

        assert bad == []
      end
    end

    test "Spanish reads through the components" do
      assigns = %{}

      assert html(~H|<.pagination page={1} total_entries={105_299} page_size={15} locale="es" />|) =~
               "Mostrando 1–15 de 105.299"

      d =
        html(
          ~H|<.date_picker id="p" name="d" locale="es-MX" value={~D[2026-10-05]} today={~D[2026-10-01]} />|
        )

      assert d =~ "octubre 2026"
      assert d =~ ~s(value="05/10/2026")
      assert d =~ ~s(placeholder="dd/mm/aaaa")

      assert LedgerUI.Components.NumberInput.format_number(1234.5, locale: "es", max_decimals: 2) ==
               "1.234,5"

      assert html(~H|<.count_up id="c" value={40_852} locale="es" />|) =~ "40.852"
    end
  end

  defp problems(k, e, o) when is_binary(e) and is_binary(o), do: ph(k, e, o)

  defp problems(k, e, o) when is_list(e),
    do: if(length(e) == length(o), do: [], else: [{k, :size}])

  defp problems(k, e, o) when is_map(e),
    do: if(Map.keys(e) == Map.keys(o), do: [], else: [{k, :keys}])

  defp problems(_k, _e, _o), do: []

  defp ph(k, e, o) do
    p = &(Regex.scan(~r/%\{\w+\}/, &1) |> List.flatten() |> Enum.sort())
    if p.(e) == p.(o), do: [], else: [{k, :placeholders}]
  end

  describe "without a Gettext backend nothing changes" do
    test "the Gettext locale is not read, unknown locales are en" do
      Gettext.put_locale(G, "fr")
      assert I18n.locale() == "en"
      assert I18n.normalize("fr") == "en"
      assert I18n.t("common.close") == "Close"
    end
  end

  describe "with a Gettext backend" do
    setup do
      gettext!()
    end

    test "normalize and locales/0 accept the locales of the backend" do
      assert I18n.normalize("fr") == "fr"
      assert I18n.normalize("fr-CA") == "fr"
      assert I18n.normalize("es_MX") == "es_MX"
      assert I18n.normalize("es-mx") == "es_MX"
      assert I18n.normalize("es-AR") == "es"
      assert I18n.normalize("pt-PT") == "pt_BR"
      assert I18n.normalize("zz") == "en"
      assert Enum.sort(I18n.locales()) == Enum.sort(~w(en pt_BR es fr es_MX de es-CO pt-AO it))
    end

    test "precedence: attr > process > Gettext > app config > en" do
      Application.put_env(:ledger_ui, :locale, "pt_BR")
      # Gettext's own default ("en") is above the app config once the backend is set
      assert I18n.locale() == "en"
      Gettext.put_locale(G, "fr")
      assert I18n.locale() == "fr"
      LedgerUI.put_locale("es")
      assert I18n.locale() == "es"
      assert I18n.locale("pt_BR") == "pt_BR"
    end

    test "a text of the .po wins, an empty msgstr falls to the built-in, then to English" do
      assert I18n.t("common.close", "fr") == "Fermer"
      # empty msgstr in the fr .po: no built-in French, so English
      assert I18n.t("pagination.page", "fr", page: 2) == "Page 2"
      # a key absent from the fr .po
      assert I18n.t("common.loading", "fr") == "Loading"
      # placeholders are Gettext's
      assert I18n.t("pagination.summary", "fr", first: 1, last: 15, total: 128) ==
               "Affichage de 1–15 sur 128"
    end

    test "the .po also rewords the built-in languages; the built-in text is the fallback" do
      # en has a .po that rewords two entries
      assert I18n.t("common.ok", "en") == "Okay"
      assert I18n.t("common.close", "en") == "Close"
      # es has no ledger_ui.po: the built-in Spanish
      assert I18n.t("common.close", "es") == "Cerrar"
      # es_MX has a .po with one text; the rest falls back to the built-in Spanish
      assert I18n.t("common.close", "es_MX") == "Cerrar"
      assert I18n.t("common.cancel", "es_MX") == "Cancelar"
      assert I18n.t("common.loading", "es_MX") == "Cargando"

      # an empty msgstr with placeholders is "not translated", with or without bindings
      assert I18n.t("pagination.summary", "es_MX", first: 1, last: 2, total: 3) ==
               "Mostrando 1–2 de 3"

      assert I18n.t("pagination.summary", "es_MX") == "Mostrando %{first}–%{last} de %{total}"
    end

    test "string-key bindings never raise nor create atoms" do
      unknown = "no_such_atom_" <> Integer.to_string(System.unique_integer([:positive]))
      b = %{"first" => 1, "last" => 15, "total" => 128, unknown => 1}

      assert I18n.t("pagination.summary", "fr", b) == "Affichage de 1–15 sur 128"
      assert I18n.t("pagination.summary", "en", b) == "Showing 1–15 of 128"
      assert I18n.t("common.close", "fr", %{unknown => 1}) == "Fermer"

      assert_raise ArgumentError, fn -> String.to_existing_atom(unknown) end
    end

    test "reset_cache/0 always returns :ok" do
      I18n.normalize("fr")
      assert I18n.reset_cache() == :ok
      # nothing cached any more
      assert I18n.reset_cache() == :ok
      Application.delete_env(:ledger_ui, :gettext)
      assert I18n.reset_cache() == :ok
    end

    test "a backend locale written with a hyphen starts from its language, not English" do
      assert I18n.normalize("es-CO") == "es-CO"
      assert I18n.t("common.close", "es-CO") == "Cerrar ya"
      assert I18n.t("common.cancel", "es-CO") == "Cancelar"
      assert I18n.t("format.decimal_sep", "es-CO") == ","
      assert I18n.t("common.cancel", "pt-AO") == "Cancelar"
      assert I18n.t("common.loading", "pt-AO") == LedgerUI.I18n.PtBR.messages()["common.loading"]
      assert I18n.list("date.months", "es-CO") |> hd() == "enero"
    end

    test "the Gettext locale drives the components, also while it changes" do
      assigns = %{}

      assert html(~H|<.pagination page={2} total_entries={128} page_size={15} />|) =~
               "Showing 16–30 of 128"

      Gettext.put_locale(G, "fr")

      assert html(~H|<.pagination page={2} total_entries={128} page_size={15} />|) =~
               "Affichage de 16–30 sur 128"

      Gettext.put_locale(G, "es")

      assert html(~H|<.pagination page={2} total_entries={128} page_size={15} />|) =~
               "Mostrando 16–30 de 128"
    end

    test "lists, label groups and formats come from the .po, per item" do
      assert I18n.list("date.months", "fr") |> Enum.take(3) == ["janvier", "février", "mars"]
      assert I18n.list("date.months", "fr") |> Enum.at(3) == "April"
      assert I18n.labels("calendar", "fr").calendar_today == "Aujourd'hui"
      assert I18n.labels("calendar", "fr").calendar_more == "+%{count} de plus"
      assert I18n.labels("calendar", "fr").calendar_next == "Next"
      assert I18n.t("datetime.h24", "fr") == "true"
    end

    test "number, date and calendar components in the .po language" do
      assigns = %{}

      assert LedgerUI.Components.NumberInput.format_number(1234.5, locale: "fr", max_decimals: 2) ==
               "1 234,5"

      assert LedgerUI.Components.NumberInput.format_number(1234.5,
               locale: "es-MX",
               max_decimals: 2
             ) ==
               "1,234.5"

      assert html(~H|<.pagination page={1} total_entries={105_299} page_size={15} locale="fr" />|) =~
               "Affichage de 1–15 sur 105 299"

      d =
        html(
          ~H|<.date_picker id="p" name="d" locale="fr" value={~D[2026-03-05]} today={~D[2026-03-01]} />|
        )

      assert d =~ "mars 2026"
      assert d =~ ~s(value="05/03/2026")

      c = html(~H|<.calendar id="c" view="day" date={~D[2026-03-19]} locale="fr" />|)
      assert c =~ "Aujourd&#39;hui" or c =~ "Aujourd'hui"

      assert html(~H|<.count_up id="c" value={40_852} locale="fr" />|) =~ ~s(data-locale="fr")
    end

    test "a locale with no ledger_ui.po (de) is never asked; a partial .po is" do
      assert I18n.t("common.close", "de") == "Close"
      refute_received {:gettext_missing, _, _, _}

      assert I18n.t("common.loading", "fr") == "Loading"
      assert_received {:gettext_missing, "fr", "ledger_ui", "common.loading"}
    end

    test "a text passed by the app is not touched" do
      assigns = %{}
      Gettext.put_locale(G, "fr")

      assert html(
               ~H|<.pagination page={2} total_entries={128} page_size={15} summary="Mon texte" />|
             ) =~
               "Mon texte"
    end

    test "entries/0 expands lists and label groups with their component" do
      entries = I18n.entries()
      assert {"common.close", "Close", "common"} in entries
      assert {"date.months.0", "January", "date"} in entries
      assert {"labels.calendar.calendar_today", "Today", "labels"} in entries
      assert length(entries) == length(Enum.uniq_by(entries, &elem(&1, 0)))
    end
  end

  describe "mix ledger_ui.gettext" do
    @tag :tmp_dir
    test "writes a .pot with every entry, the context, the msgid and the component", %{
      tmp_dir: dir
    } do
      Mix.shell(Mix.Shell.Process)
      on_exit(fn -> Mix.shell(Mix.Shell.IO) end)
      Mix.Tasks.LedgerUi.Gettext.run(["--path", dir])
      pot = File.read!(Path.join(dir, "ledger_ui.pot"))

      assert pot =~ ~s(#. common\nmsgctxt "common.close"\nmsgid "Close"\nmsgstr ""\n)
      assert pot =~ ~s(msgctxt "date.months.11"\nmsgid "December")
      assert pot =~ ~s(msgid "Showing %{first}–%{last} of %{total}")
      assert Regex.scan(~r/^msgctxt /m, pot) |> length() == length(I18n.entries())

      # a second run rewrites the same file
      Mix.Tasks.LedgerUi.Gettext.run(["--path", dir])
      assert File.read!(Path.join(dir, "ledger_ui.pot")) == pot
    end
  end
end
