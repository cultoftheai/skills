# Unattended

An unattended run of `verify` takes a spec path, a PR or an issue, and has no person to answer. It names the checks as SKILL.md does, and runs the one missing check in its own fresh subagent, again and again. It ends when the head has every check (`all checked`), at the `until` check that the activator gives, or at a hard stop. A failed check stops it with `/sdlc:produce <target>` as the next step. It changes nothing in the repository, and never approves or merges.

## Run

Level: the activator gives the level: `step`, `roles` or `full`. Put it in each brief. The checks run the same at each level. At `full` a question gets a decision from `## Answers at full`. The level also sets the hand-off of `## Report`. The run never merges at any level: at `full` the merge runs in `produce`.

Keep a log: each check named with the head, the check that ran, its result and its review or comment link.

1. **Load settings** - Load the settings as SKILL.md step 1 says, with its defaults. With no settings file, stop.
2. **Name the checks** - Read the target and name its checks as SKILL.md steps 2 and 3 say. Read only: run no check and post nothing. The checks are those of `references/checks.md`. A `--local` target or an invalid target stops the run. Add the head and the check named to the log.
3. **Pick the step** - Take the first match:

   | Check | Next |
   | --- | --- |
   | `all checked` | The run ends: the head has every check. |
   | The `until` check | Stop with "reached <check>". |
   | Any other check | The step is `/sdlc:verify <target>`. |

   Until states: `spec review`, `fix check`, `code review`, `official QA`, `all checked`
4. **Run the step** - Start one fresh subagent for the step: follow `orchestrator` when it is installed. Else start a subagent with an empty context, not a fork of this session. Never run a check in this session. Give it only this brief, filled in:

   ```
   Goal: run `/sdlc:verify <target>` once, with no person to answer, and report its result.

   - Run the skill with exactly this target. Add no flag.
   - Level: <level>.
   - Expected: <the check of step 2>. The skill names it before the check starts. When it names another check, run none and stop with "state mismatch: <expected> expected, <found> found".
   - Answer each question from `## Answers` of `references/unattended.md` in the folder of that skill, and at level full first from its `## Answers at full`. When no row matches, stop and name the question.
   - Never post a PR approval or an [approval] comment, never type merge, never run merge.md of produce, never run setup.
   - Wait for each subagent that the skill starts. Reply only when the skill has ended.

   Give the report of the skill, then end with these lines:
   result: pass|fail|stop
   state: <the check that the skill named>
   ran: <the check that ran, or none>
   link: <the review or comment it posted, or none>
   stop: <cause> - <target>   (only when result is stop)
   ## Assumptions
   - <playbook> <point>: <answer>, one line for each answer given in place of the person
   ```

   The result of a check is `fail` when `code review`, `fix check` or `official QA` gives `fail`, or when `spec review` gives a `blocking` or `should-fix` finding. Else it is `pass`.
5. **Read the reply** - When the result is `stop`, or the reply has no result, stop with its cause and target. Do not continue the subagent to get one. When the reply names another check than the brief expected, stop. When the result is `fail`, stop. Add the check, its result and its link to the log. A target that SKILL.md step 2 reads as a spec path keeps no record of a check, so after its spec review the run ends with that result. Else name the checks again as step 2 says. When the check and the head are the same as before step 4, stop with "no progress".
6. **Go on** - Go to step 3.

Never post a PR approval or an `[approval]` comment, never type `merge`, never run the `merge.md` playbook of `produce`, and never run `setup`. Change no file, commit, PR or issue in this session: the subagents make every change. Ask the person nothing: answer from `## Answers`, and at `full` first from `## Answers at full`, or stop.

## Answers

The answers a check gets in place of the person. Write one line under `## Assumptions` of the report for each answer, as `<playbook> <point>: <answer>`. The checks of `verify` ask the person no question, so only the last row applies.

| Playbook | Point | Answer |
| --- | --- | --- |
| any | Any other question | Stop and name the question. |

## Answers at full

At `full`, a row of this table wins over a row of `## Answers` for the same point. Its last row takes the place of the last row of `## Answers`.

| Playbook | Point | Answer |
| --- | --- | --- |
| any | Any other question | Take the smallest choice that meets the acceptance criteria. Write it under `## Assumptions` of the review or comment that the check posts, and under `## Assumptions` of the report, as an answer. Go on. |

## Hard stops

| Stop | Levels | When | Report |
| --- | --- | --- | --- |
| No settings | any | `.sdlc/settings.json` does not exist | `Run /setup first.` Never run `setup`. |
| Invalid target | any | SKILL.md step 2 names an invalid target | Its cause - the target |
| Local target | any | The target has `--local` | "the local review gives its findings to its caller; run it from `/sdlc:produce`" - the target |
| Failed check | any | A check gives the result `fail` | The check, its findings and its link, and the next step `/sdlc:produce <target>`, with the PR, the issue or the spec path that was the target |
| Reached | any | The `until` check is named, before it runs | "reached <check>" - the target |
| State mismatch | any | The subagent names, or stops on, another check than the brief expected | Both names - the target |
| No progress | any | After a step, the check and the head are the same as before it | "no progress" - the target |
| Step stopped | any | The reply gives `result: stop`, or no result | Its cause - its target |
| Approval or merge | any | A step would approve a PR, post an `[approval]` comment, type `merge`, run `merge.md`, or run `setup` | Stop before it - the target |

## Parallel

Yes: each check reads only its target and posts only on that PR, so several targets may run at the same time.

## Report

For each target: the head, the log in order with each check, its result and its link, and how the run ended: `all checked`, a failed check with `/sdlc:produce <target>` as the next step, or another stop with its cause and target.

End the report with one line, for all targets together: `Hand-off: /sdlc:produce <target> …`, with each target that a check failed on, and each target at `all checked` when the run ran a check on it or the level is `full`. Else `Hand-off: none`. When a target is at `all checked` and gets no hand-off, add the line `next: the person approves and merges with /sdlc:produce <target>` above it.
