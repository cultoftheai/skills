# 15. Setup keeps the research.engine key

## Status

Accepted

## Context

`research` moved from `sdlc` to `misc`. `setup`, which stays in `sdlc`, asks for `research.engine` and writes it to `.sdlc/settings.json`.

## Decision

`setup` keeps the key, its question and its check unchanged. `research` reads it when `.sdlc/settings.json` exists.

## Rejected alternatives

- Remove `research.engine` from `setup`. Existing settings files would then hold a key that `setup` names as unknown, and an SDLC repository with `misc` installed could no longer choose the search tool.

## Consequences

- A repository with only `sdlc` installed keeps a key that no installed skill reads. The key does no harm.
- No existing settings file needs a change.