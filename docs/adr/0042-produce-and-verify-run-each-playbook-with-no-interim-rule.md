# 42. produce and verify run each playbook with no interim rule

## Status

Accepted. Supersedes the Today column of ADR 46, the command of today of ADR 47, the `review --local` fallback of ADR 51 and the interim command of ADR 71.

## Context

ADR 46 let `produce` run a playbook only when its file existed, and give the command of today otherwise. `verify` had the same rule with its Interim command column. Every playbook of both skills now exists, and the commands of today name the skills that #272 removes.

## Decision

`produce` drops the Today column of its state tables and of `references/pr_state.md`. Step 4 runs the playbook of the row, names `/sdlc:verify <pr>` for a check, or gives the `none, next:` text. `references/local_review.md` always runs `/sdlc:verify <ref> --local`, with no `review <ref> --local` fallback as in ADR 51. `verify` drops the Interim command column of `references/checks.md` and the interim branch of step 4. This replaces the Today part of ADR 46.

## Rejected alternatives

- Keep the file check as a guard. A missing playbook would then name a command that no longer exists.
- Fill the Today column with `produce` and `verify` commands. It would repeat the Playbook column and point a run at itself.

## Consequences

- A playbook named in a table must exist. The lint rule that each path exists now covers the whole flow.
- A new state needs its playbook in the same change.
