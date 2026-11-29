# Tests for next_step.sh. gh, ready.sh and ship_gates.sh are faked.

NODE_DEFS='
  def labels: {nodes: (split(",") | map({name: .}))};
  def sub($n; $s; $l): {number: $n, state: $s, labels: ($l | labels)};
  def pull($n; $s): {number: $n, state: $s};
  def review($s; $l; $t): {state: $s, author: {login: $l, __typename: $t}};
  def thread($resolved; $l): {isResolved: $resolved, comments: {nodes: [{author: {login: $l}}]}};
  def qa($r): {body: ":robot: [qa] \($r)\nCommit: aaa\nDate: 2026-11-26T10:00:00Z"};
  def file($p): {path: $p};
  def comment($b; $l; $t; $m): {body: $b, isMinimized: $m, author: {__typename: $t, login: $l}};
  def comment($b; $l; $t): comment($b; $l; $t; false);
  def comment($b; $l): comment($b; $l; "User"; false);
  def comment($b): comment($b; "dev"; "User"; false);
'

# Add an issue. Usage: issue <number> [labels,comma,separated] [jq object of state, parent, subs, prs]
issue() {
    fake_item "$(jq -cn --argjson n "$1" --arg labels "${2:-}" "$NODE_DEFS (${3:-null}) as \$extra | "'
        ({state: "OPEN", parent: null, subs: [], prs: []} + $extra) as $o
        | {__typename: "Issue", number: $n, state: $o.state, labels: ($labels | labels),
           parent: (if $o.parent then {number: $o.parent} else null end),
           subIssues: {nodes: $o.subs}, closedByPullRequestsReferences: {nodes: $o.prs}}')"
}

# Add a pull request by "dev". Usage: pr <number> <issue it closes|-> [jq object of state, body, files, comments, reviews, opinionated, decision, requests, threads]
pr() {
    fake_item "$(jq -cn --argjson n "$1" --arg closes "$2" "$NODE_DEFS (${3:-null}) as \$extra | "'
        ({state: "OPEN", body: "", files: [], comments: [], reviews: [], opinionated: [], decision: null, requests: [], threads: []} + $extra) as $o
        | {__typename: "PullRequest", number: $n, state: $o.state, body: $o.body, author: {login: "dev"},
           reviewDecision: $o.decision,
           files: {nodes: $o.files},
           comments: {nodes: $o.comments},
           closingIssuesReferences: {nodes: (if $closes == "-" then [] else [{number: ($closes | tonumber)}] end)},
           reviews: {nodes: $o.reviews},
           latestOpinionatedReviews: {nodes: $o.opinionated},
           reviewRequests: {nodes: [$o.requests[] | {requestedReviewer: {__typename: "User", login: .}}]},
           reviewThreads: {nodes: $o.threads}}')"
}

# Fail the test when the ship_gates.sh output does not lead to the expected line after a failed merge-pr of PR #9.
assert_gate() {
    fake_gates "$1"
    assert_eq "$(next_line 9 --after merge-pr --result fail)" "$2"
}

test_missing_settings_points_to_setup() {
    rm .sdlc/settings.json
    assert_eq "$(next_line 5 --after qa)" "Next: /sdlc:setup"
    assert_eq "$(next_line 5 --after qa --auto)" "Next: /sdlc:setup --auto"
}

test_auto_is_added_to_commands_and_waits() {
    issue 5 in-progress
    assert_eq "$(next_line 5 --after qa --auto)" "Next: /sdlc:open-pr 5 --auto"
    pr 9 5
    fake_gates "approval: fail - no approval from a person"
    assert_eq "$(next_line 9 --after merge-pr --result fail --auto)" \
        "Next: wait for a person to approve PR #9 (no approval from a person), then run /sdlc:merge-pr 9 --auto"
}

test_codex_form_from_flag_and_environment() {
    issue 5 in-progress
    assert_eq "$(next_line 5 --after qa --harness codex)" 'Next: $open-pr 5'
    assert_eq "$(CODEX_SANDBOX=seatbelt "$SH" "$NEXT_STEP" 5 --after qa)" 'Next: $open-pr 5'
    assert_eq "$(CLAUDECODE=1 "$SH" "$NEXT_STEP" 5 --after qa)" "Next: /sdlc:open-pr 5"
    assert_eq "$(SDLC_HARNESS=codex CLAUDECODE=1 "$SH" "$NEXT_STEP" 5 --after qa)" 'Next: $open-pr 5'
}

test_bad_arguments_exit_2() {
    "$SH" "$NEXT_STEP" abc 2> /dev/null
    assert_eq $? 2
    "$SH" "$NEXT_STEP" 5 --after qa --result maybe 2> /dev/null
    assert_eq $? 2
}

test_hash_ref_is_a_number() {
    issue 5 in-progress
    assert_eq "$(next_line '#5' --after qa)" "Next: /sdlc:open-pr 5"
}

test_unknown_number_prints_a_next_line_and_exits_1() {
    output=$("$SH" "$NEXT_STEP" 404 --after review 2> /dev/null)
    assert_eq $? 1
    assert_eq "$output" "Next: fix this error (#404 is not an issue or a pull request), then run /sdlc:next 404"
}

test_gh_failure_names_its_error() {
    fake_gh "api graphql" 1
    output=$("$SH" "$NEXT_STEP" 9 2> /dev/null)
    assert_eq $? 1
    assert_eq "$output" "Next: fix this error (fake error), then run /sdlc:next 9"
}

test_after_setup() {
    assert_eq "$(next_line - --after setup)" 'Next: /sdlc:to-ticket "<your first request>"'
}

test_after_to_ticket_xs_goes_to_build() {
    assert_eq "$(next_line - --after to-ticket)" 'Next: /sdlc:implement-spec "<the edit in words>"'
}

test_after_to_ticket_without_criteria_is_a_stop() {
    assert_eq "$(next_line - --after to-ticket --result fail)" \
        'Next: add the facts that the acceptance criteria need to the request, then run /sdlc:to-ticket "<the request>"'
}

test_after_to_ticket_routes_by_size() {
    issue 1 ready,size:S
    issue 2 ready,size:M
    issue 3 ready,size:L
    assert_eq "$(next_line 1 --after to-ticket)" "Next: /sdlc:to-spec 1"
    assert_eq "$(next_line 2 --after to-ticket)" "Next: /sdlc:to-tasks 2"
    assert_eq "$(next_line 3 --after to-ticket)" "Next: /sdlc:to-spec 3"
}

test_after_to_ticket_xl_epic_tickets_each_story() {
    issue 10 size:XL '{subs: [sub(11; "OPEN"; "ready,size:S"), sub(12; "OPEN"; "")]}'
    assert_eq "$(next_line 10 --after to-ticket)" "Next: /sdlc:to-ticket 12"
}

test_after_to_ticket_duplicate_in_review_routes_to_its_pr() {
    issue 4 review,size:S '{prs: [pull(8; "OPEN")]}'
    pr 8 4
    assert_eq "$(next_line 4 --after to-ticket)" "Next: /sdlc:review 8"
}

test_after_to_tasks_first_task_and_one_task_story() {
    issue 21 ready '{parent: 20}'
    issue 30 ready,size:S
    assert_eq "$(next_line 21 --after to-tasks)" "Next: /sdlc:to-spec 21"
    assert_eq "$(next_line 30 --after to-tasks)" "Next: /sdlc:to-spec 30"
}

test_after_to_tasks_stop() {
    issue 20 ready,size:L
    issue 22 shaped,size:M
    assert_eq "$(next_line 20 --after to-tasks --result fail)" "Next: /sdlc:to-spec 20"
    assert_eq "$(next_line 22 --after to-tasks --result fail)" "Next: get story #22 approved and labelled ready, then run /sdlc:to-tasks 22"
}

test_after_design() {
    issue 20 ready,size:L
    issue 21 shaped,size:L
    issue 22 ready,size:M
    assert_eq "$(next_line 20 --after design)" "Next: verify and merge the open Design PR for #20, then run /sdlc:next 20"
    assert_eq "$(next_line 21 --after design)" "Next: /sdlc:to-tasks 21"
    assert_eq "$(next_line 22 --after design)" "Next: /sdlc:to-tasks 22"
}

test_after_to_spec_pass() {
    issue 21 shaped '{parent: 20}'
    issue 20 shaped,size:L
    issue 23 ready '{parent: 20}'
    assert_eq "$(next_line 21 --after to-spec)" "Next: /sdlc:implement-spec 21"
    assert_eq "$(next_line 20 --after to-spec)" "Next: /sdlc:to-tasks 20"
    assert_eq "$(next_line 23 --after to-spec)" "Next: verify and merge the open Spec PR for #23, then run /sdlc:next 23"
}

test_after_to_spec_resize() {
    issue 21 ready '{parent: 20}'
    issue 20 ready,size:L
    issue 30 ready,size:M
    assert_eq "$(next_line 21 --after to-spec --result fail)" "Next: /sdlc:to-ticket 20"
    assert_eq "$(next_line 30 --after to-spec --result fail)" "Next: /sdlc:to-tasks 30"
}

test_after_build() {
    issue 21 in-progress '{parent: 20}'
    issue 30 shaped,size:S
    assert_eq "$(next_line 21 --after implement-spec)" "Next: /sdlc:qa 21"
    assert_eq "$(next_line - --after implement-spec)" "Next: /sdlc:qa"
    assert_eq "$(next_line 21 --after implement-spec --result fail)" "Next: /sdlc:to-ticket 20"
    assert_eq "$(next_line - --after implement-spec --result fail)" 'Next: /sdlc:to-ticket "<the edit in words>"'
    assert_eq "$(next_line 30 --after implement-spec --result fail)" "Next: check out the branch of #30 with its spec, then run /sdlc:implement-spec 30"
}

test_after_prove() {
    issue 5 in-progress
    pr 9 5
    pr 10 - '{body: "small fix"}'
    assert_eq "$(next_line 5 --after qa --result pass)" "Next: /sdlc:open-pr 5"
    assert_eq "$(next_line - --after qa --result pass)" "Next: /sdlc:open-pr"
    assert_eq "$(next_line 5 --after qa --result fail)" "Next: /sdlc:implement-spec 5"
    assert_eq "$(next_line - --after qa --result fail)" 'Next: /sdlc:implement-spec "<the edit in words>"'
    assert_eq "$(next_line 9 --after qa --result pass)" "Next: /sdlc:document 5"
    assert_eq "$(next_line 10 --after qa --result pass)" "Next: /sdlc:merge-pr 10"
    assert_eq "$(next_line 9 --after qa --result fail)" "Next: /sdlc:implement-spec 5"
    assert_eq "$(next_line 10 --after qa --result fail)" 'Next: /sdlc:implement-spec "<the edit in words>"'
}

test_after_open_pr() {
    assert_eq "$(next_line 9 --after open-pr)" "Next: /sdlc:review 9"
    assert_eq "$(next_line 5 --after open-pr --result fail)" "Next: /sdlc:qa 5"
    assert_eq "$(next_line - --after open-pr --result fail)" "Next: /sdlc:qa"
}

test_after_review_of_a_pr() {
    pr 9 5
    pr 8 5 '{comments: [qa("pass")]}'
    pr 7 - '{body: "small fix"}'
    pr 6 - '{body: "Fixes #3", comments: [qa("pass")]}'
    assert_eq "$(next_line 9 --after review --result pass)" "Next: /sdlc:qa 9"
    assert_eq "$(next_line 8 --after review --result pass)" "Next: /sdlc:document 5"
    assert_eq "$(next_line 9 --after review --result fail)" "Next: /sdlc:handle-review 9"
    assert_eq "$(next_line 7 --after review --result pass)" "Next: /sdlc:qa 7"
    assert_eq "$(next_line 6 --after review --result pass)" "Next: /sdlc:document 3"
}

test_after_review_of_a_spec() {
    issue 5 shaped,size:S
    assert_eq "$(next_line 5 --after review --result pass)" "Next: /sdlc:implement-spec 5"
    assert_eq "$(next_line 5 --after review --result fail)" \
        "Next: apply the review findings to the spec or design of #5, then run /sdlc:implement-spec 5"
}

test_after_review_of_a_local_review() {
    issue 21 in-progress '{parent: 20}'
    assert_eq "$(next_line 21 --after review --result pass)" "Next: /sdlc:qa 21"
    assert_eq "$(next_line 21 --after review --result fail)" \
        "Next: settle the findings left in .sdlc/work/21/self-review.md, then run /sdlc:implement-spec 21"
    assert_eq "$(next_line 21 --after review --result fail --auto)" \
        "Next: settle the findings left in .sdlc/work/21/self-review.md, then run /sdlc:implement-spec 21 --auto"
    assert_eq "$(next_line - --after review --result pass)" "Next: /sdlc:qa"
    assert_eq "$(next_line - --after review --result fail)" \
        'Next: settle the findings left in .sdlc/work/xs/self-review.md, then run /sdlc:implement-spec "<the edit in words>"'
    assert_eq "$(next_line - --after review --result fail --harness codex)" \
        'Next: settle the findings left in .sdlc/work/xs/self-review.md, then run $implement-spec "<the edit in words>"'
    printf '{"work":{"path":"./tmp/work/"}}\n' > .sdlc/settings.json
    assert_eq "$(next_line 21 --after review --result fail)" \
        "Next: settle the findings left in tmp/work/21/self-review.md, then run /sdlc:implement-spec 21"
    assert_eq "$(next_line - --after review --result fail)" \
        'Next: settle the findings left in tmp/work/xs/self-review.md, then run /sdlc:implement-spec "<the edit in words>"'
}

test_after_verify_spec() {
    pr 12 - '{body: "Spec for #5"}'
    pr 13 - '{body: "Design for #87", requests: ["alice"]}'
    assert_eq "$(next_line 12 --after verify-spec --result pass)" "Next: /sdlc:merge-pr 12"
    assert_eq "$(next_line 12 --after verify-spec --result fail)" "Next: /sdlc:handle-review 12"
    assert_eq "$(next_line 13 --after verify-spec --result pass)" \
        "Next: wait for review from @alice on PR #13, then run /sdlc:next 13"
}

test_after_handle_review() {
    pr 9 5 '{threads: [thread(false; "alice")]}'
    pr 10 6 '{requests: ["alice"], threads: [thread(false; "dev")]}'
    pr 11 7 '{threads: [thread(true; "alice")]}'
    pr 12 - '{body: "Spec for #7", threads: [thread(true; "alice")]}'
    assert_eq "$(next_line 9 --after handle-review)" "Next: /sdlc:handle-review 9"
    assert_eq "$(next_line 10 --after handle-review)" "Next: wait for review from @alice on PR #10, then run /sdlc:next 10"
    assert_eq "$(next_line 11 --after handle-review)" "Next: /sdlc:review 11"
    assert_eq "$(next_line 12 --after handle-review)" "Next: /sdlc:verify-spec 12"
}

test_after_document() {
    assert_eq "$(next_line 9 --after document)" "Next: /sdlc:merge-pr 9"
}

test_after_merge_pr_pass() {
    pr 9 5 '{state: "MERGED"}'
    pr 7 - '{state: "MERGED"}'
    issue 30 ready,size:M
    fake_ready 30
    assert_eq "$(next_line 9 --after merge-pr --result pass)" "Next: /sdlc:retro 5"
    assert_eq "$(next_line 7 --after merge-pr --result pass)" "Next: /sdlc:to-tasks 30"
}

test_after_merge_pr_fail_names_the_gate() {
    pr 9 5
    assert_gate "threads: fail - 1 unanswered: url" "Next: /sdlc:handle-review 9"
    assert_gate "qa: fail - no Official QA comment found; run qa 9 first" "Next: /sdlc:qa 9"
    assert_gate "qa: fail - local HEAD a is not the PR head b" "Next: check out the head of PR #9, then run /sdlc:merge-pr 9"
    assert_gate "checks: fail - failed: lint" "Next: fix the failed checks on PR #9 (failed: lint), then run /sdlc:merge-pr 9"
    assert_gate "approval: fail - no approval from a person" \
        "Next: wait for a person to approve PR #9 (no approval from a person), then run /sdlc:merge-pr 9"
    assert_gate "checks: fail - pending: test" "Next: wait for CI on PR #9 (pending: test), then run /sdlc:merge-pr 9"
    assert_gate "approval: pass - approved by alice" "Next: /sdlc:merge-pr 9"
}

test_after_retro() {
    assert_eq "$(next_line - --after retro)" 'Next: /sdlc:to-ticket "<your next request>"'
    issue 30 ready,size:S
    fake_ready 30
    assert_eq "$(next_line 5 --after retro)" "Next: /sdlc:to-spec 30"
}

test_route_issue_stages() {
    issue 1
    issue 2 blocked,size:S
    issue 3 shaped,size:S
    issue 4 in-progress,size:S
    issue 5 review,size:S
    issue 6 ready,size:M '{subs: [sub(7; "CLOSED"; "done"), sub(8; "OPEN"; "ready")]}'
    issue 8 ready '{parent: 6}'
    assert_eq "$(next_line 1)" "Next: /sdlc:to-ticket 1"
    assert_eq "$(next_line 2)" "Next: wait until a person unblocks #2, then run /sdlc:next 2"
    assert_eq "$(next_line 3)" "Next: /sdlc:implement-spec 3"
    assert_eq "$(next_line 4)" "Next: /sdlc:implement-spec 4"
    assert_eq "$(next_line 5)" "Next: /sdlc:open-pr 5"
    assert_eq "$(next_line 6)" "Next: /sdlc:to-spec 8"
}

test_route_done_issue_and_no_ref_go_to_next_ready() {
    issue 1 done '{state: "CLOSED"}'
    issue 3 ready,size:S
    fake_ready 1 3
    assert_eq "$(next_line 1)" "Next: /sdlc:to-spec 3"
    assert_eq "$(next_line -)" "Next: /sdlc:to-spec 3"
}

test_route_pull_request_states() {
    issue 4 review,size:S '{prs: [pull(9; "OPEN")]}'
    pr 9 4
    pr 10 4 '{reviews: [review("COMMENTED"; "dev"; "User")], threads: [thread(false; "bot")]}'
    pr 11 4 '{reviews: [review("APPROVED"; "alice"; "User")], opinionated: [review("APPROVED"; "alice"; "User")]}'
    pr 12 4 '{reviews: [review("COMMENTED"; "dev"; "User")], requests: ["alice"]}'
    pr 13 4 '{reviews: [review("COMMENTED"; "dev"; "User")]}'
    pr 16 4 '{reviews: [review("COMMENTED"; "dev"; "User")], comments: [qa("pass")]}'
    pr 17 - '{body: "Spec for #4"}'
    pr 18 - '{files: [file(".sdlc/specs/4-task.md")], reviews: [review("COMMENTED"; "dev"; "User")]}'
    pr 19 - '{body: "Spec for #4", files: [file("src/app.sh")]}'
    pr 14 - '{state: "CLOSED"}'
    assert_eq "$(next_line 4)" "Next: /sdlc:review 9"
    assert_eq "$(next_line 10)" "Next: /sdlc:handle-review 10"
    assert_eq "$(next_line 11)" "Next: /sdlc:merge-pr 11"
    assert_eq "$(next_line 12)" "Next: wait for review from @alice on PR #12, then run /sdlc:next 12"
    assert_eq "$(next_line 13)" "Next: /sdlc:qa 13"
    assert_eq "$(next_line 16)" "Next: /sdlc:document 4"
    assert_eq "$(next_line 17)" "Next: /sdlc:verify-spec 17"
    assert_eq "$(next_line 18)" "Next: /sdlc:merge-pr 18"
    assert_eq "$(next_line 19)" "Next: /sdlc:review 19"
    assert_eq "$(next_line 14)" "Next: reopen PR #14 or open a new one, then run /sdlc:next 14"
}

test_bot_approval_is_not_a_person() {
    pr 15 4 '{reviews: [review("APPROVED"; "ci-bot"; "Bot")], opinionated: [review("APPROVED"; "ci-bot"; "Bot")], comments: [qa("pass")]}'
    assert_eq "$(next_line 15)" "Next: /sdlc:document 4"
}

# Make "dev" the only person with push access, next to a bot writer and a read-only user.
solo_repo() {
    fake_collaborators '[{"login":"dev","type":"User","permissions":{"push":true}},{"login":"dependabot","type":"Bot","permissions":{"push":true}},{"login":"reader","type":"User","permissions":{"push":false,"pull":true}}]'
}

test_solo_approved_prs_route_to_merge_pr() {
    solo_repo
    pr 20 4 '{reviews: [review("COMMENTED"; "dev"; "User")], comments: [comment("LGTM")]}'
    pr 21 - '{body: "Spec for #4", reviews: [review("COMMENTED"; "dev"; "User")], requests: ["alice"], comments: [comment("/approve")]}'
    pr 22 - '{body: "Design for #87", reviews: [review("COMMENTED"; "dev"; "User")], requests: ["alice"], comments: [comment("Approved!")]}'
    assert_eq "$(next_line 20)" "Next: /sdlc:merge-pr 20"
    assert_eq "$(next_line 21)" "Next: /sdlc:merge-pr 21"
    assert_eq "$(next_line 22)" "Next: /sdlc:merge-pr 22"
    assert_eq "$(next_line 21 --after verify-spec --result pass)" "Next: /sdlc:merge-pr 21"
    assert_eq "$(next_line 22 --after verify-spec --result pass)" "Next: /sdlc:merge-pr 22"
}

test_solo_approval_uses_the_review_prefix() {
    solo_repo
    printf '{"review":{"prefix":":bot:"}}\n' > .sdlc/settings.json
    pr 20 4 '{reviews: [review("COMMENTED"; "dev"; "User")], comments: [comment(":bot: [approval] approved in chat by @dev")]}'
    pr 21 4 '{reviews: [review("COMMENTED"; "dev"; "User")], comments: [comment(":robot: [approval] approved in chat by @dev")]}'
    assert_eq "$(next_line 20)" "Next: /sdlc:merge-pr 20"
    assert_eq "$(next_line 21)" "Next: /sdlc:qa 21"
}

test_solo_prs_without_approval_keep_their_route() {
    solo_repo
    pr 20 4 '{reviews: [review("COMMENTED"; "dev"; "User")], comments: [comment("LGTM"; "lead"), comment("LGTM"; "dev"; "Bot"), comment("LGTM"; "dev"; "User"; true), comment("looks good to me")]}'
    pr 21 4 '{reviews: [review("COMMENTED"; "dev"; "User")], comments: [qa("pass")]}'
    pr 22 - '{body: "Spec for #4", reviews: [review("COMMENTED"; "dev"; "User")]}'
    pr 23 - '{body: "Design for #87", reviews: [review("COMMENTED"; "dev"; "User")]}'
    assert_eq "$(next_line 20)" "Next: /sdlc:qa 20"
    assert_eq "$(next_line 21)" "Next: /sdlc:document 4"
    assert_eq "$(next_line 4 --after document)" "Next: /sdlc:merge-pr 4"
    assert_eq "$(next_line 22)" "Next: /sdlc:merge-pr 22"
    assert_eq "$(next_line 23 --after verify-spec --result pass)" "Next: /sdlc:merge-pr 23"
}

test_blocking_reviews_stop_solo_approval() {
    solo_repo
    pr 20 4 '{reviews: [review("CHANGES_REQUESTED"; "lead"; "User")], opinionated: [review("CHANGES_REQUESTED"; "lead"; "User")], comments: [comment("LGTM")]}'
    pr 21 4 '{reviews: [review("COMMENTED"; "dev"; "User")], decision: "REVIEW_REQUIRED", comments: [comment("LGTM")]}'
    pr 22 4 '{reviews: [review("COMMENTED"; "dev"; "User")], decision: "CHANGES_REQUESTED", comments: [comment("LGTM")]}'
    assert_eq "$(next_line 20)" "Next: /sdlc:qa 20"
    assert_eq "$(next_line 21)" "Next: /sdlc:qa 21"
    assert_eq "$(next_line 22)" "Next: /sdlc:qa 22"
}

test_solo_detection_fails_closed() {
    pr 20 4 '{reviews: [review("COMMENTED"; "dev"; "User")], comments: [comment("LGTM")]}'
    fake_collaborators 1 "HTTP 403"
    assert_eq "$(next_line 20)" "Next: /sdlc:qa 20"
    fake_collaborators '{"message":"forbidden"}'
    assert_eq "$(next_line 20)" "Next: /sdlc:qa 20"
    fake_collaborators "$(jq -cn '[{login:"dev",type:"User",permissions:{push:true}}] + [range(99) | {login:"b\(.)",type:"Bot",permissions:{push:true}}]')"
    assert_eq "$(next_line 20)" "Next: /sdlc:qa 20"
    fake_collaborators '[{"login":"lead","type":"User","permissions":{"push":true}}]'
    assert_eq "$(next_line 20)" "Next: /sdlc:qa 20"
}

test_two_writers_keep_the_current_routes() {
    pr 20 4 '{reviews: [review("COMMENTED"; "dev"; "User")], comments: [comment("LGTM")]}'
    pr 21 - '{body: "Spec for #4", reviews: [review("COMMENTED"; "dev"; "User")], requests: ["alice"], comments: [comment("/approve")]}'
    pr 22 4 '{reviews: [review("COMMENTED"; "dev"; "User")]}'
    assert_eq "$(next_line 20)" "Next: /sdlc:qa 20"
    assert_eq "$(next_line 21)" "Next: wait for review from @alice on PR #21, then run /sdlc:next 21"
    assert_eq "$(next_line 21 --after verify-spec --result pass)" \
        "Next: wait for review from @alice on PR #21, then run /sdlc:next 21"
    : > gh.log
    assert_eq "$(next_line 22)" "Next: /sdlc:qa 22"
    assert_eq "$(gh_calls 'api repos')" ""
}

test_after_merge_pr_fail_asks_the_solo_maintainer_to_approve() {
    pr 9 5
    assert_gate "approval: fail - no solo approval from dev" \
        "Next: approve PR #9 (no solo approval from dev), then run /sdlc:merge-pr 9"
    assert_gate "$(printf 'approval: fail - no solo approval from dev\nchecks: fail - pending: test')" \
        "Next: wait for CI on PR #9 (pending: test), then run /sdlc:merge-pr 9"
    assert_gate "$(printf 'approval: fail - no approval from a person\nchecks: fail - pending: test')" \
        "Next: wait for a person to approve PR #9 (no approval from a person), then run /sdlc:merge-pr 9"
    assert_gate "approval: fail - changes requested by lead" \
        "Next: wait for a person to approve PR #9 (changes requested by lead), then run /sdlc:merge-pr 9"
    assert_gate "approval: fail - GitHub review decision is REVIEW_REQUIRED" \
        "Next: wait for a person to approve PR #9 (GitHub review decision is REVIEW_REQUIRED), then run /sdlc:merge-pr 9"
}

test_person_approval_uses_latest_reviews_and_blocking_reviews() {
    pr 20 4 '{reviews: [review("APPROVED"; "alice"; "User"), review("CHANGES_REQUESTED"; "alice"; "User")], opinionated: [review("CHANGES_REQUESTED"; "alice"; "User")]}'
    pr 21 4 '{reviews: [review("APPROVED"; "alice"; "User"), review("CHANGES_REQUESTED"; "lead"; "User")], opinionated: [review("APPROVED"; "alice"; "User"), review("CHANGES_REQUESTED"; "lead"; "User")]}'
    pr 22 4 '{reviews: [review("APPROVED"; "alice"; "User")], opinionated: [review("APPROVED"; "alice"; "User")], decision: "REVIEW_REQUIRED"}'
    pr 23 - '{body: "Spec for #4", reviews: [review("APPROVED"; "alice"; "User"), review("CHANGES_REQUESTED"; "lead"; "User")], opinionated: [review("APPROVED"; "alice"; "User"), review("CHANGES_REQUESTED"; "lead"; "User")], requests: ["bob"]}'
    assert_eq "$(next_line 20)" "Next: /sdlc:qa 20"
    assert_eq "$(next_line 21)" "Next: /sdlc:qa 21"
    assert_eq "$(next_line 22)" "Next: /sdlc:qa 22"
    assert_eq "$(next_line 23 --after verify-spec --result pass)" "Next: wait for review from @bob on PR #23, then run /sdlc:next 23"
}
