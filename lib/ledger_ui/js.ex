defmodule LedgerUI.JS do
  @moduledoc """
  Client-side commands (`Phoenix.LiveView.JS`) of the kit that are not tied to a component.
  Call them by their full name: they are not imported by `use LedgerUI`.

  ## `insert_at_cursor/1,2`

  Inserts a text at the cursor of a `<textarea>` or text `<input>` with no round trip to the server,
  e.g. a variable list in a template editor:

      <.textarea id="msg" name="msg" tokens />
      <button type="button" phx-click={LedgerUI.JS.insert_at_cursor(to: "#msg", text: "{{cliente.nome}}")}>
        Nome do cliente
      </button>

  Behavior (client script `ledger_ui/insert.js`, loaded with the kit bundle):

    * the text replaces the selection (or goes at the cursor) and the cursor ends after it;
    * the field gets the focus back and receives one `input` event (bubbling), so `phx-change` and
      the hooks of the field (`Textarea`, `InputMask`) see the new value;
    * a field the person never focused goes at the end of the value (the browser reports the
      cursor at 0 then); once focused, position 0 is respected;
    * types with no selection (`email`, `number`...) get the text appended; a `number` field ignores
      a text that would not leave a number;
    * `disabled` and `readonly` fields, and other elements, are left alone;
    * `maxlength` does not limit the insertion: validate it on the server if needed.
  """
  alias Phoenix.LiveView.JS

  @keys [:to, :text]

  @doc """
  Command that inserts `text` at the cursor of the field matching the selector `to`.

  Options `:to` (selector of the `<textarea>`/`<input>`) and `:text` are required; any other key
  raises `ArgumentError`. Implemented as `JS.dispatch("lu:insert", to: to, detail: %{"text" => text})`.
  """
  @spec insert_at_cursor(keyword()) :: Phoenix.LiveView.JS.t()
  def insert_at_cursor(opts) when is_list(opts), do: insert_at_cursor(%JS{}, opts)

  @doc """
  Same as `insert_at_cursor/1`, chained after the commands of `js`.

      JS.push("used") |> LedgerUI.JS.insert_at_cursor(to: "#msg", text: "{{x}}")
  """
  @spec insert_at_cursor(Phoenix.LiveView.JS.t(), keyword()) :: Phoenix.LiveView.JS.t()
  def insert_at_cursor(%JS{} = js, opts) when is_list(opts) do
    unless Keyword.keyword?(opts),
      do: raise(ArgumentError, "insert_at_cursor expects a keyword list, got: #{inspect(opts)}")

    case Keyword.keys(opts) -- @keys do
      [] ->
        :ok

      extra ->
        raise ArgumentError,
              "insert_at_cursor: unknown option(s) #{inspect(extra)}; expected #{inspect(@keys)}"
    end

    to = Keyword.get(opts, :to)
    text = Keyword.get(opts, :text)

    unless is_binary(to) and to != "",
      do:
        raise(
          ArgumentError,
          "insert_at_cursor requires `to:` (a selector string), got: #{inspect(to)}"
        )

    unless is_binary(text),
      do:
        raise(
          ArgumentError,
          "insert_at_cursor requires `text:` (a string), got: #{inspect(text)}"
        )

    JS.dispatch(js, "lu:insert", to: to, detail: %{"text" => text})
  end
end
