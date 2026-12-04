defmodule LedgerUI.Components.ConnectionBannerTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.ConnectionBanner

  test "variant=\"toast\" draws nothing, binds disconnected/connected to the toaster" do
    assigns = %{}
    html = rendered_to_string(~H|<.connection_banner variant="toast" />|)
    assert html =~ ~s(id="ledger-connection-banner")
    assert html =~ ~s(data-part="connection-banner")
    assert html =~ "hidden"
    assert html =~ "phx-disconnected"
    assert html =~ "phx-connected"
    assert html =~ "Connection lost"
    assert html =~ "Trying to reconnect..."
    assert html =~ "ledger:toast"
    assert html =~ "warning"
  end

  test "variant=\"toast\": custom texts, colour and id" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.connection_banner
  variant="toast"
  id="cb"
  title="Sem conexão"
  description="Tentando"
  color="error"
/>|)

    assert html =~ "Sem conexão"
    assert html =~ "Tentando"
    assert html =~ "error"
    assert html =~ ~s(id="cb")
  end

  test "variant=\"toast\": position puts the toast at the top or the bottom centre" do
    assigns = %{}
    top = rendered_to_string(~H|<.connection_banner variant="toast" position="top" />|)
    bottom = rendered_to_string(~H|<.connection_banner variant="toast" position="bottom" />|)
    none = rendered_to_string(~H|<.connection_banner variant="toast" />|)
    assert top =~ "center-top"
    assert bottom =~ "center-bottom"
    refute none =~ "center-"
  end

  describe "silent reconnection (the default)" do
    test "the default HTML is the strip, the same as variant=\"banner\"; the toast is opt-in" do
      assigns = %{}
      html = rendered_to_string(~H|<.connection_banner />|)
      assert html == rendered_to_string(~H|<.connection_banner variant="banner" />|)
      assert html =~ ~s(data-variant="banner")
      assert html =~ "in-data-[lu-offline]:flex"
      refute html =~ "ledger:toast"

      toast = rendered_to_string(~H|<.connection_banner variant="toast" />|)
      assert toast =~ "<span"
      assert toast =~ "ledger:toast"
      refute toast =~ "data-variant"
      refute toast =~ "lu-offline"
    end

    test "a strip hidden until an ancestor has data-lu-offline, with both states" do
      assigns = %{}
      html = rendered_to_string(~H|<.connection_banner />|)
      doc = LazyHTML.from_fragment(html)

      root = LazyHTML.query(doc, ~s([data-part="connection-banner"]))
      assert LazyHTML.attribute(root, "id") == ["ledger-connection-banner"]
      assert LazyHTML.attribute(root, "data-variant") == ["banner"]
      assert LazyHTML.attribute(root, "role") == ["status"]
      [class] = LazyHTML.attribute(root, "class")
      classes = String.split(class)
      assert "hidden" in classes
      assert "in-data-[lu-offline]:flex" in classes
      assert "fixed" in classes
      assert "bottom-3" in classes
      assert "bg-tip" in classes

      [dot] =
        LazyHTML.attribute(LazyHTML.query(doc, ~s([data-part="connection-banner-dot"])), "class")

      assert dot =~ "bg-warn"
      assert dot =~ "in-data-[lu-offline=on]:bg-pos"

      re = LazyHTML.query(doc, ~s([data-part="connection-banner-text"][data-state="re"]))
      on = LazyHTML.query(doc, ~s([data-part="connection-banner-text"][data-state="on"]))
      assert LazyHTML.text(re) == "Reconnecting…"
      assert LazyHTML.attribute(re, "class") == ["in-data-[lu-offline=on]:hidden"]
      assert LazyHTML.text(on) == "Connected"
      assert LazyHTML.attribute(on, "class") == ["hidden in-data-[lu-offline=on]:block"]

      refute html =~ "ledger:toast"
    end

    test "the bindings dispatch the events base.js listens to" do
      assigns = %{}
      html = rendered_to_string(~H|<.connection_banner />|)

      root =
        html |> LazyHTML.from_fragment() |> LazyHTML.query(~s([data-part="connection-banner"]))

      [down] = LazyHTML.attribute(root, "phx-disconnected")
      [up] = LazyHTML.attribute(root, "phx-connected")

      assert [["dispatch", %{"event" => "phx:disconnected"}]] =
               Phoenix.json_library().decode!(down)

      assert [["dispatch", %{"event" => "phx:connected"}]] = Phoenix.json_library().decode!(up)
    end

    test "position: top, bottom or inline (not fixed)" do
      assigns = %{}
      top = rendered_to_string(~H|<.connection_banner position="top" />|)
      bottom = rendered_to_string(~H|<.connection_banner position="bottom" />|)
      inline = rendered_to_string(~H|<.connection_banner position="inline" />|)
      assert top =~ "top-3"
      refute top =~ "bottom-3"
      assert bottom =~ "bottom-3"
      refute inline =~ "fixed"
      refute inline =~ "bottom-3"
      assert inline =~ "in-data-[lu-offline]:flex"
    end

    test "texts: the labels given, or the locale" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.connection_banner
  reconnecting_label="Voltando"
  connected_label="Pronto"
  id="cb"
  class="mx-2"
/>|)

      assert html =~ "Voltando"
      assert html =~ "Pronto"
      assert html =~ ~s(id="cb")
      assert html =~ "mx-2"

      pt = rendered_to_string(~H|<.connection_banner locale="pt_BR" />|)
      assert pt =~ "Reconectando…"
      assert pt =~ "Conectado"
    end
  end
end
