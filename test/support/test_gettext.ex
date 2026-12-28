defmodule LedgerUI.TestPlural do
  @moduledoc false
  # Plural rules for the hyphenated locale directories of the test backend (`es-CO`, `pt-AO`), which
  # the default `Gettext.Plural` does not know.
  @behaviour Gettext.Plural

  @impl true
  def nplurals(_), do: 2

  @impl true
  def plural(_, 1), do: 0
  def plural(_, _), do: 1

  @impl true
  def plural_forms_header(_), do: "nplurals=2; plural=(n != 1);"
end

defmodule LedgerUI.TestGettext do
  @moduledoc false
  # A Gettext backend for the tests of the i18n via Gettext (priv in test/support/gettext).
  # `de` has no ledger_ui.po (another domain only): the kit must not ask it for anything.
  use Gettext.Backend,
    otp_app: :ledger_ui,
    priv: "test/support/gettext",
    plural_forms: LedgerUI.TestPlural

  # Tells the test process every miss, to prove what the kit does (and does not) ask.
  def handle_missing_translation(locale, domain, msgctxt, msgid, bindings) do
    send(self(), {:gettext_missing, locale, domain, msgctxt})
    super(locale, domain, msgctxt, msgid, bindings)
  end
end
