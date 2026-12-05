# 120. Produce runs the spec review and asks to build now or later after the Spec PR opens

## Status

Accepted. Amends ADR 119: with `specs.delivery` `pr`, `write_spec.md` goes on to the spec review after it opens the Spec PR. Keeps `specs.build_after` for the runs that do not take **Build now**.

## Context

After `write_spec.md` opened a Spec PR (ADR 119), the run ended. The next `produce` run named the review row of `spec in review` as "qa `spec.md`" and only printed `/sdlc:qa <spr>`. The person ran the review by hand, although `qa` already runs it in a fresh subagent that gets only paths and SHAs. After the review, nothing asked whether to build the task now. The person had to retype the task for each run.

`specs.build_after` decides whether a reviewed open Spec PR is ready (`review`) or must merge first (`merge`). The unattended loop of `produce` and the README recipe `--until "spec ready"` rely on it.

## Decision

- A new playbook `review_spec.md` runs on the review row of `spec in review`. `write_spec.md` runs it right after it opens a Spec PR, when `spec` is in `review.checks`.
- It runs `/sdlc:qa <spr>` in the session. The spec review of `qa` starts the fresh verifier subagent with only paths and SHAs, so the writer adds nothing to its brief.
- It reports the verdict and each finding. With a `blocking` or `should-fix` finding, it offers no build choice and gives the next step of the state.
- On a pass, it asks the person: **Build now** or **Later**.
  - Build now runs `merge.md` on the Spec PR with all its gates, the chat approval and the typed `merge`. Then it reads the state again and, on `spec ready`, runs `implement_spec.md`, which creates the task branch from the updated `origin/<default_branch>`. A failed gate stops the run and names who can clear it. The next step is a bare `/sdlc:produce`.
  - Later changes nothing more and gives `/sdlc:produce <task>`.
- Rule 2 of `produce` keeps one playbook per run, with this chain as its one exception.
- `target` of `produce` is Optional. With no target, the run takes the target of the newest `produce` run in this conversation, and a PR target stands for its task. With none, it asks.
- `specs.build_after` stays. Build now always merges first. The key still decides what Later, a new conversation and an unattended run do with a reviewed open Spec PR.
- The unattended loop is as before. Its qa step runs the spec review in its own subagent, or hands off to `qa` at `roles`. A subagent run of `write_spec.md` does not go on to the review, and the build choice gets Later with no prompt.

## Rejected alternatives

- Let Build now replace `specs.build_after`. An unattended run with `review` builds on the open Spec PR today, and the `step` and `roles` rows must behave as before.
- Let Build now build on the open Spec PR when `build_after` is `review`. The issue asks Build now to merge first, and a merged spec spares the Code PR the `spec PR to merge` state.
- Start a produce subagent that runs `qa`. `qa` then starts its verifier inside a subagent, which a harness may not allow. `qa` already gives the review its fresh context.
- Run the review only on the next `produce` run. That keeps the hand-off the issue removes.
- Stop the whole unattended run after the spec review. That changes `step` and breaks the `--until "spec ready"` recipe.
- Suggest a bare `/sdlc:produce` as every next step. A next step is often run in a new session or a subagent, where no conversation holds the target.

## Consequences

- With `specs.delivery` `pr` and `spec` in `review.checks`, one attended run writes the spec, opens the Spec PR, reviews it and can go on to merge and build.
- Build now in a team repository with no approval from another person stops at the `approval` gate of `merge.md`.
- A Spec PR with no `spec` in `review.checks` gets no automatic review and no build choice.
- The Code PR of a task built through Build now never waits on `spec PR to merge`.
