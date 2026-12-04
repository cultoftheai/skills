# 111. The checking skill `verify` is renamed `qa`

## Status

Accepted. Renames the skill that ADR 44 calls `verify`. ADRs 44 to 110 keep the old name; read `verify` there as `qa`.

## Context

ADR 44 split delivery into `plan-work`, `produce` and `verify`. The first two are factory roles: one plans the work, one produces it. The skill that checks the work is the quality assurance role of the same factory, and its plain name is `qa`. Task #326 asks for `/sdlc:qa` in place of `/sdlc:verify`.

## Decision

`skills/sdlc/verify/` moves to `skills/sdlc/qa/` with `name: qa`, and the `.claude/skills` and `.agents/skills` links follow. Every skill, reference, unattended file, `Hand-off:` line, guide file and the README name `/sdlc:qa`. `/sdlc:verify` is not kept as an alias. The README "Renamed skills" table maps `verify` to `qa`, and drops the old `qa` → `verify` row so that the table does not loop.

These stay as they are: the comment markers `[spec]`, `[verify]`, `[qa]` and `[docs] none:`, the check ids such as `fix check` and `local fix check`, the settings keys, and the `Verify` column of `self-review.md`. The verb "verify" stays in prose.

## Rejected alternatives

- Rename the `[verify]` marker to `[qa]`. `[qa]` already marks the Official QA comment, so a fix check would read as a QA result. The reviews on open PRs would also stop counting for their head.
- Keep `/sdlc:verify` as an alias. No earlier rename kept an alias, and two names for one skill split its triggers.
- Name it `check`. It does not match the role names of the factory, and "check" already names each check that the skill runs.
- Edit the archived specs and the older ADRs. They record what was decided at the time.

## Consequences

- A person types `/sdlc:qa`, and `/misc:autonomous sdlc:qa` in place of `sdlc:verify`.
- Open PRs keep their checks: no marker or check id changes.
- `qa` now names the skill, and `[qa]` the Official QA comment that the skill posts.
