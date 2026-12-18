defmodule LedgerUI.Components.PaneloShellDiffTest do
  # Change tracking of the attrs the Panelo shell added: what changes reaches the client, nothing else.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import LedgerUI.DiffCase

  defp t_header(assigns) do
    ~H"""
    <.page_header title="Contatos" count={@count} padded={@padded} description={@description} />
    """
  end

  test "page_header: count and padded" do
    each_source(&t_header/1, %{count: nil, padded: false, description: "162 pessoas"},
      count: 162,
      padded: true,
      description: "166 pessoas"
    )
  end

  defp t_card(assigns) do
    ~H"""
    <.sidebar
      id="nav"
      format="card"
      nav={@nav}
      search={@search}
      plan={@plan}
      brand={%{name: "DevAction CRM"}}
    />
    """
  end

  test "sidebar card: search and plan" do
    base = %{
      nav: [%{group: "Contas", items: [%{label: "Signetum", color: "blue", navigate: "/s"}]}],
      search: %{label: "Comando", click: "p"},
      plan: %{name: "Plano Pro", text: "62% do limite", value: 62}
    }

    each_source(&t_card/1, base,
      search: %{label: "Buscar", click: "p"},
      plan: %{name: "Plano Pro", text: "70% do limite", value: 70}
    )
  end

  defp t_navbar(assigns) do
    ~H"""
    <.navbar variant={@variant}>x</.navbar>
    """
  end

  test "navbar: variant" do
    each_source(&t_navbar/1, %{variant: "default"}, variant: "bar")
  end
end
