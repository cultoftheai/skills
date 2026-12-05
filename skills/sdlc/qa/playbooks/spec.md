# Spec review

State: `spec review`. Input: a spec path, a Spec PR, or the spec of an issue, and the head commit from SKILL.md step 3. It verifies the spec from a fresh context against the five spec questions and the codebase, posts one comment review on a Spec PR, and reports the findings by severity. It advises only.

## Steps

1. **Read the guide** - The development guide is `CONTRIBUTING.md` at the repo root. If it is missing or empty, note that the run has no development guide.
2. **Resolve target** - On a PR, go to step 3. On a spec, extract the issue number from a leading `<id>-` filename or `Task: #<id>` / `Story: #<id>`.3. **Collect inputs** - Make a temporary folder outside the repository. On a PR, save the diff from `gh pr diff <pr>`, the head SHA, and the spec path changed in the PR. Read the PR body (`gh pr view <pr> --json body,closingIssuesReferences`) and extract the linked issue from `Spec for #<id>`, falling back to `closingIssuesReferences`. On a spec, note the spec path and the head commit from SKILL.md step 3. For both, save the issue body from `gh issue view <issue> --json title,body,parent`.
4. **Brief verifier** - Read `references/spec_brief.md`. Follow `orchestrator` to start one fresh-context subagent with that brief and the collected paths and SHAs.
5. **Verify findings** - Read the findings JSON file. Check that every cited `path` and `line` in the spec exists. Drop a finding only when its citation does not exist, and say so in the report. Keep at most the five most severe findings (`blocking` first, then `should-fix`, then `nit`).
6. **Post review** - On a PR, post one review with `gh api repos/{owner}/{repo}/pulls/<pr>/reviews --input <file>`. Set `event` to `COMMENT` and `commit_id` to the head SHA. Put each finding with a line inside the PR diff as an inline comment starting with `:robot: [spec] <severity>:`. Put the remaining findings and the five-question summary in the review body, starting with `:robot: [spec]`. On a spec, skip this step and post nothing.
7. **Report** - Add the report from the Output section of this file. Go to SKILL.md step 6.

## Rules

1. Put nothing from this session in the brief: no summary, plan, reasoning or opinion about the spec. Give only the paths and numbers that the brief asks for.
2. Do not drop or soften a finding because you disagree with it. A person decides.
3. Advise only. Never approve, request changes, merge, commit, push, open an issue, resolve a review thread, edit the spec or write a file in the repository.

## Output

- On a PR: one comment review starting with `:robot: [spec]` with inline diff comments.
- A report: the findings by severity, blocking first, each with its location and evidence, plus the five-question summary and the path of the findings file (and the review link on a PR).
