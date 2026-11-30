# 20. Review runs one playbook without selection with the --playbook flag

## Status

Accepted

## Context

`handle-review <pr>` answered the threads of any PR for any `gh` user, and changed nothing on a PR with no thread to answer. Automatic selection in `review` cannot tell a person who answers threads from a reviewer, so it runs `feedback` only on the `gh` user's own PR (ADR 0019).

## Decision

`review` takes `--playbook <code|spec|feedback>`. It skips the playbook table and runs that playbook when the target fits it: `feedback` needs a PR and no `--local` or `--verify`, `spec` needs what its row accepts, and `code` needs what its row accepts. A target that does not fit stops in step 3 with a message that names the playbook and the reason. Without settings, only `--playbook feedback` runs. `review <pr> --playbook feedback` replaces `handle-review <pr>`, and the README maps `handle-review` to it.

## Rejected alternatives

- Accept that only the PR author can answer threads. The second acceptance criterion of #161 keeps today's `handle-review` behaviour.
- A `--feedback` flag only. One flag for each playbook would grow with every new playbook.
- Keep `handle-review` as a skill. The epic folds it into `review`.

## Consequences

- Without `--playbook`, selection works as ADR 0019 says.
- A wrong `--playbook` never falls back to the table.
