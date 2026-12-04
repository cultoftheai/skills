# PR template

Kind `pr_template`. GitHub fills the body of each PR that a person opens with this file. `produce` writes its own PR body and does not read it. Keep it short: a long template gets deleted, not filled.

## Sections

| Section | What goes in | Suggestions |
| --- | --- | --- |
| Summary | What changes and why | One hint comment |
| Linked issue | The issue that the PR closes | `Closes #` |
| How to test | The steps or commands that show the change works | A hint that points to the QA guide |
| Checklist | The items that each PR confirms | One item for each rule of the guides that an author can check before the review |
| Screenshots | Before and after pictures | Only in a repository with a UI |
| Notes for reviewers | Risky parts and open questions | The areas under Needs extra care in the code review guide |

## Scan

- The current template, and the issue templates in `.github/ISSUE_TEMPLATE/`.
- The guide files of the settings, also the ones that this run wrote.
- Past PR bodies: `gh pr list --state merged --limit 20 --json body`. A heading that two or more bodies use is a proposed section.
- The CI checks, so that the checklist does not repeat them.
- A UI: a `src/components/` folder, a frontend framework in the manifests, or end-to-end tests.

## Overlaps

None.

## Questions

1. Which items must each PR confirm in its checklist?
2. Must each PR link an issue?

## Good and bad rules

- Good: "- [ ] A test covers each change in behaviour." Bad: "- [ ] The code is good."
- Bad: "- [ ] The linter passes.", when a CI check already blocks the merge.

## Checks

- Each checklist item comes from a guide rule or an answer, and no CI check covers it.
- Each hint is an HTML comment, so it does not show in the PR.

## Size

At most about 25 lines.
