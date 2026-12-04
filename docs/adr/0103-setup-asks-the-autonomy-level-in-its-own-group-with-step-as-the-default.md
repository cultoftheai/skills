# 103. Setup asks the autonomy level in its own group, with step as the default

## Status

Accepted. Amends ADR 81 for one key: `autonomy.level` `full` lets a run give the PR approval and the typed `merge`. ADR 25 is superseded for `full` by the ADRs of #320 (107 to 109).

## Context

Story #317 lets a team choose how far an unattended run goes: one skill (`step`), a chain with a stop at each hand-off (`roles`), or a brief taken to a merged PR (`full`). The choice must live somewhere that `/misc:autonomous` and the unattended files can read. ADR 81 says that no `setup` key skips the approval or the typed `merge`, and `full` gives both with no person.

## Decision

`setup` asks `autonomy.level` in a new group 8 "Autonomy", after the other groups. The default is `step`, so a run behaves as before until a person picks another level. With `full`, `setup` gives the warning "the run decides open questions itself and merges PRs with no person; use it only in scratch or side projects". The key sits in the committed `.sdlc/settings.json`. Step 3 asks it like any other missing key, so a repo with a settings file is asked only this group. `full` is the one exception to ADR 81 and to rule 6 of `setup`. It turns off no check: Official QA still runs.

## Rejected alternatives

- Ask the level in group 5 "Delivery path". That group keeps the path of a person, and its rule says no value skips the approval. Mixing `full` into it would blur that rule.
- An environment variable or a flag that only the run sees. A reviewer could not see from the repo that PRs merge with no person.
- `roles` as the default. It changes what an unattended run does for every team that runs `setup` again.
- Keep ADR 81 whole and leave `full` out of `setup`. Story #317 asks for a brief to a merged feature in scratch projects.

## Consequences

- `setup` asks eight groups. A repo that runs `setup` again is asked only group 8.
- Every level is visible in the committed settings file and in its diff.
- A missing `autonomy.level` reads as `step`, so old settings files keep the behaviour of today.
