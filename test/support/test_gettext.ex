defmodule LedgerUI.TestGettext do
  @moduledoc false
  # A Gettext backend for the tests of the i18n via Gettext (priv in test/support/gettext).
  # `de` has no ledger_ui.po (another domain only): the kit must not ask it for anything.
  use Gettext.Backend, otp_app: :ledger_ui, priv: "test/support/gettext"

  # Tells the test process every miss, to prove what the kit does (and does not) ask.
  def handle_missing_translation(locale, domain, msgctxt, msgid, bindings) do
    send(self(), {:gettext_missing, locale, domain, msgctxt})
    super(locale, domain, msgctxt, msgid, bindings)
  end
end
