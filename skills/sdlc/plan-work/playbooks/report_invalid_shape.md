# Report an invalid shape

State: `invalid shape`. The issue, its parent or a sub-issue forms a pair that is not a story under an epic or a task under a story. It reports the shape and changes nothing.

## Steps

1. **Find the broken pairs** - From the state read, take the pair of the issue under its parent, and the pair of each sub-issue under the issue, open or closed. A pair is broken when it is not a story under an epic or a task under a story. Check every pair. Do not stop at the first broken one.
2. **Name each pair** - Name the state as `invalid shape`. Write one line for each broken pair: `<child link> (<kind>) under <parent link> (<kind>): expected <shape>. Step: <step>.` Write `no kind` for an issue that has none, and `closed` after the kind of a closed child, as in `(task, closed)`.
   - Link: the web URL of the issue as the tracker tool gives it (GitHub `url`, which `parent` and `subIssues` carry; Linear `url`; Jira `<site>/browse/<key>`, where `<site>` is the scheme and host of the `self` URL that the Jira tool gives for the issue; when `self` is a gateway URL on `https://api.atlassian.com/ex/jira/<cloud id>/`, `<site>` is the site URL that the Jira tool gives for that cloud id, read once). When the state read lacks it (on GitHub, for the input issue itself), read the issue again for it. That is a read, not a change. When no URL can be had, give the number or key and say that the link is missing.
   - Expected shape, by the kind of the child:
     - A task: `a task under a story`.
     - A story: `a story under an epic`.
     - An epic: `an epic with no parent`.
     - No kind: `a story under an epic or a task under a story`.
   - Step: the first row that matches gives the one step of the pair. Each step, once taken, leaves that pair valid. A step that makes an issue a kind can break the other pairs of that issue: under its own parent, or over its sub-issues.

     | # | Pair | Step |
     | --- | --- | --- |
     | 1 | An epic under any parent | Take it out from under its parent. |
     | 2 | A child with no kind | Under an epic, make it a story. Under a story, make it a task. Under a task, make it a task and move it under a story. Under a parent with no kind, make the parent an epic and the child a story. |
     | 3 | A story or a task under a parent with no kind | Make the parent an epic over a story, or a story over a task. |
     | 4 | A task under an epic | Create a story under the epic and move the task under it. |
     | 5 | A task under a task | Move it under a story, such as the story of its parent. |
     | 6 | A story under a story | Make it a task of that story when it is one slice of it, else move it under an epic. |
     | 7 | A story under a task | Move it under an epic. |

     To make an issue a kind is to set its tracker type: the value of `issue.types` for that kind, or of `subtask` for a task under a story. Where SKILL.md step 2 takes the kind from the body (a tracker with no types, or a type that two kinds share), it is also to give its body the heading of the kind and take out the heading of any other kind: `## Stories` for an epic, `## Problem` for a story, `## Goal` for a task.
   - Conflict: when the steps of two lines make one issue two different kinds, add one line after them: `Conflict: <issue link> gets the kind <kind> in one step and <kind> in another. Take one of the two steps, then run plan-work again.`
3. **Report** - Add the line `Nothing was changed on the tracker.`, word for word, and the next step: take the steps (of a conflict, only one of the two), then run `plan-work` on the issue again, and on each other issue that a step makes a kind. Go to SKILL.md step 6.

## Rules

1. Create, edit, move, close, link or comment on no issue. Read only. If the person asks for a fix, during the run or in reply to the report, do not make it and do not offer to make it: name the step for them to take on the tracker.
2. Name every broken pair, not only the first.

## Output

- For the report: the state `invalid shape`, one line for each broken pair, a conflict line for each issue that two steps make two kinds, the line `Nothing was changed on the tracker.`, and the next step.
