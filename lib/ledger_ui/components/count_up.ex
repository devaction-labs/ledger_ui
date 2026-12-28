defmodule LedgerUI.Components.CountUp do
  @moduledoc """
  A figure that counts up to its value when the card around it enters (see `enter` of `kpi_card`
  and `breakdown_list`). The server writes the **final** text, so without JavaScript, with a crawler
  or with `prefers-reduced-motion` the number is already right in the first paint.

      <.count_up id="mrr" value={96.3} decimals={1} suffix="%" />
      <.count_up id="rows" value={40_852} locale="pt_BR" />

  renders `<span id phx-hook="LedgerUI.CountUp" data-part="count-up" data-value="96.3" data-decimals="1"
  data-locale="en" data-suffix="%" class="tabular-nums">96.3%</span>`. The text is `prefix` + the number +
  `suffix`, formatted as `new Intl.NumberFormat(locale, {minimumFractionDigits: d, maximumFractionDigits: d})`
  does it: `40.852` and `96,3` in `pt_BR`, `40,852` and `96.3` in `en`. `data-value` (and `data-from`) use
  the decimal point; the hook formats again in the browser with the same options. When the separators
  of the locale are not the built-in ones (a Gettext `.po` that changes `format.decimal_sep` and
  `format.thousands_sep`) the span also carries `data-dec` and `data-thou`, and the hook writes those.

  `from` is where the count starts (default 0). When `value` changes in a patch the hook counts from the
  old value to the new one. Inside a `kpi_card`, give it as the `:figure` slot (`:value` would clash with the `value` attr):

      <.kpi_card id="mrr" enter={0} label="MRR">
        <:figure><.count_up id="mrr-n" value={184_320} prefix="$" /></:figure>
      </.kpi_card>
  """
  use LedgerUI.Component

  alias LedgerUI.Components.OpsFormat, as: F

  attr :id, :string, required: true, doc: "The hook needs a stable `id`."
  attr :value, :any, required: true, doc: "The final number."
  attr :decimals, :integer, default: 0, doc: "Digits after the separator (always that many)."

  attr :from, :any,
    default: nil,
    doc: "Where the count starts (a number); default: 0."

  attr :prefix, :string, default: nil, doc: "Written before the number (`$`, `R$ `)."
  attr :suffix, :string, default: nil, doc: "Written after the number (`%`, ` mil`)."
  attr :class, :any, default: nil

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :rest, :global

  def count_up(assigns) do
    ~H"""
    <span
      id={@id}
      phx-hook="LedgerUI.CountUp"
      data-part="count-up"
      data-value={plain(@value)}
      data-decimals={@decimals}
      data-locale={tag(@locale)}
      data-dec={custom_seps(@locale) && elem(custom_seps(@locale), 0)}
      data-thou={custom_seps(@locale) && elem(custom_seps(@locale), 1)}
      data-from={@from != nil && plain(@from)}
      data-prefix={@prefix}
      data-suffix={@suffix}
      class={cx(["tabular-nums", @class])}
      {@rest}
    >{text(@value, @decimals, @locale, @prefix, @suffix)}</span>
    """
  end

  @doc false
  # The final text: prefix + number + suffix.
  def text(value, decimals, locale, prefix, suffix) do
    (prefix || "") <> formatted(value, decimals, locale) <> (suffix || "")
  end

  @doc false
  def formatted(value, decimals, locale) when is_number(value) do
    # `number/4` writes a true minus sign; `Intl.NumberFormat` writes the hyphen-minus
    case F.number(value, locale, decimals, pad: true) do
      "−" <> rest -> "-" <> rest
      out -> out
    end
  end

  # not a number: written as it came (the hook leaves a `NaN` alone)
  def formatted(value, _decimals, _locale), do: to_string(value)

  @doc false
  # The value with a decimal point and no exponent: `96.3`, `40852`.
  def plain(v) when is_integer(v), do: Integer.to_string(v)

  def plain(v) when is_float(v) do
    if v == Float.round(v) and abs(v) < 1.0e15,
      do: Integer.to_string(trunc(v)),
      else: :erlang.float_to_binary(v, [:short])
  end

  def plain(v), do: to_string(v)

  # The separators the hook must write when they are not the ones `Intl` gives the built-in language
  # (`nil` for `en`, `pt_BR`, `es` as shipped): a `.po` that changed them, or a Gettext language.
  defp custom_seps(locale) do
    loc = LedgerUI.I18n.locale(locale)
    pair = LedgerUI.I18n.separators(loc)
    if pair != LedgerUI.I18n.builtin_separators(loc), do: pair
  end

  defp tag(locale), do: locale |> LedgerUI.I18n.locale() |> String.replace("_", "-")
end
