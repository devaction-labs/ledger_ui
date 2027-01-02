defmodule LedgerUI.Components.TimePicker do
  @moduledoc """
  Time picker: an input with a clock icon that opens a scrollable list of times
  (`variant="input"`), or a list of fixed slots (`variant="list"`).

      <.time_picker field={@form[:opens_at]} placeholder="Choose time..." />
      <.time_picker name="alarm" time_24hr min_time="15:00" max_time="22:30" minute_step={15} />
      <.time_picker field={@form[:slot]} variant="list" min_time="14:00" max_time="14:45" minute_step={15} />

  The form gets `"HH:MM"` (24-hour) through a hidden input named like the field and every change
  fires a bubbling `input` event, so `phx-change` runs. The behaviour lives in the
  `LedgerUI.TimePicker` hook (`priv/static/ledger_ui/hooks/time_picker.js`).

  `time_picker_panel/1` renders only the popup surface (a popover with the list of times), or with
  `variant="bare"` the plain list of the canvas (no box, 110px wide, mono 13px, 32px rows) that
  `loop` scrolls up and down.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Form
  import LedgerUI.Components.DatePicker, only: [field_assigns: 1, pop_class: 0]
  import LedgerUI.Components.Input, only: [input: 1]

  # the list of times, and one time button (the chosen one has `aria-checked`)
  @list "flex max-h-[220px] flex-col gap-0.5 overflow-auto p-1"

  # One time button (the chosen one has `aria-checked`), drawn by the hook with this class.
  @slot "h-8 cursor-pointer rounded-md border-0 bg-transparent font-mono text-[13.5px] text-ink-2 hover:bg-hover aria-checked:bg-inverse aria-checked:text-on-inverse " <>
          "focus-visible:shadow-focus-control focus-visible:outline-none"

  # The same look for the list the server draws (`variant="list"` and the static panel): written once, on
  # the list, as descendant selectors, so each of the (up to 288) buttons carries no class. Written out
  # (not built) because Tailwind reads the source text.
  @slots "[&_[data-part=time-picker-slot]]:h-8 [&_[data-part=time-picker-slot]]:cursor-pointer [&_[data-part=time-picker-slot]]:rounded-md [&_[data-part=time-picker-slot]]:border-0 [&_[data-part=time-picker-slot]]:bg-transparent [&_[data-part=time-picker-slot]]:font-mono [&_[data-part=time-picker-slot]]:text-[13.5px] [&_[data-part=time-picker-slot]]:text-ink-2 [&_[data-part=time-picker-slot]]:hover:bg-hover [&_[data-part=time-picker-slot]]:aria-checked:bg-inverse [&_[data-part=time-picker-slot]]:aria-checked:text-on-inverse [&_[data-part=time-picker-slot]]:focus-visible:shadow-focus-control [&_[data-part=time-picker-slot]]:focus-visible:outline-none"

  # The class the hook draws a time button with, as the JSON of `data-lu-cls`: built once, at compile
  # time, and written in the template through a call with no assign, so it goes in the first render
  # only (it was `classes` inside `data-lu-config`, sent again with the config).
  @hook_cls_json LedgerUI.Helpers.config_json(%{slot: @slot})

  defp hook_cls_json, do: @hook_cls_json

  @doc false
  # Class strings of the list of times, of one time button (drawn by the hooks, also `datetime_picker`'s)
  # and of the list with the look of `time-picker-slot` buttons already on it.
  def list_class, do: @list
  @doc false
  def slot_class, do: @slot
  @doc false
  def list_slots_class, do: @list <> " " <> @slots

  @doc false
  # Minutes since midnight of a `Time` or "HH:MM"; `nil` when not a time.
  def minutes(%Time{hour: h, minute: m}), do: h * 60 + m
  def minutes(%NaiveDateTime{hour: h, minute: m}), do: h * 60 + m

  def minutes(<<h::binary-size(2), ":", m::binary-size(2), _::binary>>) do
    with {hh, ""} when hh in 0..23 <- Integer.parse(h),
         {mm, ""} when mm in 0..59 <- Integer.parse(m) do
      hh * 60 + mm
    else
      _ -> nil
    end
  end

  def minutes(<<h::binary-size(1), ":", m::binary-size(2)>>), do: minutes("0" <> h <> ":" <> m)
  def minutes(_), do: nil

  @doc false
  def hhmm(nil), do: ""
  def hhmm(min), do: "#{pad(div(min, 60))}:#{pad(rem(min, 60))}"

  @doc false
  # "9:30 AM" / "09:30".
  def display(nil, _24h), do: ""
  def display(min, true), do: hhmm(min)

  def display(min, false) do
    h = div(min, 60)

    "#{if rem(h, 12) == 0, do: 12, else: rem(h, 12)}:#{pad(rem(min, 60))} #{if h < 12, do: "AM", else: "PM"}"
  end

  defp pad(n), do: n |> Integer.to_string() |> String.pad_leading(2, "0")

  # ---------------------------------------------------------------------------------------
  # <.time_picker_panel>
  # ---------------------------------------------------------------------------------------

  attr :times, :list, default: [], doc: "The `\"HH:MM\"` texts of the buttons."
  attr :value, :any, default: nil, doc: "The chosen time (`\"HH:MM\"`) highlighted."

  attr :variant, :string,
    default: "popover",
    values: ~w(popover bare),
    doc: "`popover` is the box of the popup; `bare` the plain 110px list, with no box or hover."

  attr :loop, :boolean,
    default: false,
    doc: "`variant=\"bare\"`: the canvas demo, the list scrolling down and back (8s)."

  attr :height, :integer, default: 180, doc: "`variant=\"bare\"`: the height of the list, in px."
  attr :class, :any, default: nil
  attr :rest, :global

  @doc "The popup surface: a popover with the list of times (or, `variant=\"bare\"`, the plain list)."
  def time_picker_panel(%{variant: "bare"} = assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :on, assigns.value && hhmm(minutes(assigns.value)))
    assigns = settle(assigns, changed0, on: [:value])

    ~H"""
    <div
      data-part="time-picker-panel"
      class={["relative w-[110px] overflow-hidden", @class]}
      style={"height:#{@height}px"}
      {@rest}
    >
      <div
        data-part="time-picker-list"
        class={[
          "flex flex-col gap-0.5 font-mono text-[13px]",
          @loop && "[--sy:-150px] animate-[mo-scroll_8s_ease-in-out_infinite]"
        ]}
      >
        <button
          :for={t <- @times}
          data-part="time-picker-slot"
          class="grid h-8 cursor-default place-items-center rounded-md border-0 bg-transparent font-[inherit] text-ink-2 aria-checked:bg-inverse aria-checked:text-on-inverse"
          role="radio"
          aria-checked={to_string(t == @on)}
          type="button"
        >
          {t}
        </button>
      </div>
    </div>
    """
  end

  def time_picker_panel(assigns) do
    changed0 = assigns.__changed__

    assigns =
      assigns
      |> assign(:on, assigns.value && hhmm(minutes(assigns.value)))
      |> assign(:pop, pop_class())
      |> assign(:list, list_slots_class())

    assigns = settle(assigns, changed0, on: [:value], pop: [], list: [])

    ~H"""
    <div data-part="time-picker-panel" class={[@pop, "p-1.5", @class]} {@rest}>
      <div data-part="time-picker-list" class={@list}>
        <button
          :for={t <- @times}
          data-part="time-picker-slot"
          role="radio"
          aria-checked={to_string(t == @on)}
          type="button"
        >
          {t}
        </button>
      </div>
    </div>
    """
  end

  # ---------------------------------------------------------------------------------------
  # <.time_picker>
  # ---------------------------------------------------------------------------------------

  attr :id, :string, default: nil
  attr :name, :string, default: nil
  attr :value, :any
  attr :field, Phoenix.HTML.FormField, default: nil
  attr :label, :string, default: nil

  attr :label_hint, :string,
    default: nil,
    doc: "Text beside the label (\"optional\"), as in `input/1`; needs `label`."

  attr :hint_align, :string,
    default: "end",
    values: ~w(end inline),
    doc:
      "Where `label_hint` goes: `end` (pushed to the right) or `inline` (right after the label)."

  attr :help, :string, default: nil
  attr :errors, :list, default: []
  attr :placeholder, :string, default: nil
  attr :time_24hr, :boolean, default: false
  attr :min_time, :string, default: nil
  attr :max_time, :string, default: nil
  attr :minute_step, :integer, default: 5
  attr :step, :integer, default: nil, doc: "The same as `minute_step`; it wins when given."
  attr :hour_step, :integer, default: 1
  attr :default_hour, :integer, default: 12
  attr :display_format, :string, default: nil

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :labels, :map, default: %{}
  attr :variant, :string, default: "input", values: ~w(input list)
  attr :show_icon, :boolean, default: true
  attr :disabled, :boolean, default: false

  attr :on_change, :any,
    default: nil,
    doc:
      "An event name (pushed with `%{\"id\", \"value\"}`, to `target` when given) or a `%JS{}` (run in the browser)."

  attr :target, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :icon, doc: "Replaces the clock icon."
  slot :trailing, doc: "Buttons joined to the right of the input."

  @doc "Renders a time input."
  def time_picker(assigns) do
    changed0 = assigns.__changed__
    assigns = assigns |> Map.new() |> field_assigns()
    lang = I18n.locale(assigns.locale)
    value = minutes(assigns.value)
    id = field_id(assigns, "time-picker")
    lo = minutes(assigns.min_time) || 0
    hi = minutes(assigns.max_time) || 24 * 60 - 1
    step = max(assigns.step || assigns.minute_step, 1)

    config = %{
      variant: assigns.variant,
      h24: assigns.time_24hr,
      format: assigns.display_format,
      min: lo,
      max: hi,
      step: step,
      defaultHour: assigns.default_hour,
      labels:
        Map.new(Map.merge(I18n.labels("time", lang), assigns.labels), fn {k, v} ->
          {to_string(k), v}
        end),
      onChange: event_attr(assigns.on_change, "on_change"),
      target: if(assigns.target, do: to_string(assigns.target))
    }

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:config, config_json(config))
      |> assign(:hhmm, hhmm(value))
      |> assign(:text, display(value, assigns.time_24hr))
      |> assign(
        :dialog_label,
        Map.merge(I18n.labels("time", lang), assigns.labels).picker_time_dialog
      )
      |> assign(
        :slots,
        if(assigns.variant == "list", do: slots(lo, hi, step, assigns.time_24hr), else: [])
      )
      |> assign(:selected, value)

    assigns =
      assigns
      |> assign(:pop, pop_class())
      |> assign(:list, if(assigns.variant == "list", do: list_slots_class(), else: @list))
      |> assign(:state, if(assigns.errors != [], do: "error"))

    # `config` and `dialog_label` read the process locale when `locale` is not given: not listed then
    # (`settle/3` only knows the assigns as sources), so they go every time.
    time = [:min_time, :max_time, :step, :minute_step, :time_24hr]

    config_src =
      [:variant, :display_format, :default_hour, :labels, :on_change, :target, :locale] ++ time

    assigns =
      settle(
        assigns,
        changed0,
        [
          id: [:name],
          hhmm: [:value],
          text: [:value, :time_24hr],
          slots: [:variant] ++ time,
          selected: [:value],
          pop: [],
          list: [:variant],
          state: [:errors]
        ] ++
          if(assigns.locale,
            do: [config: config_src, dialog_label: [:labels, :locale]],
            else: []
          )
      )

    ~H"""
    <div
      id={@id <> "-picker"}
      data-part="time-picker"
      phx-hook="LedgerUI.TimePicker"
      data-lu-config={@config}
      data-lu-cls={hook_cls_json()}
      class="relative flex min-w-0 flex-col gap-1.5"
      {@rest}
    >
      <Form.label :if={@label} for={@id}>
        {@label}<span
          :if={@label_hint}
          data-part="label-hint"
          class={Form.hint_class(@hint_align)}
        >{@label_hint}</span>
      </Form.label>
      <input type="hidden" name={@name} value={@hhmm} disabled={@disabled} data-value />
      <%= if @variant == "input" do %>
        <.input
          id={@id}
          autocomplete="off"
          placeholder={@placeholder}
          value={@text}
          disabled={@disabled}
          state={@state}
          class={@class}
          icon={(@show_icon and @trailing == [] and @icon == []) && "clock"}
          role="combobox"
          aria-haspopup="dialog"
          aria-expanded="false"
          aria-controls={@id <> "-pop"}
        >
          <:leading :if={@show_icon and @trailing == [] and @icon != []}>
            {render_slot(@icon)}
          </:leading>
          <:trailing :if={@trailing != []}>{render_slot(@trailing)}</:trailing>
        </.input>
        <div
          id={@id <> "-pop"}
          role="dialog"
          aria-label={@dialog_label}
          hidden
          popover="manual"
          data-lu-placement="bottom-start"
          class={[
            "fixed m-0 w-[140px] overflow-visible border-0 bg-transparent p-0",
            LedgerUI.Components.Modal.Support.open_class()
          ]}
        >
          <div data-part="time-picker-panel" class={[@pop, "p-1.5"]}>
            <div data-part="time-picker-list" class={@list}></div>
          </div>
        </div>
      <% else %>
        <div
          data-part="time-picker-panel"
          class={@pop}
          role="radiogroup"
          aria-label={@label || @dialog_label}
        >
          <div data-part="time-picker-list" class={@list}>
            <button
              :for={{m, text} <- @slots}
              data-part="time-picker-slot"
              type="button"
              role="radio"
              aria-checked={to_string(m == @selected)}
              data-value={hhmm(m)}
              disabled={@disabled}
            >
              {text}
            </button>
          </div>
        </div>
      <% end %>
      <Form.error :for={e <- @errors}>{e}</Form.error>
      <Form.help_text :if={@help}>{@help}</Form.help_text>
    </div>
    """
  end

  defp slots(lo, hi, step, h24), do: for(m <- lo..hi//step, do: {m, display(m, h24)})
end
