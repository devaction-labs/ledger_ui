defmodule LedgerUI.Components.ConnectionBanner do
  @moduledoc """
  The notice of a lost connection. By default it is the silent reconnection of the Aurora shell: a
  small dark strip that only shows while `<html>` has `data-lu-offline`.

      <.connection_banner />
      <.connection_banner position="top" reconnecting_label="Sem conexão…" />

  The client (`ledger_ui/base.js`, part of `import {Hooks, DOM} from "ledger_ui"`) waits 3s after the
  connection drops before it writes `data-lu-offline="re"` ("Reconnecting…"), so a short drop shows
  nothing; when the server is back the attribute turns to `"on"` ("Connected") for 1.5s and goes
  away. No toaster needed.

  It is fixed at the bottom centre of the window (`position="top"`: the top); `position="inline"` leaves
  it where it is written, for a wrapper that places it (the foot of the main panel, for example). Put it
  inside the LiveView: its `phx-disconnected` / `phx-connected` bindings dispatch the `phx:disconnected`
  and `phx:connected` events the client also listens to. LiveView's own `.phx-error` /
  `.phx-client-error` classes are yours to leave unstyled.

  ## The immediate toast (`variant="toast"`)

  `variant="toast"` is the notice this component drew by default before the silent reconnection: as
  soon as the LiveView socket drops the toaster shows a `loading` toast with the ring of light
  (`aura`), and removes it when the socket is back. No grace period and no "connected" state.

      <.connection_banner variant="toast" />
      <.connection_banner variant="toast" title="Sem conexão" description="Tentando reconectar..." />

  `position="top"` or `"bottom"` puts that toast at the top or the bottom centre (the toaster's own place
  when omitted). Put it once in the root layout, next to the `<.toaster>` (it needs one on the page).
  It draws nothing by itself and has no JavaScript of its own: `phx-disconnected` runs `show_toast/2`
  and `phx-connected` runs `dismiss_toast/1` (see `LedgerUI.Components.Toast`). `title`, `description`
  and `color` are read only by this variant.

  ## Preview

  With `preview` it draws the strip of each state instead (for docs and design reviews; it has no
  behaviour): `state` is `off` (no connection), `re` (reconnecting, with a turning ring), `on`
  (connected) or `cycle` (the three in turn, in a 9s loop).

      <.connection_banner preview state="off" label="Sem conexão" />
      <.connection_banner preview state="cycle" />
  """
  use LedgerUI.Component

  import LedgerUI.Components.Toast, only: [show_toast: 2, dismiss_toast: 1]

  attr :id, :string, default: "ledger-connection-banner"
  attr :title, :string, default: nil, doc: "Only with `variant=\"toast\"` (and `preview`)."
  attr :description, :string, default: nil, doc: "Only with `variant=\"toast\"`."

  attr :color, :string,
    default: "warning",
    values: ~w(assistant primary secondary info success warning error),
    doc: "Only with `variant=\"toast\"`: the light of the ring."

  attr :variant, :string,
    default: "banner",
    values: ~w(banner toast),
    doc:
      "`banner` (default): the quiet strip, shown only under `[data-lu-offline]` (3s of grace, then \"reconnecting\" and \"connected\"). `toast`: a toast of the toaster, as soon as the socket drops."

  attr :position, :string,
    default: nil,
    values: [nil, "top", "bottom", "inline"],
    doc:
      "The strip is fixed at the `bottom` (default) or `top` centre, or `inline` (where it is written). With `variant=\"toast\"`: `top` (`center-top`) or `bottom` (`center-bottom`); the toaster's own when `nil`."

  attr :reconnecting_label, :string,
    default: nil,
    doc: "The text while reconnecting (not with `variant=\"toast\"`)."

  attr :connected_label, :string,
    default: nil,
    doc: "The text shown for 1.5s when the connection is back (not with `variant=\"toast\"`)."

  attr :preview, :boolean,
    default: false,
    doc: "Draw the strip of `state` where it is written (no hooks, no toast)."

  attr :state, :string,
    default: "off",
    values: ~w(off re on cycle),
    doc: "Only with `preview`: lost, reconnecting, connected, or all three in a loop."

  attr :label, :string,
    default: nil,
    doc: "Only with `preview`: the text of the strip (default by state; not for `cycle`)."

  attr :cycle_labels, :list,
    default: nil,
    doc: "Only with `preview` and `state=\"cycle\"`: the three texts, in order."

  attr :class, :any, default: nil
  attr :rest, :global

  @strip "flex items-center gap-2.5 rounded-[12px] px-3.5 py-[9px] text-[13.5px]"
  @states %{
    "off" => "bg-neg-soft text-neg",
    "re" => "bg-warn-soft text-warn",
    "on" => "bg-pos-soft text-pos",
    "cycle" => "animate-[mo-conn_9s_steps(1)_infinite] bg-neg-soft text-neg"
  }
  @cycle_span [
    "animate-[mo-connt_9s_steps(1)_infinite]",
    "animate-[mo-connt2_9s_steps(1)_infinite]",
    "animate-[mo-connt3_9s_steps(1)_infinite]"
  ]

  # variant="banner" (the default): hidden until an ancestor (the <html>) has data-lu-offline; "on" = connected again.
  # The strip is dark in both themes (`bg-tip`), so the dot reads the dark tokens (`data-theme="dark"`).
  @banner "hidden h-10 items-center gap-2.5 whitespace-nowrap rounded-[12px] bg-tip px-3.5 text-[13px] text-white in-data-[lu-offline]:flex"
  @banner_fixed "fixed left-1/2 z-[var(--ledger-z-toast,60)] -translate-x-1/2 shadow-lg"
  @banner_position %{
    nil => [@banner_fixed, "bottom-3"],
    "bottom" => [@banner_fixed, "bottom-3"],
    "top" => [@banner_fixed, "top-3"],
    "inline" => nil
  }

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def connection_banner(%{preview: true} = assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns,
        title: "connection_banner.title",
        description: "connection_banner.description",
        cycle_labels: {:list, "connection_banner.cycle"}
      )

    assigns =
      assigns
      |> assign(:strip_cls, [@strip, @states[assigns.state]])
      |> assign(:text, assigns.label || state_text(assigns))
      |> assign(:cycle, Enum.zip(@cycle_span, assigns.cycle_labels))

    # `text` also reads the process locale (`state_text/1` with no `locale`): it follows `locale`
    assigns =
      settle(assigns, changed0,
        strip_cls: [:state],
        text: [:label, :state, :locale],
        cycle: [:cycle_labels]
      )

    ~H"""
    <div data-part="connection-banner" role="status" class={[@strip_cls, @class]} {@rest}>
      <.icon :if={@state in ["off", "cycle"]} name="wifi" size="md" />
      <span
        :if={@state == "re"}
        data-part="connection-banner-ring"
        class="size-4 flex-none animate-[lu-spin_.9s_linear_infinite] rounded-full border-2 border-current border-r-transparent"
      ></span>
      <.icon :if={@state == "on"} name="check-circle" size="md" />
      <span :if={@state != "cycle"} data-part="connection-banner-text" class="block flex-1">{@text}</span>
      <span :if={@state == "cycle"} data-part="connection-banner-text" class="flex-1">
        <span :for={{anim, text} <- @cycle} class={["hidden", anim]}>{text}</span>
      </span>
    </div>
    """
  end

  def connection_banner(%{variant: "toast"} = assigns), do: toast_banner(assigns)

  def connection_banner(assigns) do
    assigns =
      I18n.texts(assigns,
        reconnecting_label: "connection_banner.re",
        connected_label: "connection_banner.on"
      )

    ~H"""
    <div
      id={@id}
      data-part="connection-banner"
      data-variant="banner"
      role="status"
      phx-disconnected={banner_js("phx:disconnected")}
      phx-connected={banner_js("phx:connected")}
      class={[banner_class(@position), @class]}
      {@rest}
    >
      <span
        data-part="connection-banner-dot"
        data-theme="dark"
        class="size-2 flex-none rounded-full bg-warn in-data-[lu-offline=on]:bg-pos"
      ></span><span
        data-part="connection-banner-text"
        data-state="re"
        class="in-data-[lu-offline=on]:hidden"
      >{@reconnecting_label}</span><span
        data-part="connection-banner-text"
        data-state="on"
        class="hidden in-data-[lu-offline=on]:block"
      >{@connected_label}</span>
    </div>
    """
  end

  # variant="toast": the notice before the silent reconnection (a toast as soon as the socket drops)
  defp toast_banner(assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns,
        title: "connection_banner.title",
        description: "connection_banner.description",
        cycle_labels: {:list, "connection_banner.cycle"}
      )

    assigns =
      assigns
      |> assign(
        :on_disconnected,
        show_toast(
          assigns.title,
          [
            id: assigns.id,
            kind: :loading,
            description: assigns.description,
            aura: true,
            aura_color: assigns.color,
            duration: :infinity
          ] ++ position_opt(assigns.position)
        )
      )
      |> assign(:on_connected, dismiss_toast(assigns.id))

    assigns =
      settle(assigns, changed0,
        on_disconnected: [:title, :description, :id, :color, :position],
        on_connected: [:id]
      )

    ~H"""
    <span
      id={@id}
      data-part="connection-banner"
      hidden
      phx-disconnected={@on_disconnected}
      phx-connected={@on_connected}
      {@rest}
    ></span>
    """
  end

  defp banner_class(position), do: [@banner, @banner_position[position]]

  # the window events ledger_ui/base.js listens to (the dispatch bubbles from the banner)
  defp banner_js(event), do: JS.dispatch(event)

  defp position_opt("top"), do: [position: "center-top"]
  defp position_opt("bottom"), do: [position: "center-bottom"]
  defp position_opt(_), do: []

  defp state_text(%{state: state, locale: locale}) when state in ["off", "re", "on"],
    do: I18n.t("connection_banner.#{state}", locale)

  defp state_text(_), do: nil
end
