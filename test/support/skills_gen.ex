defmodule LedgerUI.SkillsGen do
  @moduledoc false
  # Builds the committed Claude skills for working IN this repo (`.claude/skills/ledger-ui*`) and
  # the skills table of the README. Used by `scripts/gen_skills.exs` and `test/ledger_ui/skills_gen_test.exs`.

  alias LedgerUI.{Docs, Skill}

  @root Path.expand("../..", __DIR__)
  @skills ".claude/skills"
  @command "mix run scripts/gen_skills.exs"
  @start "<!-- skills:start -->"
  @stop "<!-- skills:end -->"

  def command, do: @command
  def root, do: @root

  @doc "Every generated file as `{relative_path, contents}`, sorted by path."
  def files do
    components = Docs.components()

    [
      {"#{@skills}/ledger-ui/SKILL.md", index(components)}
      | Enum.map(components, &{"#{@skills}/#{dir(&1)}/SKILL.md", component(&1)})
    ]
    |> Enum.sort()
  end

  def dir(%{key: key}), do: "ledger-ui-" <> String.replace(key, "_", "-")

  @doc "Problems found between the files on disk, the README and what the generator produces."
  def check do
    expected = Map.new(files())

    present =
      for dir <- Path.wildcard(Path.join([@root, @skills, "ledger-ui*"])),
          File.dir?(dir),
          file <- Path.wildcard(Path.join(dir, "**/*"), match_dot: true),
          File.regular?(file),
          do: Path.relative_to(file, @root)

    missing = for {p, _} <- expected, not File.regular?(Path.join(@root, p)), do: "missing: #{p}"

    stale =
      for {p, c} <- expected,
          File.regular?(Path.join(@root, p)),
          File.read!(Path.join(@root, p)) != c,
          do: "stale: #{p}"

    orphaned = for p <- present, not is_map_key(expected, p), do: "orphaned: #{p}"
    readme = if readme_stale?(), do: ["stale: README.md (skills table)"], else: []
    Enum.sort(missing ++ stale ++ orphaned) ++ readme
  end

  @doc "Writes the skills, removes orphaned `ledger-ui*` files and folders, and rewrites the README table."
  def write! do
    files = files()
    expected = MapSet.new(files, &elem(&1, 0))

    for dir <- Path.wildcard(Path.join([@root, @skills, "ledger-ui*"])), File.dir?(dir) do
      for file <- Path.wildcard(Path.join(dir, "**/*"), match_dot: true), File.regular?(file) do
        unless Path.relative_to(file, @root) in expected, do: File.rm!(file)
      end

      if Path.wildcard(Path.join(dir, "**/*"), match_dot: true) |> Enum.filter(&File.regular?/1) ==
           [],
         do: File.rm_rf!(dir)
    end

    for {path, contents} <- files do
      file = Path.join(@root, path)
      File.mkdir_p!(Path.dirname(file))
      File.write!(file, contents)
    end

    File.write!(readme_path(), put_table(File.read!(readme_path())))
    files
  end

  # README

  defp readme_path, do: Path.join(@root, "README.md")

  defp readme_stale?, do: File.read!(readme_path()) != put_table(File.read!(readme_path()))

  defp put_table(readme) do
    case Regex.run(~r/#{Regex.escape(@start)}.*?#{Regex.escape(@stop)}/s, readme) do
      [block] ->
        String.replace(readme, block, "#{@start}\n#{readme_table()}\n#{@stop}", global: false)

      nil ->
        raise "README.md has no #{@start} ... #{@stop} markers: add them where the skills table goes, then run `#{@command}`"
    end
  end

  @doc "The Markdown table of the per-component skills (Portuguese), one row per component."
  def readme_table do
    rows =
      for c <- Docs.components() do
        names = Enum.map_join(c.functions, ", ", &"`#{&1.name}`")
        "| `/#{dir(c)}` | #{names} | #{cell(first_sentence(c.summary))} |"
      end

    Enum.join(
      ["| Skill | Componentes | Para quê (da documentação, em inglês) |", "|---|---|---|" | rows],
      "\n"
    )
  end

  defp first_sentence(text) do
    case Regex.run(~r/^.*?[.!?](?=\s|$)/s, text) do
      [sentence] -> sentence
      nil -> text
    end
  end

  defp cell(text), do: text |> String.replace("\n", " ") |> String.replace("|", "\\|")

  # Facts about one component

  defp source(module) do
    module.module_info(:compile)[:source] |> to_string() |> Path.relative_to(@root)
  end

  defp hooks(module) do
    code = File.read!(Path.join(@root, source(module)))

    names =
      for [_, name] <- Regex.scan(~r/"LedgerUI\.([A-Z]\w*)"/, code), uniq: true, do: name

    core = File.read!(Path.join(@root, "priv/static/ledger_ui_core.esm.js"))

    for {base, camel} <- hook_files(), camel in names do
      %{
        name: "LedgerUI." <> camel,
        file: "priv/static/ledger_ui/hooks/#{base}.js",
        base: base,
        camel: camel,
        core: String.contains?(core, ~s|hooks/#{base}.js"|)
      }
    end
    |> Enum.sort_by(& &1.file)
  end

  defp hook_files do
    for file <- Path.wildcard(Path.join(@root, "priv/static/ledger_ui/hooks/*.js")) do
      base = Path.basename(file, ".js")
      {base, base |> String.split(["_", "-"], trim: true) |> Enum.map_join(&String.capitalize/1)}
    end
  end

  defp tests(%{key: key, module: module}) do
    short = module |> Module.split() |> List.last()
    re = ~r/\bComponents\.#{short}\b/

    for file <- Path.wildcard(Path.join(@root, "test/**/*_test.exs")),
        Path.basename(file) == "#{key}_test.exs" or Regex.match?(re, File.read!(file)),
        do: Path.relative_to(file, @root)
  end

  defp i18n(module) do
    if File.read!(Path.join(@root, source(module))) =~ "I18n" do
      for f <- ~w(lib/ledger_ui/i18n/en.ex lib/ledger_ui/i18n/pt_br.ex),
          File.exists?(Path.join(@root, f)),
          do: f
    else
      []
    end
  end

  defp component(c) do
    src = source(c.module)
    hooks = hooks(c.module)
    tests = tests(c)
    i18n = i18n(c.module)
    tags = Enum.map_join(c.functions, ", ", &"`<.#{&1.name}>`")
    {_, reference} = Skill.reference(c)
    reference = reference |> String.replace(~r/\A# .*\n\n/, "") |> String.trim()

    """
    ---
    name: #{dir(c)}
    description: >-
      Working on the Ledger UI component #{c.key} (#{Enum.map_join(c.functions, ", ", & &1.name)}) in the ledger_ui repo: #{first_sentence(c.summary)}
    disable-model-invocation: true
    ---

    # #{inspect(c.module)}

    Components: #{tags}. Source: `#{src}`.

    ## How it works

    #{c.summary}

    - Source: `#{src}`
    #{hooks_how(hooks)}

    ## Install

    - Theme: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` in the app CSS.
    - Components: `use LedgerUI` imports them (or `import #{inspect(c.module)}`).
    #{install_hooks(hooks)}

    ## Use

    #{reference}

    ## Implement / change

    - Source: `#{src}`
    #{tests_section(tests, c.key)}
    #{hooks_files(hooks)}
    #{i18n_section(i18n)}

    Steps (details in `CONVENTIONS.md`):

    1. Edit only this module, its tests and its hook files; keep `attr`/`slot` declarations (names, defaults, `values:`) as the API.
    2. Tailwind v4 utilities only, no `lu-*` classes; derive classes with a private function called from the template (`cx/1`).
    3. Visible text, `aria-label` and placeholders come from `LedgerUI.I18n` keys in both locale files, never literals.
    4. A hook is `priv/static/ledger_ui/hooks/<name>.js` used as `phx-hook="LedgerUI.<Name>"` with a stable `id`; run `elixir scripts/gen_hooks_index.exs` after adding one.
    5. Run `mix compile --warnings-as-errors && mix format --check-formatted && mix test`, then `#{@command}` to refresh the skills.
    """
    |> tidy()
  end

  defp tidy(text),
    do: text |> String.replace(~r/\n{3,}/, "\n\n") |> String.trim_trailing() |> Kernel.<>("\n")

  defp hooks_how([]), do: "- Hooks: none (JS commands only)."
  defp hooks_how(hooks), do: "- Hooks: " <> Enum.map_join(hooks, ", ", &"`#{&1.name}`")

  defp install_hooks([]), do: "- Hooks: none, nothing to import in JS."

  defp install_hooks(hooks) do
    Enum.map_join(hooks, "\n", fn
      %{core: true, name: n} ->
        ~s|- Hook `#{n}` is in the core bundle: `import {Hooks, DOM} from "ledger_ui/core"` (or `"ledger_ui"`) and spread `Hooks` into the `LiveSocket` `hooks`.|

      %{core: false} = h ->
        ~s|- Hook `#{h.name}` is heavy, not in `"ledger_ui/core"`: `import #{h.camel} from "ledger_ui/hooks/#{h.base}"` and register `"#{h.name}": #{h.camel}` next to `Hooks` (the full `"ledger_ui"` entry includes it).|
    end)
  end

  defp tests_section([], key),
    do: "- Tests: none yet; add `#{key}_test.exs` in `test/ledger_ui/components/`."

  defp tests_section(tests, _), do: "- Tests:\n" <> Enum.map_join(tests, "\n", &"  - `#{&1}`")

  defp hooks_files([]), do: "- Hook files: none"

  defp hooks_files(hooks),
    do: "- Hook files:\n" <> Enum.map_join(hooks, "\n", &"  - `#{&1.file}`")

  defp i18n_section([]), do: "- i18n files: none, this module has no `LedgerUI.I18n` texts"
  defp i18n_section(files), do: "- i18n files:\n" <> Enum.map_join(files, "\n", &"  - `#{&1}`")

  # Index

  defp index(components) do
    list =
      Enum.map_join(components, "\n", fn c ->
        "- `#{@skills}/#{dir(c)}/SKILL.md`: #{c.key} - #{c.summary}"
      end)

    """
    ---
    name: ledger-ui
    description: >-
      Working in the ledger_ui repo (Phoenix LiveView components, Tailwind v4): install, rules and how to add or change a component. Per-component skills are listed in the body.
    ---

    # Ledger UI (this repo)

    Skills for working IN this repo. Generated by `#{@command}`; do not edit by hand (`test/ledger_ui/skills_gen_test.exs` fails on drift).

    ## Install

    - CSS: `@import "tailwindcss"; @import "../../deps/ledger_ui/assets/css/ledger_ui.css";` (Tailwind v4, theme after Tailwind).
    - Elixir: `use LedgerUI` imports every function component.
    - JS: `import {Hooks as LedgerHooks} from "ledger_ui"` and spread into `LiveSocket` `hooks`; `"ledger_ui/core"` is the lighter entry, heavy hooks are imported one by one (`ledger_ui/hooks/<name>`).

    ## Rules (from `CONVENTIONS.md`, read it fully before touching code)

    - Tailwind v4 utilities only; no component CSS, no `lu-*` classes (only `.lu-enter` and its state classes).
    - `use LedgerUI.Component`; attrs `attr :class, :any, default: nil` and `attr :rest, :global`; `cx/1` joins classes; names, defaults, values and slots follow the component README of the design repo.
    - Function names are unique across modules (all are imported by `use LedgerUI`). Other public functions are `@doc false` and called by full module name.
    - Derived values: a pure function called from `~H` with the assigns; `assign/3` + `settle/3` only when the value feeds several places (and add a `LedgerUI.DiffCase.each_source/3` test).
    - No `Enum` or heavy work inside `~H`; style maps are module attributes; stable ids; `attr ... values:`.
    - Texts are `LedgerUI.I18n` keys in `lib/ledger_ui/i18n/en.ex` and `pt_br.ex`, with `attr :locale, :string, default: nil`.
    - UI state (open, collapsed, tab) lives in the client (`Phoenix.LiveView.JS`, hooks, storage); domain data in assigns or the URL.
    - ARIA is rendered server-side in the HEEx; hooks only update existing attributes; hook config in `data-lu-*`, never `phx-lu-*`.
    - Hooks: `priv/static/ledger_ui/hooks/<name>.js` (`export default {mounted, updated, destroyed}`, no getters), `phx-hook="LedgerUI.<Name>"`, then `elixir scripts/gen_hooks_index.exs`; never edit `priv/static/ledger_ui.esm.js` by hand.
    - Before done: `mix compile --warnings-as-errors && mix format --check-formatted && mix test`.

    ## Create a new component

    1. Add the module to `@modules` in `lib/ledger_ui/components.ex` (and `@api` there for a documented non-component helper).
    2. Create `lib/ledger_ui/components/<name>.ex` (`LedgerUI.Components.<Name>`, `@moduledoc` whose first sentence says what it is).
    3. Create `test/ledger_ui/components/<name>_test.exs`.
    4. If JS is needed, create the hook file and run `elixir scripts/gen_hooks_index.exs`.
    5. Add the i18n keys to both locale files.
    6. Run `#{@command}` to generate the skill and the README skills table.

    ## Component skills

    Component skills are not listed automatically (`disable-model-invocation`): read the file by its path.

    #{list}
    """
    |> tidy()
  end
end
