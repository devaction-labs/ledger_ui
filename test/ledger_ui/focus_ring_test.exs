defmodule LedgerUI.FocusRingTest do
  # AA focus and counters of the Aurora direction: one mechanism for the focus (the `shadow-focus-*` utilities of the
  # theme + the `:focus-visible` outline of the base layer), the counters on `neg-count` and the placeholder on `muted`.
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Button
  import LedgerUI.Components.Navbar
  import LedgerUI.Components.NotificationCenter
  import LedgerUI.Components.Tag

  @sources Path.wildcard(Path.expand("../../lib/**/*.ex", __DIR__))

  defp sources_matching(regex),
    do:
      for(
        f <- @sources,
        File.read!(f) =~ regex,
        do: Path.relative_to(f, Path.expand("../..", __DIR__))
      )

  test "no component paints the old focus (3px translucent halo alone, ink-2 border, accent outline)" do
    assert sources_matching(~r/focus-visible:shadow-\[0_0_0_3px_var\(--lu-focus\)\]/) == []

    assert sources_matching(
             ~r/focus-visible:shadow-\[inset_0_0_0_2px_var\(--lu-(focus|accent-500)\)\]/
           ) == []

    assert sources_matching(~r/focus-(within|visible):border-ink-2/) == []

    # the one exception: the opt-in `focus_ring="accent"` of `input/1` (the canvas look of the app fields)
    assert sources_matching(~r/focus-(within|visible):border-accent-500/) == [
             "lib/ledger_ui/components/input.ex"
           ]

    assert sources_matching(~r/focus-visible:outline-accent-500|focus-visible:ring-accent/) == []
    assert sources_matching(~r/outline-\(--lu-focus\)|focus-visible:outline-focus(?!-ring)/) == []
  end

  test "controls: ring focus-ring 2px with a 2px gap, no halo (shadow-focus-control), no default outline" do
    assigns = %{}
    html = rendered_to_string(~H|<.button>Salvar</.button>|)
    assert html =~ "focus-visible:shadow-focus-control"
    assert html =~ "focus-visible:outline-none"
  end

  test "fields: focus-ring border + 1px ring + halo (shadow-focus-field) on focus-within" do
    assigns = %{}

    html =
      rendered_to_string(~H|<LedgerUI.Components.Input.input name="q" placeholder="Buscar" />|)

    assert html =~ "focus-within:border-focus-ring"
    assert html =~ "focus-within:shadow-focus-field"
  end

  test "the counters use neg-count / on-neg-count (the white on the light pink of the dark theme was 2.1:1)" do
    assigns = %{}
    bell = rendered_to_string(~H|<.navbar_bell count={3} />|)
    assert bell =~ "bg-neg-count text-on-neg-count"
    refute bell =~ "bg-neg text-white"

    nc = rendered_to_string(~H|<.notification_center id="n" unread={4} />|)
    assert nc =~ "bg-neg-count"
    assert nc =~ "text-on-neg-count"

    assert sources_matching(~r/bg-neg px-\[5px\][^"]*text-white/) == []
  end

  test "the placeholder is the muted token at full opacity in every component" do
    assert sources_matching(~r/placeholder:opacity-85/) == []
    assert sources_matching(~r/placeholder:text-subtle/) == []
  end

  test "tags with a count use the counter colours" do
    assigns = %{}
    html = rendered_to_string(~H|<.tag count={2}>Alertas</.tag>|)
    assert html =~ "bg-neg-count"
  end
end
