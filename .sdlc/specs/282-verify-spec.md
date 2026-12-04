# Spec: Check a spec with `verify`

Task: #282. Story: #269. Epic: #264.
Written against `main` at 92d288d. Follows `.sdlc/task/264/DESIGN.md` §3 (check model) and §6 (ADRs 0071–0073). #283 and #284 add the other playbooks of `verify`.

## Data shape
- New skill `skills/sdlc/verify`. Arg `target`: a spec path, a PR, or an issue; with `--local`, a task or `-`. One flag, `--local`. `argument-hint: "<spec-path | pr | issue | task --local | - --local>"`.
- Flow as `plan-work`: 1 Load settings → 2 Read the target → 3 Name the checks → 4 Anything to check? → 5 Run the check → 6 Report.
- `references/checks.md`: how to read the head and the checks it has, and the first-match table V1–V7 of DESIGN §3 (check id, matches when, playbook, interim command).
- Interim rule: when the playbook of the named check is not in `playbooks/`, run nothing and give the interim command.
- The spec check posts one comment review `<review.prefix> [spec]` with `commit_id` = head on a Spec PR, and nothing on a spec path or an issue spec. A `[spec]` review counts only for its own `commit_id`.
- No round-limit question: `review.max_rounds` is not read.

## Seam
- `review/playbooks/spec.md` steps 1–7 are copied into `verify/playbooks/spec.md`. Only step 1 (no `max_rounds`), step 2 (no round question; SKILL.md resolves the target) and step 7 (go to SKILL.md step 6) change.
- `review/references/spec_brief.md` is copied unchanged; `review/references/threads.md` is copied without `## Resolve`.
- `review` and `qa` stay untouched (removed by #272). No test runner; file checks and desk runs hold it.

## Files
- `skills/sdlc/verify/SKILL.md`, `references/checks.md`, `references/threads.md`, `references/spec_brief.md`, `playbooks/spec.md` (new).
- `.claude/skills/verify`, `.agents/skills/verify` (new links, as for every skill).
- `docs/adr/0071-…`, `0072-…`, `0073-…` (new).
- `README.md` - `verify` in the Plugins row, a row before `retro`, section `### Checking with \`verify\``.

## Test plan
- AC1: Args hold one target and Flags only `--local`; `rg -n -- '--(level|playbook|verify|auto)' skills/sdlc/verify` finds only the interim commands of `review` in `checks.md`.
- AC2: step 3 names the checks of the head and the one to run before step 5; Rule 2 allows one check per run.
- AC3: desk run of `verify .sdlc/specs/282-verify-spec.md` names V1 and `spec.md` posts nothing; on a Spec PR the playbook posts one `COMMENT` review that starts with `<prefix> [spec]`.
- AC4: desk run on a Spec PR whose head has a `[spec]` review names V7, runs nothing, posts nothing.
- AC5: `spec.md` step 4 starts a fresh subagent with `spec_brief.md`; Rule 3 bars session text from the brief.
- AC6: `rg -n 'git commit|git push|gh issue create|resolveReviewThread|APPROVE|REQUEST_CHANGES' skills/sdlc/verify` finds only the Rules that forbid them.
- Create-skill lint holds; every `references/` and `playbooks/` path named exists, except the interim playbooks of #283 and #284; `claude plugin validate skills/sdlc` passes.

## Assumptions
- An issue target takes its open Code PR, else its open Spec PR, else its spec, which is checked as a spec path. Rejected: only spec paths and PRs.
- A closed or merged PR is an invalid target: there is no head to check.

## Open questions
- None.
