# 107. At `autonomy.level` `full` the unattended run gives the approval and the typed merge

## Status

Accepted. At `autonomy.level` `full` only, supersedes ADRs 25, 33 and 81, and the merge-ready stop of ADRs 98 to 102. At `step` and `roles` they hold as before.

## Context

Story #317 asks that a scratch or side project can go from a brief to a merged PR with no person. ADR 25 keeps the chat approval and the typed `merge` with the person. ADR 33 removes every `--auto` flag. ADR 81 lets no setup key skip the approval or the typed `merge`. So today every unattended `produce` run stops at merge-ready.

## Decision

At `full`, `produce/references/unattended.md` runs `merge.md` at a row that names it: `spec PR to merge`, `merge-ready`, `waits for approval` in a solo repository, and the merge row of `spec in review`. Its `## Answers at full` answers step 4 with the comment `<prefix> [approval] unattended run at autonomy.level full` and step 5 with `merge`. Rule 5 of `merge.md` names this exception. Before the merge step, the run reads `autonomy.full_repos` again and stops when the repository is not in it. The gates of `references/gates.md` still run: a failed gate, or a merge that GitHub refuses, stops the run. The run never posts a PR approval review and never merges with `--admin` or `--auto`.

The level is visible and guarded. `autonomy.level` and `autonomy.full_repos` sit in the committed `.sdlc/settings.json`, the run names its level at the start, and each approval comment names the level. A repository must be listed by name, so a copied settings file or a `--level full` flag cannot merge in another repository.

## Rejected alternatives

- Keep the merge with the person at every level. Then no run can take a brief to a merged PR, which is the outcome of #317.
- An environment variable or a hidden flag that turns the merge on. Nobody who reads the repository can see it, which ADR 25 and ADR 33 reject.
- `gh pr merge --auto` or `--admin`. They pass branch protection and the required reviews, which #317 keeps out of scope.
- A `full` level with no repository list. One wrong settings file in a real project would merge with no person.

## Consequences

- In a repository that is not solo, the `approval` gate still needs a person's review, so a `full` run stops there.
- The approval comment passes the `approval` gate in a solo repository, as any `[approval]` comment of the PR author does.
- The cleanup PR that `merge.md` opens after a Code PR is not merged by the run.
