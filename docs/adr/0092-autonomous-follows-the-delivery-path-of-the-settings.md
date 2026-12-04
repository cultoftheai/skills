# 92. Autonomous follows the delivery path of the settings

## Status

Accepted. Amends the last consequence of ADR 31.

## Context

`references/unattended.md` of `autonomous` had one override: `specs.delivery` was `pr` for the whole run, whatever the settings said. It came from ADR 31: `implement-spec --spec-pr` could build only on an open Spec PR, so the run had to open one. Now `produce` builds on a spec delivered direct with no flag (ADR 50), and it and `verify` read `specs.delivery`, `specs.build_after`, `specs.author`, `review.checks` and `docs.before_merge` (ADR 83, ADR 84, ADR 86). With `direct` and the override, the run opened a Spec PR that `produce` keeps no track of. A later `/sdlc:produce` by a person then named another state than the run. Story #271 asks that a run passes over each state that the settings make `produce` and `verify` pass over.

## Decision

`autonomous` overrides no setting. It reads the settings that step 1 of `produce` reads, with its fallbacks, and `review.max_rounds`. Its subagents read `.sdlc/settings.json` as a person's run does. The `## Overrides` section of `unattended.md` and the line of the step brief that applied it are removed. The run passes over a state only because `produce` or `verify` does not name it.

## Rejected alternatives

- Keep the `specs.delivery` override. With `direct`, the run would make a Spec PR that `produce` and `verify` do not read, and the state of a person's run would differ from the state of the run.
- Fix other settings for the run, for example all reviews on and docs on. A team that turns a review off would get it in the run anyway, and the run would name states that `produce` does not. The approval, the typed `merge` and Official QA stay on with any settings (ADR 81), so the run needs no override to be safe.
- Keep an empty `## Overrides` section for later. No setting needs one now.

## Consequences

- A run on a repository with `specs.delivery` `direct` opens no Spec PR. With `spec.review` `pr`, `write_spec.md` then shows the spec to the person, and the `write_spec.md` row of `unattended.md` answers with a `verify` spec review.
- With `specs.build_after` `merge` or `specs.author` `person`, the run stops at the person step that `produce` names, as before.
- A new path setting in `produce` or `verify` changes the run with no change in `autonomous`.
