# 38. The write_spec playbook reads its own settings and names research itself

## Status

Accepted

## Context

`produce` step 4 runs `playbooks/write_spec.md` in the state `no spec` once the file exists (ADR 46). The playbook needs three settings that `produce` step 1 does not read: `spec.review`, `templates.spec` and `guides.development`. `to-spec` also lists `research` as an optional dependency (ADR 16). Under the shared design of epic #264, a playbook task adds files and leaves `produce/SKILL.md` to other tasks.

## Decision

The first step of `write_spec.md` reads `spec.review` (fallback `manual`), `templates.spec` and `guides.development`. Its step 3 runs `research` when it is in the skill list, and else reads the primary source. Either way the spec links the source. `produce/SKILL.md` does not change. The approval rule of ADR 29 is copied as it is.

## Rejected alternatives

- Add the three keys to `produce` step 1 and `research` to its `## Dependencies`. Other tasks of #264 edit the same lines in parallel, and these keys serve only this one state.
- Fall back to `pr` for a missing `spec.review`. A settings file with no `spec.review` would then deliver a spec on a Spec PR that no person approved in chat. `manual` shows the spec first.

## Consequences

- `produce` runs with or without the `misc` plugin, as `to-spec` does.
- `produce/SKILL.md` does not list `research`. #272 may move it to `## Dependencies` when it edits the skill.
