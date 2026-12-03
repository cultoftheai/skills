# Spec: Add scratch hello script G

Task: #243. Story: none (scratch task for the headless QA of #211).

## Data shape
- No types. One new POSIX shell script.

## Seam
- `scripts/` does not exist yet. The script is the whole change. No code calls it.

## Files
- `scripts/scratch-hello.sh` (new) - starts with `#!/bin/sh`, is executable, prints `hello` to stdout and exits 0.

## Test plan
- `sh scripts/scratch-hello.sh` prints exactly `hello` and exits 0 (AC1).
- `head -1 scripts/scratch-hello.sh` is `#!/bin/sh` and `test -x scripts/scratch-hello.sh` passes (AC2).

## Open questions
- None.
