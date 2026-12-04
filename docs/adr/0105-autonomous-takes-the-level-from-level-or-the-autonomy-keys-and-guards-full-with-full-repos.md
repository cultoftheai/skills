# 105. Autonomous takes the level from --level or the autonomy keys and guards full with full_repos

## Status

Accepted. Amends ADR 100 where it says that `autonomous` holds no settings key: it reads `autonomy.level` and `autonomy.full_repos`, and no other key.

## Context

Story #317 adds `autonomy.level` (`step`, `roles`, `full`) to the SDLC settings (#318). The level decides if `/misc:autonomous` stops after one skill, asks at each hand-off, or goes on to a merged PR with no person. `full` merges PRs with no person, so it must run only where the team chose it, and a run must say which level it has.

## Decision

The level is `--level`, else `autonomy.level` of `.sdlc/settings.json` when the file has it, else `step`. Another value is refused before any change. At `full`, the repo that `gh repo view --json nameWithOwner` names must be in `autonomy.full_repos`. Else the run refuses before any change with "`full` needs <owner/repo> in `autonomy.full_repos`". The flag cannot bypass the list. The run says `level: <level>` at the start, and at `full` also "this run decides open questions and merges PRs with no person". `autonomous` reads these two keys only. It hands the level to the `## Run` of the unattended file, which says what changes at each level.

## Rejected alternatives

- Only the flag, with no settings key. A person could type `--level full` in any repo, and the team could not see or limit it in the committed settings.
- Only the settings key, with no flag. A person could not run one chain at `roles` or `step` without a settings change and a commit.
- Let `--level full` bypass `full_repos`. One typed flag could then merge PRs in a real project. The list is the one place where the team allows `full`.
- An environment variable. It is hidden from the team and from review. Story #317 asks for no hidden switch.
- Let each unattended file read the level. Each skill would repeat the guard, and a skill that forgets it would merge with no check.

## Consequences

- `autonomous` knows two settings keys. It still knows no state, answer or stop of a skill.
- With no settings file or no `autonomy` key, every run is `step`, as before #317.
- At `full`, the run needs `gh` to name the repo. When `gh` cannot, the run refuses.
- `produce` checks the guard again before `merge.md` (#320), so a run that starts in a listed repo cannot merge in another one.
