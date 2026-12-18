defmodule LedgerUI.Components.KanbanTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Kanban
  import LedgerUI.Components.Icon

  test "board has the hook, the event and a group role when labelled" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.kanban id="b" event="move" group="orders" aria-label="Funnel" active="open">
        <.kanban_column id="c" label="Open">x</.kanban_column>
      </.kanban>
      """)

    for c <- [
          ~s(phx-hook="LedgerUI.Sortable"),
          ~s(data-event="move"),
          ~s(data-group="orders"),
          ~s(role="group"),
          ~s(data-phone="open"),
          ~s(data-part="kanban"),
          "grid-flow-col",
          "auto-cols-[272px]"
        ],
        do: assert(html =~ c)
  end

  test "--cols in style leaves the grid to the style; fluid shares the width; disabled" do
    assigns = %{}
    cols = rendered_to_string(~H|<.kanban id="b" style="--cols:3">x</.kanban>|)
    refute cols =~ "grid-flow-col"
    assert cols =~ "repeat(var(--cols,3)"
    fluid = rendered_to_string(~H|<.kanban id="b" fluid disabled>x</.kanban>|)
    assert fluid =~ "auto-cols-[minmax(0,1fr)]"
    assert fluid =~ ~s(data-disabled="true")
  end

  test "accent colours the bar with the accent" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.kanban_column id="c" label="L" color="accent">x</.kanban_column>|)

    assert html =~ "[--kc:var(--lu-accent-400)]"
  end

  test "column header, count, colour, list and stats" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.kanban_column
        id="c"
        list="open"
        label="Open"
        count={2}
        color="primary"
        meta="60%"
        total="R$ 1"
        progress={60}
      >
        <:icon><.icon name="check" /></:icon>
        <:actions><button>+</button></:actions>
        cards
      </.kanban_column>
      """)

    for c <- [
          "[--kc:var(--lu-accent-600)]",
          "shadow-[inset_0_3px_0_var(--kc)]",
          ~s(data-list="open"),
          "Open",
          ~s(data-part="kanban-column-count"),
          "60%",
          "R$ 1",
          "width:60%",
          "data-part=\"kanban-column-progress\"",
          "<button>+</button>",
          "cards"
        ],
        do: assert(html =~ c)
  end

  test "work in progress limit turns the column red" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.kanban_column id="c" label="Doing" count={4} limit={3} progress={50}>x</.kanban_column>|
      )

    assert html =~ ~s(data-wip="exceeded")
    assert html =~ "[--c:var(--lu-neg)]"
    assert html =~ "text-neg"

    ok =
      rendered_to_string(
        ~H|<.kanban_column id="c" label="Doing" count={2} limit={3}>x</.kanban_column>|
      )

    refute ok =~ "data-wip"

    over =
      rendered_to_string(
        ~H|<.kanban_column id="c" label="D" count_label="5 / 3" over_limit>x</.kanban_column>|
      )

    assert over =~ ~s(data-wip="exceeded")
    assert over =~ "5 / 3"
  end

  test "empty hint shows at count 0 only (or always)" do
    assigns = %{}

    zero = rendered_to_string(~H|<.kanban_column id="c" label="L" count={0}>
  <:empty>Drop here</:empty>
</.kanban_column>|)
    assert zero =~ ~s(data-part="kanban-column-hint")
    one = rendered_to_string(~H|<.kanban_column id="c" label="L" count={1}>
  <:empty>Drop here</:empty>
</.kanban_column>|)
    refute one =~ "kanban-column-hint"
    always = rendered_to_string(~H|<.kanban_column id="c" label="L" count={1} hint="always">
  <:empty>Drop here</:empty>
</.kanban_column>|)
    assert always =~ "kanban-column-hint"

    titled =
      rendered_to_string(~H|<.kanban_column id="c" label="L" count={0}>
  <:empty title="No orders" icon="inbox">Wait</:empty>
</.kanban_column>|)

    assert titled =~ "kanban-column-empty"
    assert titled =~ "No orders"
  end

  test "disabled column is dimmed" do
    assigns = %{}
    html = rendered_to_string(~H|<.kanban_column id="c" label="L" disabled>x</.kanban_column>|)
    assert html =~ "opacity-60"
    assert html =~ ~s(data-disabled="true")
  end

  test "card item id, risk, dense and grip" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.kanban_card id="k" item="42" risk dense grip>
        <b>x</b><:actions><i>m</i></:actions>
      </.kanban_card>
      """)

    for c <- [
          "relative",
          "shadow-[0_0_0_2px_var(--lu-warn)]",
          ~s(data-id="42"),
          "p-2",
          "data-grip",
          "data-card-actions"
        ],
        do: assert(html =~ c)

    plain = rendered_to_string(~H|<.kanban_card id="k"><b>x</b></.kanban_card>|)
    refute plain =~ "data-id"
  end

  test "lost aside" do
    assigns = %{}
    html = rendered_to_string(~H|<.kanban_lost label="Lost" count={3} meta="R$ 6" list="lost" />|)

    for c <- ["Lost · R$ 6", ~s(data-list="lost"), ~s(aria-label="Lost"), ">3<", "w-[52px]"],
        do: assert(html =~ c)
  end

  test "drop_label and drop_tone go to the column; radius=lg rounds the card to 12px" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.kanban_column id="c" list="doing" label="Doing" drop_label="Drop in Doing" drop_tone="pos">
        <.kanban_card id="k" radius="lg">x</.kanban_card>
      </.kanban_column>
      """)

    assert html =~ ~s(data-lu-drop-label="Drop in Doing")
    assert html =~ ~s(data-lu-drop-tone="pos")
    assert html =~ "bg-panel rounded-[12px]"
    refute html =~ "bg-panel rounded-lg"
  end

  test "without drop_label/radius the HTML has no new attributes and the card is 12px (radius md is 8px)" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.kanban_column id="c" label="Doing">
        <.kanban_card id="k">x</.kanban_card>
      </.kanban_column>
      """)

    refute html =~ "data-lu-drop"
    assert html =~ "bg-panel rounded-[12px]"
    refute html =~ "shadow-xs"

    md = rendered_to_string(~H|<.kanban_card id="k" radius="md">x</.kanban_card>|)
    assert md =~ "bg-panel rounded-sm"
  end

  test "the Panelo column is a borderless tray and the card has a strong border" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.kanban_column id="c" label="Prospecção" count={5} tone="blue">
        <.kanban_card id="k">x</.kanban_card>
      </.kanban_column>
      """)

    assert html =~ "rounded-lg bg-tray p-2.5"
    refute html =~ "border-line bg-tray"
    assert html =~ "border-line-strong bg-panel"
    assert html =~ ~s(data-part="kanban-column-tone")
    assert html =~ "bg-tone-blue-solid"
    refute rendered_to_string(~H|<.kanban_column id="c" label="x" />|) =~ "kanban-column-tone"
  end

  test "kanban_card draws the parts: top row, title, description, meta, subtasks, footer" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.kanban_card id="k" title="Revisão do pipeline Q4" description="Passar a previsão do Q4.">
        <:badges>Em revisão</:badges>
        <:menu>mais</:menu>
        <:meta>17 set</:meta>
        <:meta>Mercado Sertão</:meta>
        <:subtasks>Ver 2 subtarefas</:subtasks>
        <:avatars>AN</:avatars>
        <:counts><span>1</span></:counts>
      </.kanban_card>
      """)

    assert html =~ ~s(data-part="kanban-card-top")
    assert html =~ ~r/kanban-card-menu[^>]*ml-auto[^>]*>\s*mais/
    assert html =~ ~r/<h4[^>]*font-medium[^>]*>\s*Revisão do pipeline Q4\s*<\/h4>/
    assert html =~ "line-clamp-2"
    assert length(Regex.scan(~r/data-part="kanban-card-meta"/, html)) == 2
    assert html =~ ~s(data-part="kanban-card-subtasks")
    assert html =~ "border-t border-line pt-2.5"
    assert html =~ ~s(data-part="kanban-card-counts")
  end

  test "a card with only the inner block draws none of the new parts" do
    assigns = %{}
    html = rendered_to_string(~H|<.kanban_card id="k"><b>x</b></.kanban_card>|)

    for p <- ~w(top title description meta subtasks footer menu counts),
        do: refute(html =~ ~s(data-part="kanban-card-#{p}"))
  end

  describe "scroll and infinite load" do
    test "defaults render no scroll, fill or sentinel" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.kanban id="b">
          <.kanban_column id="c" label="L" count={1}>x</.kanban_column>
        </.kanban>
        """)

      for c <- [
            "overflow-y-auto",
            "h-full",
            ~s(kanban-column-head"),
            "kanban-column-more",
            "viewport-bottom",
            "lu-kanban"
          ],
          do: refute(html =~ c)
    end

    test "board height=fill takes the container and caps the columns at 100%" do
      assigns = %{}
      html = rendered_to_string(~H|<.kanban id="b" height="fill">x</.kanban>|)

      for c <- ["h-full", "min-h-0", "grid-rows-[minmax(0,1fr)]", "[--lu-kanban-col-h:100%]"],
          do: assert(html =~ c)
    end

    test "column scroll caps the height with the token, scrolls thin and keeps the head sticky" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.kanban_column id="c" label="L" count={96} color="info" scroll>
          <.kanban_card id="k1" item="1">a</.kanban_card>
        </.kanban_column>
        """)

      for c <- [
            "overflow-y-auto",
            "var(--lu-kanban-max-h,calc(100dvh-14rem))",
            "[scrollbar-width:thin]",
            ~s(data-part="kanban-column-head"),
            "sticky top-0",
            ~s(data-part="kanban-column-header"),
            ~s(data-part="kanban-card")
          ],
          do: assert(html =~ c)
    end

    test "more renders the sentinel inside the list with the viewport event and the pt_BR fallback button" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.kanban_column id="c" label="L" scroll more on_more="load" more_target="#board" locale="pt_BR">
          <.kanban_card id="k1" item="1">a</.kanban_card>
        </.kanban_column>
        """)

      for c <- [
            ~s(id="c-more"),
            ~s(phx-viewport-bottom="load"),
            ~s(phx-click="load"),
            ~s(phx-target="#board"),
            ~s(type="button"),
            "Carregar mais"
          ],
          do: assert(html =~ c)

      refute html =~ "data-id=\"c-more\""
      refute html =~ "kanban-column-loading"
    end

    test "loading swaps the button for the loading row; labels can be overridden" do
      assigns = %{}

      loading =
        rendered_to_string(
          ~H|<.kanban_column id="c" label="L" more on_more="load" loading locale="en">x</.kanban_column>|
        )

      assert loading =~ ~s(data-part="kanban-column-loading")
      assert loading =~ "Loading"
      refute loading =~ "kanban-column-more-button"

      custom =
        rendered_to_string(
          ~H|<.kanban_column id="c" label="L" more on_more="load" more_label="Mais">x</.kanban_column>|
        )

      assert custom =~ ">Mais<"
    end

    test "the sentinel is not a sortable item and follows the footer" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.kanban_column id="c" label="L" more on_more="load">
          <:footer>F</:footer>
        </.kanban_column>
        """)

      [_, sentinel] = String.split(html, ~s(id="c-more"))
      refute sentinel =~ "data-id"
      refute sentinel =~ ~s(data-part="kanban-card")
      assert html =~ ~r/F.*c-more/s
    end
  end
end
