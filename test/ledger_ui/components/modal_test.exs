defmodule LedgerUI.Components.ModalTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Modal

  defp html(assigns, fun), do: assigns |> fun.() |> rendered_to_string()

  test "closed by default: hidden, with hook and a11y attributes" do
    html =
      html(%{}, fn assigns ->
        ~H"""
        <.modal id="m" title="Export">body</.modal>
        """
      end)

    assert html =~ ~s(id="m")
    assert html =~ ~s(data-state="closed")
    assert html =~ "fixed inset-0"
    assert html =~ "hidden"
    assert html =~ "data-[state=open]:flex"
    assert html =~ ~s(phx-hook="LedgerUI.Overlay")
    assert html =~ "data-lu-overlay"
    assert html =~ ~s(role="dialog")
    assert html =~ ~s(aria-modal="true")
    assert html =~ ~s(aria-labelledby="m-title")
    assert html =~ ~s(data-lu-open="false")
  end

  test "default layout: the body scrolls (min-h-0 flex-1 overflow-y-auto) between header and footer" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.modal id="m" title="Export" body_class="extra-x">
        body<:footer>f</:footer>
      </.modal>
      """)

    [_, body] = Regex.run(~r/<div[^>]*data-part="modal-body"[^>]*class="([^"]*)"/, html)
    assert body =~ "min-h-0"
    assert body =~ "flex-1"
    assert body =~ "overflow-y-auto"
    assert body =~ "extra-x"
  end

  test "open renders without display:none" do
    html =
      html(%{}, fn assigns ->
        ~H"""
        <.modal id="m" open>body</.modal>
        """
      end)

    assert html =~ ~s(data-state="open")
    assert html =~ ~s(data-lu-open="true")
  end

  test "the card is the white panel by default, with a border and the popover shadow (default and corner)" do
    for html <- [
          html(%{}, fn assigns -> ~H|<.modal id="m" title="T">x</.modal>| end),
          html(%{}, fn assigns -> ~H|<.modal id="m">x</.modal>| end)
        ] do
      assert html =~ "bg-panel"
      assert html =~ "border-line-strong"
      assert html =~ "shadow-popover"
      refute html =~ "bg-nest"
      refute html =~ ~s(data-surface="nest")
    end
  end

  test "surface nest keeps the nested surface; the page layout is nested too" do
    for html <- [
          html(%{}, fn assigns -> ~H|<.modal id="m" title="T" surface="nest">x</.modal>| end),
          html(%{}, fn assigns -> ~H|<.modal id="m" layout="page" open title="T">x</.modal>| end)
        ] do
      assert html =~ "bg-nest"
      refute html =~ "dark:bg-page"
      assert html =~ ~s(data-surface="nest")
      refute html =~ "border-line bg-panel shadow"
    end
  end

  test "size, placement, blur, role and prevent_close" do
    html =
      html(%{}, fn assigns ->
        ~H"""
        <.modal
          id="m"
          size="md"
          placement="top"
          blur
          role="alertdialog"
          prevent_close
          animation="scale"
          origin="top"
        >
          x
        </.modal>
        """
      end)

    assert html =~ "w-[560px]"
    assert html =~ "items-start"
    assert html =~ "backdrop-blur-[4px]"
    assert html =~ ~s(role="alertdialog")
    assert html =~ ~s(data-lu-prevent-close="true")
    assert html =~ ~s(data-lu-animation="scale")
    assert html =~ ~s(data-lu-origin="top")
  end

  test "size sets the card width, with sm between xs and md" do
    widths = %{"xs" => 320, "sm" => 460, "md" => 560, "lg" => 720, "xl" => 960}

    for {size, px} <- widths do
      html =
        html(%{size: size}, fn assigns ->
          ~H"""
          <.modal id="m" title="T" size={@size}>x</.modal>
          """
        end)

      assert html =~ "w-[#{px}px]"
    end
  end

  test "placement top/bottom anchors the card to the edge; centre keeps the centred pixels" do
    card = fn placement, extra ->
      html(%{}, fn assigns ->
        assigns = Map.merge(assigns, %{p: placement, x: extra})

        ~H"""
        <.modal id="m" title="T" placement={@p} {@x}>x</.modal>
        """
      end)
    end

    center = card.("center", %{})
    assert center =~ "top-1/2"
    assert center =~ "[transform:translate(-50%,-50%)]"

    top = card.("top", %{})
    assert top =~ "top-3"
    assert top =~ "[transform:translate(-50%,0)]"
    refute top =~ "top-1/2"
    refute top =~ "translate(-50%,-50%)"

    bottom = card.("bottom", %{})
    assert bottom =~ "bottom-3"
    assert bottom =~ "[transform:translate(-50%,0)]"
    refute bottom =~ "top-1/2"

    # the page layout follows the same rule and keeps its animation variable
    page = card.("bottom", %{layout: "page", open: true})
    assert page =~ "bottom-3"
    assert page =~ "[transform:translate(-50%,0)_var(--lu-m,)]"
  end

  test "title, description, icon and footer" do
    html =
      html(%{}, fn assigns ->
        ~H"""
        <.modal id="m" title="Delete?" description="Sure?" icon="trash" icon_tone="error">
          x
          <:footer>buttons</:footer>
        </.modal>
        """
      end)

    assert html =~ "modal-header"
    assert html =~ "<h3"
    assert html =~ "Delete?"
    assert html =~ "Sure?"
    assert html =~ "bg-neg-soft text-neg"
    assert html =~ "modal-body"
    assert html =~ "modal-footer"
    assert html =~ "buttons"
  end

  test "without a header the close button sits in the corner; chip variant has a backdrop" do
    plain = html(%{}, fn assigns -> ~H|<.modal id="m">x</.modal>| end)
    chip = html(%{}, fn assigns -> ~H|<.modal id="m" close_variant="chip">x</.modal>| end)
    none = html(%{}, fn assigns -> ~H|<.modal id="m" close_button={false}>x</.modal>| end)

    assert plain =~ "absolute top-2.5 right-2.5"
    refute plain =~ "rgba(0,0,0,.35)"
    assert chip =~ "rgba(0,0,0,.35)"
    refute none =~ "modal-close"
  end

  test "the close button closes the modal by id" do
    html = html(%{}, fn assigns -> ~H|<.modal id="m" title="T">x</.modal>| end)
    assert html =~ "remove_class"
    assert html =~ "#m"
  end

  test "on_open / on_close: event names and JS commands, target" do
    html =
      html(%{}, fn assigns ->
        ~H|<.modal id="m" on_close="closed" on_open={Phoenix.LiveView.JS.push("opened")} target="#lv">
  x
</.modal>|
      end)

    assert html =~ ~s(data-lu-on-close="closed")
    assert html =~ "data-lu-on-open"
    assert html =~ "opened"
    assert html =~ ~s(data-lu-target="#lv")
  end

  test "inline is a static preview" do
    html = html(%{}, fn assigns -> ~H|<.modal id="m" inline size="sm">x</.modal>| end)
    refute html =~ "phx-hook"
    refute html =~ "fixed inset-0"
    assert html =~ ~s(role="dialog")
    refute html =~ "aria-modal"
    assert html =~ "relative flex justify-center overflow-hidden rounded-lg bg-overlay"
  end

  test "empty default slot renders no body" do
    html =
      html(%{}, fn assigns ->
        ~H"""
        <.modal id="m" title="T">
          <:footer>f</:footer>
        </.modal>
        """
      end)

    refute html =~ "modal-body"
  end

  test "layout page: overlay + dialog only while open; a form with phx-submit" do
    assigns = %{}

    refute rendered_to_string(~H|<.modal id="m" layout="page" on_close="close">x</.modal>|) =~
             ~s(data-part="modal")

    html =
      rendered_to_string(~H|<.modal id="m" layout="page" open on_close="close" title="Novo">
  body
  <:footer>f</:footer>
</.modal>|)

    assert html =~ ~s(data-part="modal-overlay")
    assert html =~ ~r/<div[^>]*data-part="modal"/
    assert html =~ ~r/<header data-part="modal-header"/
    assert html =~ ~s(data-part="modal-body")
    refute html =~ "phx-hook"

    form =
      rendered_to_string(
        ~H|<.modal id="m" layout="page" open on_close="close" phx-submit="save" phx-change="chg">x</.modal>|
      )

    assert form =~ ~r/<form[^>]*data-part="modal"/
    assert form =~ ~s(phx-submit="save")
  end

  describe "size=\"auto\" and width" do
    test "auto: w-max, the sm width as minimum, the screen minus the backdrop padding as maximum" do
      html = html(%{}, fn assigns -> ~H|<.modal id="m" title="T" size="auto">x</.modal>| end)
      assert html =~ "w-max min-w-[min(460px,100%)]"
      assert html =~ "max-w-[calc(100%-56px)]"
      refute html =~ "max-w-full"
      refute html =~ "w-[720px]"
      assert html =~ "max-h-[calc(100%-64px)]"
    end

    test "auto with only the corner close keeps max-w-full" do
      html = html(%{}, fn assigns -> ~H|<.modal id="m" size="auto">x</.modal>| end)
      assert html =~ "w-max"
      assert html =~ "max-w-full"
    end

    test "integer and string widths go through the css variable" do
      int = html(%{}, fn assigns -> ~H|<.modal id="m" title="T" width={720}>x</.modal>| end)
      assert int =~ ~s(style="--lu-panel-w: 720px")
      assert int =~ "w-(--lu-panel-w)"
      assert int =~ "max-w-[calc(100%-56px)]"

      str =
        html(%{}, fn assigns ->
          ~H|<.modal id="m" title="T" size="sm" width="min(90vw, 900px)">x</.modal>|
        end)

      assert str =~ ~s|style="--lu-panel-w: min(90vw, 900px)"|
      refute str =~ "w-[440px]"
    end

    test "width is merged with card_style" do
      html =
        html(%{}, fn assigns ->
          ~H|<.modal id="m" title="T" width="56rem" card_style="color:red">x</.modal>|
        end)

      assert html =~ ~s(style="--lu-panel-w: 56rem;color:red")
    end

    test "an invalid width is ignored and the default does not change" do
      for bad <- ["1px; color: red", "1px}a{", "a:b", 0] do
        html =
          html(%{bad: bad}, fn assigns ->
            ~H|<.modal id="m" title="T" size="md" width={@bad}>x</.modal>|
          end)

        refute html =~ "--lu-panel-w"
        assert html =~ "w-[560px]"
      end

      default = html(%{}, fn assigns -> ~H|<.modal id="m" title="T">x</.modal>| end)
      assert default =~ "w-[720px]"
      assert default =~ "max-w-full"
      refute default =~ "style="
    end

    test "the page layout takes auto and width" do
      auto =
        html(%{}, fn assigns -> ~H|<.modal id="m" layout="page" open size="auto">x</.modal>| end)

      assert auto =~ "w-max"
      refute auto =~ "w-[620px]"

      fixed =
        html(%{}, fn assigns ->
          ~H|<.modal id="m" layout="page" open width="40rem" style="color:red">x</.modal>|
        end)

      assert fixed =~ ~s(style="--lu-panel-w: 40rem;color:red")
      assert fixed =~ "w-(--lu-panel-w)"
    end
  end

  test "placement bottom-right pins the card to the corner, with no horizontal centring" do
    assigns = %{}

    html = rendered_to_string(~H|<.modal id="m" title="T" placement="bottom-right">x</.modal>|)
    assert html =~ "items-end justify-end"
    assert html =~ "right-3 bottom-3 [transform:none]"
    refute html =~ "left-1/2"

    page =
      rendered_to_string(
        ~H|<.modal id="p" layout="page" open title="T" placement="bottom-right">x</.modal>|
      )

    assert page =~ "right-3 bottom-3"
    refute page =~ "left-1/2"

    centred = rendered_to_string(~H|<.modal id="c" title="T">x</.modal>|)
    assert centred =~ "left-1/2"
    refute centred =~ "right-3"
  end

  describe "backdrop_blur, title_tag and desc" do
    test "page layout: backdrop_blur=none drops the blur; the default keeps it" do
      assigns = %{}

      none =
        rendered_to_string(
          ~H|<.modal id="m" layout="page" open backdrop_blur="none" title="T">x</.modal>|
        )

      default = rendered_to_string(~H|<.modal id="m" layout="page" open title="T">x</.modal>|)
      assert default =~ "backdrop-blur-[2px]"
      refute none =~ "backdrop-blur-[2px]"
    end

    test "title_tag changes the element; h3 is the default" do
      assigns = %{}
      h2 = rendered_to_string(~H|<.modal id="m" title="T" title_tag="h2">x</.modal>|)
      assert h2 =~ ~r/<h2[^>]*data-part="modal-title"/
      default = rendered_to_string(~H|<.modal id="m" title="T">x</.modal>|)
      assert default =~ ~r/<h3[^>]*data-part="modal-title"/
    end

    test "desc slot holds markup and names the dialog description" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.modal id="m" title="T"><:desc>Arquivo <code class="font-mono">a.csv</code></:desc>x</.modal>
        """)

      assert html =~ ~s(data-part="modal-description")
      assert html =~ ~s(<code class="font-mono">a.csv</code>)
      assert html =~ ~s(aria-describedby="m-desc")
    end
  end

  describe "canvas options (opt-in)" do
    test "defaults unchanged" do
      h = html(%{}, fn assigns -> ~H|<.modal id="m" title="T"><:footer>f</:footer>x</.modal>| end)
      assert h =~ "rounded-lg"
      refute h =~ "rounded-2xl"
      refute h =~ "rounded-[20px]"
      assert h =~ "justify-end gap-2 px-5 pt-2 pb-5"
      refute h =~ "bg-tray"
      refute h =~ "mr-auto"
    end

    test "radius xl, avatar, footer_align and footer_tone" do
      h =
        html(%{}, fn assigns ->
          ~H"""
          <.modal id="m" title="T" radius="xl" avatar="AS" footer_align="between" footer_tone="body">
            <:footer><b>a</b><b>b</b></:footer>
            x
          </.modal>
          """
        end)

      assert h =~ "rounded-[20px]"
      refute h =~ "rounded-2xl"
      assert h =~ "rounded-[10px]!"
      assert h =~ "mr-auto"
      refute h =~ "bg-tray"
    end
  end

  describe "midone skin" do
    test "the card sits on bg-popover, the backdrop blurs, the title is 16px medium and the footer has no band" do
      html =
        html(%{}, fn assigns ->
          ~H"""
          <.modal id="m" title="Delete?"><:footer>ok</:footer>Body</.modal>
          """
        end)

      assert html =~ "midone:bg-popover"
      assert html =~ "midone:backdrop-blur-xs"
      assert html =~ "midone:font-medium"
      assert html =~ "midone:border-t-0 midone:bg-transparent"
    end
  end
end
