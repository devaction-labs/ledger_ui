defmodule LedgerUI.Components.VehicleTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Vehicle

  alias LedgerUI.Components.Vehicle
  alias Phoenix.LiveView.JS

  defp count(html, text), do: length(String.split(html, text)) - 1

  describe "vehicle" do
    test "every type has a side and a top drawing" do
      drawings =
        for type <- Vehicle.types(), view <- ~w(side top) do
          assigns = %{type: type, view: view}
          html = rendered_to_string(~H|<.vehicle type={@type} view={@view} />|)
          assert html =~ ~s(data-type="#{type}")
          assert html =~ "var(--vc)"

          # the art is trusted markup: well-formed, no script and no id that would repeat in the page
          refute html =~ ~r/<script| id=| on[a-z]+=/
          html
        end

      assert length(Enum.uniq(drawings)) == 14
    end

    test "decorative without a label, an image with one" do
      assigns = %{}
      html = rendered_to_string(~H|<.vehicle />|)
      assert html =~ ~s(aria-hidden="true")
      refute html =~ "role="

      html = rendered_to_string(~H|<.vehicle label="Van 12" width={90} facing="right" />|)
      assert html =~ ~s(role="img") and html =~ ~s(aria-label="Van 12")
      refute html =~ "aria-hidden"
      assert html =~ "width:90px" and html =~ "-scale-x-100"
    end
  end

  describe "vehicle_load" do
    @bays [
      %{id: "A1", weight: "480 kg", detail: "SSA-FEC"},
      %{id: "A2", weight: "500 kg", state: "available"},
      %{id: "A3", state: "blocked"},
      %{"id" => "A4"}
    ]

    test "the grid comes from the data; only selectable bays are buttons" do
      assigns = %{bays: @bays}

      html =
        rendered_to_string(
          ~H|<.vehicle_load id="l" bays={@bays} cols={3} selected="A2" on_select="pick" locale="pt_BR" />|
        )

      assert html =~ "repeat(3,minmax(0,1fr));grid-template-rows:repeat(2,"
      assert count(html, "<button") == 3
      assert count(html, ~s(phx-click="pick")) == 3
      assert html =~ ~s(phx-value-id="A2")
      assert count(html, ~s(aria-pressed="true")) == 1
      assert html =~ "Disponível" and html =~ "Bloqueada"
      assert html =~ ~s(aria-label="Carga")
    end

    test "without on_select there is no button; a function gives each bay its JS" do
      assigns = %{bays: @bays}
      html = rendered_to_string(~H|<.vehicle_load id="l" bays={@bays} />|)
      refute html =~ "<button"

      html =
        rendered_to_string(
          ~H|<.vehicle_load id="l" bays={@bays} on_select={&JS.push("go", value: %{bay: &1})} />|
        )

      assert html =~ "go" and html =~ "A2"
    end

    test "without `selected` no bay is selected, not even one with an empty id" do
      assigns = %{bays: [%{id: "", weight: "1 kg"}, %{id: "A1"}]}
      html = rendered_to_string(~H|<.vehicle_load id="l" bays={@bays} on_select="pick" />|)
      refute html =~ "data-selected"
      refute html =~ ~s(aria-pressed="true")
    end

    test "an empty load and more than three rows still render; a bad state raises" do
      assigns = %{
        bays: for(n <- 1..8, do: %{id: "b#{n}", detail: "HIDDEN"}),
        bad: [%{id: 1, state: "x"}]
      }

      assert rendered_to_string(~H|<.vehicle_load id="l" bays={[]} />|) =~ "vehicle-load"
      refute rendered_to_string(~H|<.vehicle_load id="l" cols={2} bays={@bays} />|) =~ "HIDDEN"

      assert_raise ArgumentError, ~r/bay state/, fn ->
        rendered_to_string(~H|<.vehicle_load id="l" bays={@bad} />|)
      end
    end
  end

  describe "vehicle_card" do
    test "status, trip, progress and the click layer" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.vehicle_card
  title="FT-204"
  from="SSA"
  to="FEC"
  status="Em rota"
  live
  progress={64.4}
  selected
  on_select="pick"
/>|)

      assert html =~ "FT-204" and html =~ "SSA" and html =~ "FEC" and html =~ "Em rota"
      assert html =~ ~s(aria-valuenow="64") and html =~ "width:64%"
      assert html =~ ~s(aria-pressed="true") and html =~ ~s(phx-click="pick")
    end

    test "only the title: no bar, no button; progress stays in 0..100" do
      assigns = %{}
      html = rendered_to_string(~H|<.vehicle_card title="x" />|)
      refute html =~ "progressbar"
      refute html =~ "<button"
      assert rendered_to_string(~H|<.vehicle_card title="x" progress={140} />|) =~ "width:100%"
      assert rendered_to_string(~H|<.vehicle_card title="x" progress={0} />|) =~ "width:0%"
    end
  end
end
