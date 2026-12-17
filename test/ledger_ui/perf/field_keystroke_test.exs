defmodule LedgerUI.Perf.FieldKeystrokeTest do
  # #96 (options 1 and 2): what a keystroke in a field bound to `field={@form[:a]}` sends again.
  # `field` changes (the value moves); the config of the pickers and the markup of the stars that
  # the grade did not touch must not go again.
  #
  # Measured before / after (bytes of the patch, one value change; then the same plus a new error):
  #
  #   rating           2365 / 2927  ->   670 / 1232 (751 once the label names the group: #113)
  #   date_picker      3488 / 4027  ->  1189 / 1728
  #   datetime_picker  9414 / 9953  ->  3033 / 3572
  #
  # #96 w2: a field of the same form that did NOT change. Every `phx-change` rebuilds the form, so
  # each field gets `field` as changed, and `id`, `name`, `errors` and what hangs from them went
  # again with it. The components now read those values through a one-entry `:for`, whose
  # variables the LiveView compares by value. Bytes of the patch, same field again / new value:
  #
  #   input            523 /  523  ->   14 / 100
  #   switch          1007 /  999  ->    2 /  82
  #   otp_input       2620 / 2670  ->    2 / 184
  #   password_input  1754 / 1754  ->    2 / 678  (`{@rest}` on the inner `input/1` turns its tracking off)
  #   phone_input     1010 / 1010  ->    2 / 172
  #   textarea         418 /  418  ->    2 /  89
  #   number_input     529 /  529  ->   14 / 156
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI
  import LedgerUI.DiffCase

  defp mk_form(v, errors \\ []), do: to_form(%{"a" => v, "b" => "keep"}, as: :f, errors: errors)

  defp t_rating(assigns), do: ~H|<.rating field={@field} label="L" interactive />|

  defp t_date(assigns),
    do: ~H|<.date_picker field={@field} label="L" locale="en" today="2024-03-10" />|

  defp t_datetime(assigns),
    do: ~H|<.datetime_picker field={@field} label="L" locale="en" today="2024-03-10" />|

  def t_input(assigns), do: ~H|<.input field={@field} label="L" />|
  def t_otp(assigns), do: ~H|<.otp_input field={@field} label="L" />|
  def t_textarea(assigns), do: ~H|<.textarea field={@field} label="L" />|
  def t_number(assigns), do: ~H|<.number_input field={@field} label="L" />|
  def t_phone(assigns), do: ~H|<.phone_input field={@field} label="L" />|
  def t_switch(assigns), do: ~H|<.switch field={@field} label="L" />|
  def t_password(assigns), do: ~H|<.password_input field={@field} label="L" />|

  # The same components with the attrs and the slots a page changes around the field.
  defp a_input(assigns) do
    ~H"""
    <.input
      field={@field}
      id={@id}
      label={@label}
      help={@help}
      disabled={@disabled}
      size={@size}
      state={@state}
      class={@class}
      required={@required}
      shortcut={@shortcut}
      mask={@mask}
      prefix={@prefix}
    >
      <:leading>{@x}</:leading>
      <:trailing><b>{@x}</b></:trailing>
      <:below>{@x}</:below>
      <:label_aside>{@x}</:label_aside>
    </.input>
    """
  end

  defp a_switch(assigns) do
    ~H"""
    <.switch
      field={@field}
      id={@id}
      description={@help}
      disabled={@disabled}
      size={@size}
      class={@class}
      wrapper_class={@wrapper_class}
    >
      {@x}
    </.switch>
    """
  end

  defp a_otp(assigns) do
    ~H"""
    <.otp_input
      field={@field}
      id={@id}
      label={@label}
      help={@help}
      disabled={@disabled}
      size={@size}
      state={@state}
      class={@class}
      length={@length}
      mask={@mask}
      loop={@loop}
    />
    """
  end

  defp a_password(assigns) do
    ~H"""
    <.password_input
      field={@field}
      id={@id}
      label={@label}
      help={@help}
      disabled={@disabled}
      size={@size}
      state={@state}
      class={@class}
      visible={@visible}
      loop={@loop}
      strength={@strength}
      show_label={@show_label}
    >
      <:below>{@x}</:below>
      <:label_aside>{@x}</:label_aside>
    </.password_input>
    """
  end

  defp a_phone(assigns) do
    ~H"""
    <.phone_input
      field={@field}
      id={@id}
      label={@label}
      help={@help}
      disabled={@disabled}
      size={@size}
      state={@state}
      class={@class}
      flags={@flags}
      clearable={@clearable}
      country={@country}
      locale={@locale}
    />
    """
  end

  defp a_textarea(assigns) do
    ~H"""
    <.textarea
      field={@field}
      id={@id}
      label={@label}
      help={@help}
      disabled={@disabled}
      size={@size}
      state={@state}
      class={@class}
      counter={@counter}
      counter_align={@counter_align}
      tokens={@tokens}
      maxlength={@maxlength}
      locale={@locale}
    >
      <:header>{@x}</:header>
      <:footer>{@x}</:footer>
    </.textarea>
    """
  end

  defp a_number(assigns) do
    ~H"""
    <.number_input
      field={@field}
      id={@id}
      label={@label}
      help={@help}
      disabled={@disabled}
      size={@size}
      class={@class}
      steppers={@steppers}
      canvas={@canvas}
      decimals={@decimals}
      locale={@locale}
    />
    """
  end

  @common %{id: nil, label: "L", help: nil, disabled: false, size: "md", state: nil, class: nil}
  defp common, do: @common

  defp size(fun, v1, v2) do
    base = %{field: mk_form(v1)[:a]}
    byte_size(patch(fun, base, field: mk_form(v2)[:a]))
  end

  test "rating: a new grade sends the stars' state, not their markup again" do
    assert size(&t_rating/1, "3", "4") <= 600
    base = %{field: mk_form("3")[:a]}
    json = patch(&t_rating/1, base, field: mk_form("4")[:a])
    refute json =~ "data-[state=on]"
    refute json =~ "viewBox"
    each_source(&t_rating/1, base, field: mk_form("5")[:a])
  end

  # #96 w2: `lu_assign_field/1` cannot leave `id`, `name` and `errors` out of `__changed__` when the
  # value did not change: a component call gets `field: true` from the engine, never the old
  # field, and a key the caller did not give is flagged by `assign/3` even with the default's
  # value. Skipping the assign (tried) left the old error class on screen when the error went away.
  # What works is to let the LiveView compare the values: the variables of a `:for` are kept per
  # entry and compared with `==` (`Phoenix.LiveView.Diff`, `process_keyed`; a `:for` without `:key`
  # tracks its single entry by index, which is the same here), so the template reads `id`, `name`,
  # `errors` and the classes that hang from them through a one-entry `:for` on the root it already
  # had (no new element: the HTML is the same). A field that goes from "with error" to "without"
  # still repaints:
  @fields [
    input: &__MODULE__.t_input/1,
    switch: &__MODULE__.t_switch/1,
    otp: &__MODULE__.t_otp/1,
    password: &__MODULE__.t_password/1,
    phone: &__MODULE__.t_phone/1,
    textarea: &__MODULE__.t_textarea/1,
    number: &__MODULE__.t_number/1
  ]

  test "an error that goes away (or comes, or changes) repaints the box" do
    for {_name, fun} <- @fields do
      with_error = %{field: mk_form("123", a: {"is invalid", []})[:a]}
      other_error = mk_form("123", a: {"is too short", []}, a: {"second", []})[:a]
      each_source(fun, with_error, field: mk_form("123")[:a])
      each_source(fun, %{field: mk_form("123")[:a]}, field: with_error.field)
      each_source(fun, with_error, field: other_error)
      each_source(fun, %{field: other_error}, field: with_error.field)
    end
  end

  # same field again (another field of the form was typed in) / a new value of this one
  @limits [
    input: {20, 110},
    switch: {10, 90},
    otp: {10, 200},
    # 700 -> 800 B (772 measured): the box and the eye button carry the `midone:` utilities
    password: {10, 800},
    phone: {10, 190},
    textarea: {10, 100},
    number: {20, 170}
  ]

  test "a field of the form that did not change sends nothing of its own" do
    for {name, fun} <- @fields do
      {same, value} = @limits[name]
      {v1, v2} = values(name)
      base = %{field: mk_form(v1)[:a]}
      with_error = %{field: mk_form(v1, a: {"is invalid", []})[:a]}

      size = byte_size(patch(fun, base, field: mk_form(v1)[:a]))
      assert size <= same, "#{name}: the same field again sent #{size} B (limit #{same})"

      again = mk_form(v1, a: {"is invalid", []})[:a]
      size = byte_size(patch(fun, with_error, field: again))
      assert size <= 50, "#{name}: the same field with the same error sent #{size} B"

      json = check(fun, base, field: mk_form(v2)[:a])
      size = byte_size(json)
      assert size <= value, "#{name}: a new value sent #{size} B (limit #{value})"
    end
  end

  test "a new value, a new id and a new name reach the page" do
    for {name, fun} <- @fields do
      {v1, v2} = values(name)
      base = %{field: mk_form(v1)[:a]}
      other = to_form(%{"a" => v1, "b" => "keep"}, as: :g)
      check(fun, base, field: mk_form(v2)[:a])
      # another form: the id and the name of the field change, the value does not
      check(fun, base, field: other[:a])
      # another field of the same form (id, name and value)
      check(fun, base, field: mk_form(v1)[:b])
      check(fun, base, field: to_form(%{"a" => v2}, as: :g, errors: [a: {"bad", []}])[:a])
    end
  end

  test "the attrs and the slots around the field still reach the page" do
    for with_error? <- [false, true] do
      errors = if with_error?, do: [a: {"is invalid", []}], else: []
      field = mk_form("123", errors)[:a]

      sources(
        with_error?,
        &a_input/1,
        Map.merge(common(), %{
          field: field,
          required: false,
          shortcut: nil,
          mask: nil,
          prefix: nil,
          x: "one"
        }),
        id: "other",
        label: "M",
        help: "Help",
        disabled: true,
        size: "lg",
        state: "success",
        class: "w-40",
        required: true,
        shortcut: "/",
        mask: "cpf_cnpj",
        prefix: "R$",
        x: "two"
      )

      sources(
        with_error?,
        &a_switch/1,
        %{
          field: mk_form("true", errors)[:a],
          id: nil,
          help: nil,
          disabled: false,
          size: "md",
          class: nil,
          wrapper_class: nil,
          x: "one"
        },
        id: "other",
        help: "Help",
        disabled: true,
        size: "lg",
        class: "w-40",
        wrapper_class: "wc",
        x: "two"
      )

      sources(
        with_error?,
        &a_otp/1,
        Map.merge(common(), %{field: field, length: 6, mask: false, loop: false}),
        [id: "other", label: "M", help: "Help", disabled: true, size: "lg", class: "w-40"] ++
          [length: 4, mask: true, loop: true] ++ [state: "success"]
      )

      sources(
        with_error?,
        &a_password/1,
        Map.merge(common(), %{
          field: field,
          visible: false,
          loop: false,
          strength: nil,
          show_label: nil,
          x: "one"
        }),
        id: "other",
        label: "M",
        help: "Help",
        disabled: true,
        size: "lg",
        state: "success",
        class: "w-40",
        visible: true,
        loop: true,
        strength: "weak",
        show_label: "Reveal",
        x: "two"
      )

      sources(
        with_error?,
        &a_phone/1,
        Map.merge(common(), %{
          field: mk_form("+5511912345678", errors)[:a],
          flags: false,
          clearable: false,
          country: "BR",
          locale: nil
        }),
        [id: "other", label: "M", help: "Help", disabled: true, size: "lg", class: "w-40"] ++
          [flags: true, clearable: true, locale: "en"] ++ [state: "success"]
      )

      sources(
        with_error?,
        &a_textarea/1,
        Map.merge(common(), %{
          field: field,
          counter: false,
          counter_align: "end",
          tokens: false,
          maxlength: nil,
          locale: nil,
          x: "one"
        }),
        [id: "other", label: "M", help: "Help", disabled: true, size: "lg", class: "w-40"] ++
          [counter: true, tokens: true, maxlength: 20, x: "two"] ++ [state: "success"]
      )

      sources(
        with_error?,
        &a_number/1,
        Map.merge(common(), %{
          field: field,
          steppers: false,
          canvas: false,
          decimals: nil,
          locale: nil
        })
        |> Map.delete(:state),
        id: "other",
        label: "M",
        help: "Help",
        disabled: true,
        size: "lg",
        class: "w-40",
        steppers: true,
        canvas: true,
        decimals: 2
      )
    end
  end

  test "the caption and the help line may come and go (the entry of the `:for` is created again)" do
    for {fun, extra} <- [
          {&a_input/1, %{required: false, shortcut: nil, mask: nil, prefix: nil, x: "one"}},
          {&a_number/1, %{steppers: false, canvas: false, decimals: nil, locale: nil}}
        ] do
      bare = Map.merge(common(), Map.merge(extra, %{field: mk_form("123")[:a], label: nil}))
      each_source(fun, bare, label: "L", help: "Help")
      each_source(fun, %{bare | label: "L"}, label: nil)
      each_source(fun, bare, field: mk_form("123", a: {"is invalid", []})[:a])
      each_source(fun, bare, field: mk_form("124")[:a])
    end
  end

  test "textarea: the counter follows the text through the `:for`" do
    base =
      Map.merge(common(), %{
        field: mk_form("123")[:a],
        counter: true,
        counter_align: "end",
        tokens: true,
        maxlength: 5,
        locale: "en",
        x: "one"
      })

    each_source(&a_textarea/1, base,
      field: mk_form("1234 {{name}} 5678")[:a],
      counter_align: "start",
      maxlength: 2
    )
  end

  # with an error on screen the help line and the state give way to it: those two change nothing
  defp sources(with_error?, fun, base, changes) do
    changes = if with_error?, do: Keyword.drop(changes, [:help, :state]), else: changes
    each_source(fun, base, changes)
  end

  defp values(:switch), do: {"true", "false"}
  defp values(:phone), do: {"+5511912345678", "+5511912345679"}
  defp values(_), do: {"123", "124"}

  test "date_picker: the name is its own attribute, the config does not go on a keystroke" do
    assert size(&t_date/1, "2024-03-05", "2024-03-06") <= 1300
    base = %{field: mk_form("2024-03-05")[:a]}
    json = patch(&t_date/1, base, field: mk_form("2024-03-06")[:a])
    refute json =~ "data-lu-config"
    check(&t_date/1, base, field: mk_form("2024-03-06")[:a])
    {_json, html} = first(&t_date/1, base)
    assert html =~ ~s(data-lu-name="f[a]")
    refute html =~ "&quot;name&quot;"
  end

  test "datetime_picker: the name is its own attribute, the config does not go on a keystroke" do
    assert size(&t_datetime/1, "2024-03-05T10:00", "2024-03-06T10:00") <= 700
    base = %{field: mk_form("2024-03-05T10:00")[:a]}
    json = patch(&t_datetime/1, base, field: mk_form("2024-03-06T10:00")[:a])
    refute json =~ "data-lu-config"
    check(&t_datetime/1, base, field: mk_form("2024-03-06T10:00")[:a])
    {_json, html} = first(&t_datetime/1, base)
    assert html =~ ~s(data-lu-name="f[a]")
    refute html =~ "&quot;name&quot;"
  end

  test "pickers: a range keeps startName and endName in the config" do
    assigns = %{}

    html =
      Phoenix.LiveViewTest.rendered_to_string(
        ~H|<.date_picker id="r" start_name="from" end_name="to" locale="en" today="2024-03-10" />|
      )

    assert html =~ "&quot;startName&quot;:&quot;from&quot;"
    assert html =~ "&quot;endName&quot;:&quot;to&quot;"
  end

  test "every source of the changed settles still ends in the page a fresh render gives" do
    base = %{field: mk_form("2024-03-05")[:a]}
    each_source(&t_date/1, base, field: mk_form("2024-03-09", a: {"x", []})[:a])
  end
end
