# Spec: Review the spec when `spec.review` is `pr` and delivery is `direct`

Task: #220. Story: none (standalone task, found in the local review of #215).

## Data shape
- No settings key, value or default changes. `spec.review` stays `pr` or `manual`, and `specs.delivery` stays `pr` or `direct`.
- to-spec gets one derived condition: a Spec PR reviews the spec only when `spec.review` is `pr` and `specs.delivery` is `pr`. In every other case the spec is reviewed before delivery, as for `manual`.

## Seam
- The criterion allows two options. This task takes the second: `to-spec` shows the spec to the person before direct delivery.
- `to-spec` step 7 is the one place that reads `spec.review`, and step 8 is where `specs.delivery` picks a Spec PR or a direct commit. So step 7 can check both keys, and no other skill changes.
- `setup` is not changed. Rejecting the pair would need a check across two keys. Setup steps 3 and 6 check each key against its own value list in `references/walkthrough.md`, and have no rule for a pair. A pair rule would also need an existing pair to be asked again. The `to-spec` change also covers a settings file that setup never checks again.
- `setup` group 4 still says `pr` is "review on the Spec PR". That stays true: with `direct`, no Spec PR exists, so to-spec asks the person.
- With `--auto`, the pair now gets the agent spec review, as `manual` does. Before, it got no review. The `--auto` clause and `references/auto_mode.md` stay until #216 removes them.

## Files
- `skills/sdlc/to-spec/SKILL.md:19` - the `--auto` flag: "If absent, stop for approval when no Spec PR reviews the spec." (was "when `spec.review` is `manual`"), so the flag line does not contradict step 7.
- `skills/sdlc/to-spec/SKILL.md:57` - step 7: "If `--auto` is passed and no Spec PR reviews the spec, run `review` on the spec file (its `spec` playbook) and apply each blocking finding. Otherwise, if no Spec PR reviews the spec, show the spec to the person as for `manual`; if changes are requested, go to step 6. If approved, or a Spec PR reviews the spec, go to step 8. A Spec PR reviews the spec only when `spec.review` is `pr` and `specs.delivery` is `pr`."
- `skills/sdlc/to-spec/references/auto_mode.md:5` - "In step 7, when no Spec PR reviews the spec, run `review` ..." (was "when `spec.review` is not `pr`"), so auto mode reads the same condition as step 7.

## Test plan
- `rg -n "is not \`pr\`" skills/sdlc/to-spec` gives no match, and `rg -n "A Spec PR reviews the spec only when" skills/sdlc/to-spec/SKILL.md` names step 7 (data shape).
- `/to-spec` on a scratch task with `spec.review: pr` and `specs.delivery: direct`: it writes the spec, shows it, and waits for approval. No commit is made before approval (AC).
- `/to-spec` on a scratch task with `spec.review: pr` and `specs.delivery: pr`: it writes the spec and opens the Spec PR without asking (no regression).
- `/to-spec` on a scratch task with `spec.review: manual` and `specs.delivery: direct`: it shows the spec and waits for approval, as before (no regression).

## Open questions
- None.
