# 104. Full runs only in the repos that autonomy.full_repos lists

## Status

Accepted.

## Context

A settings file is often copied from one repo to another. A `full` level copied into a real project would merge PRs there with no person. `setup` must make `full` hard to turn on by accident.

## Decision

`autonomy.full_repos` is a list of `owner/repo` names, as `gh repo view --json nameWithOwner` gives them. The default is `[]`. `setup` asks it only when the level is `full`, kept or answered, and offers the current repo. With `step` or `roles` it is not asked: a valid list is kept, and a missing one gets `[]`. A `full` run refuses before any change in a repo that the list does not name.

## Rejected alternatives

- A boolean such as `autonomy.full: true`. It travels with a copied file and turns `full` on in the next repo.
- Match the `origin` URL. The same repo has HTTPS and SSH URLs and forks, and `gh` already names the repo in one form.
- Patterns such as `owner/*`. One pattern could take in a real project later.
- Always ask the list. At `step` and `roles` it does nothing, and the question would make `full` look like the normal path.

## Consequences

- A copied settings file with `full` refuses to run in a repo that is not listed.
- A team that renames or moves a scratch repo must update the list.
- A list left over after the level goes back to `step` or `roles` does nothing.
