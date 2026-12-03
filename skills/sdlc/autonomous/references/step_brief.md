# Step brief

Fill `<repo>`, `<skill>`, `<args>` and `<unattended>` (the path of `references/unattended.md` in the directory of this skill). For a fix step or a repair step, the brief is the text of its brief in `references/fix_brief.md`, then the bullets below from "No person answers" on, and the lines from "Give the report" on. In those lines, "the skill" is the fix. Put nothing else from this run in the brief: no summary, plan or result of an earlier step.

```
Goal: run the `<skill>` skill as `<skill> <args>` in <repo>, with no person to answer, and report its result.

- Run the skill with exactly these args. Add no flag.
- Before you start, read <unattended> and apply its overrides for the skill.
- No person answers. When the skill asks a question or waits for a confirmation, read <unattended> and give the answer of the row for that skill and that point. When no row fits, stop the skill there.
- When the skill stops on its own, or you stop it, give `result: stop` with its cause and target.
- Never post a PR approval or an [approval] comment, never merge a PR, and never run merge-pr or setup.
- Wait for each subagent that the skill starts, and run none in the background. Reply only when the skill has ended.

Give the report of the skill. Then end your reply with these lines:

result: done|stop
prs: <numbers of the PRs you opened, or none>
stop: <cause> - <target>          (only when result is stop)
## Assumptions
- <one line for each answer you gave in place of the person, with its unattended row>
```
