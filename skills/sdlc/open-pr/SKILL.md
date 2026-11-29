---
name: open-pr
description: Use when a built and locally proven change is ready for review and needs a pull request. Checks that self-qa.md holds a pass for the head commit and no ephemeral work files are in the diff, then opens a clean Code PR with the goal, spec link, visual, evidence, risk and Closes #N, and moves the issue to review. Triggers - open the PR, open a PR for the task, create a pull request. Not for reviewing a PR or running QA.
argument-hint: "[task]"
---

## Dependencies

- **(cli tool) git** [Must] - Reads the branch, checks for clean diff, and pushes it.
- **(cli tool) gh** [Must] - Reads the issue and opens the pull request.

## Args

- **task** [Optional] - Issue number of the task. Default: none, for XS work, which has no issue.

## Flow Graph

```mermaid
flowchart TD
    A{1. Settings exist?}
    B[2. Load context]
    C{3. Evidence for head?}
    D[4. Write body]
    E[5. Open PR]
    F[6. Stop]

    A -->|No| F
    A -->|Yes| B
    B --> C
    C -->|No| F
    C -->|Yes| D
    D --> E
```

## Flow steps

1. **Settings exist?** - If `.sdlc/settings.json` exists, go to step 2. If not, go to step 6.
2. **Load context** - Read `default_branch`, `work.path` (fallback `.sdlc/work`), `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), and `task.path` (fallback `.sdlc/task`) from `.sdlc/settings.json`. The work folder is `<work.path>/<task>/`, or `<work.path>/xs/` for XS work. Find the merged spec at `<specs.path>/<task>-*.md` (excluding `*-design.md` and `<specs.archive_path>/`, fallback `<task.path>/<task>/SPEC.md`). Read the issue with `gh issue view <task>`, and inspect `git log` and `git diff --name-only origin/<default_branch>...HEAD` plus `git status --porcelain`.
3. **Evidence for head?** - Verify that zero files under `<work.path>/` (or `self-review.md` / `self-qa.md`) appear in `git diff --name-only origin/<default_branch>...HEAD` or staged changes, then read the newest `## Run` in `<work-folder>/self-qa.md` (or the legacy `QA.md` when only it exists). Then check that the newest run is a pass for HEAD: its `Result` is `pass`, and its `Commit` is HEAD, or an ancestor of HEAD (`git merge-base --is-ancestor <commit> HEAD`) where each commit in `git rev-list <commit>..HEAD` touches only files under `<work-folder>/` or `<specs.path>/` (`git diff --name-only <sha>^1 <sha>`), or carries the trailer `SDLC-Docs-Only: true` or `SDLC-Spec-Archive: true` (`git log -1 --format='%(trailers:key=SDLC-Docs-Only,key=SDLC-Spec-Archive,valueonly)' <sha>`). If the diff is clean of ephemeral work files and the newest run is a pass for HEAD, go to step 4. If not, go to step 6.
4. **Write body** - Fill `assets/pr_body.md` in a temporary file outside the repository (never commit it). Take the evidence from the newest run in `<work-folder>/self-qa.md`. Keep the `Local review: ran before QA.` line only when `<work-folder>/self-review.md` exists, its `Status` is `passed`, and its `Reviewed` commit is `HEAD` or an ancestor of `HEAD` (`git merge-base --is-ancestor <reviewed> HEAD`); remove it in every other case. Include `Spec: <spec-path>` when a spec file exists, and leave out `Closes #<task>` for XS work.
5. **Open PR** - Run `git push -u origin HEAD`. Run `gh pr create --base <default_branch> --body-file <tmp-file>` with an imperative title. Then, except for XS work, set the stage to `review` with `gh issue edit <task> --add-label review --remove-label <other stage labels on the issue>`. Read the labels with `gh issue view <task> --json labels`, and leave out `--remove-label` when the issue has no other stage label. Give the PR link.
6. **Stop** - Open no PR. Say why: no settings, tracked/committed ephemeral files under `<work.path>/`, or why the newest run is not a pass for HEAD. Say `Run /setup first.` when the settings are missing. If ephemeral files under `<work.path>/` are tracked or committed, say to remove them from git and run `open-pr` again.

## Rules

1. Never open a PR when the newest run in `self-qa.md` is not a pass for HEAD, or when files under `<work.path>/` are tracked or committed in the branch diff. Do not run `qa`, edit `self-qa.md`, or move HEAD to get past the check.
2. Claim only checks that the newest run in `self-qa.md` holds.
3. Call a change hard to reverse when it transforms or drops data. Do the same when it has an effect outside the system, such as an email, a payment or a call to a third party.
4. A text visual goes in the body. `gh` cannot attach a screenshot, so name the screen a person must add.
5. Write each assumption under the `## Assumptions` heading of the body.
