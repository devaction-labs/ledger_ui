defmodule LedgerUI.Components.SelectTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Select

  alias LedgerUI.Components.Select.Options

  defp ff(params \\ %{"plan" => "Pro"}, opts \\ []),
    do: to_form(params, [as: "f"] ++ opts)

  describe "Options" do
    test "normalizes strings, tuples, maps and groups" do
      assert [
               %{label: "Pro", value: "Pro"},
               %{label: "Alabama", value: "AL"},
               %{label: "Ana", value: "1", hint: "ana@x", data: %{job: "dev"}},
               %{group: "G", options: [%{label: "x", value: "y", count: 3}]}
             ] =
               Options.normalize([
                 "Pro",
                 {"Alabama", "AL"},
                 %{label: "Ana", value: 1, hint: "ana@x", job: "dev"},
                 {"G", [{"x", "y", 3}]}
               ])
    end

    test "values/1 and translate_error/1" do
      assert Options.values(nil) == []
      assert Options.values(["a", 1]) == ["a", "1"]
      assert Options.values("a") == ["a"]

      assert Options.translate_error({"must be at least %{count}", count: 3}) ==
               "must be at least 3"
    end
  end

  describe "native" do
    test "renders the styled select with prompt, groups and selection" do
      assigns = %{f: ff()}

      html =
        rendered_to_string(~H"""
        <.select
          native
          field={@f[:plan]}
          label="Plan"
          prompt="Any"
          options={["Pro", {"Teams", ["Scale", "Starter"]}]}
          size="sm"
          variant="filled"
          shape="pill"
          inline
        />
        """)

      assert html =~ "h-8"
      assert html =~ "bg-sunken"
      assert html =~ "rounded-full"
      assert html =~ ~s(name="f[plan]")
      assert html =~ ~s(id="f_plan")
      assert html =~ ~s(<option value="">)
      assert html =~ ~s(<optgroup label="Teams">)
      assert html =~ ~r/<option value="Pro" selected/
      assert html =~ "inline-flex"
      assert html =~ ~s(data-part="label")
    end

    test "multiple native appends [] to the name" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.select native multiple name="x" options={~w(a b)} value={["a"]} />|
        )

      assert html =~ ~s(name="x[]")
      assert html =~ "multiple"
    end

    test "shows field errors only after the input was used" do
      assigns = %{f: ff(%{"plan" => "x"}, errors: [plan: {"is invalid", []}])}
      html = rendered_to_string(~H|<.select native field={@f[:plan]} options={~w(a)} />|)
      assert html =~ "is invalid"
    end
  end

  describe "long labels" do
    @long "CENTRO MEDICO SANTA BARBARA LTDA - ME"

    test "the label of a row is one truncated line with an ellipsis" do
      assigns = %{f: ff(%{"plan" => "x"}), long: @long}

      html =
        rendered_to_string(~H"""
        <.select field={@f[:plan]} options={[@long]} />
        """)

      assert html =~
               ~r/<span data-part="listbox-option-label" class="min-w-0 flex-1 truncate">\s*#{@long}\s*<\/span>/
    end

    @wrap_classes ~w([&_[data-part=listbox-option]]:h-auto! [&_[data-part=listbox-option]]:min-h-[34px] [&_[data-part=listbox-option]]:py-1.5 [&_[data-part=listbox-option-label]]:whitespace-normal [&_[data-part=listbox-option-label]]:[overflow-wrap:anywhere])

    defp esc(c), do: String.replace(c, "&", "&amp;")

    test "option_wrap puts the wrap classes on the panel and leaves the rows alone" do
      assigns = %{long: @long}

      off = rendered_to_string(~H|<.select id="s" name="s" options={[@long]} />|)
      on = rendered_to_string(~H|<.select id="s" name="s" options={[@long]} option_wrap />|)

      for c <- @wrap_classes do
        refute off =~ esc(c)
        assert on =~ esc(c)
      end

      refute on =~ "option_wrap"
      assert on =~ ~s(data-part="select-panel")

      rows = fn html ->
        html |> String.split(~s(data-part="listbox-option")) |> tl() |> Enum.join("|")
      end

      assert rows.(off) == rows.(on)
    end
  end

  describe "listbox" do
    test "renders control, list, selected row and hidden select" do
      assigns = %{f: ff()}

      html =
        rendered_to_string(~H"""
        <.select field={@f[:plan]} options={["Pro", "Scale"]} placeholder="Choose" />
        """)

      assert html =~ ~s(phx-hook="LedgerUI.Select")
      assert html =~ ~s(role="combobox")
      assert html =~ ~r/data-part="listbox-option" data-lu-value="Pro" aria-selected="true"/
      assert html =~ ~s(<option value="Pro" selected>Pro</option>)
      assert html =~ ~s(name="f[plan]")
      assert html =~ ~s(data-part="select-panel")
      assert html =~ ~r/<div[^>]*data-part="select-panel"[^>]*hidden/
    end

    test "the row class is on the panel once, not on every option; the label is the row's text" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.select id="s" options={["Pro", "Scale", {"Group", ["Deep"]}]} create />
        """)

      [panel] = Regex.run(~r/<div[^>]*data-part="select-panel"[^>]*>/, html)
      assert panel =~ "[&amp;_[data-part=listbox-option]]:h-[34px]"
      assert panel =~ "[&amp;_[data-part=listbox-option]]:aria-selected:font-medium"
      rows = Regex.scan(~r/<button[^>]*data-part="listbox-option"[^>]*>/, html)
      assert length(rows) == 4

      assert Enum.all?(rows, fn [r] ->
               r =~ ~r/^<button type="button"[^>]* data-part="listbox-option"/ and
                 not (r =~ "class=")
             end)

      refute html =~ "data-lu-label"

      assert html =~
               ~r/data-lu-value="Pro"[^>]*>\s*<span[^>]*listbox-option-label[^>]*>\s*Pro\s*</

      # the classes the hook gives the rows it makes are the panel's too: no `item` in the JSON
      refute html =~ "&quot;item&quot;"
    end

    test "a row with an :option slot keeps data-lu-label (its text is more than the label)" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.select id="s" options={[%{label: "Ana", value: "ana", description: "Dev"}]}>
          <:option :let={o}>{o.label} - {o.description}</:option>
        </.select>
        """)

      assert html =~ ~s(data-lu-label="Ana")
    end

    test "the root carries the chosen options (value and label) for the hook to compare between patches" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.select id="s" name="s" multiple value={["a", "z"]} options={[{"Alpha", "a"}]} />
        <.select id="t" value={nil} options={~w(a)} />
        """)

      assert html =~
               ~s(data-lu-value="[{&quot;label&quot;:&quot;Alpha&quot;,&quot;value&quot;:&quot;a&quot;},{&quot;label&quot;:&quot;z&quot;,&quot;value&quot;:&quot;z&quot;}]")

      assert html =~ ~s(data-lu-value="[]")
    end

    test "multiple renders chips, name[] and a leading empty option" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.select
          name="m"
          options={~w(a b c)}
          value={["a", "b"]}
          multiple
          removable
          clearable
          overflow="wrap"
          max={3}
        />
        """)

      assert html =~ ~s(name="m[]")
      assert html =~ ~s(<option value="" selected></option>)
      assert length(Regex.scan(~r/data-part="select-chip"/, html)) == 2
      assert html =~ ~s(data-lu-remove="a")
      assert html =~ "data-lu-clear"
      assert html =~ ~s(data-lu-overflow="wrap")
      assert html =~ ~s(data-lu-max="3")
      assert html =~ "min-h-9"
      assert html =~ "flex-wrap"
    end

    test "search modes and server events reach the hook" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.select
          name="s"
          options={~w(a)}
          search="panel"
          search_placeholder="Find"
          on_search="q"
          debounce={100}
          on_load_more="more"
          has_more
        />
        """)

      assert html =~ ~s(data-lu-search="panel")
      assert html =~ ~s(placeholder="Find")
      assert html =~ ~s(data-lu-on-search="q")
      assert html =~ ~s(data-lu-debounce="100")
      assert html =~ ~s(data-lu-on-load-more="more")
      assert html =~ "Loading…"
    end

    test "cache={false} writes the opt-out only with on_search" do
      assigns = %{}

      on = rendered_to_string(~H|<.select name="s" options={~w(a)} on_search="q" />|)
      refute on =~ "data-lu-cache"

      off =
        rendered_to_string(~H|<.select name="s" options={~w(a)} on_search="q" cache={false} />|)

      assert off =~ ~s(data-lu-cache="false")

      pill =
        rendered_to_string(
          ~H|<LedgerUI.Components.Pillbox.pillbox name="s" options={~w(a)} on_search="q" cache={false} />|
        )

      assert pill =~ ~s(data-lu-cache="false")
    end

    test "search auto is the control for a single select and the panel when multiple" do
      assigns = %{}

      single = rendered_to_string(~H|<.select name="s" options={~w(a b)} />|)
      multi = rendered_to_string(~H|<.select name="s" options={~w(a b)} multiple />|)

      refute single =~ "data-lu-search"
      refute single =~ "select-panel-search"
      assert single =~ ~s(data-part="select-search")

      assert multi =~ ~s(data-lu-search="panel")
      assert multi =~ ~s(data-part="select-panel-search")
    end

    test "explicit search values are kept" do
      assigns = %{}

      ctl = rendered_to_string(~H|<.select name="s" options={~w(a)} multiple search="control" />|)
      pan = rendered_to_string(~H|<.select name="s" options={~w(a)} search="panel" />|)
      none = rendered_to_string(~H|<.select name="s" options={~w(a)} multiple search="none" />|)

      refute ctl =~ "data-lu-search"
      refute ctl =~ "select-panel-search"
      assert ctl =~ ~s(data-part="select-search")
      assert pan =~ ~s(data-lu-search="panel")
      assert none =~ ~s(data-lu-search="none")
      refute none =~ ~s(data-part="select-search")
    end

    test "count has the height of an input and wrap grows" do
      for {size, h} <- [{"sm", "h-8"}, {"md", "h-9"}, {"lg", "h-10"}] do
        assigns = %{size: size}

        count =
          rendered_to_string(
            ~H|<.select name="s" options={~w(a)} multiple size={@size} value={["a"]} />|
          )

        assert count =~ h <> " py-0"
        refute count =~ "min-h-"
      end

      assigns = %{}

      wrap =
        rendered_to_string(
          ~H|<.select name="s" options={~w(a)} multiple overflow="wrap" value={["a"]} />|
        )

      assert wrap =~ "min-h-9 py-[5px]"
    end

    test "the root keeps the default width and accepts w-full" do
      assigns = %{}

      assert rendered_to_string(~H|<.select name="s" options={~w(a)} multiple />|) =~ "w-[260px]"

      assert rendered_to_string(~H|<.select name="s" options={~w(a)} multiple class="w-full" />|) =~
               "w-[260px] w-full"
    end

    test "the option slot draws rows and groups are labelled" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.select
          name="s"
          options={[
            %{label: "Ana", value: 1, job: "dev"},
            {"Grp", [%{label: "Bob", value: 2, job: "ops"}]}
          ]}
        >
          <:option :let={o}>{o.label} · {o.data.job}</:option>
        </.select>
        """)

      assert html =~ "Ana · dev"
      assert html =~ ~r/data-part="listbox-group"[^>]*role="presentation">\s*Grp/
    end

    test "a stable id is derived when none is given" do
      assigns = %{}
      a = rendered_to_string(~H|<.select options={~w(a)} label="One" />|)
      b = rendered_to_string(~H|<.select options={~w(a)} label="One" />|)
      assert a == b
    end
  end

  test "person avatar photo is taken out of grid flow (#1)" do
    assigns = %{}
    html = rendered_to_string(~H|<Options.avatar src="/p.jpg" />|)
    assert html =~ ~r/class="[^"]*\brelative\b/
    assert html =~ ~r/<img[^>]*class="[^"]*\babsolute inset-0\b/
  end

  test "multiple chips are concentric to the field and follow its shape and size" do
    assigns = %{}
    html = rendered_to_string(~H|<.select name="m" options={~w(a b)} multiple value={["a"]} />|)
    assert html =~ "rounded-sm"

    lg =
      rendered_to_string(
        ~H|<.select name="m" options={~w(a b)} multiple size="lg" value={["a"]} />|
      )

    assert lg =~ "rounded-[12px]"

    pill =
      rendered_to_string(
        ~H|<.select name="m" options={~w(a b)} multiple shape="pill" value={["a"]} />|
      )

    assert pill =~ "rounded-full"
    # the rows of the panel are 8px (`rounded-sm`, Fase 8): only the chips are looked at
    refute String.replace(pill, ~r/<div id="m-pop"[^>]*>/, "") =~ ~r/(?<!midone:)rounded-sm/
  end

  describe "size canvas" do
    test "native: 36px, 10px corners and the canvas label; md unchanged" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.select native id="s" name="s" label="Pais" size="canvas" options={["a"]} />|
        )

      assert html =~ "h-9"
      assert html =~ "rounded-md"
      assert html =~ "text-[12.5px] font-medium text-ink-2"

      md = rendered_to_string(~H|<.select native id="s" name="s" label="Pais" options={["a"]} />|)
      assert md =~ "h-9"
      refute md =~ "rounded-[9px]"
      assert md =~ "text-[13px] font-medium text-ink"
    end

    test "listbox renders with size canvas" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.select id="s" name="s" label="Pais" size="canvas" options={["a"]} />|
        )

      assert html =~ "h-9"
      assert html =~ "rounded-md"
    end
  end

  describe "panel (Fase 8, board Select · painel)" do
    defp panel_tag(html), do: hd(Regex.run(~r/<div[^>]*data-part="select-panel"[^>]*>/, html))
    defp many(n), do: for(i <- 1..n, do: {"Option #{i}", "v#{i}"})

    test "5px of padding, 12px radius, 282px of max height and scroll; never h- nor min-h-" do
      assigns = %{}
      panel = panel_tag(rendered_to_string(~H|<.select id="s" options={~w(a b)} />|))

      for c <-
            ~w(p-[5px] rounded-[12px] max-h-[282px] overflow-auto bg-panel dark:bg-popover shadow-md dark:shadow-lg) do
        assert panel =~ c, c
      end

      refute panel =~ ~r/(?<![\w:\[-])(min-)?h-/
      refute panel =~ ~r/(?<![\w:\[-])h-\[/
      assert panel =~ "starting:opacity-0"
      assert panel =~ "motion-reduce:transition-none"
      assert panel =~ "data-[side=top]:origin-bottom"
      assert panel =~ "&quot;data-side&quot;"
    end

    test "panel_min_width never passes the window; without it there is no style" do
      assigns = %{}

      with =
        panel_tag(
          rendered_to_string(~H|<.select id="s" options={~w(a b)} panel_min_width="420px" />|)
        )

      assert with =~ "min-width:min(420px,calc(100vw - 16px))"

      refute panel_tag(rendered_to_string(~H|<.select id="s" options={~w(a b)} />|)) =~
               "min-width:"
    end

    test "the midone skin keeps its classes" do
      assigns = %{}
      panel = panel_tag(rendered_to_string(~H|<.select id="s" options={~w(a b)} />|))
      assert panel =~ "midone:bg-popover"
      assert panel =~ "midone:shadow-popover"
      assert panel =~ "midone:rounded-lg"
      assert panel =~ "[&amp;_[data-part=listbox-option]]:midone:rounded-sm"
    end

    test "the state of a row: selected is hover + check, data-hl/data-active are hover + inner ring, hover is 60%" do
      cls = Options.option_class()
      assert cls =~ "[data-part=listbox-option]]:aria-selected:bg-hover"
      assert cls =~ "[data-part=listbox-option]]:data-hl:shadow-focus-inset"
      assert cls =~ "[data-part=listbox-option]]:data-active:shadow-focus-inset"

      assert cls =~
               "[data-part=listbox-option]]:not-aria-selected:not-aria-disabled:hover:bg-hover/60"

      assert cls =~ "[data-part=listbox-option]]:aria-disabled:opacity-50"
    end

    test "the tone of an option is an 8px dot: token classes, hex only in style" do
      opts = [
        %{label: "Rascunho", value: "d", tone: :neutral},
        %{label: "Pendente", value: "p", tone: :warn, count: 12},
        %{label: "Emitido", value: "i", tone: "pos"},
        %{label: "Cancelado", value: "c", tone: :neg},
        %{label: "Novo", value: "n", tone: :accent},
        %{label: "Roxo", value: "r", tone: "#7b5cd6"},
        %{label: "Ruim", value: "x", tone: "#zzz;background:url(x)"},
        %{label: "Sem", value: "s"}
      ]

      assigns = %{opts: opts}
      html = rendered_to_string(~H|<.select id="s" options={@opts} value="p" />|)

      assert Regex.scan(~r/data-part="listbox-option-dot"/, html) |> length() == 6

      for c <- ~w(bg-muted bg-warn bg-pos bg-neg bg-accent) do
        assert html =~ ~r/class="size-2 shrink-0 rounded-full #{c}"/
      end

      assert html =~ ~s(style="background-color:#7b5cd6")
      refute html =~ "url(x)"
      assert html =~ ~r/listbox-option-right" class="[^"]*font-mono"[^>]*>\s*12/
    end

    test "the tone accepts the aliases of the kit, atom or string, in any case" do
      cases = %{
        "bg-neg" => ~w(neg danger error negative err NEG Danger ERROR)a ++ ~w(Negative),
        "bg-pos" => ~w(pos success positive ok Success POSITIVE)a,
        "bg-warn" => ~w(warn warning pending Warning PENDING)a,
        "bg-accent" => ~w(accent info primary brand acc Info BRAND)a,
        "bg-muted" => ~w(neutral muted gray grey default Neutral GRAY)a
      }

      for {cls, tones} <- cases, tone <- tones do
        for t <- [tone, to_string(tone)] do
          assert Options.dot_class(t) == ["size-2 shrink-0 rounded-full", cls],
                 "#{inspect(t)} should be #{cls}"
        end
      end

      assert Options.dot_class("  danger ") == ["size-2 shrink-0 rounded-full", "bg-neg"]
      assert Options.dot_class("#7b5cd6") == "size-2 shrink-0 rounded-full"
      assert Options.dot_style("#7b5cd6") == "background-color:#7b5cd6"
      assert Options.dot_style(:danger) == nil
      assert Options.dot_class(:t1) == nil
      assert Options.dot_class(:whatever) == nil
      assert Options.dot_class(nil) == nil
    end

    test "neg is always bg-neg and warn bg-warn, never swapped, in the list and in the control" do
      opts = [
        %{label: "Cancelado", value: "c", tone: :neg},
        %{label: "Pendente", value: "p", tone: :warn}
      ]

      for {value, own, other} <- [{"c", "bg-neg", "bg-warn"}, {"p", "bg-warn", "bg-neg"}] do
        assigns = %{opts: opts, v: value}
        html = rendered_to_string(~H|<.select id="s" options={@opts} value={@v} />|)
        [control] = Regex.run(~r/data-part="select-value-dot"[^>]*>/, html)
        assert control =~ own
        refute control =~ other
      end

      assigns = %{opts: opts}
      html = rendered_to_string(~H|<.select id="s" options={@opts} />|)

      assert html =~
               ~r/listbox-option-dot" class="size-2 shrink-0 rounded-full bg-neg"[^>]*><\/span>\s*<span[^>]*listbox-option-label[^>]*>\s*Cancelado/

      assert html =~
               ~r/listbox-option-dot" class="size-2 shrink-0 rounded-full bg-warn"[^>]*><\/span>\s*<span[^>]*listbox-option-label[^>]*>\s*Pendente/
    end

    test "the midone palette keeps --lu-neg and --lu-warn apart, light and dark" do
      css = File.read!("assets/css/ledger_ui.css")

      for theme <- ["light", "dark"] do
        line =
          css
          |> String.split("\n")
          |> Enum.find(&(&1 =~ ~s([data-palette="midone"]) and &1 =~ ~s(data-theme="#{theme}")))

        [neg] = Regex.run(~r/--lu-neg:([^;}]+)/, line, capture: :all_but_first)
        [warn] = Regex.run(~r/--lu-warn:([^;}]+)/, line, capture: :all_but_first)
        refute neg == warn, "#{theme}: neg and warn are the same colour"
      end
    end

    test "the chosen option draws its tone dot and its label in ink in the control" do
      opts = [%{label: "Cancelado", value: "c", tone: "Danger"}, %{label: "Livre", value: "l"}]
      assigns = %{opts: opts}

      html = rendered_to_string(~H|<.select id="s" options={@opts} value="c" />|)

      assert html =~
               ~r/data-part="select-value-dot" class="size-2 shrink-0 rounded-full bg-neg"[^>]*aria-hidden="true"><\/span>\s*<span[^>]*data-part="select-value"/

      [value] = Regex.run(~r/<span[^>]*data-part="select-value"[^>]*>/, html)
      assert value =~ "text-ink"
      assert value =~ "data-ph:text-muted"
      refute value =~ ~s(data-ph="")

      # the search of the field: the label is ink, the real placeholder is muted
      [input] = Regex.run(~r/<input[^>]*data-part="select-search"[^>]*>/, html)
      assert input =~ "placeholder:text-muted"
      assert input =~ "data-sel:placeholder:text-ink"

      # no value: placeholder in muted (data-ph), no dot
      empty = rendered_to_string(~H|<.select id="s" options={@opts} placeholder="Status" />|)
      refute empty =~ "select-value-dot"
      [ph] = Regex.run(~r/<span[^>]*data-part="select-value"[^>]*>/, empty)
      assert ph =~ ~s(data-ph="")
      assert ph =~ "data-ph:text-muted"

      # an option without tone: no dot
      plain = rendered_to_string(~H|<.select id="s" options={@opts} value="l" />|)
      refute plain =~ "select-value-dot"
    end

    test "groups have a caps 10.5px mono caption" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.select id="s" options={[{"Em aberto", ["a", "b"]}, {"Encerrados", ["c"]}]} />|
        )

      assert html =~
               ~r/data-part="listbox-group" class="[^"]*font-mono text-\[10\.5px\][^"]*uppercase/
    end

    test "search={:auto} shows the search at the top of the panel only with more than 8 options" do
      assigns = %{few: many(8), lots: many(9)}
      few = rendered_to_string(~H|<.select id="s" options={@few} search={:auto} />|)
      lots = rendered_to_string(~H|<.select id="s" options={@lots} search={:auto} />|)

      refute few =~ "select-panel-search"
      refute few =~ "data-lu-q"
      assert lots =~ "select-panel-search"
      assert lots =~ ~s(data-lu-search="panel")
    end

    test "search true and false; the string \"auto\" keeps the search in the control" do
      assigns = %{few: many(3)}
      on = rendered_to_string(~H|<.select id="s" options={@few} search={true} />|)
      off = rendered_to_string(~H|<.select id="s" options={@few} search={false} />|)
      old = rendered_to_string(~H|<.select id="s" options={@few} />|)

      assert on =~ "select-panel-search"
      refute off =~ "data-lu-q"
      assert old =~ ~r/<input[^>]*data-part="select-search"[^>]*data-lu-q[^>]*hidden/
      refute old =~ "select-panel-search"
    end

    test "the empty row with a text says what was searched (label), in both locales" do
      assigns = %{}
      en = rendered_to_string(~H|<.select id="s" label="Status" options={~w(a)} locale="en" />|)

      pt =
        rendered_to_string(~H|<.select id="s" label="Status" options={~w(a)} locale="pt_BR" />|)

      any = rendered_to_string(~H|<.select id="s" options={~w(a)} locale="pt_BR" />|)

      assert en =~ ~s(data-lu-empty-q="No status matching “%{q}”")
      assert pt =~ ~s(data-lu-empty-q="Nenhum status com “%{q}”")
      assert any =~ ~s(data-lu-empty-q="Nenhum resultado com “%{q}”")
    end

    test "a no_results of the caller wins: no empty-q" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.select id="s" label="Status" options={~w(a)} no_results="Nada" />|
        )

      refute html =~ "data-lu-empty-q"
      assert html =~ "Nada"
    end
  end

  describe "size xs" do
    test "28px box, 8px corners and a root as wide as the content" do
      assigns = %{}
      html = rendered_to_string(~H|<.select id="s" size="xs" options={~w(a b)} value="a" />|)

      assert html =~ ~r/data-part="select"[^>]*class="[^"]*\bw-fit\b/
      refute html =~ "w-[260px]"
      assert html =~ "h-7"
      assert html =~ "rounded-[8px]"
    end

    test "the other sizes keep the 260px root" do
      assigns = %{}
      html = rendered_to_string(~H|<.select id="s" size="sm" options={~w(a b)} value="a" />|)
      assert html =~ "w-[260px]"
      refute html =~ "w-fit"
    end
  end

  describe "required asterisk (#394)" do
    @star ~s(<span data-part="label-required" class="text-neg">*</span>)

    test "native: the asterisk after the label, and `required` stays on the <select>" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.select id="s" name="n" native options={~w(a b)} label="Plan" required />|
        )

      assert html =~ "Plan" <> @star
      assert html =~ ~r/<select[^>]*\srequired/
    end

    test "custom: the asterisk, aria-required on the combobox and no `required` on the div" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.select id="s" name="n" options={~w(a b)} label="Plan" required />|
        )

      assert html =~ "Plan" <> @star
      assert html =~ ~r/role="combobox"[^>]*aria-required="true"/
      [root | _] = Regex.run(~r/<div[^>]*phx-hook="LedgerUI.Select"[^>]*>/, html)
      refute root =~ "required"
    end

    test "true, \"true\", \"required\" and \"\" all count" do
      assigns = %{}

      for html <- [
            rendered_to_string(~H|<.select id="s" options={~w(a)} label="P" required />|),
            rendered_to_string(~H|<.select id="s" options={~w(a)} label="P" required="true" />|),
            rendered_to_string(
              ~H|<.select id="s" options={~w(a)} label="P" required="required" />|
            ),
            rendered_to_string(~H|<.select id="s" options={~w(a)} label="P" required="" />|),
            rendered_to_string(
              ~H|<.select id="s" native options={~w(a)} label="P" required="true" />|
            )
          ] do
        assert html =~ "P" <> @star
      end
    end

    test "without required or without a label there is no asterisk" do
      assigns = %{}

      plain = rendered_to_string(~H|<.select id="s" options={~w(a)} label="P" />|)
      refute plain =~ "label-required"
      refute plain =~ "aria-required"

      for html <- [
            rendered_to_string(~H|<.select id="s" options={~w(a)} required />|),
            rendered_to_string(~H|<.select id="s" native options={~w(a)} required />|)
          ] do
        refute html =~ "label-required"
      end
    end
  end
end
