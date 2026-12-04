# 114. Setup runs a playbook for each missing part in one run

## Status

Accepted. Amends ADR 26: the guide offer is now row 3 of the playbook table.

## Context

`setup` had nine steps in one SKILL.md: the settings, the templates and the guides. The guide step was short, so most guides came out generic or stayed TODO-only. In this repository, `CONTRIBUTING.md` and `REVIEWING.md` held only a TODO, yet `produce` and `qa` read them on most runs. `plan-work` and `produce` already name a state and run a playbook for it.

## Decision

`setup` reads the state of the settings, the templates and each helper file. Then it runs the playbooks `configure_settings.md`, `add_templates.md` and `write_file.md` in that order, each one when its row matches. Unlike `produce`, it runs every matching row in the same run. A new optional arg `file` runs only `write_file.md` for one file.

## Rejected alternatives

- Run one playbook in each run, as `produce` does. Setup is a one-time job, and the person would have to run it three or more times to finish.
- Keep one SKILL.md and grow the guide step. The step would pass the size where `references/` files are needed, and it is the one part that differs for each file.

## Consequences

- A first run goes from no settings to drafted helper files in one run.
- A run on a complete setup in the `keep` mode changes nothing and says so.
