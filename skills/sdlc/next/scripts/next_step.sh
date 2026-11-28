#!/bin/sh
# Print the Next: line, the full command to run after a skill or for an issue.
#
# Usage: next_step.sh <issue-or-pr|-> [--after <skill>] [--result pass|fail] [--auto] [--harness claude-code|codex]
#
# - <issue-or-pr> is an issue or PR number. "-" means no issue: XS work, a
#   first run after setup, or a repo retro.
# - With --after, the after_<skill> function maps the skill that just ran and
#   its result (default pass) to the next command. Where the result alone
#   cannot decide, the script reads the issue or PR with gh.
# - Without --after, the script reads where the issue or PR stands (size,
#   stage, PR state, review threads) and names the skill that comes next.
#   With "-", it names the next ready task.
# - --auto adds --auto to the printed command.
# - --harness picks the command form. Default: the SDLC_HARNESS environment
#   variable, else detected from the environment, else claude-code.
#
# When no skill can run yet, the line says what it waits for or what a person
# must do, then the command to run after that. Without .sdlc/settings.json the
# line is "Next: /sdlc:setup" in Claude Code. It runs ready.sh and
# ship_gates.sh from its own directory, and reads JSON with jq.
#
# Exit code 0 when it printed a Next: line, 2 on bad arguments, 1 when gh or
# a helper script fails (it still prints a Next: line).

set -u

HERE=$(dirname "$0")
SETTINGS=.sdlc/settings.json
SKILLS='setup to-ticket design to-tasks to-spec implement-spec qa open-pr review verify-spec handle-review document merge-pr retro'
DEFAULT_REVIEW_PREFIX=':robot:'
DEFAULT_SPECS_PATH=.sdlc/specs
DEFAULT_WORK_PATH=.sdlc/work
TAB=$(printf '\t')
EDIT='"<the edit in words>"'
FIRST_REQUEST='"<your first request>"'
NEXT_REQUEST='"<your next request>"'
ITEM_QUERY='
query($owner: String!, $name: String!, $number: Int!) {
  repository(owner: $owner, name: $name) {
    issueOrPullRequest(number: $number) {
      __typename
      ... on Issue {
        number state
        labels(first: 50) { nodes { name } }
        parent { number }
        subIssues(first: 50) { nodes { number state labels(first: 50) { nodes { name } } } }
        closedByPullRequestsReferences(first: 10, includeClosedPrs: true) { nodes { number state } }
      }
      ... on PullRequest {
        number state body reviewDecision
        author { login }
        files(first: 100) { nodes { path } }
        comments(last: 100) { nodes { body isMinimized author { __typename login } } }
        closingIssuesReferences(first: 10) { nodes { number } }
        reviews(first: 100) { nodes { state author { __typename login } } }
        latestOpinionatedReviews(first: 100) { nodes { state author { __typename login } } }
        reviewRequests(first: 20) { nodes { requestedReviewer { __typename ... on User { login } } } }
        reviewThreads(first: 100) { nodes { isResolved comments(last: 1) { nodes { author { login } } } } }
      }
    }
  }
}'
JQ_DEFS='
  def label_names: [(.labels.nodes // [])[].name];
  def stage: first(label_names[] | select(IN("ready", "shaped", "in-progress", "review", "done", "blocked"))) // null;
  def size: first(label_names[] | select(startswith("size:")) | ltrimstr("size:")) // null;
  def open_subs: [(.subIssues.nodes // []) | sort_by(.number)[] | select(.state == "OPEN" and stage != "done")];
  def open_pr: first((.closedByPullRequestsReferences.nodes // [])[] | select(.state == "OPEN") | .number) // null;
  def keyword_issue: (.body // "") | first(match("\\b(?:close[sd]?|fix(?:e[sd])?|resolve[sd]?)\\s+#(\\d+)"; "i") | .captures[0].string | tonumber);
  def closing_issue: (.closingIssuesReferences.nodes // [])[0].number // keyword_issue // null;
  def is_spec_pr:
    [(.files.nodes // [])[].path] as $p
    | if ($p | length) > 0 then all($p[]; startswith($specs))
      else ((.body // "") | test("\\b(?:Spec|Design)\\s+for\\s+#\\d+"; "i")) end;
  def has_official_qa_pass:
    ([(.comments.nodes // [])[] | .body // "" | select(startswith($review_prefix + " [qa]"))] | last // "") as $c
    | ($c | ltrimstr($review_prefix + " [qa]") | ascii_downcase | split("\n")[0] | gsub("^\\s+|\\s+$"; "") | split(" ")[0] // "") == "pass";
  def author: .author.login // null;
  def threads_needing_reply: author as $a | [(.reviewThreads.nodes // [])[] | select((.isResolved | not) and (.comments.nodes | last | .author.login) != $a)];
  def reviews: .reviews.nodes // [];
  def requested_reviewers: [(.reviewRequests.nodes // [])[] | .requestedReviewer // {} | select(.__typename == "User") | .login];
  def opinionated_reviews: .latestOpinionatedReviews.nodes // [];
  def has_human_approval: author as $a | any(opinionated_reviews[]; .state == "APPROVED" and .author.__typename == "User" and .author.login != $a);
  def has_blocking_review:
    any(opinionated_reviews[]; .state == "CHANGES_REQUESTED")
    or (.reviewDecision | IN("CHANGES_REQUESTED", "REVIEW_REQUIRED"));
  def first_nonempty_line: split("\n") | map(gsub("^\\s+|\\s+$"; "")) | map(select(length > 0)) | first // "";
  def is_approval_body:
    (. // "") | first_nonempty_line
    | startswith($review_prefix + " [approval]") or test("^(/approve|approve|approved|lgtm)[.!]*$"; "i");
  def has_solo_approval_comment:
    author as $a
    | $a != null
      and any((.comments.nodes // [])[];
        (.isMinimized // false | not)
        and .author != null
        and .author.login == $a
        and (.author.__typename // "User") == "User"
        and (.body | is_approval_body));
'
SOLO_CHECK='
  if type == "array" and length < 100 then
    ([.[] | select(type == "object" and .type == "User" and (.permissions | type == "object" and .push == true)) | .login] | unique) == [$author]
  else false end'
COLLAB_ENDPOINT='repos/{owner}/{repo}/collaborators?affiliation=all&permission=push&per_page=100'

# Print the usage comment at the top of this script to stderr.
usage() {
    sed -n '2,/^$/s/^# \{0,1\}//p' "$0" >&2
}

# Print the usage and exit 2.
bad_arguments() {
    usage
    exit 2
}

# Keep the message as the error and exit 1.
fail() {
    printf '%s\n' "$1" > "$ERROR_FILE"
    exit 1
}

# Keep the stderr of the failed command as the error, or the message when it is empty, and exit 1.
fail_command() {
    [ -s "$ERROR_FILE" ] || printf '%s\n' "$1" > "$ERROR_FILE"
    exit 1
}

# Exit 0 when the first argument is one of the words in the second.
one_of() {
    printf '%s\n' $2 | grep -qxF -- "$1"
}

# Exit 0 when the text starts with the prefix.
starts_with() {
    case "$1" in
        "$2"*) return 0 ;;
    esac
    return 1
}

# Print a directory path with leading "./" removed and a single trailing "/".
normalize_prefix() {
    dir=$1
    while [ "${dir#./}" != "$dir" ]; do
        dir=${dir#./}
    done
    while [ "${dir%/}" != "$dir" ] && [ "$dir" != / ]; do
        dir=${dir%/}
    done
    if [ "$dir" = / ]; then
        printf '/\n'
    else
        printf '%s/\n' "$dir"
    fi
}

# Read review.prefix, normalized specs.path, and normalized work.path from .sdlc/settings.json when present.
read_settings() {
    REVIEW_PREFIX=$DEFAULT_REVIEW_PREFIX
    specs=$DEFAULT_SPECS_PATH
    work=$DEFAULT_WORK_PATH
    if [ -f "$SETTINGS" ] && command -v jq >/dev/null 2>&1; then
        val=$(jq -r '.review.prefix // empty' "$SETTINGS" 2>/dev/null)
        [ -z "$val" ] || REVIEW_PREFIX=$val
        val=$(jq -r '.specs.path // empty' "$SETTINGS" 2>/dev/null)
        [ -z "$val" ] || specs=$val
        val=$(jq -r '.work.path // empty' "$SETTINGS" 2>/dev/null)
        [ -z "$val" ] || work=$val
    fi
    SPECS_PREFIX=$(normalize_prefix "$specs")
    WORK_PREFIX=$(normalize_prefix "$work")
}

# Print the value of a jq expression on the item JSON, with the definitions above. Prints nothing for null.
get() {
    printf '%s\n' "$1" | jq -r --arg review_prefix "$REVIEW_PREFIX" --arg specs "$SPECS_PREFIX" "$JQ_DEFS ($2) // empty"
}

# Exit 0 when a jq expression on the item JSON is true.
holds() {
    printf '%s\n' "$1" | jq -e --arg review_prefix "$REVIEW_PREFIX" --arg specs "$SPECS_PREFIX" "$JQ_DEFS $2" > /dev/null
}

# Print a step that runs a skill with its arguments.
skill() {
    printf '%s\n' "$*"
}

# Print a step that waits for the reason, then takes the step.
wait_then() {
    case "$2" in
        *"$TAB"*) printf '%s, then run %s\n' "$1" "$2" ;;
        *) printf '%s%s%s\n' "$1" "$TAB" "$2" ;;
    esac
}

# Print a step as a person types it, with the harness prefix and --auto.
render() {
    case "$1" in
        *"$TAB"*) printf '%s, then run %s%s%s\n' "${1%%"$TAB"*}" "$PREFIX" "${1#*"$TAB"}" "$AUTO" ;;
        *) printf '%s%s%s\n' "$PREFIX" "$1" "$AUTO" ;;
    esac
}

# Print the issue or pull request with this number as JSON.
item() {
    found=$(gh api graphql -f "query=$ITEM_QUERY" -F 'owner={owner}' -F 'name={repo}' -F "number=$1" \
        --jq '.data.repository.issueOrPullRequest' 2> "$ERROR_FILE") || fail_command "gh api graphql failed"
    if [ -z "$found" ] || [ "$found" = null ]; then
        fail "#$1 is not an issue or a pull request"
    fi
    printf '%s\n' "$found"
}

# Print the numbers that ready.sh lists, in its order.
ready_numbers() {
    listed=$(sh "$HERE/ready.sh" 2> "$ERROR_FILE") || fail_command "sh .sdlc/scripts/ready.sh failed"
    printf '%s\n' "$listed" | sed -n 's/^#\([0-9][0-9]*\).*/\1/p'
}

# Exit 0 when the gate failed in the ship_gates.sh output.
gate_failed() {
    printf '%s\n' "$1" | grep -q "^$2: fail - "
}

# Print the detail of a failed gate in the ship_gates.sh output.
gate_detail() {
    printf '%s\n' "$1" | sed -n "s/^$2: fail - //p" | tail -n 1
}

# Exit 0 when the login is the only non-bot User with push access. Fails closed on any gh or jq error.
is_solo_author() {
    [ -n "$1" ] || return 1
    collaborators=$(gh api "$COLLAB_ENDPOINT" 2> /dev/null) || return 1
    printf '%s\n' "$collaborators" | jq -e --arg author "$1" "$SOLO_CHECK" > /dev/null 2>&1
}

# Exit 0 when no review blocks the pull request and a person approved it, or its solo maintainer approved it in a PR comment.
is_approved() {
    holds "$1" 'has_blocking_review | not' || return 1
    holds "$1" has_human_approval && return 0
    holds "$1" has_solo_approval_comment || return 1
    is_solo_author "$(get "$1" author)"
}

# Print the next step for an issue or a pull request number.
route() {
    found=$(item "$1") || exit 1
    if [ "$(get "$found" .__typename)" = PullRequest ]; then
        route_pr "$found"
    else
        route_issue "$found"
    fi
}

# Print the next step for an issue, from its size, stage, sub-issues and PR.
route_issue() {
    issue_number=$(get "$1" .number)
    current=$(get "$1" stage)
    if [ "$(get "$1" .state)" != OPEN ] || [ "$current" = done ]; then
        next_ready "$issue_number"
    elif [ "$current" = blocked ]; then
        wait_then "wait until a person unblocks #$issue_number" "next $issue_number"
    elif [ "$(get "$1" size)" = XL ]; then
        route_epic "$1"
    elif [ -z "$current" ]; then
        skill to-ticket "$issue_number"
    else
        route_stage "$1" "$current"
    fi
}

# Print the next step for an issue that has a stage label.
route_stage() {
    issue_number=$(get "$1" .number)
    issue_size=$(get "$1" size)
    first_sub=$(get "$1" 'open_subs[0].number')
    open_pull=$(get "$1" open_pr)
    if [ "$2" = ready ] && [ -n "$first_sub" ]; then
        route "$first_sub"
    elif [ "$2" = ready ] && [ "$issue_size" = M ]; then
        skill to-tasks "$issue_number"
    elif [ "$2" = ready ]; then
        skill to-spec "$issue_number"
    elif [ "$2" = shaped ] && [ "$issue_size" = L ]; then
        skill to-tasks "$issue_number"
    elif [ "$2" = shaped ]; then
        skill implement-spec "$issue_number"
    elif [ -n "$open_pull" ]; then
        route "$open_pull"
    elif [ "$2" = in-progress ]; then
        skill implement-spec "$issue_number"
    else
        skill open-pr "$issue_number"
    fi
}

# Print the next step for an XL epic: run to-ticket on the next story, or route the first open one.
route_epic() {
    unframed=$(get "$1" 'first(open_subs[] | select(size == null and stage == null) | .number)')
    first_sub=$(get "$1" 'open_subs[0].number')
    if [ -n "$unframed" ]; then
        skill to-ticket "$unframed"
    elif [ -n "$first_sub" ]; then
        route "$first_sub"
    else
        next_ready "$(get "$1" .number)"
    fi
}

# Print the next step for a pull request, from its state, reviews, threads and Official QA.
route_pr() {
    pr_number=$(get "$1" .number)
    task=$(get "$1" closing_issue)
    pr_state=$(get "$1" .state)
    if [ "$pr_state" = MERGED ]; then
        next_ready
    elif [ "$pr_state" = CLOSED ]; then
        wait_then "reopen PR #$pr_number or open a new one" "next ${task:-$pr_number}"
    elif holds "$1" 'threads_needing_reply | length > 0'; then
        skill handle-review "$pr_number"
    elif holds "$1" 'reviews | length == 0'; then
        if holds "$1" is_spec_pr; then
            skill verify-spec "$pr_number"
        else
            skill review "$pr_number"
        fi
    elif is_approved "$1"; then
        skill merge-pr "$pr_number"
    elif holds "$1" 'requested_reviewers | length > 0'; then
        wait_for_review "$1"
    elif holds "$1" is_spec_pr; then
        skill merge-pr "$pr_number"
    elif ! holds "$1" has_official_qa_pass; then
        skill qa "$pr_number"
    else
        document_or_merge_pr "$1"
    fi
}

# Print the step for the first ready task other than the skipped number, or run to-ticket on a new request when none is ready.
next_ready() {
    numbers=$(ready_numbers) || exit 1
    first=$(printf '%s\n' "$numbers" | grep -vxF -- "${1:-}" | head -n 1)
    if [ -z "$first" ]; then
        skill to-ticket "$NEXT_REQUEST"
    else
        route "$first"
    fi
}

# Print the wait for the people asked to review the pull request.
wait_for_review() {
    logins=$(get "$1" 'requested_reviewers | map("@" + .) | join(", ")')
    pr_number=$(get "$1" .number)
    wait_then "wait for review from $logins on PR #$pr_number" "next $pr_number"
}

# Print document for the task that the pull request closes, or merge-pr for XS work.
document_or_merge_pr() {
    task=$(get "$1" closing_issue)
    if [ -n "$task" ]; then
        skill document "$task"
    else
        skill merge-pr "$(get "$1" .number)"
    fi
}

# Exit 0 when the issue is ready and its parent is an L story.
under_l_story() {
    parent=$(get "$1" .parent.number)
    [ "$(get "$1" stage)" = ready ] && [ -n "$parent" ] || return 1
    parent_item=$(item "$parent") || exit 1
    [ "$(get "$parent_item" size)" = L ]
}

# setup: run to-ticket on the first request.
after_setup() {
    skill to-ticket "$FIRST_REQUEST"
}

# to-ticket: XS goes to implement-spec; a stop needs criteria; an issue is routed by its size and stage.
after_to_ticket() {
    if [ -n "$FAILED" ]; then
        wait_then "add the facts that the acceptance criteria need to the request" "to-ticket ${REF:-\"<the request>\"}"
    elif [ -z "$REF" ]; then
        skill implement-spec "$EDIT"
    else
        route "$REF"
    fi
}

# to-tasks: route the task or the re-sized story; a stop names the missing design or approval.
after_to_tasks() {
    if [ -z "$FAILED" ]; then
        route "$REF"
        return
    fi
    story=$(item "$REF") || exit 1
    if [ "$(get "$story" size)" = L ] && [ "$(get "$story" stage)" = ready ]; then
        skill to-spec "$REF"
    else
        wait_then "get story #$REF approved and labelled ready" "to-tasks $REF"
    fi
}

# design: a shaped L story or downgraded M story goes to to-tasks; a ready L story waits on its Design PR.
after_design() {
    issue=$(item "$REF") || exit 1
    if [ -z "$FAILED" ] && [ "$(get "$issue" stage)" = shaped ]; then
        skill to-tasks "$REF"
    elif [ -z "$FAILED" ] && [ "$(get "$issue" size)" = M ]; then
        skill to-tasks "$REF"
    elif [ -z "$FAILED" ]; then
        wait_then "verify and merge the open Design PR for #$REF" "next $REF"
    else
        route_issue "$issue"
    fi
}

# to-spec: a shaped spec goes to implement-spec and a shaped design to to-tasks; a ready task waits on its Spec PR; a stop sends the L story back to to-ticket or routes the issue.
after_to_spec() {
    issue=$(item "$REF") || exit 1
    if [ -z "$FAILED" ] && [ "$(get "$issue" stage)" = shaped ] && [ "$(get "$issue" size)" = L ]; then
        skill to-tasks "$REF"
    elif [ -z "$FAILED" ] && [ "$(get "$issue" stage)" = shaped ]; then
        skill implement-spec "$REF"
    elif [ -z "$FAILED" ]; then
        wait_then "verify and merge the open Spec PR for #$REF" "next $REF"
    elif under_l_story "$issue"; then
        skill to-ticket "$(get "$issue" .parent.number)"
    else
        route_issue "$issue"
    fi
}

# implement-spec: QA the change; a stop re-sizes through to-ticket or names what blocks the build.
after_implement_spec() {
    if [ -z "$FAILED" ]; then
        skill qa ${REF:+"$REF"}
        return
    fi
    if [ -z "$REF" ]; then
        skill to-ticket "$EDIT"
        return
    fi
    issue=$(item "$REF") || exit 1
    case "$(get "$issue" stage)" in
        in-progress) skill to-ticket "$(get "$issue" ".parent.number // $REF")" ;;
        shaped) wait_then "check out the branch of #$REF with its spec" "implement-spec $REF" ;;
        *) route_issue "$issue" ;;
    esac
}

# qa: local goes to open-pr or back to implement-spec; Official PR QA goes to document/merge-pr or back to implement-spec.
after_qa() {
    if [ -n "$REF" ]; then
        proved=$(item "$REF") || exit 1
        if [ "$(get "$proved" .__typename)" = PullRequest ]; then
            if [ -n "$FAILED" ]; then
                task=$(get "$proved" closing_issue)
                skill implement-spec "${task:-$EDIT}"
            else
                document_or_merge_pr "$proved"
            fi
            return
        fi
    fi
    if [ -n "$FAILED" ]; then
        skill implement-spec "${REF:-$EDIT}"
    else
        skill open-pr ${REF:+"$REF"}
    fi
}

# open-pr: review the new PR; a stop means no QA evidence for the head, so run qa again.
after_open_pr() {
    if [ -n "$FAILED" ]; then
        skill qa ${REF:+"$REF"}
    else
        skill review ${REF:+"$REF"}
    fi
}

# review: findings go to handle-review, a clean Code PR to Official qa (or document/merge-pr if QA passed); a spec with findings goes back to its author; a local review goes to qa or back to implement-spec.
after_review() {
    if [ -z "$REF" ]; then
        after_local_review "$EDIT" "${WORK_PREFIX}xs/self-review.md"
        return
    fi
    reviewed=$(item "$REF") || exit 1
    if [ "$(get "$reviewed" .__typename)" = Issue ] && [ "$(get "$reviewed" stage)" = in-progress ]; then
        after_local_review "$REF" "${WORK_PREFIX}$REF/self-review.md"
    elif [ "$(get "$reviewed" .__typename)" = Issue ]; then
        step=$(route_issue "$reviewed") || exit 1
        if [ -n "$FAILED" ]; then
            wait_then "apply the review findings to the spec or design of #$REF" "$step"
        else
            printf '%s\n' "$step"
        fi
    elif [ -n "$FAILED" ]; then
        skill handle-review "$REF"
    elif ! holds "$reviewed" has_official_qa_pass; then
        skill qa "$REF"
    else
        document_or_merge_pr "$reviewed"
    fi
}

# Print the step after a local review that implement-spec stopped on or passed: qa, or implement-spec again once the findings in self-review.md are settled.
after_local_review() {
    if [ -n "$FAILED" ]; then
        wait_then "settle the findings left in $2" "implement-spec $1"
    else
        skill qa ${REF:+"$REF"}
    fi
}

# verify-spec: findings go to handle-review, a clean Spec/Design PR waits for a reviewer or goes to merge-pr.
after_verify_spec() {
    verified=$(item "$REF") || exit 1
    if [ -n "$FAILED" ]; then
        skill handle-review "$REF"
    elif is_approved "$verified"; then
        skill merge-pr "$REF"
    elif holds "$verified" 'requested_reviewers | length > 0'; then
        wait_for_review "$verified"
    else
        skill merge-pr "$REF"
    fi
}

# handle-review: retry unanswered threads, wait for a requested person, or re-verify/re-review.
after_handle_review() {
    pull=$(item "$REF") || exit 1
    if holds "$pull" 'threads_needing_reply | length > 0'; then
        skill handle-review "$REF"
    elif holds "$pull" 'requested_reviewers | length > 0'; then
        wait_for_review "$pull"
    elif holds "$pull" is_spec_pr; then
        skill verify-spec "$REF"
    else
        skill review "$REF"
    fi
}

# document: merge the PR with merge-pr.
after_document() {
    skill merge-pr ${REF:+"$REF"}
}

# merge-pr: a merge goes to retro; a failed gate names who clears it.
after_merge_pr() {
    pull=$(item "$REF") || exit 1
    task=$(get "$pull" closing_issue)
    if [ -n "$FAILED" ]; then
        gate_step "$pull" "$(sh "$HERE/ship_gates.sh" "$REF" 2> /dev/null)"
    elif [ -n "$task" ]; then
        skill retro "$task"
    else
        next_ready
    fi
}

# Print the step that clears the first failed gate in the ship_gates.sh output, or merge-pr again when none failed.
gate_step() {
    pr_number=$(get "$1" .number)
    qa=$(gate_detail "$2" qa)
    checks=$(gate_detail "$2" checks)
    approval=$(gate_detail "$2" approval)
    if gate_failed "$2" threads; then
        skill handle-review "$pr_number"
    elif gate_failed "$2" qa && starts_with "$qa" "local HEAD"; then
        wait_then "check out the head of PR #$pr_number" "merge-pr $pr_number"
    elif gate_failed "$2" qa; then
        skill qa "$pr_number"
    elif gate_failed "$2" checks && starts_with "$checks" failed; then
        wait_then "fix the failed checks on PR #$pr_number ($checks)" "merge-pr $pr_number"
    elif gate_failed "$2" approval && ! starts_with "$approval" "no solo approval from "; then
        wait_then "wait for a person to approve PR #$pr_number ($approval)" "merge-pr $pr_number"
    elif gate_failed "$2" checks; then
        wait_then "wait for CI on PR #$pr_number ($checks)" "merge-pr $pr_number"
    elif gate_failed "$2" approval; then
        wait_then "approve PR #$pr_number ($approval)" "merge-pr $pr_number"
    else
        skill merge-pr "$pr_number"
    fi
}

# retro: the next ready task.
after_retro() {
    next_ready
}

# Print the harness: SDLC_HARNESS, else claude-code when CLAUDECODE is set, else codex when a CODEX_ variable is set.
detect_harness() {
    if one_of "${SDLC_HARNESS:-}" 'claude-code codex'; then
        printf '%s\n' "$SDLC_HARNESS"
    elif [ -n "${CLAUDECODE:-}" ]; then
        echo claude-code
    elif env | grep -q '^CODEX_'; then
        echo codex
    else
        echo claude-code
    fi
}

# Set RAW_REF, AFTER, FAILED, AUTO and HARNESS from the command line. Exit 2 on bad arguments.
parse_args() {
    RAW_REF='' AFTER='' FAILED='' AUTO='' HARNESS=''
    while [ $# -gt 0 ]; do
        case "$1" in
            --after) [ $# -ge 2 ] && one_of "$2" "$SKILLS" || bad_arguments; AFTER=$2; shift ;;
            --result) [ $# -ge 2 ] && one_of "$2" 'pass fail' || bad_arguments; [ "$2" = pass ] || FAILED=1; shift ;;
            --harness) [ $# -ge 2 ] && one_of "$2" 'claude-code codex' || bad_arguments; HARNESS=$2; shift ;;
            --auto) AUTO=' --auto' ;;
            -?*) bad_arguments ;;
            *) [ -z "$RAW_REF" ] || bad_arguments; RAW_REF=$1 ;;
        esac
        shift
    done
}

# Set REF from RAW_REF: the number without "#", or empty for "-". Exit 2 when it is neither.
parse_ref() {
    REF=${RAW_REF#\#}
    case "$RAW_REF" in
        -) REF='' ;;
        '' | '#' | *[!0-9#]* | ?*#*) bad_arguments ;;
        *) REF=$(expr "$REF" + 0) ;;
    esac
}

# Print the next step for the parsed arguments.
decide() {
    if [ -n "$AFTER" ]; then
        after_fn=$(printf '%s\n' "$AFTER" | tr '-' '_')
        "after_$after_fn"
    elif [ -n "$REF" ]; then
        route "$REF"
    else
        next_ready
    fi
}

parse_args "$@"
parse_ref
case "${HARNESS:-$(detect_harness)}" in
    codex) PREFIX='$' ;;
    *) PREFIX='/sdlc:' ;;
esac
if [ ! -f "$SETTINGS" ]; then
    printf 'Next: %s\n' "$(render setup)"
    exit 0
fi
read_settings
ERROR_FILE=$(mktemp)
trap 'rm -f "$ERROR_FILE"' EXIT
if step=$(decide); then
    printf 'Next: %s\n' "$(render "$step")"
    exit 0
fi
error=$(cat "$ERROR_FILE")
printf 'error: %s\n' "$error" >&2
printf 'Next: %s\n' "$(render "fix this error ($error)$TAB""next $RAW_REF")"
exit 1
