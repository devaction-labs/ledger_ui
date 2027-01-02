defmodule LedgerUI.Components.TabsTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Tabs

  defp norm(rendered) do
    rendered
    |> rendered_to_string()
    |> String.replace(~r/\s+/, " ")
    |> String.replace(~r/>\s+/, ">")
    |> String.replace(~r/\s+</, "<")
  end

  # the opening tag of the n-th element with `data-part`
  defp tag(html, part, n \\ 0) do
    ~r/<[a-z0-9]+[^>]*data-part="#{part}"[^>]*>/ |> Regex.scan(html) |> Enum.at(n) |> hd()
  end

  test "pill variant: rounded by default, shape=\"pill\" is fully round" do
    assigns = %{}

    rounded = norm(~H|<.tabs id="t" variant="pill">
  <:tab name="a">A</:tab>
</.tabs>|)
    pill = norm(~H|<.tabs id="t" variant="pill" shape="pill">
  <:tab name="a">A</:tab>
</.tabs>|)

    assert tag(rounded, "tab", 0) =~ "rounded-md"
    refute tag(rounded, "tab", 0) =~ "rounded-full"
    assert tag(pill, "tab", 0) =~ "rounded-full"
    refute tag(pill, "tab", 0) =~ ~r/[\s"]rounded-md/
  end

  test "variant, size, color and the first tab selected by default" do
    assigns = %{}

    html =
      norm(~H"""
      <.tabs id="t" variant="pill" size="xs" color="neutral">
        <:tab name="a">A</:tab>
        <:tab name="b">B</:tab>
      </.tabs>
      """)

    list = tag(html, "tabs-list")
    assert list =~ ~s(role="tablist")
    assert list =~ ~s(phx-hook="LedgerUI.Tabs")
    assert list =~ "gap-1"
    # pill, xs: 28px high, 12px font; the neutral selected tab is the ink one
    assert tag(html, "tab", 0) =~ "h-7"
    assert tag(html, "tab", 0) =~ "text-[12px]"
    assert tag(html, "tab", 0) =~ "data-[state=on]:bg-ink"
    assert tag(html, "tab", 0) =~ ~s(id="t-tab-a")
    assert tag(html, "tab", 0) =~ ~s(data-state="on")
    assert tag(html, "tab", 0) =~ ~s(aria-selected="true")
    refute tag(html, "tab", 1) =~ ~s(data-state="on")
    assert tag(html, "tab", 1) =~ ~s(aria-selected="false")
    refute html =~ ~r/[\s"]lu-/
  end

  test "selected, vertical, md size and the primary look by default" do
    assigns = %{}

    html =
      norm(~H"""
      <.tabs id="t" selected="b" orientation="vertical">
        <:tab name="a">A</:tab>
        <:tab name="b">B</:tab>
      </.tabs>
      """)

    list = tag(html, "tabs-list")
    assert list =~ "flex-col"
    assert list =~ "w-[180px]"
    assert list =~ "border-l"
    assert tag(html, "tab", 0) =~ "h-[34px]"
    assert tag(html, "tab", 1) =~ ~s(id="t-tab-b")
    assert tag(html, "tab", 1) =~ ~s(data-state="on")
    assert tag(html, "tab", 1) =~ "data-[state=on]:after:w-0.5"
    assert tag(html, "tabs-list") =~ ~s(aria-orientation="vertical")
  end

  test "all variants render" do
    assigns = %{}

    for v <- ~w(line boxed pill text segmented nav) do
      assigns = %{v: v}
      html = norm(~H|<.tabs id="t" variant={@v}>
  <:tab name="a">A</:tab>
</.tabs>|)
      assert tag(html, "tabs-list") =~ "flex"
      assert tag(html, "tab") =~ "data-[state=on]:"
    end

    assert tag(
             norm(~H|<.tabs id="t" variant="boxed">
  <:tab name="a">A</:tab>
</.tabs>|),
             "tabs-list"
           ) =~
             "bg-tray"

    assert tag(
             norm(~H|<.tabs id="t" variant="segmented">
  <:tab name="a">A</:tab>
</.tabs>|),
             "tabs-list"
           ) =~
             "border-line-strong"

    html = norm(~H|<.tabs id="t" variant="classic">
  <:tab name="a" count={3} count_tone="acc">A</:tab>
</.tabs>|)
    assert tag(html, "tabs-list") =~ "border-b"
    assert tag(html, "tab") =~ "h-10"
    assert tag(html, "tab") =~ "data-[state=on]:after:bg-ink"
    assert tag(html, "tab") =~ ~s(data-state="on")
    assert html =~ ~s(data-lu-single)
    # the classic count is the small canvas badge, the primary tone
    assert tag(html, "tab-count") =~ "h-[18px]"
    assert tag(html, "tab-count") =~ "bg-accent-soft"
  end

  test "panels: wrapper, hidden state and the id convention" do
    assigns = %{}

    html =
      norm(~H"""
      <.tabs id="t" selected="b" transition="up" on_change="changed" target="#c">
        <:tab name="a">A</:tab>
        <:tab name="b">B</:tab>
        <:panel name="a">Panel A</:panel>
        <:panel name="b" class="p">Panel B</:panel>
      </.tabs>
      """)

    assert html =~ ~s(id="t-panel-a")
    assert html =~ ~s(role="tabpanel")
    assert html =~ ~s(aria-labelledby="t-tab-a")
    assert html =~ ~r/id="t-panel-a"[^>]*\shidden/
    refute html =~ "keep-"
    refute html =~ ~r/id="t-panel-b"[^>]*\shidden\s/
    assert html =~ ~s(data-transition="up")
    assert html =~ ~s(data-on-change="changed")
    assert html =~ ~s(data-target="#c")
  end

  test "on_change JS is passed as data-on-change-js" do
    assigns = %{js: Phoenix.LiveView.JS.push("x")}
    html = norm(~H|<.tabs id="t" on_change={@js}>
  <:tab name="a">A</:tab>
</.tabs>|)
    assert html =~ "data-on-change-js"
  end

  test "count, overdue, disabled, soon" do
    assigns = %{}

    html =
      norm(~H"""
      <.tabs id="t" soon_label="Soon">
        <:tab name="a" count={12}>A</:tab>
        <:tab name="b" count={2} overdue>B</:tab>
        <:tab name="c" disabled>C</:tab>
        <:tab name="d" soon>D</:tab>
      </.tabs>
      """)

    assert tag(html, "tab-count", 0) =~ "bg-line-strong"
    assert tag(html, "tab-count", 0) =~ "rounded-full"
    assert tag(html, "tab-count", 1) =~ "bg-neg-soft"
    assert html =~ "disabled"
    assert html =~ ~s(title="Soon")
  end

  test "link tabs render links with aria-current on the selected one" do
    assigns = %{}

    html =
      norm(~H"""
      <.tabs id="t" variant="nav" selected="o">
        <:tab name="o" navigate="/o">O</:tab>
        <:tab name="p" href="/p">P</:tab>
      </.tabs>
      """)

    assert html =~ ~s(aria-current="page")
    assert html =~ ~s(href="/p")
    refute html =~ ~s(role="tab")
  end

  test "divider={false} drops the rule under a line tab list; the default keeps it" do
    assigns = %{}

    with_rule =
      rendered_to_string(~H|<.tabs id="a">
  <:tab name="x">X</:tab>
</.tabs>|)

    without =
      rendered_to_string(~H|<.tabs id="b" divider={false}>
  <:tab name="x">X</:tab>
</.tabs>|)

    assert with_rule =~ "border-b border-line"
    refute without =~ ~s(gap-[18px] border-b)
    assert without =~ "gap-[18px]"
  end

  describe "density, count_style and count_shape" do
    defp tabs_html(extra) do
      assigns = %{extra: extra}

      rendered_to_string(~H"""
      <.tabs id="t" selected="a" {@extra}>
        <:tab name="a" count={3}>A</:tab>
        <:tab name="b">B</:tab>
      </.tabs>
      """)
    end

    test "defaults keep the 40px line tabs, 18px gap and the pill count" do
      html = tabs_html(%{})
      assert html =~ "h-10"
      assert html =~ "gap-[18px]"
      assert html =~ "rounded-full"
      refute html =~ "h-9"
      refute html =~ "gap-4"
    end

    test "density=compact: 36px, 13px and 16px gap, for line, text and classic" do
      for variant <- ~w(line text classic) do
        html = tabs_html(%{density: "compact", variant: variant})
        assert html =~ "h-9", variant
        assert html =~ "text-[13px]", variant
        assert html =~ "gap-4", variant
        refute html =~ "gap-[22px]", variant
        refute html =~ "gap-[18px]", variant
      end
    end

    test "count_style=plain is muted text, count_shape=rounded is 8px" do
      plain = tabs_html(%{count_style: "plain"})

      assert plain =~
               ~s(data-part="tab-count" class="text-xs font-normal text-muted tabular-nums")

      refute plain =~ "bg-line-strong"

      rounded = tabs_html(%{count_shape: "rounded"})
      assert rounded =~ "rounded-lg"
      refute rounded =~ "rounded-full"
    end

    test "count_shape=badge is the canvas lu-tab badge (18px, 11px, r6, bg-sunken)" do
      for variant <- ~w(line pill classic) do
        html = tabs_html(%{count_shape: "badge", variant: variant})
        assert html =~ "h-[18px]", variant
        assert html =~ "px-1.5 text-[11px]", variant
        assert html =~ "rounded-xs bg-sunken", variant
        refute html =~ "bg-line-strong", variant
        refute html =~ "rounded-full", variant
      end
    end
  end

  describe "covers (#393)" do
    test "a button tab carries data-lu-covers: a name or a list of names" do
      assigns = %{}

      one = norm(~H|<.tabs id="t">
  <:tab name="a" covers="b">A</:tab><:tab name="b">B</:tab>
</.tabs>|)
      many = norm(~H|<.tabs id="t">
  <:tab name="a" covers={["b", "c"]}>A</:tab><:tab name="b">B</:tab>
</.tabs>|)

      assert tag(one, "tab", 0) =~ ~s(data-lu-covers="b")
      assert tag(many, "tab", 0) =~ ~s(data-lu-covers="b c")
      refute tag(one, "tab", 1) =~ "data-lu-covers"
      # a button tab has its id: no data-lu-name
      refute one =~ "data-lu-name"
    end

    test "a link tab carries it too, and every link tab is named for the hook" do
      assigns = %{}

      html =
        norm(~H"""
        <.tabs id="t" selected="b">
          <:tab name="a" patch="/x?tab=a" covers="b">A</:tab>
          <:tab name="b" patch="/x?tab=b">B</:tab>
        </.tabs>
        """)

      assert tag(html, "tab", 0) =~ ~s(data-lu-covers="b")
      assert tag(html, "tab", 0) =~ ~s(data-lu-name="a")
      assert tag(html, "tab", 1) =~ ~s(data-lu-name="b")
      assert tag(html, "tab", 1) =~ ~s(aria-current="page")
    end

    test "without covers nothing is added to a link tab" do
      assigns = %{}

      html = norm(~H|<.tabs id="t">
  <:tab name="a" patch="/x">A</:tab>
</.tabs>|)
      refute html =~ "data-lu-name"
      refute html =~ "data-lu-covers"
    end
  end
end
