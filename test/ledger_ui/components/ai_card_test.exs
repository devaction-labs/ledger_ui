defmodule LedgerUI.Components.AiCardTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "the violet sparkles box, the title and the text" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.ai_card locale="pt_BR">A Signetum fechou o plano Enterprise.</.ai_card>
      """)

    assert html =~ "rounded-lg border border-line-strong bg-panel p-4"
    assert html =~ "bg-tone-violet-bg text-tone-violet-fg"
    assert html =~ ~s(data-icon="sparkles")
    assert html =~ ">Resumo da IA</h3>"
    assert html =~ "text-[13.5px] leading-5 text-ink-2"
    assert html =~ "A Signetum fechou o plano Enterprise."
    refute html =~ "aria-busy"
  end

  test "the English title, an own title, meta, actions and loading" do
    assigns = %{}

    en = rendered_to_string(~H|<.ai_card locale="en">x</.ai_card>|)
    assert en =~ ">AI summary</h3>"

    html =
      rendered_to_string(~H"""
      <.ai_card title="Resumo da conta" loading>
        texto
        <:meta>há 2 min</:meta>
        <:actions>COPIAR</:actions>
      </.ai_card>
      """)

    assert html =~ ">Resumo da conta</h3>"
    assert html =~ ~s(aria-busy="true")
    assert html =~ "há 2 min"
    assert html =~ "COPIAR"
  end
end
