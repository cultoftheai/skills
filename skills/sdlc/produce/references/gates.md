# Merge gates

Check the four gates from the repository root, on a checkout of the PR head. Show one line for each gate: `<gate>: pass - <detail>` or `<gate>: fail - <detail>`. The gates pass when all four pass.

Read the PR:

```sh
gh api graphql -F owner='{owner}' -F name='{repo}' -F number=<pr> -f query='
query($owner: String!, $name: String!, $number: Int!) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $number) {
      headRefOid reviewDecision author { login }
      files(first: 100) { nodes { path } }
      comments(last: 100) { nodes { body isMinimized author { __typename login } } }
      latestOpinionatedReviews(first: 100) { nodes { state author { __typename login } } }
      reviewThreads(first: 100) { nodes { isResolved comments(last: 1) { nodes { url author { login } } } } }
    }
  }
}' --jq '.data.repository.pullRequest'
```

## approval

A person is a review author whose `__typename` is `User` and who is not the PR author. Take the first line that applies:

1. A review in `latestOpinionatedReviews` is `CHANGES_REQUESTED`: `fail - changes requested by <logins>`.
2. No person's review is `APPROVED`, and the repository is not solo: `fail - no approval from a person`. The repository is solo when this prints exactly `["<author>"]`:
   `gh api 'repos/{owner}/{repo}/collaborators?affiliation=all&permission=push&per_page=100' --jq 'if length < 100 then [.[] | select(.type == "User" and .permissions.push) | .login] | unique else [] end'`
3. `reviewDecision` is `CHANGES_REQUESTED` or `REVIEW_REQUIRED`: `fail - GitHub review decision is <reviewDecision>`.
4. A person's review is `APPROVED`: `pass - approved by <logins>`.
5. A comment by the PR author (`__typename` `User`, `isMinimized` false) has a first non-empty line that, trimmed, starts with `<review.prefix> [approval]`, or is `/approve`, `approve`, `approved` or `lgtm` in any case, with an optional `.` or `!` at the end: `pass - approved by <author> (solo approval)`.
6. Otherwise: `fail - no solo approval from <author>`.

## checks

Run `gh pr checks <pr> --json name,bucket`. When it says `no checks reported`: `pass - no checks reported`. When a check has the bucket `fail` or `cancel`: `fail - failed: <names>`. When a check has the bucket `pending`: `fail - pending: <names>`. Otherwise: `pass - <count> green`.

## threads

An unresolved thread is unanswered when the author of its last comment is not the PR author. When one is unanswered: `fail - <count> unanswered: <urls>`. Otherwise: `pass - no unanswered thread`.

## qa

Take the first line that applies:

1. `git rev-parse HEAD` is not `headRefOid`: `fail - local HEAD <sha> is not the PR head <sha>`.
2. The PR has files and each path is under `<specs.path>/`: `pass - spec-only PR; no app QA required`.
3. No comment body starts with `<review.prefix> [qa]`: `fail - no Official QA comment found; run /sdlc:verify <pr> first`.
4. Take the newest such comment. Its result is the first word after `<review.prefix> [qa]` on its first line. Its commit is the value of its `Commit:` line. No `Commit:` line, a result that is not `pass` in any case, or a commit that `git rev-parse --verify --quiet <commit>^{commit}` does not find: `fail - <the reason>`.
5. The run counts for the PR head by the QA-for-head rule below: `pass - Official QA passed for <commit>`.
6. Otherwise: `fail - newest Official QA pass is for <commit>, but PR head <sha> also changes <up to five files>`.

QA-for-head rule: the run counts for the head when its commit is the head, or when `git merge-base --is-ancestor <commit> <head>` succeeds and each commit in `git rev-list <commit>..<head>` either touches only files under `<work.path>/` or `<specs.path>/` (`git diff --name-only <sha>^1 <sha>`), or carries the trailer `SDLC-Docs-Only: true` or `SDLC-Spec-Archive: true` (`git log -1 --format='%(trailers:key=SDLC-Docs-Only,key=SDLC-Spec-Archive,valueonly)' <sha>`, any case).
