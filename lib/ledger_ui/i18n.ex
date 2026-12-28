defmodule LedgerUI.I18n do
  @moduledoc """
  The single source of the kit's translations: `"en"`, `"pt_BR"` and `"es"` (neutral Spanish, not
  reviewed by a native speaker) come with the package; any other language, or a different wording of
  these three, comes from the app's Gettext.

  Every visible default text, `aria-label`, `title`, placeholder, `sr-only` text, empty state,
  month and weekday name... of the components comes from here. A text the app passes to a component
  (`label={gettext("Name")}`) always wins over a translation and stays the app's own.

  ## Which locale is used

  From the highest to the lowest precedence:

  1. the component's `locale` attr (`<.pagination locale="pt_BR" />`);
  2. the locale of the process (`LedgerUI.put_locale/1`, or `on_mount` below);
  3. the Gettext locale of the configured backend (below);
  4. the application config: `config :ledger_ui, locale: "pt_BR"`;
  5. `"en"`.

  `"pt"`, `"pt-BR"` and `"pt_br"` are the same as `"pt_BR"`; `"es-MX"`, `"es_AR"`, `"es-419"`... are
  `"es"`. Any other value is `"en"`, unless the Gettext backend knows that locale (below).

  ## Any other language: Gettext

  Follow the usual Phoenix translation flow, in three steps:

  1. Tell the kit your Gettext backend (one line; without it nothing changes):

         config :ledger_ui, :gettext, MyAppWeb.Gettext

  2. Write the template and create the file of a language:

         mix ledger_ui.gettext
         mix gettext.merge priv/gettext --locale fr

     `mix ledger_ui.gettext` writes `priv/gettext/ledger_ui.pot` (domain `ledger_ui`): one entry per
     text of the kit, `msgctxt` is the key of the text (`"common.close"`) and `msgid` the English text.
     `mix gettext.merge` creates `priv/gettext/fr/LC_MESSAGES/ledger_ui.po` from it.
     `mix gettext.extract --merge` of the app keeps those entries.

  3. Translate the `msgstr` of `ledger_ui.po`. An empty `msgstr` is not translated: the kit shows its
     own text for that language (`"es"`, `"pt_BR"`) or the English one.

  Then the language follows the Gettext locale of the process, the same one the app's own `gettext/1`
  calls use: `Gettext.put_locale(MyAppWeb.Gettext, "fr")` (a plug, an `on_mount`...) is enough. The
  `.po` also changes the texts of `"en"`, `"pt_BR"` and `"es"`: translate the entry to reword it.

  Numbers and dates follow the same files: the entries `format.decimal_sep`, `format.thousands_sep`,
  `date.format`, `date.sep`, `date.placeholder`, `date.display_format`, `datetime.display_format` and
  `datetime.h24` (`"true"` or `"false"`) tell how to write them. Lists
  (months, weekdays) are one entry per item (`"date.months.0"`...); groups of labels one entry per label
  (`"labels.calendar.calendar_today"`). `%{name}` placeholders are the same as in Gettext.

  Things to know:

    * `Gettext.get_locale/1` answers `"en"` when the app never chose a locale, so once the backend is
      configured the Gettext locale (even that default) is above `config :ledger_ui, locale:`.
      Put the locale of the app in Gettext, not in this config.
    * The kit asks the backend only for locales that have a `ledger_ui.po`, so a backend without that
      file is never asked and its `handle_missing_translation/5` does not run for the kit. In a
      `.po` that is partial, the backend's `handle_missing_translation/5` runs for each text left
      empty (the default one only returns the text).
    * `es-MX` finds the `es_MX` file when it exists, else `es`; Spanish numbers are `1.234,56`.
      For Mexico translate `format.decimal_sep` to `.` and `format.thousands_sep` to `,` in `es_MX`.
    * The visual right-to-left layout is not part of this feature.

  ## The process locale

  Set it once per request or per LiveView; everything rendered by that process follows it:

      # a plug of the router pipeline
      def set_locale(conn, _opts) do
        LedgerUI.put_locale(get_session(conn, :locale))
        conn
      end

      # a LiveView (the locale from the session) ...
      on_mount {LedgerUI.I18n, :default}
      # ... or a fixed one
      on_mount {LedgerUI.I18n, {:locale, "pt_BR"}}

  `:default` reads `"locale"` from the session (nothing is changed when it is absent), so put it
  there in your own plug (`put_session(conn, :locale, "pt_BR")`). The connected LiveView is another
  process than the one of the first (disconnected) render, so use `on_mount` for LiveViews (with
  Gettext, the process of a connected LiveView needs `Gettext.put_locale/2` too, as for any text).

  ## Texts that components receive

  A component that has no `locale` attr is not translated apart: it follows the process/Gettext/app
  locale. The JS hooks never hard-code text: the components pass the translated strings as
  `data-lu-*` attributes.
  """

  @builtin ~w(en pt_BR es)
  @key :ledger_ui_locale
  @domain "ledger_ui"

  @doc "The built-in locales (`\"en\"`, `\"pt_BR\"`, `\"es\"`) and the ones of the Gettext backend."
  @spec locales() :: [String.t()]
  def locales do
    case backend() do
      nil -> @builtin
      b -> @builtin ++ (info(b).known -- @builtin)
    end
  end

  @doc """
  Normalizes a locale: `"pt_BR"`, `"pt-BR"`, `"pt"` and `:pt_BR` become `"pt_BR"`, `"es-MX"` becomes
  `"es"`, a locale of the Gettext backend is matched as written (`"fr_CA"`, `"fr-ca"`) and then by its
  base language (`"fr"`), anything else is `"en"`. `nil` stays `nil`.
  """
  @spec normalize(term()) :: String.t() | nil
  def normalize(l), do: normalize(l, backend())

  defp normalize(nil, _), do: nil
  defp normalize("en", _), do: "en"
  defp normalize("pt_BR", _), do: "pt_BR"
  defp normalize("es", _), do: "es"
  defp normalize(l, b) when is_atom(l), do: normalize(Atom.to_string(l), b)

  defp normalize(l, nil) when is_binary(l) do
    case l |> String.replace("-", "_") |> String.downcase() do
      "pt" <> _ -> "pt_BR"
      k -> if base(k) == "es", do: "es", else: "en"
    end
  end

  defp normalize(l, b) when is_binary(l) do
    lookup = info(b).lookup

    case l |> String.replace("-", "_") |> String.downcase() do
      "pt" <> _ = k -> Map.get(lookup, k) || Map.get(lookup, base(k)) || "pt_BR"
      k -> Map.get(lookup, k) || Map.get(lookup, base(k)) || "en"
    end
  end

  defp normalize(_, _), do: "en"

  defp base(k), do: k |> :binary.split("_") |> hd()

  # ---- the Gettext backend (optional, called at runtime: no compile-time dependency)

  defp backend, do: Application.get_env(:ledger_ui, :gettext)
  defp gettext, do: :"Elixir.Gettext"

  # %{lookup: "es_mx" => "es_MX", known: [locales], po: MapSet of locales with a ledger_ui.po}.
  # Built once per backend module version (the md5 changes when a recompile picks up a new `.po`).
  defp info(b) do
    md5 = b.module_info(:md5)

    case :persistent_term.get({__MODULE__, b}, nil) do
      {^md5, info} ->
        info

      _ ->
        info = build_info(b)
        :persistent_term.put({__MODULE__, b}, {md5, info})
        info
    end
  end

  defp build_info(b) do
    known = apply(gettext(), :known_locales, [b])

    lookup =
      Enum.reduce(@builtin ++ known, %{"pt" => "pt_BR"}, fn name, acc ->
        Map.put_new(acc, name |> String.replace("-", "_") |> String.downcase(), name)
      end)

    # The `.po` files a backend was compiled from are its `@external_resource`s.
    po =
      for path <-
            Keyword.get_values(b.module_info(:attributes), :external_resource) |> List.flatten(),
          [locale] <- [
            Regex.run(~r{/([^/]+)/LC_MESSAGES/#{@domain}\.po$}, to_string(path),
              capture: :all_but_first
            )
          ],
          into: MapSet.new(),
          do: locale

    %{lookup: lookup, known: known, po: po}
  end

  # The text of `ctx` (msgctxt) in the backend: `nil` when there is none (no `.po`, empty msgstr).
  # `msgid` nil: the English text of `ctx`, looked up only when the locale has a `ledger_ui.po`.
  defp po_text(b, loc, ctx, msgid, bindings) do
    if MapSet.member?(info(b).po, loc) do
      msgid = msgid || Map.get(builtin_messages("en"), ctx)

      if is_binary(msgid) do
        case b.lgettext(loc, @domain, ctx, msgid, keep_placeholders(msgid, bindings)) do
          {:ok, text} -> text
          {:missing_bindings, incomplete, _} -> incomplete
          _ -> nil
        end
      end
    end
  end

  # (`String.to_atom`: the names come from the kit's own English texts, a closed set; a binding key the
  # caller wrote as a string is only matched against those names, never turned into an atom.)
  # A placeholder the caller does not bind stays as written (`%{total}`), as `t/3` always did: bound to
  # itself, Gettext does not answer `:missing_bindings` (which would hide "not translated").
  defp keep_placeholders(msgid, bindings) do
    base = atom_bindings(bindings)

    if :binary.match(msgid, "%{") == :nomatch do
      base
    else
      ~r/%\{(\w+)\}/
      |> Regex.scan(msgid, capture: :all_but_first)
      |> Enum.reduce(base, fn [name], acc ->
        value =
          Enum.find_value(bindings, "%{" <> name <> "}", fn {k, v} ->
            if to_string(k) == name, do: v
          end)

        Map.put_new(acc, String.to_atom(name), value)
      end)
    end
  end

  # The bindings with atom keys; a string key whose atom does not exist is left out.
  defp atom_bindings(bindings) when bindings in [[], %{}], do: %{}

  defp atom_bindings(bindings) do
    Enum.reduce(bindings, %{}, fn
      {k, v}, acc when is_atom(k) ->
        Map.put(acc, k, v)

      {k, v}, acc ->
        try do
          Map.put(acc, String.to_existing_atom(to_string(k)), v)
        rescue
          ArgumentError -> acc
        end
    end)
  end

  @doc """
  The keys of the kit's texts with their English text: `[{msgctxt, msgid, component}]`, sorted. Lists
  and label groups are expanded (`"date.months.0"`, `"labels.calendar.calendar_today"`). This is what
  `mix ledger_ui.gettext` writes to the `.pot`.
  """
  @spec entries() :: [{String.t(), String.t(), String.t()}]
  def entries do
    LedgerUI.I18n.En.messages()
    |> Enum.flat_map(fn
      {k, v} when is_binary(k) and is_binary(v) ->
        [{k, v, k}]

      {k, v} when is_list(v) ->
        v |> Enum.with_index() |> Enum.map(fn {text, i} -> {"#{k}.#{i}", text, k} end)

      {k, %{} = v} ->
        Enum.map(v, fn {name, text} -> {"#{k}.#{name}", text, k} end)
    end)
    |> Enum.map(fn {ctx, text, k} -> {ctx, text, k |> String.split(".") |> hd()} end)
    |> Enum.sort()
  end

  @doc "Forgets what was learned about the Gettext backend (rebuilt on the next call)."
  @spec reset_cache() :: :ok
  def reset_cache do
    case backend() do
      nil ->
        :ok

      b ->
        :persistent_term.erase({__MODULE__, b})
        :ok
    end
  end

  @doc "Sets the locale of the current process (`nil` removes it: back to Gettext, the app config...)."
  @spec put_locale(term()) :: :ok
  def put_locale(nil) do
    Process.delete(@key)
    :ok
  end

  def put_locale(locale) do
    Process.put(@key, normalize(locale))
    :ok
  end

  @doc "The locale of the process, or `nil` when none was set."
  @spec get_locale() :: String.t() | nil
  def get_locale, do: Process.get(@key)

  @doc """
  The locale in effect: `override` (the component's attr) > process > `config :ledger_ui, locale:` >
  `fallback` (`"en"`; the few components whose default is Portuguese pass `"pt_BR"`).
  """
  @spec locale(term(), String.t()) :: String.t()
  def locale(override \\ nil, fallback \\ "en"), do: locale(override, fallback, backend())

  defp locale(override, fallback, b) do
    normalize(override, b) || get_locale() || gettext_locale(b) ||
      normalize(Application.get_env(:ledger_ui, :locale), b) || fallback
  end

  defp gettext_locale(nil), do: nil
  defp gettext_locale(b), do: normalize(apply(gettext(), :get_locale, [b]), b)

  @doc """
  The text of `key` in `locale` (see `locale/1`), with `%{name}` placeholders replaced by `bindings`
  (a keyword list or a map). A key missing in the locale falls back to English; an unknown key
  returns the key itself.
  """
  @spec t(String.t(), term(), keyword() | map()) :: String.t()
  def t(key, locale \\ nil, bindings \\ []) do
    b = backend()
    loc = locale(locale, "en", b)

    case b && po_text(b, loc, key, nil, bindings) do
      text when is_binary(text) ->
        text

      _ ->
        text = Map.get(builtin_messages(loc), key) || Map.get(builtin_messages("en"), key) || key
        interpolate(text, bindings)
    end
  end

  @doc """
  The `{decimal, thousands}` separators of `locale`, as a pair. When the translations leave both with
  the same character (a partial `.po` that sets one of them and not the other), the pair of the built-in
  language of the locale is used, so `1.234,5` can never be written, or read back, as something else.
  """
  @spec separators(term()) :: {String.t(), String.t()}
  def separators(locale \\ nil) do
    loc = locale(locale)
    {t("format.decimal_sep", loc), t("format.thousands_sep", loc)} |> consistent(loc)
  end

  defp consistent({same, same}, loc), do: builtin_separators(loc)
  defp consistent(pair, _loc), do: pair

  @doc false
  # The pair of the built-in language of `loc` (`"en"`, `"pt_BR"`, `"es"`; any other starts from English).
  def builtin_separators(loc) do
    m = builtin_messages(loc)
    {m["format.decimal_sep"], m["format.thousands_sep"]}
  end

  @doc false
  # The built-in text of `key` for the language of `loc` (no Gettext): to tell what a `.po` changed.
  def builtin(key, loc), do: Map.get(builtin_messages(loc), key)

  @doc """
  Like `t/3` for the texts that are Portuguese by default (their pre-i18n default was Portuguese):
  with no locale set anywhere (attr, process, app config) the text is `"pt_BR"`, so existing apps keep
  rendering the same; any explicit locale (including `"en"`) is honored. In `texts/2` write `{:pt, key}`.
  """
  @spec tp(String.t(), term(), keyword() | map()) :: String.t()
  def tp(key, locale \\ nil, bindings \\ []) do
    t(key, locale(locale, "pt_BR"), bindings)
  end

  @doc """
  `text` unless it is the English text of `key`, then `nil`: for `data-lu-*` attributes read by a
  JS hook that keeps the English text as its own fallback (so the default HTML stays unchanged).
  """
  @spec non_default(String.t() | nil, String.t()) :: String.t() | nil
  def non_default(text, key) do
    if text == Map.get(builtin_messages("en"), key), do: nil, else: text
  end

  @doc "The list under `key` (month names, weekdays...)."
  @spec list(String.t(), term()) :: [String.t()]
  def list(key, locale \\ nil) do
    loc = locale(locale)
    en = Map.get(builtin_messages("en"), key, [])
    items = Map.get(builtin_messages(loc), key) || en

    case backend() do
      nil ->
        items

      b ->
        items
        |> Enum.with_index()
        |> Enum.map(fn {item, i} ->
          po_text(b, loc, "#{key}.#{i}", Enum.at(en, i), %{}) || item
        end)
    end
  end

  @doc """
  The label map of a component (`"signature"`, `"calendar"`, `"picker"`, `"datetime"`, `"time"`,
  `"color"`): atom keys, English where `locale` lacks one. Callers merge their own `labels` over it.
  """
  @spec labels(String.t(), term()) :: map()
  def labels(group, locale \\ nil) do
    key = "labels." <> group
    loc = locale(locale)
    en = Map.get(builtin_messages("en"), key, %{})
    merged = Map.merge(en, Map.get(builtin_messages(loc), key, %{}))

    case backend() do
      nil ->
        merged

      b ->
        Map.new(merged, fn {name, text} ->
          {name, po_text(b, loc, "#{key}.#{name}", en[name], %{}) || text}
        end)
    end
  end

  @doc """
  Fills the nil attrs of `assigns` with translations: `texts(assigns, clear_label: "bulk_bar.clear")`.
  An attr where `nil` means "none" uses `:default` as its default and `texts(assigns, mapping, :default)`.
  The locale is `assigns.locale` (when the component has the attr), else the process/app one. Values
  given by the caller are kept (also `""`).
  """
  @spec texts(map(), keyword(), nil | :default) :: map()
  def texts(assigns, mapping, sentinel \\ nil) do
    loc = Map.get(assigns, :locale)

    Enum.reduce(mapping, assigns, fn {attr, key}, acc ->
      if Map.get(acc, attr) == sentinel do
        acc |> Map.put(attr, text_for(key, loc)) |> track(attr)
      else
        acc
      end
    end)
  end

  defp text_for({:pt, key}, loc), do: tp(key, loc)
  defp text_for({:list, key}, loc), do: list(key, loc)
  defp text_for({:pt_list, key}, loc), do: list(key, locale(loc, "pt_BR"))
  defp text_for({:labels, group}, loc), do: labels(group, loc)
  defp text_for(key, loc), do: t(key, loc)

  # The filled text is not an attr the parent changed: re-render it when the `locale` attr does.
  defp track(%{__changed__: %{locale: _} = changed} = assigns, attr),
    do: %{assigns | __changed__: Map.put(changed, attr, true)}

  defp track(assigns, _attr), do: assigns

  defp builtin_messages("pt_BR"), do: LedgerUI.I18n.PtBR.messages()
  defp builtin_messages("es"), do: LedgerUI.I18n.Es.messages()
  defp builtin_messages("en"), do: LedgerUI.I18n.En.messages()

  # A locale of the backend with no built-in texts (`"es_MX"`, `"pt_PT"`) starts from its language.
  defp builtin_messages(loc) do
    case base(loc |> String.replace("-", "_") |> String.downcase()) do
      "es" -> LedgerUI.I18n.Es.messages()
      "pt" -> LedgerUI.I18n.PtBR.messages()
      _ -> LedgerUI.I18n.En.messages()
    end
  end

  defp interpolate(text, []), do: text
  defp interpolate(text, b) when b == %{}, do: text

  defp interpolate(text, bindings) do
    b = Map.new(bindings, fn {k, v} -> {to_string(k), v} end)

    Regex.replace(~r/%\{(\w+)\}/, text, fn whole, name ->
      case Map.fetch(b, name) do
        {:ok, v} -> to_string(v)
        :error -> whole
      end
    end)
  end

  @doc false
  def on_mount(:default, _params, session, socket) do
    case session do
      %{"locale" => l} when is_binary(l) or is_atom(l) -> put_locale(l)
      _ -> :ok
    end

    {:cont, socket}
  end

  def on_mount({:locale, locale}, _params, _session, socket) do
    put_locale(locale)
    {:cont, socket}
  end
end
