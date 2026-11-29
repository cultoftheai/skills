# Report an invalid shape

State: `invalid shape`. The issue, its parent or a sub-issue forms a pair that is not a story under an epic or a task under a story.

## Steps

1. **Find the broken pairs** - From the state read, take the pair of the issue under its parent, and the pair of each sub-issue under the issue. A pair is broken when it is not a story under an epic or a task under a story.
2. **Name the shape** - Name the state as `invalid shape`. Name each broken pair as `<child> (<kind>) under <parent> (<kind>)`, with `no kind` for an issue that has none. Go to SKILL.md step 6.

## Rules

1. Change nothing on the tracker.

## Output

- For the report: the state `invalid shape` and each pair that breaks it.
