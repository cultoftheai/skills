# 27. Setup ships generic guides outside its templates

## Status

Accepted

## Context

Step 8 of `setup` fills each part of a guide that the answers and the repository do not cover. It needs a source for that part.

## Decision

`setup` ships one generic guide for each key in `skills/sdlc/setup/assets/guides/`: `development.md`, `code_review.md` and `qa.md`. Each holds short, plain rules and no placeholders. `references/guides.md` sets the order of sources: the answers first, then the repository, then the generic guide.

## Rejected alternatives

- Put the guides in `assets/templates/`. Step 7 copies every file in that folder to `.sdlc/templates/`, so the guides would also land there.
- Write the rest from the model's own knowledge with no file. Each run could then give different rules, and no one could review them in the repository.
- Use placeholders such as `<test command>`. A file with placeholders left in it is no better than a TODO-only guide.

## Consequences

- The generic rules can be reviewed and changed in one place.
- A change to a generic guide does not change a guide file that a repository already wrote.
