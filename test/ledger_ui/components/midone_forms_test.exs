defmodule LedgerUI.Components.MidoneFormsTest do
  # The `data-palette="midone"` skin of the form controls: every class is a `midone:` variant, so the
  # classes without it (the default look) stay as they were; here we check the variants are there.
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  use LedgerUI

  # the default HTML: every `midone:` token dropped
  defp strip(html), do: Regex.replace(~r/\s?[^\s"]*midone:[^\s"]*/, html, "")

  test "input: ring of 3px, resting shadow-xs and the control radius in every size" do
    assigns = %{}
    html = rendered_to_string(~H|<.input name="q" label="Nome" size="lg" />|)
    assert html =~ "midone:rounded-md"

    assert html =~
             "midone:focus-within:not-has-aria-invalid:shadow-[0_0_0_3px_var(--lu-focus-ring)]"

    assert html =~ "midone:not-focus-within:shadow-xs"

    assert html =~
             "midone:has-aria-invalid:focus-within:shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-neg)_20%,transparent)]"

    refute strip(html) =~ "midone"
  end

  test "input plain has no ring or shadow of the palette" do
    assigns = %{}
    html = rendered_to_string(~H|<.input name="q" variant="plain" />|)
    refute html =~ "midone:focus-within"
    refute html =~ "midone:not-focus-within:shadow-xs"
  end

  test "textarea: the ring and the resting shadow" do
    assigns = %{}
    html = rendered_to_string(~H|<.textarea name="t" />|)
    assert html =~ "midone:not-focus-within:shadow-xs"

    assert html =~
             "midone:focus-within:not-has-aria-invalid:shadow-[0_0_0_3px_var(--lu-focus-ring)]"
  end

  test "field: gap 8px, text-sm caption and help, caption red when there is an error" do
    assigns = %{}
    html = rendered_to_string(~H|<.field label="Email" help="ok"><input /></.field>|)
    assert html =~ "midone:gap-2"
    assert html =~ "midone:has-[[data-part=error]]:[&amp;_[data-part=label]]:text-neg"
    assert html =~ "midone:text-sm"
    assert html =~ "midone:leading-normal"
  end

  test "native select goes through the field box" do
    assigns = %{}
    html = rendered_to_string(~H|<.select native name="c" options={~w(a b)} />|)
    assert html =~ "midone:not-focus-within:shadow-xs"
  end

  test "select: popup in bg-popover with rounded items of 7px" do
    assigns = %{}
    html = rendered_to_string(~H|<.select id="s" name="c" options={~w(a b)} />|)
    assert html =~ "midone:bg-popover"
    assert html =~ "[&amp;_[data-part=listbox-option]]:midone:rounded-sm"
  end

  test "autocomplete: field box and popup" do
    assigns = %{}
    html = rendered_to_string(~H|<.autocomplete id="a" name="c" options={~w(a b)} />|)
    assert html =~ "midone:not-focus-within:shadow-xs"
    assert html =~ "midone:bg-popover"
  end

  test "checkbox: 1px line-strong border, ring and shadow" do
    assigns = %{}
    html = rendered_to_string(~H|<.checkbox name="c" label="Ok" />|)
    assert html =~ "midone:border-line-strong"
    assert html =~ "midone:focus-visible:shadow-[0_0_0_3px_var(--lu-focus-ring)]"
    assert html =~ "midone:not-focus-visible:shadow-xs"
    refute html =~ "midone:checked:bg-[radial-gradient"
  end

  test "radio: a 1px ring with a dot of half the box" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.radio_group name="r" value="a">
        <:radio value="a">A</:radio>
      </.radio_group>
      """)

    assert html =~
             "midone:checked:bg-[radial-gradient(circle_closest-side,var(--c)_0_50%,transparent_55%)]"

    assert html =~ "midone:checked:border"
  end

  test "switch: round track, 2px inset, tray off, panel thumb, template sizes" do
    assigns = %{}
    named = rendered_to_string(~H|<.switch name="n" label="A" />|)
    assert named =~ "midone:[--r:999px]"
    assert named =~ "midone:[--in:2px]"
    assert named =~ "midone:not-peer-checked:bg-tray"
    assert named =~ "midone:peer-checked:after:bg-accent-foreground"
    assert named =~ "midone:[--tw:40px] midone:[--th:20px]"

    bare = rendered_to_string(~H|<.switch label="A" />|)
    assert bare =~ "midone:not-group-aria-checked:bg-tray"
    assert bare =~ "midone:group-aria-checked:after:bg-accent-foreground"
  end

  test "switch outline variant keeps the default look" do
    assigns = %{}
    html = rendered_to_string(~H|<.switch name="n" label="A" variant="outline" />|)
    refute html =~ "midone:not-peer-checked:bg-tray"
  end

  test "range: 2px accent ring thumb on a panel, tray track of 6px" do
    assigns = %{}
    html = rendered_to_string(~H|<.range name="v" value={40} />|)
    assert html =~ "midone:border-2"
    assert html =~ "midone:bg-panel"
    assert html =~ "midone:bg-tray"
    assert html =~ "midone:h-1.5"
  end

  test "date_picker: popup in bg-popover and accent-selected days" do
    assigns = %{}
    html = rendered_to_string(~H|<.date_picker id="d" name="d" today="2026-03-10" />|)
    assert html =~ "midone:bg-popover"
    assert html =~ "midone:bg-accent-600"
    assert html =~ "midone:rounded-sm"
  end

  test "calendar mini: selected day in accent, item radius" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.calendar
  id="c"
  variant="mini"
  month={~D[2026-10-01]}
  today={~D[2026-10-05]}
  selected={~D[2026-10-12]}
/>|)

    assert html =~ "midone:bg-accent-600"
    assert html =~ "midone:rounded-sm"
  end
end
