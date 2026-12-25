defmodule LedgerUI.Components.Input do
  @moduledoc """
  Single-line text field styled only with Tailwind utilities: `outlined`, `filled` or `plain`,
  `rounded` or `pill`, three sizes, icon, prefix and suffix, states, masks.

      <.input field={@form[:name]} label="Nome" />
      <.input field={@form[:total]} align="right" label="Total" prefix="R$" suffix="BRL" />
      <.input field={@form[:email]} type="email" variant="filled" size="lg" state="success" help="E-mail verificado" />
      <.input field={@form[:q]} shape="pill" layout="inline" label="Buscar" label_hint="opcional" />

  `field={@form[:name]}` fills `id`, `name`, `value` and `errors`. With errors the help line shows
  the messages and the box turns red.

  To insert a text at the cursor from a button, see `LedgerUI.JS.insert_at_cursor/1`.

  ## Masks

  `mask` formats what is typed (hook `LedgerUI.InputMask`, which needs a stable `id`; it comes
  from `field`):

      <.input name="doc" mask="cpf_cnpj" label="CPF ou CNPJ" mask_submit="raw" />
      <.input name="amount" mask="numeral" mask_options={%{thousands: "lakh"}} />
      <.input name="code" mask="blocks" mask_options={%{blocks: [3, 2, 3], delimiter: "-", uppercase: true}} />

  | mask | options |
  |---|---|
  | `blocks` | `blocks`, `delimiter`, `delimiters`, `prefix`, `uppercase`, `lowercase`, `numeric` |
  | `credit_card` | `delimiter` |
  | `date` | `pattern` (`~w(d m Y)`), `delimiter` |
  | `time` | `pattern` (`~w(h m s)`), `delimiter` |
  | `phone` | `blocks`, `delimiter` |
  | `cpf_cnpj` | none |
  | `numeral` | `thousands`, `decimals`, `delimiter`, `decimal_mark`, `positive`, `prefix` |

  The input submits the masked text; `mask_submit="raw"` submits the unmasked value through a
  hidden input that carries the field's name.

  ## Slots

  `prefix` and `suffix` are text addons (`R$`, `%`, `.com.br`) separated by a divider. The slots
  `:leading` and `:trailing` hold a control inside the box (a button, a `kbd`, a clear icon).
  `:label_aside` goes at the right of the caption and `:below` between the box and the help line.

  ## Shortcut

  `shortcut` draws a `kbd` at the end of the field and focuses the field when the key is pressed
  anywhere on the page (the search of a list):

      <.input type="search" name="q" placeholder="Buscar" shortcut="/" />

  The value is a combination as in `hotkey/1` (`"/"`, `"Mod+k"`); modifiers must match exactly, so
  `"/"` does not fire with Ctrl, Meta or Alt. The press is ignored while the focus is in another
  `input`, `select`, `textarea` or `contenteditable` element, and Esc inside the field takes the
  focus out. The field gets `aria-keyshortcuts` and the `kbd` is `aria-hidden`. With several
  fields with `shortcut` on one page, only the first visible one (in document order) answers.
  The hook (`LedgerUI.SearchShortcut`) sits on the box, so it does not clash with `mask`'s hook;
  it needs an `id` (it comes from `field`, or is derived from `name`). Without `shortcut` the
  markup is unchanged.

  Inside an `input_group` use `variant="plain"`: the group draws the shared border.
  """
  use LedgerUI.Component

  import LedgerUI.Components.Typography, only: [kbd: 1]

  alias LedgerUI.Components.FieldBox
  alias LedgerUI.Components.Form

  @types ~w(text email password number search tel url date time datetime-local month week color file hidden)

  # height, horizontal padding (right, left), radius
  @sizes %{
    "sm" => {"h-8", "px-2.5", "pr-2.5", "rounded-[8px]"},
    "md" => {"h-9", "px-3", "pr-3", "rounded-md"},
    "compact" => {"h-[38px]", "px-3", "pr-3", "rounded-md"},
    "lg" => {"h-10", "px-3", "pr-3", "rounded-[12px]"},
    "canvas" => {"h-9", "px-3", "pr-3", "rounded-md"}
  }

  @variants ~w(outlined filled plain)

  @base "flex min-w-0 items-center gap-2 border transition-[border-color,box-shadow] duration-150"

  @doc false
  # The class list of the box. Every axis picks ONE utility per CSS property here.
  # `invalid?`: the error look comes from the `aria-invalid="true"` of the control inside (static
  # `has-aria-invalid:` variants, see `FieldBox.classes/6`), not from `state == "error"`.
  def box_classes(
        variant,
        size,
        shape,
        state,
        disabled,
        focus_ring \\ "default",
        invalid? \\ false
      ) do
    {h, px, pr, r} = @sizes[size]
    plain? = variant == "plain"
    state = if invalid? && state == "error", do: nil, else: state

    [
      @base,
      h,
      if(shape == "pill",
        do: "rounded-full px-4",
        else: [r, if(plain?, do: [pr, "pl-0.5"], else: px)]
      ),
      colors(variant, state, disabled),
      focus(variant, state, focus_ring),
      disabled && "cursor-not-allowed [&_input]:cursor-not-allowed",
      invalid? && FieldBox.invalid_classes(:within, variant, state),
      FieldBox.midone_classes(variant, size, shape, state, if(invalid?, do: :within))
    ]
  end

  defp colors(variant, state, disabled) do
    bg =
      cond do
        variant == "plain" -> "bg-transparent"
        variant == "filled" or disabled -> "bg-sunken"
        true -> "bg-panel"
      end

    border =
      cond do
        state == "error" ->
          "border-neg"

        state == "success" ->
          "border-pos"

        variant == "outlined" ->
          "border-line-strong not-focus-within:hover:border-[color-mix(in_oklab,var(--lu-line-strong)_60%,var(--lu-muted))]"

        true ->
          "border-transparent"
      end

    [bg, border, if(disabled, do: "text-muted", else: "text-ink")]
  end

  defp focus("plain", _state, _ring), do: "focus-within:shadow-none"

  defp focus("outlined", nil, "accent"),
    do: "focus-within:border-accent-500 focus-within:shadow-[0_0_0_3px_var(--lu-focus)]"

  defp focus(variant, state, _ring) do
    ring =
      if state == "error",
        do: "focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]",
        else: "focus-within:shadow-[0_0_0_3px_var(--lu-focus)]"

    [ring, (variant == "outlined" and state == nil) && "focus-within:border-focus-ring"]
  end

  attr :field, Phoenix.HTML.FormField,
    default: nil,
    doc: "A form field: fills id/name/value/errors."

  attr :id, :string, default: nil
  attr :name, :string, default: nil
  attr :value, :any, default: nil
  attr :type, :string, default: "text", values: @types
  attr :variant, :string, default: "outlined", values: @variants

  attr :size, :string,
    default: "md",
    values: Map.keys(@sizes),
    doc:
      "`sm` 32px (8px corners, 16px muted icon, the filters), `md` 36px (10px corners, default), `compact` 38px with 13px text, `lg` 40px (12px corners) and `canvas` 36px (the canvas' `.lu-input`; its label is the canvas' too: 12.5px, 500, `ink-2`). Focus: `focus-ring` border and a 3px `focus` halo; error: `neg` border and a 3px `neg-soft` halo."

  attr :shape, :string, default: "rounded", values: ~w(rounded pill)
  attr :align, :string, default: "left", values: ~w(left right)
  attr :state, :string, default: nil, values: [nil, "", "success", "error"]
  attr :label, :string, default: nil
  attr :label_class, :any, default: nil

  attr :label_size, :string,
    default: nil,
    values: [nil, "", "default", "canvas"],
    doc:
      "`canvas`: the label in 12.5px, weight 500, `ink-2`. Default: `canvas` when `size=\"canvas\"`, else the 13px `ink` label."

  attr :hint, :string, default: nil, doc: "Text at the right of the label (alias: `label_hint`)."
  attr :label_hint, :string, default: nil

  attr :hint_align, :string,
    default: "end",
    values: ~w(end inline),
    doc: "`inline`: the hint goes muted right after the label, not at the right (default `end`)."

  attr :optional, :boolean, default: false, doc: "Adds \"(opcional)\" to the label."
  attr :required, :boolean, default: false
  attr :layout, :string, default: "stacked", values: ~w(stacked inline)
  attr :help, :string, default: nil
  attr :errors, :list, default: []
  attr :disabled, :boolean, default: false
  attr :options, :list, default: [], doc: "Suggestions, rendered as the input's `<datalist>`."
  attr :icon, :string, default: nil, doc: "Icon name at the left of the text."

  attr :icon_tone, :string,
    default: "ink",
    values: ~w(ink muted),
    doc:
      "`muted`: the icon is 16px in the muted color (`ink`, the default, is 18px). `size=\"sm\"` is always `muted`."

  attr :focus_ring, :string,
    default: "default",
    values: ~w(default accent),
    doc:
      "`accent`: focus shows a 3px `--lu-focus` halo and the accent border instead of the neutral ring."

  attr :prefix, :string, default: nil, doc: "Text addon before the input (`R$`)."
  attr :suffix, :string, default: nil, doc: "Text addon after the input (`BRL`)."

  attr :mask, :string,
    default: nil,
    values: [nil, "", "blocks", "credit_card", "date", "time", "phone", "numeral", "cpf_cnpj"]

  attr :mask_options, :map, default: %{}
  attr :mask_submit, :string, default: "formatted", values: ~w(formatted raw)
  attr :clear_on_submit, :boolean, default: false

  attr :shortcut, :string,
    default: nil,
    doc: "A key that focuses the field (`\"/\"`); draws a `kbd` at the end. See \"Shortcut\"."

  attr :wrapper_class, :any,
    default: nil,
    doc: "Classes of the field wrapper (caption, box, help)."

  attr :class, :any, default: nil, doc: "Classes of the box."

  attr :rest, :global,
    include:
      ~w(accept autocomplete autofocus form list max maxlength min minlength multiple pattern placeholder readonly step inputmode size)

  slot :below
  slot :label_aside
  slot :leading, doc: "A control at the start of the box, after the icon."
  slot :trailing, doc: "A control at the end of the box (a button, a `kbd`)."

  @doc "Renders a text-like `<input>`, with its caption, help and errors when given."
  def input(%{type: "hidden"} = assigns) do
    assigns = Form.lu_assign_field(assigns)

    ~H"""
    <input
      type="hidden"
      id={@id}
      name={@name}
      value={Phoenix.HTML.Form.normalize_value("hidden", @value)}
      {@rest}
    />
    """
  end

  def input(assigns) do
    changed0 = assigns.__changed__
    assigns = Form.lu_assign_field(assigns)
    errors = assigns.errors
    rest = assigns.rest
    masked? = assigns.mask not in [nil, ""]
    raw? = masked? and assigns.mask_submit == "raw"
    hook? = masked? or assigns.clear_on_submit
    shortcut? = assigns.shortcut not in [nil, ""]

    # A hook needs a stable DOM id: derive it from the name when none was given.
    assigns =
      if (hook? or shortcut?) and assigns.id in [nil, ""] and is_binary(assigns.name) do
        assign(assigns, :id, "lu-in-" <> String.replace(assigns.name, ~r/[^A-Za-z0-9_-]+/, "-"))
      else
        assigns
      end

    has_msg? =
      assigns.label != nil or assigns.help != nil or errors != [] or assigns.below != [] or
        assigns.label_aside != []

    state =
      if errors != [],
        do: "error",
        else: if(assigns.state in [nil, ""], do: nil, else: assigns.state)

    # The box does not read the errors: it paints the error from the `aria-invalid` of the control inside
    # (`state="success"` is the only state left in the class list).
    box_state = if assigns.state == "success", do: "success"

    input_attrs =
      rest
      |> maybe_put(:inputmode, assigns.mask == "cpf_cnpj" && "numeric")
      |> maybe_put(:list, assigns.options != [] && assigns.id && assigns.id <> "-list")
      |> maybe_put(:"aria-invalid", if(state == "error", do: "true"))
      |> maybe_put(:"aria-keyshortcuts", shortcut? && assigns.shortcut)

    assigns =
      assigns
      |> assign(:box_class, [
        box_classes(
          assigns.variant,
          assigns.size,
          assigns.shape,
          box_state,
          assigns.disabled,
          assigns.focus_ring,
          true
        ),
        assigns.class
      ])
      |> assign(:input_class, [
        "h-full min-w-0 flex-1 appearance-none border-0 bg-transparent p-0 outline-0 placeholder:text-muted",
        if(assigns.size == "compact", do: "text-[13px]", else: "text-sm"),
        assigns.size == "sm" && "midone:text-xs",
        assigns.size == "lg" && "midone:text-base",
        assigns.align == "right" && "text-right tabular-nums",
        # masked dots as in the canvas (18px, 3px apart); the placeholder and the revealed text stay 14px
        assigns.type == "password" &&
          "[&[type=password]:not(:placeholder-shown)]:text-[18px] [&[type=password]:not(:placeholder-shown)]:tracking-[3px]"
      ])
      |> assign(:eff_icon_tone, if(assigns.size == "sm", do: "muted", else: assigns.icon_tone))
      |> assign(:input_attrs, input_attrs)
      |> assign(:value_attr, Phoenix.HTML.Form.normalize_value(assigns.type, assigns.value))
      |> assign(:has_msg, has_msg?)
      |> assign(:eff_state, state)
      |> assign(:raw, raw?)
      |> assign(:hook, hook?)
      |> assign(:shortcut_on, shortcut? and assigns.id not in [nil, ""])
      |> assign(
        :required,
        assigns.required == true or rest[:required] in [true, "true", "required", ""]
      )
      |> assign(:mask_json, if(masked?, do: config_json(assigns.mask_options)))
      |> assign(:as, if(assigns.label, do: "label", else: "div"))
      |> assign(
        :label_size,
        if(assigns.label_size in [nil, ""],
          do: if(assigns.size == "canvas", do: "canvas"),
          else: assigns.label_size
        )
      )
      |> assign(:debounce, Map.take(rest, [:"phx-debounce", :"phx-throttle"]))

    # One keystroke must not send the classes of the box again (`field` is the only thing that changes
    # then, and `errors` and `state` hang from it: they stay, and so do the classes that read them).
    assigns =
      settle(assigns, changed0,
        field: [],
        name: [:field],
        value: [:field],
        errors: [:field],
        id: [:field, :name, :mask, :clear_on_submit, :shortcut],
        eff_state: [:errors, :state],
        box_class: [:variant, :size, :shape, :state, :disabled, :focus_ring, :class],
        input_class: [:align, :type, :size],
        eff_icon_tone: [:icon_tone, :size],
        input_attrs: [:rest, :mask, :options, :id, :eff_state, :shortcut],
        value_attr: [:type, :value],
        has_msg: [:label, :help, :errors, :below, :label_aside],
        raw: [:mask, :mask_submit],
        hook: [:mask, :clear_on_submit],
        shortcut_on: [:shortcut, :id],
        required: [:required, :rest],
        mask_json: [:mask, :mask_options],
        as: [:label],
        label_size: [:label_size, :size],
        debounce: [:rest]
      )

    # `field` arrives as changed on every `phx-change` of the form, whichever field was typed in, and
    # the component never sees the old one: `id`, `name`, `errors` and what is derived from them stay
    # in `__changed__`. The one-entry `:for` hands them to the template as variables, which the
    # LiveView keeps per entry and compares by value: what is equal is not sent again. It sits on
    # the root the template already had, so the HTML is the same.
    ~H"""
    <Form.field
      :for={
        {id, name, errors, state, box_class, input_attrs, value_attr, shortcut_on, required,
         label_size} <- [
          {@id, @name, @errors, @eff_state, @box_class, @input_attrs, @value_attr, @shortcut_on,
           @required, @label_size}
        ]
      }
      :if={@has_msg}
      as={@as}
      label={@label}
      label_class={@label_class}
      label_size={label_size}
      label_hint={@hint || @label_hint}
      hint_align={@hint_align}
      optional={@optional}
      help={@help}
      errors={errors}
      state={state}
      layout={@layout}
      required={required}
      class={@wrapper_class}
    >
      <:label_aside :if={@label_aside != []}>{render_slot(@label_aside)}</:label_aside>
      <:below :if={@below != []}>{render_slot(@below)}</:below>
      <.box
        box_class={box_class}
        clear_on_submit={@clear_on_submit}
        debounce={@debounce}
        disabled={@disabled}
        hook={@hook}
        icon={@icon}
        icon_tone={@eff_icon_tone}
        id={id}
        input_attrs={input_attrs}
        input_class={@input_class}
        leading={@leading}
        mask={@mask}
        mask_json={@mask_json}
        name={name}
        options={@options}
        prefix={@prefix}
        raw={@raw}
        required={required}
        shortcut={@shortcut}
        shortcut_on={shortcut_on}
        suffix={@suffix}
        trailing={@trailing}
        type={@type}
        value_attr={value_attr}
      />
    </Form.field>
    <.box
      :for={
        {id, name, box_class, input_attrs, value_attr, shortcut_on, required} <- [
          {@id, @name, @box_class, @input_attrs, @value_attr, @shortcut_on, @required}
        ]
      }
      :if={!@has_msg}
      box_class={box_class}
      clear_on_submit={@clear_on_submit}
      debounce={@debounce}
      disabled={@disabled}
      hook={@hook}
      icon={@icon}
      icon_tone={@eff_icon_tone}
      id={id}
      input_attrs={input_attrs}
      input_class={@input_class}
      leading={@leading}
      mask={@mask}
      mask_json={@mask_json}
      name={name}
      options={@options}
      prefix={@prefix}
      raw={@raw}
      required={required}
      shortcut={@shortcut}
      shortcut_on={shortcut_on}
      suffix={@suffix}
      trailing={@trailing}
      type={@type}
      value_attr={value_attr}
    />
    """
  end

  defp icon_size("muted"), do: "md"
  defp icon_size(_), do: "base"

  defp icon_class("muted"), do: "text-muted"
  defp icon_class(_), do: "text-ink"

  defp box(assigns) do
    ~H"""
    <span
      id={@shortcut_on && @id <> "-box"}
      data-part="input"
      class={@box_class}
      phx-hook={@shortcut_on && "LedgerUI.SearchShortcut"}
      data-lu-shortcut={@shortcut_on && @shortcut}
    >
      <.icon :if={@icon} name={@icon} size={icon_size(@icon_tone)} class={icon_class(@icon_tone)} />
      <span
        :if={@prefix}
        data-part="input-addon"
        class="mr-0.5 flex items-center self-stretch border-r border-line pr-2.5 text-[13.5px] whitespace-nowrap text-muted"
      >{@prefix}</span>
      {render_slot(@leading)}
      <input
        id={@id}
        data-part="input-control"
        name={if @raw, do: nil, else: @name}
        type={@type}
        value={@value_attr}
        disabled={@disabled}
        required={@required}
        class={@input_class}
        phx-hook={@hook && "LedgerUI.InputMask"}
        data-lu-mask={@mask}
        data-lu-mask-options={@mask_json}
        data-lu-mask-raw={@raw && "true"}
        data-lu-clear-on-submit={@clear_on_submit && "true"}
        {@input_attrs}
      />
      <input :if={@raw} type="hidden" name={@name} value={@value_attr} {@debounce} />
      <span
        :if={@suffix}
        data-part="input-addon"
        class="flex items-center self-stretch border-l border-line pl-2.5 text-[13.5px] whitespace-nowrap text-muted"
      >{@suffix}</span>
      {render_slot(@trailing)}
      <.kbd :if={@shortcut_on} aria-hidden="true">{@shortcut}</.kbd>
      <datalist :if={@options != []} id={@id && @id <> "-list"}>
        <option :for={opt <- @options} value={opt}></option>
      </datalist>
    </span>
    """
  end

  defp maybe_put(map, _key, value) when value in [nil, false], do: map
  defp maybe_put(map, key, value), do: Map.put_new(map, key, value)
end
