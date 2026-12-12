defmodule LedgerUI.Perf.DynamicTagDiffTest do
  # Guide, rule 6: a wrapper whose tag varies has one clause per tag (a literal opening tag), so a
  # new content sends the content and not the tag, the class and the attributes again.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI
  import LedgerUI.DiffCase

  defp t_prose(assigns),
    do: ~H|<.prose tag={@tag} size="lg" class="k">{@text}</.prose>|

  defp t_field(assigns),
    do: ~H|<.field as={@as} label="L" help="h" class="k"><span>{@text}</span></.field>|

  defp t_glow(assigns), do: ~H|<.glow_text as={@as} tone="warm" class="k">{@text}</.glow_text>|
  defp t_card_heading(assigns), do: ~H|<.card_heading level={3} class="k">{@text}</.card_heading>|
  defp t_skeleton(assigns), do: ~H|<.skeleton tag={@tag} class="k" />|

  test "prose: a new content does not resend the tag and the class" do
    for tag <- ~w(div article section) do
      base = %{tag: tag, text: "a"}
      json = check(&t_prose/1, base, text: "b")
      refute json =~ "[&amp;_a]"
      refute json =~ "text-ink-2"
      assert byte_size(json) < 100
    end
  end

  test "Form.field: a new content does not resend the tag and the class" do
    for as <- ~w(label div) do
      base = %{as: as, text: "a"}
      json = check(&t_field/1, base, text: "b")
      refute json =~ "flex-col"
      assert byte_size(json) < 100
    end
  end

  test "glow_text, card_heading and skeleton: a new content does not resend the tag" do
    for as <- ~w(span h1 h2 h3 p div) do
      json = check(&t_glow/1, %{as: as, text: "a"}, text: "b")
      refute json =~ "bg-clip-text"
      assert byte_size(json) < 100
    end

    json = check(&t_card_heading/1, %{text: "a"}, text: "b")
    refute json =~ "font-display"
    assert byte_size(json) < 100

    check(&t_skeleton/1, %{tag: "div"}, tag: "span")
    check(&t_skeleton/1, %{tag: "span"}, tag: "div")
  end

  test "the tag still changes the markup" do
    assert html(&t_prose/1, %{tag: "div", text: "a"}) =~ "<div"
    assert html(&t_prose/1, %{tag: "article", text: "a"}) =~ "<article"
    assert html(&t_field/1, %{as: "div", text: "a"}) =~ "<div"
    assert html(&t_field/1, %{as: "label", text: "a"}) =~ "<label"
  end

  # Not the dynamic tag, but the same file of diffs of wrappers: a change of the call that does not
  # touch the themes must not send the list again.
  defp t_theme(assigns),
    do: ~H|<.theme_picker id="tp" variant={@variant} class={@class} target="#t" />|

  test "theme_picker: a new class does not resend the themes" do
    for variant <- ~w(menu grid) do
      base = %{variant: variant, class: "a"}
      json = check(&t_theme/1, base, class: "b")
      refute json =~ "data-lu-theme"
      assert byte_size(json) < 200
    end
  end

  defp t_checks(assigns),
    do: ~H|<.checkbox_group id="cg" class={@class} options={["a", "b"]} variant="chip" />|

  test "checkbox_group: a new class does not resend the items" do
    json = check(&t_checks/1, %{class: "a"}, class: "b")
    refute json =~ "choice-input"
  end

  defp t_color(assigns), do: ~H|<.color_picker id="cp" value="#4C3FE0" class={@class} />|

  test "color_picker: a new class does not resend the colour and the swatches" do
    json = check(&t_color/1, %{class: "a"}, class: "b")
    refute json =~ "#18996E"
  end
end
