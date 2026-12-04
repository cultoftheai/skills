# 46. A state runs its playbook only when the file exists

## Status

Accepted

## Context

The playbooks of `produce` arrive in separate tasks of epic #264. Until then, each state must still give a step the person can run. Story #265 asks for the skill of today with its arguments, and a run that changes nothing.

## Decision

Each state row names its playbook file and the command of today. Step 4 runs the playbook when `playbooks/<file>` exists in the skill folder. For a check, it names `/sdlc:verify <target>` when `../verify/playbooks/<file>` exists. Otherwise it changes nothing and gives the command of today, filled in. A playbook task adds only its file. The file arriving switches the row on.

## Rejected alternatives

- Each playbook task edits the state table. Tasks that run in parallel would then conflict on the same lines.
- Link the steps of the old skills from `produce`. #272 would then break those links when it deletes the old skills.

## Consequences

- The Today column stays until #272, which removes it with the old skills.
