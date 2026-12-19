defmodule LedgerUI.Components.AlertTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Alert
  import LedgerUI.Components.Icon

  test "layout banner is a full-width strip with only a bottom border" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.alert layout="banner" color="warning" variant="soft">x</.alert>|)

    assert html =~ "w-full"
    assert html =~ "rounded-none"
    assert html =~ "border-b"
    refute html =~ "rounded-lg"
  end

  test "size=sm is the one-line soft strip: 12.5px, py-2 px-3, r12, centered" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.alert size="sm" color="warning" variant="soft"><:icon><.icon name="alert" /></:icon>x</.alert>
      """)

    for c <-
          ~w(text-[12.5px] leading-[18px] px-3 py-2 rounded-[12px] items-center border-transparent) do
      assert html =~ c, c
    end

    for c <- ~w(text-sm px-3.5 py-3 rounded-lg items-start) do
      refute html =~ c, c
    end

    assert html =~ ~s(data-icon="alert")
    # the banner layout ignores the size
    banner = rendered_to_string(~H|<.alert size="sm" layout="banner">x</.alert>|)
    assert banner =~ "rounded-none" and banner =~ "px-6 py-3" and banner =~ "text-sm"
    pill = rendered_to_string(~H|<.alert size="sm" shape="pill">x</.alert>|)
    assert pill =~ "rounded-full" and pill =~ "px-3 py-2"
  end

  test "shape=canvas has the 14px corners of .lu-alert; the default stays 16px" do
    assigns = %{}
    html = rendered_to_string(~H|<.alert shape="canvas">x</.alert>|)
    assert html =~ "rounded-[14px]"
    assert html =~ "px-3.5 py-3"
    refute html =~ "rounded-lg"
    assert rendered_to_string(~H|<.alert>x</.alert>|) =~ "rounded-lg"
  end

  test "the default layout keeps the boxed look" do
    assigns = %{}
    html = rendered_to_string(~H|<.alert>x</.alert>|)
    assert html =~ "rounded-lg"
    assert html =~ "px-3.5 py-3"
    refute html =~ "rounded-none"
  end

  test "colour, variant, shape and accent become utilities" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.alert color="warning" variant="soft" shape="pill" accent="left">x</.alert>|
      )

    assert html =~ ~s(data-part="alert")
    assert html =~ "[--c:var(--lu-warn)]"
    assert html =~ "bg-(--c-soft)"
    assert html =~ "rounded-full"
    assert html =~ "shadow-[inset_3px_0_0_var(--c)]"
    assert html =~ ~s(role="alert")
    refute html =~ "lu-al"
  end

  test "title and description draw the two lines; the quiet ink is for tinted variants" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.alert color="info" variant="soft" title="Heads up" description="Details" />|
      )

    assert html =~ ~s(data-part="alert-title">Heads up</b>)
    assert html =~ ~s(data-part="alert-description")
    assert html =~ "text-ink-2"

    solid =
      rendered_to_string(~H|<.alert color="info" variant="solid" title="T" description="D" />|)

    refute solid =~ "text-ink-2"
  end

  test "icon, action and dismiss button" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.alert id="a1" dismissible on_dismiss="hide" close_label="Fechar">
        <:icon boxed><.icon name="info" /></:icon>
        body
        <:action><button>Go</button></:action>
      </.alert>
      """)

    assert html =~ ~s(data-part="alert-icon")
    assert html =~ ~s(aria-label="Fechar")
    assert html =~ ~s(data-part="alert-close")
    assert html =~ "hide"
    assert html =~ "Go"
  end

  test "the canvas variant tints the icon with the colour" do
    assigns = %{}

    assert rendered_to_string(~H|<.alert color="error">x</.alert>|) =~
             "[&amp;&gt;svg]:text-(--c-ink)"
  end

  describe "canvas tinted by the tone (#242)" do
    test "neutral (the default) keeps the white panel" do
      assigns = %{}
      html = rendered_to_string(~H|<.alert>x</.alert>|)
      assert html =~ "border-line bg-panel text-ink"
      refute html =~ "bg-(--c-soft)"
      html = rendered_to_string(~H|<.alert color="neutral" variant="canvas">x</.alert>|)
      assert html =~ "border-line bg-panel text-ink"
    end

    test "a tone tints background, border and icon" do
      for {color, pct} <- [
            {"success", 28},
            {"error", 28},
            {"info", 28},
            {"secondary", 28},
            {"warning", 30},
            {"primary", 30}
          ] do
        assigns = %{color: color}
        html = rendered_to_string(~H|<.alert color={@color} title="T" description="D" />|)

        assert html =~ "bg-(--c-soft)"
        assert html =~ "border-[color-mix(in_oklab,var(--c)_#{pct}%,transparent)]"
        assert html =~ "text-ink [&amp;&gt;svg]:text-(--c-ink)"
        refute html =~ "border-line"
        refute html =~ ~r/(?<!midone:)bg-panel/
        assert html =~ ~s(class="text-ink-2")
      end
    end

    test "dark is the inverted box, text on --c-on (flips with the theme)" do
      assigns = %{}
      html = rendered_to_string(~H|<.alert color="dark" description="D" />|)
      assert html =~ "border-transparent bg-(--c) text-(--c-on) [&amp;&gt;svg]:text-(--c-on)"
      refute html =~ "text-white"
      refute html =~ ~r/(?<!midone:)bg-panel/
      refute html =~ ~s(class="text-ink-2")
    end

    test "explicit variants are unchanged" do
      assigns = %{}
      html = rendered_to_string(~H|<.alert color="success" variant="bordered">x</.alert>|)

      assert html =~
               "border-[color-mix(in_oklab,var(--c)_35%,transparent)] bg-(--c-soft) text-(--c-ink)"
    end
  end

  test "closed alert is hidden and dismiss_alert/0 hides the closest alert" do
    assigns = %{}
    assert rendered_to_string(~H|<.alert open={false}>x</.alert>|) =~ "hidden"

    assert %Phoenix.LiveView.JS{
             ops: [["hide", %{to: %{closest: "[data-part=alert]"}}]]
           } = dismiss_alert()
  end

  test "a nil colour and variant leave the bare box" do
    assigns = %{}
    html = rendered_to_string(~H|<.alert color={nil} variant={nil}>x</.alert>|)
    assert html =~ "border-transparent"
    refute html =~ "[--c:"
    refute html =~ "bg-(--c"
  end

  test "loop plays the entering loop; without it there is no animation" do
    assigns = %{}

    assert rendered_to_string(~H|<.alert loop>x</.alert>|) =~
             "animate-[mo-alin_6s_cubic-bezier(.2,.8,.2,1)_infinite]"

    refute rendered_to_string(~H|<.alert>x</.alert>|) =~ "mo-alin"
  end

  describe "inner block with a title or description" do
    test "a long text goes inside alert-text, after the title, in the quiet ink" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.alert color="info" variant="soft" title="Contratos da licitação">
          Um texto bem mais longo que o título.
        </.alert>
        """)

      [_, text] = String.split(html, ~s(data-part="alert-text"), parts: 2)
      [inside, after_text] = String.split(text, "</div>\n  </div>", parts: 2)

      assert inside =~ ~s(data-part="alert-title">Contratos da licitação</b>)
      assert inside =~ ~s(data-part="alert-body" class="text-ink-2")
      assert inside =~ "Um texto bem mais longo"
      refute after_text =~ "Um texto bem mais longo"

      {title_at, _} = :binary.match(html, "alert-title")
      {body_at, _} = :binary.match(html, "Um texto bem")
      assert title_at < body_at
    end

    test "markup goes below the title too, and the solid variant keeps its ink" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.alert color="warning" variant="solid" title="Datas sugeridas">
          <ul>
            <li>10/01</li>
          </ul>
          <div class="mt-2 flex gap-2"><button>Aplicar</button></div>
          <:action><button>Fechar</button></:action>
        </.alert>
        """)

      [text, rest] = String.split(html, "    </div>\n  </div>", parts: 2)
      assert text =~ "<li>10/01</li>"
      assert text =~ "Aplicar"
      refute text =~ "Fechar"
      assert rest =~ "Fechar"
      refute html =~ "text-ink-2"
    end

    test "with only an :action slot there is no empty body" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.alert title="T" description="D">
          <:action>go</:action>
        </.alert>
        """)

      refute html =~ "alert-body"
    end
  end

  describe "html without an inner block over a title/description is unchanged" do
    test "text only: the inner block is a sibling of nothing, no alert-text" do
      assigns = %{}
      html = rendered_to_string(~H|<.alert color="info" variant="soft">só texto</.alert>|)

      refute html =~ "alert-text"
      refute html =~ "alert-body"
      assert html =~ ~r|\n\s+só texto\n|
    end

    test "title and description: only the two lines in alert-text" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.alert color="info" variant="soft" title="T" description="D" />|)

      assert html =~
               ~s(<b data-part="alert-title">T</b><span data-part="alert-description" class="text-ink-2">D</span>\n  </div>)

      refute html =~ "alert-body"
    end
  end

  describe "midone skin" do
    test "solid is the filled box with the 80% description and a floating close" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.alert color="primary" variant="solid" title="Store is live" description="Now" dismissible />|
        )

      for c <-
            ~w|midone:shadow-raised midone:before:bg-linear-to-b midone:bg-(--c) midone:text-(--c-on) midone:rounded-(--lu-radius-lg) midone:px-5 midone:py-4 midone:border-0
               midone:has-[&gt;[data-part=alert-close]]:pe-14 midone:absolute midone:end-3 midone:top-3 midone:size-7| do
        assert html =~ c, c
      end

      assert html =~ "midone:[&amp;&gt;:not([data-part=alert-title])]:opacity-80"
    end

    test "canvas (the default) is the ghost-colour box; soft is the flat look; ghost is the text look" do
      assigns = %{}
      canvas = rendered_to_string(~H|<.alert>x</.alert>|)
      assert canvas =~ "midone:bg-panel midone:text-ink"
      soft = rendered_to_string(~H|<.alert color="error" variant="soft">x</.alert>|)
      assert soft =~ "midone:bg-(--c) midone:text-(--c-on)"
      ghost = rendered_to_string(~H|<.alert color="warn-2" variant="ghost">x</.alert>|)
      assert ghost =~ "midone:before:hidden"
    end

    test "the banner layout keeps its radius and padding" do
      assigns = %{}
      html = rendered_to_string(~H|<.alert layout="banner" variant="solid">x</.alert>|)
      refute html =~ "midone:px-5"
      assert html =~ "rounded-none"
    end
  end
end
