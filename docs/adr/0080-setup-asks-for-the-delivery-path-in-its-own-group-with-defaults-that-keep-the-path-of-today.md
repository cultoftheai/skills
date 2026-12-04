# 80. setup asks for the delivery path in its own group with defaults that keep the path of today

## Status

Accepted

## Context

Story #270 lets a team choose its delivery path in the settings: a spec on its own PR or not, a build that waits for the merge of the Spec PR or not, which reviews run, docs before the merge or not, and specs written by `produce` or by hand. `specs.delivery` already exists in group 4 "Specs and work". The other four choices are new keys that `produce` and `verify` read (#286, #287). A repository that already has a settings file must keep its values.

## Decision

`setup` asks the five choices in a new group 5 "Delivery path": `specs.delivery` (moved from group 4), `specs.build_after`, `specs.author`, `review.checks` and `docs.before_merge`. The old groups 5 and 6 become 6 and 7. Each default in `references/settings.json` keeps the delivery of today: `pr`, `review`, `produce`, `["spec","code"]` and `true`. Step 3 is unchanged: it asks a missing key and keeps every valid one, so a repository with a settings file is asked only the new keys. `specs.build_after` is asked also with `specs.delivery: direct`, where it is ignored.

## Rejected alternatives

- Add the new keys to group 4 "Specs and work". The group already has ten keys, and `review.checks` and `docs.before_merge` are not about specs or work folders.
- One profile key, such as `full` or `light`, that sets all five. It hides which state each choice skips, and a team could not mix the choices.
- Skip `specs.build_after` when `specs.delivery` is `direct`. The key would stay missing, so every later run of `setup` would ask it again.

## Consequences

- A repository that takes every default delivers as today: the Spec PR, the spec review, the code review, the docs before the merge and Official QA.
- Readers of the new keys use the default when a key is missing, so a repository that never runs `setup` again keeps the path of today.
