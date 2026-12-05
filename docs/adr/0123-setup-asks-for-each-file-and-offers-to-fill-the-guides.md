# 123. Setup asks for each file and offers to fill the guides

## Status

Accepted. Amends ADR 122: `setup` asks one yes or no for each missing file in place of one yes or no for all of them, and offers to fill the guides.

## Context

After ADR 122, `setup` asked one yes or no for all missing files and copied basic guides. A person could not pick some files and skip others. The guides stayed generic until someone edited them by hand.

## Decision

- `setup` says whether `.sdlc/` exists and lists each present file as kept.
- It asks one yes or no for each missing file: `SDLC.md`, `CONTRIBUTING.md`, `REVIEWING.md`, `TESTING.md`, and the templates as one item. It creates the `.sdlc` folders and the `work/` line of `.sdlc/.gitignore` without asking.
- It sums up each path as created, kept or declined.
- It offers to fill the guides it created and the guides that are still the basic file. `references/fill.md` says what to scan for each guide and what to ask. It asks only what the scan does not answer, in one turn, and writes each guide after a yes for that guide.

## Rejected alternatives

- Restore the long per-file briefs of ADR 115. One short reference file is enough for three guides.
- Fill `SDLC.md` and the templates too. They describe the skills, not the repository.

## Consequences

- A person can create only the files they want.
- A filled guide names the real commands and paths of the repository.
- A guide that a person already changed is never offered for filling.
