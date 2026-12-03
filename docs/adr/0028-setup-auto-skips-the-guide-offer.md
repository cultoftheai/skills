# 28. setup --auto skips the guide offer

## Status

Accepted

## Context

With `--auto`, `setup` asks nothing. Step 8 needs the person's answers and a yes before it writes a guide file.

## Decision

With `--auto`, `setup` skips step 8. The report lists each guide that is not `null` as kept, because the file is not touched.

## Rejected alternatives

- Write the guides from the repository and the generic guides without asking. A file would then change with no yes, which Rule 4 forbids.
- Add a fourth report word, "skipped". The three words written, kept and declined already cover it, and `--auto` goes away later (#154, #216).

## Consequences

- An unattended `setup` run leaves every guide file as it is.
