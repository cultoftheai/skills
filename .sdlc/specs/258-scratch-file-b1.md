# Spec: [scratch] Add scratch file B1

Task: #258. Story: #257.

## Data shape
None. The task adds one text file.

## Seam
The new file `scratch/qa3-b1.txt`. No code reads it. The check is `cat`.

## Files
- `scratch/qa3-b1.txt` - new file with the one line `scratch b1`.

## Test plan
- `[ "$(cat scratch/qa3-b1.txt)" = "scratch b1" ]` - proves that `cat scratch/qa3-b1.txt` prints `scratch b1` (#258 AC).

## Open questions
- None.
