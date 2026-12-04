# Spec: Make `autonomous` a generic activator in `misc`

Task: #313. Story: #310.
Shared contract: the three PRs of #310 (#311 `plan-work`, #312 `produce` and `verify`, #313 this one) share one file shape, `<skill>/references/unattended.md`, with the headings `## Run`, `## Answers`, `## Hard stops`, `## Parallel` and `## Report`. Written against `main` at f32830e.

## Data shape
- Args: `skill` [Must] as `<plugin:skill>`, `targets` [Must], flag `--until "<state>"`. `argument-hint` `"<plugin:skill> <targets> [--until <state>]"`.
- Targets: one quoted description is one target. Else the text splits on spaces, commas and new lines into targets, so a pasted list works. The skill decides what a valid target is.
- The unattended file: `references/unattended.md` in the folder that the skill loads from. Missing: "`<skill>` has no unattended mode", stop, change nothing.
- `--until`: a state that the skill names in a state table of its SKILL.md or of a `references/` file that SKILL.md loads. Another name: refuse before any change. A target that reaches it stops with "reached <state>".
- Report: one `## <target>` section per target (states in order, what ran, its result), then `## Assumptions`, then `## Stops`.

## Seam
- `skills/misc/autonomous/SKILL.md` only reads the unattended file and follows its `## Run`. It names no state, settings key or `../` path. The loop of today moves to `produce/references/unattended.md` in #312. No test runner (`TESTING.md`): file checks and a desk run hold it.

## Files
- `skills/misc/autonomous/SKILL.md` - new.
- `skills/sdlc/autonomous/` - deleted. `.claude/skills/autonomous`, `.agents/skills/autonomous` - point at `skills/misc/autonomous`.
- `README.md` - plugin table, skill table, an `autonomous` section with the batch-spec and description-to-tasks recipes, the renamed-skills table.
- `TESTING.md` - headless QA through `/misc:autonomous`.
- `skills/misc/.claude-plugin/plugin.json`, `skills/misc/.codex-plugin/plugin.json`, `.claude-plugin/marketplace.json` - the `misc` description names the activator.
- `docs/adr/0100`-`0102`.

## Test plan
- AC1: SKILL.md reads `references/unattended.md`, follows `## Run` per target, in parallel only when `## Parallel` says yes, and reports per target, `## Assumptions` and `## Stops`.
- AC2: the split step takes a pasted list with spaces, commas or new lines, and one quoted description.
- AC3: `--until` stops each target at the named state; an unknown state is refused before the first subagent.
- AC4: a skill with no unattended file gives "`<skill>` has no unattended mode" before any change; desk run on `main` before #312.
- AC5: `rg` finds no state name, settings key or `../` in `skills/misc/autonomous`; `skills/sdlc/autonomous` and its old links are gone; README and TESTING.md name `/misc:autonomous` and the recipes.
- Lint of `create-skill`, `claude plugin validate skills/misc` and `skills/sdlc`, both links resolve.

## Open questions
- None.
