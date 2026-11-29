# 14. Research writes no file without the SDLC settings

## Status

Accepted

## Context

`research` now ships in `misc` and runs in any repository. Before, it stopped when `.sdlc/settings.json` was missing. It reads two keys from that file: `research.engine` for the search tool and `task.path` for the folder of `RESEARCH.md`.

## Decision

Without `.sdlc/settings.json`, `research` uses the built-in web search and writes `fallback: no settings file` in the entry. It returns the entry to the caller and writes no file, even when the caller gives an issue. It then says that no file was written and why. With the settings file, each key falls back on its own: `research.engine` to `null`, `task.path` to `.sdlc/task`.

## Rejected alternatives

- Write `RESEARCH.md` to `.sdlc/task/<issue>/` without the settings file, the fallback that the sdlc skills use for `task.path`. A repository that does not use SDLC would get an `.sdlc/` folder that nothing else reads.

## Consequences

- A caller in a repository without SDLC must keep the returned entry itself.
- In an SDLC repository nothing changes.