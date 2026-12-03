# Unattended answers

The answers a step gives in place of the person. Take the row for the skill and the point where the skill asks. Write one line under `## Assumptions` for each answer, as `<skill> <point>: <answer>`. When two rows match, take the more specific row.

| Skill | Point | Answer |
| --- | --- | --- |
| `to-spec` | Step 7, no Spec PR reviews the spec, so it is shown to the person | Follow `orchestrator` to start one fresh subagent that runs `review <spec-path>`. Apply each blocking finding to the spec. Then answer yes to the step 7 approval in the session. This is not a PR approval. |
| `implement-spec` | Step 3, the data shape | Yes. |
| `implement-spec` | A choice or decision that the spec does not cover, outside a local review recommendation | Stop and name it. |
| `implement-spec` | Local review, step 4 decide | Take each recommendation, also each `fix`. A fix that local review recommends is not a choice that the spec leaves open. Stop only on a `stop` row, or when the fix itself needs a choice that the spec does not cover. |
| `implement-spec` | Local review, a finding on the spec file that `--spec-pr` merged in | `skip`, also in place of a `stop` recommendation. The Spec PR merges before the Code PR, so the file leaves the Code PR diff, and a person reviews the spec there. |
| `review` | `code` playbook step 1, the round limit | Take the recommended option. |
| `review` | `feedback` playbook step 4, confirm the triage | Confirm the triage. A `decline` becomes `needs-you`. Change no file for a `needs-you` thread. When a thread is `needs-you`, post the replies, then stop and name each such thread. |
| any | Any other question | Stop and name the question. |

## Overrides

Settings that the run reads in place of `.sdlc/settings.json`. Write one line under `## Assumptions` for each override that changed what the skill did.

| Skill | Setting | Value |
| --- | --- | --- |
| `to-spec` | `specs.delivery` | `pr`: deliver the spec on a Spec PR, whatever the settings say. |
