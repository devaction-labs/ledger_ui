defmodule LedgerUI.Components.PillboxTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Pillbox

  @options [
    %{label: "Tintas", value: "tintas", count: 128},
    %{label: "Ferramentas", value: "ferramentas", count: 86},
    %{label: "Ana Souza", value: "ana", color: "#8a5cd6"}
  ]

  test "a long label is one truncated line with an ellipsis" do
    long = "CENTRO MEDICO SANTA BARBARA LTDA - ME"
    assigns = %{options: [%{label: long, value: "c"}]}

    html =
      rendered_to_string(~H"""
      <.pillbox name="orgao" options={@options} />
      """)

    assert html =~
             ~r/<span data-part="listbox-option-label" class="min-w-0 flex-1 truncate">\s*#{long}\s*<\/span>/
  end

  defp esc(c), do: String.replace(c, "&", "&amp;")

  test "option_wrap puts the wrap classes on the panel and leaves the rows alone" do
    assigns = %{options: @options}
    off = rendered_to_string(~H|<.pillbox name="o" options={@options} />|)
    on = rendered_to_string(~H|<.pillbox name="o" options={@options} option_wrap />|)

    for c <-
          ~w([&_[data-part=listbox-option]]:h-auto! [&_[data-part=listbox-option]]:min-h-[34px] [&_[data-part=listbox-option]]:py-1.5 [&_[data-part=listbox-option-label]]:whitespace-normal [&_[data-part=listbox-option-label]]:[overflow-wrap:anywhere]) do
      refute off =~ esc(c)
      assert on =~ esc(c)
    end

    refute on =~ "option_wrap"

    rows = fn html ->
      html |> String.split(~s(data-part="listbox-option")) |> tl() |> Enum.join("|")
    end

    assert rows.(off) == rows.(on)
  end

  test "renders chosen values as pills, name[] and the empty entry" do
    assigns = %{options: @options}

    html =
      rendered_to_string(~H"""
      <.pillbox name="categories" value={["tintas"]} options={@options} label="Categories" clear />
      """)

    assert html =~ ~s(phx-hook="LedgerUI.Select")
    assert html =~ ~s(data-lu-pillbox)
    assert html =~ ~s(data-lu-search="panel")
    assert html =~ "flex-nowrap overflow-hidden"
    assert html =~ "data-one"
    assert html =~ ~s(name="categories[]")
    assert html =~ ~s(<option value="" selected></option>)
    assert html =~ ~s(<option value="tintas" selected>Tintas</option>)
    assert html =~ ~s(data-lu-remove="tintas")
    assert html =~ "data-lu-clear"
    # a check box on every row and the count at the right
    assert html =~ ~r/data-part="listbox-option-right"[^>]*>\s*128\s*<\/span>/
    assert length(Regex.scan(~r/data-part="listbox-option-check"/, html)) == 3

    # the check is a presentation span (an input inside role=option is `nested-interactive`), drawn from aria-selected
    refute html =~
             ~r/data-part="listbox-option"[^>]*>\s*<span[^>]*listbox-option-check[^>]*>\s*<input/

    refute html =~ ~s(type="checkbox")
    assert html =~ "in-aria-selected:bg-(--c)"
    assert html =~ ~s(data-part="person-avatar")
  end

  test "size, overflow wrap and readonly" do
    assigns = %{options: @options}

    html =
      rendered_to_string(~H"""
      <.pillbox name="c" value={["tintas"]} options={@options} size="lg" overflow="wrap" readonly />
      """)

    assert html =~ "min-h-10"
    assert html =~ ~s(data-lu-overflow="wrap")
    assert html =~ "data-lu-readonly"
    refute html =~ "data-lu-remove"
    refute html =~ ~s(data-icon="chevron-down")
  end

  test "single choice submits name (not name[]) and shows one pill" do
    assigns = %{options: @options}

    html =
      rendered_to_string(~H"""
      <.pillbox
        name="product_id"
        value="ana"
        options={@options}
        multiple={false}
        panel_min_width="26rem"
      />
      """)

    assert html =~ ~s(name="product_id")
    refute html =~ ~s(name="product_id[]")
    refute html =~ "data-lu-multiple"
    assert html =~ ~s(data-lu-value="ana")
    assert html =~ "min-width:min(26rem,calc(100vw - 16px))"
    refute html =~ ~s(data-part="listbox-option-check")
  end

  test "panel_min_width is capped at the window width" do
    assigns = %{options: [{"Ana", "ana"}]}

    html =
      rendered_to_string(~H|<.pillbox name="p" options={@options} panel_min_width="420px" />|)

    assert html =~ "min-width:min(420px,calc(100vw - 16px))"
  end

  test "create row words and hidden label" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.pillbox
        name="t"
        options={~w(a)}
        create
        create_label="Make"
        create_hint="Enter"
        hidden_label="%{count} off"
        empty_label="Nada"
      />
      """)

    assert html =~ ~s(data-lu-create-label="Make")
    assert html =~ ~s(data-lu-create-hint="Enter")
    assert html =~ ~s(data-lu-more-label="%{count} off")
    assert html =~ "Nada"
  end

  describe "chevron and +N (#69)" do
    test "the chevron sits at the right end of the field once there are tags" do
      assigns = %{options: @options}

      html =
        rendered_to_string(~H|<.pillbox name="c" value={["tintas"]} options={@options} />|)

      [ctrl] = Regex.run(~r/data-part="select-control".*?<\/span>\s*<div\s+id="[^"]*-pop"/s, html)
      assert ctrl =~ ~r/<svg[^>]*class="[^"]*ml-auto/
      # chips come before it, nothing after it
      {chip, _} = :binary.match(ctrl, "select-chip")
      {svg, _} = :binary.match(ctrl, "ml-auto")
      assert chip < svg
    end

    test "with the clear button, the button takes the auto margin and the chevron follows it" do
      assigns = %{options: @options}

      html =
        rendered_to_string(~H|<.pillbox name="c" value={["tintas"]} options={@options} clear />|)

      assert html =~ ~r/data-part="select-clear"/
      assert html =~ "ml-auto"
      assert html =~ "[[data-lu-clear]:not([hidden])~&amp;]:ml-0"
    end

    test "a plain select chevron does not get the auto margin" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<LedgerUI.Components.Select.select name="s" options={["a"]} value="a" />|
        )

      refute html =~ "text-muted ml-auto"
    end

    test "the hook titles and names the +N chip with the hidden tags, in the right order" do
      js = File.read!("priv/static/ledger_ui/hooks/select.js")
      assert js =~ ~S|.map((c) => c.textContent.trim()).join(", ")|
      assert js =~ "more.title = names"
      assert js =~ ~S|"aria-label"|
      # +N is inserted before the clear button / chevron, so the chevron stays last
      assert js =~ "ctrl.insertBefore(more, ref)"
    end
  end

  describe "description, option slot and search (#162)" do
    @described [
      %{label: "A1", value: "a1", description: "Carteira de motorista", hint: "sugerida"},
      %{label: "B1", value: "b1"}
    ]

    test "draws the description under the label and keeps the hint at the right" do
      assigns = %{options: @described}

      html =
        rendered_to_string(~H"""
        <.pillbox name="lic" options={@options} />
        """)

      assert html =~ ~r/data-part="listbox-option-description"[^>]*>\s*Carteira de motorista\s*</
      assert html =~ ~r/data-part="listbox-option-right"[^>]*>\s*sugerida\s*</
      # the label of the row is explicit: the hook must not read the description as part of it
      assert html =~ ~s(data-lu-label="A1")
      refute html =~ ~s(data-lu-label="B1")
    end

    test "an option without description draws as before" do
      assigns = %{options: [%{label: "B1", value: "b1"}]}

      html =
        rendered_to_string(~H"""
        <.pillbox name="lic" options={@options} />
        """)

      refute html =~ "listbox-option-description"
      refute html =~ "h-auto!"
    end

    test "the :option slot draws the row" do
      assigns = %{options: @described}

      html =
        rendered_to_string(~H"""
        <.pillbox name="lic" options={@options}>
          <:option :let={o}>[{o.label}]</:option>
        </.pillbox>
        """)

      assert html =~ "[A1]"
      assert html =~ ~s(data-lu-label="A1")
      refute html =~ "listbox-option-description"
    end

    test "search={false} leaves the filter box out; the default keeps it" do
      assigns = %{options: @options}

      off =
        rendered_to_string(~H"""
        <.pillbox name="c" options={@options} search={false} />
        """)

      refute off =~ "data-lu-q"
      refute off =~ "select-panel-search"
      assert off =~ ~s(data-lu-search="none")

      none =
        rendered_to_string(~H"""
        <.pillbox name="c" options={@options} search="none" />
        """)

      refute none =~ "data-lu-q"

      on =
        rendered_to_string(~H"""
        <.pillbox name="c" options={@options} />
        """)

      assert on =~ "data-lu-q"
      assert on =~ ~s(data-lu-search="panel")
    end
  end

  test "required: the asterisk after the label and `required` where it was (#394)" do
    assigns = %{options: @options}

    html =
      rendered_to_string(
        ~H|<.pillbox id="p" name="n" options={@options} label="Tags" required />|
      )

    assert html =~ ~s(Tags<span data-part="label-required" class="text-neg">*</span>)
    [root] = Regex.run(~r/<div[^>]*phx-hook="LedgerUI.Select"[^>]*>/, html)
    assert root =~ " required"

    plain = rendered_to_string(~H|<.pillbox id="p" name="n" options={@options} label="Tags" />|)
    refute plain =~ "label-required"

    nolabel = rendered_to_string(~H|<.pillbox id="p" name="n" options={@options} required />|)
    refute nolabel =~ "label-required"
  end
end
