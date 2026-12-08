defmodule LedgerUI.Components.BoardGaps026Test do
  @moduledoc "The 0.26 attrs taken from the DevAction Hub boards (flow editor, toast, search input): each new class, and the default HTML unchanged."
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Flow
  import LedgerUI.Components.Input
  import LedgerUI.Components.Tabs
  import LedgerUI.Components.Toast
  import LedgerUI.Components.EmptyState

  describe "flow_inspector" do
    test "the default body is cut and the tabs are not wrapped" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.flow_inspector title="Entender">
          <:tabs>
            <.tabs id="t" selected="a">
              <:tab name="a">A</:tab>
            </.tabs>
          </:tabs>
          campos
        </.flow_inspector>
        """)

      assert html =~ ~s(class="flex flex-1 flex-col gap-4 overflow-hidden p-5")
      refute html =~ "overflow-auto"
      refute html =~ "flow-inspector-tabs"
    end

    test "body_scroll makes the body a scroll area" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.flow_inspector title="Entender" body_scroll>campos</.flow_inspector>
        """)

      assert html =~ ~s(class="flex min-h-0 flex-1 flex-col gap-4 overflow-auto p-5")
      refute html =~ "overflow-hidden"
    end

    test "tabs_pad puts the padding of the boards on the tab list" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.flow_inspector title="Entender" tabs_pad="md">
          <:tabs>
            <.tabs id="t" selected="a">
              <:tab name="a">A</:tab>
            </.tabs>
          </:tabs>
          campos
        </.flow_inspector>
        """)

      assert html =~ ~s(data-part="flow-inspector-tabs")
      assert html =~ "[&amp;_[data-part=tabs-list]]:px-5"
      assert html =~ ~s(data-part="tabs-list")

      sm =
        rendered_to_string(~H"""
        <.flow_inspector title="Entender" tabs_pad="sm">
          <:tabs><b>tabs</b></:tabs>
          campos
        </.flow_inspector>
        """)

      assert sm =~ "[&amp;_[data-part=tabs-list]]:px-4"
    end

    test "tabs_pad without a :tabs slot draws nothing extra" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.flow_inspector title="Entender" tabs_pad="md">campos</.flow_inspector>|
        )

      refute html =~ "flow-inspector-tabs"
    end
  end

  describe "flow compact" do
    defp compact(assigns) do
      ~H"""
      <.flow id="f" variant="compact" on_add="add" {@opts}>
        <:node id="t" kind="Gatilho" title="Release publicada" />
      </.flow>
      """
    end

    test "the default + is the solid button stuck to the leaf" do
      html = rendered_to_string(compact(%{opts: []}))
      assert html =~ "absolute bottom-[-16px] left-1/2 -translate-x-1/2"
      refute html =~ "flow-add"
      refute html =~ "border-dashed"
      assert html =~ "left:16px;top:24px;width:228px"
    end

    test "add_style dashed draws the dashed + below the card with a line from it" do
      html = rendered_to_string(compact(%{opts: [add_style: "dashed"]}))
      assert html =~ ~s(data-part="flow-add-line")
      assert html =~ "absolute top-full left-1/2 h-10 w-px bg-line-strong"
      assert html =~ ~s(data-part="flow-add")
      assert html =~ "top-[calc(100%+40px)]"
      assert html =~ "size-8"
      assert html =~ "rounded-full border border-dashed border-line-strong bg-panel text-muted"
      assert html =~ ~s(phx-click="add")
      assert html =~ ~s(phx-value-id="t")
      refute html =~ "bottom-[-16px]"
    end

    test "the dashed + makes room in the stage and needs on_add" do
      solid = rendered_to_string(compact(%{opts: []}))
      dashed = rendered_to_string(compact(%{opts: [add_style: "dashed"]}))
      [_, h1] = Regex.run(~r/data-flow-stage.*?height:(\d+)px/s, solid)
      [_, h2] = Regex.run(~r/data-flow-stage.*?height:(\d+)px/s, dashed)
      assert String.to_integer(h2) == String.to_integer(h1) + 56

      assigns = %{}

      none =
        rendered_to_string(~H"""
        <.flow id="f" variant="compact" add_style="dashed">
          <:node id="t" title="x" />
        </.flow>
        """)

      refute none =~ "flow-add"
    end

    test "node_width and node_top size the cards like FluxoNovo" do
      html = rendered_to_string(compact(%{opts: [node_width: 260, node_top: 64]}))
      assert html =~ "left:16px;top:64px;width:260px"
      assert html =~ ~s(data-lu-node-width="260")
    end

    test "layout/3 takes the top offset" do
      assert layout(~w(a), [], variant: "compact", top: 64).positions["a"] == {16, 64}
      assert layout(~w(a), [], variant: "compact").positions["a"] == {16, 24}
      assert layout(~w(a), [], top: 10).positions["a"] == {40, 10}
    end
  end

  describe "board toast (ClientesImportados)" do
    test "title, dimmed description and a plain link action in the toast the hook draws" do
      payload =
        toast_payload("2 clientes importados",
          look: "board",
          icon: "check-circle",
          description: "5 cobranças foram para o Fluxo de caixa.",
          action: [label: "Ver no Fluxo de caixa", navigate: "/app/cashflow"]
        )

      assert payload["look"] == "board"
      assert payload["description"] =~ "Fluxo de caixa"

      assert payload["actions"] == [
               %{"label" => "Ver no Fluxo de caixa", "navigate" => "/app/cashflow"}
             ]
    end

    test "status_toast look board renders the three lines of the board" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.status_toast
          look="board"
          icon="check-circle"
          title="2 clientes importados"
          description="5 cobranças foram para o Fluxo de caixa."
        >
          <:action navigate="/app/cashflow">Ver no Fluxo de caixa</:action>
        </.status_toast>
        """)

      assert html =~ "text-[14px] font-medium"
      assert html =~ "text-[13px] text-white/70"

      assert html =~
               "ml-2 cursor-pointer border-0 bg-transparent p-0 text-[13px] font-semibold text-white no-underline"

      assert html =~ "Ver no Fluxo de caixa"
    end
  end

  describe "search input icon" do
    test "icon_tone muted is the 16px muted icon of the boards" do
      assigns = %{}
      html = rendered_to_string(~H|<.input name="q" icon="search" icon_tone="muted" />|)
      assert html =~ "align-middle size-4 text-muted"
      assert html =~ "text-muted"
    end
  end

  describe "empty_state tile" do
    test "is the bordered box of SistemasVazio" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.empty_state variant="tile" icon="server" title="Adicione">x</.empty_state>|
        )

      assert html =~
               "grid size-14 place-items-center rounded-[18px] border border-line bg-panel text-ink-2 shadow-xs"
    end
  end
end
