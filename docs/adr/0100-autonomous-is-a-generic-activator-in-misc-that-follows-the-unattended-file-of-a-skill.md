# 100. Autonomous is a generic activator in misc that follows the unattended file of a skill

## Status

Accepted. Supersedes ADRs 89, 90, 91 and 92 where they put the loop, the guards and the settings reads in `autonomous`. That content moves to `produce/references/unattended.md` (ADRs 98 and 99). Amends ADRs 30, 33 and 37 where they name `/sdlc:autonomous` or its own `unattended.md`.

## Context

`/sdlc:autonomous` read the insides of `produce` and `verify` through `../` paths, so it could not leave the `sdlc` plugin. `plan-work` could not run unattended at all. Story #310 asks that a team goes from a broad description to tasks ready to pick, and writes the specs of a pasted list of tasks, in one unattended run.

## Decision

Each skill that can run with no person ships `references/unattended.md` in its own folder, with `## Run`, `## Answers`, `## Hard stops`, `## Parallel` and `## Report`. `/misc:autonomous <plugin:skill> <targets> [--until <state>]` finds the folder that the skill loads from, reads that file and follows its `## Run` for each target. Each step runs in a fresh subagent, as before. `autonomous` holds no state name, settings key or `../` path. A skill with no such file gives "`<skill>` has no unattended mode" and the run changes nothing. `skills/sdlc/autonomous/` is deleted, and the links in `.claude/skills` and `.agents/skills` point at `skills/misc/autonomous`.

## Rejected alternatives

- Keep `autonomous` in `sdlc` and add a `plan-work` branch. It would read a third skill through `../` paths, and each new skill would need a change in `autonomous`.
- An `--auto` flag on each skill. ADR 33 removed it, and story #310 keeps it out of scope.
- The loop in each `SKILL.md`. A person at the keyboard would load the unattended rules on every run, and the rules would mix with the interactive flow.

## Consequences

- A skill gets an unattended mode by adding the file. `autonomous` does not change.
- `/sdlc:autonomous <target>` is now `/misc:autonomous sdlc:produce <target>`. The README lists it as renamed.
- The `misc` plugin is needed to run any skill unattended.
- A missing Must arg stops the run and names it. `autonomous` does not ask for it, as the `create-skill` guidelines say for other skills, because no person is there to answer. The old `sdlc/autonomous` did the same.
