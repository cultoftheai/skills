# Unattended

An unattended run of `verify` takes a spec path, a PR or an issue, and has no person to answer. It names the checks as SKILL.md does, and runs the one missing check in its own fresh subagent, again and again. It ends when the head has every check (`all checked`), at the `until` check that the activator gives, or at a hard stop. A failed check stops it with `/sdlc:produce <target>` as the next step. It changes nothing in the repository, and never approves or merges.

## Run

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
   - Expected: <the check of step 2>. The skill names it before the check starts. When it names another check, run none and stop with "state mismatch: <expected> expected, <found> found".
   - Answer each question from `## Answers` of `references/unattended.md` in the folder of that skill. When no row matches, stop and name the question.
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

Never post a PR approval or an `[approval]` comment, never type `merge`, never run the `merge.md` playbook of `produce`, and never run `setup`. Change no file, commit, PR or issue in this session: the subagents make every change. Ask the person nothing: answer from `## Answers`, or stop.

## Answers

The answers a check gets in place of the person. Write one line under `## Assumptions` of the report for each answer, as `<playbook> <point>: <answer>`. The checks of `verify` ask the person no question, so only the last row applies.

| Playbook | Point | Answer |
| --- | --- | --- |
| any | Any other question | Stop and name the question. |

## Hard stops

| Stop | When | Report |
| --- | --- | --- |
| No settings | `.sdlc/settings.json` does not exist | `Run /setup first.` Never run `setup`. |
| Invalid target | SKILL.md step 2 names an invalid target | Its cause - the target |
| Local target | The target has `--local` | "the local review gives its findings to its caller; run it from `/sdlc:produce`" - the target |
| Failed check | A check gives the result `fail` | The check, its findings and its link, and the next step `/sdlc:produce <target>`, with the PR, the issue or the spec path that was the target |
| Reached | The `until` check is named, before it runs | "reached <check>" - the target |
| State mismatch | The subagent names, or stops on, another check than the brief expected | Both names - the target |
| No progress | After a step, the check and the head are the same as before it | "no progress" - the target |
| Step stopped | The reply gives `result: stop`, or no result | Its cause - its target |
| Approval or merge | A step would approve a PR, post an `[approval]` comment, type `merge`, run `merge.md`, or run `setup` | Stop before it - the target |

## Parallel

Yes: each check reads only its target and posts only on that PR, so several targets may run at the same time.

## Report

For each target: the head, the log in order with each check, its result and its link, and how the run ended: `all checked`, a failed check with `/sdlc:produce <target>` as the next step, or another stop with its cause and target.
