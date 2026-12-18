defmodule LedgerUI.PaneloTokensTest do
  # Panelo (Phase 9) is the default palette: the values of the board "Direção Panelo" (page 20) in `:root` / `[data-theme=dark]`,
  # the 8 tones, the radii 6/8/10/14/18 and the palettes that came before it still selectable by `data-palette`.
  use ExUnit.Case, async: true

  @root Path.expand("../..", __DIR__)
  @css File.read!(Path.join(@root, "assets/css/ledger_ui.css"))
  @tokens Jason.decode!(File.read!(Path.join(@root, "scripts/tw/tokens.json")))
  @tones ~w(blue green yellow orange violet cyan red gray)

  # `--lu-x:v;` of the first line that starts with `prefix` (the base block of the light or dark theme)
  defp block(prefix) do
    line = @css |> String.split("\n") |> Enum.find(&String.starts_with?(&1, prefix))
    for [_, k, v] <- Regex.scan(~r/--lu-([a-z0-9-]+):([^;]+);/, line), into: %{}, do: {k, v}
  end

  defp light, do: block(~s(:root, [data-theme="light"]{--lu-bg-page))
  defp dark, do: block(~s([data-theme="dark"]{--lu-bg-page))

  defp token(name) do
    t = Enum.find(@tokens["color"]["tokens"], &(&1["name"] == name))
    {t["value"]["light"], t["value"]["dark"]}
  end

  test "surfaces, lines and text: the board's table, light and dark" do
    for {name, l, d} <- [
          {"bg-shell", "#f1f2f3", "#151618"},
          {"bg-page", "#f9fafb", "#101113"},
          {"line-card", "#e5e5e5", "rgba(255,255,255,.08)"},
          {"bg-panel", "#ffffff", "#161718"},
          {"bg-tray", "#f5f5f5", "#1d1e20"},
          {"bg-selected", "#f0f0f1", "#262729"},
          {"bg-hover", "#f4f4f5", "#1f2022"},
          {"line", "#ececec", "#27282a"},
          {"line-strong", "#e5e5e5", "#313234"},
          {"ink", "#0a0a0a", "#fafafa"},
          {"ink-2", "#3b3b3b", "#d4d4d4"},
          {"muted", "#737373", "#a1a1a1"},
          {"pos", "#1d7d3e", "#62d286"},
          {"neg", "#c4001a", "#ff6568"},
          {"warn", "#986600", "#f3b94c"},
          {"info", "#006eaf", "#71c1f7"},
          {"subtle", "#a3a3a3", "#6f6f70"},
          {"bg-sunken", "#f5f5f5", "#222325"},
          {"violet", "#4711bb", "#d4c7ff"},
          {"violet-soft", "#f5eeff", "#241d36"},
          {"pos-soft", "#ddf9e4", "#13291e"},
          {"neg-soft", "#fde7e9", "#2f1a1c"},
          {"warn-soft", "#fff3cc", "#2d2615"},
          {"info-soft", "#daf4fc", "#152633"},
          {"chart-grid", "#ececec", "#242526"},
          {"chart-ghost", "#c4c4c4", "#4a4b4d"},
          {"chart-1", "#3b5bd4", "#6c90ff"},
          {"chart-2", "#00a1a3", "#4fcdce"},
          {"chart-3", "#7e30ab", "#b270df"},
          {"chart-4", "#c88600", "#f9b64f"},
          {"chart-5", "#d7314b", "#fa6773"}
        ] do
      assert token(name) == {l, d}, name
      assert light()[name] == l, "light #{name}"
      assert dark()[name] == d, "dark #{name}"
    end
  end

  test "accent-500 is the blue of the board and the focus ring is the accent-500" do
    assert token("teal-500") == {"#4062e0", "#7498ff"}
    assert light()["accent-500"] == "#4062e0" and dark()["accent-500"] == "#7498ff"
    assert light()["focus-ring"] == "var(--lu-accent-500)"
    assert dark()["focus-ring"] == "var(--lu-accent-500)"

    # the theme input IS the 500 step: --color-accent = accent-500
    assert @css =~ "--color-accent: #4062e0;"
    assert @css =~ "--color-accent: #7498ff;"
    assert @css =~ "--lu-accent-500:var(--color-accent);"
  end

  test "the accent scale 50..900 is the board's, light and dark (hex in tokens.json)" do
    light = ~w(#e5eeff #d6e5ff #b9d0ff #8fb0f8 #6189ee #4062e0 #3451c4 #2a42a3 #22357f #183c81)
    dark = ~w(#1a2238 #1f2c4e #27396a #34519a #5278d6 #7498ff #8fadff #adc3ff #c8d7ff #e1e9ff)

    for {step, l, d} <- Enum.zip([~w(50 100 200 300 400 500 600 700 800 900), light, dark]) do
      assert token("teal-#{step}") == {l, d}, step
    end

    assert light()["focus"] == "rgba(64,98,224,.18)"
    assert dark()["focus"] == "rgba(116,152,255,.22)"
  end

  test "shadow-popover is the board's; the surfaces carry no shadow" do
    assert light()["shadow-popover"] == "0 0 0 1px rgba(0,0,0,.04),0 8px 24px rgba(0,0,0,.10)"

    assert dark()["shadow-popover"] ==
             "0 0 0 1px rgba(255,255,255,.08),0 12px 32px rgba(0,0,0,.5)"

    assert light()["shadow-xs"] == "0 1px 2px rgba(0,0,0,.05)"
    for n <- ~w(shadow-sm shadow-btn shadow-raised), do: assert(light()[n] == "0 0 #0000", n)
  end

  test "highlight points to the accent in Panelo; the yellow stays in the palettes that had it" do
    assert light()["highlight"] == "var(--lu-accent)" and
             dark()["highlight"] == "var(--lu-accent)"

    assert light()["highlight-ink"] == "var(--lu-on-accent)"

    for id <- ~w(ledger crepusculo classic midone) do
      pal = Enum.find(@tokens["color"]["palettes"], &(&1["id"] == id))
      assert pal["overrides"]["highlight"]["light"] == "#f7d53f", id
    end
  end

  test "bg-app is flat and the glass tokens point to flat surfaces" do
    for t <- [light(), dark()] do
      assert t["bg-app"] == "var(--lu-bg-shell)"
      refute t["bg-app"] =~ "gradient"
      assert t["glass"] == "var(--lu-bg-panel)"
      assert t["tip-glass"] == "var(--lu-tip)"
    end

    assert light()["tip"] == "#0a0a0a" and dark()["tip"] == "#262729"
  end

  test "radii: xs 6, sm 8, md 10, lg 14, xl 18 (the utilities read the variables)" do
    for k <- ~w(xs sm md lg xl 2xl) do
      assert @css =~ "--radius-#{k}: var(--lu-radius-#{k});"
    end

    assert @css =~
             "--lu-radius-xs:6px;--lu-radius-sm:8px;--lu-radius-md:10px;--lu-radius-lg:14px;--lu-radius-xl:18px;--lu-radius-2xl:24px;"
  end

  test "the 8 tones: bg, bd, fg and solid, light hex and dark with the solid at 14% / 28% (oklab)" do
    values = %{
      "blue" => ~w(#e5eeff #d6e5ff #183c81 #407ff2),
      "green" => ~w(#ddf9e4 #c7f4d3 #065a39 #11c27b),
      "yellow" => ~w(#fff3cc #ffebad #705500 #e0a800),
      "orange" => ~w(#feeee1 #fee0c8 #753501 #fd9039),
      "violet" => ~w(#f5eeff #e8ddfe #4711bb #a37bfa),
      "cyan" => ~w(#daf4fc #c3edf9 #095a70 #05a0c6),
      "red" => ~w(#fde7e9 #fbd0d4 #8a1020 #e40014),
      "gray" => ~w(#f0f0f1 #e5e5e5 #3b3b3b #a3a3a3)
    }

    assert Map.keys(values) |> Enum.sort() == Enum.sort(@tones)

    for {t, [bg, bd, fg, solid]} <- values do
      assert {light()["tone-#{t}-bg"], light()["tone-#{t}-bd"]} == {bg, bd}
      assert {light()["tone-#{t}-fg"], light()["tone-#{t}-solid"]} == {fg, solid}

      assert dark()["tone-#{t}-bg"] ==
               "color-mix(in oklab,var(--lu-bg-panel),var(--lu-tone-#{t}-solid) 14%)"

      assert dark()["tone-#{t}-bd"] ==
               "color-mix(in oklab,var(--lu-bg-panel),var(--lu-tone-#{t}-solid) 28%)"

      for part <- ~w(bg bd fg solid) do
        assert @css =~ "--color-tone-#{t}-#{part}: var(--lu-tone-#{t}-#{part});"
      end
    end

    # dark: readable light text and the board's solids
    assert dark()["tone-blue-fg"] == "#adcbff" and dark()["tone-red-solid"] == "#ff6568"
    assert dark()["tone-gray-solid"] == "#6f6f70"
  end

  test "the tones are global: no palette redefines them" do
    for line <- String.split(@css, "\n"),
        String.contains?(line, "[data-palette="),
        not String.starts_with?(line, "[data-palette=\"midone\"][data-accent") do
      refute line =~ "--lu-tone-", String.slice(line, 0, 60)
    end
  end

  test "the palettes before Panelo stay selectable by data-palette: ledger (Aurora), classic, crepusculo, midone" do
    ids = Enum.map(@tokens["color"]["palettes"], & &1["id"])
    assert ids == ~w(panelo ledger crepusculo classic midone)

    for id <- ~w(ledger classic crepusculo midone) do
      assert @css =~ ~s([data-palette="#{id}"], [data-theme="light"][data-palette="#{id}"])
      assert @css =~ ~s([data-theme="dark"][data-palette="#{id}"])
    end

    # Aurora: the values the default had before Phase 9
    assert @css =~ ~s([data-palette="ledger"], [data-theme="light"][data-palette="ledger"])
    ledger = Enum.find(@tokens["color"]["palettes"], &(&1["id"] == "ledger"))
    assert ledger["overrides"]["bg-shell"] == %{"light" => "#f4f1f5", "dark" => "#0d0c0e"}
    assert ledger["overrides"]["teal-600"] == %{"light" => "#0b8a63", "dark" => "#5fe3b8"}
    assert ledger["overrides"]["radius-md"] == %{"light" => "12px", "dark" => "12px"}
  end

  test "fonts: Inter (sans) and Geist Mono (mono)" do
    assert @css =~ ~s|--lu-font-sans:"Inter", ui-sans-serif, system-ui, sans-serif;|
    assert @css =~ ~s|--lu-font-mono:"Geist Mono", ui-monospace|
  end
end
