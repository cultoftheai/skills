# Detection and question groups

## Detection

Detect first. Each question then shows the detected value, or the default in `references/settings.json` when detection found nothing.

| Key | How to detect |
|---|---|
| `default_branch` | `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`. If that fails, `git symbolic-ref --short refs/remotes/origin/HEAD` without the `origin/` part. |
| `issue.tracker` | `github` when the `origin` URL has the host `github.com`. Any other host: nothing detected. |
| `issue.estimation` | `fibonacci` when the repo already has labels for story points (`gh label list`). If not, `tshirt`. |
| `guides.development` | A file named `DEVELOPMENT.md`, `CONTRIBUTING.md`, `CONVENTIONS.md` or `STYLEGUIDE.md` |
| `guides.code_review` | A file named `CODE_REVIEW.md`, `REVIEW.md` or `REVIEWING.md` |
| `guides.qa` | A file named `QA.md` or `TESTING.md` |
| `guides.labeling` | A file named `LABELS.md` or `LABELING.md` |
| `sizing.risk_paths` | Tracked folders (`git ls-files`) whose name holds `migration`, `security`, `auth`, `payment` or `checkout`. Suggest `<folder>/**` for each. Skip vendored and generated folders. |
| `research.engine` | A web search or documentation tool that is connected in this session. Use its name as the harness lists it (see `references/harness.md`). None: `null`. |

- Look for guide files at the repo root and in `.sdlc/`. Compare names without case. When several files match, show all of them. With `--auto`, take the first match in the order above.
- A path in the settings file is relative to the repo root.

## Groups

Ask in this order. Each group is one message.

1. Repository: `default_branch`, `issue.tracker`, `issue.estimation`.
   - Unless step 3 kept `issue.tracker`, ask it even when it was detected. On a move, offer the tracker that the person named. Offer GitHub (marked as detected when it was), Jira and Linear, and let the person type another tracker. A typed tracker other than `github`, `jira` or `linear` is a hard stop: name it and go to step 9. For Jira and Linear, say that the skills work through the connected Jira or Linear tool.
   - `issue.estimation`: `tshirt` estimates with the size labels XS to XL, `fibonacci` with story points, `none` not at all.
2. Tracker: `issue.project`, `issue.stages`, `issue.size_field`, `issue.types`. Ask only the keys that step 3 did not keep, or all of them after `issue.tracker` is rejected at step 6. `issue.size_field` is `label` (the `size:XS` to `size:XL` labels) or `estimate` (the T-shirt estimate of a Linear team). Read `references/trackers.md` for the tracker in `issue.tracker`. Detect those keys as it says, then ask.
3. Guides: `guides.development`, `guides.code_review`, `guides.qa`, `guides.labeling`. Tell the person that a skill with a `null` guide runs without one and says so.
4. Specs and work: `specs.path` (committed specs folder), `specs.archive_path` (archived specs folder), `specs.delivery` (`pr` for Spec PRs, or `direct`), `specs.on_ship` (`archive`, `delete`, or `keep` on merge), `work.path` (gitignored local working folder), `task.path` (folder of per-task files such as `RESEARCH.md`), `task.keep` (`true` keeps the task folder after the merge, `false` removes it in the cleanup PR), `spec.storage` (where the spec lives: `local`, `issue_comment`, or `both`, where the file is the source), `spec.review` (`pr`, `auto`, `manual`, or `off`), `templates.*` (the templates of issue bodies and task files, which step 8 copies in).
5. Review: `review.resolve` (who resolves a fixed thread: `reviewer` or `author`), `review.prefix` (the mark on agent replies), `review.max_rounds` (full review rounds on a PR before review asks to verify or skip).
6. Sizing: Confirm the suggested `sizing.risk_paths`. Show the thresholds with their defaults. Change a threshold only when the person asks.
7. Retro and research: `retro.scope` (which chats the feature retro reads: `worktree` or `repo`), `research.engine`.
