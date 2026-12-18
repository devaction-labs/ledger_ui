defmodule LedgerUI.Components.RecordPageTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "company: header, tabs, timeline column and the details panel" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.record_page title="Signetum" subtitle="Ferramentas dev · Feira de Santana, BA" locale="pt_BR">
        <:chips><span>CHIP</span></:chips>
        <:tabs>
          <nav>TABS</nav>
        </:tabs>
        TIMELINE
        <:details>DETALHES</:details>
      </.record_page>
      """)

    assert html =~ ~s(data-variant="company")
    assert html =~ "lg:grid-cols-[minmax(0,1fr)_300px]"
    assert html =~ "size-10"
    assert html =~ "rounded-md bg-inverse text-on-inverse"
    assert html =~ "text-xl leading-7 font-semibold tracking-[-.02em]"
    assert html =~ "Signetum"
    assert html =~ "CHIP"
    assert html =~ "TABS"
    assert html =~ "TIMELINE"
    assert html =~ ~r/<aside[^>]*aria-label="Detalhes do registro"/
    assert html =~ "lg:border-l lg:border-line lg:pl-5"
    assert html =~ ~r/<h2[^>]*>Detalhes do registro<\/h2>/
    assert html =~ "DETALHES"
  end

  test "company: the title of the details panel is a text of I18n and the attr wins" do
    assigns = %{}

    en = rendered_to_string(~H|<.record_page title="A" locale="en">x</.record_page>|)
    assert en =~ "Record details"

    own =
      rendered_to_string(~H|<.record_page title="A" details_title="Ficha">x</.record_page>|)

    assert own =~ ">Ficha</h2>"
  end

  test "contact: header card, actions and three columns" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.record_page variant="contact" title="Michael Ekström" subtitle="Cofundador na Lumora">
        <:avatar><i>AVATAR</i></:avatar>
        <:actions><b>EDITAR</b></:actions>
        <:left>ESQ</:left>
        CENTRO
        <:right>DIR</:right>
      </.record_page>
      """)

    assert html =~ ~s(data-variant="contact")
    assert html =~ "rounded-lg border border-line-strong bg-panel p-4"
    assert html =~ "text-[22px] leading-7 font-semibold tracking-[-.02em]"
    assert html =~ "lg:grid-cols-[300px_minmax(0,1fr)_300px]"
    assert html =~ "AVATAR"
    assert html =~ "EDITAR"
    assert [_, _, _] = Regex.scan(~r/data-part="record-column"/, html)
    {esq, _} = :binary.match(html, "ESQ")
    {centro, _} = :binary.match(html, "CENTRO")
    {dir, _} = :binary.match(html, "DIR")
    assert esq < centro and centro < dir
    refute html =~ "<aside"
  end

  test "an event: icon box in the tone, people, sentence with names, time and card" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.record_timeline>
        <.record_group label="Próximas" tone="orange">
          <.record_event icon="calendar" tone="orange" time="Amanhã">
            <:people><i>PESSOAS</i></:people>
            <b>7 pessoas</b>
            foram convidadas
            <:card>
              <.record_card>Planejamento do rollout</.record_card>
            </:card>
          </.record_event>
        </.record_group>
      </.record_timeline>
      """)

    assert html =~ "bg-tone-orange-solid"
    assert html =~ "size-[22px]"
    assert html =~ "rounded-xs"
    assert html =~ "[&_b]:font-medium"
    assert html =~ "min-h-[38px]"
    assert html =~ "PESSOAS"
    assert html =~ "Amanhã"
    assert html =~ "ml-[30px]"
    assert html =~ "rounded-[12px] border border-line-strong"
    assert html =~ "Planejamento do rollout"
    # the group: a soft tag of the tone, the line and the chevron
    assert html =~ "bg-tone-orange-bg"
    assert html =~ "h-px flex-1 bg-line"
    assert html =~ ~s(data-icon="chevron-down")
  end

  test "an event without icon or time draws neither" do
    assigns = %{}
    html = rendered_to_string(~H|<.record_event>só texto</.record_event>|)
    refute html =~ "record-event-icon"
    refute html =~ "ml-auto"
    assert html =~ "só texto"
  end

  test "record_toggle is a button with a chevron" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<.record_toggle phx-click="more">Mostrar 3 atividades</.record_toggle>|
      )

    assert html =~ ~s(<button type="button")
    assert html =~ ~s(phx-click="more")
    assert html =~ "Mostrar 3 atividades"
    assert html =~ ~s(data-icon="chevron-down")
  end

  test "details: label with meta, grid of 110px and fields with icon" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.record_label meta="Fechado 2 dez">Negócio</.record_label>
      <.record_fields>
        <.record_field icon="globe" label="Domínio">signetum.com.br</.record_field>
        <.record_field label="Local">Feira de Santana, BA</.record_field>
      </.record_fields>
      """)

    assert html =~ "text-[11px] leading-4 font-medium tracking-[.06em] text-muted uppercase"
    assert html =~ "normal-case"
    assert html =~ "Fechado 2 dez"
    assert html =~ "<dl"
    assert html =~ "grid-cols-[110px_minmax(0,1fr)]"
    assert [_, _] = Regex.scan(~r/<dt/, html)
    assert [_, _] = Regex.scan(~r/<dd/, html)
    assert [_] = Regex.scan(~r/data-icon="globe"/, html)
    assert html =~ "signetum.com.br"
  end

  test "a contact activity: icon box in the face of the tone, type, date and text" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.record_activity icon="phone" tone="violet" title="Chamada" meta="4 jul, 2025 às 12:00">
        Preço e prazo do projeto
      </.record_activity>
      <.record_activity icon="calendar" tone="green" title="Reunião" divider={false} />
      """)

    assert html =~ "size-[34px]"
    assert html =~ "rounded-[9px]"
    assert html =~ "bg-tone-violet-bg text-tone-violet-fg"
    assert html =~ "bg-tone-green-bg text-tone-green-fg"
    assert html =~ "4 jul, 2025 às 12:00"
    assert html =~ "Preço e prazo do projeto"
    assert [_] = Regex.scan(~r/border-b border-line/, html)
  end
end
