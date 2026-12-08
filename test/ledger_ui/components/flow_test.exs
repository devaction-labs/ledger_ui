defmodule LedgerUI.Components.FlowTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Flow

  describe "layout/3" do
    test "rows follow the depth along the edges; the parent is centred over its children" do
      edges = [%{from: "a", to: "b"}, %{from: "a", to: "c"}, %{from: "b", to: "d"}]
      lay = layout(~w(a b c d), edges, node_width: 300)
      {ax, ay} = lay.positions["a"]
      {bx, by} = lay.positions["b"]
      {cx, cy} = lay.positions["c"]
      {_dx, dy} = lay.positions["d"]
      assert by == cy and by > ay and dy > by
      assert bx < cx
      # centred over the children (b and c share a row 348px apart)
      assert ax == div(bx + cx, 2) or abs(ax - (bx + cx) / 2) <= 1
      assert length(lay.edges) == 3
      assert lay.width > cx and lay.height > dy
    end

    test "without edges the nodes are a grid, four to a row" do
      lay = layout(~w(a b c d e), [])
      {_, y1} = lay.positions["a"]
      {_, y4} = lay.positions["d"]
      {x5, y5} = lay.positions["e"]
      assert y1 == y4 and y5 > y1
      assert x5 == elem(lay.positions["a"], 0)
    end

    test "edge status and selected node" do
      edges = [
        %{from: "a", to: "b", status: "done"},
        %{from: "b", to: "c", status: "error"},
        %{from: "a", to: "d"}
      ]

      lay = layout(~w(a b c d), edges, selected: "d")
      by_to = Map.new(lay.edges, &{&1.to, &1.status})
      assert by_to == %{"b" => "done", "c" => "error", "d" => "selected"}
    end

    test "labelled gaps are taller and edges to unknown nodes or cycles are harmless" do
      plain = layout(~w(a b), [%{from: "a", to: "b"}])
      labelled = layout(~w(a b), [%{from: "a", to: "b", label: "yes"}])
      assert elem(labelled.positions["b"], 1) > elem(plain.positions["b"], 1)
      assert hd(labelled.edges).label == "yes"

      cyc =
        layout(~w(a b), [%{from: "a", to: "b"}, %{from: "b", to: "a"}, %{from: "a", to: "zzz"}])

      assert map_size(cyc.positions) == 2
    end

    test "paths: straight when aligned, elbow otherwise" do
      assert path(10, 0, 10, 50, 25) == "M10 0 V50"
      assert path(10, 0, 110, 100, 50) =~ ~r/^M10 0 V34 Q10 50 26 50 H94 Q110 50 110 66 V100$/
    end

    test "positions can be overridden (dragged nodes)" do
      lay = layout(~w(a b), [%{from: "a", to: "b"}], positions: %{"b" => {500, 400}})
      assert lay.positions["b"] == {500, 400}
    end
  end

  test "renders nodes, sections, edges, labels, toolbar and panel" do
    assigns = %{edges: [%{from: "in", to: "m", label: "ok"}]}

    html =
      rendered_to_string(~H"""
      <.flow id="f" edges={@edges} on_add="add_node" on_move="move" aria-label="Triage">
        <:node
          id="in"
          kind="Trigger"
          kind_icon="check"
          icon="info"
          title="Received"
          status="done"
          metrics={[%{label: "runs", value: "12"}]}
        >
          <.flow_section label="Event">An invoice arrives.</.flow_section>
        </:node>
        <:node id="m" kind="Agent" title="Match" selected>
          <.flow_chips>
            <.flow_chip>erp.lookup</.flow_chip>
          </.flow_chips>
        </:node>
        <:actions :let={id}><button data-del={id}>Del</button></:actions>
        <:hint title="Start here">Then use +</:hint>
        <:toolbar><button>Add node</button></:toolbar>
        <:panel label="Match">
          <.flow_panel_head icon="info" title="Match" on_close="close_panel" />
          <.flow_panel_tabs>tabs</.flow_panel_tabs>
          <.flow_panel_body>fields</.flow_panel_body>
          <.flow_panel_foot><span>Edited</span><span class="sp"></span></.flow_panel_foot>
        </:panel>
      </.flow>
      """)

    for c <- [
          ~s(phx-hook="LedgerUI.Flow"),
          ~s(data-node="in"),
          ~s(data-node="m"),
          "Received",
          "Trigger",
          "An invoice arrives.",
          ~s(data-edge),
          ~s(data-from="in"),
          "ok",
          "border-accent-500",
          ~s(data-del="m"),
          "Start here",
          "Add node",
          ~s(aria-label="Match"),
          "close_panel",
          "fields",
          "tabs",
          "Edited",
          ~s(data-lu-move-event="move"),
          ~s(role="group"),
          "erp.lookup",
          "runs",
          "[&amp;_.sp]:flex-1",
          "Add step after"
        ],
        do: assert(html =~ c, "missing #{c}")

    # the + only under the node with no outgoing edge
    assert length(Regex.scan(~r/aria-label="Add step after"/, html)) == 1
  end

  test "node actions only on the selected node; x/y override the layout" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.flow id="f">
        <:node id="a" title="A" x={10} y={20} />
        <:node id="b" title="B" />
        <:actions :let={id}><i>act-{id}</i></:actions>
      </.flow>
      """)

    assert html =~ "left:10px;top:20px"
    refute html =~ "act-a"
  end

  test "steps turn on branching in the browser: handles, menu and templates" do
    assigns = %{
      steps: [
        %{key: "acao", label: "Ação", title: "Atualizar", sub: "ERP", icon: "zap", tone: "acc"},
        %{
          key: "cond",
          label: "Condição",
          title: "Valor?",
          icon: "filter",
          branches: [%{label: "Sim", tone: "pos"}, %{label: "Não", tone: "neg"}]
        }
      ]
    }

    html =
      rendered_to_string(~H"""
      <.flow id="f" steps={@steps} on_branch="added">
        <:node id="a" title="A" />
      </.flow>
      """)

    assert html =~ ~s(data-branch)
    assert html =~ ~s(data-lu-branch-event="added")
    assert length(Regex.scan(~r/data-part="flow-handle"/, html)) >= 3
    assert html =~ ~s(data-flow-template="node")
    assert html =~ ~s(data-flow-template="ghost")
    assert html =~ ~s(data-part="flow-menu")
    assert html =~ ~s(data-flow-type="cond")
    assert html =~ "&quot;label&quot;:&quot;Sim&quot;"

    plain = rendered_to_string(~H|<.flow id="g"><:node id="a" title="A" /></.flow>|)
    refute plain =~ "flow-handle"
    refute plain =~ "<template"
  end

  describe "variant compact (the editor board)" do
    @edges [
      %{from: "t", to: "a"},
      %{from: "a", to: "d", label: "dúvida"},
      %{from: "a", to: "k", label: "até 4 h"},
      %{from: "a", to: "h", label: "mais de 4 h"},
      %{from: "h", to: "s", label: "aprovado"}
    ]

    test "layout/3 reproduces the numbers of the board" do
      lay = layout(~w(t a d k h s), @edges, variant: "compact")
      assert lay.positions["t"] == {255, 24}
      assert lay.positions["a"] == {255, 176}
      assert lay.positions["d"] == {16, 360}
      assert lay.positions["k"] == {255, 360}
      assert lay.positions["h"] == {494, 360}
      assert lay.positions["s"] == {494, 548}
      assert lay.width == 738
      assert lay.height == 700

      by_to = Map.new(lay.edges, &{&1.to, &1})
      assert by_to["a"].d == "M369 160 C369 168 369 168 369 176"
      assert by_to["d"].d == "M369 312 C369 336 130 336 130 360"
      assert {by_to["d"].lx, by_to["d"].ly} == {249, 336}
      assert by_to["s"].ly == 522
    end

    test "the default layout is untouched" do
      lay = layout(~w(a b), [%{from: "a", to: "b"}])
      assert lay.positions["a"] == {40, 40}
      assert lay.positions["b"] == {40, 312}
      assert lay.height == 576
      assert hd(lay.edges).d == "M190 240 V312"
    end

    test "renders compact cards, pill labels, zoom, the panel as it is and the stage slots" do
      assigns = %{edges: @edges}

      html =
        rendered_to_string(~H"""
        <.flow id="f" variant="compact" zoom edges={@edges}>
          <:node
            id="t"
            kind="Gatilho"
            icon="zap"
            tone="info"
            title="Pedido novo"
            status="done"
            metrics={[%{label: "execuções", value: "21/sem"}]}
          >
            Um cliente abre um pedido.
          </:node>
          <:node id="a" kind="Agente" icon="bot" tone="violet" title="Entender" selected />
          <:node id="d" kind="Agente" title="Responder" />
          <:node id="k" kind="Ação" title="Criar tarefa" />
          <:node id="h" kind="Etapa humana" title="Aprovar" status="waiting" status_label="Aguardando" />
          <:node id="s" kind="Ação" title="Enviar" status="error" status_label="Erro" />
          <:stage><i data-extra>x</i></:stage>
          <:overlay><i data-over>y</i></:overlay>
          <:panel label="Inspector">
            <.flow_inspector kicker="Agente" title="Entender">
              <b>campos</b><:footer>Editado</:footer>
            </.flow_inspector>
          </:panel>
        </.flow>
        """)

      assert html =~ ~s(data-lu-curve="bezier")
      assert html =~ "min-h-[720px]"
      refute html =~ "rounded-xl"
      assert html =~ "left:255px;top:24px;width:228px"
      assert html =~ "rounded-[14px] border bg-panel p-3 shadow-sm"
      assert html =~ "data-[selected]:border-inverse"
      assert html =~ "line-clamp-2 text-[12px] leading-4 text-muted"

      assert html =~
               "mt-0.5 flex gap-3 border-t border-line pt-1.5 font-mono text-[10.5px] text-muted"

      assert html =~ "execuções: 21/sem"

      assert html =~
               "rounded-full border border-line bg-panel px-2 py-0.5 text-[11.5px] text-ink-2"

      assert html =~
               "border-warn shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-warn)_22%,transparent)]"

      assert html =~
               "border-neg shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-neg)_20%,transparent)]"

      assert html =~ "h-4 items-center rounded-sm bg-warn-soft px-[5px] text-[10.5px]"
      assert html =~ "check-circle"
      assert html =~ ~s(data-flow-zoom="out")
      assert html =~ ~s(data-flow-zoom="in")
      assert html =~ ~s(data-flow-zoom="fit")
      assert html =~ ~s(data-flow-zoom-value)
      assert html =~ "data-extra"
      assert html =~ "data-over"
      assert html =~ ~s(data-part="flow-inspector")
      assert html =~ "w-[400px] flex-none flex-col border-l border-line bg-panel"
      assert html =~ "border-t border-line bg-tray px-5 py-3"
      refute html =~ ~s(data-part="flow-panel")
    end

    test "the default has no zoom, no compact marks and keeps the framed board" do
      assigns = %{}
      html = rendered_to_string(~H|<.flow id="g"><:node id="a" title="A" /></.flow>|)
      assert html =~ "min-h-[420px] overflow-hidden rounded-xl border border-line bg-tray"
      refute html =~ "data-flow-zoom"
      refute html =~ "data-lu-curve"
    end
  end
end
