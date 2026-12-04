# Review threads

List, reply to and resolve the review threads of a pull request with `gh api graphql`. Run each command from the repo root. `<prefix>` is `review.prefix` (default `:robot:`).

## List

```sh
gh api graphql --paginate -F owner='{owner}' -F name='{repo}' -F number=<pr> -f query='
query($owner: String!, $name: String!, $number: Int!, $endCursor: String) {
  viewer { login }
  repository(owner: $owner, name: $name) {
    pullRequest(number: $number) {
      reviewThreads(first: 100, after: $endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes {
          id isResolved isOutdated path line viewerCanResolve
          comments(first: 100) { nodes { url body createdAt author { login __typename } } }
        }
      }
    }
  }
}' --jq '.data.viewer.login as $viewer
  | [.data.repository.pullRequest.reviewThreads.nodes[]
    | select(.isResolved | not)
    | [.comments.nodes[] | {author: (.author.login // "ghost"), bot: (.author.__typename == "Bot"), body, url, created_at: .createdAt}] as $comments
    | {id, path, line, outdated: .isOutdated, resolved: .isResolved, can_resolve: .viewerCanResolve,
       needs_reply: (($comments | length) > 0 and $comments[-1].author != $viewer),
       rounds: ([$comments[] | select(.author == $viewer and (.body | startswith("<prefix>")))] | length),
       comments: $comments}]'
```

- It prints a JSON array of the unresolved threads. To list all threads, leave out `select(.isResolved | not)`.
- `needs_reply` is true when the last comment is not from the current `gh` user. `rounds` counts the replies from the current `gh` user that start with `<prefix>`.
- With more than 100 threads, it prints one array for each page. Join them.

## Reply

The reply body must start with `<prefix>`. If it does not, post nothing.

```sh
gh api graphql -f thread=<thread-id> -F body=@<body-file> -f query='
mutation($thread: ID!, $body: String!) {
  addPullRequestReviewThreadReply(input: {pullRequestReviewThreadId: $thread, body: $body}) { comment { url } }
}' --jq '.data.addPullRequestReviewThreadReply.comment.url'
```

A reply is posted only when it prints the reply URL. If it prints nothing or fails, list the threads again before you retry.

## Resolve

Resolve a thread only when `review.resolve` is `author`, or at `autonomy.level` `full` as `## Answers at full` of `references/unattended.md` says.

```sh
gh api graphql -f thread=<thread-id> -f query='
mutation($thread: ID!) {
  resolveReviewThread(input: {threadId: $thread}) { thread { isResolved } }
}' --jq '.data.resolveReviewThread.thread.isResolved'
```

The thread is resolved only when it prints `true`.
