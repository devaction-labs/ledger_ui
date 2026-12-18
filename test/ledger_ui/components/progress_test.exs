defmodule LedgerUI.Components.ProgressTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Progress

  test "value is read against max, the colour enters as variables" do
    assigns = %{}
    html = rendered_to_string(~H|<.progress value={30} max={60} color="primary" />|)
    assert html =~ "width:50%"
    assert html =~ ~s(data-part="progress")
    assert html =~ "[--c:var(--color-accent)]"
    assert html =~ "h-(--hgt)"
    assert html =~ "[--hgt:6px]"
  end

  test "value is clamped" do
    assigns = %{}
    assert rendered_to_string(~H|<.progress value={140} />|) =~ "width:100%"
    assert rendered_to_string(~H|<.progress value={-5} />|) =~ "width:0%"
  end

  test "variant, size and label" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.progress value={10} variant="soft" size="sm" label="Upload" />|)

    assert html =~ "color-mix(in_oklab,var(--c)_55%,var(--lu-bg-panel))"
    assert html =~ "[--hgt:4px]"
    assert html =~ ~s(role="progressbar")
    assert html =~ ~s(aria-label="Upload")
    assert html =~ ~s(aria-valuenow="10")
  end

  test "gradient reads the accent scale" do
    assigns = %{}
    html = rendered_to_string(~H|<.progress value={10} variant="gradient" />|)
    assert html =~ "var(--lu-accent-300)"
  end

  test "xl draws the label inside the bar" do
    assigns = %{}
    html = rendered_to_string(~H|<.progress value={68} size="xl" label="68%" />|)
    assert html =~ ">68%</i>"
    assert html =~ "[--hgt:18px]"
    refute html =~ "aria-label"
  end

  test "indeterminate, shine, active and height" do
    assigns = %{}
    slide = rendered_to_string(~H|<.progress indeterminate />|)
    assert slide =~ "lu-ind"
    assert slide =~ "width:35%"

    shine = rendered_to_string(~H|<.progress indeterminate shine />|)
    assert shine =~ "width:100%"
    assert shine =~ "bg-transparent"

    assert rendered_to_string(~H|<.progress value={5} active />|) =~ "lu-stripes"
    assert rendered_to_string(~H|<.progress value={5} height="1.5" />|) =~ "[--hgt:6px]"
    # `height` wins over `size`
    assert rendered_to_string(~H|<.progress value={5} size="xl" height="1" />|) =~ "[--hgt:4px]"
  end

  test "progress_stack segments take the chart colours" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.progress_stack label="Sales">
        <:segment value={46} label="Counter" />
        <:segment value={54} color="c4" />
      </.progress_stack>
      """)

    assert html =~ "bg-chart-1"
    assert html =~ "bg-chart-4"
    assert html =~ "width:46%"
    assert html =~ "width:54%"
    assert html =~ ~s(title="Counter")
    assert html =~ ~s(role="img")
  end

  test "loop fills the bar up to the value, forever" do
    assigns = %{}
    html = rendered_to_string(~H|<.progress value={60} loop />|)
    assert html =~ "animate-[mo-fillw_5s_cubic-bezier(.4,0,.2,1)_infinite]"
    assert html =~ "--w:60%;width:60%"
    refute rendered_to_string(~H|<.progress value={60} />|) =~ "mo-fillw"
    refute rendered_to_string(~H|<.progress_bar value={60} indeterminate loop />|) =~ "mo-fillw"
    assert rendered_to_string(~H|<.progress_bar value={60} loop />|) =~ "mo-fillw"
  end

  describe "midone skin" do
    test "tray track and a 40% bar with a 90% border; the default colour takes the accent" do
      assigns = %{}
      html = rendered_to_string(~H|<.progress value={64} />|)
      assert html =~ "midone:bg-tray"
      assert html =~ "midone:[--c:var(--color-accent)]"

      assert html =~
               "midone:border-[color-mix(in_oklab,var(--c)_90%,transparent)] midone:bg-[color-mix(in_oklab,var(--c)_40%,transparent)]"

      ok = rendered_to_string(~H|<.progress value={64} color="success" />|)
      assert ok =~ "midone:[--c:var(--lu-pos)]"
      refute ok =~ "midone:[--c:var(--color-accent)]"
      gradient = rendered_to_string(~H|<.progress value={64} variant="gradient" />|)
      refute gradient =~ "midone:bg-[color-mix(in_oklab,var(--c)_40%"
    end

    test "the ring has the tray track, a thinner arc and a medium label" do
      assigns = %{}
      html = rendered_to_string(~H|<.progress_ring value={64} />|)

      assert html =~
               "midone:bg-[conic-gradient(color-mix(in_oklab,var(--ring,var(--lu-accent-500))_90%,transparent)"

      assert html =~ "var(--lu-bg-tray)_0)]"
      assert html =~ "midone:size-[83.33%] midone:text-xs midone:font-medium"
    end
  end

  describe "Panelo defaults" do
    test "6px bar, bg-sunken track, accent fill" do
      assigns = %{}
      html = rendered_to_string(~H|<.progress value={40} />|)
      assert html =~ "[--hgt:6px]"
      assert html =~ "bg-sunken"
      assert html =~ "[--c:var(--lu-accent-500)]"
      refute html =~ "color-mix(in_oklab,var(--c)_14%"
    end

    test "size md is still the 8px bar" do
      assigns = %{}
      assert rendered_to_string(~H|<.progress value={40} size="md" />|) =~ "[--hgt:8px]"
    end

    test "stacked_bar: 6px, radius 3, 2px gap, solid tones" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.stacked_bar label="Pipeline">
          <:segment value={34} tone="blue" label="Lead" />
          <:segment value={26} tone="yellow" label="Proposta" />
          <:segment value={22} tone="neutral" label="Negociação" />
          <:segment value={18} tone="green" label="Fechado" />
        </.stacked_bar>
        """)

      assert html =~ "h-1.5 gap-0.5 overflow-hidden rounded-[3px]"
      assert html =~ "rounded-[3px]"
      assert html =~ "bg-tone-blue-solid"
      assert html =~ "bg-tone-yellow-solid"
      assert html =~ "bg-ink/20"
      assert html =~ "bg-tone-green-solid"
      assert html =~ "width:34%"
      assert html =~ ~s(aria-label="Pipeline")
    end

    test "progress_stack still takes the chart colours" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.progress_stack>
          <:segment value={60} />
          <:segment value={40} color="c3" />
        </.progress_stack>
        """)

      assert html =~ "bg-chart-1"
      assert html =~ "bg-chart-3"
    end

    test "progress_row: name, bar, note and amount" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.progress_row label="Lead" value={100} note="248 negócios" amount="R$ 694.400" />|
        )

      assert html =~ "w-[140px]"
      assert html =~ "Lead"
      assert html =~ "248 negócios"
      assert html =~ "R$ 694.400"
      assert html =~ ~s(data-part="progress")
      assert html =~ "width:100%"
    end

    test "progress_row with an inner block takes the stacked bar" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.progress_row label="Funil">
          <.stacked_bar><:segment value={50} tone="blue" /></.stacked_bar>
        </.progress_row>
        """)

      assert html =~ "progress-stack"
      refute html =~ ~s(data-part="progress")
    end

    test "ring with segments: 28px SVG, one arc per segment, offsets accumulate" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.progress_ring
  size="xs"
  segments={[
    %{value: 40, tone: "blue"},
    %{value: 35, tone: "yellow"},
    %{value: 15, tone: "green"}
  ]}
/>|)

      assert html =~ ~s(viewBox="0 0 28 28")
      assert html =~ "size-7"
      assert length(Regex.scan(~r/data-part="progress-ring-arc"/, html)) == 3
      assert html =~ ~s(stroke-dasharray="27.65 69.12")
      assert html =~ ~s(stroke-dashoffset="0.00")
      assert html =~ ~s(stroke-dashoffset="-27.65")
      assert html =~ "text-tone-blue-solid"
      assert html =~ "text-tone-yellow-solid"
      assert html =~ "text-tone-green-solid"
      assert html =~ ~s(role="progressbar")
    end

    test "ring xs with only a value is one accent arc; the other sizes keep the conic ring" do
      assigns = %{}
      xs = rendered_to_string(~H|<.progress_ring size="xs" value={62} />|)
      assert xs =~ "text-accent-500"
      assert length(Regex.scan(~r/data-part="progress-ring-arc"/, xs)) == 1
      md = rendered_to_string(~H|<.progress_ring value={62} />|)
      assert md =~ "conic-gradient"
      refute md =~ "<svg"
    end
  end
end
