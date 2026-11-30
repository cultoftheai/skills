# 13. The review playbooks read their briefs from the skill's references

## Status

Accepted, amended by ADR 0022

## Context

`review` selects a playbook for the target and runs it. The `code` playbook starts fresh reviewers with a brief: `references/reviewer_brief.md` for a full review and `references/verify_brief.md` for `--verify`. With `--verify` it also lists the review threads as `handle-review/references/threads.md` says. The `plan-work` playbooks read no file from `references/` except the tracker reference that SKILL.md loads. The skill lint checks only the `references/` paths that SKILL.md names.

## Decision

The briefs stay in `skills/sdlc/review/references/`, and `playbooks/code.md` reads them. SKILL.md step 4 says that a `references/` path in a playbook is relative to the directory of SKILL.md, that `<skill-dir>` is that directory, and names each reference the `code` playbook reads, so the lint still checks them. Other paths in a playbook, such as `.sdlc/settings.json`, stay relative to the repository root.

## Rejected alternatives

- Copy the briefs into `playbooks/code.md`, as the `plan-work` playbooks carry their rules. The briefs are copied word for word into each reviewer, so they would move into a long step, and the `--verify` brief would sit in the same file as the full review brief.
- Make every path in a playbook relative to the skill directory. The `code` playbook also names `.sdlc/settings.json` and `<work.path>/<task>/`, which are relative to the repository root.

## Consequences

- A playbook that reads a new reference must have the path named in SKILL.md step 4.
- The `spec` and `feedback` playbooks can keep their briefs in `references/` in the same way.
