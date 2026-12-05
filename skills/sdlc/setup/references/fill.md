# Fill the guides

Fill each guide to fill of SKILL.md step 7 from the repository. A guide replaces its basic file. Keep the headings of the basic file unless the repository gives a reason to change them.

## Steps

1. **Scan** - For each guide, read the files of its row in the table. Note each fact with the file it comes from.
2. **Ask** - List each question of the table that the scan did not answer, for all guides together. Drop a question when the scan answered it. With no question left, go to step 3. Else ask them in one turn, as numbered questions, with a suggested answer from the scan when there is one.
3. **Draft** - Write each guide from the scan and the answers. One rule on each line, in the imperative. Name each command and path as it is in the repository. Check that each command and path exists. Drop a rule that nothing supports.
4. **Approve and write** - For each guide, show the draft and ask one yes or no question: "Write `<path>`?". On yes, write it. On no, keep the file as it is.

## What to scan and ask

| Guide | Scan | Questions |
| --- | --- | --- |
| `CONTRIBUTING.md` | The manifests and build files (`package.json`, `composer.json`, `pyproject.toml`, `Makefile`, `go.mod` and so on) and their scripts, the linter and formatter configs, the CI files, `git log --format=%s -30` and `git branch -r` for the commit and branch style, and the setup part of the README. | How do you install and run the project? Which checks must pass before a commit? How do you name a branch and write a commit? Which rule of the code is not in a linter? |
| `REVIEWING.md` | The CI checks, the linter configs, `.github/CODEOWNERS`, the PR template, and the review comments of the last merged PRs (`gh pr list --state merged --limit 10`, then `gh pr view <n> --comments`) when `gh` works. | What blocks a merge in this repository? What must a reviewer never comment on, because a tool checks it? |
| `TESTING.md` | The `start`, `dev`, `serve`, `test` and `e2e` scripts, `docker-compose*.yml` and `compose*.yml`, `.env.example` (the names only), the test folders and configs, the seed and fixture files, the test jobs of CI, and the run part of the README. | How do you start the app, or reach the endpoint or command that a change touches? Which test accounts, data or environment variables does a run need? What must a QA run never touch? |

## Rules

1. Write the names of environment variables only, never their values. Write no secret and no real password.
2. Ask no question that the scan answered.
