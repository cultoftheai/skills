# Guide files

Step 8 builds each guide from three sources, in this order:

1. The person's answers to the questions of that guide.
2. The repository: the files listed for that guide. The current content of the guide file is one of them. Keep each rule in it unless an answer changes it.
3. The generic guide in `assets/guides/`, for every part that the first two sources do not cover.

Ask the questions of one guide in one message. The person can skip any question. Write commands, paths and tool names as the repository has them. Do not add a rule that no source gives.

## `guides.development`

Asset: `assets/guides/development.md`. Read by `produce` and `verify`.

Questions:
1. Which language, framework or style rules must the code follow?
2. How do you run the tests, the linter and the formatter?
3. What are the rules for branches, commits and dependencies?
4. Which mistake do new contributors make most often?

Repository: `README.md`, the package manifests (such as `package.json`, `composer.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`), the lint and format configs, `.editorconfig`, and the CI workflows.

## `guides.code_review`

Asset: `assets/guides/code_review.md`. Read by `produce` and `verify`.

Questions:
1. What must block a merge?
2. What should a reviewer not comment on, for example what a tool already checks?
3. Which parts of the code need extra care, such as security, money or data migrations?

Repository: the PR template, `CODEOWNERS`, the CI checks, and the lint configs.

## `guides.qa`

Asset: `assets/guides/qa.md`. Read by `produce` and `verify`.

Questions:
1. How do you start the app, or reach the endpoint or command that a change touches?
2. Which test accounts, data or environment variables does a run need?
3. What evidence must a QA report hold, such as screenshots, logs or command output?

Repository: `README.md`, the test and start scripts in the package manifests, `docker-compose` files, `.env.example`, and the CI test jobs.
