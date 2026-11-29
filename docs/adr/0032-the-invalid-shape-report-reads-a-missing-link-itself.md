# 32. The invalid shape report reads a missing link itself

## Status

Accepted

## Context

Each line of the `invalid shape` report gives the web link of the child and of the parent. On GitHub, the state read gives a `url` for the parent and for each sub-issue, but not for the input issue itself. On Jira, the tool gives an API `self` URL, not a web link.

## Decision

When the state read lacks the link of an issue, the playbook reads the issue again for it. On Jira, the link is `<site>/browse/<key>`, with `<site>` from the scheme and host of `self`, or, when `self` is a gateway URL on `https://api.atlassian.com/ex/jira/<cloud id>/`, from the site URL that the Jira tool gives for that cloud id. A read is not a change, so the playbook still changes nothing on the tracker. When no link can be had, the line gives the number or key and says that the link is missing.

## Rejected alternatives

- Add the link to `## Read state` in the tracker references. The references are shared by every playbook of `plan-work`, and the change would reach past the report playbook.

## Consequences

- A GitHub run on an issue in a wrong place makes one extra read, `gh issue view <n> --json url`.
- A Jira run through the API gateway makes one extra read for the site URL.
