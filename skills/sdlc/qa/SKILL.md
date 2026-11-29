---
name: qa
description: Use when a pull request or a built local branch must be shown to work on its real surface. Defaults to Official PR QA in a fresh context on the PR head (posting one Official QA report comment on the PR); with --local, runs author-side self-QA and writes self-qa.md in .sdlc/work without committing. Triggers - QA the PR, QA the task, verify the change, run QA, check it works. Not for writing tests or fixing code.
argument-hint: "[target] [--local] [--auto]"
---

## Dependencies

- **(skill) `orchestrator`** [Optional] - Says how to start and brief the fresh-context Official QA subagent on a PR. Ships in the `misc` plugin. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result. If you cannot start one, stop and say so.
- **(cli tool) git** [Must] - Names the commit under test, fetches the PR head, and checks for uncommitted code changes.
- **(cli tool) gh** [Must] - Reads the PR and acceptance criteria on the issue, and posts the Official QA comment.

## Args

- **target** [Optional] - Pull request number (Official PR QA), or task issue number / `-` (with `--local` for self-QA or a no-ticket fix). Default: none, for a `--local` no-ticket fix or current-branch PR with `--auto`.

## Flags

- **--local** [Optional] - Runs author-side self-QA and writes `<work.path>/<id>/self-qa.md` without committing (default when `target` is `-`, omitted without a branch PR, or a non-PR task issue).
- **--auto** [Optional] - Never ask. With no `target` and no `--local`, proves the PR of the current branch (or `--local -` if none).

## Flow Graph

```mermaid
flowchart TD
    A{1. Settings exist?}
    B[2. Load context]
    C{3. Ready to run?}
    D[4. Run checks]
    E[5. Record run]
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
2. **Load context** - Read `work.path` (fallback `.sdlc/work`), `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), `task.path` (fallback `.sdlc/task`), `spec.storage`, `review.prefix` (fallback `:robot:`), and `guides.qa` from `.sdlc/settings.json`. Select mode: when `--local` is absent and `target` (or the current branch PR when `--auto` has no `target`) resolves via `gh pr view <target> --json number,headRefOid,closingIssuesReferences,files` to a PR, run **Official PR QA**; otherwise run **Local self-QA**. In Official PR QA, if `files` is non-empty and every path is under `<specs.path>/` (Spec-only PR), go to step 6; otherwise resolve `<task>` from `closingIssuesReferences` (none for a no-ticket fix). In Local self-QA, create `<work.path>/<task>/` (or `<work.path>/fix/` for `-` or omitted) with `mkdir -p`, never stage or commit it, and warn if `git check-ignore -q <work.path>` fails. In both modes, read the acceptance criteria with `gh issue view <task>` (when `<task>` exists) and the test plan from `<specs.path>/<task>-*.md` (excluding `<specs.archive_path>/`, fallback `<task.path>/<task>/SPEC.md` or issue comment `## SPEC.md` when `spec.storage` is `issue_comment`). If `guides.qa` is `null`, say that the run has no QA guide.
3. **Ready to run?** - In Local self-QA, run `git status --porcelain -- . ":!<work.path>"`; if any file outside `<work.path>/` has changes, go to step 6, and verify the app, endpoint, or command runs as `guides.qa` says (go to step 6 if it fails). In Official PR QA, run `git fetch origin pull/<pr>/head`; use the current checkout only if `HEAD` equals `headRefOid` and `git status --porcelain -- . ":!<work.path>"` is empty, otherwise attach a clean detached worktree at `headRefOid` outside the repo (remove it after step 4). If the PR head cannot be checked out cleanly, go to step 6.
4. **Run checks** - In Local self-QA, check each acceptance criterion on the real surface and record the exact command or action and what you saw. In Official PR QA, save the issue body and spec/test-plan inputs in a temporary folder outside the repo, read `references/official_qa_brief.md`, and follow `orchestrator` to start one fresh-context subagent against the clean PR head checkout (`headRefOid`). Read the subagent's JSON output, verify `commit` equals current `headRefOid` (re-check `gh pr view <pr> --json headRefOid`) and that every cited command/action and observation is recorded.
5. **Record run** - In Local self-QA, prepend the run below at the top of `<work-folder>/self-qa.md` without committing it, and on a pass check it as `open-pr` does: the newest `## Run` in `<work-folder>/self-qa.md` has `Result: pass` and a `Commit` that counts for HEAD (the commit is HEAD, or an ancestor of HEAD followed only by commits that touch only `<work-folder>/` or `<specs.path>/`, or carry the trailer `SDLC-Docs-Only: true` or `SDLC-Spec-Archive: true`). Fix `self-qa.md` until it does. In Official PR QA, write the Official QA report below to a temporary file outside the repo and post one PR comment with `gh pr comment <pr> --body-file <tmp-file>` (check `headRefOid` still matches).
6. **Stop** - Write nothing to `self-qa.md` and post no PR comment. Say why the run stopped: missing settings, Spec-only PR (no app QA needed), uncommitted changes, PR head mismatch, or what you tried and the error. Say `Run /setup first.` when settings are missing.

Local `self-qa.md` entry:
```
## Run <ISO date>
Commit: <full sha of HEAD>
Result: pass|fail
### Steps
- <command or action> -> <what you saw>
```

Official QA PR comment:
```
<review.prefix> [qa] <pass|fail>
Commit: <full 40-char headRefOid>
Date: <ISO date>

### Checks
- <command or action> -> <what you saw>
```

## Rules

1. A check passes only on the real surface. A clean build and green tests are not a pass for behaviour that a user, API client or operator sees.
2. The run is a pass only when every check passed. A check that you skipped or could not run makes the run a fail.
3. Write what you saw, not what you expected. On a fail, write enough for `implement-spec` to reproduce it.
4. Do not change code. `implement-spec` fixes what `qa` finds.
5. Never edit an older `self-qa.md` run or delete an older Official QA PR comment. Describe screens in words.
6. Write each assumption, such as how you started the app without a QA guide, under `## Assumptions` directly below the run or `### Checks`.
