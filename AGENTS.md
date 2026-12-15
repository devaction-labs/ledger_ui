# AGENTS.md

Ledger UI: an Elixir Hex package of Phoenix LiveView function components styled with Tailwind v4 utilities. The rules for writing components are in `CONVENTIONS.md`: read it fully before touching code. This file only says where things are and what to run.

## Layout

- `lib/ledger_ui/components/<name>.ex`: one module per component; the registry is `@modules` in `lib/ledger_ui/components.ex`.
- `test/ledger_ui/components/<name>_test.exs`: its tests.
- `priv/static/ledger_ui/hooks/<name>.js`: client hooks; `elixir scripts/gen_hooks_index.exs` rebuilds the bundles (never edit `priv/static/ledger_ui*.esm.js`).
- `lib/ledger_ui/i18n/{en,pt_br}.ex`: every visible text.
- `scripts/`: generators (`gen_hooks_index.exs`, `gen_readme_components.exs`, `gen_skills.exs`).
- `README.md` (Portuguese) and `CHANGELOG.md`: update them with the change; the README between `<!-- components:start -->` and `<!-- components:end -->` and between `<!-- skills:start -->` and `<!-- skills:end -->` is generated.

## Commands

```sh
mix deps.get
mix compile --warnings-as-errors && mix format --check-formatted && mix test
npm test                              # JS hooks
mix run scripts/gen_skills.exs        # regenerate the skills and the README skills table
```

## Git flow

Branch from `origin/develop` (`feature/<name>`), open the PR into `develop`. `master` is releases only. Never push to `develop` or `master` directly, never force-push.

## Skills

`.claude/skills/ledger-ui/` (overview) and `.claude/skills/ledger-ui-<component>/` (one per component) describe how each component works, installs, is used and is changed. They are generated from the code: never edit them by hand. `test/ledger_ui/skills_gen_test.exs` fails, naming the command, when one is missing, stale or orphaned.

## Creating a component

1. Add the module to `@modules` in `lib/ledger_ui/components.ex`.
2. Write `lib/ledger_ui/components/<name>.ex` and `test/ledger_ui/components/<name>_test.exs` following `CONVENTIONS.md` (Tailwind utilities, `LedgerUI.I18n` keys in both locales, hook only if JS commands cannot do it).
3. Run `elixir scripts/gen_hooks_index.exs` when you added a hook.
4. Run `mix run scripts/gen_skills.exs` and commit the new `.claude/skills/ledger-ui-<name>/` and the README table.
5. Add a `CHANGELOG.md` entry, then the three checks under Commands.
