# 51. The local review of produce calls verify once its playbook exists

## Status

Accepted

## Context

The local review of `produce` runs a review of the branch in a fresh subagent. DESIGN §3 says it calls `verify <task> --local`. The playbooks of `verify` for a local review (`code_review.md`, `recheck.md`) arrive in #283, in the same wave as this task. A new playbook may link only to its own skill folder, and may only check if `../verify/playbooks/` files exist.

## Decision

`references/local_review.md` starts the subagent with `/sdlc:verify <ref> --local` when `../verify/playbooks/code_review.md` exists, and the verify of fixes when `../verify/playbooks/recheck.md` exists. Otherwise it runs `review <ref> --local` or `review <ref> --local --verify`, as today. `verify --local` writes no file, so the local review writes the `Fix` and `Verify` columns of `self-review.md` itself.

## Rejected alternatives

- Always call `review --local`. #272 deletes `review`, and the local review would break.
- Always call `verify --local`. Until #283 merges, `verify` would only name an interim command and review nothing.

## Consequences

- The switch needs no edit when #283 merges, as with ADR 46.
- #272 removes the `review` fallback.
