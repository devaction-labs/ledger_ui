defmodule LedgerUI.Components.ToastTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Toast

  alias LedgerUI.Components.Toast
  alias Phoenix.LiveView.{JS, Socket}

  defp socket, do: %Socket{assigns: %{flash: %{}, __changed__: %{}}}

  describe "toaster" do
    test "renders static toasts given in the block inside the stack" do
      assigns = %{}
      html = rendered_to_string(~H|<.toaster>
  <div id="t1">hi</div>
</.toaster>|)
      assert html =~ ~r/data-part="toast-stack".*<div id="t1">hi<\/div>/s
    end

    test "renders the hook, the position and an empty client-owned stack" do
      assigns = %{}
      html = rendered_to_string(~H|<.toaster />|)
      assert html =~ ~s(id="ledger-toaster")
      assert html =~ ~s(phx-hook="LedgerUI.Toaster")
      assert html =~ ~s(data-pos="center-bottom")
      assert html =~ ~s(phx-update="ignore")
      assert html =~ ~s(data-part="toaster")
      assert html =~ "fixed inset-0"
      assert html =~ "pointer-events-none"
      refute html =~ "data-lu-flash"
    end

    test "the class strings of the toasts the hook draws travel in data-lu-cls" do
      assigns = %{}
      html = rendered_to_string(~H|<.toaster />|)
      [_, json] = Regex.run(~r/data-lu-cls="([^"]*)"/, html)

      cls =
        json |> String.replace("&quot;", "\"") |> String.replace("&amp;", "&") |> Jason.decode!()

      for key <-
            ~w(card light dark fail tile body close fill pct segs spinner buttons aura stoast act dot_ok st_auto st_set st_liquid st_queue close_timer),
          do: assert(Map.has_key?(cls, key), key)

      assert cls["card"] =~ "rounded-[12px]"
      refute cls["card"] =~ "rounded-[14px]"
      assert cls["aura"]["modes"]["spin"] =~ "overflow-hidden"
      assert cls["buttons"]["primary:outline"] =~ "[--c:var(--color-accent)]"
      assert cls["colors"]["success"] =~ "[--c:var(--lu-pos)]"
    end

    test "contained mode draws no fixed style and only non-default settings are rendered" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.toaster contained duration={8000} stack={false} invert persist_errors position="right-top" />|
        )

      refute html =~ "fixed inset-0"
      assert html =~ "overflow-hidden"
      assert html =~ "top-4 right-4"
      assert html =~ ~s(data-lu-duration="8000")
      assert html =~ ~s(data-lu-stack="false")
      assert html =~ ~s(data-lu-invert="true")
      assert html =~ ~s(data-lu-persist-errors="true")
      assert html =~ ~s(data-pos="right-top")
      refute html =~ "data-lu-timer"
    end

    test "reads put_toast and the standard flash messages" do
      flash = %{
        "info" => "Saved",
        "error" => "Boom",
        "ledger_toast" => Jason.encode!([%{"title" => "Hi", "_k" => "k1"}])
      }

      assigns = %{flash: flash}
      html = rendered_to_string(~H|<.toaster flash={@flash} />|)
      [_, json] = Regex.run(~r/data-lu-flash="([^"]*)"/, html)

      list =
        json
        |> Phoenix.HTML.html_escape()
        |> then(fn _ -> String.replace(json, "&quot;", "\"") end)
        |> Jason.decode!()

      assert Enum.map(list, & &1["title"]) |> Enum.sort() == ["Boom", "Hi", "Saved"]
      assert Enum.find(list, &(&1["title"] == "Boom"))["kind"] == "error"
    end
  end

  describe "toaster: formats, positions and the queue" do
    test "max_visible and the position of each format are rendered only when set" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.toaster max_visible={2} status_position="center-bottom" card_position="right-top" />|
        )

      assert html =~ ~s(data-lu-max-visible="2")
      assert html =~ ~s(data-lu-status-position="center-bottom")
      assert html =~ ~s(data-lu-card-position="right-top")

      html = rendered_to_string(~H|<.toaster />|)
      refute html =~ "data-lu-max-visible"
      refute html =~ "data-lu-status-position"
      refute html =~ "data-lu-card-position"
    end

    test "anchor, offset_x and offset_top are rendered only when set" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.toaster anchor="[data-part=shell-main]" offset_x={24} offset_top={84} />|
        )

      assert html =~ ~s(data-lu-anchor="[data-part=shell-main]")
      assert html =~ ~s(data-lu-offset-x="24")
      assert html =~ ~s(data-lu-offset-top="84")

      html = rendered_to_string(~H|<.toaster />|)
      refute html =~ "data-lu-anchor"
      refute html =~ "data-lu-offset"
    end

    test "the pill is a light surface with a border, from tokens: no loose colour in the classes the hook draws" do
      cls = LedgerUI.Components.Toast.hook_classes()

      for key <-
            ~w(stoast msg act act_ghost st_pct dot_ok dot_err dot_warn st_set st_auto st_liquid st_queue close close_timer) do
        refute cls[key] =~ ~r/#[0-9a-fA-F]{3,8}|rgba?\(255|rgb\(255/, key
      end

      assert cls["stoast"] =~ "bg-panel"
      assert cls["stoast"] =~ "border-line-strong"
      refute cls["stoast"] =~ "bg-tip"
      assert cls["dot_warn"] =~ "bg-warn"
      assert cls["st_liquid"] =~ "motion-reduce:before:animate-none"
      assert cls["stack"]["kids"] =~ "motion-reduce:[&>*]:animate-none"
    end
  end

  describe "server API: formats and updates" do
    test "kind picks the format, status the queue ring, progress is the value" do
      s =
        send_toast(socket(), "Importing **orders.csv**",
          id: "imp",
          kind: :status,
          status: :queue,
          progress: 40
        )

      [["ledger:toast", payload]] = s.private.live_temp.push_events

      assert %{
               "op" => "show",
               "id" => "imp",
               "kind" => "status",
               "status" => "queue",
               "value" => 40,
               "title" => "Importing **orders.csv**"
             } = payload

      refute Map.has_key?(payload, "progress")

      s = send_toast(socket(), "x", kind: :card, description: "d")
      [["ledger:toast", payload]] = s.private.live_temp.push_events
      assert %{"kind" => "card", "description" => "d"} = payload
    end

    test "update_toast takes progress and replace" do
      s =
        socket()
        |> update_toast("imp", progress: 64)
        |> update_toast("imp", replace: true, kind: :status, color: :success, title: "Done")

      [["ledger:toast", replace], ["ledger:toast", merge]] = s.private.live_temp.push_events
      assert %{"op" => "update", "id" => "imp", "value" => 64} = merge
      refute Map.has_key?(merge, "replace")

      assert %{"op" => "update", "replace" => true, "kind" => "status", "color" => "success"} =
               replace
    end

    test "put_toast carries the format and progress through the flash" do
      s = put_toast(socket(), "Saved **x**", kind: :card, description: "d", progress: 100)
      [item] = s.assigns.flash |> Map.fetch!("ledger_toast") |> Jason.decode!()
      assert %{"kind" => "card", "value" => 100, "title" => "Saved **x**"} = item
    end

    test "show_toast carries the same payload to the browser" do
      js = show_toast("Hi **you**", kind: :status, progress: 10)
      assert [["dispatch", %{detail: %{"kind" => "status", "value" => 10}}]] = js.ops
    end
  end

  describe "server API" do
    test "send_toast pushes a show event with a normalized payload" do
      s =
        send_toast(socket(), "Copied", color: :info, position: "center-top", duration: :infinity)

      assert [["ledger:toast", payload]] = s.private.live_temp.push_events

      assert %{"op" => "show", "title" => "Copied", "color" => "info", "duration" => "infinity"} =
               payload

      assert payload["id"] =~ "toast-"
    end

    test "actions are normalized and unknown keys dropped" do
      js = JS.push("undo")

      s =
        send_toast(socket(), "x",
          kind: :success,
          bogus: 1,
          actions: [
            [label: "Undo", event: "undo", value: %{id: 1}, js: js, variant: :solid, nope: 1]
          ]
        )

      [["ledger:toast", payload]] = s.private.live_temp.push_events
      refute Map.has_key?(payload, "bogus")
      [action] = payload["actions"]

      assert %{"label" => "Undo", "event" => "undo", "variant" => "solid", "value" => %{id: 1}} =
               action

      assert is_binary(action["js"])
      refute Map.has_key?(action, "nope")
    end

    test "send_toast accepts only options with title" do
      s = send_toast(socket(), id: "x", kind: :loading, title: "Working…")
      [["ledger:toast", payload]] = s.private.live_temp.push_events
      assert %{"id" => "x", "kind" => "loading", "title" => "Working…"} = payload
    end

    test "update, dismiss and clear" do
      s = socket() |> update_toast("nfe", value: 64) |> dismiss_toast("nfe") |> clear_toasts()
      events = Enum.reverse(s.private.live_temp.push_events)
      ops = Enum.map(events, fn ["ledger:toast", p] -> p["op"] end)
      assert ops == ["update", "dismiss", "clear"]
      [["ledger:toast", update] | _] = events
      assert %{"id" => "nfe", "value" => 64} = update
    end

    test "put_toast accumulates in the socket flash" do
      s = socket() |> put_toast("One", color: "success") |> put_toast("Two")
      list = s.assigns.flash |> Map.fetch!("ledger_toast") |> Jason.decode!()
      assert Enum.map(list, & &1["title"]) == ["One", "Two"]
    end

    test "navigate/patch actions travel through put_toast, update_toast and show_toast" do
      s = put_toast(socket(), "Sent", action: [label: "View", navigate: "/orders/1"])
      [t] = s.assigns.flash |> Map.fetch!("ledger_toast") |> Jason.decode!()
      assert [%{"label" => "View", "navigate" => "/orders/1"}] = t["actions"]

      s = update_toast(socket(), "x", actions: [%{label: "Tab", patch: "/o?tab=1"}])

      assert [["ledger:toast", %{"actions" => [%{"patch" => "/o?tab=1"}]}]] =
               s.private.live_temp.push_events

      js = show_toast("x", action: %{label: "View", navigate: "/orders/1"})
      assert inspect(js) =~ ~s("navigate" => "/orders/1")

      bad = put_toast(socket(), "Sent", action: [label: "View", navigate: "javascript:1"])
      [t] = bad.assigns.flash |> Map.fetch!("ledger_toast") |> Jason.decode!()
      assert [%{"label" => "View"} = action] = t["actions"]
      refute Map.has_key?(action, "navigate")
    end

    test "put_toast on a conn goes through the flash" do
      conn =
        Plug.Test.conn(:get, "/")
        |> Plug.Test.init_test_session(%{})
        |> Phoenix.Controller.fetch_flash()
        |> put_toast("Saved", color: "success")

      assert [%{"title" => "Saved", "color" => "success"}] =
               conn.assigns.flash |> Map.fetch!("ledger_toast") |> Jason.decode!()
    end
  end

  describe "browser commands" do
    test "show_toast dispatches the event to the toaster" do
      assert %JS{
               ops: [
                 ["dispatch", %{event: "ledger:toast", to: "#ledger-toaster", detail: detail}]
               ]
             } =
               show_toast("Copied", color: "info")

      assert %{"op" => "show", "title" => "Copied", "color" => "info"} = detail
    end

    test "show_toast/3 chains and honours `to`" do
      js = show_toast(JS.push("x"), "Hi", to: "#other")
      assert [["push", _], ["dispatch", %{to: "#other"}]] = js.ops
      assert %JS{ops: [["dispatch", _]]} = show_toast(%JS{}, "Hi")
    end

    test "dismiss_toast as JS" do
      assert %JS{ops: [["dispatch", %{detail: %{"op" => "dismiss", "id" => "a"}}]]} =
               dismiss_toast("a")

      assert %JS{ops: [["push", _], ["dispatch", _]]} = dismiss_toast(JS.push("x"), "a")
    end
  end

  describe "toast_card" do
    test "a LiveView link in the action slot and status_toast's navigate/patch are live links" do
      assigns = %{}

      card =
        rendered_to_string(~H"""
        <.toast_card title="Sent">
          <:action><.link navigate="/orders/1">View</.link></:action>
        </.toast_card>
        """)

      assert card =~ ~s(data-phx-link="redirect")
      assert card =~ ~s(data-phx-link-state="push")

      pill =
        rendered_to_string(~H"""
        <.status_toast title="Sent" status="ok">
          <:action navigate="/orders/1">View</:action>
          <:action patch="/orders?tab=1">Tab</:action>
        </.status_toast>
        """)

      assert pill =~ ~s(data-phx-link="redirect")
      assert pill =~ ~s(data-phx-link="patch")
    end

    test "kind, tone, icon, description and close" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.toast_card
  kind="error"
  tone="dark"
  icon="x-circle"
  title="T"
  description="D"
  close_label="Fechar"
/>|)

      for c <- [
            ~s(data-part="toast-card"),
            "[--c:var(--lu-neg)]",
            "bg-panel",
            ~s(data-part="toast-title">T</b>),
            ~s(data-part="toast-description"),
            ~s(aria-label="Fechar"),
            ~s(data-part="toast-tile"),
            "bg-(--c-soft)"
          ],
          do: assert(html =~ c)

      refute html =~ "text-white"
    end

    test "the steps bar is a progressbar with an accessible name (the title)" do
      assigns = %{}
      html = rendered_to_string(~H|<.toast_card title="Importing" steps={4} step={2} />|)
      assert html =~ ~s(role="progressbar")
      assert html =~ ~s(aria-label="Importing")
      assert html =~ ~s(aria-valuenow="2")
    end

    test "progress states" do
      assigns = %{}
      run = rendered_to_string(~H|<.toast_card title="T" progress={42} />|)
      assert run =~ "scaleX(.42)"
      assert run =~ "42%"
      assert run =~ ~s(data-part="spinner")

      done =
        rendered_to_string(~H|<.toast_card title="T" progress={100} progress_state="done" />|)

      assert done =~ "[--c:var(--lu-pos)]"
      assert done =~ "transform:none"
      assert done =~ "100%"
      fail = rendered_to_string(~H|<.toast_card title="T" progress={10} progress_state="fail" />|)
      assert fail =~ "[--c:var(--lu-neg)]"
      assert fail =~ "bg-neg-soft"
      refute fail =~ ~s(data-part="spinner")
      refute fail =~ "toast-pct"
    end

    test "aura wraps the card; dismissible false drops the close button" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.toast_card title="T" aura="dual" aura_tone="ai" aura_width="lg" busy dismissible={false} />|
        )

      assert html =~ ~s(data-part="toast-aura")
      assert html =~ "var(--a2)_72%"
      assert html =~ "[--t1:var(--lu-ai-1)]"
      assert html =~ "[--w:2px]"
      assert html =~ "[--r:13px]"
      assert html =~ ~s(data-part="spinner")
      refute html =~ "toast-close"
    end

    test "actions and busy label" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.toast_card title="T" busy busy_label="Working">
          <:action><button>Go</button></:action>
        </.toast_card>
        """)

      assert html =~ "<button>Go</button>"
      assert html =~ ~s(aria-label="Working")
    end
  end

  describe "ghost action and the icon that fills" do
    test "action: (map or keyword) goes first in actions, variant travels as a string" do
      s =
        send_toast(socket(), "Cancelling",
          id: "u",
          status: :queue,
          action: %{label: "Undo", event: "undo", variant: :ghost}
        )

      assert [["ledger:toast", payload]] = s.private.live_temp.push_events
      assert [%{"label" => "Undo", "event" => "undo", "variant" => "ghost"}] = payload["actions"]
      refute Map.has_key?(payload, "action")

      s = send_toast(socket(), "x", action: [label: "View", href: "/n"], actions: [%{label: "B"}])

      assert [["ledger:toast", %{"actions" => [%{"label" => "View"}, %{"label" => "B"}]}]] =
               s.private.live_temp.push_events

      s =
        send_toast(socket(), "x",
          action: [label: "View", navigate: "/orders/7"],
          actions: [%{label: "Tab", patch: "/orders?tab=open"}]
        )

      assert [["ledger:toast", %{"actions" => [a, b]}]] = s.private.live_temp.push_events
      assert %{"navigate" => "/orders/7"} = a
      assert %{"patch" => "/orders?tab=open"} = b

      # only paths of this site: the rest is dropped from the action
      for bad <- [
            "javascript:alert(1)",
            "https://evil.example/x",
            "//evil.example",
            "/a\\b",
            "x/y",
            nil
          ] do
        s = send_toast(socket(), "x", action: [label: "Go", navigate: bad, patch: bad])
        assert [["ledger:toast", %{"actions" => [action]}]] = s.private.live_temp.push_events
        assert action == %{"label" => "Go"}, inspect(bad)
      end

      js = show_toast("x", action: %{label: "Hide", variant: :ghost})
      assert inspect(js) =~ ~s("variant" => "ghost")
    end

    test "status_toast draws a ghost action as text and the default as the full button" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.status_toast state="ok" title="t">
          <:action variant="ghost" id="g">Undo</:action>
          <:action id="f">View</:action>
        </.status_toast>
        """)

      [_, g, f] = String.split(html, "data-part=\"status-toast-action\"")
      assert g =~ "bg-transparent"
      refute f =~ "bg-transparent"

      assert rendered_to_string(
               ~H|<.status_toast state="ok" title="t" action="Hide" action_variant="ghost" />|
             ) =~
               "bg-transparent"

      refute rendered_to_string(
               ~H|<.status_toast state="ok" title="t" action="Hide" clamp={false} />|
             ) =~
               "bg-transparent"
    end

    test "the shapes of the icon a toast names travel with it, for the hook" do
      s = send_toast(socket(), "NF-e", kind: :card, icon: "layers", progress: 10)
      assert [["ledger:toast", payload]] = s.private.live_temp.push_events
      assert payload["icon_shapes"] =~ "<path"
      refute payload["icon_shapes"] =~ "<svg"
      refute Map.has_key?(normalize(title: "x"), "icon_shapes")
    end

    test "a card with icon and progress fills the tile instead of spinning" do
      assigns = %{}

      html = rendered_to_string(~H|<.toast_card title="NF-e" icon="check" progress={42} />|)
      assert html =~ ~s(data-part="toast-tile-fill")
      assert html =~ "transform:scaleY(.42)"
      assert html =~ "isolate"
      assert html =~ "motion-reduce:transition-none"
      refute html =~ ~s(data-part="spinner")

      no_icon = rendered_to_string(~H|<.toast_card title="NF-e" progress={42} />|)
      refute no_icon =~ "toast-tile-fill"

      done =
        rendered_to_string(
          ~H|<.toast_card title="NF-e" icon="check" progress={100} progress_state="done" />|
        )

      refute done =~ "toast-tile-fill"
    end
  end

  describe "status_toast" do
    test "states, percent and actions" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.status_toast state="run" percent={64}>
          Building <b>x</b>
          <:action ghost>Logs</:action>
          <:action patch="/logs" id="l">See</:action>
        </.status_toast>
        """)

      for c <- [
            ~s(data-part="status-toast"),
            ~s(role="status"),
            "--lu-stp:64%",
            "bg-panel",
            ~s(href="/logs"),
            "Building"
          ],
          do: assert(html =~ c)

      assigns = %{}

      assert rendered_to_string(~H|<.status_toast state="queue">q</.status_toast>|) =~
               "border-dashed"

      assert rendered_to_string(~H|<.status_toast state="run">q</.status_toast>|) =~
               "lu-st-fill"

      assert rendered_to_string(~H|<.status_toast state="ok">q</.status_toast>|) =~
               "bg-pos"

      assert rendered_to_string(~H|<.status_toast state="err">q</.status_toast>|) =~
               "bg-neg"
    end
  end

  describe "g10 loops" do
    test "toast_card progress_loop fills and counts by itself" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.toast_card icon="file" title="Importing" description="1,096 rows" progress_loop />|
        )

      assert html =~ "lu-fill_5s"
      assert html =~ "lu-pct_5s"
      assert html =~ "counter(n)"
      assert html =~ ~s(data-part="toast-pct")
      # the spinner stays, the tile does not fill
      assert html =~ ~s(data-part="spinner")
      refute html =~ "toast-tile-fill"
      refute rendered_to_string(~H|<.toast_card title="x" />|) =~ "lu-fill"
    end

    test "toast_loop stack piles three toasts, swap alternates two" do
      assigns = %{}

      stack =
        rendered_to_string(~H"""
        <.toast_loop>
          <:toast><.toast_card title="A" /></:toast>
          <:toast><.toast_card title="B" /></:toast>
          <:toast><.status_toast title="C" /></:toast>
        </.toast_loop>
        """)

      assert stack =~ ~s(data-mode="stack")
      assert stack =~ "lu-ts1_9s"
      assert stack =~ "lu-ts2_9s"
      assert stack =~ "lu-ts3_9s"

      swap =
        rendered_to_string(~H"""
        <.toast_loop mode="swap">
          <:toast><.toast_card title="Issuing" busy /></:toast>
          <:toast><.toast_card title="Done" kind="success" /></:toast>
        </.toast_loop>
        """)

      assert swap =~ ~s(data-mode="swap")
      assert swap =~ "lu-swapa_5s"
      assert swap =~ "lu-swapb_5s"
      assert swap =~ "Issuing" and swap =~ "Done"
    end
  end

  describe "fixed width, radius and Show more" do
    test "the card and the pill take the toast width token and a minimum height" do
      assigns = %{}
      card = rendered_to_string(~H|<.toast_card title="Saved" />|)
      pill = rendered_to_string(~H|<.status_toast state="ok" title="Saved" />|)

      assert card =~ "min-h-14"
      assert card =~ "rounded-[12px]"
      refute card =~ "rounded-[14px]"
      assert card =~ ~s(class="truncate" data-part="toast-title")
      assert pill =~ "w-(--lu-toast-w) flex-none max-[432px]:max-w-full"
      assert pill =~ "h-14"
      assert pill =~ "data-[expanded]:h-auto"
      refute pill =~ "min-h-11"
      assert pill =~ "box-border"
      assert pill =~ "rounded-[12px]"
      refute pill =~ "max-w-[440px]"
      assert hook_classes()["wrap"] =~ "w-(--lu-toast-w)"
      refute hook_classes()["wrap"] =~ "400px"
    end

    test "short and long text give the same width and the same fixed height (400 x 56)" do
      assigns = %{}
      short = rendered_to_string(~H|<.status_toast state="ok" title="Ok" />|)

      long =
        rendered_to_string(~H|<.status_toast
  state="ok"
  title="A very long message that would not fit in one line of the toast, and goes on and on"
/>|)

      for html <- [short, long] do
        assert html =~ "w-(--lu-toast-w)"
        assert html =~ "flex-none"
        assert html =~ "h-14"
        assert html =~ "text-[14px] leading-[19px]"
        assert html =~ "data-[expanded]:h-auto"
      end
    end

    test "the token and its utility are in the theme" do
      css = File.read!("assets/css/ledger_ui.css")
      assert css =~ "--lu-toast-w:400px"
      assert css =~ "@media (max-width: 432px) { :root { --lu-toast-w: calc(100vw - 32px); } }"
      assert css =~ "@utility w-toast { width: var(--lu-toast-w); }"
    end

    test "toast_card cuts the description in 2 lines by default and draws the button" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.toast_card id="t1" title="T" description="A long description">
  <:action>Undo</:action>
</.toast_card>|)

      assert html =~ ~s(data-part="toast-description" data-clamp="2")
      assert html =~ "line-clamp-2"
      assert html =~ "A long description"
      assert html =~ ~s(id="t1-more")
      assert html =~ ~s(data-part="toast-more")
      assert html =~ ~s(aria-expanded="false")
      assert html =~ ~s(phx-hook="LedgerUI.ToastMore")
      assert html =~ ~s(data-more="Show more")
      assert html =~ ~s(data-less="Show less")
      assert html =~ ~s(data-part="toast-actions")
      assert html =~ "[[data-clamped]:not([data-expanded])_&amp;]:hidden"
    end

    test "clamp takes the lines; false, nil or no description draw no cut and no button" do
      assigns = %{}
      three = rendered_to_string(~H|<.toast_card title="T" description="D" clamp={3} />|)
      assert three =~ ~s(data-clamp="3")
      assert three =~ "line-clamp-3"

      for html <- [
            rendered_to_string(~H|<.toast_card title="T" description="D" clamp={false} />|),
            rendered_to_string(~H|<.toast_card title="T" />|)
          ] do
        refute html =~ "data-clamp"
        refute html =~ "toast-more"
        refute html =~ "line-clamp"
      end
    end

    test "the button is in the language of the card" do
      assigns = %{}
      html = rendered_to_string(~H|<.toast_card title="T" description="D" locale="pt_BR" />|)
      assert html =~ ~s(data-more="Ver mais")
      assert html =~ ~s(data-less="Ver menos")

      html =
        rendered_to_string(
          ~H|<.toast_card title="T" description="D" more_label="Más" less_label="Menos" />|
        )

      assert html =~ ~s(data-more="Más")
    end

    test "an action slot gets no wrapper when there is none" do
      assigns = %{}
      refute rendered_to_string(~H|<.toast_card title="T" description="D" />|) =~ "toast-actions"
    end

    test "status_toast cuts its message and puts the button beside it" do
      assigns = %{}
      html = rendered_to_string(~H|<.status_toast id="s1" state="err" title="A long message" />|)
      assert html =~ ~s(data-part="status-toast-msg")
      assert html =~ ~s(data-clamp="2")
      assert html =~ "line-clamp-2"
      assert html =~ ~s(id="s1-more")
      assert html =~ ~s(phx-hook="LedgerUI.ToastMore")
      [msg, more] = String.split(html, ~s(data-part="toast-more"))
      assert msg =~ "A long message"
      refute more =~ "A long message"

      off = rendered_to_string(~H|<.status_toast state="err" title="M" clamp={false} />|)
      refute off =~ "toast-more"
      refute off =~ "data-clamp"
    end

    test "the board look is not cut" do
      assigns = %{}
      html = rendered_to_string(~H|<.status_toast look="board" title="T" description="D" />|)
      refute html =~ "toast-more"
    end

    test "the hook draws with the same classes and the toaster carries the labels" do
      cls = hook_classes()
      assert cls["clamp"]["2"] =~ "line-clamp-2"
      assert cls["more"] =~ "text-muted"
      assert cls["actions_hide"] == "[[data-clamped]:not([data-expanded])_&]:hidden"
      assigns = %{}

      assert rendered_to_string(~H|<.toaster id="t" more_label="Más" />|) =~
               ~s(data-lu-more-label="Más")

      refute rendered_to_string(~H|<.toaster id="t" />|) =~ "data-lu-more-label"
    end
  end

  describe "midone skin" do
    test "toast_card: popover surface, 3px bar tinted by the kind, no new element" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.toast_card kind="success" title="Saved" description="ok" />|)

      assert html =~ "midone:bg-popover"
      assert html =~ "midone:before:w-[3px]"
      assert html =~ "midone:before:bg-(--c)"
      assert html =~ "midone:rounded-lg"
      assert html =~ "--lu-pos"
    end

    test "status_toast keeps its pill and only rounds like the box" do
      assigns = %{}
      html = rendered_to_string(~H|<.status_toast title="Done" />|)
      assert html =~ "midone:rounded-lg"
      assert html =~ "bg-panel"
    end

    test "the browser-built toasts get the same classes, and the fixed width and clamp stay" do
      assert Toast.hook_classes()["card_bar"] =~ "midone:before:w-[3px]"
      assert Toast.hook_classes()["light"] =~ "midone:bg-popover"
      assert Toast.hook_classes()["wrap"] =~ "--lu-toast-w"
    end
  end

  describe "issues 259, 260, 261" do
    test "status_toast board: the addendum surface, and warn draws the warn dot" do
      assigns = %{}
      html = rendered_to_string(~H|<.status_toast look="board" state="warn" title="T" />|)

      for c <- [
            "bg-panel",
            "border-line-strong",
            "rounded-[12px]",
            "shadow-popover",
            "w-(--lu-toast-w)"
          ],
          do: assert(html =~ c, c)

      assert html =~ "bg-warn"
      assert html =~ "--lu-warn-soft"
      refute html =~ "bg-pos"
      ok = rendered_to_string(~H|<.status_toast look="board" state="ok" title="T" />|)
      assert ok =~ "bg-pos"
      err = rendered_to_string(~H|<.status_toast look="board" state="err" title="T" />|)
      assert err =~ "bg-neg"
    end

    test "the description renders **bold** as <b> and escapes the rest" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.toast_card kind="success" title="T" description="File **synced** <script>x</script> **open" />|
        )

      assert html =~ "<b>synced</b>"
      assert html =~ "&lt;script&gt;"
      refute html =~ "<script>"
      assert html =~ "**open"
      assert Toast.hook_classes()["desc_light"] =~ "[&_b]:font-semibold"
      assert Toast.hook_classes()["desc_light"] =~ "[&_b]:text-ink"

      board =
        rendered_to_string(~H|<.status_toast look="board" title="T" description="a **b** c" />|)

      assert board =~ "<b>b</b>"
    end

    test "the 3px bar only for the tones; the neutral card has none and the 14px padding" do
      assigns = %{}
      neutral = rendered_to_string(~H|<.toast_card kind="neutral" title="T" />|)
      refute neutral =~ "before:w-[3px]"
      refute neutral =~ "before:bg-(--c)"
      refute neutral =~ "ps-[27px]"
      assert neutral =~ "ps-3.5"

      for kind <- ~w(success error warning info primary) do
        assigns = %{kind: kind}
        html = rendered_to_string(~H|<.toast_card kind={@kind} title="T" />|)
        assert html =~ "before:w-[3px]", kind
        assert html =~ "ps-[27px]", kind
        refute html =~ "ps-3.5", kind
      end

      assert Toast.hook_classes()["card_flat"] == "ps-3.5"
      refute Toast.hook_classes()["card"] =~ "before:w-[3px]"
    end
  end

  describe "show more ids" do
    test "status toasts with slot messages and no title get distinct ids" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.status_toast state="run">Importando <b>a.csv</b></.status_toast>
        <.status_toast state="ok">Backup concluído</.status_toast>
        """)

      ids = Regex.scan(~r/id="(toast-more-[^"]+)"/, html) |> Enum.map(&List.last/1)
      assert length(ids) == 2
      assert ids == Enum.uniq(ids)
    end

    test "toast cards sharing a description but not a title get distinct ids" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.toast_card title="Um" description="Mesmo texto" />
        <.toast_card title="Dois" description="Mesmo texto" />
        """)

      ids = Regex.scan(~r/id="(toast-more-[^"]+)"/, html) |> Enum.map(&List.last/1)
      assert length(ids) == 2
      assert ids == Enum.uniq(ids)
    end
  end

  describe "Panelo look" do
    test "the card is white with a border, 12px corners and a 3px bar tinted by the kind" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.toast_card kind="success" title="Contato salvo" description="Leslie Andrade entrou em Leads." />|
        )

      assert html =~ "bg-panel"
      assert html =~ "border-line-strong"
      assert html =~ "rounded-[12px]"
      assert html =~ "shadow-popover"
      assert html =~ "before:w-[3px]"
      assert html =~ "before:bg-(--c)"
      refute html =~ "bg-tip"
      refute html =~ "blur"
    end

    test "tone dark no longer darkens the card: the same light surface, by tokens" do
      assigns = %{}
      html = rendered_to_string(~H|<.toast_card tone="dark" title="T" />|)
      assert html =~ "bg-panel"
      refute html =~ "bg-tip"
      refute html =~ "text-white"
    end

    test "no loose colour in the classes of the toasts the hook draws" do
      # `colors`, `aura` and `buttons` are the tables of other components (the colour kinds, the aura and the
      # button), shared with them; the toasts' own parts are all the rest.
      own = Map.drop(hook_classes(), ["colors", "aura", "buttons"])
      json = Jason.encode!(own)

      for loose <-
            ~w(#141514 #fff rgba(255,255,255 text-white white/ #4fc0ab #4cc985 #f0788b bg-tip) do
        refute json =~ loose, loose
      end
    end
  end
end
