# Agent file

Kind `agents`. A coding agent loads this file at the start of every session, so every line costs context. Keep it short and point to the guides. Do not copy them.

## Sections

| Section | What goes in | Suggestions |
| --- | --- | --- |
| Project | What the repository is, in two or three sentences | The product, the main language and the framework |
| Commands | Install, build, test, lint, format and start | Only the commands that the manifests and the build files name |
| Guides | Links to the guide files and to the specs | `guides.development`, `guides.code_review`, `guides.qa` and `specs.path` of the settings |
| Layout | The main folders | One line for each folder |
| Agent rules | What only an agent needs to know | Files never to edit, such as generated code, vendored code and lock files. Commands never to run, such as a deploy or a migration on a shared database. Where to put temporary files. |

## Scan

- The settings: the guide paths and `specs.path`.
- The manifests and the build files, for the commands.
- The top folders: `git ls-files | cut -d/ -f1 | sort -u`.
- Generated and vendored paths: `.gitattributes` with `linguist-generated` or `linguist-vendored`, and folders such as `vendor/`, `dist/` or `generated/`.
- Deploy and release commands: deploy workflows, and scripts named `deploy`, `release` or `migrate`.
- `.claude/`, `.cursor/rules/` and `.github/copilot-instructions.md` for rules that already exist.

## Overlaps

`CLAUDE.md` when the path is `AGENTS.md`, and `AGENTS.md` when the path is `CLAUDE.md`, the guide files, `.cursor/rules/` and `.github/copilot-instructions.md`. When both agent files exist, suggest that `CLAUDE.md` holds only the line `@AGENTS.md`. Do not change it in this run.

## Questions

1. Which files or folders must an agent never change?
2. Which commands must an agent never run?
3. What does an agent often get wrong in this repository?

## Good and bad rules

- Good: "Never edit `src/generated/`. Run `make codegen` to update it." Bad: "Be careful with generated code."
- Good: "Read `CONTRIBUTING.md` before you change code." Bad: a copy of the development guide.

## Checks

- No section copies a guide. It links to it.

## Size

At most about 50 lines.
