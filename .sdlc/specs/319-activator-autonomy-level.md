# Spec: Follow the autonomy level and hand-offs in `/misc:autonomous`

Task: #319. Story: #317.
Shared contract of #318, #319 and #320: the `autonomy` keys, the levels, the `Hand-off:` line and the ADR numbers. Written against `main` at f3d2b4b.

## Data shape
- New flag `--level step|roles|full`. `argument-hint` `"<plugin:skill> <targets> [--until <state>] [--level step|roles|full]"`.
- Level: `--level`, else `autonomy.level` of `.sdlc/settings.json` when the file exists, else `step`. Another value is refused before any change. The activator reads only the `autonomy` keys of that file.
- `full` guard: the repo that `gh repo view --json nameWithOwner` names must be in `autonomy.full_repos` (missing = `[]`). Else refuse before any change: "`full` needs <owner/repo> in `autonomy.full_repos`". The flag does not bypass it.
- The run says `level: <level>` at the start. At `full` it also says "this run decides open questions and merges PRs with no person".
- Hand-off: each `Hand-off: <command>` line that `## Report` of the unattended file gives. `none` ends. `step` reports it. `roles` asks "Run <command>? (yes / no)", and headless ends and names it. `full` runs it at once as a new skill run with the same level and `--until`. After 10 hand-offs: stop "chain limit".
- Report: one section per skill run in order, then `## Assumptions`, `## Stops`, `## Merged`.

## Seam
- `skills/misc/autonomous/SKILL.md` only. The level rows, answers at `full` and the `Hand-off:` line of each unattended file come with #320; the settings keys with #318. No test runner (`TESTING.md`): file checks and a desk run hold it.

## Files
- `skills/misc/autonomous/SKILL.md` - flag, level step, hand-off step, rules and output.
- `README.md` - the "Running unattended" section.
- `docs/adr/0105`, `docs/adr/0106`.

## Test plan
- AC1: the level step takes `--level` first, then `autonomy.level`, then `step`, and says the level before any subagent starts.
- AC2: at `full` the guard runs before step 3 and any change, for the flag and for the file.
- AC3: at `roles` the hand-off step asks the yes/no question; headless it ends and names the command.
- AC4: at `full` the hand-off step runs the command at once and stops at 10 hand-offs.
- AC5: Output lists a section per skill run, `## Assumptions`, `## Stops` and `## Merged`.
- Lint of `create-skill`, every named path exists, `claude plugin validate skills/misc` and `skills/sdlc`, desk run on a real issue of this repo.

## Assumptions
- A target that stopped with "reached" or "past" its `--until` state does not chain: its hand-off is reported only.
- A chained skill that names no `--until` state ends the chain with a stop, before it changes anything.

## Open questions
- None.
