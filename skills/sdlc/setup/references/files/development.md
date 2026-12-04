# Development guide

Kind `development`. Write it for a new contributor and for an agent. Each line is a rule that someone can follow and someone else can check. The tools check the layout and the lint rules, so the guide points to the tools and does not repeat their rules.

## Sections

| Section | What goes in | Suggestions |
| --- | --- | --- |
| Setup | How to get a working checkout | The install command, the runtime version, the services that must run |
| Commands | The commands to build, test, lint and format | One line for each command, as the manifest or the build file names it. Say which commands CI runs. |
| Code | The language and style rules that no tool checks | The folder layout, naming, error handling, the patterns the code already uses, the things to avoid |
| Tests | Where the tests live and what a change must test | The test folder, the file name pattern, the framework, a coverage limit when CI has one |
| Commits and branches | Branch names, commit messages and PR size | The subject style of `git log`, such as the imperative or a `feat:` prefix, and the issue reference |
| Dependencies | When and how to add a dependency | The package manager, the lock file, the policy for a new dependency |
| Docs | What must change with the code | The README, the docs folder, the ADR folder and its format, the changelog |

## Scan

- Manifests: the scripts and runtime versions in `package.json`, `composer.json`, `pyproject.toml`, `go.mod`, `Cargo.toml` and `Gemfile`. The targets in `Makefile`, `justfile` and `Taskfile.yml`.
- Version files: `.nvmrc`, `.node-version`, `.tool-versions`, `.python-version`, `rust-toolchain.toml`.
- Lint and format configs: `.editorconfig`, the ESLint, Prettier and Biome configs, the tool sections of `pyproject.toml`, PHP CS Fixer, PHPStan, golangci-lint, rustfmt and RuboCop configs. Take only the tool names and the commands that run them.
- Git hooks: `.husky/`, `.pre-commit-config.yaml`, `lefthook.yml`.
- CI: `.github/workflows/*.yml` and `.gitlab-ci.yml`. The commands that each job runs, in order.
- History: `git log --no-merges --format=%s -50` for the subject style, and `git branch -r` for the branch names.
- Docs: the install and develop sections of the README, the `docs/` folder, the ADR folder, `CHANGELOG.md`.

## Overlaps

The development or contributing section of the README, the agent file of `references/files.md`, and `DEVELOPMENT.md`, `CONTRIBUTING.md`, `CONVENTIONS.md` and `STYLEGUIDE.md` when they are not this file.

## Questions

1. Which language, framework or style rules must the code follow that no tool checks?
2. Which mistake do new contributors make most often?
3. What are the rules for branches, commits and the size of a PR?
4. When may someone add a dependency?
5. Which docs must change in the same change as the code?

## Good and bad rules

- Good: "Run `composer test` before each push. CI runs the same command." Bad: "Make sure the tests pass."
- Good: "Put a new HTTP handler in `src/Http/Handler/` and name it `<Action>Handler`." Bad: "Follow clean architecture."
- Good: "Run `npm run format`. Do not fix the layout by hand." Bad: "Indent with 2 spaces.", when `.editorconfig` already says it.

## Checks

- No rule repeats a rule that a lint or format config enforces.
- The runtime version matches the version file or the manifest.

## Size

At most about 80 lines.
