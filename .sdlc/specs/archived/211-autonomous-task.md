# Spec: Deliver an approved task unattended with `/sdlc:autonomous`

Task: #211. Story: #209. Epic: #154.
Written against `main` at 4fad692. `--auto` stays in every skill (#210 removes it); open PR targets are #212, story targets #213.

## Data shape
- New skill `skills/sdlc/autonomous/`, house format, `disable-model-invocation: true`, `argument-hint: "<task>"`, no flags. Arg `task` [Must]: the number or key of a task, or of a story with no tasks.
- Start point, first match wins (step 4 of the skill): a PR number (`gh pr view <n>` finds one), or an open Code PR whose `closingIssuesReferences` holds the task → stop, "continuing an open PR comes with #212"; a merged spec on `origin/<default_branch>` as `implement-spec` step 2 finds it → `implement-spec`; an open Spec PR with `Spec for #<task>` and head `spec/<task>-*` → `implement-spec --spec-pr`; else → `to-spec`.
- Step list from the start point, each in its own fresh subagent: `to-spec <task>` → `implement-spec <task> --spec-pr` (no `--spec-pr` when the spec is merged) → `open-pr <task>` → `review <pr>` → `document <task>` → `qa <pr>`. After `review <pr>`: `feedback` ran → `review <pr>` again; `code` passed → `document`; `code` failed → the fix subagent (`references/fix_brief.md`), then `review <pr> --verify`. Fix and verify repeat at most `review.max_rounds` (fallback 2) times, then stop.
- Step result, the last lines of each subagent reply: `result: done|stop`, the PR numbers it opened, for a stop the cause and the target, and `## Assumptions` with one line for each answer it gave in place of the person.
- Merge-ready: the `checks`, `threads` and `qa` gates of `skills/sdlc/merge-pr/references/gates.md` pass (pending checks waited on with `gh pr checks <pr> --watch`); `approval` is left to the person and named as such.
- New `implement-spec` flag `--spec-pr` [Optional]: when no merged spec exists, an open Spec PR of the task counts; fetch its head branch and merge it into the task branch with `git merge --no-edit`, and say so in the report. If absent, step 2 stops on an unmerged spec as today.

## Seam
- `autonomous/SKILL.md` steps: 1 Load settings (no file → `Run /setup first.`, never runs `setup`), 2 Read the target, 3 Find the start step, 4 Run the next step, 5 Step stopped? (Yes → 8), 6 Steps left? (Yes → 4), 7 Check merge-ready, 8 Report. Step 4 reads `references/step_brief.md` and starts the subagent as `orchestrator` says ([Optional], with the fallback text that `qa` and `review` carry).
- `references/unattended.md` is the one place the person's answers live. Rows: `to-spec` step 7 manual approval → run `review <spec-path>` in a fresh subagent, apply each blocking finding, approve; `implement-spec` data shape → yes, local review decide → take the recommendations, a `stop` row or a decision the spec does not cover → stop; `review` `code` round limit (`code.md` step 1) → the recommended option; `feedback` step 4 → confirm the triage, a `decline` becomes `needs-you`, any `needs-you` → stop after the replies; any other question → stop and name it.
- `references/fix_brief.md`: on the PR branch, one commit per `blocking` or `should-fix` finding of the newest review, `root-cause` on a failure, `qa <task> --local` until it passes, push, reply `<review.prefix> fixed in <sha>` on each finding's thread as `skills/sdlc/review/references/threads.md` says, so `review --verify` can check it. A fix that needs a decision the spec does not cover → stop.
- `implement-spec/SKILL.md` step 2 (line 57) is the only seam in another skill.
- The repo has no test runner (`TESTING.md` is a stub); file checks and headless runs on scratch issues hold it.

## Files
- `skills/sdlc/autonomous/SKILL.md`, `references/step_brief.md`, `references/unattended.md`, `references/fix_brief.md` (new).
- `.claude/skills/autonomous`, `.agents/skills/autonomous` (new) - symlinks to `../../skills/sdlc/autonomous`.
- `skills/sdlc/implement-spec/SKILL.md` - `--spec-pr` in Flags, `argument-hint` and step 2.
- `README.md` - `autonomous` in the `sdlc` row of Plugins and a row in "What each skill does".

## Test plan
- Create-skill lint rules hold for `autonomous`; each `references/` path in SKILL.md exists; both symlinks resolve; `claude plugin validate skills/sdlc` lists `sdlc:autonomous`.
- `claude -p "/sdlc:autonomous <n>"` on a scratch task with no spec ends with an open Spec PR and an open Code PR whose gate lines pass but `approval`; a headless run cannot be answered, so it asked nothing (AC1).
- That report names each step it ran with its subagent; each step is a separate `Agent` call in the transcript, none a fork (AC2).
- After the run: no `APPROVED` review, no `[approval]` comment, both PRs open, no `merge-pr` or `setup` call in the transcript (AC3).
- `grep -rn -- '--auto' skills/sdlc/autonomous` finds only the rule that forbids it; no skill call in the transcript has `--auto` (AC4).
- The report's `## Assumptions` holds the `to-spec` approval line and every subagent assumption line (AC5).
- A scratch task whose spec leaves a decision open: the run stops in `implement-spec`, names the decision and the task, and opens no Code PR (AC6).
- `implement-spec <task>` on a task with only an open Spec PR stops as today; with `--spec-pr` the task branch holds the Spec PR head.

## Assumptions
- Owner's choices (2026-11-30): build on the unmerged Spec PR in the same run, and fix PR review findings in a fresh subagent when no thread needs a reply (one gh account). Rejected: stopping at the Spec PR, requiring a merged spec, stopping on findings.
- `--spec-pr` is a flag so an interactive `implement-spec` does not build on an unreviewed spec. Rejected: always accepting an open Spec PR.
- The report says to merge the Spec PR before the Code PR.
- A story with task sub-issues reaches `to-spec`, which stops on it; #213 adds the story target.
- The run stops on a failed check or a failed Official QA; fixing those is #212's continue-a-PR path.

## Open questions
- None.
