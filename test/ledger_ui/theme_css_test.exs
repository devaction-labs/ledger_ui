defmodule LedgerUI.ThemeCssTest do
  # The theme's CSS (assets/css/ledger_ui.css): focus, forced-colors and reduced motion (#116).
  use ExUnit.Case, async: true

  @css File.read!(Path.expand("../../assets/css/ledger_ui.css", __DIR__))

  test "--lu-focus: Panelo (default) and ledger (Aurora) are translucent rings; classic and crepusculo keep the opaque accent (#116)" do
    values = Regex.scan(~r/--lu-focus:([^;]+);/, @css) |> Enum.map(&List.last/1)

    assert length(values) == 10
    assert "rgba(64,98,224,.18)" in values and "rgba(116,152,255,.22)" in values
    assert "rgba(59,52,64,.16)" in values and "rgba(242,239,244,.18)" in values

    for set <- [:ledger_light, :ledger_dark] do
      refute Map.fetch!(decls(Map.fetch!(rules(), set)), "focus") =~ "var("
    end

    for set <- [:classic_light, :classic_dark, :crepusculo_light, :crepusculo_dark] do
      assert Map.fetch!(decls(Map.fetch!(rules(), set)), "focus") == "var(--lu-accent-600)"
    end

    for set <- [:light, :dark] do
      refute Map.fetch!(decls(Map.fetch!(rules(), set)), "focus") =~ "var("
    end
  end

  # the focus ring of the midone palette is ink at 18% (the template's `ring`), translucent on purpose
  test "midone palette keeps the translucent focus of the template (ink 18%), not the accent" do
    for set <- [:midone_light, :midone_dark] do
      d = decls(Map.fetch!(rules(), set))
      assert d["focus"] == "color-mix(in oklab,var(--lu-ink) 18%,transparent)"
      assert d["focus-ring"] == "color-mix(in oklab,var(--lu-ink) 18%,transparent)"
    end
  end

  test "tab tokens of the default theme are relative to the panel (color-mix), not fixed hex" do
    light = decls(Map.fetch!(rules(), :light))
    dark = decls(Map.fetch!(rules(), :dark))

    assert light["tab-1"] == "color-mix(in oklab,var(--lu-bg-panel),var(--lu-ink) 4%)"
    assert dark["tab-1"] == "color-mix(in oklab,var(--lu-bg-panel),var(--lu-ink) 4.5%)"
    assert light["tab-2"] == "color-mix(in oklab,var(--lu-ink) 5%,transparent)"
    assert dark["tab-2"] == "color-mix(in oklab,var(--lu-ink) 4%,transparent)"
    assert light["tab-hov"] == "color-mix(in oklab,var(--lu-bg-panel),var(--lu-ink) 1.5%)"
    assert dark["tab-hov"] == "color-mix(in oklab,var(--lu-bg-panel),var(--lu-ink) 8%)"
  end

  test "forced-colors: the focus outline, the switch, the segmented item and the checkbox have a state" do
    [_, block] = Regex.run(~r/@media \(forced-colors: active\) \{(.*?)\n\}\n/s, @css)

    assert block =~ ":focus-visible { outline: 2px solid Highlight"
    assert block =~ ~s([data-part="switch"][aria-checked="true"] [data-part="switch-track"])
    assert block =~ ~s([data-part="segmented-item"][aria-pressed="true"])
    assert block =~ ~s([data-part="checkbox-input"]:checked)
    # outside @layer: it has to win against `focus-visible:outline-none` (utilities layer)
    [_, base] = Regex.run(~r/@layer base \{(.*?)\n\}\n/s, @css)
    refute base =~ "@media (forced-colors"
  end

  test "prefers-reduced-motion in @layer base, with the spinner left out" do
    [_, base] = Regex.run(~r/@layer base \{(.*?)\n\}\n/s, @css)

    assert base =~ "@media (prefers-reduced-motion: reduce)"
    assert base =~ "animation-iteration-count: 1 !important"
    assert base =~ ~s([data-part="spinner"])
    assert base =~ ~s([data-part="button-auto-spinner"])
  end

  test ".lu-enter (SPA phase): the entry of a list item with @starting-style, in @layer components, none with reduced motion" do
    [_, block] = Regex.run(~r/@layer components \{(.*?)\n\}\n/s, @css)

    assert block =~ ".lu-enter {"
    assert block =~ "transition: opacity .18s ease-out, translate .18s cubic-bezier(.2,.8,.2,1);"
    assert block =~ "@starting-style { opacity: 0; translate: 0 6px; }"

    assert block =~
             ~r/@media \(prefers-reduced-motion: reduce\) \{\s*\.lu-enter \{ transition: none; \}/

    # the component classes of the theme, the documented exception (CONVENTIONS.md): `.lu-enter` and the state
    # classes of the entry of cards (Fase Movimento, set by the hooks); the rest of the SPA phase is utilities
    classes =
      Regex.scan(~r/(?<![\w-])\.((?:lu-|is-)[a-z0-9-]+)/, @css) |> Enum.map(&List.last/1)

    assert classes |> Enum.uniq() |> Enum.sort() ==
             ["is-ready", "lu-after-count", "lu-changed", "lu-enter"]
  end

  # -- contrast of the text tokens (#117): WCAG 1.4.3, 4.5:1 -----------------------------------

  defp rules do
    lines = String.split(@css, "\n")
    find = fn prefix -> Enum.find(lines, &String.starts_with?(&1, prefix)) end

    %{
      light: find.(~s(:root, [data-theme="light"]{--lu-bg-page)),
      dark: find.(~s([data-theme="dark"]{--lu-bg-page)),
      light_derived: find.(~s(:root, [data-theme="light"]{color-scheme:light;)),
      dark_derived: find.(~s([data-theme="dark"]{color-scheme:dark;)),
      ledger_light: find.(~s([data-palette="ledger"], [data-theme="light"][data-palette)),
      ledger_dark: find.(~s([data-theme="dark"][data-palette="ledger"])),
      ledger_light_inputs: find.(~s([data-palette="ledger"], [data-theme=light][data-palette)),
      ledger_dark_inputs: find.(~s([data-theme=dark][data-palette="ledger"])),
      crepusculo_light: find.(~s([data-palette="crepusculo"], [data-theme="light"][data-palette)),
      crepusculo_dark: find.(~s([data-theme="dark"][data-palette="crepusculo"])),
      classic_light: find.(~s([data-palette="classic"], [data-theme="light"][data-palette)),
      classic_dark: find.(~s([data-theme="dark"][data-palette="classic"])),
      midone_light: find.(~s([data-palette="midone"], [data-theme="light"][data-palette)),
      midone_dark: find.(~s([data-theme="dark"][data-palette="midone"], )),
      midone_light_inputs: find.(~s([data-palette="midone"], [data-theme=light][data-palette)),
      midone_dark_inputs: find.(~s([data-theme=dark][data-palette="midone"])),
      classic_light_inputs: find.(~s([data-palette="classic"], [data-theme=light][data-palette)),
      classic_dark_inputs: find.(~s([data-theme=dark][data-palette="classic"]))
    }
  end

  # `--lu-x:v;` declarations of a one-line rule, without the prefix (--color-* inputs keep their name)
  defp decls(rule) do
    [_, body] = Regex.run(~r/\{(.*)\}\s*$/, rule)

    for [_, k, v] <- Regex.scan(~r/--(?:lu-)?([a-z0-9-]+):([^;]+);/, body), into: %{} do
      {k, String.trim(v)}
    end
  end

  # theme inputs (--color-accent, --color-gray-N), `@theme` for light, `@layer theme` for dark
  defp inputs(:light), do: input_pairs(Regex.run(~r/@theme \{(.*?)\n\}/s, @css))

  defp inputs(:dark),
    do:
      input_pairs(Regex.run(~r/\[data-theme=dark\] \{(.*?)\}/s, @css))
      |> then(&Map.merge(inputs(:light), &1))

  defp input_pairs([_, body]) do
    for [_, k, v] <- Regex.scan(~r/--color-([a-z0-9-]+):\s*([^;]+);/, body), into: %{}, do: {k, v}
  end

  # a token of a set (:default (Panelo) | :ledger (Aurora) | :classic | :crepusculo) and theme, as {r, g, b} 0..255 (hex or oklch relative to the inputs)
  defp resolve(set, th, name) do
    r = rules()

    {base, inp} =
      case {set, th} do
        {:default, :light} ->
          {Map.merge(decls(r.light), decls(r.light_derived)), inputs(:light)}

        {:default, :dark} ->
          {Map.merge(decls(r.dark), decls(r.dark_derived)), inputs(:dark)}

        {:crepusculo, t} ->
          {Map.merge(resolve_base(t), decls(r[:"crepusculo_#{t}"])), inputs(t)}

        {:ledger, t} ->
          i =
            for {k, v} <- decls(r[:"ledger_#{t}_inputs"]),
                into: %{},
                do: {String.replace_prefix(k, "color-", ""), v}

          {Map.merge(resolve_base(t), decls(r[:"ledger_#{t}"])), Map.merge(inputs(t), i)}

        {:classic, t} ->
          i =
            for {k, v} <- decls(r[:"classic_#{t}_inputs"]),
                into: %{},
                do: {String.replace_prefix(k, "color-", ""), v}

          {Map.merge(resolve_base(t), decls(r[:"classic_#{t}"])), Map.merge(inputs(t), i)}
      end

    eval(Map.fetch!(base, name), base, inp)
  end

  defp resolve_base(:light), do: Map.merge(decls(rules().light), decls(rules().light_derived))
  defp resolve_base(:dark), do: Map.merge(decls(rules().dark), decls(rules().dark_derived))

  defp eval("#" <> hex, _, _), do: hex_rgb(hex)

  defp eval("var(--lu-" <> n, base, inp),
    do: eval(Map.fetch!(base, String.trim_trailing(n, ")")), base, inp)

  defp eval("var(--color-" <> n, base, inp),
    do: eval(Map.fetch!(inp, String.trim_trailing(n, ")")), base, inp)

  defp eval("oklch(from var(--color-" <> rest, base, inp) do
    [n, l, c, h] =
      Regex.run(
        ~r/^([a-z0-9-]+)\) ([\d.]+) (c|0|calc\(c \* [\d.]+\)) (h|calc\(h [+-] [\d.]+\))\)$/,
        rest,
        capture: :all_but_first
      )

    {l0, c0, h0} = eval_lch(Map.fetch!(inp, n), base, inp)

    k =
      case Regex.run(~r/calc\(c \* ([\d.]+)\)/, c) do
        [_, k] -> c0 * num(k)
        nil -> if c == "0", do: 0.0, else: c0
      end

    hh =
      case Regex.run(~r/calc\(h ([+-]) ([\d.]+)\)/, h) do
        [_, "+", d] -> h0 + num(d)
        [_, "-", d] -> h0 - num(d)
        nil -> h0
      end

    _ = l0
    oklch_rgb(num(l), k, hh)
  end

  defp eval_lch("oklch(" <> rest, _, _) do
    [l, c, h] = rest |> String.trim_trailing(")") |> String.split(" ") |> Enum.map(&num/1)
    {l, c, h}
  end

  defp eval_lch(v, base, inp) do
    {r, g, b} = eval(v, base, inp)
    rgb_oklch({r, g, b})
  end

  defp num(s),
    do: s |> then(&if(String.contains?(&1, "."), do: &1, else: &1 <> ".0")) |> String.to_float()

  defp hex_rgb(<<r::binary-2, g::binary-2, b::binary-2>>),
    do: {String.to_integer(r, 16), String.to_integer(g, 16), String.to_integer(b, 16)}

  defp lin(c), do: if(c <= 0.04045, do: c / 12.92, else: :math.pow((c + 0.055) / 1.055, 2.4))
  defp gam(c), do: if(c <= 0.0031308, do: 12.92 * c, else: 1.055 * :math.pow(c, 1 / 2.4) - 0.055)

  defp rgb_oklch({r, g, b}) do
    {r, g, b} = {lin(r / 255), lin(g / 255), lin(b / 255)}
    l = :math.pow(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b, 1 / 3)
    m = :math.pow(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b, 1 / 3)
    s = :math.pow(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b, 1 / 3)
    big_l = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    h = :math.atan2(bb, a) * 180 / :math.pi()
    {big_l, :math.sqrt(a * a + bb * bb), if(h < 0, do: h + 360, else: h)}
  end

  defp oklch_rgb(l, c, h) do
    a = c * :math.cos(h * :math.pi() / 180)
    b = c * :math.sin(h * :math.pi() / 180)
    l_ = :math.pow(l + 0.3963377774 * a + 0.2158037573 * b, 3)
    m_ = :math.pow(l - 0.1055613458 * a - 0.0638541728 * b, 3)
    s_ = :math.pow(l - 0.0894841775 * a - 1.2914855480 * b, 3)
    r = 4.0767416621 * l_ - 3.3077115913 * m_ + 0.2309699292 * s_
    g = -1.2684380046 * l_ + 2.6097574011 * m_ - 0.3413193965 * s_
    bl = -0.0041960863 * l_ - 0.7034186147 * m_ + 1.7076147010 * s_
    {to8(r), to8(g), to8(bl)}
  end

  defp to8(c), do: (gam(max(0.0, min(1.0, c))) * 255) |> round() |> max(0) |> min(255)

  defp token(set, th, name) do
    {r, g, b} = resolve(set, th, name)
    [r / 255, g / 255, b / 255]
  end

  defp lum(rgb) do
    [r, g, b] =
      Enum.map(rgb, fn c ->
        if c <= 0.04045, do: c / 12.92, else: :math.pow((c + 0.055) / 1.055, 2.4)
      end)

    0.2126 * r + 0.7152 * g + 0.0722 * b
  end

  defp ratio(a, b) do
    {hi, lo} = Enum.max_by([lum(a), lum(b)], & &1) |> then(&{&1, Enum.min([lum(a), lum(b)])})
    (hi + 0.05) / (lo + 0.05)
  end

  test "classic and crepusculo: --lu-subtle reaches 4.5:1 on page, panel, tray and sunken (#117)" do
    for set <- [:classic, :crepusculo], th <- [:light, :dark], bg <- ~w(page panel tray sunken) do
      r = ratio(token(set, th, "subtle"), token(set, th, "bg-#{bg}"))
      assert r >= 4.5, "#{set} #{th} subtle on #{bg}: #{Float.round(r, 2)}"
    end
  end

  test "crepusculo light: pos, neg, warn, violet, lime reach 4.5:1 on the surfaces, on their -soft and under white text" do
    for {name, soft} <- [
          pos: "pos-soft",
          neg: "neg-soft",
          warn: "warn-soft",
          violet: "violet-soft",
          lime: "lime-soft"
        ] do
      c = token(:crepusculo, :light, to_string(name))

      for bg <- ["bg-page", "bg-panel", "bg-sunken", soft] do
        r = ratio(c, token(:crepusculo, :light, bg))
        assert r >= 4.5, "#{name} on #{bg}: #{Float.round(r, 2)}"
      end

      assert ratio(c, [1.0, 1.0, 1.0]) >= 4.5
    end
  end

  # -- Aurora (default palette): the exact values of the spec ------------------------------------

  @aurora %{
    "bg-page" => {"#ffffff", "#171619"},
    "bg-shell" => {"#f4f1f5", "#0d0c0e"},
    "bg-tray" => {"#f6f4f7", "#1c1b1f"},
    "bg-panel" => {"#ffffff", "#201f23"},
    "bg-sunken" => {"#f3f1f4", "#272629"},
    "bg-hover" => {"#f3f1f4", "#2c2b2f"},
    "bg-selected" => {"#ece8ee", "#323135"},
    "line" => {"#ece9ee", "#302f34"},
    "line-strong" => {"#e1dde4", "#403e44"},
    "ink" => {"#2a2530", "#f2eff4"},
    "ink-2" => {"#4a4450", "#cdc8d1"},
    "muted" => {"#716c76", "#928c96"},
    "subtle" => {"#88848c", "#746f79"},
    "focus-ring" => {"#716c76", "#928c96"},
    "neg-count" => {"#b8204e", "#ff8fae"},
    "on-neg-count" => {"#ffffff", "#2a0a14"},
    "inverse" => {"#3b3440", "#f2eff4"},
    "on-inverse" => {"#ffffff", "#201f23"},
    "accent-50" => {"#e6f9f1", "#10261f"},
    "accent-100" => {"#c9f1e1", "#133328"},
    "accent-200" => {"#98e4c8", "#17473a"},
    "accent-300" => {"#5fd3ab", "#1e6b55"},
    "accent-400" => {"#2fc493", "#26a079"},
    "accent-500" => {"#20b383", "#2fd6a0"},
    "accent-600" => {"#0b8a63", "#5fe3b8"},
    "accent-700" => {"#08704f", "#8beccb"},
    "accent-800" => {"#075a40", "#b7f3df"},
    "accent-900" => {"#054532", "#dcf9ef"},
    "on-accent" => {"#ffffff", "#0b1f18"},
    "pos" => {"#0b8a63", "#5fe3b8"},
    "pos-soft" => {"#d8f6ea", "#13281f"},
    "warn" => {"#8a6500", "#f4cd5e"},
    "warn-soft" => {"#fbf0c6", "#2f2812"},
    "neg" => {"#b8204e", "#ff8fae"},
    "neg-soft" => {"#fde3ea", "#33171f"},
    "info" => {"#3b6fd8", "#8fb0f5"},
    "info-soft" => {"#e6eefc", "#16213a"},
    "violet" => {"#7b5cd6", "#b6a3f5"},
    "violet-soft" => {"#efeafc", "#231d3a"},
    "lime" => {"#0b8a63", "#5fe3b8"},
    "lime-soft" => {"#d8f6ea", "#13281f"},
    "highlight" => {"#f7d53f", "#f7d53f"},
    "highlight-ink" => {"#3b3216", "#3b3216"},
    "tip" => {"#141215", "#2d2b31"},
    "chart-1" => {"#20c08f", "#2fd6a0"},
    "chart-2" => {"#3b3440", "#f2eff4"},
    "chart-3" => {"#f7d53f", "#f7d53f"},
    "chart-4" => {"#ef4f7d", "#ff6b93"},
    "chart-5" => {"#b9a6e8", "#8a76c9"},
    "chart-grid" => {"#efecf0", "#28272b"},
    "chart-ghost" => {"#c9c3cd", "#4c4851"},
    "series-1" => {"#16b893", "#1fd1a5"},
    "series-2" => {"#7c6cf0", "#8f83ff"},
    "series-3" => {"#f2b51d", "#f7c12e"},
    "series-4" => {"#ef4f7d", "#ff5c8a"},
    "series-5" => {"#3d8bf2", "#5ea4ff"}
  }

  test "Aurora: every color token of the spec resolves to its exact hex, light and dark" do
    for {name, {light, dark}} <- @aurora, {th, "#" <> hex} <- [light: light, dark: dark] do
      assert resolve(:ledger, th, name) == hex_rgb(hex), "#{th} #{name} should be ##{hex}"
    end
  end

  test "Aurora (data-palette=\"ledger\"): translucent tokens, app background, shadows and radii of the spec" do
    # the palette only overrides what differs from the default (Panelo): the rest comes from the base rule
    light = Map.merge(decls(rules().light), decls(rules().ledger_light))
    dark = Map.merge(decls(rules().dark), decls(rules().ledger_dark))

    assert {light["bg-overlay"], dark["bg-overlay"]} == {"rgba(42,37,48,.32)", "rgba(0,0,0,.6)"}
    assert {light["focus"], dark["focus"]} == {"rgba(59,52,64,.16)", "rgba(242,239,244,.18)"}

    assert {light["tip-glass"], dark["tip-glass"]} ==
             {"rgba(78,72,82,.82)", "rgba(62,59,67,.88)"}

    assert light["bg-app"] =~ "radial-gradient(1200px 800px at 0% 0%,#efe3f6 0%,transparent 60%)"

    assert String.ends_with?(light["bg-app"], ",#f4f1f5")

    assert dark["bg-app"] =~
             "radial-gradient(1000px 700px at 0% 100%,rgba(70,160,90,.15) 0%,transparent 60%)"

    assert dark["bg-app"] =~ "rgba(150,90,170,.10) 0%,transparent 60%),#0d0c0e"

    assert light["shadow-xs"] == "0 1px 2px rgba(40,30,50,.05)"
    assert light["shadow-sm"] == "0 1px 3px rgba(40,30,50,.07)"
    assert light["shadow-md"] == "0 1px 2px rgba(40,30,50,.06),0 12px 32px rgba(40,30,50,.12)"
    assert light["shadow-lg"] == "0 2px 6px rgba(40,30,50,.06),0 28px 64px rgba(40,30,50,.18)"

    # `none` would invalidate `shadow-* ring-*` (the list `ring, none`): the zero shadow is the Tailwind form
    assert light["shadow-popover"] == light["shadow-md"] and light["shadow-btn"] == "0 0 #0000"
    assert dark["shadow-xs"] == "0 0 #0000"
    assert dark["shadow-sm"] == "0 1px 3px rgba(0,0,0,.4)"
    assert dark["shadow-md"] == "0 0 0 1px rgba(255,255,255,.05),0 16px 40px rgba(0,0,0,.5)"
    assert dark["shadow-lg"] == "0 0 0 1px rgba(255,255,255,.05),0 28px 70px rgba(0,0,0,.6)"
    assert dark["shadow-popover"] == dark["shadow-md"] and dark["shadow-btn"] == "0 0 #0000"

    # Aurora keeps its radii (12/16/20) under the palette; the default (Panelo) is 6/8/10/14/18 in :root
    assert {light["radius-md"], light["radius-lg"], light["radius-xl"]} ==
             {"12px", "16px", "20px"}

    assert {dark["radius-md"], dark["radius-lg"], dark["radius-xl"]} == {"12px", "16px", "20px"}

    for {k, v} <- [xs: 6, sm: 8, md: 10, lg: 14, xl: 18, "2xl": 24] do
      # the utility reads the variable (palettes override it); the default value stays in :root
      assert @css =~ "--radius-#{k}: var(--lu-radius-#{k});"
      assert @css =~ "--lu-radius-#{k}:#{v}px;"
    end
  end

  test "series palette: --lu-series-1..5 exist in the three palettes and expose their utilities" do
    for n <- 1..5 do
      assert @css =~ "--color-series-#{n}: var(--lu-series-#{n});"
    end

    # classic and crepusculo derive the series from their own chart/semantic colours
    for set <- [:classic_light, :classic_dark, :crepusculo_light, :crepusculo_dark] do
      d = decls(Map.fetch!(rules(), set))

      assert {d["series-1"], d["series-2"], d["series-3"], d["series-4"], d["series-5"]} ==
               {"var(--lu-chart-1)", "var(--lu-violet)", "var(--lu-chart-3)", "var(--lu-chart-4)",
                "var(--lu-info)"}
    end
  end

  test "status marks follow pos, warn and neg in every palette; ledger keeps its bright series colours" do
    for t <- ~w(pos warn neg), do: assert(@css =~ "--color-mark-#{t}: var(--lu-mark-#{t});")

    for set <-
          ~w(light dark crepusculo_light crepusculo_dark classic_light classic_dark midone_light midone_dark)a,
        t <- ~w(pos warn neg) do
      assert decls(Map.fetch!(rules(), set))["mark-#{t}"] == "var(--lu-#{t})", "#{set} #{t}"
    end

    for set <- [:ledger_light, :ledger_dark] do
      d = decls(Map.fetch!(rules(), set))

      assert {d["mark-pos"], d["mark-warn"], d["mark-neg"]} ==
               {"var(--lu-series-1)", "var(--lu-series-3)", "var(--lu-series-4)"}
    end
  end

  test "utilities bg-app, bg-highlight, text-highlight-ink and bg-tip exist" do
    assert @css =~ "@utility bg-app { background: var(--lu-bg-app); }"
    assert @css =~ "--color-highlight: var(--lu-highlight);"
    assert @css =~ "--color-highlight-ink: var(--lu-highlight-ink);"
    assert @css =~ "--color-tip: var(--lu-tip);"
    assert @css =~ "--color-tip-glass: var(--lu-tip-glass);"

    # bg-app is a background, not a color: no --color-app (bg-app would be a color utility otherwise)
    refute @css =~ "--color-app:"
  end

  test "classic palette keeps the pre-Aurora values (teal brand, opaque focus, warm neutrals, button shadow)" do
    assert resolve(:classic, :light, "accent-600") == hex_rgb("0b8572")
    assert resolve(:classic, :dark, "accent-600") == hex_rgb("4fc0ab")
    assert resolve(:classic, :light, "pos") == hex_rgb("11773e")
    assert elem(resolve(:classic, :light, "ink"), 0) in 19..21
    assert decls(rules().classic_light)["shadow-btn"] =~ "0 6px 14px rgba(20,21,20,0.22)"
    assert decls(rules().classic_dark)["shadow-btn"] =~ "0 6px 14px rgba(0,0,0,0.5)"
  end

  test "the placeholder is the muted token (text, 4.5:1) at full opacity (no alpha that lowers the contrast)" do
    assert @css =~
             "input::placeholder, textarea::placeholder { color: var(--lu-muted); opacity: 1; }"

    refute @css =~ "placeholder { color: var(--lu-subtle)"
  end

  # -- contrast AA of the Aurora default (muted, subtle, focus-ring, counters) -----------------

  # the gradient of bg-app (light) is made of these stops over the shell: the ring has to read on all of them
  @app_stops ["efe3f6", "e3f3ec", "e8f6e3", "f6e8ef"]

  defp measured(set, th, name, bgs),
    do: for(bg <- bgs, do: ratio(token(set, th, name), token(set, th, bg)))

  test "Aurora: muted (text and placeholder) reaches 4.5:1 on page, panel, tray, sunken and shell" do
    for th <- [:light, :dark],
        r <- measured(:ledger, th, "muted", ~w(bg-page bg-panel bg-tray bg-sunken bg-shell)) do
      assert r >= 4.5, "#{th} muted: #{Float.round(r, 2)}"
    end

    # and the placeholder is exactly that token: same resolved colour
    assert resolve(:ledger, :light, "muted") == hex_rgb("716c76")
    assert resolve(:ledger, :dark, "muted") == hex_rgb("928c96")
  end

  test "Aurora: subtle is for what is not text: 3:1 on page, panel, tray and sunken" do
    for th <- [:light, :dark],
        r <- measured(:ledger, th, "subtle", ~w(bg-page bg-panel bg-tray bg-sunken)) do
      assert r >= 3.0, "#{th} subtle: #{Float.round(r, 2)}"
    end
  end

  # Panelo (the default): muted is text (4.5:1 on the panel and the page, where the text sits); subtle is an icon/placeholder hint.
  # The board's muted (#737373) is 4.35:1 on the tray (#f5f5f5) and the shell (#f1f2f3): kept as in the board.
  # OWNER DECISION (Phase 9 v2): light subtle is #a3a3a3 exactly as in the board (2.4:1 to 2.5:1: the 3:1 rule is NOT met in light);
  # dark subtle #6f6f70 is kept. Recorded in MIGRATION.md ("Panelo vira o padrão"); no other value is invented.
  test "Panelo (default): muted 4.5:1 on page and panel; subtle is the owner's #a3a3a3 / #6f6f70 (3:1 only measured in dark)" do
    for {th, hex} <- [light: "a3a3a3", dark: "6f6f70"] do
      {r, g, b} = hex_rgb(hex)
      assert token(:default, th, "subtle") == [r / 255, g / 255, b / 255]
    end

    for th <- [:light, :dark] do
      for bg <- ~w(bg-page bg-panel) do
        m = ratio(token(:default, th, "muted"), token(:default, th, bg))
        assert m >= 4.5, "#{th} muted on #{bg}: #{Float.round(m, 2)}"
      end

      for bg <- ~w(bg-page bg-panel bg-tray bg-sunken) do
        s = ratio(token(:default, th, "subtle"), token(:default, th, bg))
        # light: the owner's exception (floor of what #a3a3a3 gives on #f5f5f5); dark keeps 3:1
        floor = if th == :light, do: 2.2, else: 3.0
        assert s >= floor, "#{th} subtle on #{bg}: #{Float.round(s, 2)}"
      end
    end
  end

  test "focus-ring: 3:1 on panel and on bg-app (shell and the stops of the light gradient), in the three palettes" do
    for set <- [:default, :ledger, :classic, :crepusculo], th <- [:light, :dark] do
      for r <- measured(set, th, "focus-ring", ~w(bg-panel bg-shell bg-page)) do
        assert r >= 3.0, "#{set} #{th} focus-ring: #{Float.round(r, 2)}"
      end
    end

    for stop <- @app_stops do
      {r, g, b} = hex_rgb(stop)

      assert ratio(token(:ledger, :light, "focus-ring"), [r / 255, g / 255, b / 255]) >= 3.0,
             stop
    end
  end

  test "neg-count and on-neg-count (bell and alert counters) reach 4.5:1 in the three palettes" do
    for set <- [:default, :ledger, :classic, :crepusculo], th <- [:light, :dark] do
      r = ratio(token(set, th, "on-neg-count"), token(set, th, "neg-count"))
      assert r >= 4.5, "#{set} #{th} on-neg-count on neg-count: #{Float.round(r, 2)}"
    end
  end

  test "the base layer draws a solid 2px focus-ring outline on :focus-visible (links, chips and the like)" do
    [_, base] = Regex.run(~r/@layer base \{(.*?)\n\}\n/s, @css)

    assert base =~
             ":focus-visible { outline: 2px solid var(--lu-focus-ring); outline-offset: 2px; }"
  end

  test "the focus shadows of the kit: ring with a gap in the panel colour + halo, field ring + halo, inset ring" do
    assert @css =~
             "--shadow-focus-control: 0 0 0 2px var(--lu-bg-panel), 0 0 0 4px var(--lu-focus-ring);"

    assert @css =~
             "--shadow-focus-field: 0 0 0 1px var(--lu-focus-ring), 0 0 0 5px var(--lu-focus);"

    assert @css =~ "--shadow-focus-inset: inset 0 0 0 2px var(--lu-focus-ring);"
  end

  # -- midone palette (data-palette="midone") and data-accent ----------------------------------

  @new_color_tokens ~w(on-shell bg-popover warn-2 neutral on-neutral)

  test "dark: the nearest data-theme wins in nested themes" do
    dark = "[data-theme=dark], [data-theme=dark] *"
    light = "[data-theme=dark] [data-theme=light], [data-theme=dark] [data-theme=light] *"

    back =
      "[data-theme=dark] [data-theme=light] [data-theme=dark], [data-theme=dark] [data-theme=light] [data-theme=dark] *"

    back2 =
      "[data-theme=dark] [data-theme=light] [data-theme=dark] [data-theme=light], [data-theme=dark] [data-theme=light] [data-theme=dark] [data-theme=light] *"

    assert @css =~
             "@custom-variant dark (&:where(#{dark}):not(:where(#{light}):not(:where(#{back}):not(:where(#{back2})))));"
  end

  test "midone: variant, new tokens and utilities exist" do
    assert @css =~
             "@custom-variant midone (&:where([data-palette=midone], [data-palette=midone] *));"

    for {util, var} <- [
          {"on-shell", "on-shell"},
          {"popover", "bg-popover"},
          {"warn-2", "warn-2"},
          {"neutral", "neutral"},
          {"on-neutral", "on-neutral"}
        ] do
      assert @css =~ "--color-#{util}: var(--lu-#{var});"
    end

    assert @css =~ "--shadow-pressed: var(--lu-shadow-pressed);"
    assert @css =~ "--shadow-raised: var(--lu-shadow-raised);"
    assert @css =~ "--font-system: var(--lu-font-system);"

    assert @css =~
             "--lu-font-system:system-ui, -apple-system, BlinkMacSystemFont, Roboto, Helvetica, Arial, sans-serif;"

    # the default font stays Inter
    assert @css =~ "--font-sans: var(--lu-font-sans);"
    assert @css =~ ~s|--lu-font-sans:"Inter", ui-sans-serif, system-ui, sans-serif;|
  end

  test "the new tokens exist in every palette (equivalent neutral value outside midone)" do
    for set <- [:light, :dark, :classic_light, :classic_dark, :crepusculo_light, :crepusculo_dark],
        n <- @new_color_tokens do
      assert Map.has_key?(decls(Map.fetch!(rules(), set)), n), "#{set} lacks #{n}"
    end

    for set <- [:classic_light, :classic_dark, :crepusculo_light, :crepusculo_dark] do
      d = decls(Map.fetch!(rules(), set))

      assert {d["on-shell"], d["bg-popover"], d["warn-2"], d["neutral"], d["on-neutral"]} ==
               {"var(--lu-ink)", "var(--lu-bg-panel)", "var(--lu-warn)", "var(--lu-ink)",
                "var(--lu-on-inverse)"}
    end

    for set <- [:light, :dark] do
      assert Map.fetch!(decls(Map.fetch!(rules(), set)), "shadow-pressed") == "0 0 #0000"
    end
  end

  test "midone: the values of the board's table, light and dark" do
    l = decls(rules().midone_light)
    d = decls(rules().midone_dark)

    assert {l["bg-page"], d["bg-page"]} == {"#f8fafc", "#11151b"}
    assert {l["bg-panel"], d["bg-panel"]} == {"#ffffff", "#181c24"}
    assert {l["bg-popover"], d["bg-popover"]} == {"#ffffff", "#1d222c"}
    assert {l["bg-shell"], d["bg-shell"]} == {"var(--lu-accent-600)", "#0c0f15"}
    assert {l["ink"], d["ink"]} == {"oklch(.372 .044 257.287)", "#e2e8f0"}
    assert {l["on-shell"], d["on-shell"]} == {"rgba(255,255,255,.92)", "var(--lu-ink)"}

    assert {l["line"], l["line-strong"]} ==
             {"color-mix(in oklab,var(--lu-ink) 12%,transparent)",
              "color-mix(in oklab,var(--lu-ink) 18%,transparent)"}

    assert l["bg-tray"] == "color-mix(in oklab,var(--lu-ink) 8%,transparent)"
    assert l["bg-hover"] == "color-mix(in oklab,var(--lu-ink) 5%,transparent)"

    # AA: the template's 65% gives 3.7:1 on slate-50; 76% reaches 4.5:1 on page, panel, tray and selected
    assert l["muted"] == "color-mix(in oklab,var(--lu-ink) 76%,transparent)"
    assert d["muted"] == "color-mix(in oklab,var(--lu-ink) 65%,transparent)"

    assert {l["pos"], l["neg"], l["warn"], l["warn-2"]} ==
             {"oklch(.54 .12 160)", "oklch(.55 .18 25)", "oklch(.58 .15 48)", "oklch(.6 .12 75)"}

    assert {d["pos"], d["neg"], d["warn"], d["warn-2"]} ==
             {"oklch(.68 .12 160)", "oklch(.66 .16 25)", "oklch(.7 .14 50)", "oklch(.78 .12 80)"}

    assert {l["neutral"], d["neutral"]} == {"oklch(.48 .03 262)", "#acb7c9"}

    # accent = primary (blue-900 / #4874f6) and the scale 50..900 follows it
    assert {l["accent"], d["accent"]} == {"var(--lu-accent-600)", "var(--lu-accent-600)"}
    assert {l["accent-600"], d["accent-600"]} == {"oklch(.379 .146 265.522)", "#4874f6"}

    for st <- ~w(50 100 200 300 400 500 700 800 900) do
      assert l["accent-#{st}"] =~ "color-mix(in oklab,var(--lu-accent-600)"
      assert d["accent-#{st}"] =~ "color-mix(in oklab,var(--lu-accent-600)"
    end

    assert Map.fetch!(decls(rules().midone_light_inputs), "color-accent") ==
             "oklch(.379 .146 265.522)"

    assert Map.fetch!(decls(rules().midone_dark_inputs), "color-accent") == "#4874f6"
  end

  test "midone: shadows (control/box/popup, raised, pressed) and radii 7/10/15 under the palette only" do
    l = decls(rules().midone_light)
    d = decls(rules().midone_dark)

    assert l["shadow-sm"] == "0 1px 2px 0 rgba(0,0,0,.05)"
    assert l["shadow-md"] == "0 1px 2px 0 rgba(0,0,0,.03),0 4px 12px -2px rgba(0,0,0,.05)"
    assert l["shadow-lg"] == "0 4px 8px -4px rgba(0,0,0,.06),0 16px 32px -8px rgba(0,0,0,.16)"

    assert l["shadow-raised"] =~
             "inset 0 1px 0 rgba(255,255,255,.18),inset 0 0 0 1px rgba(0,0,0,.16)"

    assert l["shadow-pressed"] ==
             "inset 0 1px 2px rgba(0,0,0,.22),inset 0 0 0 1px rgba(0,0,0,.16)"

    assert d["shadow-raised"] =~ "inset 0 -1px 0 rgba(0,0,0,.14)"
    assert d["shadow-pressed"] == "inset 0 1px 2px rgba(0,0,0,.22),0 0 0 1px rgba(0,0,0,.1)"

    for {r, px} <- [{"radius-sm", "7px"}, {"radius-md", "10px"}, {"radius-lg", "15px"}] do
      assert l[r] == px and d[r] == px
      # utilities read the variable (the palette overrides it); the default stays in :root
      assert @css =~ "--#{r}: var(--lu-#{r});"
    end

    # the default (Panelo) radii stay in :root; midone has no xl of its own: it keeps Aurora's 20px
    assert @css =~
             "--lu-radius-xs:6px;--lu-radius-sm:8px;--lu-radius-md:10px;--lu-radius-lg:14px;--lu-radius-xl:18px;"

    assert l["radius-xl"] == "20px" and d["radius-xl"] == "20px"
  end

  test "data-accent: midnight, sky, cyan, indigo and graphite only change the accent under midone" do
    for a <- ~w(midnight sky cyan indigo graphite) do
      light = ~s([data-palette="midone"][data-accent="#{a}"]{--color-accent:)
      dark = ~s([data-theme="dark"][data-palette="midone"][data-accent="#{a}"], )
      assert @css =~ light, "light #{a}"
      assert @css =~ dark, "dark #{a}"
    end

    # the rules come after the palettes (same specificity in the light case)
    {i_palette, _} = :binary.match(@css, ~s([data-theme=dark][data-palette="midone"], ))
    {i_accent, _} = :binary.match(@css, ~s([data-palette="midone"][data-accent="midnight"]{))
    assert i_accent > i_palette

    # graphite flips the text on the accent (gray-50 on gray-900, gray-900 on gray-200)
    assert @css =~
             ~s|[data-palette="midone"][data-accent="graphite"]{--color-accent:oklch(.21 .034 264.665);--lu-accent-600:var(--color-accent);--color-accent-foreground:oklch(.985 .002 247.839);|

    # no data-accent rule outside the midone palette
    refute @css =~ ~r/(^|\n)\[data-accent/
  end
end
