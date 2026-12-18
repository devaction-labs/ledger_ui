defmodule LedgerUI.Components.DayLabel do
  @moduledoc """
  Day label: the small line that splits a list by day ("Hoje", "Amanhã", "17 set").

      <.day_label day="tomorrow" />
      <.day_label>17 set</.day_label>

  12.5px `text-muted` with 14px above and 4px below. `day` (`today`, `yesterday`, `tomorrow`) writes the
  word in the locale (`LedgerUI.I18n`); a date or any other text goes in the inner block, which wins
  over `day`. It is a `<p>`: put it above the `data_list/1` of that day (one list per day).
  """
  use LedgerUI.Component

  attr :day, :string, default: nil, values: [nil, "today", "yesterday", "tomorrow"]
  attr :locale, :string, default: nil, doc: "`\"en\"` or `\"pt_BR\"` (see `LedgerUI.I18n`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  def day_label(assigns) do
    ~H"""
    <p
      data-part="day-label"
      class={["m-0 pt-3.5 pb-1 text-[12.5px] leading-5 text-muted", @class]}
      {@rest}
    >
      {if @inner_block == [], do: day_text(@day, @locale), else: render_slot(@inner_block)}
    </p>
    """
  end

  defp day_text(nil, _locale), do: nil
  defp day_text(day, locale), do: LedgerUI.I18n.t("day_label." <> day, locale)
end
