# Contributing

## Setup

- Install the plugins as [the README](README.md#install) says.
- Load the skills from the working copy through the links in `.claude/skills/` and `.agents/skills/`. Each link points to `skills/<plugin>/<skill>`.

## Commands

- Run `claude plugin validate skills/sdlc` and `claude plugin validate skills/misc` after each change to a skill or a manifest.
- This repository has no build, no test runner and no CI. Run the other checks in [TESTING.md](TESTING.md).

## Code

- Put each skill in `skills/<plugin>/<skill>/` with a `SKILL.md`, and add `playbooks/`, `references/` and `assets/` only when the skill needs them.
- Put a skill of the delivery workflow in `sdlc`. Put a general skill in `misc`.
- Start a new skill with `/create-skill`. Follow [the skill authoring guidelines](skills/misc/create-skill/references/guidelines.md).
- When you add, move or rename a skill, update its link in both `.claude/skills/` and `.agents/skills/`.
- Keep `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json` of each plugin in step.
- Do not change the `version` of a plugin. The maintainer decides when to bump it.
- When you rename a skill, keep no alias and add a row to the "Renamed skills" table of the README.
- Write in plain English: short sentences, the imperative, one rule on each line.

## Talking to the person

- Make each skill talk to the person the same way. Ask with the interactive question tool when the harness has it. Do not repeat a question in the text before it. Write simple English. Give each question an ID, such as `Q1`. End each answer with the next-step block.
- Keep these rules in one file for each plugin: `skills/sdlc/produce/references/talk.md` and `skills/misc/create-skill/references/talk.md`. Keep the two files the same, because each plugin installs on its own.
- In a skill that asks the person something or reports to the person, read the `talk.md` of its plugin in step 1. End its `## Output` with the next-step block. Do not copy the rules into the skill.
- Keep a run with no person as it is. It asks nothing.

## Tests

- QA each changed skill on a scratch repository, as [TESTING.md](TESTING.md) says.

## Commits and branches

- Name a branch `<issue>-<slug>`, for example `326-rename-verify-to-qa`. Name a fix with no ticket `<slug>`.
- Write the commit subject in the imperative and in sentence case, with no prefix and no issue number. Put the reason and the ADR number in the body.
- Commit the spec, the code, the ADR and the README in separate commits.
- Make each PR one spec, or the implementation of one spec.
- Split a large spec into a stack of PRs only when one PR cannot hold it.
- Merge with a merge commit. Its subject is the PR title and `(#<number>)`.

## Dependencies

- Make a dependency on another skill optional. The skill still runs without it.

## Docs

- Record each decision in `docs/adr/<NNNN>-<slug>.md` with the sections Status, Context, Decision, Rejected alternatives and Consequences.
- Update the README tables in the same PR when a command, a state or a setting changes.
- Do not edit the archived specs in `.sdlc/specs/archived/` or an older ADR. Write a new ADR that names the one it changes.
