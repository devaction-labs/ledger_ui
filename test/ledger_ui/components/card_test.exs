defmodule LedgerUI.Components.CardTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Card
  import LedgerUI.Components.Button
  import LedgerUI.Components.Switch
  import LedgerUI.Components.Segmented

  test "the default is one surface: panel, hairline border, shadow-xs, header and footer rules" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card title="Revenue by plan">
        <:actions><.button size="sm">Plans</.button></:actions>
        corpo
        <:footer>trailing 12 mo</:footer>
      </.card>
      """)

    assert html =~ "rounded-[18px]"
    assert html =~ "border border-line bg-panel shadow-xs"
    assert html =~ "overflow-hidden"
    refute html =~ "bg-tray"
    refute html =~ " p-1.5"
    refute html =~ "uppercase"
    assert html =~ "text-sm leading-5 font-semibold text-ink"
    assert html =~ "border-b border-line"
    assert html =~ "border-t border-line"
    assert html =~ "Revenue by plan"
    assert html =~ ~s(data-part="card-actions")
    assert html =~ ~s(data-part="card-body")
    # the body has no border of its own
    refute html =~ ~s(card-body" class="relative min-w-0 flex-1 bg-panel p-4 rounded-lg)
    assert html =~ "trailing 12 mo"
    # the title is text, not a tooltip
    refute html =~ ~s(title=)
  end

  test "panel renders the same single surface as the tray" do
    assigns = %{}
    html = rendered_to_string(~H|<.card variant="panel">x</.card>|)
    assert html =~ "border border-line bg-panel shadow-xs"
    refute html =~ "bg-tray"
    assert html =~ "rounded-[18px]"
  end

  test "inside a nested surface (drawer, sheet, modal) the card rises to bg-raised" do
    assigns = %{}
    tray = rendered_to_string(~H|<.card title="T">x</.card>|)
    surface = rendered_to_string(~H|<.card variant="default">x</.card>|)
    composed = rendered_to_string(~H|<.card body="inset" title="T">x</.card>|)

    for html <- [tray, surface] do
      assert html =~ "in-data-[surface=nest]:bg-raised"
      assert html =~ "in-data-[surface=nest]:border-line-raised"
      assert html =~ "in-data-[surface=nest]:shadow-raised"
      assert html =~ "in-data-[surface=nest]:rounded-2xl"
    end

    assert tray =~ "in-data-[surface=nest]:bg-raised"
    assert composed =~ "in-data-[surface=nest]:[--card-panel:var(--lu-bg-raised)]"
    assert composed =~ "in-data-[surface=nest]:dark:[--card-panel:var(--lu-bg-raised)]"
    assert composed =~ "in-data-[surface=nest]:[--card-r:16px]"
    assert composed =~ "in-data-[surface=nest]:border-line-raised"
    # the card itself does not declare the frame
    refute tray =~ ~s(data-surface=)
  end

  test "the title slot and title_extra" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card>
        <:title>Markup</:title><:title_extra>(3)</:title_extra>x
      </.card>
      """)

    assert html =~ "Markup"
    assert html =~ "(3)"
  end

  test "surface variants, colour and gradient" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.card variant="gradient" gradient="sky-blue"><:title>T</:title>body</.card>|
      )

    assert html =~ "[--g1:#0ea5e9] [--g2:#2563eb]"
    assert html =~ "bg-[linear-gradient(135deg,var(--g1),var(--g2))]"
    assert html =~ ~r/<b[^>]*>T<\/b>/
    assert html =~ "body"

    solid = rendered_to_string(~H|<.card variant="solid" color="error">x</.card>|)
    assert solid =~ "[--c:var(--lu-neg)]"
    assert solid =~ "bg-(--c) text-(--c-on)"
  end

  test "the default card with body_padded={false} has a p-0 body and clips the table" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card title="Orders" body_padded={false}>
        <table data-x="t"></table>
      </.card>
      """)

    assert html =~ ~r/data-part="card-body"[^>]*class="[^"]*\bp-0\b/
    refute html =~ ~r/data-part="card-body"[^>]*class="[^"]*\bp-4\b/
    assert html =~ "overflow-hidden"
  end

  test "--tbl-edge: only the body without padding gives the table the card padding" do
    assigns = %{}

    flush =
      rendered_to_string(~H"""
      <.card title="Orders" body_padded={false}>x</.card>
      """)

    padded =
      rendered_to_string(~H"""
      <.card title="Orders">x</.card>
      """)

    assert flush =~ "[--tbl-edge:var(--card-p,16px)]"
    refute padded =~ "--tbl-edge"
  end

  test "size, shape and padded pick the padding and the radius" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.card variant="default" size="xs" shape="xl" padded={false}>x</.card>|
      )

    assert html =~ "p-0"
    refute html =~ "p-2 "
    assert html =~ "rounded-xl"
    refute html =~ "rounded-[22px]"
    assert html =~ "min-h-0"

    md = rendered_to_string(~H|<.card variant="default">x</.card>|)
    assert md =~ "p-3.5"
    assert md =~ "min-h-[92px]"
  end

  test "links render as a row with an arrow" do
    assigns = %{}
    html = rendered_to_string(~H|<.card href="/banks/1">Banco</.card>|)
    assert html =~ ~s(<a)
    assert html =~ ~s(href="/banks/1")
    assert html =~ "flex-row items-center gap-2.5"
    assert html =~ "chevron-right"
    refute rendered_to_string(~H|<.card href="/b" arrow={false}>x</.card>|) =~ "chevron-right"
  end

  test "canvas card composes its parts" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card canvas>
        <.card_header>
          <.card_heading level={3}>Profile</.card_heading>
          <.card_subheading>Sub</.card_subheading>
          <.card_actions>act</.card_actions>
        </.card_header>
        <.card_body>body</.card_body>
        <.card_footer align="between">foot</.card_footer>
      </.card>
      """)

    assert html =~ ~s(<section)
    assert html =~ ~s(data-part="card-header")
    assert html =~ "<h3"
    assert html =~ ~s(data-part="card-actions")
    assert html =~ ~s(data-part="card-body")
    assert html =~ "justify-between"
    assert html =~ ~s(data-part="card-footer")
    # the parts read the variant of the card
    assert html =~ ~s(data-lu-variant="tray")
  end

  test "heading and header sizes" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card_header size="lg">
        <.card_heading size="xl" level={1}>X</.card_heading>
      </.card_header>
      """)

    assert html =~ "min-h-[52px]"
    assert html =~ "text-[18px]"
    assert html =~ "<h1"
  end

  test "flat is the sunken surface; canvas and page are aliases" do
    assigns = %{}
    assert rendered_to_string(~H|<.card variant="flat">x</.card>|) =~ "bg-sunken"
    assert rendered_to_string(~H|<.card variant="canvas">x</.card>|) =~ "bg-sunken"
    assert rendered_to_string(~H|<.card variant="page">x</.card>|) =~ "bg-panel"
  end

  test "card_body padded={false} drops the padding" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.card canvas>
  <.card_body padded={false}>x</.card_body>
</.card>|)

    assert html =~ "p-0"
    refute html =~ "p-4"
  end

  describe "composed card (body)" do
    test "without body nothing changes: no composed markup" do
      assigns = %{}
      html = rendered_to_string(~H|<.card title="T">x</.card>|)
      refute html =~ "data-lu-body"
      refute html =~ "--card-p"
    end

    test "each body treatment and variant is on the root" do
      assigns = %{}

      for body <- ~w(seamless divided separated inset flush) do
        assigns = %{body: body}

        html =
          rendered_to_string(~H|<.card body={@body} variant="muted"><:title>T</:title>x</.card>|)

        assert html =~ ~s(data-lu-body="#{body}")
        assert html =~ ~s(data-lu-variant="muted")
        assert html =~ "bg-(--card-band)"
      end

      inset = rendered_to_string(~H|<.card body="inset"><:title>T</:title>x</.card>|)
      # the tray look is gone: header border-b, footer border-t, a bare body
      refute inset =~ "rounded-[calc(var(--card-r)-var(--card-gap))]"
      refute inset =~ "bg-[linear-gradient(var(--card-band),var(--card-band))]"
      assert inset =~ "[&amp;&gt;[data-part=card-header]]:border-b"
      assert inset =~ "[&amp;&gt;[data-part=card-footer]]:border-t"

      outline = rendered_to_string(~H|<.card body="seamless" variant="outline">x</.card>|)
      assert outline =~ "border-line-strong bg-transparent"
      # other variants fall back to default
      glow = rendered_to_string(~H|<.card body="seamless" variant="glow">x</.card>|)
      assert glow =~ ~s(data-lu-variant="default")
    end

    test "sizes set the variables" do
      for {size, p} <- [{"xs", "12px"}, {"sm", "14px"}, {"md", "16px"}, {"lg", "24px"}] do
        assigns = %{size: size}
        html = rendered_to_string(~H|<.card body="divided" size={@size}>x</.card>|)
        assert html =~ "[--card-p:#{p}]"
      end
    end

    test "header: title, description, trailing and leading actions, footer" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.card body="inset">
          <:title>Profile</:title>
          <:description>Manage details</:description>
          <:actions placement="start"><.button size="sm">L</.button></:actions>
          <:actions><.button size="sm">R</.button></:actions>
          corpo
          <:footer>All changes saved</:footer>
        </.card>
        """)

      assert html =~ "Profile"
      assert html =~ "Manage details"
      assert html =~ ~s(data-part="card-subheading")
      assert html =~ "margin-inline-start"
      assert html =~ "margin-inline-end"
      assert html =~ "justify-between"
      assert html =~ "All changes saved"
      [head | _] = String.split(html, ~s(data-part="card-body"))
      assert head =~ "L" and head =~ "R"
      # the leading actions come before the heading, the trailing ones after it
      assert :binary.match(head, "margin-inline-start") < :binary.match(head, "Profile")
      assert :binary.match(head, "Profile") < :binary.match(head, "margin-inline-end")
    end

    test "bleed slot fills the body edge to edge and the footer keeps its padding" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.card body="inset">
          <:bleed><img src="/a.png" alt="" /></:bleed>
          <:footer>Forest path</:footer>
        </.card>
        """)

      assert html =~ ~s(data-part="card-bleed")
      assert html =~ "overflow-hidden"
      assert html =~ "<img"
      refute html =~ ~s(data-part="card-body")
      assert html =~ ~s(data-part="card-footer")
    end

    test "canvas with body keeps the parts as the content" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.card body="separated" canvas>
          <.card_header>
            <.card_heading>H</.card_heading>
          </.card_header>
          <.card_body>B</.card_body>
          <.card_footer>F</.card_footer>
        </.card>
        """)

      assert html =~ ~s(data-lu-body="separated")
      assert html =~ ~s(data-part="card-header")
      assert html =~ ~s(data-part="card-body")
      assert html =~ ~s(data-part="card-footer")
    end

    test "links ignore body" do
      assigns = %{}
      html = rendered_to_string(~H|<.card href="/x" body="inset">x</.card>|)
      refute html =~ "data-lu-body"
    end
  end

  test "card_header and card_footer padded={false} are sub-sections" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card_header padded={false}>h</.card_header><.card_footer padded={false}>f</.card_footer>
      """)

    assert html =~ "p-0"
    refute html =~ "pl-3.5"
  end

  describe "composed card, canvas look (#54)" do
    defp unesc(rendered),
      do:
        rendered
        |> rendered_to_string()
        |> String.replace("&amp;&gt;", "&>")
        |> String.replace("&gt;", ">")

    test "inset no longer tightens at md: every size keeps the size paddings" do
      assigns = %{}
      md = unesc(~H|<.card body="inset" size="md"><:title>T</:title>x</.card>|)
      refute md =~ "[&>[data-part=card-header]]:pl-3"
      refute md =~ "[&>[data-part=card-footer]]:pt-[9px]"
      assert md =~ "[&>[data-part=card-header]]:px-(--card-p)"

      sm = unesc(~H|<.card body="inset" size="sm"><:title>T</:title>x</.card>|)
      assert sm =~ "[&>[data-part=card-header]]:px-(--card-p)"
      refute sm =~ "[&>[data-part=card-footer]]:pt-[9px]"

      divided = unesc(~H|<.card body="divided"><:title>T</:title>x</.card>|)
      assert divided =~ "[&>[data-part=card-header]]:px-(--card-p)"
    end

    test "flat: the panel without border or shadow" do
      assigns = %{}

      html =
        unesc(~H|<.card body="inset" variant="flat"><:title>T</:title>x</.card>|)

      assert html =~ ~s(data-lu-variant="flat")
      assert html =~ "bg-(--card-panel)"
      assert html =~ "border-transparent"
      assert html =~ "shadow-none"
      refute html =~ "p-[calc(var(--card-gap)-1px)]"
    end

    test "meta slot in the title" do
      assigns = %{}

      html =
        unesc(~H|<.card body="inset">
  <:title>T</:title><:meta>(3)</:meta>x
</.card>|)

      assert html =~ ~s(data-part="card-meta")
      assert html =~ "text-[13px] leading-none font-normal"
      assert html =~ "(3)"
    end
  end

  describe "inner panel (inset_panel, flush_panel)" do
    test "inset_panel: a gap, a concentric corner and no rules on header and footer" do
      assigns = %{}

      html =
        unesc(~H"""
        <.card body="inset_panel" variant="soft">
          <:title>T</:title>
          x
          <:footer>f</:footer>
        </.card>
        """)

      assert html =~ ~s(data-lu-body="inset_panel")
      assert html =~ "[--card-ir:calc(var(--card-r)-var(--card-gap)-1px)]"
      assert html =~ "[&>[data-part=card-body]]:mx-(--card-gap)"
      assert html =~ "[&>[data-part=card-body]]:rounded-(--card-ir)"
      refute html =~ "[&>[data-part=card-header]]:border-b"
      refute html =~ "[&>[data-part=card-footer]]:border-t"
    end

    test "flush_panel: no gap, the panel lies over the border of the card" do
      assigns = %{}
      html = unesc(~H|<.card body="flush_panel" variant="soft"><:title>T</:title>x</.card>|)

      assert html =~ "[--card-ir:var(--card-r)]"
      assert html =~ "[&>[data-part=card-body]]:-mx-px"
      refute html =~ "mx-(--card-gap)"
    end

    test "the panel is raised on a tinted card and a well on a panel card" do
      for body <- ~w(inset_panel flush_panel) do
        for variant <- ~w(soft muted filled) do
          assigns = %{body: body, variant: variant}
          html = unesc(~H|<.card body={@body} variant={@variant}>x</.card>|)
          assert html =~ "[&>[data-part=card-body]]:shadow-xs"
        end

        for variant <- ~w(default flat outline) do
          assigns = %{body: body, variant: variant}
          html = unesc(~H|<.card body={@body} variant={@variant}>x</.card>|)
          assert html =~ "[--card-inner:"
          refute html =~ "[&>[data-part=card-body]]:shadow-xs"
        end
      end
    end

    test "muted and filled have a lighter panel in dark, written out for the Tailwind scanner" do
      assigns = %{}
      html = unesc(~H|<.card body="inset_panel" variant="filled">x</.card>|)
      class = "dark:[--card-inner:color-mix(in_oklab,var(--lu-bg-panel),white_12%)]"
      assert html =~ class
      assert File.read!("lib/ledger_ui/components/card.ex") =~ class
    end

    test "the image of the bleed slot is the panel" do
      assigns = %{}

      html =
        unesc(~H"""
        <.card body="inset_panel">
          <:bleed><img src="/a.png" alt="" /></:bleed>
          <:footer>Forest path</:footer>
        </.card>
        """)

      refute html =~ ~s(data-part="card-body")
      assert html =~ "[&>[data-part=card-bleed]]:mx-(--card-gap)"
      assert html =~ "[&>[data-part=card-bleed]]:rounded-(--card-ir)"
    end

    test "size canvas takes the panel too" do
      assigns = %{}
      html = unesc(~H|<.card body="inset_panel" size="canvas"><:title>T</:title>x</.card>|)
      assert html =~ "[--card-inner:"
      assert html =~ "[&>[data-part=card-body]]:mx-(--card-gap)"
    end

    test "the other bodies have no inner panel" do
      for body <- ~w(seamless divided separated inset flush) do
        assigns = %{body: body}
        html = unesc(~H|<.card body={@body} variant="soft"><:title>T</:title>x</.card>|)
        refute html =~ "--card-inner"
        refute html =~ "--card-edge"
      end
    end
  end

  test "loading swaps the body for skeleton lines and keeps header and footer" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card title="Revenue" loading loading_rows={4}>
        corpo-real
        <:footer>rodape</:footer>
      </.card>
      """)

    refute html =~ "corpo-real"
    assert html =~ "Revenue"
    assert html =~ "rodape"
    assert html =~ ~s(aria-busy="true")
    assert length(String.split(html, ~s(data-part="skeleton"))) == 5
  end

  test "loading also applies to the composed card" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card body="inset" loading><:title>T</:title>corpo-real</.card>
      """)

    refute html =~ "corpo-real"
    assert html =~ ~s(data-part="skeleton")
  end

  test "frame=tray: bg-tray frame, uppercase title without a rule, body as an inner panel" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card frame="tray" title="Open tasks">
        <:actions>act</:actions>
        body
        <:footer>foot</:footer>
      </.card>
      """)

    assert html =~ "bg-tray p-1.5"
    assert html =~ "uppercase"
    assert html =~ "rounded-xl border border-line bg-panel"
    refute html =~ "border-b border-line"
    refute html =~ "border-t border-line"
  end

  test "the default frame keeps the single surface card" do
    assigns = %{}
    html = rendered_to_string(~H|<.card title="T">
  b<:footer>f</:footer>
</.card>|)
    refute html =~ "bg-tray"
    assert html =~ "border-b border-line"
    assert html =~ "border-t border-line"
  end

  describe "size canvas (#196)" do
    test "the Aurora canvas metric, opt-in" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.card body="inset" size="canvas">
          <:title>T</:title>
          <:meta>3</:meta>
          <:actions><.button size="sm">A</.button></:actions>
          x
          <:footer>f</:footer>
        </.card>
        """)

      assert html =~ "[--card-r:20px]"
      assert html =~ "[--card-py:12px]"
      assert html =~ "[--card-fs:14px]"
      assert html =~ "[--card-dfs:12.5px]"
      assert html =~ "[&amp;&gt;[data-part=card-header]]:min-h-[52px]"
      assert html =~ "[&amp;_[data-part=card-heading]]:font-medium"
      assert html =~ "[&amp;_[data-part=card-heading]]:tracking-[-.005em]"
      assert html =~ "[&amp;&gt;[data-part=card-footer]]:py-2.5"
      refute html =~ "[&amp;&gt;[data-part=card-footer]]:py-(--card-py)"
      refute html =~ "[&amp;&gt;[data-part=card-header]]:min-h-0"
      refute html =~ "shadow-xs"
      refute html =~ "white_3.5%"
      assert html =~ "border border-line bg-(--card-panel)"
    end

    test "shape plain is the 14px radius; md is unchanged" do
      assigns = %{}

      plain =
        rendered_to_string(
          ~H|<.card body="inset" size="canvas" shape="plain"><:title>T</:title>x</.card>|
        )

      assert plain =~ "[--card-r:14px]"

      md = rendered_to_string(~H|<.card body="inset"><:title>T</:title>x</.card>|)
      assert md =~ "shadow-xs"
      assert md =~ "[--card-r:18px]"
      assert md =~ "[&amp;&gt;[data-part=card-header]]:min-h-0"
      refute md =~ "min-h-[52px]"
    end
  end

  test "a progress inside a solid card has a track of on-accent at 18% and an on-accent bar" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.card variant="solid" color="primary">
        <LedgerUI.Components.Progress.progress value={85} />
      </.card>
      """)

    assert html =~
             "[&amp;_[data-part=progress]]:bg-[color-mix(in_oklab,var(--solid-on)_18%,transparent)]"

    assert html =~ "[&amp;_[data-part=progress-bar]]:bg-(--solid-on)"
    assert html =~ "[--solid-on:var(--c-on)]"
    assert html =~ ~s(data-part="progress")

    plain = rendered_to_string(~H|<.card variant="default">x</.card>|)
    refute plain =~ "data-part=progress"
  end

  describe "header actions (#391)" do
    defp actions_tags(html) do
      ~r/<div data-part="card-actions" class="[^"]*"/
      |> Regex.scan(String.replace(html, "&gt;", ">"))
      |> Enum.map(&hd/1)
    end

    test "trailing actions: a line-high box, the hang to the side only with a kit button at the end" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.card body="inset">
          <:title>T</:title>
          <:actions><.button size="sm">R</.button></:actions>
          x
        </.card>
        """)

      [tag] = actions_tags(html)
      assert tag =~ "h-(--card-line)"
      assert tag =~ "items-center"
      refute tag =~ "margin-block"

      assert tag =~
               "[&:has(>:is([data-part=button],[data-part=icon-button]):last-child,>:last-child_:is([data-part=button],[data-part=icon-button]))]"

      assert tag =~ "]:[margin-inline-end:calc("
      assert html =~ "data-part=\"button\""
    end

    test "a switch or a segmented at the end gets the same box and no bare margin" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.card body="inset">
          <:title>T</:title>
          <:actions><.switch id="sw" name="a" label="On" /></:actions>
          <:actions placement="start">
            <.segmented id="sg" value="a" options={~w(a b)} />
          </:actions>
          x
        </.card>
        """)

      [lead, trail] = actions_tags(html)
      # the lead slot is first in the markup, the trail one after the heading
      assert lead =~ "h-(--card-line)" and trail =~ "h-(--card-line)"

      assert lead =~
               "[&:has(>:is([data-part=button],[data-part=icon-button]):first-child,>:first-child_:is([data-part=button],[data-part=icon-button]))]"

      assert trail =~
               "[&:has(>:is([data-part=button],[data-part=icon-button]):last-child,>:last-child_:is([data-part=button],[data-part=icon-button]))]"

      # the margin sits only behind the :has() variant
      refute lead =~ ~r/(?<!\]:)\[margin-inline-start/
      refute trail =~ ~r/(?<!\]:)\[margin-inline-end/
      assert html =~ ~s(data-part="switch")
      assert html =~ ~s(data-part="segmented")
    end

    test "size canvas hangs -4px only behind the button condition" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.card body="inset" size="canvas">
          <:title>T</:title>
          <:actions><.button size="sm">R</.button></:actions>
          x
        </.card>
        """)

      html = String.replace(html, "&gt;", ">")

      assert html =~
               "card-actions].ml-auto:has(>:is([data-part=button],[data-part=icon-button]):last-child,>:last-child_:is([data-part=button],[data-part=icon-button]))]:[margin-inline-end:-4px]"

      assert html =~
               "card-actions]:not(.ml-auto):has(>:is([data-part=button],[data-part=icon-button]):first-child,>:first-child_:is([data-part=button],[data-part=icon-button]))]:[margin-inline-start:-4px]"

      refute html =~ "[margin-block:-4px]"
    end
  end
end
