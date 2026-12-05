# Agent instructions

## Project

Agent skills for Claude Code and Codex, shipped as two plugins: `sdlc` (the delivery workflow) and `misc` (general skills). The skills are Markdown files. There is no app code.

## Commands

- Run `claude plugin validate skills/sdlc` and `claude plugin validate skills/misc` after each change to a skill or a manifest.
- There is no build, no test runner and no CI. Run the other checks in [TESTING.md](TESTING.md).

## Guides

- Read [CONTRIBUTING.md](CONTRIBUTING.md) before you change a skill.
- Review against [REVIEWING.md](REVIEWING.md).
- QA a change as [TESTING.md](TESTING.md) says.
- Specs live in `.sdlc/specs/`. [SDLC.md](SDLC.md) holds the default flow of the SDLC skills.

## Layout

- `skills/sdlc/`, `skills/misc/`: the skills of each plugin, with their plugin manifests.
- `.claude/skills/`, `.agents/skills/`: links to the skills, so that Claude Code and Codex load the working copy.
- `.claude-plugin/`, `.agents/plugins/`: the marketplace files.
- `docs/adr/`: the decisions.
- `.sdlc/`: templates, specs and task files.

## Agent rules

- Never edit `.sdlc/specs/archived/` or an existing ADR. Write a new ADR.
- Never change the `version` of a plugin.
- Never run a skill under test in this repository or a real project. Use a scratch repository, as [TESTING.md](TESTING.md) says.
- Put temporary files in `.sdlc/work/`. It is not committed.
