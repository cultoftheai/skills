# 44. Delivery splits into plan-work, produce and verify

## Status

Accepted

## Context

After planning, a person must know which of seven skills comes next and with which flags. The rules that find the point a task has reached live only in `autonomous`. Epic #264 asks for one entry point that names the state and runs one step, as `plan-work` does for planning.

## Decision

Three skills share the work. `plan-work` plans. `produce` acts: it names the delivery state of a task, a spec or a PR and runs at most one playbook for it. `verify` checks: it reviews and runs Official QA in fresh subagents. `produce` never runs `verify`. It names `/sdlc:verify <target>` as the next step. `autonomous` runs both. The house format of a state skill is the one of `plan-work`: a state table, one playbook file for each state, and the rule "name the state before any change".

## Rejected alternatives

- One skill that also runs the checks. The author would then check their own work in the same run, and the person could not see where the check starts.
- A router that only names one of the seven skills of today. The person would still need to know their flags, and the skills would keep their own copies of the state rules.
- Shared state rules in `autonomous` only. A person at the keyboard would not get them.

## Consequences

- The seven delivery skills become playbooks of `produce` and `verify`, one task at a time. #272 deletes them at the end.
- A new playbook links only to files in its own skill folder.
