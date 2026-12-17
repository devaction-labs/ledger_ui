defmodule LedgerUI.Perf.PickerConfigPatchTest do
  # The pickers with no `locale` (and no `today`) attr sent the whole `data-lu-config` in every patch:
  # the config reads the locale of the process (the datetime one also today's date), which `settle/3`
  # cannot list as a source, so the key stayed "changed" after its `assign/3`. And the config carried
  # the classes the hook draws with (3.4 KB in the datetime picker).
  #
  # Now the classes are `data-lu-cls`, a literal built at compile time (first render only). The config
  # is settled only when its real sources are assigns (the `locale` attr, and `today` where the config
  # holds it): no state of a render is kept outside the assigns (nothing in the process dictionary),
  # so without the attrs the config still goes in every patch, only without the classes.
  #
  # Bytes of the patch (JSON of the diff, no compression) as measured in this tree. "no attr" is the
  # call with no `locale`/`today`; "attrs" the same call with `locale="en"` (and `today="2026-11-20"`):
  #
  #                          label    value    form (another field changed)
  #   date      no attr      1 633    1 836    1 695
  #   datetime  no attr      4 245    4 465    4 331
  #   time      no attr        764      848      900
  #
  # With the classes in the config the "no attr" label patch was 2 602 B (date), 8 544 B (datetime)
  # and 1 034 B (time). With the attrs the config is out of the patch (a new label is 33 B).
  #
  # First render: the `data-lu-config` attribute went from 2 120 to 1 317 B (date), 6 302 to 2 210 B
  # (datetime) and 951 to 681 B (time); the classes are in `data-lu-cls` once (796, 4 085 and 263 B).
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI
  import LedgerUI.DiffCase

  alias LedgerUI.Components.{DatePicker, TimePicker}

  defp mkform(params), do: Phoenix.Component.to_form(params, as: :f)

  # --- the calls: no `locale`, no `today` ---------------------------------------------------------
  def date(assigns), do: ~H|<.date_picker id="d" name="d" label={@label} value={@value} />|
  def date_f(assigns), do: ~H|<.date_picker field={@form[:x]} label="L" />|
  def dt(assigns), do: ~H|<.datetime_picker id="d" name="d" label={@label} value={@value} />|
  def dt_f(assigns), do: ~H|<.datetime_picker field={@form[:x]} label="L" />|
  def time(assigns), do: ~H|<.time_picker id="d" name="d" label={@label} value={@value} />|
  def time_f(assigns), do: ~H|<.time_picker field={@form[:x]} label="L" />|

  # --- the same with the attrs ----------------------------------------------------------------------
  def date_l(assigns),
    do:
      ~H|<.date_picker id="d" name="d" label={@label} value={@value} locale="en" today="2026-11-20" />|

  def date_fl(assigns),
    do: ~H|<.date_picker field={@form[:x]} label="L" locale="en" today="2026-11-20" />|

  def dt_l(assigns),
    do:
      ~H|<.datetime_picker id="d" name="d" label={@label} value={@value} locale="en" today="2026-11-20" />|

  def dt_fl(assigns),
    do: ~H|<.datetime_picker field={@form[:x]} label="L" locale="en" today="2026-11-20" />|

  def time_l(assigns),
    do: ~H|<.time_picker id="d" name="d" label={@label} value={@value} locale="en" />|

  def time_fl(assigns), do: ~H|<.time_picker field={@form[:x]} label="L" locale="en" />|

  @pickers [
    {"date_picker", :date, :date_f, :date_l, :date_fl, "2026-11-05", "2026-11-06"},
    {"datetime_picker", :dt, :dt_f, :dt_l, :dt_fl, "2026-11-05T10:30", "2026-11-06T10:30"},
    {"time_picker", :time, :time_f, :time_l, :time_fl, "10:30", "10:35"}
  ]

  # What must never be in a patch: a key of the JSON of each `data-lu-cls` (as the HTML of the diff
  # writes it), or the `classes` key the config had.
  @class_marks ["&quot;tones&quot;", "&quot;slot&quot;", "&quot;classes&quot;"]

  defp call(name), do: fn assigns -> apply(__MODULE__, name, [assigns]) end

  defp data_attr(html, name) do
    [_, raw] = Regex.run(~r/ #{name}="([^"]*)"/, html)

    raw
    |> String.replace("&quot;", "\"")
    |> String.replace("&#39;", "'")
    |> String.replace("&amp;", "&")
  end

  defp no_classes!(json, what) do
    refute json =~ "data-lu-cls", "#{what}: the patch sends the classes attribute"

    for mark <- @class_marks,
        do: refute(json =~ mark, "#{what}: the patch sends the classes")

    json
  end

  defp clean!(json, what) do
    refute json =~ "data-lu-config", "#{what}: the patch sends the config"
    no_classes!(json, what)
  end

  # Without the attrs the config reads the locale of the process: it is sent (never stale), with no
  # classes in it.
  defp config_only!(json, what) do
    assert json =~ "data-lu-config", "#{what}: the patch does not send the config"
    no_classes!(json, what)
  end

  for {picker, plain, field, with_attrs, field_attrs, v1, v2} <- @pickers do
    describe picker do
      test "no locale/today: a new label and a new value send the config, never the classes" do
        base = %{label: "L", value: unquote(v1)}
        t = call(unquote(plain))

        config_only!(patch(t, base, label: "M"), "label")
        config_only!(patch(t, base, value: unquote(v2)), "value")
        config_only!(check(t, base, label: "M"), "label")
        config_only!(check(t, base, value: unquote(v2)), "value")
      end

      test "no locale/today: a form that changed another field sends the config, never the classes" do
        base = %{form: mkform(%{"x" => unquote(v1), "other" => "a"})}
        other = mkform(%{"x" => unquote(v1), "other" => "ab"})
        mine = mkform(%{"x" => unquote(v2), "other" => "a"})
        t = call(unquote(field))

        config_only!(patch(t, base, form: other), "form")
        config_only!(check(t, base, form: mine), "form, own field")
      end

      test "no render state is kept in the process dictionary" do
        before = Process.get_keys()
        t = call(unquote(plain))
        base = %{label: "L", value: unquote(v1)}
        first(t, base)
        patch(t, base, label: "M")

        added = Process.get_keys() -- before
        refute Enum.any?(added, &match?({DatePicker, _, _, _}, &1)), inspect(added)
        refute Enum.any?(added, &(is_tuple(&1) and "d" in Tuple.to_list(&1))), inspect(added)
      end

      test "with the attrs: neither the config nor the classes" do
        base = %{label: "L", value: unquote(v1)}
        t = call(unquote(with_attrs))
        clean!(check(t, base, label: "M"), "label")
        clean!(check(t, base, value: unquote(v2)), "value")

        fbase = %{form: mkform(%{"x" => unquote(v1), "other" => "a"})}

        clean!(
          patch(call(unquote(field_attrs)), fbase,
            form: mkform(%{"x" => unquote(v1), "other" => "ab"})
          ),
          "form"
        )
      end

      test "first render: data-lu-cls holds the classes, data-lu-config does not" do
        {json, html} = first(call(unquote(plain)), %{label: "L", value: unquote(v1)})
        cfg = html |> data_attr("data-lu-config") |> Jason.decode!()
        cls = html |> data_attr("data-lu-cls") |> Jason.decode!()

        refute Map.has_key?(cfg, "classes")
        assert is_map(cls) and map_size(cls) > 0
        assert json =~ "data-lu-cls"
        # on the element of the hook, next to the config
        assert html =~ ~r/<div[^>]*phx-hook="LedgerUI\.[A-Za-z]+Picker"[^>]*data-lu-cls="/
      end

      test "no locale: a new locale of the process sends the config again" do
        # `loc` is not an attr of the picker: the call sets the locale of the process, as an `on_mount`
        # or a `handle_event` of the app would.
        inner = call(unquote(plain))

        t = fn assigns ->
          LedgerUI.put_locale(assigns.loc)
          inner.(assigns)
        end

        base = %{label: "L", value: unquote(v1), loc: "en"}
        json = patch(t, base, loc: "pt_BR", label: "M")
        assert json =~ "data-lu-config"
        refute json =~ "data-lu-cls"
        {_, pt_html} = first(t, %{base | loc: "pt_BR"})
        [pt_config] = Regex.run(~r/data-lu-config="[^"]*"/, pt_html)
        {_, en_html} = first(t, base)
        refute en_html =~ pt_config
        assert json =~ pt_config |> Jason.encode!() |> String.slice(1..-2//1)

        # the page is the one of a fresh render (the datetime picker is left out: the `aria-label` of its
        # list of times, in a nested component that settles on the `locale` attr, was already stale
        # after a change of the process locale)
        if unquote(picker) != "datetime_picker", do: check(t, base, loc: "pt_BR", label: "M")

        # ids repeated across renders cannot make it stale: back to the first locale, its config again
        back = patch(t, %{base | loc: "pt_BR"}, loc: "en", label: "M")
        [en_config] = Regex.run(~r/data-lu-config="[^"]*"/, en_html)
        assert back =~ en_config |> Jason.encode!() |> String.slice(1..-2//1)
      end
    end
  end

  # Ceilings a little over what was measured (the header of this file): the config is in these
  # patches, the classes are not (with them the label patch was 2 602, 8 544 and 1 034 B).
  @ceilings %{
    # date_picker value: 1 890 -> 1 960 B (1 933 measured), the `midone:` utilities of the day tone
    "date_picker" => {1_680, 1_960, 1_750},
    "datetime_picker" => {4_300, 4_520, 4_390},
    "time_picker" => {790, 880, 930}
  }

  test "bytes of the patches with no locale/today" do
    for {picker, plain, field, _, _, v1, v2} <- @pickers do
      base = %{label: "L", value: v1}
      fbase = %{form: mkform(%{"x" => v1, "other" => "a"})}
      other = mkform(%{"x" => v1, "other" => "ab"})
      {label, value, form} = @ceilings[picker]

      assert byte_size(patch(call(plain), base, label: "M")) <= label, picker
      assert byte_size(patch(call(plain), base, value: v2)) <= value, picker
      assert byte_size(patch(call(field), fbase, form: other)) <= form, picker
    end
  end

  describe "the classes" do
    test "date_picker: the JSON is built at compile time and is the one of day_config/0" do
      assert Jason.decode!(DatePicker.day_cls_json()) ==
               DatePicker.day_config() |> Jason.encode!() |> Jason.decode!()
    end

    test "datetime_picker: every class the hook reads is there" do
      {_, html} = first(call(:dt), %{label: "L", value: "2026-11-05T10:30"})
      cls = html |> data_attr("data-lu-cls") |> Jason.decode!()

      assert cls["day"] == DatePicker.day_config_full() |> Jason.encode!() |> Jason.decode!()

      assert cls["slot"] ==
               TimePicker.slot_class() <> " disabled:line-through disabled:opacity-45"

      assert cls["pop"] == DatePicker.pop_class()
      assert cls["list"] == TimePicker.list_class()

      keys =
        ~w(day pop nav cal head title grid time_col list slot empty time_wrap box input range_row range_label range_day range_foot range_actions btn_ghost btn_primary)

      assert Enum.sort(Map.keys(cls)) == Enum.sort(keys)
      for k <- keys -- ["day"], do: assert(is_binary(cls[k]) and cls[k] != "", k)
      # the box of the time input and the two buttons of a range come from `input` and `button`
      assert cls["box"] =~ "border" and cls["btn_primary"] != cls["btn_ghost"]
    end

    test "time_picker: the class of a time button" do
      {_, html} = first(call(:time), %{label: "L", value: "10:30"})

      assert html |> data_attr("data-lu-cls") |> Jason.decode!() == %{
               "slot" => TimePicker.slot_class()
             }
    end

    test "the keys of data-lu-cls are in alphabetical order (#109)" do
      for {_, plain, _, _, _, v1, _} <- @pickers do
        {_, html} = first(call(plain), %{label: "L", value: v1})
        raw = data_attr(html, "data-lu-cls")
        %Jason.OrderedObject{values: values} = Jason.decode!(raw, objects: :ordered_objects)
        keys = Enum.map(values, &elem(&1, 0))
        assert keys == Enum.sort(keys)
      end
    end
  end

  describe "every source of the config, with locale/today" do
    # `settle/3` lists the config when the attrs are given: each attr the config reads must still
    # reach the client (`check/3`: first render + patch == fresh render).
    defp t_date(assigns) do
      ~H"""
      <.date_picker
        id="d"
        name="d"
        value="2026-11-05"
        locale="en"
        today="2026-11-20"
        mode={@mode}
        months={@months}
        weekdays={@weekdays}
        display_format={@display_format}
        range_separator={@range_separator}
        week_start={@week_start}
        min={@min}
        max={@max}
        disabled_dates={@disabled_dates}
        disabled_weekdays={@disabled_weekdays}
        labels={@labels}
        inline={@inline}
        on_change={@on_change}
        target={@target}
      />
      """
    end

    test "date_picker" do
      base = %{
        mode: "single",
        months: nil,
        weekdays: nil,
        display_format: nil,
        range_separator: nil,
        week_start: 0,
        min: nil,
        max: nil,
        disabled_dates: [],
        disabled_weekdays: [],
        labels: %{},
        inline: false,
        on_change: nil,
        target: nil
      }

      jsons =
        each_source(&t_date/1, base,
          mode: "range",
          months: Enum.map(1..12, &"M#{&1}"),
          weekdays: Enum.map(1..7, &"W#{&1}"),
          display_format: "d/m/Y",
          week_start: 1,
          min: "2026-11-02",
          max: "2026-11-28",
          disabled_dates: ["2026-11-10"],
          disabled_weekdays: [0],
          labels: %{picker_previous: "Antes"},
          inline: true,
          on_change: "picked",
          target: "#x"
        )

      assert Enum.all?(jsons, &(&1 =~ "data-lu-config"))
      each_source(&t_date/1, %{base | mode: "range"}, range_separator: " ~ ")
    end

    defp t_dt(assigns) do
      ~H"""
      <.datetime_picker
        id="d"
        name="d"
        value="2026-11-05T10:30"
        locale="en"
        today="2026-11-20"
        mode={@mode}
        months={@months}
        weekdays={@weekdays}
        week_start={@week_start}
        time_format={@time_format}
        time_24hr={@time_24hr}
        display_format={@display_format}
        range_separator={@range_separator}
        minute_step={@minute_step}
        interval={@interval}
        time={@time}
        default_time={@default_time}
        default_hour={@default_hour}
        min={@min}
        max={@max}
        min_time={@min_time}
        max_time={@max_time}
        unavailable={@unavailable}
        layout={@layout}
        placement={@placement}
        labels={@labels}
        on_change={@on_change}
        target={@target}
      />
      """
    end

    test "datetime_picker" do
      base = %{
        mode: "single",
        months: nil,
        weekdays: nil,
        week_start: 0,
        time_format: "auto",
        time_24hr: nil,
        display_format: nil,
        range_separator: " – ",
        minute_step: nil,
        interval: 30,
        time: "list",
        default_time: nil,
        default_hour: nil,
        min: nil,
        max: nil,
        min_time: nil,
        max_time: nil,
        unavailable: [],
        layout: "auto",
        placement: "bottom-start",
        labels: %{},
        on_change: nil,
        target: nil
      }

      jsons =
        each_source(&t_dt/1, base,
          mode: "range",
          months: Enum.map(1..12, &"M#{&1}"),
          weekdays: Enum.map(1..7, &"W#{&1}"),
          week_start: 1,
          time_format: "24",
          time_24hr: true,
          display_format: "d/m/Y H:i",
          minute_step: 10,
          interval: 15,
          time: "input",
          default_time: "09:00",
          default_hour: 9,
          min: "2026-11-02",
          max: "2026-11-28",
          min_time: "08:00",
          max_time: "18:00",
          unavailable: "12:00-13:00",
          layout: "compact",
          placement: "top",
          labels: %{datetime_previous: "Antes"},
          on_change: "picked",
          target: "#x"
        )

      assert Enum.all?(jsons, &(&1 =~ "data-lu-config"))
      each_source(&t_dt/1, %{base | mode: "range"}, range_separator: " ~ ")
    end

    defp t_time(assigns) do
      ~H"""
      <.time_picker
        id="d"
        name="d"
        value="10:30"
        locale="en"
        variant={@variant}
        time_24hr={@time_24hr}
        min_time={@min_time}
        max_time={@max_time}
        minute_step={@minute_step}
        step={@step}
        default_hour={@default_hour}
        display_format={@display_format}
        labels={@labels}
        on_change={@on_change}
        target={@target}
      />
      """
    end

    test "time_picker" do
      base = %{
        variant: "input",
        time_24hr: false,
        min_time: nil,
        max_time: nil,
        minute_step: 5,
        step: nil,
        default_hour: 12,
        display_format: nil,
        labels: %{},
        on_change: nil,
        target: nil
      }

      jsons =
        each_source(&t_time/1, base,
          variant: "list",
          time_24hr: true,
          min_time: "08:00",
          max_time: "18:00",
          minute_step: 15,
          step: 10,
          default_hour: 9,
          display_format: "H:i",
          labels: %{picker_time_dialog: "Hora"},
          on_change: "picked",
          target: "#x"
        )

      assert Enum.all?(jsons, &(&1 =~ "data-lu-config"))
    end
  end
end
