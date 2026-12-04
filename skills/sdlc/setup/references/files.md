# Helper files

Each helper file that `setup` can write. SKILL.md step 3 reads this table, and step 6 runs `playbooks/write_file.md` for each row in this order.

| Kind | Path | Offer when | Read by |
| --- | --- | --- | --- |
| `development` | `guides.development` of the settings | The key is not `null` | `produce` before it writes a spec, builds, proves a branch, makes a fix or answers a review. `qa` in the spec check. |
| `code_review` | `guides.code_review` of the settings | The key is not `null` | `produce` when it answers a review. `qa` in the code review, where a `guide` reviewer checks the diff against each rule. |
| `qa` | `guides.qa` of the settings | The key is not `null` | `produce` in the local QA. `qa` in Official QA, where a fresh agent gets only this file to start the app. |
| `pr_template` | The first that exists of `.github/pull_request_template.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `PULL_REQUEST_TEMPLATE.md` and `docs/pull_request_template.md`. Else `.github/pull_request_template.md` | The `origin` host is `github.com` | People who open a PR on GitHub. `produce` writes its own PR body and does not read it. |
| `codeowners` | The first that exists of `.github/CODEOWNERS`, `CODEOWNERS` and `docs/CODEOWNERS`. Else `.github/CODEOWNERS` | The `origin` host is `github.com`, and `git shortlog -sn --no-merges --since="1 year ago" HEAD` shows two or more authors that are not bots, or the file exists | GitHub, which asks the owners of each changed path for a review. |
| `agents` | `AGENTS.md` when it exists. Else `CLAUDE.md` when it exists. Else `AGENTS.md` | Always | Coding agents in every session. Claude Code reads `CLAUDE.md`. Codex and most other agents read `AGENTS.md`. |

## Status

- `missing`: the file does not exist.
- `empty`: the file has no text.
- `todo-only`: the file has only headings, comments, TODO lines and placeholders.
- `has content`: any other file.

A file with the status `has content` is drafted again only with the mode `reset` or the `file` arg.
