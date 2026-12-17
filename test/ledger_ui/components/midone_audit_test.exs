defmodule LedgerUI.Components.MidoneAuditTest do
  @moduledoc "Fase 7V: the fixes of the visual audit of the midone skin."
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest

  import LedgerUI.Components.{
    Badge,
    Card,
    Checkbox,
    DonutList,
    Drawer,
    Input,
    KpiStrip,
    KpiTabs,
    Modal,
    Navbar,
    Sidebar,
    Tabs,
    Textarea
  }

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

  test "navbar_crumbs plain: a chevron separates the items under midone, both variants (the slash stays for the default palette)" do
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

    assert canvas =~ "navbar-crumbs-chevron"
  end

  test "input and textarea take the template heights under midone (32 / 36 / 40, textarea 48 / 64)" do
    assigns = %{}

    for {size, h} <- [{"sm", "midone:h-8"}, {"md", "midone:h-9"}, {"lg", "midone:h-10"}] do
      assigns = %{size: size}
      html = rendered_to_string(~H|<.input name="x" size={@size} />|)
      assert html =~ h, size
    end

    ta = rendered_to_string(~H|<.textarea name="x" size="sm" />|)
    assert ta =~ "midone:min-h-12"
    assert rendered_to_string(~H|<.textarea name="x" />|) =~ "midone:min-h-16"
  end

  test "checkbox is 16px under midone with a 12px gap, tabs boxed 28px, modal and drawer close are a round button" do
    assigns = %{}
    cb = rendered_to_string(~H|<.checkbox name="a" label="A" />|)
    assert cb =~ "midone:size-4"
    assert cb =~ "midone:gap-3"

    tabs =
      rendered_to_string(~H"""
      <.tabs id="t" variant="boxed">
        <:tab name="a">A</:tab>
      </.tabs>
      """)

    assert tabs =~ "midone:h-7"
    modal = rendered_to_string(~H|<.modal inline id="m" title="T">x</.modal>|)
    assert modal =~ "midone:rounded-full"
    assert modal =~ "midone:-top-2"
    drawer = rendered_to_string(~H|<.drawer inline id="d" title="T">x</.drawer>|)
    assert drawer =~ "midone:rounded-full"
  end
end
