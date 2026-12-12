defmodule LedgerUI.Components.ColorPicker do
  @moduledoc """
  A color picker that outputs hex text: a saturation/brightness area to drag, a hue slider, an
  optional opacity slider, a hex field and a row of preset swatches.

      <.color_picker field={@form[:color]} label="Stage color" />
      <.color_picker name="tag" value="#4C3FE0" presets={~w(#EB3B2F #F5A214 #18996E)} />
      <.color_picker field={@form[:overlay]} alpha locale="pt_BR" />
      <.color_picker name="brand" variant="swatches" hex_field presets={~w(#0D8F91 #2F5FD0 #8A5CD6)} />

  The form gets `#6366F1` (upper case, `#RRGGBB`; with `alpha` a translucent color is
  `#RRGGBBAA`) through a hidden input named like the field; every change fires a bubbling
  `input` event from it, so `phx-change` runs. The behaviour lives in the `LedgerUI.ColorPicker`
  hook (`priv/static/ledger_ui/hooks/color_picker.js`), so the picker needs a stable `id`.

  `variant="compact"` is the bare canvas picker (a 220px saturation/brightness area of 120px and
  the hue bar, nothing else); `variant="row"` is a wrapping flex row of swatches, sized by
  `swatch_size` (`sm` 20px, default 26px, `lg` 34px). `loop` runs their canvas demo animation
  (the compact area's marker wandering, or the row sliding in while the selection walks across the swatches).

  `popover` draws the picker on a popover surface (300px), as in the reference of the
  design; otherwise the picker has no surface of its own.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Form
  import LedgerUI.Components.Input, only: [input: 1]

  import LedgerUI.Components.DatePicker, only: [field_assigns: 1]

  @presets ~w(#4C3FE0 #2763E6 #1693CC #18996E #31A35B #F5A214 #F06B0C #EB3B2F #DB428F #606A78)

  # swatch size -> {swatch button, 8-column grid}; `sm` / default is the 26px swatch of the design
  @swatch "cursor-pointer rounded-[7px] border-0 shadow-[inset_0_0_0_1px_rgba(0,0,0,.08)] disabled:cursor-not-allowed"
  # the hook toggles `aria-pressed`: the ring follows the attribute
  @swatch_on "aria-pressed:shadow-[0_0_0_2px_var(--lu-bg-panel),0_0_0_4px_var(--lu-ink)]"
  @swatch_sizes %{
    "md" => {"size-[30px]", "grid-cols-[repeat(8,30px)]"},
    "lg" => {"size-[34px]", "grid-cols-[repeat(8,34px)]"}
  }
  @swatch_default {"size-[26px]", "grid-cols-[repeat(8,26px)]"}
  # `variant="row"`: {size, radius} of the swatches of the wrapping row (bundle `lu-sw2`)
  @row_sizes %{
    "sm" => "size-5 rounded-[6px]",
    "md" => "size-[26px] rounded-sm",
    "lg" => "size-[34px] rounded-[10px]"
  }
  @thumb "absolute size-3.5 rounded-full border-2 border-white shadow-[0_0_0_1px_rgba(0,0,0,.3)]"

  @doc false
  # "#4c3fe0" / "4C3FE0" / "#fff" -> "#4C3FE0" (or `nil`).
  def normalize(value) when is_binary(value) do
    hex = value |> String.trim() |> String.trim_leading("#") |> String.upcase()

    cond do
      byte_size(hex) == 3 and hex?(hex) ->
        "#" <> (hex |> String.graphemes() |> Enum.map_join(&(&1 <> &1)))

      byte_size(hex) in [6, 8] and hex?(hex) ->
        "#" <> hex

      true ->
        nil
    end
  end

  def normalize(_), do: nil

  # Only `0-9A-F` (the text is upcased already); no regex, this runs on every render.
  defp hex?(<<c, rest::binary>>) when c in ?0..?9 or c in ?A..?F, do: hex?(rest)
  defp hex?(""), do: true
  defp hex?(_), do: false

  @doc false
  # {h (0..360), s (0..100), v (0..100), a (0..100)}
  def hsv("#" <> hex) do
    <<r::binary-size(2), g::binary-size(2), b::binary-size(2), rest::binary>> = hex
    [r, g, b] = Enum.map([r, g, b], &(String.to_integer(&1, 16) / 255))
    max = Enum.max([r, g, b])
    min = Enum.min([r, g, b])
    d = max - min

    h =
      cond do
        d == 0 -> 0.0
        max == r -> 60 * (:math.fmod((g - b) / d, 6) |> fix())
        max == g -> 60 * ((b - r) / d + 2)
        true -> 60 * ((r - g) / d + 4)
      end

    s = if max == 0, do: 0.0, else: d / max
    a = if rest == "", do: 100, else: round(String.to_integer(rest, 16) / 255 * 100)
    {round(h), round(s * 100), round(max * 100), a}
  end

  defp fix(x) when x < 0, do: x + 6
  defp fix(x), do: x

  attr :id, :string, default: nil
  attr :name, :string, default: nil
  attr :value, :string
  attr :field, Phoenix.HTML.FormField, default: nil
  attr :default, :string, default: "#4C3FE0"
  attr :label, :string, default: nil
  attr :label_class, :any, default: nil
  attr :help, :string, default: nil
  attr :errors, :list, default: []
  attr :alpha, :boolean, default: false
  attr :presets, :list, default: @presets
  attr :swatches, :list, default: nil, doc: "The same as `presets`; it wins when given."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :labels, :map, default: %{}

  attr :variant, :string,
    default: "full",
    values: ~w(full compact swatches row),
    doc:
      "`swatches` is the 8-column grid under no picker; `row` a wrapping row of swatches (20/26/34px); `compact` the 220px area and hue bar."

  attr :loop, :boolean,
    default: false,
    doc: "`compact` / `row`: the canvas demo animation (marker moving / selection walking)."

  attr :hex_field, :boolean, default: false
  attr :hex_label, :any, default: :default
  attr :swatch_size, :string, default: nil, values: [nil, "", "sm", "md", "lg"]
  attr :popover, :boolean, default: false
  attr :disabled, :boolean, default: false

  attr :on_change, :any,
    default: nil,
    doc:
      "An event name (pushed with `%{\"id\", \"value\"}`, to `target` when given) or a `%JS{}` (run in the browser)."

  attr :target, :any, default: nil
  attr :wrapper_class, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  @doc "Renders the color picker."
  def color_picker(assigns) do
    assigns = I18n.texts(assigns, [hex_label: "color.hex"], :default)

    assigns = assigns |> Map.new() |> field_assigns()
    changed0 = assigns.__changed__
    lang = I18n.locale(assigns.locale)
    l = Map.merge(I18n.labels("color", lang), assigns.labels)
    color = normalize(assigns.value) || normalize(assigns.default) || "#4C3FE0"
    {h, s, v, a} = hsv(color)
    id = field_id(assigns, "color-picker")
    {swatch_size, grid_8} = @swatch_sizes[assigns.swatch_size] || @swatch_default
    sized? = Map.has_key?(@swatch_sizes, assigns.swatch_size)

    swatches =
      for p <- assigns.swatches || assigns.presets,
          do: %{hex: p, on: normalize(p) == String.slice(color, 0, 7)}

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:label_id, assigns.label && id <> "-label")
      |> assign(:l, l)
      |> assign(:color, color)
      |> assign(:hex_text, color |> String.trim_leading("#") |> String.slice(0, 6))
      |> assign(:hsv, {h, s, v, a})
      |> assign(:swatches, swatches)
      |> assign(:swatch_cls, [@swatch, swatch_size])
      |> assign(:row_cls, @row_sizes[assigns.swatch_size] || @row_sizes["md"])
      |> assign(:swatch_on, @swatch_on)
      |> assign(:grid_cls, if(sized?, do: grid_8, else: "grid-cols-[repeat(5,1fr)]"))
      |> assign(:grid_8, grid_8)
      |> assign(:thumb, @thumb)
      |> assign(:target_attr, assigns.target && to_string(assigns.target))
      |> assign(:on_change, on_change(assigns.on_change))
      |> assign(
        :root_cls,
        [
          "flex flex-col gap-3",
          assigns.variant == "compact" && "w-[220px]",
          assigns.popover &&
            "w-[300px] min-w-[220px] rounded-lg border border-line bg-panel p-3.5 shadow-popover"
        ]
      )

    # The colour and the swatches hang from `value` / `default` / `swatches`, so a change of the
    # class or of the target does not send them again. The labels read the process locale unless the
    # call gives `locale`: only then are they settled.
    assigns =
      settle(
        assigns,
        changed0,
        if(assigns.locale != nil, do: [l: [:locale, :labels]], else: []) ++
          [
            color: [:value, :default],
            hex_text: [:color],
            hsv: [:color],
            swatches: [:swatches, :presets, :color],
            id: [:name, :field],
            label_id: [:label, :id],
            swatch_cls: [:swatch_size],
            row_cls: [:swatch_size],
            swatch_on: [],
            grid_cls: [:swatch_size],
            grid_8: [:swatch_size],
            thumb: [],
            target_attr: [:target],
            on_change: [],
            root_cls: [:variant, :popover]
          ]
      )

    ~H"""
    <Form.field
      :if={@label || @help || @errors != []}
      as="div"
      label={@label}
      label_class={@label_class}
      label_id={@label_id}
      help={@help}
      errors={@errors}
      class={@wrapper_class}
    >
      <.picker_body
        label_id={@label_id}
        hsv={@hsv}
        row_cls={@row_cls}
        alpha={@alpha}
        class={@class}
        color={@color}
        disabled={@disabled}
        grid_8={@grid_8}
        grid_cls={@grid_cls}
        hex_field={@hex_field}
        hex_label={@hex_label}
        hex_text={@hex_text}
        id={@id}
        l={@l}
        loop={@loop}
        name={@name}
        on_change={@on_change}
        rest={@rest}
        root_cls={@root_cls}
        swatch_cls={@swatch_cls}
        swatch_on={@swatch_on}
        swatches={@swatches}
        target_attr={@target_attr}
        thumb={@thumb}
        variant={@variant}
      />
    </Form.field>
    <.picker_body
      :if={!(@label || @help || @errors != [])}
      label_id={@label_id}
      hsv={@hsv}
      row_cls={@row_cls}
      alpha={@alpha}
      class={@class}
      color={@color}
      disabled={@disabled}
      grid_8={@grid_8}
      grid_cls={@grid_cls}
      hex_field={@hex_field}
      hex_label={@hex_label}
      hex_text={@hex_text}
      id={@id}
      l={@l}
      loop={@loop}
      name={@name}
      on_change={@on_change}
      rest={@rest}
      root_cls={@root_cls}
      swatch_cls={@swatch_cls}
      swatch_on={@swatch_on}
      swatches={@swatches}
      target_attr={@target_attr}
      thumb={@thumb}
      variant={@variant}
    />
    """
  end

  # The event name as it is, a `%JS{}` as the JSON the hook runs (`data-lu-on-change` starting with `[`).
  defp on_change(nil), do: nil
  defp on_change(event) when is_binary(event), do: event
  defp on_change(%Phoenix.LiveView.JS{} = js), do: LedgerUI.Helpers.js_json(js)

  defp on_change(other),
    do:
      raise(
        ArgumentError,
        "color_picker on_change expects an event name or a %Phoenix.LiveView.JS{}, got: #{inspect(other)}"
      )

  defp picker_body(assigns) do
    changed0 = assigns.__changed__
    {h, s, v, a} = assigns.hsv

    assigns =
      assigns
      |> assign(:h, h)
      |> assign(:s, s)
      |> assign(:v, v)
      |> assign(:a, a)
      |> assign(:ph, assigns.on_change)
      |> assign(:swatch_cls_row, [
        "cursor-pointer border-0 shadow-[inset_0_0_0_1px_rgba(0,0,0,.08)] disabled:cursor-not-allowed",
        assigns.row_cls
      ])

    assigns =
      settle(assigns, changed0,
        h: [:hsv],
        s: [:hsv],
        v: [:hsv],
        a: [:hsv],
        ph: [:on_change],
        swatch_cls_row: [:row_cls]
      )

    ~H"""
    <div
      id={@id}
      data-part="color-picker"
      phx-hook="LedgerUI.ColorPicker"
      role={@label_id && "group"}
      aria-labelledby={@label_id}
      class={[@root_cls, @class]}
      data-lu-on-change={@on_change}
      data-lu-target={@target_attr}
      data-lu-alpha={@alpha && @variant == "full" && ""}
      {@rest}
    >
      <input
        :if={@name}
        type="hidden"
        name={@name}
        value={@color}
        disabled={@disabled}
        data-color-value
      />
      <%= if @variant in ["full", "compact"] do %>
        <div data-part="color-picker-controls" class="flex w-full flex-col gap-2.5">
          <div
            data-part="color-picker-area"
            class="relative h-[120px] cursor-crosshair touch-none rounded-md"
            role="slider"
            tabindex="0"
            aria-label={@l.color_area}
            aria-valuetext={
              @l.color_area_text
              |> String.replace("%{s}", to_string(@s))
              |> String.replace("%{v}", to_string(@v))
            }
            style={"background:linear-gradient(to top,#000,transparent),linear-gradient(to right,#fff,hsl(#{@h} 100% 50%))"}
            data-area
          >
            <i
              class={[
                @thumb,
                @loop && @variant == "compact" && "animate-[mo-svpick_6s_ease-in-out_infinite]"
              ]}
              style={"left:#{@s}%;top:#{100 - @v}%"}
            ></i>
          </div>
          <div
            data-part="color-picker-hue"
            class="relative h-2.5 cursor-pointer touch-none rounded-[5px] bg-[linear-gradient(90deg,red,#ff0,lime,cyan,blue,#f0f,red)]"
            role="slider"
            tabindex="0"
            aria-label={@l.color_hue}
            aria-valuemin="0"
            aria-valuemax="360"
            aria-valuenow={@h}
            data-hue
          >
            <i
              class={[@thumb, "-top-0.5 -ml-[7px]"]}
              style={"left:#{Float.round(@h / 360 * 100, 1)}%"}
            ></i>
          </div>
          <div
            :if={@alpha}
            data-part="color-picker-alpha"
            class="relative h-2.5 cursor-pointer touch-none rounded-[5px]"
            role="slider"
            tabindex="0"
            aria-label={@l.color_alpha}
            aria-valuemin="0"
            aria-valuemax="100"
            aria-valuenow={@a}
            style={"background:linear-gradient(90deg,transparent,#{String.slice(@color, 0, 7)}),repeating-conic-gradient(#ccc 0 25%,#fff 0 50%) 0 0/8px 8px"}
            data-alpha-track
          >
            <i class={[@thumb, "-top-0.5 -ml-[7px]"]} style={"left:#{@a}%"}></i>
          </div>
        </div>
        <.input
          :if={@variant == "full"}
          id={@id <> "-hex"}
          size="sm"
          prefix="#"
          value={@hex_text <> if(@alpha and @a < 100, do: String.slice(@color, 7, 2), else: "")}
          aria-label={@l.color_hex}
          disabled={@disabled}
        />
        <div
          :if={@swatches != [] and @variant == "full"}
          data-part="color-picker-swatches"
          class={["grid w-full gap-1.5", @grid_cls]}
          data-lu-single
          role="group"
          aria-label={@l.color_presets}
        >
          <.swatch :for={p <- @swatches} p={p} cls={@swatch_cls} on={@swatch_on} disabled={@disabled} />
        </div>
      <% end %>
      <%= if @variant == "row" do %>
        <div
          :if={@swatches != []}
          data-part="color-picker-swatches"
          class={[
            "inline-flex flex-wrap gap-2",
            @loop && "animate-[mo-sel_6s_cubic-bezier(.2,.8,.2,1)_infinite]"
          ]}
          data-lu-single
          role="group"
          aria-label={@l.color_presets}
        >
          <.swatch
            :for={{p, i} <- Enum.with_index(@swatches)}
            p={p}
            cls={[
              @swatch_cls_row,
              @loop && "animate-[mo-swsel_8s_infinite] [animation-delay:var(--dl)]"
            ]}
            on={@swatch_on}
            disabled={@disabled}
            style={@loop && "--dl:#{Float.round(i * 0.8, 1)}s"}
          />
        </div>
      <% end %>
      <%= if @variant == "swatches" do %>
        <div
          :if={@swatches != []}
          data-part="color-picker-swatches"
          class={["grid gap-1.5", @grid_8]}
          data-lu-single
        >
          <.swatch :for={p <- @swatches} p={p} cls={@swatch_cls} on={@swatch_on} disabled={@disabled} />
        </div>
        <%= if @hex_field do %>
          <Form.field :if={@hex_label} as="label" label={@hex_label}>
            <.input
              id={@id <> "-hex"}
              size="sm"
              prefix="#"
              value={@hex_text}
              disabled={@disabled}
            />
          </Form.field>
          <.input
            :if={!@hex_label}
            id={@id <> "-hex"}
            size="sm"
            prefix="#"
            value={@hex_text}
            disabled={@disabled}
          />
        <% end %>
      <% end %>
    </div>
    """
  end

  attr :p, :map, required: true
  attr :cls, :any, required: true
  attr :on, :string, required: true
  attr :disabled, :boolean, default: false
  attr :style, :any, default: nil

  defp swatch(assigns) do
    ~H"""
    <button
      data-part="color-picker-swatch"
      aria-label={@p.hex}
      aria-pressed={to_string(@p.on)}
      class={[@cls, @on]}
      style={"background:" <> @p.hex <> if(@style, do: ";" <> @style, else: "")}
      type="button"
      disabled={@disabled}
    ></button>
    """
  end
end
