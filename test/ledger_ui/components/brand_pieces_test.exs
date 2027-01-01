defmodule LedgerUI.Components.BrandPiecesTest do
  # #358 to #364: the brand gradient, the hatched and framed bars, the capsule columns, the line chart with the axis at
  # the end, the menu with its groups in cards, the button with a circle and the strip of figures with tags.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI
  import LedgerUI.DiffCase, only: [each_source: 3]
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp render(fun, assigns), do: fun.(Map.put(assigns, :__changed__, nil)) |> rendered_to_string()
  defp parts(html, part), do: length(String.split(html, ~s(data-part="#{part}"))) - 1

  # -- button ---------------------------------------------------------------------------------

  @button %{
    variant: "solid",
    trailing_style: "plain",
    leading_style: "plain",
    circle_tone: "auto",
    justify: "center",
    size: "md",
    shape: nil,
    icon: "plus",
    trailing: "arrow-right"
  }
  defp t_button(assigns) do
    ~H"""
    <.button
      variant={@variant}
      trailing_style={@trailing_style}
      leading_style={@leading_style}
      circle_tone={@circle_tone}
      justify={@justify}
      size={@size}
      shape={@shape}
      icon={@icon}
      trailing_icon={@trailing}
    >Save</.button>
    """
  end

  test "button: the brand variant and the circle of the icon" do
    plain = render(&t_button/1, @button)
    refute plain =~ "button-circle"
    refute plain =~ "fill-brand"

    assert render(&t_button/1, %{@button | variant: "brand"}) =~ "bg-fill-brand"
    assert parts(render(&t_button/1, %{@button | trailing_style: "circle"}), "button-circle") == 1

    both = %{@button | trailing_style: "circle", leading_style: "circle"}
    assert parts(render(&t_button/1, both), "button-circle") == 2
  end

  test "button: every new attribute is a source" do
    each_source(&t_button/1, @button,
      variant: "brand",
      trailing_style: "circle",
      leading_style: "circle",
      justify: "between"
    )

    circle = %{@button | trailing_style: "circle"}

    each_source(&t_button/1, circle,
      circle_tone: "brand",
      variant: "outline",
      size: "sm",
      shape: "pill",
      justify: "between"
    )
  end

  # -- segmented ------------------------------------------------------------------------------

  @segmented %{style: "default", value: "a"}
  defp t_segmented(assigns) do
    ~H|<.segmented id="s" selected_style={@style} value={@value} options={[{"A", "a"}, {"B", "b"}]} />|
  end

  test "segmented: selected_style" do
    refute render(&t_segmented/1, @segmented) =~ "fill-brand"
    html = render(&t_segmented/1, %{@segmented | style: "brand"})
    assert html =~ "bg-fill-brand"
    assert html =~ ~s(data-lu-selected="brand")
    each_source(&t_segmented/1, @segmented, style: "brand", value: "b")
    each_source(&t_segmented/1, %{@segmented | style: "brand"}, style: "default", value: "b")
  end

  # -- bars -----------------------------------------------------------------------------------

  @bars %{pattern: nil, marker: false, track: "default", variant: nil}
  defp t_bars(assigns) do
    ~H"""
    <.progress value={40} pattern={@pattern} marker={@marker} track={@track} />
    <.progress_stack pattern={@pattern} marker={@marker} track={@track}>
      <:segment value={40} tone="brand" />
      <:segment value={20} tone="green" />
    </.progress_stack>
    <.segment_bar
      segments={[%{value: 4, tone: "brand"}, %{value: 2, tone: "warn"}]}
      pattern={@pattern}
      marker={@marker}
      track={@track}
    />
    """
  end

  test "progress, progress_stack and segment_bar: pattern, marker and track" do
    plain = render(&t_bars/1, @bars)
    refute plain =~ "repeating-linear-gradient"
    full = render(&t_bars/1, %{@bars | pattern: "hatched", marker: true, track: "framed"})
    assert full =~ "repeating-linear-gradient"
    each_source(&t_bars/1, @bars, pattern: "hatched", marker: true, track: "framed")
  end

  # -- bar chart ------------------------------------------------------------------------------

  @columns %{
    shape: "round",
    pattern: nil,
    marker: false,
    highlight_tone: nil,
    rest_tone: nil,
    wide: false,
    reference: nil,
    highlight: 1,
    value_labels: false
  }
  defp t_columns(assigns) do
    ~H"""
    <.bar_chart
      values={[10, 30, 20]}
      labels={~w(a b c)}
      shape={@shape}
      pattern={@pattern}
      marker={@marker}
      highlight={@highlight}
      highlight_tone={@highlight_tone}
      highlight_wide={@wide}
      rest_tone={@rest_tone}
      reference={@reference}
      value_labels={@value_labels}
    />
    """
  end

  test "bar_chart: the reference line is on the scale of the bars and keeps its label" do
    refute render(&t_columns/1, @columns) =~ "bar-chart-reference"
    html = render(&t_columns/1, %{@columns | reference: %{value: 15, label: "Average 15"}})
    assert parts(html, "bar-chart-reference") == 1
    assert html =~ "Average 15"

    # the top of the scale is 100 (the highest value is lower)
    assert html =~ "bottom:15%"

    two = [%{value: 15, label: "A"}, %{value: 5, label: "B"}]
    assert parts(render(&t_columns/1, %{@columns | reference: two}), "bar-chart-reference") == 2
  end

  test "bar_chart: a reference stretches the scale, and is left out of a scale the caller fixed" do
    assigns = %{}

    free =
      rendered_to_string(
        ~H|<.bar_chart values={[100, 200]} reference={%{value: 400, label: "T"}} />|
      )

    assert free =~ "bottom:100%"
    assert free =~ "height:50%"

    fixed =
      rendered_to_string(
        ~H|<.bar_chart values={[10, 20]} max={100} reference={%{value: 150, label: "T"}} />|
      )

    refute fixed =~ "bar-chart-reference"
  end

  test "progress_stack: an empty segment has no mark, the first with a value has it" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.progress_stack marker>
        <:segment value={0} marker />
        <:segment value={40} />
      </.progress_stack>
      """)

    only_empty =
      rendered_to_string(~H"""
      <.progress_stack marker>
        <:segment value={0} marker />
      </.progress_stack>
      """)

    assert html =~ "min-w-3"
    refute only_empty =~ "min-w-3"
  end

  test "line_chart: with the box, a label with no room stays in the SVG, hidden" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.line_chart
        id="n"
        width={120}
        axis_width={46}
        x_focus="box"
        pin={0}
        labels={["January 2026", "February 2026", "March 2026"]}
        series={[%{label: "A", values: [1, 2, 3]}]}
      />
      """)

    assert parts(html, "line-chart-x-label") == 3
    assert length(String.split(html, "display:none")) - 1 >= 2
    assert html =~ ~r/data-state="on"[^>]*data-i="0"/
  end

  test "bar_chart: every new attribute is a source" do
    changes = [
      shape: "capsule",
      pattern: "hatched",
      marker: true,
      highlight_tone: "brand",
      rest_tone: "ghost",
      wide: true,
      reference: %{value: 15, label: "A"}
    ]

    each_source(&t_columns/1, @columns, changes)

    capsule = %{@columns | shape: "capsule", highlight_tone: "brand", value_labels: true}

    each_source(
      &t_columns/1,
      capsule,
      Keyword.delete(changes, :shape)
      |> Keyword.put(:highlight, 2)
      |> Keyword.put(:highlight_tone, nil)
    )
  end

  # -- line chart -----------------------------------------------------------------------------

  @line %{side: "start", focus: "text", pin: 3, stroke: nil, area: true}
  defp t_line(assigns) do
    ~H"""
    <.line_chart
      id="l"
      width={400}
      labels={["jan", "", "feb", "", "mar"]}
      axis_side={@side}
      x_focus={@focus}
      pin={@pin}
      series={[%{label: "A", values: [1, 2, 3, 2, 4], stroke: @stroke, area: @area}]}
    />
    """
  end

  test "line_chart: the axis at the end, the box on the period of the point, the brand stroke" do
    plain = render(&t_line/1, @line)
    refute plain =~ "axis_end"
    refute plain =~ "line-chart-x-box"
    refute plain =~ "linearGradient"

    assert render(&t_line/1, %{@line | side: "end"}) =~ "axis_end"

    boxed = render(&t_line/1, %{@line | focus: "box"})
    assert parts(boxed, "line-chart-x-box") == 1
    # point 3 has no label: the box is on "feb", the last one before it
    assert boxed =~
             ~r/<text[^>]*data-i="2"[^>]*data-state="on"|<text[^>]*data-state="on"[^>]*data-i="2"/

    brand = render(&t_line/1, %{@line | stroke: "brand"})
    assert brand =~ ~s(id="l-brand-stroke")
    assert brand =~ "stroke:url(#l-brand-stroke)"
    assert brand =~ "url(#l-brand-area)"
  end

  test "line_chart: every new attribute is a source" do
    each_source(&t_line/1, @line, side: "end", focus: "box", stroke: "brand", area: false)

    each_source(&t_line/1, %{@line | focus: "box", stroke: "brand"},
      pin: 0,
      side: "end",
      area: %{opacity: 0.1}
    )
  end

  # -- kpi strip ------------------------------------------------------------------------------

  @strip %{surface: "panel", position: "value", style: "text", cols: "4", trend: nil}
  defp t_strip(assigns) do
    ~H"""
    <.kpi_strip
      surface={@surface}
      delta_position={@position}
      delta_style={@style}
      cols={@cols}
      items={[%{label: "Income", value: "10", delta: "+1%", delta_tone: "warn", trend: @trend}]}
    />
    """
  end

  test "kpi_strip: the pill has an arrow only with a trend" do
    pill = %{@strip | style: "pill"}
    assert render(&t_strip/1, @strip) =~ "<svg"
    refute render(&t_strip/1, pill) =~ "<svg"
    assert render(&t_strip/1, %{pill | trend: "up"}) =~ "<svg"
    assert render(&t_strip/1, pill) =~ "bg-warn-soft"
  end

  test "kpi_strip: the change is drawn once, in the line of the label" do
    html = render(&t_strip/1, %{@strip | position: "label"})
    assert parts(html, "kpi-delta") == 1
    [before, _] = String.split(html, ~s(data-part="kpi-value"))
    assert before =~ ~s(data-part="kpi-delta")

    each_source(&t_strip/1, @strip,
      surface: "sunken",
      position: "label",
      style: "pill",
      cols: "2"
    )
  end

  # -- sidebar --------------------------------------------------------------------------------

  @nav [
    %{
      group: "Overview",
      collapsible: true,
      items: [
        %{label: "Finance", icon: "home", navigate: "/f"},
        %{label: "Entries", icon: "invoice", navigate: "/e", count: 5, badge_tone: "warn"},
        %{label: "Invest", icon: "chart", navigate: "/i", badge: "+1.5%", badge_tone: "pos"}
      ]
    },
    %{group: "More", items: [%{label: "Files", icon: "file", navigate: "/d", count: 2}]}
  ]
  @side %{
    format: "sections",
    group: "plain",
    active: "raised",
    size: "sm",
    card: false,
    nav: @nav,
    active_link: false
  }
  defp t_side(assigns) do
    ~H"""
    <.sidebar
      id="m"
      format={@format}
      group_style={@group}
      active_style={@active}
      item_size={@size}
      active_link={@active_link}
      brand={%{name: "Old"}}
      nav={@nav}
      current="/f"
    >
      <:brand_card :if={@card} name="Casa" tag="Finance" label="Cash" value="$ 10" />
    </.sidebar>
    """
  end

  for format <- ~w(sections tree nested aurora) do
    test "sidebar #{format}: a card for each group and the brand card in place of the brand" do
      base = %{@side | format: unquote(format)}
      plain = render(&t_side/1, base)
      refute plain =~ "sidebar-brand-card"
      refute plain =~ "sidebar-group-card"
      assert plain =~ "Old"

      html = render(&t_side/1, %{base | group: "card", card: true})
      box = if unquote(format) == "aurora", do: "sidebar-aurora-group", else: "sidebar-group-card"
      assert parts(html, box) == 2
      assert html =~ "before:bg-accent-500"
      assert parts(html, "sidebar-brand-card") == 1
      assert html =~ "$ 10"
      refute html =~ "Old"

      # the menu still opens and closes its groups and has one button to collapse at most
      assert html =~ ~s(data-lu-sb-group="Overview")
      toggles = length(String.split(html, "data-lu-sb-toggle")) - 1
      assert toggles == if(unquote(format) in ~w(tree aurora), do: 1, else: 0)
    end

    test "sidebar #{format}: every new attribute is a source" do
      base = %{@side | format: unquote(format)}
      each_source(&t_side/1, base, group: "card", active: "brand", size: "lg", card: true)
    end

    test "sidebar #{format}: badge_tone draws a tag, once" do
      html = render(&t_side/1, %{@side | format: unquote(format)})
      assert parts(html, "sidebar-item-tag") == 2
      assert html =~ ~s(data-tone="warn")
      assert html =~ "+1.5%"
      # the plain count of the last group is the only one
      assert parts(html, "sidebar-item-count") == 1
      refute html =~ ~s(data-part="sidebar-aurora-alert")
      refute html =~ ~s(data-part="sidebar-item-badge")
    end
  end

  test "sidebar: groups in cards keep active_link, and the other formats raise" do
    html = render(&t_side/1, %{@side | group: "card", active_link: true})
    assert parts(html, "sidebar-group-card") == 2
    assert html =~ "LedgerUI.ActiveLink"

    for format <- ~w(rail card midone) do
      assert_raise ArgumentError, ~r/group_style/, fn ->
        render(&t_side/1, %{@side | format: format, group: "card"})
      end
    end
  end

  test "sidebar: badge_tone as an attribute of <:item>" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.sidebar id="m">
        <:item navigate="/a" icon="home" count={3} badge_tone="neutral">A</:item>
      </.sidebar>
      """)

    assert html =~ ~s(data-tone="neutral")
  end
end
