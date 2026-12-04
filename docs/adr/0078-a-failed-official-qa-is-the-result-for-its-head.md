# 78. A failed Official QA is the result for its head

## Status

Accepted

## Context

The Official QA comment of `qa` holds `pass` or `fail` and the commit it checked. `verify` must tell whether the head still needs QA. A QA run can also take long enough that the author pushes a new head before it ends.

## Decision

An Official QA comment counts for its head whether it says `pass` or `fail`. `verify` does not run QA again on a head that has a result. `produce` repairs a fail, which moves the head and asks for QA again. The playbook posts a result only for the head it checked: when `headRefOid` has moved by the end of the run, or the head cannot be checked out cleanly, it posts nothing and says why.

## Rejected alternatives

- Run QA again on the same head until it passes. The same code gives the same result, and a retry can hide a flaky failure.
- Post the result for the old commit when the head moved. The comment would be the newest `[qa]` comment, yet say nothing about the code under review.

## Consequences

- After a fail, `verify` names no check for that head; the next step is a repair in `produce`.
- A flaky QA run needs a new commit, or a person, to run again.
