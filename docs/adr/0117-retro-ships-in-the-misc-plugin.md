# 117. Retro ships in the misc plugin

## Status

Accepted. Amends ADR 114: `setup` also copies the `retro` template from the `misc` plugin.

## Context

`retro` shipped in the `sdlc` plugin. It runs after a task ships, outside the delivery path of `setup`, `plan-work`, `produce` and `qa`, and no skill of `sdlc` calls it.

## Decision

`retro` moves from `skills/sdlc/retro/` to `skills/misc/retro/` with no change to its steps. It still reads `.sdlc/settings.json` and says `Run /setup first.` without it. `setup` reads and copies the templates of the skills next to it, and of `retro` in the `misc` plugin when that plugin is installed. Without `misc`, `retro` falls back to its own template, as before.

## Rejected alternatives

- Keep `retro` in `sdlc`. The `sdlc` plugin then holds a skill outside the delivery path.
- Drop `templates.retro` from the settings. A team that changed `.sdlc/templates/retro.md` would lose it.

## Consequences

- The command is `/misc:retro`. `/sdlc:retro` no longer exists.
- A repository that installs only `sdlc` has no `retro`.
