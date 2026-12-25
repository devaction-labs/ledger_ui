defmodule LedgerUI.Components.IconTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Icon
  import ExUnit.CaptureLog

  doctest LedgerUI.Components.Icon

  test "renders hydrate-equivalent svg" do
    assigns = %{}
    html = rendered_to_string(~H|<.icon name="download" />|)

    assert html =~
             ~s(<svg class="inline flex-none fill-none stroke-current stroke-[1.75] [stroke-linecap:round] [stroke-linejoin:round] align-middle size-[18px]" viewBox="0 0 24 24" aria-hidden="true" data-icon="download"><path)

    assert String.ends_with?(html, "</svg>")
  end

  test "huge-pin-off renders without warning" do
    assigns = %{}

    log =
      capture_log(fn ->
        html = rendered_to_string(~H|<.icon name="huge-pin-off" />|)
        assert html =~ ~r/<svg [^>]*data-icon="pin-off"/
      end)

    refute log =~ "pin-off"
  end

  test "size, class and rest" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.icon name="check" size="sm" class="x" id="i1" aria-label="ok" />|)

    assert html =~ "size-3.5 x"
    assert html =~ ~s(" viewBox)
    assert html =~ ~s(id="i1")
    assert html =~ ~s(aria-label="ok")
  end

  test "huge-* names" do
    assigns = %{}
    assert resolve("huge-download-01") == "download"
    assert resolve("hugeicons:home") == "home"
    assert resolve("download") == "download"
    assert resolve("huge-zzz-99") == nil
    assert rendered_to_string(~H|<.icon name="huge-download-01" />|) =~ ~s(data-icon="download")
  end

  test "unknown renders nothing and warns" do
    assigns = %{}

    log =
      capture_log(fn ->
        assert rendered_to_string(~H|<.icon name="zzz" />|) == ""
      end)

    assert log =~ "icon not found"
  end

  test "boxed default: 36px round frame, transparent, line-strong ring, 20px ink-2 icon" do
    assigns = %{}
    html = rendered_to_string(~H|<.icon name="check" boxed />|)

    for cls <- [
          "size-9",
          "rounded-full",
          "bg-transparent",
          "text-ink-2",
          "border",
          "border-line-strong"
        ],
        do: assert(html =~ cls)

    assert html =~ "size-5"
    refute html =~ "bg-sunken"
  end

  test "boxed with tone and size" do
    assigns = %{}
    html = rendered_to_string(~H|<.icon name="check" boxed tone="success" box_size="lg" />|)

    assert html =~
             ~s(<span data-part="icon-box" class="inline-grid flex-none place-items-center border [&amp;&gt;svg]:size-5 size-12 rounded-full bg-pos-soft text-pos border-transparent")

    assert html =~ ~s(data-icon="check")
    html = rendered_to_string(~H|<.icon boxed box_size="30"><b>x</b></.icon>|)
    assert html =~ "width:30px;height:30px"
    assert html =~ "<b>x</b>"
  end

  test "sizes: sm, md, base (default), lg, xl" do
    for {size, cls} <- [
          {"sm", "size-3.5"},
          {"md", "size-4"},
          {"base", "size-[18px]"},
          {"lg", "size-[22px]"},
          {"xl", "size-7"}
        ] do
      assigns = %{size: size}
      assert rendered_to_string(~H|<.icon name="check" size={@size} />|) =~ cls
    end
  end

  test "icon dictionary is complete" do
    assert length(names()) == 143
  end

  test "boxed canvas tile: 32px, 10px corners, 18px icon; default radius unchanged" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.icon name="user" boxed box_size="32" box_radius="10" box_icon="18" />|
      )

    assert html =~ "rounded-[10px]"
    assert html =~ "[&amp;&gt;svg]:size-[18px]"
    assert html =~ "width:32px;height:32px"

    default = rendered_to_string(~H|<.icon name="user" boxed />|)
    assert default =~ "rounded-full"
    refute default =~ "rounded-[10px]"
  end

  test "more-h and more-v are filled circles of radius 1, not zero-length strokes (#308)" do
    assigns = %{}

    h = rendered_to_string(~H|<.icon name="more-h" />|)
    v = rendered_to_string(~H|<.icon name="more-v" />|)
    dot = fn x, y -> ~s(<circle cx="#{x}" cy="#{y}" r="1" fill="currentColor"/>) end

    assert h =~ dot.(6, 12) <> dot.(12, 12) <> dot.(18, 12)
    assert v =~ dot.(12, 6) <> dot.(12, 12) <> dot.(12, 18)
    refute h =~ "<path"
    refute v =~ "<path"
  end

  test "priv/icons.json and ledger.js draw more-h and more-v the same (#308)" do
    json = "priv/icons.json" |> File.read!() |> Jason.decode!()
    js = File.read!("priv/static/ledger.js")
    [_, dict] = Regex.run(~r/var ICONS = (\{.*?\});\n/s, js)
    icons = Jason.decode!(dict)

    for name <- ["more-h", "more-v"] do
      assert json[name] == icons[name]
      assert json[name] =~ "<circle"
    end
  end
end
