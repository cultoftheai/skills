# 98. Produce and verify carry their own unattended run

## Status

Accepted. Moves the loop of ADRs 89 and 90 from `sdlc/autonomous` into `produce`.

## Context

`/sdlc:autonomous` reads the insides of `produce` and `verify` through `../` paths: `produce/SKILL.md`, `produce/references/pr_state.md` and `verify/references/checks.md`. So it cannot leave the `sdlc` plugin, and `verify` cannot run unattended on its own. Story #310 asks that each skill ships `references/unattended.md`, and that a generic `/misc:autonomous` only activates that file.

## Decision

`produce/references/unattended.md` holds the loop, the answers table and the hard stops of today's `autonomous`, with no `../` path. Each verify step runs as `/sdlc:verify <pr>` in a fresh subagent. At `spec PR to merge`, `waits for approval` and `merge-ready`, the run starts `/sdlc:verify <pr>` in place of a read of `verify/references/checks.md`. When it names `all checked` and runs no check, the PR is merge-ready. `verify/references/unattended.md` runs one check per fresh subagent until `all checked`. A failed check stops it with `/sdlc:produce <target>` as the next step, because `verify` fixes nothing. The brief of each subagent tells it to answer from `## Answers` of the `unattended.md` of the skill it runs. SKILL.md and the playbooks of both skills do not change.

## Rejected alternatives

- Keep the loop in `autonomous`. It would still need `../` paths into two skills, and could not run `plan-work` or any other skill in the same way.
- Name `verify/references/checks.md` from `produce` to read the check at the merge rows. It is a path outside the folder of `produce`.
- Copy the check table into `produce`. Two copies would drift, as ADR 89 says.
- In unattended `verify`, go on after a failed check. Without a fix the same check fails again, and only `produce` fixes.

## Consequences

- A merge-ready PR costs one more `verify` subagent, which names `all checked` and runs nothing.
- A verify step has no expected check in its brief, so a mismatch there shows only in the check that `verify` names.
- `sdlc/autonomous` keeps its own copy until #313 deletes it.
