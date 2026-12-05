# Review the spec

State: the review row of `spec in review`: the open Spec PR `<spr>` has no `<prefix> [spec]` review whose commit is its head, and `spec` is in `review.checks`. `write_spec.md` also runs it right after it opens the Spec PR. The input is the task and `<spr>`. `<prefix>` is `review.prefix`.

## Steps

1. **Run the spec review** - Read the head and the spec path with `gh pr view <spr> --json headRefOid,files`: the spec path is the file of the PR under `<specs.path>/`. Start one fresh subagent: follow `orchestrator` when it is installed. Else start a subagent with an empty context, not a copy of this conversation: in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history. Give it only this brief, filled in, and take its final message as its result:

   ```
   Goal: run `/sdlc:qa <spr>` once and report the spec review it posts.

   - Spec PR: #<spr>. Spec path: <spec path>. Head: <head SHA>.
   - Run the skill with exactly this target. Add no flag.
   - Expected: the check `spec review`. When qa names another check, run none and stop with "state mismatch: spec review expected, <found> found".
   - Wait for each subagent that the skill starts. Reply only when the skill has ended.
   - Give no next-step block: the skill that started you gives the next step.

   End with these lines:
   check: <the check that qa named>
   review: <the link of the <prefix> [spec] review, or none>
   verdict: pass|findings
   findings: <each finding with its severity and location, or none>
   ```

   When the result names another check than `spec review`, has no `<prefix> [spec]` review for the head, or has no result, say so and go to SKILL.md step 6.
2. **Review passed?** - Read the result of the subagent, and check its link against the new `<prefix> [spec]` review on the PR: each finding with its severity and location, inline or in its body. The review passes when it has no `blocking` or `should-fix` finding. Report the verdict and each finding. On a pass, go to step 3. Else offer no build choice: name the state again as SKILL.md steps 2 and 3 say, without running its playbook. Give `/sdlc:produce <task>` as the next step when its row names a playbook, else the next step of its row. Go to SKILL.md step 6.
3. **Build now or later?** - Ask the person to pick one:
   - **Build now** - merge Spec PR #<spr> through `merge.md` and its gates, then build the task in this conversation. Go to step 4.
   - **Later** - leave Spec PR #<spr> for review and merge. Change nothing more, give `/sdlc:produce <task>` as the next step, and go to SKILL.md step 6.
4. **Merge the Spec PR** - Read `playbooks/merge.md` and run its steps on `<spr>`. Where it says to go to SKILL.md step 6, go to step 5.
5. **Merged?** - When Spec PR #<spr> is merged, go to step 6. Else name each failed gate and who can clear it, or that no `merge` was typed, give `/sdlc:produce <task>` as the next step, and go to SKILL.md step 6.
6. **Build the task** - Run `git fetch origin <default_branch>`, then name the state again as SKILL.md steps 2 and 3 say. When it is `spec ready`, tell the person, read `playbooks/implement_spec.md` and run it. Its step 1 creates the task branch from the updated `origin/<default_branch>`. Else name the state and run nothing. Give a bare `/sdlc:produce` as the next step in place of `/sdlc:produce <task>`. Go to SKILL.md step 6.

## Rules

1. Put only the Spec PR number, the spec path and the head SHA in the brief of the subagent: no summary, plan or opinion from this session.
2. Never run the spec review in this session.
3. Never offer **Build now** while the review has a `blocking` or `should-fix` finding.
4. Merge only through `merge.md`. Build now skips none of its gates, its chat approval or its typed `merge`.

## Output

- The `<prefix> [spec]` review that `qa` posted from the subagent, with its link.
- For the report: the verdict and each finding by severity, the choice of the person, and on Build now the output of `merge.md` and of `implement_spec.md`. Next step: on findings, `/sdlc:produce <task>` when the state row names a playbook, else the next step of the row; on Later or a stop of `merge.md`, `/sdlc:produce <task>`; on Build now, a bare `/sdlc:produce`.
