# Spec: Add scratch hello script

Task: #249. Story: none (scratch task for the headless QA of #211).

## Data shape
- No type, record or message changes. The only contract is the script's output: one line `hello` on stdout and exit code 0.

## Seam
- A new top-level `scripts/` folder. The repo has none today, and no code calls the script.
- The repo has no test runner, so a shell run holds it: `sh scripts/scratch-hello.sh` and its exit code.

## Files
- `scripts/scratch-hello.sh` - new POSIX `sh` script, `#!/bin/sh` shebang, one `echo hello` line.

## Test plan
- `out=$(sh scripts/scratch-hello.sh); echo "$?"; [ "$out" = hello ]` - prints `0` and the check passes; proves the acceptance criterion of #249.

## Open questions
- None.
