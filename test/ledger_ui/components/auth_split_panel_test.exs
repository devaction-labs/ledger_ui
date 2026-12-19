defmodule LedgerUI.Components.AuthSplitPanelTest do
  # `variant="panel"` of `auth_split` (the split card with the art panel on the left) and the
  # `counter` scene. The calls of `card` and `full` render byte for byte as before the variant existed.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @fixture Path.expand("../../fixtures/auth_split_before_panel.html", __DIR__)
  @external_resource @fixture

  defp r(assigns), do: rendered_to_string(assigns)

  defp legacy_html do
    assigns = %{}

    [
      r(~H|<.auth_split title="Hi">form</.auth_split>|),
      r(~H|<.auth_split title="Hi" src="/a.jpg" subtitle="sub" alt="pic">
  <:top>top</:top>
  <:providers><.oauth_button provider="google" href="/g">G</.oauth_button></:providers>
  form
  <:quote author="Ana" role="CEO" rating={4}>great</:quote>
  <:footer>foot</:footer>
  <:page_footer>page</:page_footer>
</.auth_split>|),
      r(~H|<.auth_split title="Hi" divider_label="OU" form_width={400}>
  <:brand>L</:brand>
  <:providers><.oauth_button block provider="google">G</.oauth_button></:providers>
  form
  <:aside>side</:aside>
</.auth_split>|),
      r(~H|<.auth_split variant="full" src="/a.jpg" brand_href="/">
  <:brand>L</:brand>
  <:heading>Head<br />ing</:heading>
  form
</.auth_split>|),
      r(~H|<.auth_split variant="full" title="Panelo" subtitle="sub">
  <:panel>dark</:panel>
  <:art>art</:art>
  form
</.auth_split>|)
    ]
    |> Enum.map(&LedgerUI.HTMLNormalizer.normalize/1)
    |> Enum.join("\n=====\n")
  end

  test "card and full render as before (byte for byte)" do
    assert legacy_html() <> "\n" == File.read!(@fixture)
  end

  defp panel_html do
    assigns = %{}

    r(
      ~H|<.auth_split variant="panel" id="p1" title="Bem-vindo de volta" subtitle="Entre no painel.">
  <:top><span>Brand</span><span>Novo por aqui? <a href="/r">Criar conta</a></span></:top>
  <:providers>
    <.oauth_button provider="google" block>Entrar com Google</.oauth_button>
  </:providers>
  <input name="email" />
  <:art_title>Sua empresa protegida.</:art_title>
  <:art_text>Verificação em duas etapas.</:art_text>
  <:art_chip top="238px" left="0"><b>Conexão protegida</b><small>TLS 1.3</small></:art_chip>
  <:page_footer>Ao entrar, você concorda.</:page_footer>
</.auth_split>|
    )
  end

  describe "variant panel" do
    test "the art is on the left, inside the card; the form on the right" do
      html = panel_html()
      {art, _} = :binary.match(html, ~s(data-part="auth-split-art"))
      {form, _} = :binary.match(html, ~s(data-part="auth-split-form-side"))
      assert art < form
      assert html =~ "grid-cols-[480px_minmax(0,1fr)]"
      assert html =~ "w-[1040px]"
      assert html =~ "max-lg:grid-cols-[minmax(0,1fr)]"
      assert html =~ "max-lg:hidden!"
      assert html =~ "bg-sunken"
      assert html =~ "min-h-[560px]"
    end

    test "top and page_footer are outside the card, the card has no glow" do
      html = panel_html()
      {top, _} = :binary.match(html, ~s(data-part="auth-split-top"))
      {card, _} = :binary.match(html, ~s(data-part="auth-split-card"))
      {foot, _} = :binary.match(html, ~s(data-part="auth-split-page-footer"))
      assert top < card and card < foot

      # the card element closes before the page footer opens
      [_, card_and_after] = String.split(html, ~s(data-part="auth-split-card"), parts: 2)
      [inside, _] = String.split(card_and_after, ~s(data-part="auth-split-page-footer"), parts: 2)
      refute inside =~ ~s(data-part="auth-split-top")
      refute inside =~ "Ao entrar"

      refute html =~ "glow"
      assert html =~ "shadow-md"
      assert html =~ "rounded-[18px]"
      assert html =~ "border-line-strong/70"
    end

    test "art_title, art_text and art_chip render; the default art is the secure scene" do
      html = panel_html()
      assert html =~ ~r/<h2[^>]*>\s*Sua empresa protegida\.\s*<\/h2>/
      assert html =~ "Verificação em duas etapas."
      assert html =~ "top:238px;left:0"
      assert html =~ "lu-scene-secure-chip"
      assert html =~ "motion-reduce:animate-none"
      assert html =~ ~s(data-scene="secure")
      assert html =~ ~s(viewBox="0 0 400 300")
      assert html =~ "-translate-x-2"
      assert html =~ "Entrar com Google"
    end

    test "the page uses bg-app (background:, so the palette gradient shows) and the chip has a 12px radius" do
      html = panel_html()
      assert html =~ ~r/class="[^"]*\bbg-app\b/
      refute html =~ "bg-(--lu-bg-app)"
      assert html =~ "rounded-[12px] border border-line-strong bg-panel"
      refute html =~ "rounded-xl"
      css = File.read!(Path.expand("../../../assets/css/ledger_ui.css", __DIR__))
      assert css =~ "@utility bg-app { background: var(--lu-bg-app); }"
    end

    test ":lead sits above the title, in the form column" do
      assigns = %{}

      html =
        r(~H|<.auth_split variant="panel" title="Recuperar">
  <:lead><a href="/l">Voltar</a></:lead>form
</.auth_split>|)

      {lead, _} = :binary.match(html, "Voltar")
      {h1, _} = :binary.match(html, "<h1")
      {form, _} = :binary.match(html, ~s(data-part="auth-split-form"))
      assert form < lead and lead < h1
    end

    test ":art replaces the scene" do
      assigns = %{}

      html =
        r(~H|<.auth_split variant="panel" title="T"><:art>MY-ART</:art>form</.auth_split>|)

      assert html =~ "MY-ART"
      refute html =~ ~s(data-scene=)
    end

    test "src and quote do not apply" do
      assigns = %{}

      html =
        r(~H|<.auth_split variant="panel" title="T" src="/a.jpg">
  <:quote author="Ana">q</:quote>form
</.auth_split>|)

      refute html =~ "/a.jpg"
      refute html =~ "Ana"
    end

    test "the divider label comes from the locale" do
      assigns = %{}

      html =
        r(
          ~H|<.auth_split variant="panel" locale="pt_BR" title="T"><:providers>p</:providers>f</.auth_split>|
        )

      assert html =~ ~r/divider-label">Ou</
    end
  end

  describe "scene secure" do
    defp scene_html(id) do
      assigns = %{id: id}
      r(~H|<.scene name="secure" id={@id} class="h-[300px] w-[400px]" />|)
    end

    test "viewBox 400x300, no hex, tokens only" do
      html = scene_html("s1")
      assert html =~ ~s(viewBox="0 0 400 300")
      refute html =~ ~r/#[0-9a-fA-F]{3,6}\b/
      assert html =~ "var(--lu-accent-600)"
      assert html =~ "var(--lu-on-accent)"
      assert html =~ "color-mix(in oklab,var(--lu-accent-500) 88%,var(--lu-bg-panel))"
      refute html =~ ~r/var\(--(?!lu-)/
    end

    test "clipPath and gradient ids are unique per instance" do
      a = scene_html("a")
      b = scene_html("b")

      for suffix <- ~w(cc sc sh) do
        assert a =~ ~s(id="a-#{suffix}")
        assert b =~ ~s(id="b-#{suffix}")
        refute a =~ "b-#{suffix}"
      end

      assert a =~ "url(#a-cc)"
      assert a =~ "url(#a-sh)"
    end

    test "motion: 7s cycle, reduced motion leaves the final state" do
      html = scene_html("s1")
      for k <- ~w(scan lock seal dig), do: assert(html =~ "lu-scene-secure-#{k}_7s")
      assert html =~ "cubic-bezier(.3,1.4,.5,1)"
      assert html =~ "dur=\"6s\""
      assert html =~ "motion-reduce:animate-none"
      # six digits, staggered by .12s
      for d <- ~w(.12s .24s .36s .48s .6s), do: assert(html =~ "ease-out_#{d}_infinite")
      # the orbit dots (SMIL) are hidden with reduced motion; the scan band rests invisible
      assert html =~ "motion-reduce:hidden"
      assert html =~ "opacity-0 animate-[lu-scene-secure-scan"
    end

    test "the keyframes are in the generated CSS" do
      css = File.read!(Path.expand("../../../assets/css/ledger_ui.css", __DIR__))
      for k <- ~w(scan lock seal dig chip), do: assert(css =~ "@keyframes lu-scene-secure-#{k} ")
    end

    test "the other scenes keep their viewBox" do
      assigns = %{}
      assert r(~H|<.scene name="voyage" />|) =~ ~s(viewBox="0 0 300 500")
    end
  end
end
