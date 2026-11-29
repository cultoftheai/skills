---
name: merge-pr
description: Use when an approved pull request is ready to merge. Checks the merge gates (a person's approval, green checks, no unanswered review thread, QA evidence for the head commit), merges the approved head untouched, leaves the task spec to a post-merge cleanup PR per specs.on_ship (archiving to .sdlc/specs/archived/, deleting, or keeping), and deletes the branch and worktree. Triggers - merge the PR, merge it, land this. Not for opening a PR or reviewing one.
argument-hint: "[pr] [--auto]"
---

## Dependencies

- **(cli tool) git** [Must] - Checks the QA commit, deletes the branch and worktree, and makes the cleanup PR.
- **(cli tool) gh** [Must] - GitHub official CLI. Reads the gates and merges the PR.

## Args

- **pr** [Optional] - Number of the pull request. Default: the PR of the current branch.

## Flags

- **--auto** [Optional] - Merge without a typed confirmation, and record that on the issue. In a solo-maintainer repository with no approval yet, it also counts as the maintainer's approval and records that on the PR. If absent, ask the person to confirm the merge.

## Flow Graph

```mermaid
flowchart TD
    A{1. Settings exist?}
    B[2. Run gates]
    C{3. Gates pass?}
    D{4. Merge confirmed?}
    E[5. Merge and clean up]
    F[6. Report]

    A -->|Yes| B
    A -->|No| F
    B --> C
    C -->|Yes| D
    C -->|Solo approved| B
    C -->|No| F
    D -->|Yes| E
    D -->|No| F
    E --> F
```

## Flow steps

1. **Settings exist?** - If `.sdlc/settings.json` exists, read `review.prefix` (fallback `:robot:`), `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), `specs.on_ship` (fallback `archive`), `work.path` (fallback `.sdlc/work`), `task.path` (fallback `.sdlc/task`) and `task.keep` (fallback `true`), and go to step 2. If not, stop and say `Run /setup first.`
2. **Run gates** - Get the PR with `gh pr view [pr] --json number,headRefName,body,closingIssuesReferences,author` and inspect `gh pr diff <pr> --name-only`. Fast-forward the PR branch to the PR head and do not push local commits. Read `references/gates.md`, check each gate as it says, and show the gate lines.
3. **Gates pass?** - If every gate passes, go to step 4. If `approval` is the only failed gate, its line reads `approval: fail - no solo approval from <author>`, and `--auto` is absent, ask the maintainer in chat to approve PR `#<pr>`: on yes, post `<review.prefix> [approval] approved in chat by @<author>` with `gh pr comment <pr> --body "<review.prefix> [approval] approved in chat by @<author>"` (where `<author>` is the PR author login from step 2) and go back to step 2; on no, name the failed approval gate and go to step 6. If the same conditions hold and `--auto` is passed, do not ask: post `<review.prefix> [approval] approved by --auto for @<author>` with `gh pr comment <pr> --body "<review.prefix> [approval] approved by --auto for @<author>"` and go back to step 2. Post it at most once per run: if the post fails, or the next gate run still fails `approval` (for example when `gh` is signed in as another account than `<author>`), name the failed approval gate and go to step 6. For any other failure, name each failed gate and who can clear it, then go to step 6.
4. **Merge confirmed?** - Choose the first merge method that `gh repo view --json squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed` allows, in that order. Without `--auto`, show the gate lines and the method, and ask the person to type `merge`. Any other answer goes to step 6. With `--auto`, do not ask. Comment on the issue, or on the PR when it closes no issue, under `## Assumptions`: merged without a typed confirmation, and the method you chose.
5. **Merge and clean up** - Run `gh pr merge <pr> --<method> --match-head-commit <head>`, where `<head>` is `git rev-parse HEAD`; do not push to the PR branch before the merge. Then read `references/after_merge.md`: set the issue stage and open any cleanup PR as it says, and show each result. Delete the remote branch with `git push origin --delete <branch>`. A branch that the repository already deleted is not an error. Remove the worktree of the branch and the local branch. If this session runs inside that worktree, read `references/harness.md` first.
6. **Report** - Give the report from the Output section.

## Rules

1. Never merge without a person's approval on the PR (a non-author person's GitHub approval, or in a solo-maintainer repository the PR author's approval comment on the PR). `--auto` removes the merge confirmation, not a gate; only in a solo-maintainer repository, when `approval` is the only failed gate with `no solo approval from <author>`, does `--auto` also count as the maintainer's approval (step 3).
2. Do not approve the PR, dismiss a review or resolve a thread yourself to make a gate pass; in a solo-maintainer repository, post the chat approval comment only after the maintainer explicitly approves in chat, or the `--auto` approval comment only when `--auto` is passed (step 3).
3. Do not merge with `--admin`, and do not pass this skill's `--auto` to `gh pr merge`.

## Output

- The merged PR, with the approved head merged untouched. On a Code PR with `specs.on_ship` set to `archive` (default) or `delete`, or `task.keep` set to `false`, a cleanup PR `sdlc/<issue>-cleanup` per closed issue that moves the task spec to `<specs.archive_path>/` or removes it (and the task folder) with `SDLC-Spec-Archive: true`.
- The issue at `done` (or `shaped` for a Spec/Design PR).
- A report: the gate lines, the merge commit, the stage set on each issue, and the cleanup PR (or why none was opened).
