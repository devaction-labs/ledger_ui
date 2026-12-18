defmodule LedgerUI.Components.CommandPaletteTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.CommandPalette

  defp html(fun), do: fun.(%{}) |> rendered_to_string()

  @items [
    %{
      label: "Orders",
      group: "Go to",
      icon: "cart",
      navigate: "/orders",
      keys: ["G", "O"],
      scope: "pages"
    },
    %{
      label: "New order",
      group: "Actions",
      icon: "plus",
      value: "new",
      scope: "actions",
      sub: "Opens the form"
    },
    %{label: "Loose", value: "x"}
  ]

  test "dialog, input, groups and links" do
    assigns = %{items: @items}

    html =
      rendered_to_string(~H|<.command_palette id="cp" items={@items} on_select="pick" />|)

    assert html =~ ~s(phx-hook="LedgerUI.Overlay")
    assert html =~ ~s(role="dialog")
    assert html =~ ~s(data-state="closed")
    assert html =~ ~s(data-part="palette")
    assert html =~ "overflow-hidden"
    assert html =~ ~s(placeholder="Search or type a command")
    assert html =~ "Go to"
    assert html =~ "Actions"
    assert html =~ ~s(href="/orders")
    assert html =~ ~s(data-lu-value="new")
    assert html =~ ~s(data-lu-value="x")
    assert html =~ "Opens the form"
    assert html =~ ~r/<kbd data-part="palette-kbd" class="[^"]*">G<\/kbd>/
    assert html =~ ~s(data-lu-on-select="pick")
    # ungrouped items come first, without a heading
    assert :binary.match(html, "Loose") < :binary.match(html, "Go to")
  end

  test "first row is active unless highlight is typed" do
    assigns = %{items: @items}
    always = rendered_to_string(~H|<.command_palette id="cp" items={@items} />|)
    typed = rendered_to_string(~H|<.command_palette id="cp" items={@items} highlight="typed" />|)
    assert always =~ "data-lu-hl"
    refute typed =~ "data-lu-hl"
    assert typed =~ ~s(data-lu-highlight="typed")
  end

  test "scopes: the first is pressed" do
    html =
      html(fn assigns ->
        ~H|<.command_palette id="cp" scopes={[{"All", "all"}, {"Pages", "pages"}]} />|
      end)

    assert html =~ ~s(aria-pressed="true")
    assert html =~ ~s(aria-pressed="false")
    assert html =~ ~s(data-lu-scope="pages")
    assert html =~ ~s(aria-label="Where to search")
  end

  test "hints footer and the footer slot; hints false drops the keys" do
    on = html(fn assigns -> ~H|<.command_palette id="cp">
  <:footer>status</:footer>
</.command_palette>| end)
    off = html(fn assigns -> ~H|<.command_palette id="cp" hints={false} />| end)
    assert on =~ "↑↓ Navigate"
    assert on =~ "status"
    assert on =~ "Open in new tab"
    refute off =~ "palette-footer"
  end

  test "variants" do
    canvas = html(fn assigns -> ~H|<.command_palette id="cp" />| end)
    classic = html(fn assigns -> ~H|<.command_palette id="cp" variant="classic" />| end)
    assert canvas =~ "rounded-lg"
    assert canvas =~ "max-h-[300px] overflow-auto p-1"
    assert classic =~ "rounded-2xl"
    assert classic =~ "overflow-auto p-1.5"
  end

  test "assistant row is rendered hidden, with the sparkle by default" do
    html =
      html(fn assigns ->
        ~H|<.command_palette
  id="cp"
  assistant={%{label: "Ask: %{query}", sub: "AI"}}
  on_assistant="ask"
  assistant_mode="always"
/>|
      end)

    assert html =~ "data-lu-assistant"
    assert html =~ ~s(data-icon="sparkles")
    assert html =~ ~s(data-lu-assistant-mode="always")
    assert html =~ ~s(data-lu-on-assistant="ask")
  end

  test "server filtering config and shortcut" do
    html =
      html(fn assigns ->
        ~H|<.command_palette id="cp" on_search="search" debounce={50} shortcut="Mod+j" />|
      end)

    assert html =~ ~s(data-lu-on-search="search")
    assert html =~ ~s(data-lu-debounce="50")
    assert html =~ ~s(data-lu-shortcut="Mod+j")
  end

  test "item_icon slot draws the icon of items without one" do
    assigns = %{items: [%{label: "A", kind: "x"}]}

    html =
      rendered_to_string(~H"""
      <.command_palette id="cp" items={@items}>
        <:item_icon :let={item}><i class="mine">{item.kind}</i></:item_icon>
      </.command_palette>
      """)

    assert html =~ ~s(<i class="mine">x</i>)
  end

  test "bare and inline previews" do
    bare = html(fn assigns -> ~H|<.command_palette id="cp" bare />| end)
    inline = html(fn assigns -> ~H|<.command_palette id="cp" inline />| end)
    refute bare =~ "palette-overlay"
    refute bare =~ "phx-hook"
    assert inline =~ "palette-overlay"
    assert inline =~ "relative flex"
    refute inline =~ "phx-hook"
  end

  describe "midone skin" do
    test "card, search row, chips, groups and rows carry the midone classes" do
      assigns = %{items: @items}

      html =
        rendered_to_string(~H"""
        <.command_palette id="p" items={@items} scopes={[{"All", "all"}, {"Pages", "pages"}]} />
        """)

      assert html =~ "midone:bg-popover"
      assert html =~ "midone:w-2xl"
      assert html =~ "midone:h-14"
      assert html =~ "midone:rounded-full"
      assert html =~ "midone:border-dashed"
      assert html =~ "midone:rounded-sm"
      assert html =~ "midone:backdrop-blur-xs"
    end
  end

  describe "command_pill" do
    test "is a round button that opens the palette" do
      html = html(fn assigns -> ~H|<.command_pill for="palette" />| end)
      assert html =~ ~s(data-part="palette-pill")
      assert html =~ "rounded-full"
      assert html =~ "⌘K"
      assert html =~ ~s(aria-label="Search")
      assert html =~ "palette"
    end

    test "hint nil hides the keys; the label is translated" do
      html = html(fn assigns -> ~H|<.command_pill for="p" hint={nil} locale="pt_BR" />| end)
      refute html =~ "⌘K"
      assert html =~ ~s(aria-label="Buscar")
    end
  end

  describe "Panelo variants" do
    test "palette (default): 560px, 14px corners, 48px search row, 11px uppercase groups, 32px rows, key in subtle" do
      html =
        html(
          fn assigns -> ~H|<.command_palette id="p" bare items={@items} />| end
          |> then(fn f -> fn a -> f.(Map.put(a, :items, @items)) end end)
        )

      assert html =~ "w-[560px]"
      assert html =~ "rounded-lg"
      assert html =~ "h-12"
      assert html =~ "border-b border-line"
      assert html =~ "text-[11px] tracking-[.06em] text-muted uppercase"
      assert html =~ "h-8"
      assert html =~ "data-[lu-hl]:bg-hover"
      assert html =~ "text-subtle"
      assert html =~ "bg-tray"
      assert html =~ ">Esc</kbd>"
    end

    test "canvas is the old name of palette" do
      a = html(fn assigns -> ~H|<.command_palette id="p" bare items={[]} variant="canvas" />| end)

      b =
        html(fn assigns -> ~H|<.command_palette id="p" bare items={[]} variant="palette" />| end)

      assert a == b
    end

    test "filter: 40px field with the AI icon, 360px card with 12px corners" do
      html = html(fn assigns -> ~H|<.command_palette
  id="p"
  bare
  items={[]}
  variant="filter"
  placeholder="Buscar ou filtrar contatos…"
/>| end)

      assert html =~ "w-[360px]"
      assert html =~ "rounded-[12px]"
      assert html =~ "h-10"
      assert html =~ "Buscar ou filtrar contatos…"
      refute html =~ "w-[560px]"
      refute html =~ "h-12"
    end

    test "field: flat 40px field, 100% wide, that sends the typed text to on_search" do
      html = html(fn assigns -> ~H|<.command_palette
  id="p"
  variant="field"
  placeholder="Filtrar tarefas…"
  on_search="filter"
  debounce={150}
  query="ana"
/>| end)

      assert html =~ ~s(data-part="palette-field")
      assert html =~ "h-10"
      assert html =~ "w-full"
      assert html =~ "rounded-[12px]"
      assert html =~ ~s(phx-keyup="filter")
      assert html =~ ~s(phx-debounce="150")
      assert html =~ ~s(name="query")
      assert html =~ ~s(value="ana")
      assert html =~ "Filtrar tarefas…"
      refute html =~ "palette-list"
      refute html =~ "shadow-popover"
    end

    test "field without on_search has no keyup binding" do
      html = html(fn assigns -> ~H|<.command_palette id="p" variant="field" />| end)
      refute html =~ "phx-keyup"
      refute html =~ "phx-debounce"
    end
  end
end
