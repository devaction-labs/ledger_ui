defmodule LedgerUI.Components.FilterChipTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.FilterChip
  import LedgerUI.Components.FilterMenu, only: [filter_menu: 1]
  import LedgerUI.Components.Input, only: [input: 1]
  import LedgerUI.Components.Select, only: [select: 1]

  defp html(rendered), do: rendered_to_string(rendered)

  test "the box: 32px, rounded-sm, border, the label at the left in 13px muted" do
    assigns = %{}
    h = html(~H|<.filter_chip label="Status"><span>Todos</span></.filter_chip>|)

    assert h =~ ~s(data-part="filter-field")
    assert h =~ ~s(role="group")
    assert h =~ ~s(aria-label="Status")
    assert h =~ "h-8" and h =~ "rounded-sm" and h =~ "border-line-strong" and h =~ "bg-panel"
    assert h =~ "text-[13px]"

    assert h =~
             ~r/<span data-part="filter-field-label" class="[^"]*text-muted[^"]*">Status<\/span>/

    # the label is before the control
    assert :binary.match(h, "Status</span>") < :binary.match(h, "<span>Todos</span>")
  end

  test "only tokens: no hex, no lu- class, no pill unless asked" do
    assigns = %{}
    h = html(~H|<.filter_chip label="Status"><span>x</span></.filter_chip>|)
    refute h =~ ~r/#[0-9a-fA-F]{3,8}/
    refute h =~ ~r/[\s"]lu-/
    refute h =~ "rounded-full"
    assert h =~ "focus-within:border-focus-ring"
  end

  test "the control loses its frame: important utilities on its data-part" do
    assigns = %{}
    h = html(~H|<.filter_chip label="Q"><.input id="q" name="q" /></.filter_chip>|)

    for u <- ~w(h-[30px]! border-0! bg-transparent! shadow-none! px-0! rounded-none!) do
      assert h =~
               ~s|:is([data-part=input],[data-part=autocomplete-control],[data-part=select-control],[data-part=select]:not(div),[data-lu-trigger])]:#{u}|
    end
  end

  test "for= makes the label a <label for>; without it a span" do
    assigns = %{}

    h =
      html(
        ~H|<.filter_chip label="Cliente" for="client-q"><.input id="client-q" name="q" /></.filter_chip>|
      )

    assert h =~ ~r/<label data-part="filter-field-label" for="client-q"/
    refute h =~ "<span data-part=\"filter-field-label\""
  end

  test "an input, a select and a filter_menu fit inside" do
    assigns = %{groups: [%{name: "f[status]", label: "Status", options: [{"Aberto", "open"}]}]}

    h =
      html(~H"""
      <.filter_chip label="Nome"><.input id="n" name="n" /></.filter_chip>
      <.filter_chip label="Tipo"><.select id="t" name="t" options={[{"A", "a"}]} /></.filter_chip>
      <.filter_chip label="Status">
        <.filter_menu id="fm" label="Todos" groups={@groups} />
      </.filter_chip>
      """)

    assert length(Regex.scan(~r/data-part="filter-field"/, h)) == 3
    assert h =~ ~s(data-part="filter-menu")
  end

  test "with a filter_menu: flex-none that wins over flex-1, and the trigger count hidden" do
    assigns = %{}
    h = html(~H|<.filter_chip label="Status" class="flex-1"><span>x</span></.filter_chip>|)
    assert h =~ "has-[[data-part=filter-menu]]:flex-none"
    assert h =~ "[&amp;_[data-lu-trigger]&gt;svg:first-child]:hidden!"
    assert h =~ "[data-lu-n=&#39;1&#39;]]:hidden!"
    assert length(Regex.scan(~r/\]:after:content-/, h)) == 1
    assert h =~ "flex-1"
  end

  test "show_count={false} on the filter_menu draws no trigger count" do
    assigns = %{groups: [%{name: "f[s]", label: "S", value: ["a"], options: [{"A", "a"}]}]}

    h =
      html(~H|<.filter_chip label="S">
  <.filter_menu id="fm2" label="Todos" show_count={false} groups={@groups} />
</.filter_chip>|)

    refute h =~ "data-lu-count"
  end

  test "filter_menu icon={false} draws no icon before the value" do
    assigns = %{groups: []}
    h = html(~H|<.filter_menu id="fa" icon={false} label="Todos" groups={@groups} />|)
    refute h =~ "<svg"
    h2 = html(~H|<.filter_menu id="fb" label="Todos" groups={@groups} />|)
    assert h2 =~ "<svg"
  end

  test "show_count=\"multi\" shows the count only from 2 applied values; true keeps from 1" do
    mk = fn n, sc ->
      vals = Enum.take(["a", "b", "c"], n)

      assigns = %{
        show_count: sc,
        groups: [
          %{name: "f[s]", label: "S", value: vals, options: [{"A", "a"}, {"B", "b"}, {"C", "c"}]}
        ]
      }

      html(~H|<.filter_menu id="fm" label="T" show_count={@show_count} groups={@groups} />|)
    end

    count_tag = fn h -> Regex.run(~r/<span[^>]*data-part="filter-count"[^>]*>/, h) |> hd() end
    one = count_tag.(mk.(1, "multi"))
    two = count_tag.(mk.(2, "multi"))
    assert one =~ ~s(data-lu-count-min="2") and one =~ "hidden"
    refute two =~ ~r/\shidden/
    refute count_tag.(mk.(1, true)) =~ ~r/\shidden/
    refute mk.(2, false) =~ "data-lu-count"
  end

  test "invalid control paints the chip border" do
    assigns = %{}
    h = html(~H|<.filter_chip label="x"><span>x</span></.filter_chip>|)
    assert h =~ "has-[[aria-invalid=true]]:border-neg"
  end

  test "it is not filter_chips: a different function and data-part" do
    Code.ensure_loaded!(LedgerUI.Components.FilterChips)
    Code.ensure_loaded!(LedgerUI.Components.FilterChip)
    assert function_exported?(LedgerUI.Components.FilterChips, :filter_chips, 1)
    assert function_exported?(LedgerUI.Components.FilterChip, :filter_chip, 1)
    assigns = %{}
    h = html(~H|<.filter_chip label="x"><span>x</span></.filter_chip>|)
    refute h =~ ~s(data-part="filter-chip")
  end

  test "rest and class go to the root" do
    assigns = %{}

    h =
      html(
        ~H|<.filter_chip label="x" id="c1" class="w-56" data-x="1"><span>x</span></.filter_chip>|
      )

    assert h =~ ~s(id="c1") and h =~ ~s(data-x="1") and h =~ "w-56"
  end

  test "the chevron mask class is written in the source as Tailwind extracts it (no escaped quote)" do
    assigns = %{groups: [%{name: "f[status]", label: "Status", options: [{"Aberto", "open"}]}]}

    h =
      html(~H|<.filter_chip label="Status">
  <.filter_menu id="fm" label="Todos" groups={@groups} />
</.filter_chip>|)

    [mask] =
      Regex.run(
        ~r/\[&_\[data-lu-trigger\]\]:after:\[mask:url\([^"\s]+\)_center\/contain_no-repeat\]/,
        unescape(h)
      )

    source = File.read!("lib/ledger_ui/components/filter_chip.ex")

    assert source =~ mask
    refute source =~ ~S(\")
    refute mask =~ ~s(")
  end

  defp unescape(h),
    do:
      h
      |> String.replace("&#39;", "'")
      |> String.replace("&quot;", ~s("))
      |> String.replace("&amp;", "&")

  test "an autocomplete and a date_picker lose their frame and keep inside the chip" do
    assigns = %{}

    h =
      html(~H"""
      <.filter_chip label="A">
        <LedgerUI.Components.Autocomplete.autocomplete id="a" name="a" options={[{"A", "a"}]} />
      </.filter_chip>
      <.filter_chip label="D">
        <LedgerUI.Components.DatePicker.date_picker id="d" name="d" />
      </.filter_chip>
      """)

    # the parts the selectors of the chip aim at
    assert h =~ ~s(data-part="autocomplete-control")
    assert h =~ ~s(data-part="autocomplete")
    assert h =~ ~s(data-part="date-picker")
    assert h =~ "[&amp;_[data-part=autocomplete]]:min-w-0!"
    assert h =~ "[&amp;_[data-part=date-picker]]:gap-0!"
    assert h =~ "[data-part=autocomplete-control]"
  end

  test "an autocomplete with errors is aria-invalid, which is what paints the border of the chip" do
    for {errors, invalid?} <- [{["Invalid"], true}, {[], false}] do
      assigns = %{errors: errors}
      h = html(~H|<.filter_chip label="A">
  <LedgerUI.Components.Autocomplete.autocomplete id="a" name="a" options={[]} errors={@errors} />
</.filter_chip>|)
      assert h =~ "has-[[aria-invalid=true]]:border-neg"
      assert h =~ ~s(aria-invalid="true") == invalid?
    end
  end
end
