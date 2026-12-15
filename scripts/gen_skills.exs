# Regenerates the Claude skills for working in this repo (.claude/skills/ledger-ui*) and the skills table of
# README.md (between <!-- skills:start --> and <!-- skills:end -->).
#
#   mix run scripts/gen_skills.exs
#
# Works in any MIX_ENV. `test/ledger_ui/skills_gen_test.exs` fails with this command when the files are stale.

unless Code.ensure_loaded?(LedgerUI.SkillsGen),
  do: Code.require_file("../test/support/skills_gen.ex", __DIR__)

files = LedgerUI.SkillsGen.write!()
IO.puts("#{length(files)} skill files written (1 index + #{length(files) - 1} components)")
