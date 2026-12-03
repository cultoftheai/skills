# Spec: [scratch] Add scratch file A

Task: #256.

## Data shape
None. The task adds one text file.

## Seam
The new file `scratch/qa3-a.txt`. No code reads it. The check is `cat`.

## Files
- `scratch/qa3-a.txt` - new file with the one line `scratch a`.

## Test plan
- `[ "$(cat scratch/qa3-a.txt)" = "scratch a" ]` - proves that `cat scratch/qa3-a.txt` prints `scratch a`.

## Open questions
- None.
