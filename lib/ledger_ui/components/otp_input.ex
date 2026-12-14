defmodule LedgerUI.Components.OtpInput do
  @moduledoc """
  A one-time code made of single-character boxes.

      <.otp_input field={@form[:code]} label="Codigo de 6 digitos" />
      <.otp_input name="pin" length={4} mask autofocus />
      <.otp_input field={@form[:code]} separator={3} on_complete="verify" />
      <.otp_input name="invite" mode="alphanumeric" length={8} size="lg" />

  Typing fills a box and moves to the next, Backspace on an empty box goes back and empties the
  previous one, the arrows, Home and End move between boxes, and a paste or an autofill spreads
  its characters over the boxes. Characters the `mode` does not allow are dropped.

  The boxes have no `name`: a hidden input named like the field carries the joined code and fires
  a bubbling `input` event whenever it changes, so a surrounding `phx-change` receives
  `%{"name" => "482913"}` (a partial code while it is typed). A `value` the server sends later
  wins over the one in the browser (render `value=""` to clear a rejected code).

  `on_complete` is an event name or a `%JS{}`; it is sent to `target` (or the LiveView) each time
  the code changes while every box is filled, with `%{"id" => id, "name" => name, "value" => code}`.

  The behaviour lives in the `LedgerUI.Otp` hook (file `otp.js`), so the component needs a stable
  `id` (from `field` or `name`).

  With `autofocus` the box that takes the focus first (the first empty one) is rendered with
  `data-on`, so the ring and the caret show before the hook runs (the hook moves that attribute).
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Form

  # width, height, text size and radius of a box
  @sizes %{
    "sm" => "h-11 w-[38px] rounded-sm text-lg",
    "md" => "h-[54px] w-[46px] rounded-md text-[22px]",
    "lg" => "h-[62px] w-[54px] rounded-[12px] text-[26px]",
    "fill" => "h-14 min-w-0 flex-1 rounded-[12px] font-display text-2xl"
  }

  @box "relative grid place-items-center border font-semibold not-italic tabular-nums data-on:shadow-focus-field data-on:after:absolute data-on:after:h-6 data-on:after:w-[1.5px] data-on:after:animate-[lu-caret_1s_steps(1)_infinite] data-on:after:bg-ink data-on:after:content-['']"

  # The error look is not a state of the class list: the group carries `aria-invalid="true"` (and `group/otp`)
  # and the cells paint from it, so the cells' class does not change when errors come or go. `state` is
  # "success" or anything else.
  defp box_class(size, state, disabled) do
    [
      @box,
      @sizes[size || "md"],
      case state do
        "success" -> "border-pos"
        _ -> ["border-line-strong", !disabled && "data-on:border-focus-ring"]
      end,
      if(disabled, do: "bg-sunken", else: "bg-panel"),
      cond do
        disabled -> "text-muted"
        state == "success" -> "text-pos"
        true -> "text-ink"
      end,
      "group-aria-invalid/otp:border-neg group-aria-invalid/otp:data-on:border-neg",
      !disabled && "group-aria-invalid/otp:text-neg"
    ]
  end

  attr :id, :string, default: nil
  attr :name, :string, default: nil
  attr :value, :any, default: nil
  attr :field, Phoenix.HTML.FormField, default: nil
  attr :label, :string, default: nil
  attr :label_class, :any, default: nil
  attr :help, :string, default: nil
  attr :errors, :list, default: []
  attr :state, :string, default: nil, values: [nil, "", "success", "error"]
  attr :length, :integer, default: 6
  attr :mode, :string, default: "numeric", values: ~w(numeric alphanumeric)

  attr :size, :string,
    default: nil,
    values: [nil, "sm", "md", "lg", "fill"],
    doc:
      "A box is 38x44 (`sm`), 46x54 (`md`, default) or 54x62 (`lg`). `fill`: the boxes share the width of the row (56px tall, 12px corners, 24px display font)."

  attr :mask, :boolean, default: false
  attr :disabled, :boolean, default: false
  attr :autofocus, :boolean, default: false

  attr :loop, :boolean,
    default: false,
    doc:
      "Demo animation (CSS only): the digits of `value` appear in sequence, each box taking the ring in turn. The boxes stay empty."

  attr :separator, :any, default: nil
  attr :on_complete, :any, default: nil
  attr :target, :any, default: nil
  attr :aria_label, :string, default: nil
  attr :digit_label, :string, default: nil
  attr :wrapper_class, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  @doc "Renders the boxes, with their caption, help and errors when given."
  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def otp_input(assigns) do
    changed0 = assigns.__changed__
    assigns = I18n.texts(assigns, aria_label: "otp.code", digit_label: "otp.digit")

    assigns = Form.lu_assign_field(assigns)
    errors = assigns.errors
    id = field_id(assigns, "otp_input")

    chars =
      assigns.value
      |> to_string()
      |> String.graphemes()
      |> Enum.take(assigns.length)

    # `loop` draws the digits by CSS: the boxes (and the hidden value) stay empty
    shown = if assigns.loop, do: chars, else: []
    chars = if assigns.loop, do: [], else: chars
    code = Enum.join(chars)
    seps = separators(assigns.separator, assigns.length)

    boxes =
      for i <- 0..(assigns.length - 1)//1 do
        %{
          index: i,
          char: Enum.at(chars, i),
          shown: Enum.at(shown, i),
          delay: "--dl:#{:erlang.float_to_binary(i * 0.45, decimals: 2)}s",
          on: assigns.autofocus and i == min(length(chars), assigns.length - 1),
          sep_before: MapSet.member?(seps, i),
          label: "#{assigns.digit_label} #{i + 1}"
        }
      end

    {on_event, on_js} =
      case assigns.on_complete do
        nil -> {nil, nil}
        %JS{} = js -> {nil, js}
        event when is_binary(event) -> {event, nil}
      end

    assigns =
      assigns
      |> assign(:oid, id)
      |> assign(:code, code)
      |> assign(:boxes, boxes)
      |> assign(:label_id, assigns.label && id <> "-label")
      |> assign(:group_label, if(assigns.label, do: nil, else: assigns.aria_label))
      |> assign(:row_class, [
        "group/otp flex items-center gap-2",
        assigns.size == "fill" && "w-full",
        assigns.class
      ])
      |> assign(
        :box_class,
        box_class(
          assigns.size,
          assigns.state,
          assigns.disabled
        )
      )
      |> assign(:invalid, errors != [] or assigns.state == "error")
      |> assign(:on_event, on_event)
      |> assign(:on_js, on_js)
      |> assign(:input_type, if(assigns.mask, do: "password", else: "text"))
      |> assign(:inputmode, if(assigns.mode == "numeric", do: "numeric", else: "text"))
      |> assign(:data_target, target(assigns.target))

    assigns =
      settle(assigns, changed0,
        oid: [:id, :name, :field],
        code: [:value, :field, :loop, :length],
        boxes: [:value, :field, :loop, :length, :autofocus, :separator, :digit_label],
        label_id: [:label, :id, :name, :field],
        group_label: [:label, :aria_label],
        row_class: [:size, :class],
        box_class: [:size, :state, :disabled],
        invalid: [:errors, :state],
        on_event: [:on_complete],
        on_js: [:on_complete],
        input_type: [:mask],
        inputmode: [:mode],
        data_target: [:target]
      )

    # One-entry `:for`: its variables are compared by value, so an unchanged field of a form that
    # changed elsewhere sends nothing (see the note in `LedgerUI.Components.Input.input/1`).
    ~H"""
    <Form.field
      :for={
        {oid, name, label_id, errors, box_class, invalid, code, boxes} <- [
          {@oid, @name, @label_id, @errors, @box_class, @invalid, @code, @boxes}
        ]
      }
      as="div"
      label={@label}
      label_class={@label_class}
      label_id={label_id}
      help={@help}
      errors={errors}
      state={@state}
      class={@wrapper_class}
      bare
    >
      <div
        data-part="otp"
        id={oid}
        role="group"
        class={@row_class}
        aria-label={@group_label}
        aria-labelledby={label_id}
        aria-invalid={invalid && "true"}
        phx-hook="LedgerUI.Otp"
        data-lu-length={@length}
        data-lu-mode={@mode}
        data-lu-value={code}
        data-lu-autofocus={@autofocus && "true"}
        data-lu-on-complete={@on_event}
        data-lu-on-complete-js={@on_js}
        data-lu-target={@data_target}
        {@rest}
      >
        <%= for box <- boxes do %>
          <span
            :if={box.sep_before}
            data-part="otp-dash"
            class="h-0.5 w-2.5 rounded-[1px] bg-line-strong"
            aria-hidden="true"
          ></span>
          <i
            data-part="otp-cell"
            data-lu-filled={box.char != nil && "true"}
            data-on={box.on && "true"}
            class={[box_class, @loop && "animate-[lu-otpbox_6s_ease-in-out_var(--dl)_infinite]"]}
            style={@loop && box.delay}
          >
            <b
              :if={@loop && box.shown}
              data-part="otp-demo-digit"
              class="absolute font-semibold opacity-0 animate-[lu-otpdig_6s_ease-in-out_var(--dl)_infinite]"
            >{box.shown}</b>
            <input
              type={@input_type}
              inputmode={@inputmode}
              autocomplete="one-time-code"
              aria-label={box.label}
              value={box.char}
              disabled={@disabled}
              class="m-0 box-border size-full border-0 bg-transparent p-0 text-center font-[inherit] text-inherit caret-transparent outline-0"
              data-part="otp-box"
              data-lu-otp-box
            />
          </i>
        <% end %>
        <input type="hidden" name={name} value={code} data-lu-otp-value />
      </div>
    </Form.field>
    """
  end

  # Positions (box indexes) that get a dash right before them.
  defp separators(nil, _), do: MapSet.new()
  defp separators(n, len) when is_integer(n), do: separators([n], len)

  defp separators(list, len) when is_list(list),
    do: list |> Enum.filter(&(is_integer(&1) and &1 > 0 and &1 < len)) |> MapSet.new()

  defp target(nil), do: nil
  defp target(%Phoenix.LiveComponent.CID{cid: cid}), do: to_string(cid)
  defp target(other), do: to_string(other)
end
