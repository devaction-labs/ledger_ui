defmodule LedgerUI.Components.DrawerTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Drawer

  defp html(fun), do: fun.(%{}) |> rendered_to_string()

  test "bare drawer: closed, left by default, content straight in the panel" do
    html = html(fn assigns -> ~H|<.drawer id="d">
  <nav>menu</nav>
</.drawer>| end)
    assert html =~ ~s(data-state="closed")
    assert html =~ ~s(phx-hook="LedgerUI.Overlay")
    assert html =~ ~s(data-part="drawer")
    assert html =~ ~s(data-lu-side="left")
    assert html =~ "top-3 bottom-3 left-2"
    assert html =~ "<nav>menu</nav>"
    refute html =~ "drawer-body"
    assert html =~ ~s(data-lu-lock-scroll="false")
  end

  test "the frame is the white panel by default (side panel, sheet); the page layout is nested" do
    side = html(fn assigns -> ~H|<.drawer id="d">x</.drawer>| end)
    sheet = html(fn assigns -> ~H|<.drawer id="d" placement="bottom">x</.drawer>| end)
    page = html(fn assigns -> ~H|<.drawer id="d" layout="page" open>x</.drawer>| end)

    for h <- [side, sheet] do
      assert h =~ "bg-panel"
      assert h =~ "border-line-strong"
      assert h =~ "shadow-popover"
      refute h =~ "bg-nest"
      refute h =~ ~s(data-surface="nest")
    end

    assert page =~ "bg-nest"
    assert page =~ ~s(data-surface="nest")
  end

  test "placement overrides side; size sets the width; flush glues it" do
    html =
      html(fn assigns ->
        ~H|<.drawer id="d" side="left" placement="right" size="md" variant="flush">x</.drawer>|
      end)

    refute html =~ "left-2"
    assert html =~ "w-[520px]"
    assert html =~ "inset-y-0 right-0 rounded-none border-0 border-l"
    assert html =~ "drawer-body"
  end

  test "bottom is the phone's sheet with a grab handle" do
    html = html(fn assigns -> ~H|<.drawer id="d" placement="bottom">x</.drawer>| end)
    assert html =~ ~s(data-lu-side="bottom")
    assert html =~ "inset-x-2 bottom-2"
    assert html =~ "drawer-grab"
    assert html =~ "h-[78%]"
  end

  test "title, description, actions, back and footer make a sheet" do
    html =
      html(fn assigns ->
        ~H"""
        <.drawer id="d" title="New customer" description="Who buys" open lock_scroll>
          <:back>BACK</:back>
          <:actions>ACTIONS</:actions>
          body
          <:footer>FOOT</:footer>
        </.drawer>
        """
      end)

    assert html =~ "New customer"
    assert html =~ "Who buys"
    assert html =~ "BACK"
    assert html =~ "ACTIONS"
    assert html =~ "drawer-header"
    assert html =~ "drawer-body"
    assert html =~ "drawer-footer"
    assert html =~ "FOOT"
    assert html =~ ~s(data-lu-lock-scroll="true")
    assert html =~ ~s(aria-labelledby="d-title")
  end

  test "overlay false drops the backdrop; prevent_close is a flag" do
    html = html(fn assigns -> ~H|<.drawer id="d" overlay={false} prevent_close>x</.drawer>| end)
    assert html =~ "pointer-events-none bg-transparent"
    assert html =~ ~s(data-lu-prevent-close="true")
    assert html =~ ~s(data-lu-overlay="false")
  end

  test "sheet parts" do
    html =
      html(fn assigns ->
        ~H"""
        <.sheet_header title="Edit" description="Since 2025" drawer="d" />
        <.sheet_body>B</.sheet_body>
        <.sheet_footer>F</.sheet_footer>
        """
      end)

    assert html =~ "drawer-header"
    assert html =~ "Edit"
    assert html =~ "drawer-close"
    assert html =~ "flex-1 flex-col gap-3.5 overflow-auto"
    assert html =~ "drawer-footer"
  end

  test "sheet_header without a drawer id closes the closest overlay" do
    html = html(fn assigns -> ~H|<.sheet_header title="Edit" />| end)
    assert html =~ "closest"
    assert html =~ "data-lu-overlay"
  end

  test "on_close and inline" do
    html = html(fn assigns -> ~H|<.drawer id="d" on_close="cancel" target="#t">x</.drawer>| end)
    assert html =~ ~s(data-lu-on-close="cancel")
    inline = html(fn assigns -> ~H|<.drawer id="d" inline>x</.drawer>| end)
    refute inline =~ "phx-hook"
    refute inline =~ "fixed inset-0"
  end

  test "layout page: overlay + aside only while open, closed by on_close" do
    closed =
      html(fn assigns ->
        ~H|<.drawer id="d" layout="page" on_close="close">x</.drawer>|
      end)

    refute closed =~ ~s(data-part="drawer")

    open =
      html(fn assigns ->
        ~H|<.drawer
  id="d"
  layout="page"
  open
  on_close="close"
  title="Pedido"
  description="d"
  close_label="Fechar"
>
  body
  <:footer>foot</:footer>
</.drawer>|
      end)

    assert open =~ ~s(data-part="drawer-overlay")
    assert open =~ ~s(phx-click="close")
    assert open =~ ~r/<aside[^>]*data-part="drawer"/
    assert open =~ ~s(role="dialog")
    assert open =~ ~s(phx-window-keydown="close")
    assert open =~ ~s(data-part="drawer-body")
    assert open =~ ~r/<footer data-part="drawer-footer"/
    assert open =~ ~s(aria-label="Fechar")
    refute open =~ "phx-hook"

    custom =
      html(fn assigns ->
        ~H|<.drawer id="d" layout="page" open on_close="close"><:header><div>H</div></:header>x</.drawer>|
      end)

    assert custom =~ ~r/<header[^>]*>\s*<div>H<\/div>/
  end

  describe "size=\"auto\" and width" do
    test "auto: w-max, the sm width as minimum, the screen as maximum, full height kept" do
      html =
        html(fn assigns ->
          ~H|<.drawer id="d" placement="right" size="auto" title="T">x</.drawer>|
        end)

      assert html =~ "w-max min-w-[min(400px,calc(100%-16px))] max-w-[calc(100%-16px)]"
      assert html =~ "top-3 right-3 bottom-3"
      refute html =~ "w-[400px]"
      refute html =~ "--lu-panel-w"
    end

    test "auto flush uses the whole screen as maximum" do
      html =
        html(fn assigns ->
          ~H|<.drawer id="d" placement="right" size="auto" variant="flush">x</.drawer>|
        end)

      assert html =~ "w-max"
      assert html =~ "max-w-full"
    end

    test "integer width is px, through the css variable" do
      html = html(fn assigns -> ~H|<.drawer id="d" placement="right" width={900}>x</.drawer>| end)
      assert html =~ "w-(--lu-panel-w)"
      assert html =~ "max-w-[calc(100%-16px)]"
      assert html =~ ~s(style="--lu-panel-w: 900px")
    end

    test "string width is a css value, and wins over size" do
      html =
        html(fn assigns ->
          ~H|<.drawer id="d" placement="right" size="xl" width="min(90vw, 900px)">x</.drawer>|
        end)

      assert html =~ ~s|style="--lu-panel-w: min(90vw, 900px)"|
      assert html =~ "w-(--lu-panel-w)"
      refute html =~ "w-[1080px]"
    end

    test "an invalid width is ignored" do
      for bad <- ["10px; color: red", "1px}body{x", "url(\"x\")", "calc(1px", "", 0, -3, :x] do
        html =
          html(fn _ ->
            assigns = %{bad: bad}
            ~H|<.drawer id="d" placement="right" size="md" width={@bad}>x</.drawer>|
          end)

        refute html =~ "--lu-panel-w"
        assert html =~ "w-[520px]"
      end
    end

    test "the page layout merges the variable with its style" do
      html =
        html(fn assigns ->
          ~H|<.drawer id="d" layout="page" open width="56rem" style="color:red">x</.drawer>|
        end)

      assert html =~ ~s(style="--lu-panel-w: 56rem;color:red")
      assert html =~ "w-(--lu-panel-w)"
      refute html =~ "w-[500px]"

      auto =
        html(fn assigns -> ~H|<.drawer id="d" layout="page" open size="auto">x</.drawer>| end)

      assert auto =~ "w-max"
    end

    test "sheet takes the same, and the default is unchanged" do
      html = html(fn assigns -> ~H|<.sheet id="s" placement="right" size="auto">x</.sheet>| end)
      assert html =~ "w-max"

      default = html(fn assigns -> ~H|<.drawer id="d" placement="right">x</.drawer>| end)
      assert default =~ "w-[500px] max-w-[80%]"
      refute default =~ "style="
    end
  end

  describe "canvas header and footer (opt-in)" do
    test "defaults keep the header without rule and the tray footer" do
      h =
        html(fn assigns ->
          ~H|<.drawer id="d" variant="flush" title="T"><:footer>f</:footer>x</.drawer>|
        end)

      assert h =~ "px-5 pt-5 pb-1.5"
      refute h =~ "border-b border-line px-5 pt-5 pb-3.5"
      assert h =~ "border-t border-line bg-tray px-5 py-3.5"
      refute h =~ "mr-auto"
      refute h =~ "rounded-[10px]!"
    end

    test "header_rule, footer_align, footer_tone and avatar" do
      h =
        html(fn assigns ->
          ~H"""
          <.drawer
            id="d"
            variant="flush"
            title="T"
            avatar="AS"
            header_rule
            footer_align="between"
            footer_tone="body"
          >
            <:footer><b>a</b><b>b</b></:footer>
            x
          </.drawer>
          """
        end)

      assert h =~ "border-b border-line px-5 pt-5 pb-3.5"
      refute h =~ "pb-1.5"
      assert h =~ "border-t border-line px-5 py-3.5 [&amp;&gt;:first-child]:mr-auto"
      refute h =~ "bg-tray"
      assert h =~ "rounded-[10px]!"
      assert h =~ "--s:40px"
      assert h =~ "AS"
    end

    test "icon wins over avatar" do
      h =
        html(fn assigns -> ~H|<.drawer id="d" title="T" icon="bell" avatar="AS">x</.drawer>| end)

      refute h =~ "rounded-[10px]!"
    end

    test "sheet_footer takes align and tone" do
      h = html(fn assigns -> ~H|<.sheet_footer align="between" tone="body">x</.sheet_footer>| end)
      assert h =~ "mr-auto"
      refute h =~ "bg-tray"
    end
  end

  describe "footer_align=\"actions\"" do
    @kids "[data-part=button]]:h-10"

    test "the buttons of one size in one line, the danger one to the left" do
      h =
        html(fn assigns ->
          ~H"""
          <.drawer id="d" title="T" footer_align="actions">
            x
            <:footer><button data-part="button" data-role="danger">End</button></:footer>
          </.drawer>
          """
        end)

      assert h =~ @kids

      assert h =~ "[&amp;&gt;[data-part=button]]:rounded-[10px]" or
               h =~ "[&>[data-part=button]]:rounded-[10px]"

      assert h =~ "[&amp;&gt;[data-role=danger]]:mr-auto" or h =~ "[&>[data-role=danger]]:mr-auto"
      assert h =~ "flex-nowrap"
      refute h =~ "flex-wrap"
      refute h =~ "[&amp;&gt;:first-child]:mr-auto"
    end

    test "tone body drops the tray band; sheet_footer and the page layout take it too" do
      h = html(fn assigns -> ~H|<.sheet_footer align="actions" tone="body">x</.sheet_footer>| end)
      assert h =~ "[data-part=button]]:h-10"
      refute h =~ "bg-tray"

      h = html(fn assigns -> ~H|<.sheet_footer align="actions">x</.sheet_footer>| end)
      assert h =~ "bg-tray"

      h =
        html(fn assigns ->
          ~H"""
          <.drawer id="d" layout="page" open footer_align="actions">
            x
            <:footer><button data-part="button">Save</button></:footer>
          </.drawer>
          """
        end)

      assert h =~ "[data-part=button]]:h-10"
      assert h =~ "flex-nowrap"
    end

    test "the default footers do not change" do
      h = html(fn assigns -> ~H|<.sheet_footer>x</.sheet_footer>| end)
      refute h =~ "data-part=button"
      h = html(fn assigns -> ~H|<.drawer id="d" layout="page" open>
  <:footer>x</:footer>
</.drawer>| end)
      refute h =~ "data-part=button"
      assert h =~ "justify-end gap-2 border-t border-line bg-panel px-[22px] py-3.5"
    end
  end

  describe "midone skin" do
    test "the panel sits on bg-popover and the backdrop blurs" do
      html = html(fn assigns -> ~H|<.drawer id="d">x</.drawer>| end)
      assert html =~ "midone:bg-popover"
      assert html =~ "midone:backdrop-blur-xs"
    end
  end

  test "initial_focus goes to the hook, and is not there by default" do
    assigns = %{}
    h = rendered_to_string(~H|<.drawer id="d" title="T" initial_focus="title">x</.drawer>|)
    assert h =~ ~s(data-lu-initial-focus="title")
    refute rendered_to_string(~H|<.drawer id="d" title="T">x</.drawer>|) =~ "initial-focus"

    assert rendered_to_string(~H|<.sheet id="d" title="T" initial_focus="#note">x</.sheet>|) =~
             ~s(data-lu-initial-focus="#note")
  end

  test "layout=page: the focus starts on the panel, or where initial_focus says, never on the first button" do
    assigns = %{}
    h = rendered_to_string(~H|<.drawer id="d" layout="page" open title="T">x</.drawer>|)
    refute h =~ "focus_first"
    assert h =~ ~s([&quot;focus&quot;,{&quot;to&quot;:&quot;#d&quot;}])

    h =
      rendered_to_string(
        ~H|<.drawer id="d" layout="page" open title="T" initial_focus="title">x</.drawer>|
      )

    assert h =~ ~s([&quot;focus&quot;,{&quot;to&quot;:&quot;#d-title&quot;}])
    assert h =~ "tabindex&quot;,&quot;-1"

    h =
      rendered_to_string(
        ~H|<.drawer id="d" layout="page" open title="T" initial_focus="close">x</.drawer>|
      )

    assert h =~ "[data-part=drawer-close]"
  end

  describe "subheader (#392)" do
    test "a fixed area between the header and the body; it makes a bare drawer a sheet" do
      html =
        html(fn assigns ->
          ~H"""
          <.drawer id="d" placement="right">
            <:subheader class="pt-2">tabs</:subheader>
            corpo
          </.drawer>
          """
        end)

      assert html =~ ~s(data-part="drawer-subheader")
      assert html =~ "flex-none px-5 midone:px-6"
      assert html =~ "pt-2"
      assert html =~ "drawer-body"

      {sub, _} = :binary.match(html, "drawer-subheader")
      {body, _} = :binary.match(html, "drawer-body")
      assert sub < body
    end

    test "a bottom drawer has it too, after the header" do
      html =
        html(fn assigns ->
          ~H"""
          <.sheet id="d" title="Order">
            <:subheader>tabs</:subheader>
            corpo
          </.sheet>
          """
        end)

      {head, _} = :binary.match(html, "drawer-header")
      {sub, _} = :binary.match(html, "drawer-subheader")
      {body, _} = :binary.match(html, "drawer-body")
      assert head < sub and sub < body
    end

    test "header_rule puts the line under the fixed area, not under the header" do
      ruled =
        html(fn assigns ->
          ~H"""
          <.drawer id="d" title="Order" header_rule>
            <:subheader>tabs</:subheader>
            corpo
          </.drawer>
          """
        end)

      [_, header_and_sub] = String.split(ruled, ~s(data-part="drawer-header"), parts: 2)
      [header, sub] = String.split(header_and_sub, ~s(data-part="drawer-subheader"), parts: 2)
      refute header =~ "border-b"
      assert sub =~ "border-b border-line"

      plain =
        html(fn assigns ->
          ~H"""
          <.drawer id="d" title="Order">
            <:subheader>tabs</:subheader>
            corpo
          </.drawer>
          """
        end)

      refute plain =~ "border-b border-line px-5"
      [_, sub_plain] = String.split(plain, ~s(data-part="drawer-subheader"), parts: 2)
      [sub_plain | _] = String.split(sub_plain, ~s(data-part="drawer-body"), parts: 2)
      refute sub_plain =~ "border-b"

      # without a subheader the rule is where it was
      bare =
        html(fn assigns -> ~H|<.drawer id="d" title="Order" header_rule>corpo</.drawer>| end)

      assert bare =~ "border-b border-line px-5 pt-5 pb-3.5"
    end

    test "layout page: between the header and the body, the padding of that body" do
      html =
        html(fn assigns ->
          ~H"""
          <.drawer id="d" layout="page" open>
            <:header>
              <h3>Pedido</h3>
            </:header>
            <:subheader class="mb-1">tabs</:subheader>
            corpo
          </.drawer>
          """
        end)

      assert html =~ ~s(data-part="drawer-subheader")
      assert html =~ "flex-none px-[22px]"
      assert html =~ "mb-1"
      {head, _} = :binary.match(html, ~s(data-part="drawer-header"))
      {sub, _} = :binary.match(html, ~s(data-part="drawer-subheader"))
      {body, _} = :binary.match(html, ~s(data-part="drawer-body"))
      assert head < sub and sub < body
    end
  end

  describe "description_short (#392)" do
    test "without it the description is the same as before" do
      html =
        html(fn assigns -> ~H|<.drawer id="d" title="T" description="Full text">x</.drawer>| end)

      assert html =~ ~r/<p data-part="drawer-description" class="[^"]*">Full text<\/p>/
      refute html =~ "sm:hidden"
    end

    test "with it: two spans, the short one under 640px, in every path that draws it" do
      cases = [
        fn assigns ->
          ~H|<.drawer id="d" title="T" description="Full text" description_short="Short">x</.drawer>|
        end,
        fn assigns ->
          ~H"""
          <.drawer id="d" description="Full text" description_short="Short">
            <:title>T</:title>
            x
          </.drawer>
          """
        end,
        fn assigns ->
          ~H|<.drawer id="d" layout="page" open description="Full text" description_short="Short">
  <:title>T</:title>x
</.drawer>|
        end,
        fn assigns ->
          ~H|<.sheet id="d" title="T" description="Full text" description_short="Short">x</.sheet>|
        end,
        fn assigns ->
          ~H|<.sheet_header id="d-title" title="T" description="Full text" description_short="Short" />|
        end
      ]

      for fun <- cases do
        html = html(fun)

        assert html =~
                 ~r/<p data-part="drawer-description" class="[^"]*"><span class="sm:hidden">Short<\/span><span class="max-sm:hidden">Full text<\/span><\/p>/
      end
    end

    test "a short text without a description draws nothing" do
      html =
        html(fn assigns ->
          ~H|<.drawer id="d" title="T" description_short="Short">x</.drawer>|
        end)

      refute html =~ "drawer-description"
    end
  end

  test "a bottom sheet is a column, so its body scrolls between the header and the footer" do
    assigns = %{}
    html = rendered_to_string(~H|<.drawer id="d" placement="bottom" title="T">x</.drawer>|)
    assert html =~ "inset-x-2 bottom-2 flex flex-col"
  end
end
