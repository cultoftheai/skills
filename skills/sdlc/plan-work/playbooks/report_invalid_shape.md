# Report an invalid shape

State: `invalid shape`. The issue, its parent or a sub-issue forms a pair that is not a story under an epic or a task under a story. It reports the shape and changes nothing.

## Steps

1. **Find the broken pairs** - From the state read, take the pair of the issue under its parent, and the pair of each sub-issue under the issue, open or closed. A pair is broken when it is not a story under an epic or a task under a story. Check every pair. Do not stop at the first broken one.
2. **Name the shape** - Name the state as `invalid shape`. Name each broken pair as `<child> (<kind>) under <parent> (<kind>)`, with `no kind` for an issue that has none. Go to SKILL.md step 6.

## Rules

1. Create, edit, move, close, link or comment on no issue. Read only. If the person asks for a fix during the run, do not make it: name the step for them to take.
2. Name every broken pair, not only the first.

## Output

- For the report: the state `invalid shape` and each pair that breaks it.
