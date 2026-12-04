# Document the PR

State: `not documented`. The input is the open Code PR `<pr>` of the task, with no docs commit and no docs-skip comment, as `references/pr_state.md` read it. `<prefix>` is `review.prefix`.

## Steps

1. **Load context** - Take `headRefName` and `headRefOid` from `gh pr view <pr> --json headRefName,headRefOid`. Read the diff with `git diff origin/<default_branch>...<headRefOid>`, without the files under `<work.path>/`, `<task.path>/` and `<specs.path>/`. Read the spec: `<specs.path>/<task>-*.md` at `<headRefOid>` or on `origin/<default_branch>`, outside `<specs.archive_path>/`, the legacy `<task.path>/<task>/SPEC.md`, or the issue comment that starts with `## SPEC.md`. Read the QA facts: the newest PR comment that starts with `<prefix> [qa]`, else the newest `## Run` of `<work-folder>/self-qa.md` that `references/evidence.md` finds, else none.
2. **Worth documenting?** - If the diff changes nothing a reader would look up (an internal refactor, tests only, build files), note the reason and go to step 7. If not, go to step 3.
3. **Find the worktree** - Run `git worktree list --porcelain`. When a worktree has `branch refs/heads/<headRefName>`, use it if `git status --porcelain --untracked-files=no` there is empty and its `HEAD` is `<headRefOid>`. If not, change nothing, say to commit, push or pull that worktree first, and go to SKILL.md step 6. With no such worktree, run `git worktree add --detach <tmp-dir> <headRefOid>` with a temporary folder outside the repository, and use it. Run steps 4 to 7 in this worktree.
4. **Compare with spec** - List each point where the spec and the diff or the QA facts disagree, for example a dropped option, a renamed setting or a changed default. The diff and the QA facts win. With no spec, list none.
5. **Edit docs** - Find the docs the project already has: README files, a docs folder and the pages they link to. Write how the change works now: behaviour, configuration and extension points. Edit the page a reader opens first for this topic. Add a page only when no page covers the topic.
6. **Write ADRs** - Find each decision in the spec that the diff carries out and that names the alternatives it rejected. Write one ADR for each, in the folder and format of the existing ADRs. If there are none, create `docs/adr/NNNN-<slug>.md` with Status, Context, Decision, Rejected alternatives and Consequences.
7. **Commit or comment** - If steps 5 and 6 changed a file, commit the docs changes in one commit. Use the subject `Document <topic>`, and add ` in ADRs <N> and <M>` when step 6 wrote ADRs. Start the body with `Spec differences:` and list the differences from step 4. End the message with the trailer `SDLC-Docs-Only: true`. Push with `git push origin HEAD:<headRefName>`. If no file changed, write `<prefix> [docs] none: <reason>` to a temporary file outside the repository and post it with `gh pr comment <pr> --body-file <tmp-file>`. The reason is the one from step 2, or "no page or ADR needed a change". If the push is refused, say so, and give the commit SHA when the worktree is temporary. Remove the temporary worktree of step 3, if any. Go to SKILL.md step 6.

## Rules

1. Never ask the person a question.
2. Every statement you add to the docs must come from the diff or the QA facts. Use the spec only for the reason behind a change that the diff confirms.
3. Do not put plans, task ids or restated requirements in the docs. Rejected alternatives go only into an ADR.
4. Change only documentation files. Do not change code, tests, config, labels, the spec, the task folder or the work folder. The `SDLC-Docs-Only` trailer promises that behaviour did not change.
5. Push at most one commit, and never force-push. When the push is refused, say so. A commit in a temporary worktree is then dropped with it, and the next run makes it again.
6. Post at most one docs-skip comment, and only when no commit was pushed.

## Output

- One docs commit on the PR branch, or one `<prefix> [docs] none:` comment on the PR, and for the report: the pages changed, the ADRs added, each difference between the spec and the build, or the reason for the skip. Next step: `/sdlc:produce <pr>`. After a stop: the cause, and what the person must do first.
