defmodule LedgerUI.Components.PaginationTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Pagination

  defp norm(rendered) do
    rendered
    |> rendered_to_string()
    |> String.replace(~r/\s+/, " ")
    |> String.replace(~r/>\s+/, ">")
    |> String.replace(~r/\s+</, "<")
  end

  defp items(page, total, opts \\ []),
    do:
      LedgerUI.Components.Pagination.items(
        page,
        total,
        Map.new([siblings: 1, boundaries: 1] ++ opts)
      )

  # the opening tag of the n-th element with `data-part`
  defp tag(html, part, n \\ 0) do
    ~r/<[a-z0-9]+[^>]*data-part="#{part}"[^>]*>/ |> Regex.scan(html) |> Enum.at(n) |> hd()
  end

  test "page window with ellipses" do
    assert items(2, 44) == [1, 2, 3, 4, :ellipsis, 44]
    assert items(22, 44) == [1, :ellipsis, 21, 22, 23, :ellipsis, 44]
    assert items(43, 44) == [1, :ellipsis, 41, 42, 43, 44]
    assert items(1, 5) == [1, 2, 3, 4, 5]
    assert items(1, 1) == [1]
  end

  test "window keeps the neighbour page near the edges (#273)" do
    assert items(4, 130) == [1, 2, 3, 4, 5, :ellipsis, 130]
    assert items(5, 130) == [1, :ellipsis, 4, 5, 6, :ellipsis, 130]
    assert items(3, 130) == [1, 2, 3, 4, :ellipsis, 130]
    assert items(127, 130) == [1, :ellipsis, 126, 127, 128, 129, 130]
    assert items(128, 130) == [1, :ellipsis, 127, 128, 129, 130]
  end

  test "window invariants hold for every page" do
    for b <- 0..2, s <- 0..2, total <- Enum.to_list(1..40) ++ [130], page <- 1..total do
      list = LedgerUI.Components.Pagination.items(page, total, %{boundaries: b, siblings: s})
      ctx = "b=#{b} s=#{s} total=#{total} page=#{page} -> #{inspect(list)}"
      nums = Enum.filter(list, &is_integer/1)

      assert page in nums, ctx

      for n <- max(page - s, 1)..min(page + s, total)//1, do: assert(n in nums, ctx)
      for n <- 1..min(b, total)//1, do: assert(n in nums, ctx)
      for n <- max(total - b + 1, 1)..total//1, do: assert(n in nums, ctx)

      assert nums == Enum.sort(Enum.uniq(nums)), ctx
      assert Enum.all?(nums, &(&1 in 1..total)), ctx

      # with boundaries 0 an edge ellipsis is the only sign of the hidden pages
      if b > 0 do
        refute List.first(list) == :ellipsis, ctx
        refute List.last(list) == :ellipsis, ctx
      end

      refute Enum.chunk_every(list, 2, 1, :discard) |> Enum.any?(&(&1 == [:ellipsis, :ellipsis])),
             ctx

      list
      |> Enum.chunk_every(3, 1, :discard)
      |> Enum.each(fn
        [a, :ellipsis, c] -> assert c - a > 2, ctx
        _ -> :ok
      end)

      if b == 0 and List.first(list) == :ellipsis, do: assert(Enum.at(list, 1) > 2, ctx)
      if b == 0 and List.last(list) == :ellipsis, do: assert(Enum.at(list, -2) < total - 1, ctx)
    end
  end

  test "canvas default: spans, current marked, arrows after the pages" do
    assigns = %{}
    html = norm(~H|<.pagination page={2} total_pages={44} />|)

    assert tag(html, "pagination") =~ "font-mono"
    # the current page: the ink chip, marked aria-current as the pager is display-only
    assert tag(html, "pagination-page", 1) =~ "bg-ink"
    assert tag(html, "pagination-page", 1) =~ ~s(aria-current="page")
    assert tag(html, "pagination-page", 0) =~ "text-ink-2"
    assert html =~ "…"
    assert tag(html, "pagination-arrow") =~ "rounded-md"
    refute tag(html, "pagination-arrow") =~ "rounded-full"
    refute html =~ ~r/[\s"]lu-/
    refute html =~ "<button"
  end

  test "shape and size" do
    assigns = %{}
    html = norm(~H|<.pagination page={1} total_pages={5} shape="pill" size="lg" />|)
    assert tag(html, "pagination-page", 0) =~ "bg-accent"
    assert tag(html, "pagination-page", 0) =~ "rounded-full"
    assert tag(html, "pagination-page", 0) =~ "h-10"
    assert tag(html, "pagination-arrow") =~ "rounded-full"

    html =
      norm(~H|<.pagination page={1} total_pages={5} shape="rounded" size="sm" />|)

    assert tag(html, "pagination-page", 0) =~ "shadow-[0_0_0_1px_var(--lu-line-strong)"
    assert tag(html, "pagination-page", 0) =~ "h-[26px]"

    # the canvas `rounded` pager: 8px corners on pages and arrows (`.lu-pg2 > span`, `.rounded > .ar`)
    assert tag(html, "pagination-page", 0) =~ "rounded-[8px]"
    assert tag(html, "pagination-arrow") =~ "rounded-[8px]"
    refute tag(html, "pagination-arrow") =~ "rounded-md"
  end

  test "rounded: gap 4, mono 13px, 32px pages, 600 on the current page in a panel with a line-strong ring" do
    assigns = %{}
    html = norm(~H|<.pagination page={2} total_pages={5} shape="rounded" />|)
    assert tag(html, "pagination") =~ "gap-1"
    assert tag(html, "pagination") =~ "font-mono"
    assert tag(html, "pagination-page", 1) =~ "min-w-8 h-8"
    assert tag(html, "pagination-page", 1) =~ "text-[13px]"
    assert tag(html, "pagination-page", 1) =~ "bg-panel text-ink font-semibold"
    assert tag(html, "pagination-page", 1) =~ "var(--lu-line-strong)"
  end

  describe "rounded short summary" do
    test "X–Y of N with a label, no page size select without page_sizes" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination page={1} total_entries={120} page_size={8} shape="rounded" summary_label="orders" />|
        )

      assert html =~ "1–8 of 120 orders"
      refute html =~ "<form"
      refute html =~ "<select"
    end

    test "without label, in pt_BR, and the other shapes keep the long summary" do
      assigns = %{}

      html =
        norm(~H|<.pagination
  page={2}
  total_entries={1200}
  page_size={8}
  shape="rounded"
  locale="pt_BR"
  summary_label="pedidos"
/>|)

      assert html =~ "9–16 de 1.200 pedidos"

      html = norm(~H|<.pagination page={1} total_entries={120} page_size={8} shape="rounded" />|)
      assert html =~ "1–8 of 120<"

      html = norm(~H|<.pagination page={1} total_entries={120} page_size={8} />|)
      assert html =~ "Showing 1–8 of 120"
    end

    test "an explicit summary wins" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination page={1} total_entries={9} page_size={8} shape="rounded" summary="Custom %{total}" />|
        )

      assert html =~ "Custom 9"
    end
  end

  test "on_change makes buttons pushing the page" do
    assigns = %{}

    html =
      norm(~H|<.pagination page={2} total_pages={5} on_change="paginate" target="#t" />|)

    assert html =~ "<button"
    assert html =~ ~s(phx-click="paginate")
    assert html =~ ~s(phx-value-page="3")
    assert html =~ ~s(phx-target="#t")
    assert html =~ ~s(aria-current="page")
    assert html =~ ~s(aria-label="Page 3")
    assert html =~ ~s(aria-label="Previous page")
  end

  test "patch builds links; the arrow at the end is inert" do
    assigns = %{}

    html =
      norm(~H|<.pagination page={1} total_pages={3} patch={&"/o?page=#{&1}"} />|)

    assert html =~ ~s(href="/o?page=2")
    assert html =~ ~s(data-phx-link="patch")
    refute html =~ ~s(aria-label="Previous page")
    assert html =~ ~s(aria-label="Next page")
  end

  test "footer: summary, page sizes form" do
    assigns = %{}

    html =
      norm(~H"""
      <.pagination
        page={2}
        page_size={15}
        total_entries={128}
        page_sizes={[15, 30]}
        on_change="p"
        on_page_size="per"
        page_size_label="%{size} / página"
      />
      """)

    assert tag(html, "pagination-footer") =~ "flex-wrap"
    assert tag(html, "pagination-spacer") =~ "flex-1"
    assert tag(html, "pagination-size") =~ "h-8"
    assert html =~ "Showing 16–30 of 128"
    assert html =~ ~s(role="status")
    assert html =~ ~s(phx-change="per")
    assert html =~ ~s(name="page_size")
    assert html =~ "30 / página"
    # 128 / 15 = 9 pages
    assert html =~ ">9<"
  end

  test "custom summary with %{shown}" do
    assigns = %{}

    html =
      norm(~H"""
      <.pagination
        class="lu-pager"
        page={1}
        page_size={10}
        total_entries={14}
        summary="%{shown} de %{total}"
        on_change="p"
      >
        <:aside>Webhook</:aside>
      </.pagination>
      """)

    assert html =~ "10 de 14"
    assert html =~ "Webhook"
    assert tag(html, "pagination-footer") =~ "gap-2.5 lu-pager"
  end

  test "a single page shows the aside instead of the pages" do
    assigns = %{}

    html =
      norm(~H"""
      <.pagination page={1} page_size={10} total_entries={4} on_change="p">
        <:aside>Only</:aside>
      </.pagination>
      """)

    assert html =~ "Only"
    refute html =~ ~s(data-part="pagination")
  end

  test "classic shape: bar of buttons" do
    assigns = %{}

    html =
      norm(~H|<.pagination page={2} total_pages={5} shape="classic" on_change="go" />|)

    assert tag(html, "pagination") =~ "gap-1"
    assert tag(html, "pagination-arrow") =~ "disabled:opacity-45"
    assert tag(html, "pagination-page", 1) =~ ~s(aria-current="page")
    assert tag(html, "pagination-page", 1) =~ "aria-[current=page]:bg-panel"
  end

  test "arrows can be hidden" do
    assigns = %{}
    html = norm(~H|<.pagination page={2} total_pages={5} arrows={false} />|)
    refute html =~ "pagination-arrow"
  end

  test "page_attrs adds attrs per item" do
    assigns = %{}

    html =
      norm(~H"""
      <.pagination page={1} total_pages={3} page_attrs={fn p -> %{style: "--dl:#{p}s", class: "n"} end} />
      """)

    assert html =~ ~s(style="--dl:2s")
    assert tag(html, "pagination-page", 0) =~ "bg-ink"
    assert tag(html, "pagination-page", 0) =~ ~r/ n"/
  end

  describe "compact, locale numbers, page_size_at" do
    test "thousands separator follows the locale" do
      assigns = %{}

      pt =
        norm(~H|<.pagination page={1} total_entries={105_299} page_size={15} locale="pt_BR" />|)

      en = norm(~H|<.pagination page={1} total_entries={105_299} page_size={15} locale="en" />|)

      assert pt =~ "Mostrando 1–15 de 105.299"
      assert en =~ "Showing 1–15 of 105,299"
    end

    test "default summary is translated" do
      assigns = %{}
      html = norm(~H|<.pagination page={1} total_entries={128} page_size={15} locale="pt_BR" />|)
      assert html =~ "Mostrando 1–15 de 128"
      assert tag(html, "pagination-summary") =~ ~s(role="status")
    end

    test "summary template carries the app prefix" do
      assigns = %{}

      html =
        norm(~H|<.pagination
  page={1}
  total_entries={105_299}
  page_size={15}
  locale="pt_BR"
  summary="1 selecionado · %{shown} de %{total} empenhos"
/>|)

      assert html =~ "1 selecionado · 15 de 105.299 empenhos"
    end

    test "compact: arrow, page / total, arrow" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination shape="compact" page={2} total_pages={8775} on_change="paginate" locale="pt_BR" />|
        )

      assert html =~ "2 / 8.775"
      assert tag(html, "pagination-current") =~ ~s(aria-current="page")
      assert html =~ ~s(aria-label="Página anterior")
      assert html =~ ~s(aria-label="Próxima página")
      refute html =~ "aria-disabled"
      refute html =~ ~s(data-part="pagination-page")
    end

    test "compact with one page: both arrows disabled, 1 / 1" do
      assigns = %{}

      html =
        norm(~H|<.pagination shape="compact" page={1} total_pages={1} on_change="paginate" />|)

      assert html =~ "1 / 1"
      assert length(Regex.scan(~r/aria-disabled="true"/, html)) == 2
      refute html =~ "<button"
    end

    test "compact on the first page disables only the previous arrow" do
      assigns = %{}

      html =
        norm(~H|<.pagination shape="compact" page={1} total_pages={5} on_change="paginate" />|)

      assert length(Regex.scan(~r/aria-disabled="true"/, html)) == 1
      assert html =~ ~s(phx-value-page="2")
    end

    test "page_size_at places the select" do
      pos = fn at ->
        assigns = %{at: at}

        norm(~H|<.pagination
  id="p"
  page={1}
  total_pages={3}
  total_entries={40}
  page_size={15}
  page_sizes={[15, 30]}
  page_size_at={@at}
  on_change="go"
  on_page_size="size"
/>|)
      end

      index = fn html, needle -> :binary.match(html, needle) |> elem(0) end

      h = pos.("end")
      assert index.(h, "pagination-summary") < index.(h, ~s(data-part="pagination"))
      assert index.(h, ~s(data-part="pagination")) < index.(h, "<form")

      h = pos.("summary")
      assert index.(h, "pagination-summary") < index.(h, "<form")
      assert index.(h, "<form") < index.(h, "pagination-spacer")

      h = pos.("before")
      assert index.(h, "<form") < index.(h, ~s(data-part="pagination"))
      assert index.(h, "pagination-spacer") < index.(h, "<form")
    end

    test "id gives the form and select ids; without id they have none" do
      assigns = %{}

      html =
        norm(~H|<.pagination
  id="p"
  page={1}
  total_pages={3}
  page_size={15}
  page_sizes={[15, 30]}
  on_page_size="size"
/>|)

      assert html =~ ~s(<form id="p-size-form")
      assert html =~ ~s(id="p-page-size")

      html =
        norm(
          ~H|<.pagination page={1} total_pages={3} page_size={15} page_sizes={[15, 30]} on_page_size="size" />|
        )

      refute html =~ "size-form"
    end
  end

  describe "arrow_text" do
    test "default HTML is the same as before (no text, aria-labels on the icon arrows)" do
      assigns = %{}
      html = norm(~H|<.pagination page={2} total_pages={5} patch={&"/x?p=#{&1}"} />|)
      refute html =~ "pagination-arrow-text"
      assert html =~ ~s(aria-label="Previous page")
      assert html =~ ~s(aria-label="Next page")
    end

    test "writes Previous/Next in the markup, arrows at the sides, name = visible text" do
      assigns = %{}
      html = norm(~H|<.pagination page={2} total_pages={5} arrow_text patch={&"/x?p=#{&1}"} />|)

      assert html =~ ~r/<span data-part="pagination-arrow-text">Previous<\/span>/
      assert html =~ ~r/<span data-part="pagination-arrow-text">Next<\/span>/
      refute html =~ ~s(aria-label="Previous page")
      refute html =~ ~s(aria-label="Next page")
      # previous first, next last
      first = :binary.match(html, "Previous") |> elem(0)
      page1 = :binary.match(html, ~s(aria-label="Page 1")) |> elem(0)
      next = :binary.match(html, "Next") |> elem(0)
      last_page = :binary.match(html, ~s(aria-label="Page 5")) |> elem(0)
      assert first < page1 and last_page < next
      refute html =~ ~r/[\s"]lu-/
    end

    test "prev_label and next_label are the visible text; pt_BR default is Anterior/Próxima" do
      assigns = %{}

      html =
        norm(~H|<.pagination
  page={2}
  total_pages={5}
  arrow_text
  prev_label="Voltar"
  next_label="Avançar"
  on_change="go"
/>|)

      assert html =~ ">Voltar</span>" and html =~ ">Avançar</span>"
      refute html =~ "aria-label=\"Voltar\""

      pt =
        norm(
          ~H|<.pagination page={2} total_pages={5} arrow_text locale="pt_BR" on_change="go" />|
        )

      assert pt =~ ">Anterior</span>" and pt =~ ">Próxima</span>"
    end

    test "disabled arrows keep the text and are marked" do
      assigns = %{}
      html = norm(~H|<.pagination page={1} total_pages={3} arrow_text on_change="go" />|)
      assert tag(html, "pagination-arrow-disabled") =~ ~s(aria-disabled="true")
      assert tag(html, "pagination-arrow-disabled") =~ "opacity-45"
      assert html =~ ">Previous</span>"
      # the enabled next arrow is a button without aria-label
      next_btn = tag(html, "pagination-button", 3)
      assert next_btn =~ ~s(phx-value-page="2")
      refute next_btn =~ "aria-label"
    end

    test "classic shape: text in the button, no aria-label" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination page={2} total_pages={4} shape="classic" arrow_text on_change="go" />|
        )

      assert html =~ ">Previous</span>" and html =~ ">Next</span>"
      refute html =~ ~s(aria-label="Previous page")
    end

    test "compact ignores it" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination page={2} total_pages={4} shape="compact" arrow_text on_change="go" />|
        )

      refute html =~ "pagination-arrow-text"
      assert html =~ ~s(aria-label="Previous page")
    end

    test "the left summary of the footer: 1–9 de 1.284 empenhos" do
      assigns = %{}

      html =
        norm(~H|<.pagination
  shape="rounded"
  arrow_text
  locale="pt_BR"
  page={1}
  page_size={9}
  total_entries={1284}
  summary_label="empenhos"
  on_change="go"
/>|)

      assert html =~ "1–9 de 1.284 empenhos"
      assert html =~ ~s(role="status")
      assert html =~ ">Próxima</span>"
    end
  end

  describe "arrow_icon and arrow_frame" do
    test "the defaults keep the chevron arrows in their box" do
      assigns = %{}
      html = norm(~H|<.pagination page={2} total_pages={5} patch={&"/x?p=#{&1}"} />|)
      a = tag(html, "pagination-arrow")
      assert a =~ "border-line-strong"
      assert html =~ ~s(data-icon="chevron-left")
      assert html =~ ~s(data-icon="chevron-right")
      refute html =~ ~s(data-icon="arrow-)
    end

    test "arrow_icon=arrow draws arrow-left / arrow-right" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination page={2} total_pages={5} arrow_icon="arrow" patch={&"/x?p=#{&1}"} />|
        )

      assert html =~ ~s(data-icon="arrow-left")
      assert html =~ ~s(data-icon="arrow-right")
      refute html =~ "chevron"
      assert html =~ ~s(aria-label="Previous page")
    end

    test "arrow_frame={false} takes the border off the arrows, keeping size and click area" do
      assigns = %{}

      html =
        norm(~H|<.pagination
  shape="rounded"
  arrows_at="sides"
  arrow_icon="arrow"
  arrow_frame={false}
  page={2}
  total_pages={5}
  patch={&"/x?p=#{&1}"}
/>|)

      for n <- [0, 1] do
        a = tag(html, "pagination-arrow", n)
        refute a =~ "border-line-strong"
        assert a =~ "min-w-7"
        assert a =~ "h-7"
      end

      assert html =~ ~s(data-part="pagination-link")
    end

    test "works with arrow_text" do
      assigns = %{}

      html =
        norm(~H|<.pagination
  shape="rounded"
  arrow_text
  arrow_icon="arrow"
  arrow_frame={false}
  page={2}
  total_pages={5}
  on_change="go"
/>|)

      refute tag(html, "pagination-arrow") =~ "border-line-strong"
      assert html =~ ~s(data-icon="arrow-left")
      assert html =~ ~s(data-icon="arrow-left")
      assert html =~ ~r/<span data-part="pagination-arrow-text">Previous<\/span>/
      assert html =~ ~r/<span data-part="pagination-arrow-text">Next<\/span>/

      framed =
        norm(
          ~H|<.pagination shape="rounded" arrow_text page={2} total_pages={5} on_change="go" />|
        )

      assert tag(framed, "pagination-arrow") =~ "border-line-strong"
    end

    test "the icons are the dictionary ones" do
      assert File.read!("priv/icons.json") =~ ~s("arrow-left")
      assert File.read!("priv/icons.json") =~ ~s("arrow-right")
    end
  end

  describe "outline" do
    test "current page with outline, loose numbers, loose arrows disabled at the ends" do
      assigns = %{}
      html = norm(~H|<.pagination shape="outline" page={1} total_pages={5} on_change="go" />|)

      assert tag(html, "pagination") =~ "tabular-nums"
      assert tag(html, "pagination-arrow", 0) =~ ~s(aria-disabled="true")
      assert tag(html, "pagination-arrow", 0) =~ "pointer-events-none"
      assert tag(html, "pagination-arrow", 0) =~ ~s(aria-label="Previous page")
      refute tag(html, "pagination-arrow", 1) =~ "aria-disabled"
      assert html =~ ~s(aria-label="Next page")

      on = tag(html, "pagination-page", 0)
      assert on =~ "border-[color-mix(in_oklab,var(--lu-ink)_38%,transparent)]"
      assert on =~ "text-ink"
      assert on =~ "rounded-[8px]"

      off = tag(html, "pagination-page", 1)
      refute off =~ "38%"
      assert off =~ "text-ink-2"
      assert off =~ "border-transparent"
      assert html =~ ~s(aria-current="page")
      refute html =~ "bg-ink"
    end

    test "last page disables the next arrow" do
      assigns = %{}
      html = norm(~H|<.pagination shape="outline" page={5} total_pages={5} on_change="go" />|)

      refute tag(html, "pagination-arrow", 0) =~ "aria-disabled"
      assert tag(html, "pagination-arrow", 1) =~ ~s(aria-disabled="true")
    end

    test "variant outline works and display-only pages are spans" do
      assigns = %{}
      html = norm(~H|<.pagination variant="outline" page={2} total_pages={3} />|)

      assert tag(html, "pagination-page", 1) =~ ~s(aria-current="page")
      refute html =~ "<button"
    end

    test "sizes: 28 / 32 / 36 with radius 7 / 8 / 10" do
      assigns = %{}

      sm = norm(~H|<.pagination shape="outline" size="sm" page={1} total_pages={3} />|)
      md = norm(~H|<.pagination shape="outline" page={1} total_pages={3} />|)
      lg = norm(~H|<.pagination shape="outline" size="lg" page={1} total_pages={3} />|)

      assert tag(sm, "pagination-page") =~ "h-7"
      assert tag(sm, "pagination-page") =~ "rounded-[7px]"
      assert tag(sm, "pagination") =~ "gap-0.5"
      assert tag(md, "pagination-page") =~ "h-8"
      assert tag(md, "pagination-page") =~ "rounded-[8px]"
      assert tag(md, "pagination") =~ "gap-1"
      assert tag(lg, "pagination-page") =~ "h-9"
      assert tag(lg, "pagination-page") =~ "rounded-[10px]"
      assert tag(lg, "pagination") =~ "gap-1.5"
    end

    test "ellipsis becomes a jump of 5 pages, forward and back" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination shape="outline" page={11} total_pages={100} siblings={2} patch={&"/p?page=#{&1}"} />|
        )

      assert html =~ ~s(href="/p?page=6")
      assert html =~ ~s(href="/p?page=16")
      assert html =~ ~s(aria-label="Page 6")
      assert html =~ ~s(aria-label="Page 16")
      assert html =~ "···"
      assert html =~ ~s(data-icon="chevron-left")
      assert html =~ ~s(data-icon="chevron-right")
    end

    test "the jump is clamped to the ends and a button when controlled" do
      assigns = %{}
      html = norm(~H|<.pagination shape="outline" page={1} total_pages={50} on_change="go" />|)
      assert html =~ ~s(phx-value-page="6")

      html = norm(~H|<.pagination shape="outline" page={50} total_pages={50} on_change="go" />|)
      assert html =~ ~s(phx-value-page="45")
    end

    test "display-only ellipsis is plain text" do
      assigns = %{}
      html = norm(~H|<.pagination shape="outline" page={1} total_pages={50} />|)

      assert tag(html, "pagination-ellipsis") =~ "text-muted"
      refute html =~ ~s(aria-label="Page 6")
    end

    test "total at the left with the number in ink" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination shape="outline" page={1} total_entries={50} page_size={10} on_change="go" />|
        )

      assert html =~ ~s(<b class="font-medium text-ink">50</b>)
      assert html =~ "Total of"
      assert html =~ "items"
      assert tag(html, "pagination-summary") =~ "text-muted"
      assert tag(html, "pagination-footer") =~ "gap-4"
    end

    test "total in pt_BR and with a summary_label" do
      assigns = %{}

      pt =
        norm(~H|<.pagination
  shape="outline"
  page={1}
  total_entries={50}
  page_size={10}
  locale="pt_BR"
  on_change="go"
/>|)

      assert pt =~ "Total de<b"
      assert pt =~ "itens"

      lab =
        norm(~H|<.pagination
  shape="outline"
  size="sm"
  page={1}
  total_entries={128}
  page_size={10}
  summary_label="clientes"
  locale="pt_BR"
  on_change="go"
/>|)

      assert lab =~ ~s(<b class="font-medium text-ink">1–10</b>de 128 clientes)
    end

    test "page_size select after the pages, 32px and 8px radius" do
      assigns = %{}

      html =
        norm(~H|<.pagination
  shape="outline"
  page={1}
  total_entries={100}
  page_size={10}
  page_sizes={[10, 25, 50]}
  on_page_size="per_page"
  on_change="go"
/>|)

      select = tag(html, "pagination-size")
      assert select =~ "h-8"
      assert select =~ "rounded-[8px]"
      assert select =~ "text-[14px]"
      assert html =~ "10 / page"

      {pager, _} = :binary.match(html, ~s(data-part="pagination"))
      {size, _} = :binary.match(html, ~s(data-part="pagination-size"))
      assert size > pager
    end

    test "arrow_text does not change the outline arrows" do
      assigns = %{}

      html =
        norm(
          ~H|<.pagination shape="outline" arrow_text page={2} total_pages={5} on_change="go" />|
        )

      refute html =~ "pagination-arrow-text"
      assert html =~ ~s(aria-label="Previous page")
    end

    test "loop: numbers between the boundaries animate in turn, reduced motion stops it" do
      assigns = %{}

      html =
        norm(~H|<.pagination shape="outline" loop page={0} total_pages={100} siblings={2} />|)

      assert tag(html, "pagination-page", 0) =~ "1"
      refute tag(html, "pagination-page", 0) =~ "lu-pgo-on"
      assert tag(html, "pagination-page", 1) =~ "animate-[lu-pgo-on_7.5s_steps(1)_infinite]"
      assert tag(html, "pagination-page", 1) =~ "motion-reduce:animate-none"
      assert tag(html, "pagination-page", 1) =~ "--dl:0.0s"
      assert tag(html, "pagination-page", 5) =~ "--dl:6.0s"
      refute tag(html, "pagination-page", 6) =~ "lu-pgo-on"
      assert length(Regex.scan(~r/lu-pgo-on_7/, html)) == 5
    end

    test "loop never animates the current page" do
      assigns = %{}
      html = norm(~H|<.pagination shape="outline" loop page={3} total_pages={10} />|)

      current = tag(html, "pagination-page", 2)
      assert current =~ "aria-current"
      refute current =~ "lu-pgo-on"
    end

    test "without loop nothing animates" do
      assigns = %{}
      html = norm(~H|<.pagination shape="outline" page={3} total_pages={10} />|)
      refute html =~ "lu-pgo-on"
    end

    test "other shapes are untouched" do
      assigns = %{}
      html = norm(~H|<.pagination page={2} total_pages={5} />|)

      refute html =~ "group/el"
      assert html =~ "bg-ink"
    end
  end
end
