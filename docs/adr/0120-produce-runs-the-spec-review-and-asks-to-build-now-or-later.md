# 120. Produce runs the spec review and asks to build now or later after the Spec PR opens

## Status

Accepted. Amends ADR 119: with `specs.delivery` `pr`, `write_spec.md` goes on to the spec review after it opens the Spec PR. Amends ADR 92: an unattended run that opened a Spec PR stops after its spec review, whatever `specs.build_after` says. Keeps `specs.build_after` for the runs that do not take **Build now**.

## Context

After `write_spec.md` opened a Spec PR (ADR 119), the run ended. The next `produce` run named the review row of `spec in review` as "qa `spec.md`" and only printed `/sdlc:qa <spr>`. The person ran the review by hand, although `qa` already runs it in a fresh subagent that gets only paths and SHAs. After the review, nothing asked whether to build the task now. The person had to retype the task for each run.

`specs.build_after` decides whether a reviewed open Spec PR is ready (`review`) or must merge first (`merge`). The unattended loop of `produce` relies on it to go on from a reviewed Spec PR.

## Decision

- A new playbook `review_spec.md` runs on the review row of `spec in review`. `write_spec.md` runs it right after it opens a Spec PR, when `spec` is in `review.checks`.
- It starts one fresh subagent, through `orchestrator` when it is installed, that runs `/sdlc:qa <spr>`. The brief holds only the Spec PR number, the spec path and the head SHA, and nothing from the session that wrote the spec. `produce` reports the verdict and the findings from the result of the subagent.
- It reports the verdict and each finding. With a `blocking` or `should-fix` finding, it offers no build choice. It gives `/sdlc:produce <task>` when the state row names a playbook, else the next step of the row.
- On a pass, it asks the person: **Build now** or **Later**.
  - Build now runs `merge.md` on the Spec PR with all its gates, the chat approval and the typed `merge`. Then it reads the state again and, on `spec ready`, runs `implement_spec.md`, which creates the task branch from the updated `origin/<default_branch>`. A failed gate stops the run and names who can clear it. The next step is a bare `/sdlc:produce`.
  - Later changes nothing more and gives `/sdlc:produce <task>`.
- Rule 2 of `produce` keeps one playbook per run, with this chain as its one exception: `write_spec.md` may go on to `review_spec.md`, and Build now runs `merge.md` and then `implement_spec.md`, whether `review_spec.md` started from `write_spec.md` or from the `spec in review` row.
- `target` of `produce` is Optional. With no target, the run takes the target of the newest `produce` run in this conversation, and a PR target stands for its task. With none, it asks.
- `specs.build_after` stays. Build now always merges first. The key still decides what Later, a new conversation and a later unattended run do with a reviewed open Spec PR.
- An unattended run asks nothing. A subagent run of `write_spec.md` does not go on to `review_spec.md`. The loop runs the spec review as its own qa step in a fresh subagent, or hands off to `qa` at `roles`. When the run opened the Spec PR, it then stops with "spec reviewed: Spec PR #<spr> left for review", whatever the verdict and `specs.build_after`. The stop ends the task, not the run of a story. The build choice gets Later with no prompt, in case `review_spec.md` runs.

## Rejected alternatives

- Let Build now replace `specs.build_after`. An unattended run with `review` builds on the open Spec PR today, and the `step` and `roles` rows must behave as before.
- Let Build now build on the open Spec PR when `build_after` is `review`. The issue asks Build now to merge first, and a merged spec spares the Code PR the `spec PR to merge` state.
- Run `/sdlc:qa <spr>` in the produce session. Its verifier subagent gets a fresh context, but the session that wrote the spec then checks and posts the findings, and the issue asks for a fresh subagent with no context of the writer.
- Run the review only on the next `produce` run. That keeps the hand-off the issue removes.
- Let the unattended run go on after the spec review as `specs.build_after` says, so with `review` it builds on the open Spec PR in the same run. The issue asks the run to stop with the Spec PR open for review, so a person can read the spec before any code is built on it.
- Suggest a bare `/sdlc:produce` as every next step. A next step is often run in a new session or a subagent, where no conversation holds the target.

## Consequences

- With `specs.delivery` `pr` and `spec` in `review.checks`, one attended run writes the spec, opens the Spec PR, reviews it and can go on to merge and build.
- Build now in a team repository with no approval from another person stops at the `approval` gate of `merge.md`.
- The subagent runs `qa`, which starts its own verifier subagent, as the unattended loop already does with its qa steps.
- A Spec PR with no `spec` in `review.checks` gets no automatic review and no build choice.
- The Code PR of a task built through Build now never waits on `spec PR to merge`.
- An unattended run on a task with no spec now ends at its Spec PR, at every level. A second run builds it, as `specs.build_after` says. `--until "spec ready"` still stops there when the passing review makes the Spec PR ready.
