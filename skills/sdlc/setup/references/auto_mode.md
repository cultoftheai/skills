# Auto mode

With `--auto`, the skill asks nothing.

- Take each detected value. Where detection found nothing, take the default in `references/settings.json`.
- Do not show the file for a yes. Write it and validate it.
- Skip step 7. Never create templates or folders. List each one in the report as left to do, with its command.
- Skip step 8. The guide offer is skipped. List each guide that is not `null` in the report as kept.
- On a move to another tracker, take the tracker that the person named.
- Hard stops: no Git repo, no tracker kept, named or detected. Say which one in the step 9 report.
- The settings file cannot hold notes. Put every key that was not kept from an earlier file under an `## Assumptions` heading in the report: the key, the value, and "detected from <source>" or "default".
