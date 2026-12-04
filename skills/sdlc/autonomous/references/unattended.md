# Unattended answers

The answers a playbook gets in place of the person. Take the row for the playbook and the point where it asks. Write one line under `## Assumptions` for each answer, as `<playbook> <point>: <answer>`. When two rows match, take the more specific row. A playbook is a file in `playbooks/` of `produce`. The local review is its `references/local_review.md`, which `implement_spec.md` and `prove_branch.md` run.

| Playbook | Point | Answer |
| --- | --- | --- |
| `write_spec.md` | Step 5, no Spec PR reviews the spec, so it is shown to the person | Follow `orchestrator` to start one fresh subagent that runs `/sdlc:verify <spec-path>`. Apply each blocking finding to the spec. Then answer yes to the step 5 approval in the session. This is not a PR approval. |
| `implement_spec.md` | Step 2, the data shape | Yes. |
| `implement_spec.md`, `prove_branch.md` | A choice or decision that the spec does not cover, outside a local review recommendation | Stop and name it. |
| Local review | Step 4 decide | Take each recommendation, also each `fix`. A fix that the local review recommends is not a choice that the spec leaves open. Stop only on a `stop` row, or when the fix itself needs a choice that the spec does not cover. |
| Local review | A finding on the spec file that an open Spec PR merged in | `skip`. The Spec PR merges before the Code PR, so the file leaves the Code PR diff. A `stop` recommendation still stops the run. |
| `answer_review.md` | Step 4, confirm the triage | Confirm the triage. A `decline` becomes `needs-you`, except the `decline` of step 3 for a finding on the spec file of the open Spec PR. Change no file for a `needs-you` thread. When a thread is `needs-you`, post the replies, then stop and name each such thread. |
| `merge.md` | Step 4, the approval in chat, and step 5, the typed `merge` | Never answer. The run never starts `merge.md`. If it starts, stop before its step 4 with the cause "approval and typed `merge` are left to the person". |
| any | Any other question | Stop and name the question. |

## Overrides

Settings that the run reads in place of `.sdlc/settings.json`, in SKILL.md and in each subagent. Write one line under `## Assumptions` for each override that changed what a playbook did.

| Setting | Value |
| --- | --- |
| `specs.delivery` | `pr`: deliver the spec on a Spec PR, whatever the settings say. |
