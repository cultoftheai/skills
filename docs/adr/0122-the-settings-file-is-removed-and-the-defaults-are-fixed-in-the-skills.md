# 122. The settings file is removed and the defaults are fixed in the skills

## Status

Accepted. Supersedes ADRs 80, 83, 84, 86 and 92 (the delivery path keys), ADRs 103, 104 and 112 (the autonomy keys and `autonomy.full_repos`), ADR 105 where it reads the level from the settings and guards `full` with `full_repos`, and ADRs 114, 115 and 116 (the setup playbooks, the helper-file briefs and the second setup run). Amends ADR 117: `retro` reads no settings file. Amends ADRs 119 and 120: the direct delivery path and `specs.build_after` are gone, so a spec always goes on a Spec PR, and a later run builds once the spec review passes.

## Context

Each `sdlc` skill read `.sdlc/settings.json` and stopped with `Run /setup first.` without it. Most keys had one value that every repository used. The other values added branches to the skills that nobody ran or tested: direct spec delivery, hand-written specs, a review subset, Jira and Linear. `setup` asked about each key and drafted each helper file, which made the first run long.

## Decision

- Remove `.sdlc/settings.json`. No skill reads a settings file.
- Fix each value in the skill text where it is used: the paths under `.sdlc/`, the guides `CONTRIBUTING.md`, `REVIEWING.md` and `TESTING.md` at the repo root, the templates in `.sdlc/templates/` with the skill's own template as the fallback, a Spec PR for each spec, both reviews, `:robot:` as the prefix, 2 rounds and the docs before the merge.
- Read the default branch from `gh repo view` once at load.
- Support GitHub issues only. Drop Jira and Linear.
- `setup` checks whether `.sdlc/` exists, asks one yes or no for each missing file (`SDLC.md`, the three guides, the templates as one item), and creates the `.sdlc` folders without asking. It sums up what it created, then offers to fill the guides from a scan of the repository. It asks only what the scan does not answer and writes each guide after a yes. It never overwrites a file without a yes.
- `SDLC.md` at the repo root documents the default flow. No skill reads it.
- `/misc:autonomous` asks the level on each run, unless `--level` gives it. With no person it uses `step`. `autonomy.full_repos` and its guard are gone. `full` keeps its warning.

## Rejected alternatives

- Keep the settings file with fewer keys. Each skill still needs the load step, the stop without it and `setup` to write it.
- Keep Jira and Linear behind a reference file. Nobody tested them, and each one kept a branch in every skill.
- Keep `autonomy.full_repos`. It is the one key left that would need the settings file. The person who starts the run picks `full` and sees the warning.

## Consequences

- A team that works another way changes the skills, and notes the change in `SDLC.md`.
- A repository with `.sdlc/settings.json` can delete it. The skills ignore it.
- The skills run without `setup`. A missing guide or template is said in the report.
- `full` can run in any repository where a person starts it.
