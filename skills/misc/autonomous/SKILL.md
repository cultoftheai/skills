---
name: autonomous
description: Use when a skill that ships an unattended mode must run with no person at the keyboard, on one target or on a pasted list of targets, for example produce on a list of tasks or plan-work on a broad description. Takes the autonomy level from --level or the SDLC settings, or asks the person for it, reads the references/unattended.md file of that skill, follows its run for each target in fresh subagents, stops each target at its hard stops or at the state given with --until, and follows the hand-off of each run to the next skill as the level allows. Reports each skill run with its assumptions, stops and merged PRs. Triggers - run this unattended, run produce unattended, deliver these tasks unattended, write the specs of these tasks, plan this unattended, batch the specs, take these tasks to PRs on their own, take this brief to a merged PR. Not for approving or merging a PR by hand, for running one step yourself, or for a skill with no unattended mode.
argument-hint: "<plugin:skill> <targets> [--until <state>] [--level step|roles|full]"
disable-model-invocation: true
---

## Dependencies

- **(skill) `create-skill`** [Must] - Read only: `../create-skill/references/talk.md` says how to ask the person and how to give the next step. Never run it.
- **(skill) the skill named in the `skill` arg** [Must] - Ships `references/unattended.md`. That file holds the whole run: the loop, the answers, the hard stops, the parallel rule and the report part with its `Hand-off:` line.
- **(skill) `orchestrator`** [Optional] - Says how to start each step in a fresh subagent. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result.
- **(cli tool) gh** [Optional] - Names the repo for the `full` guard. Needed only at `full` and `ask`.

## Args

- **skill** [Must] - The skill to run, as `<plugin:skill>`, for example `sdlc:produce`.
- **targets** [Must] - What the skill runs on: one or more issue numbers, keys, URLs, spec paths or PR numbers, or one quoted description. A pasted list works.

If a **Must** arg is missing, stop and name it. Do not ask for it.

## Flags

- **--until** [Optional] - A state that the skill names. Each target stops when the skill names this state, before its playbook runs. It holds for each skill run of a chain. Without it, each target runs to the end of its `## Run`.
- **--level** [Optional] - `step`, `roles` or `full`. It overrides `autonomy.level` of `.sdlc/settings.json` and skips the level question of `ask`. Without it, the run takes that key, or `step` when the file or the key is missing. `full` still needs the repo in `autonomy.full_repos`.

## Flow Graph

```mermaid
flowchart TD
    A{1. Args complete?}
    B{2. Level allowed?}
    C{3. Unattended mode?}
    D{4. Known state?}
    E[5. Split the targets]
    F{6. Parallel?}
    G[7. Run side by side]
    H[8. Run one by one]
    I{9. Hand-off to run?}
    J[10. Report]

    A -->|No| J
    A -->|Yes| B
    B -->|No| J
    B -->|Yes| C
    C -->|No| J
    C -->|Yes| D
    D -->|No| J
    D -->|Yes or no --until| E
    E --> F
    F -->|Yes| G
    F -->|No| H
    G --> I
    H --> I
    I -->|Yes| C
    I -->|No| J
```

## Flow steps

1. **Args complete?** - Read `../create-skill/references/talk.md` and follow it in each message to the person. Take the first word as `<plugin:skill>`, `--until` with its quoted state, `--level` with its value, and the rest as the targets. When `skill` and `targets` are both given, go to step 2. Else name the missing arg and go to step 10. Change nothing.
2. **Level allowed?** - The level is `--level`, else `autonomy.level` of `.sdlc/settings.json` when the file has it, else `step`. Read no other key of that file than `autonomy.level` and `autonomy.full_repos`. `--level` takes `step`, `roles` or `full`, and the key also takes `ask`. For another value, say "unknown level `<level>`" and go to step 10. Change nothing.
   - `ask`, when no person can answer, as in a headless run: the level is `step`. Say "`autonomy.level` is `ask` and no person can answer: level `step`".
   - `ask`, with a person: read the list and the repo as the `full` item says. Ask "Which level for this run: step, roles or full?" and give what each level does with its option: `step` runs one skill and reports the next command, `roles` asks before each hand-off to the next skill, `full` decides open questions itself and goes on to merged PRs with no person. Offer `full` only when the repo is in the list. Else name `full` as unavailable and say why: the repo is not in `autonomy.full_repos`, or `gh` cannot name the repo. When the answer is not an offered level, ask again. The answer is the level. An answer of `full` then goes through the `full` item.
   - `full`: read `autonomy.full_repos` (missing reads as `[]`) and the repo with `gh repo view --json nameWithOwner --jq .nameWithOwner`. When `gh` cannot name the repo, say "`full` needs the repo name from `gh`" and go to step 10. When the repo is not in the list, say "`full` needs <owner/repo> in `autonomy.full_repos`" and go to step 10. The flag does not bypass the list.

   Say `level: <level>`, and at `full` also "this run decides open questions and merges PRs with no person". Go to step 3.
3. **Unattended mode?** - Find the folder that `<skill>` loads from: the folder of its `SKILL.md`, as the harness names it when the skill loads, or in the installed plugin `<plugin>`. Read `references/unattended.md` in that folder. When the skill or the file does not exist, say "`<skill>` has no unattended mode" and go to step 10. For a chained skill run, record it as a stop with the hand-off that started it. Change nothing. Else read the `SKILL.md` of the skill and go to step 4.
4. **Known state?** - Without `--until`, go to step 5. The states of the skill are the names on the `Until states:` line of `## Run` in the unattended file. When the file has no such line, they are the names in the state or check tables of its `SKILL.md` and of the `references/` files that its `SKILL.md` loads. When the `--until` state is one of them, go to step 5. Else say "`<skill>` names no state `<state>`", list its states, and go to step 10. For a chained skill run, record it as a stop with the hand-off that started it. Change nothing.
5. **Split the targets** - A target in quotes is one target, with its spaces and new lines. Split the rest on spaces, commas and new lines, and drop empty items and repeats. Keep the order. Pass each target to the skill as it is. The skill decides if it is valid.
6. **Parallel?** - Read `## Parallel` of the unattended file. When it allows several targets at the same time and there is more than one target, go to step 7. Else go to step 8.
7. **Run side by side** - Run the loop of step 8 for each target at the same time. Never start two subagents for one target at the same time. Go to step 9.
8. **Run one by one** - For each target in order, follow `## Run` of the unattended file. Start each subagent that it names with `orchestrator`. Never fork, and never run a playbook or a command of the skill in this session. Give `## Run` the level, and pass the answers of the file in the brief, as `## Run` says. When `--until` is given, stop the target when the skill names that state, before its playbook runs, with "reached <state>". Keep each state, what ran and its result for the target. Keep each answer or decision the run gave as a line `<playbook> <point>: <answer>`, each PR it merged, and each stop with its cause and target. A stop ends only its own target, unless `## Hard stops` says it ends the run. Go to step 9.
9. **Hand-off to run?** - Take each `Hand-off:` line that `## Report` of the unattended file gives for this skill run, in order. Drop `Hand-off: none`. Report the line of a target that stopped with "reached" or "past" as its next step, and drop it. Act on each line left by the level:
   - `step`: report the command as the next step. Do not run it.
   - `roles`: ask the person "Run <command>? (yes / no)". On `yes`, add it to the queue. Else report it as the next step. When no person can answer, as in a headless run, do not ask: report it as the next step and end the chain.
   - `full`: add it to the queue at once.

   When the queue is empty, go to step 10. When 10 hand-offs already ran in this run, stop with "chain limit: <first queued command>" and go to step 10. When the chain ends before the queue is empty, list each command left in the queue under `## Stops` as not started. Else take the first command of the queue: its `/<plugin:skill>` is the new `skill` and the rest are its targets. Keep the level and `--until`, and go to step 3 for a new skill run.
10. **Report** - Give the report from the Output section.

## Rules

1. Never ask the person a question, except the level question of step 2 at `ask` and the hand-off question of step 9 at `roles`. Answer each question from the unattended file at the level of the run, or stop the target and name the question.
2. At `step` and `roles`, never post a PR approval or an `[approval]` comment, never type `merge`, and never run a `merge.md` playbook. At `full`, only the subagents that the unattended file starts do them, where it says so.
3. Never run `setup`, and never change `.sdlc/settings.json`.
4. Run each playbook or command of the skill in its own fresh subagent.
5. Change no file, commit, PR or issue in this session. The subagents make every change.
6. Hold no knowledge of the skill. Take its states, answers, stops, report and hand-offs only from its files.

## Output

- The level, on the first line of the report.
- A `## <n>. /<plugin:skill> <targets>` section for each skill run, in the order they ran. In it, a `### <target>` part for each target: each state in order, the playbook or command that ran for it, its result, and the part that `## Report` of the unattended file adds. A target stopped by `--until` says "reached <state>". The section ends with the `Hand-off:` line and what happened to it: ran, declined, or reported as the next step.
- `## Assumptions`: one line for each answer the run gave in place of the person and for each decision it took at `full`, as `<playbook> <point>: <answer>`, with its skill run and target.
- `## Stops`: each stop with its cause and its target, `chain limit` among them, and each target not started.
- `## Merged`: each PR that the run merged at `full`, with its target. `none` when no PR merged.
- At the end, the next step in the block of `../create-skill/references/talk.md`: each command reported as the next step, in order, or `None - <reason>.`
