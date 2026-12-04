# 41. The seven replaced skills are removed with no alias

## Status

Accepted

## Context

`to-spec`, `implement-spec`, `open-pr`, `document`, `merge-pr`, `review` and `qa` did the same work as the playbooks of `produce` and `verify`. Two ways to run one step let a person skip the state that `produce` reads, and keep two copies of each step in step. Story #272 asks that the seven go, that their phrases start `produce` or `verify`, and that the README lists the renames.

## Decision

The seven folders and their links in `.claude/skills/` and `.agents/skills/` are deleted. Their trigger phrases move into the descriptions. The phrases of `to-spec`, `implement-spec`, `open-pr`, `document` and `merge-pr`, and the phrases that asked `review` to answer threads, start `produce`. The phrases that asked `review` or `qa` for a check start `verify`. Each pointer in `plan-work`, `setup`, the `misc` skills and the guide files names `produce` or `verify`. The README maps each old name and each old flag form to the command to run now. The templates that `setup` offered from the old folders are already in `produce/assets/templates/`, so `setup` still offers each one.

## Rejected alternatives

- Keep each old command as an alias that forwards to `produce` or `verify`. The story leaves aliases out, and a forward would hide that the person no longer picks the step.
- Keep a stub skill that only prints the new command. It still shows in the slash-command menu and takes the old phrases from `produce` and `verify`.
- Give each old flag a new flag on `produce` or `verify`. The state and the check list already pick what the flag picked, so the README table is enough.

## Consequences

- An old command is not offered. A person who types it finds the new command in the README.
- `review` and `qa` phrases split by intent: a check goes to `verify`, an answer or local self-QA goes to `produce`.
- Archived specs, ADRs and closed issues keep the old names.
