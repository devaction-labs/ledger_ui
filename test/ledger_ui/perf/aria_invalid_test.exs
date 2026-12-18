defmodule LedgerUI.Perf.AriaInvalidTest do
  # #96 (proposal 3 and what was left): the error look of a field is the `aria-invalid="true"` of the
  # element, painted by static `aria-invalid:` / `has-aria-invalid:` / `group-aria-invalid:` variants, so the
  # class list of the box does not change when errors come or go (and is not sent again).
  #
  # Bytes of the patch (value changes / an error appears), 0.29.1 -> now:
  #
  #   rating           value  640 ->  255   error 1203 ->  739
  #   select           value 1452 ->  904   error 1344 ->  915
  #   datetime_picker  value 2289 ->  504   error 3059 -> 1083
  #   input            value  100 ->  100   error  873 ->  682
  #   otp_input        value  184 ->  184   error 2860 ->  668
  #   textarea         value   89 ->   89   error  878 ->  687
  #   phone_input      value  172 ->  172   error  860 ->  669
  #
  # `checkbox` and `switch` have no error look (only the message below them): what an error costs there is
  # the `Form.field` that goes from "bare" (the control alone) to the wrapper with the message.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI
  import LedgerUI.DiffCase

  @opts for i <- 1..5, do: {"Opt #{i}", "o#{i}"}

  defp mk_form(v, errors), do: to_form(%{"a" => v, "b" => "keep"}, as: :f, errors: errors)
  defp ff(v, errors \\ []), do: mk_form(v, errors)[:a]
  defp error, do: [a: {"is invalid", []}]

  def t_rating(assigns), do: ~H|<.rating field={@field} label="L" interactive />|
  def t_select(assigns), do: ~H|<.select field={@field} options={@opts} label="L" />|
  def t_native(assigns), do: ~H|<.select field={@field} options={@opts} label="L" native />|

  def t_datetime(assigns),
    do: ~H|<.datetime_picker field={@field} label="L" locale="en" today="2024-03-10" />|

  def t_input(assigns), do: ~H|<.input field={@field} label="L" />|
  def t_otp(assigns), do: ~H|<.otp_input field={@field} label="L" />|
  def t_textarea(assigns), do: ~H|<.textarea field={@field} label="L" />|
  def t_phone(assigns), do: ~H|<.phone_input field={@field} label="L" />|
  def t_switch(assigns), do: ~H|<.switch field={@field} label="L" />|
  def t_checkbox(assigns), do: ~H|<.checkbox field={@field} label="L" />|

  describe "a new value" do
    test "rating: a grade sends the two stars that changed, not the others (<= 600 B)" do
      json = check(&t_rating/1, %{field: ff("3"), opts: @opts}, field: ff("4"))
      assert byte_size(json) <= 600
      # `name` and `phx-value-id` of the stars that stay are not sent again
      refute json =~ "phx-value-id"
    end

    test "select: the class of the box and the ids stay on the page" do
      base = %{field: ff("o1"), opts: @opts}
      json = check(&t_select/1, base, field: ff("o2"))
      assert byte_size(json) <= 1000
      refute json =~ "focus-within:shadow-focus-field"
      refute json =~ "aria-controls"
      refute json =~ ~s(data-icon=\\"chevron-down\\")
    end

    test "datetime_picker: the times that did not change do not send aria-checked (<= 700 B)" do
      base = %{field: ff("2024-03-05T10:00")}
      json = check(&t_datetime/1, base, field: ff("2024-03-06T10:00"))
      assert byte_size(json) <= 700
      refute json =~ "aria-checked"

      # a new time: the old one and the new one
      json = check(&t_datetime/1, base, field: ff("2024-03-05T11:00"))
      assert length(String.split(json, "aria-checked")) - 1 == 2
    end
  end

  describe "an error comes and goes" do
    @cases [
      input: {&__MODULE__.t_input/1, "123", 800},
      select: {&__MODULE__.t_select/1, "o1", 1000},
      otp: {&__MODULE__.t_otp/1, "123", 800},
      textarea: {&__MODULE__.t_textarea/1, "123", 800},
      phone: {&__MODULE__.t_phone/1, "+5511912345678", 800},
      rating: {&__MODULE__.t_rating/1, "3", 800},
      datetime: {&__MODULE__.t_datetime/1, "2024-03-05T10:00", 1200}
    ]

    test "the patch has the message and the attribute, never a class of the box" do
      for {name, {fun, v, limit}} <- @cases do
        base = %{field: ff(v), opts: @opts}
        json = check(fun, base, field: ff(v, error()))
        assert byte_size(json) <= limit, "#{name}: #{byte_size(json)} B (limit #{limit})"
        refute json =~ "border-neg", "#{name}: the class of the box went again"
        refute json =~ "border-line-strong", "#{name}: the class of the box went again"

        # and back
        json = check(fun, %{base | field: ff(v, error())}, field: ff(v))
        assert byte_size(json) <= limit, "#{name}: #{byte_size(json)} B going away"
      end
    end

    test "the native select too" do
      base = %{field: ff("o1"), opts: @opts}
      json = check(&t_native/1, base, field: ff("o1", error()))
      refute json =~ "border-neg"
    end
  end

  describe "markup" do
    defp html_of(fun, v, errors \\ []),
      do: html(fun, %{field: ff(v, errors), opts: @opts})

    test "input: the control is aria-invalid and the box paints it from there" do
      html = html_of(&t_input/1, "123", error())
      assert html =~ ~s(aria-invalid="true")

      for c <-
            ~w(has-aria-invalid:border-neg has-aria-invalid:focus-within:border-neg) ++
              ~w(has-aria-invalid:not-focus-within:hover:border-neg),
          do: assert(html =~ c)

      assert html =~ "has-aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"
      # the same classes with and without error: the class list does not read the errors
      clean = html_of(&t_input/1, "123")
      refute clean =~ "aria-invalid=\"true\""
      assert clean =~ "has-aria-invalid:border-neg"
      refute clean =~ " border-neg "
    end

    test "input: the plain variant has the border only (no ring), as before" do
      assigns = %{}

      html =
        Phoenix.LiveViewTest.rendered_to_string(~H|<.input variant="plain" state="error" />|)

      assert html =~ "has-aria-invalid:border-neg"
      refute html =~ "has-aria-invalid:focus-within"
      assert html =~ ~s(aria-invalid="true")
    end

    test "select: the box carries the attribute and the variants" do
      html = html_of(&t_select/1, "o1", error())
      assert html =~ ~s(aria-invalid="true")
      assert html =~ "aria-invalid:border-neg"
      assert html =~ "aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"
      refute html =~ " border-neg "

      html = html_of(&t_native/1, "o1", error())
      assert html =~ "has-aria-invalid:border-neg"
      assert html =~ ~s(aria-invalid="true")
    end

    test "otp_input: the group is aria-invalid and the cells read it" do
      html = html_of(&t_otp/1, "123", error())
      assert html =~ ~s(role="group")
      assert html =~ ~s(aria-invalid="true")
      assert html =~ "group/otp"
      assert html =~ "group-aria-invalid/otp:border-neg"
      assert html =~ "group-aria-invalid/otp:text-neg"
      refute html_of(&t_otp/1, "123") =~ ~s(aria-invalid="true")
    end

    test "textarea and phone_input" do
      html = html_of(&t_textarea/1, "123", error())
      assert html =~ ~s(aria-invalid="true")
      assert html =~ "has-aria-invalid:border-neg"
      assert html =~ "has-aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"

      html = html_of(&t_phone/1, "+5511912345678", error())
      assert html =~ ~s(aria-invalid="true")
      assert html =~ "has-aria-invalid:border-neg"
    end

    test "checkbox and switch: the control is aria-invalid with errors, nothing without" do
      for fun <- [&t_checkbox/1, &t_switch/1] do
        assert html_of(fun, "true", error()) =~ ~s(aria-invalid="true")
        refute html_of(fun, "true") =~ "aria-invalid"
      end

      assigns = %{}

      html =
        Phoenix.LiveViewTest.rendered_to_string(~H|<.switch errors={["no"]} />|)

      assert html =~ ~s(aria-invalid="true")
    end
  end
end
