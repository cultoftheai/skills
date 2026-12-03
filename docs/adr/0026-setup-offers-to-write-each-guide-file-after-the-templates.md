# 26. Setup offers to write each guide file after the templates

## Status

Accepted

## Context

`setup` recorded a path for `guides.development`, `guides.code_review` and `guides.qa`, but never wrote the file. Rule 3 said "Never create a guide file". A missing, empty or TODO-only file still counted as a guide, so `to-spec`, `implement-spec`, `review` and `qa` ran with no real rules.

## Decision

`setup` has a new step 8, Offer guides, after step 7, Offer templates. For each of the three keys that is not `null`, it asks yes or no. On yes, it asks the questions in `references/guides.md`, reads the repository files listed there, fills the rest from the generic guide, and shows the finished file. It writes the file only after a yes and does not commit it. The report gives each guide as written, kept or declined. Rule 3 now allows a guide file only at step 8, after a yes, and never for a `null` key.

## Rejected alternatives

- Ask about the guide content in group 3 of the questions. Step 3 skips the groups when every key is kept, so a second run would not offer the files.
- Create a guide file when its key is `null`. That adds a new path to the settings, which is a separate story (#58).
- Write the file without showing it. The person must see and approve every change outside the settings file (Rule 4).

## Consequences

- Each run of `setup` asks one more yes or no question for each guide that is not `null`, also when every key is kept.
- "Kept" means the file stays as it was, also when it is missing. A file is missing only when an earlier settings file kept its path, because a guide with no file is still set to `null`.
