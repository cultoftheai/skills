# Spec: Add scratch hello script H

Task: #246. Story: none (scratch task for the headless QA of #211).

## Data shape
- No types. One new POSIX shell script.

## Seam
- `scripts/` does not exist yet. The script is the whole change. No code calls it.

## Files
- `scripts/scratch-hello.sh` (new) - prints `hello` to stdout and exits 0.

## Test plan
- `sh scripts/scratch-hello.sh` prints exactly `hello` and exits 0 (AC1).

## Open questions
- None.
