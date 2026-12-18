defmodule LedgerUI.Components.DayLabelTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "the text goes in the block; 12.5px muted" do
    assigns = %{}
    html = rendered_to_string(~H|<.day_label>17 set</.day_label>|)
    assert html =~ ~r/<p[^>]*text-\[12.5px\][^>]*text-muted[^>]*>\s*17 set\s*<\/p>/
    assert html =~ "pt-3.5 pb-1"
  end

  test "day names follow the locale; the block wins" do
    assigns = %{}

    assert rendered_to_string(~H|<.day_label day="tomorrow" locale="pt_BR" />|) =~
             ~r/>\s*Amanhã\s*</

    assert rendered_to_string(~H|<.day_label day="today" locale="pt_BR" />|) =~ ~r/>\s*Hoje\s*</

    assert rendered_to_string(~H|<.day_label day="yesterday" locale="en" />|) =~
             ~r/>\s*Yesterday\s*</

    assert rendered_to_string(~H|<.day_label day="today">30 set</.day_label>|) =~
             ~r/>\s*30 set\s*</
  end
end
