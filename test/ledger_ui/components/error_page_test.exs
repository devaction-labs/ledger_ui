defmodule LedgerUI.Components.ErrorPageTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.ErrorPage

  test "code picks tone and English defaults" do
    assigns = %{}
    html = rendered_to_string(~H|<.error_page code={404} />|)
    assert html =~ "Page not found"
    assert html =~ ~s(data-tone="neutral")
    assert rendered_to_string(~H|<.error_page code={500} />|) =~ ~s(data-tone="error")
    assert rendered_to_string(~H|<.error_page code={403} />|) =~ ~s(data-tone="warning")
    assert rendered_to_string(~H|<.error_page code={419} />|) =~ ~s(data-tone="accent")
    assert rendered_to_string(~H|<.error_page code="OFF" />|) =~ "You are offline"
  end

  test "explicit texts, request id with copy button, back button and slots" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.error_page
        code={404}
        title="Gone"
        label="Nope"
        description="Moved"
        request_id="req-1"
        back_label="Back"
        timestamp="now"
        tone="error"
      >
        <:brand><b>Acme</b></:brand>
        <:status href="/status" status="down">Down</:status>
        <:actions><a href="/">Home</a></:actions>
        <:card>similar</:card>
        <:footer><a href="/help">Help</a></:footer>
        body
      </.error_page>
      """)

    for t <- [
          "Gone",
          "Nope",
          "Moved",
          "req-1",
          "Back",
          "now",
          "Acme",
          "Down",
          "Home",
          "similar",
          "Help",
          "body"
        ],
        do: assert(html =~ t)

    assert html =~ ~s(data-copy="req-1")
    # no inline handler: data attributes for the delegated listener, the back link is a plain link
    refute html =~ "onclick"
    refute html =~ "history.back"
    assert html =~ ~s(<a href="/" data-part="error-back" data-lu-back)
    assert html =~ ~s(data-lu-error-copy="req-1")
    assert html =~ "[:root:not([data-lu-js])_&]:hidden"

    assert rendered_to_string(~H|<.error_page code={404} back_label="B" back_href="/home" />|) =~
             ~s(href="/home" data-part="error-back")

    assert html =~ ~s(data-tone="error")
    # the colour of the code is a variable of the page
    assert html =~ "[--tone:var(--lu-neg)]"
    assert html =~ "text-(--tone)"
    assert html =~ "text-neg"
    assert html =~ ~s(data-part="error-page")
  end

  test "defaults keep the decorative art (aria-hidden, absolute card, big code on the right)" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.error_page code={404}>
        <:card>c</:card><:status>ok</:status>
      </.error_page>
      """)

    assert html =~ ~s(aria-hidden="true")
    assert html =~ "absolute inset-x-6 bottom-6"
    refute html =~ "order-first"
    refute html =~ "rounded-full border border-line"
  end

  test "art=start puts the code on the left; card_layout=flow shows a real card" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.error_page code={404} art="start" card_layout="flow">
        <:card>real card</:card>
        <:card_below>more</:card_below>
      </.error_page>
      """)

    assert html =~ "order-first"
    refute html =~ ~s(data-part="error-art" aria-hidden)
    refute html =~ "absolute inset-x-6"
    assert html =~ "relative z-10 w-full"
    assert html =~ ~s(data-part="error-card-below")
  end

  test "status takes data-* and can be a badge; the footer can have a separator" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.error_page code={500} status_style="badge" footer_separator="dot">
        <:status href="/s" id="st" data={%{"test" => "x"}}>Up</:status>
        <:footer><a href="/a">A</a><a href="/b">B</a></:footer>
      </.error_page>
      """)

    assert html =~ ~s(id="st")
    assert html =~ ~s(data-test="x")
    assert html =~ "bg-pos-soft text-pos"
    assert html =~ "before:content-[&#39;·&#39;]"
  end

  test "layout=split: eyebrow, solid code, card column on the right and a mono footer" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.error_page
        code={500}
        label="Erro interno"
        layout="split"
        status_style="badge"
        request_id="req_1"
        request_id_label="ID"
        timestamp="09/11/2026"
        copy={false}
      >
        <:status status="warning">Instável</:status>
        <:card>real card</:card>
        <:card_below>below</:card_below>
        <:footer><a href="/a">A</a></:footer>
      </.error_page>
      """)

    assert html =~ "500 · Erro interno"
    assert html =~ ~s(data-part="error-numeral" aria-hidden="true")
    assert html =~ "text-line-strong"
    assert html =~ "lg:grid-cols-[minmax(0,1fr)_420px]"
    assert html =~ ~s(data-part="error-side")
    assert html =~ "real card"
    assert html =~ "below"
    assert html =~ "bg-warn-soft text-warn"
    assert html =~ "font-mono text-xs"
    refute html =~ "ID:"
    refute html =~ ~s(data-part="error-art")
    refute html =~ "error-code"
  end

  test "error_state shows the description unless an inner block is given" do
    assigns = %{}

    assert rendered_to_string(~H|<.error_state code={500} description="Try later">
  <:actions>x</:actions>
</.error_state>|) =~ "Try later"
  end

  test "copy can be turned off" do
    assigns = %{}

    refute rendered_to_string(~H|<.error_page code={404} request_id="r" copy={false} />|) =~
             "data-copy"
  end

  test "error_state and error_links" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.error_state code={404} id="orders" title="Order not found">
        It may be gone.
        <:actions><a href="/">All</a></:actions>
        <:more>recent</:more>
      </.error_state>
      <.error_links title="Who can grant it">
        <:link href="mailto:a@b.c" icon="user" description="Admin">Alex</:link>
        <:link navigate="/orders">Orders</:link>
      </.error_links>
      """)

    assert html =~ ~s(id="orders-title")
    assert html =~ "Order not found"
    assert html =~ "It may be gone."
    assert html =~ "recent"
    assert html =~ "Who can grant it"
    assert html =~ ~s(href="mailto:a@b.c")
    assert html =~ ~s(href="/orders")
  end
end
