defmodule LedgerUI.Components.MidoneAuditTest do
  @moduledoc "Fase 7V: the fixes of the visual audit of the midone skin."
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.{Badge, Card, DonutList, KpiStrip, KpiTabs, Navbar, Sidebar}

  test "badge: the midone look has its own positioning context for the ::before" do
    assigns = %{}
    html = rendered_to_string(~H|<.badge color="success" variant="solid">ok</.badge>|)
    assert html =~ "midone:relative"
    assert html =~ "midone:before:absolute"
  end

  test "card: the tray heading is plain 14px ink under midone" do
    assigns = %{}
    html = rendered_to_string(~H|<.card title="Orders">
  <:panel>x</:panel>
</.card>|)
    assert html =~ "uppercase"

    for c <- ~w|midone:text-sm midone:normal-case midone:text-ink midone:tracking-normal| do
      assert html =~ c, c
    end
  end

  test "sidebar midone: an item with caret shows the chevron, right or down" do
    nav = [
      %{
        items: [
          %{label: "Orders", icon: "kanban", navigate: "/orders", caret: "down"},
          %{label: "Files", icon: "folder", navigate: "/files", caret: "right"},
          %{label: "Plain", icon: "home", navigate: "/p"}
        ]
      }
    ]

    assigns = %{nav: nav}
    html = rendered_to_string(~H|<.sidebar id="n" format="midone" nav={@nav} current="/p" />|)
    assert length(String.split(html, "data-caret")) - 1 == 2
  end

  test "donut_list: the ring has midone slices (40% and an edge) besides the arcs" do
    assigns = %{
      items: [
        %{label: "A", value: 62, pct: 62, tone: "success"},
        %{label: "B", value: 38, pct: 38, tone: "danger"}
      ]
    }

    html = rendered_to_string(~H|<.donut_list items={@items} />|)
    assert length(String.split(html, ~s(data-part="donut-slice"))) == 3
    assert html =~ "midone:block"
    assert html =~ "fill-pos/40 stroke-pos"
    assert html =~ "midone:hidden"
    assert length(String.split(html, ~s(data-part="donut-arc"))) == 3
  end

  test "kpi_tabs: an optional hint under the value" do
    assigns = %{
      tabs: [
        %{name: "a", label: "Revenue", value: "$1", hint: "$334.22 so far"},
        %{name: "b", label: "B", value: "2"}
      ]
    }

    html = rendered_to_string(~H|<.kpi_tabs id="k" tabs={@tabs} />|)
    assert html =~ "$334.22 so far"
    assert length(String.split(html, ~s(data-part="kpi-tab-hint"))) == 2
  end

  test "kpi_strip: no frame inside a midone card body, frame={false} drops it" do
    assigns = %{items: [%{label: "A", value: "1"}]}
    html = rendered_to_string(~H|<.kpi_strip items={@items} />|)
    assert html =~ "midone:in-data-[part=card-body]:border-0"
    assert html =~ "midone:in-data-[part=card-body]:bg-transparent"
    bare = rendered_to_string(~H|<.kpi_strip items={@items} frame={false} />|)
    refute bare =~ "border-line bg-panel"
  end

  test "navbar_crumbs plain: a chevron separates the items under midone, the canvas variant keeps the slash" do
    assigns = %{}

    plain =
      rendered_to_string(
        ~H|<.navbar_crumbs variant="plain" items={[%{label: "A", href: "/a"}, %{label: "B"}]} />|
      )

    assert plain =~ ~s(data-part="navbar-crumbs-chevron")
    assert plain =~ "midone:hidden"

    canvas =
      rendered_to_string(
        ~H|<.navbar_crumbs items={[%{label: "A", href: "/a"}, %{label: "B"}]} />|
      )

    refute canvas =~ "navbar-crumbs-chevron"
  end
end
