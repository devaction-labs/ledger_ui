defmodule LedgerUI.SkillsGenTest do
  use ExUnit.Case, async: false

  alias LedgerUI.SkillsGen

  test "committed skills and README table match the generator" do
    case SkillsGen.check() do
      [] ->
        :ok

      problems ->
        flunk("""
        Claude skills out of date:
        #{Enum.map_join(problems, "\n", &"  #{&1}")}

        Run: #{SkillsGen.command()}
        """)
    end
  end

  test "every path named in the skills exists" do
    for {file, contents} <- SkillsGen.files(),
        [_, path] <-
          Regex.scan(~r/`((?:lib|test|priv|scripts)\/[^`\s<]+\.(?:ex|exs|js))`/, contents) do
      assert File.exists?(Path.join(SkillsGen.root(), path)),
             "#{file} names #{path}, which does not exist"
    end
  end
end
