defmodule LedgerUI.Components.Select.Options do
  @moduledoc """
  Option shapes and form plumbing shared by `select`, `autocomplete`, `pillbox`,
  `tags_input`, `pill_select`, `segmented`, `checkbox_group` and `radio_group`.

  An option is one of

    * a string / number / atom: label and value are the same;
    * `{label, value}` (a keyword entry `[Alabama: "AL"]` is the same);
    * `{label, value, count}`;
    * a map with `:label` and `:value` (`:count`, `:hint`, `:disabled`, `:icon`,
      `:description`, `:color`, `:initials`, `:tone`; every other key goes to `data`);
    * `{group_label, [option]}`, a group.

  `normalize/1` returns a list of option maps (`%{label, value, disabled, hint, count,
  icon, description, color, initials, tone, data}`; `value` is always a string) and
  `%{group: label, options: [option]}` entries.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Form

  @known ~w(label value count hint disabled icon description color initials tone)a

  @doc """
  `[{key, option}]` for a `:key` in a `:for` over normalized options (or flattened ones): the key is
  the value (a group: its label), and a repeat of one gets its occurrence number, because the
  LiveView raises on a duplicate key.
  """
  def keyed(list) do
    {out, _} =
      Enum.map_reduce(list, %{}, fn o, seen ->
        base = if is_map_key(o, :group), do: {:group, o.group}, else: {:option, o.value}
        n = Map.get(seen, base, 0)
        {{if(n == 0, do: base, else: {base, n}), o}, Map.put(seen, base, n + 1)}
      end)

    out
  end

  @doc """
  What a row of the list needs to know about the chosen values: for an option, whether it is chosen
  (a boolean, so that picking another value touches only the rows that change state); for a group,
  the list of chosen values its options are checked against.
  """
  def row_sel(%{group: _}, selected), do: selected
  def row_sel(%{value: value}, selected), do: value in selected

  @doc """
  `[{key, option, sel}]`: `keyed/1` plus `row_sel/2`. The list is built outside the template, so
  that the `:for` reads only its own entries: a row whose entry did not change is not drawn again
  when the value picked is another one.
  """
  def rows(options, selected),
    do: Enum.map(keyed(options), fn {k, o} -> {k, o, row_sel(o, selected)} end)

  @doc """
  `[{key, option, sel, oid}]`: `rows/2` plus the `id` of each option row (`opt_id/2`), already built,
  so the `:for` of the template reads only its own entry and compares the id by value: when the id
  of the panel changes with the field, only the entries that really changed are sent. For a group,
  `oid` is the id of the panel itself (the group draws its options from it).
  """
  def rows(options, selected, pop_id) do
    Enum.map(keyed(options), fn
      {k, %{group: _} = o} -> {k, o, row_sel(o, selected), pop_id}
      {k, o} -> {k, o, row_sel(o, selected), opt_id(pop_id, o.value)}
    end)
  end

  @doc """
  True when no row needs more than the value, the label and whether it is chosen: no group, count,
  hint, tone or disabled flag. The list is then drawn by a template with fewer dynamic parts (a search
  answer of 20 options is smaller).
  """
  def plain_rows?(opts),
    do:
      Enum.all?(
        opts,
        &(!is_map_key(&1, :group) && !(&1.count || &1.hint || &1.disabled || &1.tone))
      )

  @doc "Normalizes options and groups (see the module doc)."
  def normalize(nil), do: []
  def normalize(options), do: Enum.map(options, &normalize_one/1)

  defp normalize_one({group, options}) when is_list(options),
    do: %{group: str(group), options: normalize(options)}

  defp normalize_one({label, value}), do: build(label, value, %{})
  defp normalize_one({label, value, count}), do: build(label, value, %{count: count})

  @blank %{
    label: "",
    value: "",
    disabled: false,
    hint: nil,
    count: nil,
    icon: nil,
    description: nil,
    color: nil,
    initials: nil,
    tone: nil,
    data: %{}
  }

  # One pass over the map, straight into the option: the known keys are the option's own,
  # `"label"`/`"value"` (the string spelling) are read below and everything else goes to `data`. (Not
  # `Map.take` + two `Map.drop` + `build/3` for each of the thousand options of a long list.)
  defp normalize_one(%{} = map) do
    opt =
      :maps.fold(
        fn
          :disabled, v, o -> %{o | disabled: v || false}
          k, v, o when k in @known -> Map.put(o, k, v)
          k, _v, o when k in ["label", "value"] -> o
          k, v, %{data: d} = o -> %{o | data: Map.put(d, k, v)}
        end,
        @blank,
        map
      )

    label = Map.get(map, :label) || Map.get(map, "label")
    value = Map.get(map, :value, Map.get(map, "value", label))
    %{opt | label: str(label || value), value: str(value)}
  end

  defp normalize_one(other), do: build(other, other, %{})

  defp build(label, value, extra) do
    %{
      label: str(label),
      value: str(value),
      disabled: Map.get(extra, :disabled, false) || false,
      hint: Map.get(extra, :hint),
      count: Map.get(extra, :count),
      icon: Map.get(extra, :icon),
      description: Map.get(extra, :description),
      color: Map.get(extra, :color),
      initials: Map.get(extra, :initials),
      tone: Map.get(extra, :tone),
      data: Map.get(extra, :data, %{})
    }
  end

  @doc false
  # The `id` of an option row (what `aria-activedescendant` points at): the id of the panel and a hash
  # of the value, so it is the same on every render and does not depend on the position in the list.
  def opt_id(pop_id, value),
    do: pop_id <> "-o" <> Integer.to_string(:erlang.phash2(value, 4_294_967_296), 36)

  @doc false
  # `on_search` carries the typed text, which a `%JS{}` cannot take: an event name only. Without this a
  # `%JS{}` reached the hook as the name of an event (a JSON text pushed as the event).
  def check_on_search!(%Phoenix.LiveView.JS{}) do
    raise ArgumentError,
          "`on_search` takes an event name (a string), not a %Phoenix.LiveView.JS{}: the event is pushed " <>
            "with %{\"id\" => id, \"query\" => text}, which a JS command cannot receive"
  end

  def check_on_search!(_), do: :ok

  @doc "Options without the group wrappers."
  def flatten(options) do
    Enum.flat_map(options, fn
      %{group: _, options: opts} -> opts
      opt -> [opt]
    end)
  end

  @doc "`%{style: s}` for a style or `%{}`: an empty `style={nil}` would render `style=\"\"`."
  def style_attrs(nil), do: %{}
  def style_attrs(false), do: %{}
  def style_attrs(style), do: %{style: style}

  @doc "A list of chosen values as strings: `nil`, a scalar, a list or a comma separated string."
  def values(nil), do: []
  def values(""), do: []
  def values(list) when is_list(list), do: list |> Enum.map(&str/1) |> Enum.reject(&(&1 == ""))
  def values(other), do: [str(other)]

  @doc "Like `values/1` but a binary is split on commas."
  def csv_values(value) when is_binary(value),
    do:
      value
      |> String.split(",", trim: true)
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

  def csv_values(value), do: values(value)

  @doc "To string, for option values (`nil` is the empty string)."
  def str(nil), do: ""
  def str(value) when is_binary(value), do: value
  def str(value) when is_atom(value) or is_number(value), do: to_string(value)
  def str(value), do: inspect(value)

  @doc """
  Fills `id`, `name`, `value` and `errors` from `field` and derives a stable id when none is
  given (never random: a hash of `seed`).
  """
  def resolve(assigns, prefix, seed \\ nil) do
    changed0 = assigns[:__changed__]

    assigns =
      case assigns[:field] do
        %Phoenix.HTML.FormField{} = f ->
          errors =
            if Phoenix.Component.used_input?(f),
              do: Enum.map(f.errors, &translate_error/1),
              else: []

          assigns
          |> assign(:id, assigns[:id] || f.id)
          |> assign(:name, assigns[:name] || f.name)
          |> assign(:value, if(is_nil(assigns[:value]), do: f.value, else: assigns[:value]))
          |> assign(:errors, (assigns[:errors] || []) ++ errors)
          |> settle_field(changed0)

        _ ->
          assigns
      end

    opts = if seed == nil, do: [fallback: :hash], else: [fallback: :hash, seed: seed]
    assign(assigns, :id, field_id(assigns, prefix, opts))
  end

  # `name`, `value` and `errors` filled from `field` go again only when `field` (or the attr the key
  # is also given as) changed; `field` itself is left as the caller passed it.
  defp settle_field(assigns, changed0) do
    if Map.has_key?(assigns, :field),
      do: settle(assigns, changed0, name: [:field], value: [:field], errors: [:field]),
      else: assigns
  end

  @doc "Form field for checkbox-like controls: returns `{assigns, id}`; `checked?/1` tells if it is on."
  def resolve_field(assigns) do
    case assigns.field do
      %Phoenix.HTML.FormField{} = f ->
        errors =
          if Phoenix.Component.used_input?(f),
            do: Enum.map(f.errors, &translate_error/1),
            else: []

        a =
          assigns
          |> assign(:name, assigns.name || f.name)
          |> assign(:value, if(is_nil(assigns.value), do: f.value, else: assigns.value))
          |> assign(:errors, assigns.errors ++ errors)

        {settle_field(a, Map.get(assigns, :__changed__)), assigns.id || f.id}

      _ ->
        {assigns, assigns.id}
    end
  end

  @doc false
  def checked?(%{checked: checked}) when is_boolean(checked), do: checked

  def checked?(%{value: value} = a) do
    value == true || (value != nil && value != false && to_string(value) == a.checked_value)
  end

  @doc "Translates a changeset error (`{msg, opts}`) or passes a binary through."
  def translate_error({msg, opts} = error) when is_binary(msg) and is_list(opts),
    do: LedgerUI.Components.Form.lu_translate_error(error)

  def translate_error(msg) when is_binary(msg), do: msg
  def translate_error(other), do: str(other)

  @doc "Replaces `%{query}` (or any `%{key}`) in a text."
  def interpolate(text, bindings) do
    Enum.reduce(bindings, text, fn {k, v}, acc -> String.replace(acc, "%{#{k}}", str(v)) end)
  end

  @doc "Initials of a label: first letters of the first and last word."
  def initials(label) do
    # Not a `~r`: this runs for each option of a list in render (OTP 28 imports the regex at each use).
    case label |> to_string() |> String.split([" ", "\t", "\n", "\v", "\f", "\r"], trim: true) do
      [] -> ""
      [one] -> one |> String.slice(0, 2) |> String.upcase()
      words -> (String.first(hd(words)) <> String.first(List.last(words))) |> String.upcase()
    end
  end

  @panel "rounded-[12px] border border-line bg-panel shadow-md dark:bg-popover dark:shadow-lg midone:rounded-lg midone:bg-popover midone:shadow-popover"
  @item "flex h-[34px] w-full cursor-pointer items-center gap-2.5 rounded-sm border-0 bg-transparent px-2.5 text-left text-sm text-ink-2 not-aria-selected:not-aria-disabled:hover:bg-hover/60 hover:text-ink data-hl:bg-hover data-hl:text-ink data-hl:shadow-focus-inset data-active:bg-hover data-active:shadow-focus-inset aria-selected:bg-hover aria-selected:font-medium aria-selected:text-ink aria-disabled:cursor-not-allowed aria-disabled:opacity-50 midone:rounded-sm"
  # The rows of a hook-driven listbox (`select`, `pillbox`) take @item from the panel: one rule per panel
  # instead of ~300 characters of class on every row. The tokens are spelled out because Tailwind reads
  # class names from the source; keep it equal to @item.
  @option_class "[&_[data-part=listbox-option]]:flex [&_[data-part=listbox-option]]:h-[34px] [&_[data-part=listbox-option]]:w-full [&_[data-part=listbox-option]]:cursor-pointer [&_[data-part=listbox-option]]:items-center [&_[data-part=listbox-option]]:gap-2.5 [&_[data-part=listbox-option]]:rounded-sm [&_[data-part=listbox-option]]:border-0 [&_[data-part=listbox-option]]:bg-transparent [&_[data-part=listbox-option]]:px-2.5 [&_[data-part=listbox-option]]:text-left [&_[data-part=listbox-option]]:text-sm [&_[data-part=listbox-option]]:text-ink-2 [&_[data-part=listbox-option]]:not-aria-selected:not-aria-disabled:hover:bg-hover/60 [&_[data-part=listbox-option]]:hover:text-ink [&_[data-part=listbox-option]]:data-hl:bg-hover [&_[data-part=listbox-option]]:data-hl:text-ink [&_[data-part=listbox-option]]:data-hl:shadow-focus-inset [&_[data-part=listbox-option]]:data-active:bg-hover [&_[data-part=listbox-option]]:data-active:shadow-focus-inset [&_[data-part=listbox-option]]:aria-selected:bg-hover [&_[data-part=listbox-option]]:aria-selected:font-medium [&_[data-part=listbox-option]]:aria-selected:text-ink [&_[data-part=listbox-option]]:aria-disabled:cursor-not-allowed [&_[data-part=listbox-option]]:aria-disabled:opacity-50 [&_[data-part=listbox-option]]:midone:rounded-sm"
  # `option_wrap`: the label wraps and the row grows. Spelled out for Tailwind; `h-auto!` because
  # @option_class sets `h-[34px]` with the same specificity.
  @option_wrap "[&_[data-part=listbox-option]]:h-auto! [&_[data-part=listbox-option]]:min-h-[34px] [&_[data-part=listbox-option]]:py-1.5 [&_[data-part=listbox-option-label]]:whitespace-normal [&_[data-part=listbox-option-label]]:[overflow-wrap:anywhere]"
  @right "ml-auto flex shrink-0 items-center gap-1 text-xs text-muted"
  @group_label "px-2.5 pt-2 pb-1 text-[11.5px] font-medium text-muted"
  # The caption of a group of options: caps, 10.5px, mono.
  @group_head "px-2.5 pt-2 pb-1 font-mono text-[10.5px] font-medium tracking-[.06em] text-muted uppercase"
  @sep "-mx-[5px] my-[5px] h-px bg-line"
  # The dot of an option's `tone` (8px, 10px of gap from the label); a hex colour goes in `style`.
  @dot "size-2 shrink-0 rounded-full"
  @dot_tones %{
    "neutral" => "bg-muted",
    "pos" => "bg-pos",
    "warn" => "bg-warn",
    "neg" => "bg-neg",
    "accent" => "bg-accent"
  }
  # classes of `<.icon size="sm">`, for the icons the hooks draw
  @icon_sm "inline flex-none fill-none stroke-current stroke-[1.75] [stroke-linecap:round] [stroke-linejoin:round] align-middle size-3.5"
  @more "shrink-0 font-mono text-xs text-muted"

  @doc false
  def panel_class(min_width \\ "min-w-[220px]", padding \\ "p-[5px]"),
    do: [@panel, padding, min_width]

  @doc false
  def item_class, do: @item
  @doc false
  def option_class, do: @option_class
  @doc false
  def option_wrap_class(true), do: @option_wrap
  def option_wrap_class(_), do: nil

  # The same for `autocomplete`, whose label is the span the hook marks (`data-lu-lbl`): one line with an
  # ellipsis, or wrapped with `option_wrap`.
  @doc false
  def option_wrap_class(true, :autocomplete),
    do: [
      @option_wrap,
      "[&_[data-lu-lbl]]:min-w-0 [&_[data-lu-lbl]]:flex-1 [&_[data-lu-lbl]]:whitespace-normal [&_[data-lu-lbl]]:[overflow-wrap:anywhere]"
    ]

  def option_wrap_class(_, :autocomplete),
    do: "[&_[data-lu-lbl]]:min-w-0 [&_[data-lu-lbl]]:flex-1 [&_[data-lu-lbl]]:truncate"

  @doc false
  def right_class, do: @right

  # The check of a pillbox option: a presentation `<span>` (an `<input>` inside `role=option` is
  # `nested-interactive`) drawn like the `sm` checkbox; it is "checked" while its option is `aria-selected`.
  @check_mark [
    "m-0 mt-px grid size-4 shrink-0 place-items-center rounded-[5px] border-[1.5px] transition-[background-color,border-color] duration-[120ms]",
    "border-[color-mix(in_oklab,var(--lu-line-strong),var(--lu-muted)_30%)] bg-panel",
    "in-aria-selected:border-(--c) in-aria-selected:bg-(--c)",
    "in-aria-selected:after:h-[6.5px] in-aria-selected:after:w-2.5 in-aria-selected:after:border-2 in-aria-selected:after:border-t-0 in-aria-selected:after:border-r-0 in-aria-selected:after:border-(--c-on) in-aria-selected:after:content-[''] in-aria-selected:after:[transform:rotate(-45deg)_translate(1px,-1px)]"
  ]

  # The x of a chip is 14px: the button itself is a 24px box (the icon centred in it) and the negative margin
  # gives the layout back the 14px it had, so the touch target is 24x24 (WCAG 2.5.8, and what axe measures)
  # and the look does not change.
  @remove LedgerUI.Components.Chip.remove_class() <> " size-6 -m-[5px] place-items-center"

  @doc false
  def check_mark_class, do: @check_mark

  @doc false
  def group_label_class, do: @group_label
  @doc false
  def group_head_class, do: @group_head

  # Names beyond the kit's own long names (`LedgerUI.Helpers.tone_short/1`: success, error, warning,
  # accent) that an app may use for the tone of an option.
  @tone_aliases %{
    "danger" => "neg",
    "negative" => "neg",
    "err" => "neg",
    "positive" => "pos",
    "ok" => "pos",
    "pending" => "warn",
    "info" => "accent",
    "primary" => "accent",
    "brand" => "accent",
    "acc" => "accent",
    "muted" => "neutral",
    "gray" => "neutral",
    "grey" => "neutral",
    "default" => "neutral"
  }

  @doc """
  The tone name an option `tone` stands for: `"neutral" | "pos" | "warn" | "neg" | "accent"`, a `#hex`
  colour, or `nil` for none or an unknown name. An atom or a string, case-insensitive, with the aliases
  of the kit (`success`, `error`, `warning`) and the usual ones (`danger`, `negative`, `positive`, `ok`,
  `pending`, `info`, `primary`, `brand`, `muted`, `gray`, `default`).
  """
  def tone_name(nil), do: nil

  def tone_name(tone) do
    t = tone |> str() |> String.trim()

    if hex?(t) do
      t
    else
      t = t |> String.downcase() |> LedgerUI.Helpers.tone_short()
      t = Map.get(@tone_aliases, t, t)
      if is_map_key(@dot_tones, t), do: t
    end
  end

  @doc """
  The class of the dot of an option `tone` (see `tone_name/1`; a `#hex` colour is the colour of the
  data: it goes in `dot_style/1`), or `nil` when the tone draws no dot (none, unknown, or the `t1`..`t5`
  of an avatar).
  """
  def dot_class(tone) do
    case tone_name(tone) do
      nil -> nil
      "#" <> _ -> @dot
      name -> [@dot, Map.fetch!(@dot_tones, name)]
    end
  end

  @doc false
  # The inline colour of a hex `tone` (the colour is the data's), `nil` for the others.
  def dot_style(tone) do
    case tone_name(tone) do
      "#" <> _ = hex -> "background-color:" <> hex
      _ -> nil
    end
  end

  defp hex?("#" <> h) when byte_size(h) in [3, 4, 6, 8],
    do: for(<<c <- h>>, c not in ?0..?9 and c not in ?a..?f and c not in ?A..?F, do: c) == []

  defp hex?(_), do: false

  @doc false
  def sep_class, do: @sep
  @doc false
  def remove_class, do: @remove

  @doc false
  # The utilities of the nodes a hook draws (items, chips, icons), as the JSON of `data-lu-cls`.
  # Constant, so it is encoded once at compile time.
  # The chip follows the shape of the field (`rounded` or `pill`) and its size, so the JSON is built per
  # render; the default one is encoded once at compile time.
  @js_classes %{
    right: @right,
    remove: @remove,
    more: @more,
    icon: @icon_sm,
    ck: "text-accent-content"
  }
  @js_classes_by_look (for size <- ~w(xs sm compact md lg canvas),
                           shape <- ~w(rounded pill),
                           into: %{} do
                         {{size, shape},
                          @js_classes
                          |> Map.put(
                            :chip,
                            LedgerUI.Helpers.cx(
                              LedgerUI.Components.FieldBox.chip_class(size, shape)
                            )
                          )
                          |> LedgerUI.Helpers.config_json()}
                       end)

  def js_classes(size \\ "md", shape \\ "rounded") do
    case @js_classes_by_look do
      %{{^size, ^shape} => json} ->
        json

      _ ->
        @js_classes
        |> Map.put(:chip, cx(LedgerUI.Components.FieldBox.chip_class(size, shape)))
        |> LedgerUI.Helpers.config_json()
    end
  end

  @doc "Avatar tone (`t1`..`t5`) taken from a name."
  def avatar_tone(name), do: "t#{rem(:erlang.phash2(name), 5) + 1}"

  @tones %{
    "t1" => "bg-accent-100 text-accent-800",
    "t2" => "bg-[#fde3c7] text-[#7a3d0c] dark:bg-[#3a2410] dark:text-[#f6c99a]",
    "t3" => "bg-[#e3e6fb] text-[#2b3577] dark:bg-[#1d2346] dark:text-[#b9c3f5]",
    "t4" => "bg-[#fbe0e6] text-[#7f1f33] dark:bg-[#3a1820] dark:text-[#f3b3c0]",
    "t5" => "bg-[#e2f6c6] text-[#355a0c] dark:bg-[#1f2c10] dark:text-[#c4e78f]"
  }

  attr :tone, :string, default: nil, doc: "`t1`..`t5`."
  attr :color, :string, default: nil, doc: "A CSS colour for the background (white text)."
  attr :src, :string, default: nil
  attr :initials, :string, default: nil
  attr :size, :integer, default: 24

  @doc false
  # The small round avatar of a person inside a chip or an option.
  def avatar(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assign(
        assigns,
        :cls,
        [
          "relative inline-grid size-(--s) flex-none place-items-center rounded-full text-[length:calc(var(--s)*.36)] font-semibold tracking-[-.01em]",
          if(assigns.color,
            do: "text-white",
            else: @tones[assigns.tone] || "bg-sunken text-ink-2"
          )
        ]
      )

    assigns = settle(assigns, changed0, cls: [:color, :tone])

    ~H"""
    <span
      data-part="person-avatar"
      class={@cls}
      style={"--s:#{@size}px" <> if(@color, do: ";background:#{@color}", else: "")}
    ><img
      :if={@src}
      src={@src}
      alt=""
      data-part="person-avatar-image"
      class="absolute inset-0 size-full rounded-[inherit] object-cover"
    />
    <%= if !@src do %>
      {@initials}
    <% end %></span>
    """
  end

  attr :label, :string, default: nil
  attr :label_hint, :string, default: nil
  attr :label_size, :string, default: nil

  attr :required, :boolean,
    default: false,
    doc: "The red asterisk after the label (nothing without a `label`)."

  attr :help, :string, default: nil
  attr :errors, :list, default: []
  attr :tag, :string, default: "div"
  attr :class, :any, default: nil
  attr :for, :string, default: nil
  attr :bare, :boolean, default: true, doc: "No wrapper when there is nothing to caption."
  slot :inner_block, required: true
  slot :label_aside

  @doc false
  # The caption/help/errors frame of a control (`Form.field`).
  def shell(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assign(
        assigns,
        :wrap?,
        !assigns.bare || assigns.label || assigns.help || assigns.errors != [] ||
          assigns.class != nil
      )

    assigns = settle(assigns, changed0, wrap?: [:bare, :label, :help, :errors, :class])

    # Written out (not `Form.field`): a slot handed down as an attribute loses change tracking, so a
    # control whose state the server changes (a segmented value) would render stale.
    if assigns.tag == "label", do: shell_label(assigns), else: shell_div(assigns)
  end

  # one clause per tag (a literal tag in the template, not `<.dynamic_tag>`: that sends the tag and the
  # attributes again on each new call)
  defp shell_label(assigns) do
    ~H"""
    <%= if @wrap? do %>
      <label
        class={cx(["flex min-w-0 flex-col gap-1.5", @class])}
        data-part="field"
      >
        <div
          :if={@label != nil and @label_aside != []}
          data-part="label-row"
          class="flex flex-wrap items-center justify-between gap-2.5"
        >
          <span id={@for && @for <> "-label"} class={label_class(@label_size)}>
            {@label}<span :if={@required} data-part="label-required" class="text-neg">*</span><span
              :if={@label_hint}
              data-part="label-hint"
              class="ml-auto text-[12.5px] font-normal text-muted"
            >{@label_hint}</span>
          </span>
          {render_slot(@label_aside)}
        </div>
        <span
          :if={@label != nil and @label_aside == []}
          data-part="label"
          id={@for && @for <> "-label"}
          class={label_class(@label_size)}
        >
          {@label}<span :if={@required} data-part="label-required" class="text-neg">*</span><span
            :if={@label_hint}
            data-part="label-hint"
            class="ml-auto text-[12.5px] font-normal text-muted"
          >{@label_hint}</span>
        </span>
        {render_slot(@inner_block)}
        <Form.error :for={error <- @errors}>{error}</Form.error>
        <Form.help_text :if={@errors == [] and @help != nil}>{@help}</Form.help_text>
      </label>
    <% else %>
      {render_slot(@inner_block)}
    <% end %>
    """
  end

  defp shell_div(assigns) do
    ~H"""
    <%= if @wrap? do %>
      <div
        class={cx(["flex min-w-0 flex-col gap-1.5", @class])}
        data-part="field"
      >
        <div
          :if={@label != nil and @label_aside != []}
          data-part="label-row"
          class="flex flex-wrap items-center justify-between gap-2.5"
        >
          <span id={@for && @for <> "-label"} class={label_class(@label_size)}>
            {@label}<span :if={@required} data-part="label-required" class="text-neg">*</span><span
              :if={@label_hint}
              data-part="label-hint"
              class="ml-auto text-[12.5px] font-normal text-muted"
            >{@label_hint}</span>
          </span>
          {render_slot(@label_aside)}
        </div>
        <span
          :if={@label != nil and @label_aside == []}
          data-part="label"
          id={@for && @for <> "-label"}
          class={label_class(@label_size)}
        >
          {@label}<span :if={@required} data-part="label-required" class="text-neg">*</span><span
            :if={@label_hint}
            data-part="label-hint"
            class="ml-auto text-[12.5px] font-normal text-muted"
          >{@label_hint}</span>
        </span>
        {render_slot(@inner_block)}
        <Form.error :for={error <- @errors}>{error}</Form.error>
        <Form.help_text :if={@errors == [] and @help != nil}>{@help}</Form.help_text>
      </div>
    <% else %>
      {render_slot(@inner_block)}
    <% end %>
    """
  end

  @doc false
  # `required` of the global attributes, read as the input reads it.
  def required?(rest), do: rest[:required] in [true, "true", "required", ""]

  defp label_class("canvas"),
    do: "flex items-center gap-1.5 text-[12.5px] font-medium text-ink-2 midone:text-sm"

  defp label_class(_),
    do: "flex items-center gap-1.5 text-[13px] font-medium text-ink midone:text-sm"
end

defmodule LedgerUI.Components.Select do
  @moduledoc """
  Select: the styled native `<select>` (`native`) and a searchable listbox driven by the
  `LedgerUI.Select` hook (`priv/static/ledger_ui/hooks/select.js`).

      <.select native label="Type" options={~w(Wedding Birthday Other)} />
      <.select field={@form[:plan]} options={["Pro", "Scale", "Starter"]} />
      <.select field={@form[:states]} options={@states} multiple removable clearable />
      <.select field={@form[:author]} options={@authors} on_search="search_authors" target={@myself}>
        <:option :let={author}>{author.label} · {author.data.job}</:option>
      </.select>

  Options are strings, `{label, value}` tuples, maps or `{group, options}` (see
  `LedgerUI.Components.Select.Options`).

  The listbox submits through a hidden `<select>` named like the field (`name[]` when
  `multiple`) and fires a bubbling `input` event when the choice changes, so a surrounding
  `phx-change` runs. Opening, closing, keyboard and filtering never leave the browser; a
  value sent by the server wins over the one in the browser.

  **Width:** the root is `w-[260px]` by default (`size="xs"` is `w-fit`: as wide as its content, so it sits at the end of a flex row, e.g. in the `:footer_action` of `kpi_card`, with no wrapper). In a form or a grid pass `class="w-full"` so the
  control and the panel take the whole column (like the inputs next to it):

      <.select field={@form[:status]} options={@statuses} multiple class="w-full" />

  **Search:** `search` is `"auto"` by default: the filter box is in the control for a single
  select and at the top of the panel (focused when it opens) when `multiple`, where the
  control is taken by the chips and the `+N`. `"control"`, `"panel"` and `"none"` are kept as
  given.

  **Height:** with `overflow="count"` (default) a `multiple` control has the height of an
  input of the same `size` with 0, 1 or many chips; `overflow="wrap"` grows with the chips.

  `on_search` pushes `%{"id" => id, "query" => text}` (after `debounce` ms) and
  `on_load_more` pushes `%{"id" => id, "query" => text, "offset" => n}` to `target` or the
  LiveView. Both are event names: a `%Phoenix.LiveView.JS{}` cannot receive the text, so `on_search`
  raises an `ArgumentError` for one.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Checkbox
  alias LedgerUI.Components.FieldBox
  alias LedgerUI.Components.Select.Options

  defp box_radius(_size, "pill"), do: "rounded-full"
  defp box_radius(s, _shape) when s in ["xs", "sm"], do: "rounded-[8px]"
  defp box_radius("lg", _shape), do: "rounded-[12px] midone:rounded-md"
  defp box_radius("canvas", _shape), do: "rounded-md"
  defp box_radius(_size, _shape), do: "rounded-md"

  attr :id, :string, default: nil
  attr :name, :string, default: nil
  attr :value, :any, default: nil
  attr :field, Phoenix.HTML.FormField, default: nil
  attr :label, :string, default: nil
  attr :label_hint, :string, default: nil
  attr :help, :string, default: nil
  attr :errors, :list, default: []
  attr :options, :list, default: []
  attr :prompt, :string, default: nil
  attr :placeholder, :string, default: nil
  attr :multiple, :boolean, default: false
  attr :disabled, :boolean, default: false
  attr :native, :boolean, default: false
  attr :variant, :string, default: "outline", values: ~w(outline filled)

  attr :size, :string,
    default: "md",
    values: ~w(xs sm compact md lg canvas),
    doc:
      "Box height: `xs` 28px with 8px corners, a compact control (a card footer) whose root is as wide as its content (`w-fit`, no 260px), `sm` 32px with 9px corners (the filter trigger), `compact` 38px (the portal filters), `md` 36px (default), `lg` 40px with 12px corners, `canvas` 36px and the canvas' label (12.5px, 500, `ink-2`)."

  attr :shape, :string, default: "rounded", values: ~w(rounded pill)
  attr :inline, :boolean, default: false
  attr :icon, :string, default: nil, doc: "An icon before the text."
  attr :removable, :boolean, default: false
  attr :clearable, :boolean, default: false
  attr :clear_label, :string, default: nil
  attr :remove_label, :string, default: nil
  attr :create, :boolean, default: false
  attr :create_label, :string, default: nil
  attr :create_hint, :string, default: nil
  attr :persist, :boolean, default: true
  attr :restore_on_backspace, :boolean, default: false
  attr :max, :integer, default: nil
  attr :overflow, :string, default: "count", values: ~w(count wrap)
  attr :footer, :boolean, default: false
  attr :footer_count, :string, default: nil
  attr :footer_hint, :string, default: nil
  attr :more_label, :string, default: nil
  attr :no_results, :string, default: nil

  attr :no_match, :string,
    default: nil,
    doc:
      "The empty row while a text is typed: `%{what}` (the `label`, lowercase) and `%{q}` (the text). " <>
        "Not used when `no_results` is given."

  attr :search, :any,
    default: "auto",
    values: ["auto", "control", "panel", "none", :auto, true, false],
    doc:
      "Where the filter box is: `\"auto\"` is `panel` when `multiple` and `control` otherwise. " <>
        "`:auto` puts it at the top of the panel (focused when it opens) only with more than 8 options; " <>
        "`true` always at the top of the panel; `false` none."

  attr :search_placeholder, :string, default: nil

  attr :panel_min_width, :string,
    default: nil,
    doc:
      "Minimum width of the list (e.g. `\"420px\"`); by default it is as wide as the field (at least 220px). " <>
        "It never goes past the window."

  attr :panel_class, :any, default: nil

  attr :on_search, :string,
    default: nil,
    doc: "An event name (a `%JS{}` raises: the event carries the text typed)."

  attr :debounce, :integer, default: 300

  attr :cache, :boolean,
    default: true,
    doc:
      "With `on_search`, the browser keeps the last 20 answers (per text) while the field is mounted: " <>
        "a text already searched shows its answer at once and is still sent to the server, which wins " <>
        "when it replies. `cache={false}` sends every text without showing earlier answers " <>
        "(for results that change all the time)."

  attr :target, :any, default: nil

  attr :on_load_more, :string,
    default: nil,
    doc: "An event name (a `%JS{}` raises: the event carries the text and the offset)."

  attr :has_more, :boolean, default: false
  attr :loading_label, :string, default: nil
  attr :open, :boolean, default: false, doc: "Renders the list open (static previews)."
  attr :class, :any, default: nil

  attr :remote, :map,
    default: nil,
    doc:
      "`@remote.name` of `LedgerUI.Remote.attach/3`: fills `options`, `selected_options`, `on_search`, " <>
        "`on_load_more`, `has_more` and `debounce` (the search is handled by the helper)."

  attr :rest, :global, include: ~w(form autocomplete required)

  attr :truncate, :boolean,
    default: true,
    doc:
      "`false`: the chosen text of a single select wraps instead of ending in an ellipsis, and the box grows with it (at least the height of `size`)."

  attr :option_wrap, :boolean,
    default: false,
    doc:
      "`true`: the long label of each option of the list wraps onto more lines and the row grows (at least 34px) instead of ending in an ellipsis. No effect on `native`. Not the same as `truncate`, which is about the chosen value in the field."

  slot :below
  slot :item
  slot :label_aside

  slot :option,
    doc:
      "The content of a row. A single select (without `:item`) also draws the chosen value with it (a leading dot, an icon...)."

  slot :suffix

  # `wrap` grows with the chips (min height, vertical padding); `count` is one line, so its
  # height is fixed and equals the one of an input of the same size.
  @pbox_sizes %{
    "xs" => "min-h-7 py-[3px]",
    "sm" => "min-h-8 py-[3px]",
    "compact" => "min-h-[38px] py-[5px]",
    "md" => "min-h-9 py-[5px]",
    "lg" => "min-h-10 py-[5px]",
    "canvas" => "min-h-9 py-[5px]"
  }
  @wrap_sizes %{
    "xs" => "h-auto! min-h-7 py-[3px]",
    "sm" => "h-auto! min-h-8 py-[3px]",
    "compact" => "h-auto! min-h-[38px] py-[5px]",
    "md" => "h-auto! min-h-9 py-[5px]",
    "lg" => "h-auto! min-h-10 py-[5px]",
    "canvas" => "h-auto! min-h-9 py-[5px]"
  }
  @pbox_fixed %{
    "xs" => "h-7 py-0",
    "sm" => "h-8 py-0",
    "compact" => "h-[38px] py-0",
    "md" => "h-9 py-0",
    "lg" => "h-10 py-0",
    "canvas" => "h-9 py-0"
  }

  # The panel of the select: up to 8 rows (282px) and then it scrolls (the hook limits the height to the
  # room left; never `h-` or `min-h-`), it enters in 120ms from the edge of the field (`data-side`, set by
  # the hook) and without transition under `prefers-reduced-motion`.
  @panel_motion "max-h-[282px] overflow-auto " <>
                  LedgerUI.Components.Modal.Support.open_class() <>
                  " motion-reduce:transition-none"

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def select(%{native: true} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns,
        clear_label: "common.clear",
        remove_label: "common.remove",
        create_label: "select.add",
        footer_count: "select.footer_count",
        footer_hint: "select.footer_hint",
        more_label: "select.more",
        no_results: "select.no_results",
        search_placeholder: "common.search_ellipsis",
        loading_label: "pillbox.loading"
      )

    assigns = Options.resolve(assigns, "select")
    options = Options.normalize(assigns.options)
    selected = Options.values(assigns.value)

    assigns =
      assigns
      |> assign(:opts, options)
      |> assign(:selected, selected)
      |> assign(:rows, native_rows(options, selected))
      |> assign(:grouped?, Enum.any?(options, &is_map_key(&1, :group)))
      |> assign(
        :box_class,
        [
          FieldBox.classes(
            if(assigns.variant == "filled", do: "filled", else: "outlined"),
            assigns.size,
            assigns.shape,
            nil,
            assigns.disabled,
            display: if(assigns.inline, do: "inline-flex", else: "flex"),
            invalid: :within
          ),
          assigns.class
        ]
      )
      |> assign(:select_name, assigns.name && assigns.multiple && assigns.name <> "[]")
      |> assign(:required, Options.required?(assigns.rest))
      |> assign(
        :select_class,
        [
          FieldBox.control_class(),
          "text-ellipsis",
          if(assigns.disabled, do: "cursor-not-allowed text-muted", else: "cursor-pointer")
        ]
      )

    assigns =
      settle(assigns, changed0,
        id: [:field, :name, :label],
        name: [:field],
        value: [:field],
        errors: [:field],
        opts: [:options],
        selected: [:value],
        rows: [:opts, :selected, :id],
        grouped?: [:opts],
        box_class: [:variant, :size, :shape, :disabled, :inline, :class],
        select_name: [:name, :multiple],
        required: [:rest],
        select_class: [:disabled]
      )

    ~H"""
    <Options.shell
      tag="div"
      label={@label}
      label_hint={@label_hint}
      label_size={@size == "canvas" && "canvas"}
      required={@required}
      help={@help}
      errors={@errors}
      for={@id}
      bare={true}
    >
      <:label_aside :if={@label_aside != []}>{render_slot(@label_aside)}</:label_aside>
      <span data-part="select" class={@box_class}>
        <.icon
          :if={@icon}
          name={@icon}
          size={if(@size == "sm", do: "md", else: "base")}
          class={if(@size == "sm", do: "text-muted", else: "text-ink")}
        />
        <select
          id={@id}
          data-part="select-native"
          class={@select_class}
          name={@select_name || @name}
          multiple={@multiple}
          disabled={@disabled}
          aria-invalid={@errors != [] && "true"}
          {@rest}
        >
          <option :if={@prompt && !@multiple} value="">{@prompt}</option>
          <%!-- Plain `<option>`/`<optgroup>` tags, never a component per option: a single-root
               component is a root in the diff and the client gives each one a new `data-phx-id`
               when the row of a stream is rendered again, so morphdom swaps the options and the
               choice is lost (#302). --%>
          <%= if @grouped? do %>
            <%= for {k, o, sel} <- @rows do %>
              <%= case o do %>
                <% %{group: group, rows: group_rows} -> %>
                  <optgroup label={group}>
                    <option
                      :for={{gk, go, gsel} <- group_rows}
                      :key={gk}
                      value={go.value}
                      selected={gsel}
                      disabled={go.disabled}
                    >
                      {go.label}
                    </option>
                  </optgroup>
                <% _ -> %>
                  <option value={o.value} selected={sel} disabled={o.disabled}>
                    {o.label}
                  </option>
              <% end %>
            <% end %>
          <% else %>
            <option
              :for={{k, o, sel} <- @rows}
              :key={k}
              value={o.value}
              selected={sel}
              disabled={o.disabled}
            >
              {o.label}
            </option>
          <% end %>
        </select>
        {render_slot(@suffix)}
        <.icon
          :if={!@multiple}
          name="chevron-down"
          size="md"
          class={if(@size == "sm", do: "text-muted", else: "text-ink")}
        />
      </span>
      {render_slot(@below)}
    </Options.shell>
    """
  end

  def select(assigns) do
    assigns = LedgerUI.Remote.apply(assigns)

    # The empty row of a search names the field (`label`): "No status matching “x”". A caller's own
    # `no_results` wins over it, so no default text is filled then.
    no_match =
      cond do
        assigns.no_results != nil -> []
        assigns.label -> [no_match: "select.no_match"]
        true -> [no_match: "select.no_match_any"]
      end

    assigns =
      I18n.texts(assigns, no_match)

    assigns =
      I18n.texts(assigns,
        clear_label: "common.clear",
        remove_label: "common.remove",
        create_label: "select.add",
        footer_count: "select.footer_count",
        footer_hint: "select.footer_hint",
        more_label: "select.more",
        no_results: "select.no_results",
        search_placeholder: "common.search_ellipsis",
        loading_label: "pillbox.loading"
      )

    assigns = assign(assigns, :uses_label, true)
    select_listbox(assigns)
  end

  # `Options.rows/2` for the native select; the entry of a group carries the rows of its own options
  # (`%{group: label, rows: rows}`), so the template computes nothing.
  defp native_rows(options, selected) do
    options
    |> Enum.flat_map(&unnest/1)
    |> Options.rows(selected)
    |> Enum.map(fn
      {k, %{group: group, options: group_options}, sel} ->
        {k, %{group: group, rows: Options.rows(group_options, sel)}, sel}

      row ->
        row
    end)
  end

  # HTML has no `<optgroup>` inside an `<optgroup>` (the browser closes the outer one), so a group
  # inside a group becomes the next group. The options after it go back under the outer label.
  defp unnest(%{group: group, options: options}) do
    options
    |> Enum.chunk_by(&is_map_key(&1, :group))
    |> Enum.flat_map(fn
      [%{group: _} | _] = groups -> Enum.flat_map(groups, &unnest/1)
      leaves -> [%{group: group, options: leaves}]
    end)
    |> case do
      [%{group: ^group} | _] = groups -> groups
      groups -> [%{group: group, options: []} | groups]
    end
  end

  defp unnest(option), do: [option]

  @doc false
  # The listbox shared by `select/1` and `LedgerUI.Components.Pillbox.pillbox/1`.
  def select_listbox(assigns) do
    changed0 = assigns.__changed__
    assigns = Options.resolve(assigns, "select")
    Options.check_on_search!(assigns.on_search)

    _ =
      event_attr(assigns.on_load_more, "on_load_more",
        js: false,
        carries: ~s(%{"id", "query", "offset"})
      )

    pillbox? = Map.get(assigns, :pillbox, false)
    multiple? = assigns.multiple
    opts = Options.normalize(assigns.options)
    flat = Options.flatten(opts)
    selected = Options.values(assigns.value)
    selected = if multiple?, do: selected, else: Enum.take(selected, 1)

    known =
      Map.new(
        flat ++ Options.flatten(Options.normalize(Map.get(assigns, :selected_options, []))),
        &{&1.value, &1}
      )

    chosen =
      Enum.map(selected, fn v ->
        Map.get(known, v) || %{(Options.normalize([v]) |> hd()) | value: v}
      end)

    search =
      cond do
        pillbox? -> if assigns.search == "none", do: "none", else: "panel"
        assigns.search == :auto -> if length(flat) > 8, do: "panel", else: "none"
        assigns.search == true -> "panel"
        assigns.search == false -> "none"
        assigns.search == "auto" -> if multiple?, do: "panel", else: "control"
        true -> assigns.search
      end

    name =
      assigns.name &&
        if(multiple? && !String.ends_with?(assigns.name, "[]"),
          do: assigns.name <> "[]",
          else: assigns.name
        )

    one_line? =
      (multiple? || pillbox?) && Map.get(assigns, :overflow, "count") in ["count", "one"]

    chips? = multiple? || pillbox?

    assigns =
      assigns
      |> assign(:opts, opts)
      |> assign(:selected, selected)
      |> assign(:rows, Options.rows(opts, selected, assigns.id <> "-pop"))
      |> assign(:plain?, assigns.option == [] and !pillbox? and Options.plain_rows?(opts))
      |> assign(:chosen, chosen)
      |> assign(:required, Options.required?(assigns.rest))
      |> assign(:rest, if(pillbox?, do: assigns.rest, else: Map.delete(assigns.rest, :required)))
      |> assign(:search_mode, search)
      |> assign(:pillbox?, pillbox?)
      |> assign(:chips?, chips?)
      |> assign(:one_line?, one_line?)
      |> assign(:field_name, name)
      |> assign(:readonly, Map.get(assigns, :readonly, false))
      |> assign(:chevron, Map.get(assigns, :chevron, true))
      |> assign(:single_label, chosen |> List.first() |> then(&(&1 && &1.label)))
      |> assign(:value_tone, chosen |> List.first() |> then(&(&1 && &1.tone)))
      |> assign(:truncate?, Map.get(assigns, :truncate, true))
      |> assign(:rich?, assigns.item == [] and assigns.option != [] and !chips?)
      |> assign(
        :box_class,
        if chips? do
          [
            [
              "flex items-center gap-1.5 border border-line-strong bg-panel transition-[border-color,box-shadow] duration-150 focus-within:border-focus-ring focus-within:shadow-[0_0_0_3px_var(--lu-focus)] midone:not-focus-within:shadow-xs midone:focus-within:shadow-[0_0_0_3px_var(--lu-focus-ring)]",
              box_radius(assigns.size, assigns.shape),
              if(assigns.shape == "pill", do: "px-2.5", else: "px-2")
            ],
            if(one_line?, do: @pbox_fixed[assigns.size], else: @pbox_sizes[assigns.size]),
            if(one_line?, do: "flex-nowrap overflow-hidden", else: "flex-wrap")
          ]
        else
          [
            FieldBox.classes(
              if(assigns.variant == "filled", do: "filled", else: "outlined"),
              assigns.size,
              assigns.shape,
              nil,
              assigns.disabled,
              invalid: :self
            ),
            !assigns.disabled && "cursor-pointer",
            !Map.get(assigns, :truncate, true) && @wrap_sizes[assigns.size]
          ]
        end
      )
      |> assign(:empty_q, empty_q(Map.get(assigns, :no_match), assigns.label))
      |> assign(
        :pop_style,
        assigns.panel_min_width && "min-width:min(#{assigns.panel_min_width},calc(100vw - 16px))"
      )
      |> assign(:total, length(flat))
      |> assign(:pop_id, assigns.id <> "-pop")
      |> assign(:list_id, assigns.id <> "-pop-list")
      |> assign(:cls_json, Options.js_classes(assigns.size, assigns.shape))
      |> assign(:chip_class, FieldBox.chip_class(assigns.size, assigns.shape))
      |> assign(:option_class, Options.option_class())
      |> assign(
        :option_wrap_class,
        Options.option_wrap_class(Map.get(assigns, :option_wrap, false))
      )
      |> assign(:panel_motion, @panel_motion)
      |> assign(:value_json, value_json(chosen))
      |> assign(:control_class, FieldBox.control_class())
      |> assign(:check_color, Checkbox.color_vars("primary"))
      |> assign(:check_class, Options.check_mark_class())

    # `readonly`, `chevron`, `overflow`, `pillbox` and `selected_options` are read with `Map.get`:
    # only the pillbox has some of them.
    own = fn key -> if Map.has_key?(assigns, key), do: [key], else: [] end

    assigns =
      settle(assigns, changed0,
        id: [:field, :name, :label],
        name: [:field],
        value: [:field],
        errors: [:field],
        opts: [:options],
        selected: [:value, :multiple],
        rows: [:opts, :selected, :id],
        chosen: [:selected, :options] ++ own.(:selected_options),
        required: [:rest],
        rest: [:rest],
        search_mode: [:search, :multiple, :options] ++ own.(:pillbox),
        pillbox?: own.(:pillbox),
        plain?: [:option, :opts, :pillbox?],
        chips?: [:multiple, :pillbox?],
        one_line?: [:multiple, :pillbox?] ++ own.(:overflow),
        field_name: [:name, :multiple],
        readonly: own.(:readonly),
        chevron: own.(:chevron),
        single_label: [:chosen],
        value_tone: [:chosen],
        truncate?: own.(:truncate),
        rich?: [:item, :option, :chips?],
        box_class:
          [
            :chips?,
            :size,
            :shape,
            :one_line?,
            :variant,
            :disabled
          ] ++ own.(:truncate),
        empty_q: [:label, :no_results] ++ own.(:no_match),
        pop_style: [:panel_min_width],
        total: [:options],
        pop_id: [:id],
        list_id: [:id],
        cls_json: [:size, :shape],
        chip_class: [:size, :shape],
        option_class: [],
        option_wrap_class: own.(:option_wrap),
        panel_motion: [],
        value_json: [:chosen],
        control_class: [],
        check_color: [],
        check_class: []
      )

    ~H"""
    <Options.shell
      :for={{id, pop_id, list_id} <- [{@id, @pop_id, @list_id}]}
      tag="div"
      label={@label}
      label_size={@size == "canvas" && "canvas"}
      required={@required}
      help={@help}
      errors={@errors}
      for={id}
      bare={true}
    >
      <div
        id={id}
        data-part="select"
        class={[if(@size == "xs", do: "w-fit", else: "w-[260px]"), @class]}
        phx-hook="LedgerUI.Select"
        data-lu-cls={@cls_json}
        data-lu-value={@value_json}
        data-lu-multiple={@multiple && ""}
        data-lu-search={@search_mode != "control" && @search_mode}
        data-lu-overflow={@multiple && @overflow == "wrap" && "wrap"}
        data-lu-removable={@removable && ""}
        data-lu-remove-label={I18n.non_default(@remove_label, "common.remove")}
        data-lu-placeholder={@placeholder}
        data-lu-max={@max}
        data-lu-create={@create && ""}
        data-lu-create-label={@create && @create_label}
        data-lu-create-hint={@create && @create_hint}
        data-lu-persist={!@persist && "false"}
        data-lu-restore={@restore_on_backspace && ""}
        data-lu-on-search={@on_search}
        data-lu-debounce={@on_search && @debounce != 300 && @debounce}
        data-lu-cache={@on_search && !@cache && "false"}
        data-lu-target={@target && to_string(@target)}
        data-lu-on-load-more={@has_more && @on_load_more}
        data-lu-more-label={I18n.non_default(@more_label, "select.more")}
        data-lu-no-results={I18n.non_default(@no_results, "select.no_results")}
        data-lu-empty-q={@empty_q}
        data-lu-footer-count={@footer && @footer_count}
        data-lu-footer-hint={@footer && @footer_hint}
        data-lu-readonly={@readonly && ""}
        data-lu-pillbox={@pillbox? && ""}
        data-lu-disabled={@disabled && ""}
        {@rest}
      >
        <span
          class={["w-full", @box_class]}
          tabindex={if @disabled || @readonly, do: nil, else: "0"}
          role="combobox"
          aria-haspopup="listbox"
          aria-expanded={to_string(@open)}
          aria-controls={pop_id}
          aria-labelledby={@label && id <> "-label"}
          aria-invalid={@errors != [] && "true"}
          aria-required={@required && !@pillbox? && "true"}
          data-part="select-control"
          data-one={@one_line? && @chips?}
          phx-mounted={JS.ignore_attributes(["aria-expanded"])}
        >
          <.icon
            :if={@icon && !@chips?}
            name={@icon}
            size={if(@size == "sm", do: "md", else: "base")}
            class={if(@size == "sm", do: "text-muted", else: "text-ink")}
          />
          <%= if @chips? do %>
            <span
              :for={c <- @chosen}
              data-part="select-chip"
              class={@chip_class}
              data-lu-value={c.value}
            >
              <Options.avatar
                :if={@pillbox? && (c.color || c.initials)}
                tone={c.tone || Options.avatar_tone(c.label)}
                color={c.color}
                initials={c.initials || Options.initials(c.label)}
                size={22}
              />
              {if @item != [], do: render_slot(@item, c), else: c.label}
              <button
                :if={@removable && !@readonly && !@disabled}
                type="button"
                data-part="select-chip-remove"
                class={Options.remove_class()}
                data-lu-remove={c.value}
                aria-label={"#{@remove_label} #{c.label}"}
              >
                <.icon name="x" size="sm" />
              </button>
            </span>
            <span
              :if={@chosen == [] && @placeholder}
              data-part="select-value"
              data-ph
              class="min-w-0 flex-1 truncate text-sm text-muted"
            >{@placeholder}</span>
          <% else %>
            <span
              :if={@chosen != [] && @item == [] && !@rich? && Options.dot_class(@value_tone)}
              data-part="select-value-dot"
              class={Options.dot_class(@value_tone)}
              style={Options.dot_style(@value_tone)}
              aria-hidden="true"
            ></span>
            <span
              data-part="select-value"
              data-ph={@chosen == [] && ""}
              data-lu-rich={@rich? && ""}
              class={value_class(@truncate?)}
            >
              <%= cond do %>
                <% @chosen != [] && @item != [] -> %>
                  {render_slot(@item, hd(@chosen))}
                <% @chosen != [] && @rich? -> %>
                  {render_slot(@option, hd(@chosen))}
                <% @chosen != [] -> %>
                  {@single_label}
                <% true -> %>
                  {@placeholder}
              <% end %>
            </span>
          <% end %>
          <input
            :if={@search_mode == "control" && !@disabled}
            type="text"
            data-part="select-search"
            class={[@control_class, "text-ink placeholder:text-muted data-sel:placeholder:text-ink"]}
            data-lu-q
            hidden
            autocomplete="off"
            placeholder={@placeholder}
            aria-label={@label || @placeholder}
            role="combobox"
            aria-haspopup="listbox"
            aria-autocomplete="list"
            aria-controls={list_id}
            aria-expanded={to_string(@open)}
          />
          <button
            :if={@clearable && @chosen != [] && !@readonly && !@disabled}
            type="button"
            data-part="select-clear"
            class={[
              "inline-grid cursor-pointer border-0 bg-transparent p-0 text-muted relative before:absolute before:-inset-[5px] before:content-['']",
              @chips? && "ml-auto"
            ]}
            data-lu-clear
            aria-label={@clear_label}
            title={@clear_label}
          >
            <.icon name="x" size="sm" />
          </button>
          <.icon
            :if={!@readonly && @chevron}
            name="chevron-down"
            size={if(@chips?, do: "sm", else: "md")}
            class={[
              "text-muted",
              @chips? && "ml-auto [[data-lu-clear]:not([hidden])~&]:ml-0"
            ]}
          />
        </span>
        <div
          id={pop_id}
          data-part="select-panel"
          class={[
            Options.panel_class(),
            @panel_motion,
            "mt-1.5",
            @option_class,
            @option_wrap_class,
            @panel_class
          ]}
          {Options.style_attrs(@pop_style)}
          hidden={!@open}
          phx-mounted={JS.ignore_attributes(["hidden", "style", "data-side"])}
        >
          <div
            :if={@search_mode == "panel"}
            data-part="select-panel-search"
            class={[
              FieldBox.classes("outlined", "sm", "rounded", nil, false),
              "sticky top-0 z-10 mb-[5px]"
            ]}
          >
            <.icon name="search" size="md" class="text-ink" />
            <input
              type="text"
              data-part="select-search"
              class={@control_class}
              data-lu-q
              autocomplete="off"
              placeholder={@search_placeholder}
              aria-label={@search_placeholder}
              role="combobox"
              aria-haspopup="listbox"
              aria-autocomplete="list"
              aria-controls={list_id}
              aria-expanded={to_string(@open)}
            />
          </div>
          <div
            id={list_id}
            role="listbox"
            aria-multiselectable={@multiple && "true"}
            aria-owns={@create && pop_id <> "-create"}
            data-lu-list
            phx-no-format
          >
            <%= if @plain? do %><button
              :for={{k, o, sel, oid} <- @rows}
              :key={k}
              type="button"
              role="option"
              id={oid}
              data-part="listbox-option"
              data-lu-value={o.value}
              aria-selected={to_string(sel)}
            >
      
      
      
        <span data-part="listbox-option-label" class="min-w-0 flex-1 truncate">{o.label}</span>
      
      <span :if={sel} data-part="listbox-option-right" class={Options.right_class()}>
        <.icon name="check" size="sm" class="text-accent-content" />
      </span>
    </button><% else %><.option_row
              :for={{k, o, sel, oid} <- @rows}
              :key={k}
              o={o}
              sel={sel}
              oid={oid}
              option={@option}
              multiple={@multiple}
              pillbox={@pillbox?}
              check_color={@check_color}
              check_class={@check_class}
            /><% end %>
          </div>
          <div
            data-part="select-empty"
            class={Options.group_label_class()}
            data-lu-empty
            hidden
          >
            {Options.interpolate(@no_results, query: "")}
          </div>
          <button
            :if={@create}
            type="button"
            role="option"
            id={pop_id <> "-create"}
            data-part="listbox-option"
            data-lu-create-row
            hidden
          >{@create_label}</button>
          <div
            :if={@has_more && @on_load_more}
            data-part="select-loading"
            class={Options.group_label_class()}
            data-lu-loading
          >
            {@loading_label}
          </div>
          <div
            :if={@multiple && @footer}
            data-part="select-footer"
            class={Options.group_label_class()}
            data-lu-footer
          >
            <span data-lu-footer-count>
              {Options.interpolate(@footer_count, count: length(@selected), total: @total)}
            </span>
            <span class="float-right">{@footer_hint}</span>
          </div>
        </div>
        <select
          :if={@field_name}
          name={@field_name}
          multiple={@multiple}
          disabled={@disabled}
          hidden
          aria-hidden="true"
          tabindex="-1"
        >
          <option :if={@multiple} value="" selected></option>
          <option :for={c <- @chosen} value={c.value} selected>{c.label}</option>
        </select>
      </div>
    </Options.shell>
    """
  end

  # The text of the empty row while something is typed, with the name of the field in it and `%{q}` for
  # the hook to fill; `nil` (no attribute) when the caller gave `no_results` or it is a pillbox.
  defp empty_q(nil, _label), do: nil
  defp empty_q(text, label), do: Options.interpolate(text, what: String.downcase(label || ""))

  # What the server drew as chosen, as `data-lu-value` on the root: the hook compares it with the one of
  # the last patch to tell a value the server changed from one it only drew again, and reads the chosen
  # (value and label) from it, never from nodes it has edited itself.
  defp value_json(chosen),
    do: config_json(Enum.map(chosen, &%{value: &1.value, label: &1.label}))

  attr :id, :string, default: nil

  attr :options, :list,
    required: true,
    doc:
      "Options as in `select/1`; a `{label, [options]}` group is set apart by a divider (its label is drawn when not empty)."

  attr :value, :any,
    default: nil,
    doc: "The chosen value (or list of values): its row is bold with a check."

  attr :label, :string, default: nil, doc: "Accessible name of the list."
  attr :class, :any, default: nil, doc: "Layout classes of the panel (`w-[280px]`)."
  slot :option, doc: "Content of a row (receives the normalized option)."

  @doc """
  A static list of choices (the open panel of a select, without the trigger): the chosen row is
  bold with a check, a `disabled` option is dimmed and a `hint` goes at the right.

      <.listbox value="pro" class="w-[280px]" options={[
        {"Pro", "pro"}, "Scale", "Starter",
        {"", [%{label: "Enterprise", hint: "Soon", disabled: true}]}]} />
  """
  def listbox(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:opts, Options.normalize(assigns.options))
      |> assign(:selected, Options.values(assigns.value))
      |> assign(:item_class, Options.item_class())

    assigns = settle(assigns, changed0, opts: [:options], selected: [:value], item_class: [])

    ~H"""
    <div
      id={@id}
      data-part="listbox"
      role="listbox"
      aria-label={@label}
      class={[Options.panel_class(), @class]}
    >
      <.static_rows
        :for={{o, i} <- Enum.with_index(@opts)}
        o={o}
        i={i}
        selected={@selected}
        item_class={@item_class}
        option={@option}
      />
    </div>
    """
  end

  defp value_class(false), do: "min-w-0 flex-1 text-sm leading-5 text-ink data-ph:text-muted"
  defp value_class(_), do: "min-w-0 flex-1 truncate text-sm text-ink data-ph:text-muted"

  defp static_rows(%{o: %{group: group, options: options}} = assigns) do
    assigns = assign(assigns, group: group, options: options)

    ~H"""
    <div :if={@i > 0} data-part="listbox-separator" role="separator" class={Options.sep_class()}>
    </div>
    <div
      :if={@group != ""}
      data-part="listbox-group"
      class={Options.group_head_class()}
      role="presentation"
    >
      {@group}
    </div>
    <.static_rows
      :for={{o, j} <- Enum.with_index(@options)}
      o={o}
      i={j}
      selected={@selected}
      item_class={@item_class}
      option={@option}
    />
    """
  end

  defp static_rows(assigns) do
    assigns = assign(assigns, :sel?, assigns.o.value in assigns.selected)

    ~H"""
    <div
      data-part="listbox-option"
      role="option"
      class={@item_class}
      aria-selected={to_string(@sel?)}
      aria-disabled={@o.disabled && "true"}
    >
      <span
        :if={@option == [] && Options.dot_class(@o.tone)}
        data-part="listbox-option-dot"
        class={Options.dot_class(@o.tone)}
        style={Options.dot_style(@o.tone)}
        aria-hidden="true"
      ></span>
      <%= if @option != [] do %>
        {render_slot(@option, @o)}
      <% else %>
        {@o.label}
      <% end %>
      <span
        :if={@o.count || @o.hint || @sel?}
        data-part="listbox-option-right"
        class={[Options.right_class(), @o.count && "font-mono"]}
      >
        {@o.count || @o.hint}<.icon :if={@sel?} name="check" size="sm" class="text-accent-content" />
      </span>
    </div>
    """
  end

  defp option_row(%{o: %{group: group, options: options}} = assigns) do
    assigns = assign(assigns, group: group, options: options)

    ~H"""
    <div data-part="listbox-group" class={Options.group_head_class()} role="presentation">
      {@group}
    </div>
    <.option_row
      :for={{k, o, sel, oid} <- Options.rows(@options, @sel, @oid)}
      :key={k}
      o={o}
      sel={sel}
      oid={oid}
      option={@option}
      multiple={@multiple}
      pillbox={@pillbox}
      check_color={@check_color}
      check_class={@check_class}
    />
    """
  end

  defp option_row(assigns) do
    ~H"""
    <button
      type="button"
      role="option"
      id={@oid}
      data-part="listbox-option"
      data-lu-value={@o.value}
      data-lu-label={(@option != [] || (@pillbox && @o.description)) && @o.label}
      {if @pillbox && @o.description && @option == [], do: [class: "h-auto! min-h-[34px] py-1.5"], else: []}
      aria-selected={to_string(@sel)}
      aria-disabled={@o.disabled && "true"}
    >
      <span
        :if={@pillbox && @multiple}
        data-part="listbox-option-check"
        class={["inline-flex", @check_color]}
        aria-hidden="true"
      >
        <span class={["pointer-events-none", @check_class]}></span>
      </span>
      <Options.avatar
        :if={@pillbox && (@o.color || @o.initials)}
        tone={@o.tone || Options.avatar_tone(@o.label)}
        color={@o.color}
        initials={@o.initials || Options.initials(@o.label)}
        size={24}
      />
      <span
        :if={@option == [] && !@pillbox && Options.dot_class(@o.tone)}
        data-part="listbox-option-dot"
        class={Options.dot_class(@o.tone)}
        style={Options.dot_style(@o.tone)}
        aria-hidden="true"
      ></span>
      <%= cond do %>
        <% @option != [] -> %>
          {render_slot(@option, @o)}
        <% @pillbox && @o.description -> %>
          <span data-part="listbox-option-text" class="flex min-w-0 flex-col items-start">
            <span>{@o.label}</span>
            <span data-part="listbox-option-description" class="text-xs text-muted">
              {@o.description}
            </span>
          </span>
        <% true -> %>
          <span data-part="listbox-option-label" class="min-w-0 flex-1 truncate">
            {@o.label}
          </span>
      <% end %>
      <span
        :if={@o.count || @o.hint || (@sel && !@pillbox)}
        data-part="listbox-option-right"
        class={[Options.right_class(), @o.count && "font-mono"]}
      >
        {@o.count || @o.hint}<.icon
          :if={@sel && !@pillbox}
          name="check"
          size="sm"
          class="text-accent-content"
        />
      </span>
    </button>
    """
  end
end
