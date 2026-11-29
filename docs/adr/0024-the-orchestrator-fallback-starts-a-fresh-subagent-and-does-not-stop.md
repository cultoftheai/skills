# 24. The orchestrator fallback starts a fresh subagent and does not stop

## Status

Accepted

## Context

Without `orchestrator`, `implement-spec`, `qa` and `review` still need a subagent that has none of the current conversation. `orchestrator` gives the harness details in `references/harness.md`, which ships in `misc` with it.

## Decision

The Dependencies line of each of the three skills holds the same one-sentence fallback: start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result. It does not say what `codex exec` prints, because `harness.md` marks that as unverified. It names no stop for a session that cannot start a subagent.

## Rejected alternatives

- Copy `harness.md` into a reference file of each skill. Three copies of the harness notes would drift apart, for a fallback that needs one sentence.
- Stop and say so when the session cannot start a subagent. A subagent that runs `review --local` must start its own reviewers, so the stop would fire on every nested review in a harness where a subagent cannot start another one, and `local_review.md` has no branch for a review that stopped. Review subagents did start their own subagents in Claude Code.

## Consequences

- The fallback reads the same in the three skills.
- The fallback does not say how to start several `codex exec` sessions in one message. Started one after another, they give the same results.
