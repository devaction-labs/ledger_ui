defmodule LedgerUI.Components.Form do
  @moduledoc """
  The pieces Ledger UI's forms are made of: a caption (`label/1`), a help line (`help_text/1`),
  an error line (`error/1`) and the `field/1` wrapper that puts them around any control.

      <.label for="email">Email</.label>
      <.help_text>We never share it.</.help_text>
      <.error>can't be blank</.error>

      <.field label="Country" help="Where you live" errors={@form[:country].errors}>
        <select>…</select>
      </.field>

  `input/1`, `textarea/1`, `otp_input/1`, `phone_input/1` and the groups already render their own
  field, so `field/1` is for the controls Ledger UI does not draw (a native `<select>`, a
  third-party widget).

  ## Translating errors

  The errors a `field` brings (`{msg, opts}`) are shown with `%{key}` interpolated. To translate
  them (Gettext...), set `config :ledger_ui, :error_translator, {Mod, :fun}`: `Mod.fun({msg, opts})`
  returns the text. Strings given by hand in `errors={[...]}` are never translated.
  """
  use LedgerUI.Component

  @states %{"success" => "ok", "error" => "err"}

  # The look of the caption and of the help/error lines (Tailwind utilities only).
  @label "flex items-center gap-1.5 text-[13px] font-medium text-ink midone:text-sm"
  # the canvas' `.lu-label` under the Refino: 12.5px, 500, ink-2
  @label_canvas "flex items-center gap-1.5 text-[12.5px] font-medium text-ink-2 midone:text-sm"
  @hint %{
    "end" => "ml-auto text-[12.5px] font-normal text-muted",
    "inline" => "text-[12.5px] font-normal text-muted"
  }
  @help "text-[12.5px] leading-[17px] text-muted midone:text-sm midone:leading-normal"
  @help_err "flex items-center gap-[5px] text-[12.5px] leading-[17px] text-neg midone:text-sm midone:leading-normal"
  @help_ok "flex items-center gap-[5px] text-[12.5px] leading-[17px] text-pos midone:text-sm midone:leading-normal"

  # ---------------------------------------------------------------------------------------------
  # Shared helpers (used by the other form modules; `@doc false`)
  # ---------------------------------------------------------------------------------------------

  @doc false
  # Resolves `field={@form[:x]}` into id/name/value/errors, as in the Phoenix core components.
  # `errors` given by hand are kept and the field's own (once used) are appended.
  def lu_assign_field(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    own = if Phoenix.Component.used_input?(field), do: field.errors, else: []
    given = Map.get(assigns, :errors) || []
    changed0 = Map.get(assigns, :__changed__)

    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, Map.get(assigns, :name) || field.name)
    |> assign(:value, Map.get(assigns, :value, nil) || field.value)
    |> assign(:errors, given ++ Enum.map(own, &lu_translate_error/1))
    |> settle_field(changed0)
  end

  def lu_assign_field(assigns), do: assigns

  # What `lu_assign_field/1` derives from `field` is sent again only when `field` (or the attr the
  # derived key is also given as) changed: without this, `assign/3` flags `id`, `name`, `value` and
  # `errors` on every call and every class that reads them goes again.
  defp settle_field(assigns, changed0) do
    settle(assigns, changed0,
      field: [],
      id: [:field],
      name: [:field],
      value: [:field],
      errors: [:field]
    )
  end

  @doc false
  # A changeset error `{msg, opts}`. With `config :ledger_ui, :error_translator, {Mod, :fun}` the
  # tuple goes to `Mod.fun({msg, opts})` (like Phoenix's `translate_error/1`, e.g. Gettext);
  # without it `%{key}` in the message is interpolated. Strings are never translated.
  def lu_translate_error({msg, opts} = error) when is_binary(msg) and is_list(opts) do
    case Application.get_env(:ledger_ui, :error_translator) do
      {mod, fun} when is_atom(mod) and is_atom(fun) -> apply(mod, fun, [error])
      _ -> lu_interpolate_error(msg, opts)
    end
  end

  def lu_translate_error(msg) when is_binary(msg), do: msg
  def lu_translate_error(other), do: to_string(other)

  @doc false
  def lu_interpolate_error(msg, opts) do
    Enum.reduce(opts, msg, fn {key, value}, acc ->
      String.replace(acc, "%{#{key}}", fn _ -> lu_error_value(value) end)
    end)
  end

  # Never breaks the render: what is not `String.Chars` (tuple, map...) is inspected.
  defp lu_error_value(value) when is_binary(value) or is_number(value) or is_atom(value),
    do: to_string(value)

  defp lu_error_value(value) do
    to_string(value)
  rescue
    Protocol.UndefinedError -> inspect(value)
  end

  @doc false
  # "err" when there are errors, otherwise the class of an explicit state.
  def lu_state_class(state, errors) do
    cond do
      errors not in [nil, []] -> "err"
      true -> @states[state]
    end
  end

  defp label_base("canvas"), do: @label_canvas
  defp label_base(_), do: @label

  # ---------------------------------------------------------------------------------------------
  # <.label>
  # ---------------------------------------------------------------------------------------------

  attr :for, :string, default: nil

  attr :size, :string,
    default: nil,
    values: [nil, "", "default", "canvas"],
    doc: "`canvas`: 12.5px, weight 500, `ink-2` (the canvas' `.lu-label`). Default: 13px `ink`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "A caption for the control with the id `for`."
  def label(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :label, label_base(assigns.size))
    assigns = settle(assigns, changed0, label: [:size])

    ~H"""
    <label data-part="label" for={@for} class={[@label, @class]} {@rest}>
      {render_slot(@inner_block)}
    </label>
    """
  end

  @doc false
  # The classes of the hint beside a caption (`label_hint` of the controls that draw their own label).
  def hint_class(align), do: @hint[align]

  # ---------------------------------------------------------------------------------------------
  # <.error>
  # ---------------------------------------------------------------------------------------------

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "A validation message in the small red text. It has `role=\"alert\"`."
  def error(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :cls, @help_err)
    assigns = settle(assigns, changed0, cls: [])

    ~H"""
    <span data-part="error" role="alert" class={[@cls, @class]} {@rest}>
      <.icon name="warn-circle" size="sm" />{render_slot(@inner_block)}
    </span>
    """
  end

  # ---------------------------------------------------------------------------------------------
  # <.help_text>
  # ---------------------------------------------------------------------------------------------

  attr :state, :string, default: nil, values: [nil, "", "success", "error"]
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc """
  The small line under a control. `state="success"` paints it green (with a check-circle icon)
  and `state="error"` red.
  """
  def help_text(%{state: "success"} = assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :cls, @help_ok)
    assigns = settle(assigns, changed0, cls: [:state])

    ~H"""
    <span data-part="help" class={[@cls, @class]} {@rest}>
      <.icon name="check-circle" size="sm" />{render_slot(@inner_block)}
    </span>
    """
  end

  def help_text(%{state: "error"} = assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :cls, @help_err)
    assigns = settle(assigns, changed0, cls: [:state])

    ~H"""
    <span data-part="help" class={[@cls, @class]} {@rest}>
      <.icon name="warn-circle" size="sm" />{render_slot(@inner_block)}
    </span>
    """
  end

  def help_text(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :cls, @help)
    assigns = settle(assigns, changed0, cls: [:state])

    ~H"""
    <span data-part="help" class={[@cls, @class]} {@rest}>{render_slot(@inner_block)}</span>
    """
  end

  # ---------------------------------------------------------------------------------------------
  # <.field>
  # ---------------------------------------------------------------------------------------------

  attr :field, Phoenix.HTML.FormField, default: nil, doc: "Takes the errors from a form field."
  attr :id, :string, default: nil, doc: "The id of the control, for the caption's `for`."
  attr :label, :string, default: nil
  attr :label_class, :any, default: nil
  attr :label_hint, :string, default: nil
  attr :optional, :boolean, default: false, doc: "Adds \"(opcional)\" to the caption."
  attr :help, :string, default: nil
  attr :errors, :list, default: []
  attr :state, :string, default: nil, values: [nil, "", "success", "error"]
  attr :as, :string, default: "label", values: ~w(label div)
  attr :layout, :string, default: "stacked", values: ~w(stacked inline)
  attr :required, :boolean, default: false, doc: "Adds the red asterisk to the caption."

  attr :label_size, :string,
    default: nil,
    values: [nil, "", "default", "canvas"],
    doc: "`canvas`: the caption in 12.5px, weight 500, `ink-2` (the canvas' `.lu-label`)."

  attr :hint_align, :string,
    default: "end",
    values: ~w(end inline),
    doc:
      "Where `label_hint` goes: `end` (default, pushed to the right) or `inline` (muted, right after the caption; with `required`: \"Name * obrigatorio\")."

  attr :label_id, :string, default: nil, doc: "Id of the caption (for `aria-labelledby`)."

  attr :msg_id, :string,
    default: nil,
    doc: "Id of the first help/error line (`aria-describedby`)."

  attr :class, :any, default: nil

  attr :bare, :boolean,
    default: false,
    doc: "With nothing to show around the control (no caption, help, errors) render it alone."

  attr :rest, :global

  slot :aside, doc: "At the right of the help/error line (a character counter)."
  slot :below, doc: "Between the control and the help line (strength bars)."
  slot :inner_block, required: true

  slot :label_aside,
    doc: "At the right of the caption (a \"Forgot?\" link): the caption and this sit in one row."

  @doc """
  Wraps a control with its caption, help line and errors.

  With `as="label"` (default) the whole block is a `<label>`, so a click on the caption focuses
  the control. When there are errors they replace the help line.
  """
  def field(assigns) do
    changed0 = assigns.__changed__
    assigns = lu_assign_field(assigns)

    assigns =
      settle(assigns, changed0,
        field: [],
        id: [:field],
        name: [:field],
        value: [:field],
        errors: [:field]
      )

    if assigns.bare and assigns.label == nil and assigns.help == nil and assigns.errors == [] and
         assigns.aside == [] and assigns.below == [] and assigns.label_aside == [] and
         assigns.class == nil do
      ~H"""
      {render_slot(@inner_block)}
      """
    else
      field_full(assigns, changed0)
    end
  end

  defp field_full(assigns, changed0) do
    has_aside = assigns.aside != []
    has_msg = assigns.errors != [] or assigns.help != nil or has_aside

    assigns =
      assigns
      |> assign(:root_class, [
        "flex min-w-0",
        assigns.layout == "inline" &&
          "flex-row items-center gap-3.5 [&>:not([data-part=label])]:flex-1",
        assigns.layout != "inline" &&
          "flex-col gap-1.5 midone:gap-2 midone:has-[[data-part=error]]:[&_[data-part=label]]:text-neg",
        assigns.class
      ])
      |> assign(:label_cls, [
        label_base(assigns.label_size),
        assigns.layout == "inline" && "w-[120px] flex-none",
        assigns.label_class
      ])
      |> assign(:hint_cls, @hint[assigns.hint_align])
      |> assign(:has_aside, has_aside)
      |> assign(:wrap, assigns.layout == "inline" and has_msg)
      |> assign(:help_state, if(assigns.errors == [], do: assigns.state, else: "error"))

    assigns =
      settle(assigns, changed0,
        root_class: [:layout, :class],
        label_cls: [:layout, :label_class, :label_size],
        hint_cls: [:hint_align],
        has_aside: [:aside],
        wrap: [:layout, :errors, :help, :aside],
        help_state: [:errors, :state]
      )

    field_tag(assigns)
  end

  # One clause per tag, with a literal opening tag: when only the content changes, the diff sends
  # the content, not the tag and the class again (`<.dynamic_tag>` resent them: guide, rule 6).
  defp field_tag(%{as: "label"} = assigns) do
    ~H"""
    <label class={@root_class} data-part="field" {@rest}>
      <div
        :if={@label != nil and @label_aside != []}
        data-part="label-row"
        class="flex flex-wrap items-center justify-between gap-2.5"
      >
        <span id={@label_id} class={@label_cls}>
          {@label}
          <span :if={@required} data-part="label-required" class="text-neg">*</span><span
            :if={@optional}
            data-part="label-optional"
            class="font-normal text-muted"
          >(opcional)</span>
          <span
            :if={@label_hint}
            data-part="label-hint"
            class={@hint_cls}
          >{@label_hint}</span>
        </span>
        {render_slot(@label_aside)}
      </div>
      <span
        :if={@label != nil and @label_aside == []}
        data-part="label"
        id={@label_id}
        class={@label_cls}
      >
        {@label}
        <span :if={@required} data-part="label-required" class="text-neg">*</span><span
          :if={@optional}
          data-part="label-optional"
          class="font-normal text-muted"
        >(opcional)</span>
        <span
          :if={@label_hint}
          data-part="label-hint"
          class={@hint_cls}
        >{@label_hint}</span>
      </span>
      <div :if={@wrap} data-part="field-body" class="flex flex-col gap-1.5">
        {render_slot(@inner_block)}{render_slot(@below)}
        <.field_msg
          has_aside={@has_aside}
          help={@help}
          errors={@errors}
          help_state={@help_state}
          msg_id={@msg_id}
        >
          <:side>{render_slot(@aside)}</:side>
        </.field_msg>
      </div>
      <%!-- the slots are rendered right here (never passed as attributes: that loses change tracking) --%>
      <%= if !@wrap do %>
        {render_slot(@inner_block)}{render_slot(@below)}
        <.field_msg
          has_aside={@has_aside}
          help={@help}
          errors={@errors}
          help_state={@help_state}
          msg_id={@msg_id}
        >
          <:side>{render_slot(@aside)}</:side>
        </.field_msg>
      <% end %>
    </label>
    """
  end

  defp field_tag(%{as: "div"} = assigns) do
    ~H"""
    <div class={@root_class} data-part="field" {@rest}>
      <div
        :if={@label != nil and @label_aside != []}
        data-part="label-row"
        class="flex flex-wrap items-center justify-between gap-2.5"
      >
        <span id={@label_id} class={@label_cls}>
          {@label}
          <span :if={@required} data-part="label-required" class="text-neg">*</span><span
            :if={@optional}
            data-part="label-optional"
            class="font-normal text-muted"
          >(opcional)</span>
          <span
            :if={@label_hint}
            data-part="label-hint"
            class={@hint_cls}
          >{@label_hint}</span>
        </span>
        {render_slot(@label_aside)}
      </div>
      <span
        :if={@label != nil and @label_aside == []}
        data-part="label"
        id={@label_id}
        class={@label_cls}
      >
        {@label}
        <span :if={@required} data-part="label-required" class="text-neg">*</span><span
          :if={@optional}
          data-part="label-optional"
          class="font-normal text-muted"
        >(opcional)</span>
        <span
          :if={@label_hint}
          data-part="label-hint"
          class={@hint_cls}
        >{@label_hint}</span>
      </span>
      <div :if={@wrap} data-part="field-body" class="flex flex-col gap-1.5">
        {render_slot(@inner_block)}{render_slot(@below)}
        <.field_msg
          has_aside={@has_aside}
          help={@help}
          errors={@errors}
          help_state={@help_state}
          msg_id={@msg_id}
        >
          <:side>{render_slot(@aside)}</:side>
        </.field_msg>
      </div>
      <%!-- the slots are rendered right here (never passed as attributes: that loses change tracking) --%>
      <%= if !@wrap do %>
        {render_slot(@inner_block)}{render_slot(@below)}
        <.field_msg
          has_aside={@has_aside}
          help={@help}
          errors={@errors}
          help_state={@help_state}
          msg_id={@msg_id}
        >
          <:side>{render_slot(@aside)}</:side>
        </.field_msg>
      <% end %>
    </div>
    """
  end

  attr :has_aside, :boolean, default: false
  attr :help, :string, default: nil
  attr :errors, :list, default: []
  attr :help_state, :string, default: nil
  attr :msg_id, :string, default: nil
  slot :side

  defp field_msg(%{has_aside: true} = assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, help_err: @help_err, help_cls: @help)
    assigns = settle(assigns, changed0, help_err: [], help_cls: [])

    ~H"""
    <div data-part="field-row" class="flex items-baseline gap-2.5">
      <span
        :for={{msg, i} <- indexed(@errors)}
        id={i == 0 && @msg_id}
        role="alert"
        data-part="error"
        class={@help_err}
      >
        <.icon name="warn-circle" size="sm" />{msg}
      </span>
      <.help_text :if={@errors == [] and @help != nil} id={@msg_id} state={@help_state}>
        {@help}
      </.help_text>
      <span :if={@errors == [] and @help == nil} data-part="help" class={@help_cls}></span>
      {render_slot(@side)}
    </div>
    """
  end

  defp field_msg(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, help_err: @help_err)
    assigns = settle(assigns, changed0, help_err: [])

    ~H"""
    <span
      :for={{msg, i} <- indexed(@errors)}
      id={i == 0 && @msg_id}
      role="alert"
      data-part="error"
      class={@help_err}
    >
      <.icon name="warn-circle" size="sm" />{msg}
    </span>
    <.help_text :if={@errors == [] and @help != nil} id={@msg_id} state={@help_state}>
      {@help}
    </.help_text>
    """
  end

  # The errors with their position, computed out of the template (guide, rule 10).
  defp indexed(errors), do: Enum.with_index(errors)
end
