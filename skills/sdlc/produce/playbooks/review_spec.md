# Review the spec

State: the review row of `spec in review`: the open Spec PR `<spr>` has no `<prefix> [spec]` review whose commit is its head, and `spec` is in `review.checks`. `write_spec.md` also runs it right after it opens the Spec PR. The input is the task and `<spr>`. `<prefix>` is `review.prefix`.

## Steps

1. **Run the spec review** - Run `/sdlc:qa <spr>`: read `../qa/SKILL.md` and run its steps with the target `<spr>` and no flag. Its spec review starts a fresh subagent that gets only paths and SHAs. Add nothing from this session to its brief. Take no next-step block from `qa`: this skill gives the next step. When `qa` names another check than `spec review`, or posts no `<prefix> [spec]` review, say so and go to SKILL.md step 6.
2. **Review passed?** - Read the new `<prefix> [spec]` review: its link, and each finding with its severity and location, inline or in its body. The review passes when it has no `blocking` or `should-fix` finding. Report the verdict and each finding. On a pass, go to step 3. Else offer no build choice: name the state again as SKILL.md steps 2 and 3 say, without running its playbook. Give `/sdlc:produce <task>` as the next step when its row names a playbook, else the next step of its row. Go to SKILL.md step 6.
3. **Build now or later?** - Ask the person to pick one:
   - **Build now** - merge Spec PR #<spr> through `merge.md` and its gates, then build the task in this conversation. Go to step 4.
   - **Later** - leave Spec PR #<spr> for review and merge. Change nothing more, give `/sdlc:produce <task>` as the next step, and go to SKILL.md step 6.
4. **Merge the Spec PR** - Read `playbooks/merge.md` and run its steps on `<spr>`. Where it says to go to SKILL.md step 6, go to step 5.
5. **Merged?** - When Spec PR #<spr> is merged, go to step 6. Else name each failed gate and who can clear it, or that no `merge` was typed, give `/sdlc:produce <task>` as the next step, and go to SKILL.md step 6.
6. **Build the task** - Run `git fetch origin <default_branch>`, then name the state again as SKILL.md steps 2 and 3 say. When it is `spec ready`, tell the person, read `playbooks/implement_spec.md` and run it. Its step 1 creates the task branch from the updated `origin/<default_branch>`. Else name the state and run nothing. Give a bare `/sdlc:produce` as the next step in place of `/sdlc:produce <task>`. Go to SKILL.md step 6.

## Rules

1. Never write the brief of the spec review yourself. `qa` writes it with only paths and SHAs.
2. Never offer **Build now** while the review has a `blocking` or `should-fix` finding.
3. Merge only through `merge.md`. Build now skips none of its gates, its chat approval or its typed `merge`.

## Output

- The `<prefix> [spec]` review that `qa` posted, with its link.
- For the report: the verdict and each finding by severity, the choice of the person, and on Build now the output of `merge.md` and of `implement_spec.md`. Next step: on findings, `/sdlc:produce <task>` when the state row names a playbook, else the next step of the row; on Later or a stop of `merge.md`, `/sdlc:produce <task>`; on Build now, a bare `/sdlc:produce`.
