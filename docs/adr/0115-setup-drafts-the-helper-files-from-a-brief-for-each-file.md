# 115. Setup drafts the helper files from a brief for each file

## Status

Accepted. Amends ADR 26 and ADR 27: `references/guides.md` is replaced by `references/files.md` and `references/files/<kind>.md`, and `assets/guides/` is renamed to `assets/files/`.

## Context

The guide step asked three or four questions and filled the rest from a generic guide. It did not show where a line came from, it did not check commands, and it covered only the three guide keys. A repository also has other files that people and agents read, such as a PR template, `CODEOWNERS` and `AGENTS.md`.

## Decision

`references/files.md` lists six kinds: `development`, `code_review`, `qa`, `pr_template`, `codeowners` and `agents`. Each kind has a path rule, a condition to offer it, and a brief. The brief gives the sections and a suggestion for each, what to scan, the overlap files, the questions, good and bad rules, checks and a size. `write_file.md` audits the file and its overlaps, scans the repository, shows an outline where each line names its source, asks only what the scan did not answer, drafts, checks the draft and writes after a yes. The three extra kinds get no settings key, because no skill reads them. When group 3 finds no guide file, it offers a default name in place of `null`. A guide that is declined and has no file is set to `null`.

## Rejected alternatives

- Add settings keys for the PR template, `CODEOWNERS` and the agent file. No skill reads them, so a key would only hold a path that the detection already finds.
- Write `CODEOWNERS` from a generic file. A wrong owner blocks merges, so each owner must come from the history or an answer.
- Copy the guides into the agent file. Agents load it in every session, so it links to the guides.

## Consequences

- A guide key that points to a missing file no longer stays after a run.
- `produce` does not read the PR template, because it writes its own PR body.
