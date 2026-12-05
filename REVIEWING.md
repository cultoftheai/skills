# Reviewing

Review each PR against these rules. Mark each finding with its severity: `blocking`, `should-fix` or `nit`.

## Block the merge

- The change does not meet an acceptance criterion of the issue.
- The change lets a run skip the PR approval, the typed `merge` or Official QA.
- A playbook runs a git command that can lose unpushed commits or untracked files.
- A `references/` or `assets/` path that a `SKILL.md` names does not exist.

## Needs extra care

- `references/unattended.md` and every `full` row: check that `step` and `roles` behave as before the change.
- State tables and run guards, such as `no progress`, the round limit and the refusal of a PR of another author: check each row against a run that makes progress and against each kind of target (task, spec path, Spec PR, Code PR).
- `merge.md` and the cleanup of worktrees and branches: check a run from a worktree, a run from the main checkout and a PR from a fork.

## Comment, do not block

- Mark as `should-fix` an ADR that changes an earlier ADR without naming it in its Status line.
- Mark as `should-fix` a place in the README, another skill or a reference that still describes the old behaviour.
- Mark as `should-fix` a departure from the acceptance criteria that only the PR body records, and not the spec or an ADR.
- Mark as `should-fix` or `nit` a sentence that can be read two ways.
- Mark as `should-fix` a skill that talks to the person but does not read the `talk.md` of its plugin in step 1, or copies its rules.
- Mark as `should-fix` a question to the person with no ID, a question repeated in the text before it, or a question in plain text where the interactive question tool is there. A typed-word gate, such as the typed `merge`, stays in plain text.
- Mark as `should-fix` an `## Output` of a skill that talks to the person and does not end with the next-step block of `talk.md`.
- Mark as `should-fix` a difference between `skills/sdlc/produce/references/talk.md` and `skills/misc/create-skill/references/talk.md`.
- Mark as `nit` a flow step that does not name its next step, or a flow graph that does not match the steps. See [the skill authoring guidelines](skills/misc/create-skill/references/guidelines.md).

## Do not comment

- Do not raise a finding outside the scope of the PR as a finding of the PR. Mark it `nit (follow-up)` and suggest an issue.

## How to comment

- Start each comment with `:robot: [<axis>] <severity>:`.
- Cite `<path>:<line>`, say what breaks and in which case, and end with `Fix:` and the change you propose.
- Follow the severity rules of [the reviewer brief](skills/sdlc/qa/references/reviewer_brief.md).

## Approval

- The maintainer approves each PR. One approval is enough.
- In this solo repository, the maintainer approves in chat, and the merge step of `produce` records the approval on the PR.
