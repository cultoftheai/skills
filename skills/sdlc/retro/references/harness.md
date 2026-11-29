# Harness facts

Read the transcripts of each harness below. A harness with no session for the path gives nothing. That is normal when the task was built in the other harness.

For each transcript file, run the filter of its harness with `jq -cnR --arg worktree <path> --arg session <file name without extension> '<filter>' < <file>`. The filter is the common part below followed by the part of the harness. It prints one JSON object per line with the keys `session`, `timestamp`, `after` and `text`: a user message that follows an agent action. `after` lists the agent actions (tool names, or `message`) since the previous user message. `text` is cut to 500 characters. A file that prints nothing has no such message or is not a session of the worktree. Skip a file that `jq` cannot read, and name it in the report.

## Common part

```jq
def inside($w): ($w | sub("/+$"; "")) as $r | . == $r or startswith($r + "/");
def blank: test("^\\s*$");
def clip: [splits("\\s+") | select(. != "")] | join(" ") | if length <= 500 then . else .[:497] + "..." end;
def corrections: reduce .[] as [$kind, $value, $t] ({actions: [], last: null, found: []};
  if $kind == "agent" then .actions += [$value]
  else (if (.actions | length) > 0 and $value != .last
        then .found += [{session: $session, timestamp: $t, after: (.actions | unique | .[:5]), text: ($value | clip)}]
        else . end) | .actions = [] | .last = $value end)
  | .found[];
```

## Claude Code

- Transcripts: `~/.claude/projects/<folder>/<session>.jsonl`, or under `$CLAUDE_CONFIG_DIR/projects/` when that variable is set. `<folder>` is the worktree path with each character that is not a letter or a digit replaced by `-`. A folder name longer than 200 characters is cut and gets a hash suffix. Read every folder whose name starts with the first 200 characters of that name, so that sessions in folders inside the worktree count too.
- Subagent transcripts are in `<folder>/<session>/subagents/`. Do not read them, because their user messages come from an agent.

```jq
def actions: if type == "array" then [.[] | select(.type == "tool_use") | .name // "tool"] + (if any(.[]; .type == "text") then ["message"] else [] end)
  elif . == null or . == "" or . == false then [] else ["message"] end;
def human($f): if type == "object" then .kind == "human" else $f end;
def typed: select(type == "string" and (blank | not) and (test("^\\s*<") | not));
def event: (.timestamp // "") as $t
  | if .type == "assistant" then (.message // {}).content | actions[] | ["agent", ., $t]
    elif .type == "user" then select(.origin | human(true)) | (.message // {}).content
      | (if type == "array" then select(all(.[]; .type == "text")) | map(.text // "") | join("\n") else . end) | typed | ["human", ., $t]
    elif .type == "attachment" then (.attachment // {}) as $a
      | select($a.type == "queued_command" and ($a.origin | human($a.commandMode == "prompt"))) | $a.prompt | typed | ["human", ., $t]
    else empty end;
[inputs | fromjson? | objects | select((.isSidechain or .isMeta) | not) | select((.cwd // "") | tostring | inside($worktree)) | event] | corrections
```

## Codex

- Transcripts: `~/.codex/sessions/YYYY/MM/DD/rollout-<time>-<id>.jsonl` and `~/.codex/archived_sessions/`, or under `$CODEX_HOME` when that variable is set. Read every `rollout-*` file there; the filter keeps only the sessions of the worktree. Codex can compress old files to `.jsonl.zst`. Read them with `zstd -dcq <file> | jq ...` only when `zstd` is installed; if not, name them in the report as skipped.
- These facts come from the Codex source (openai/codex, commit 60fc55b). They were not checked on a Codex install: unverified.

```jq
def own: (if (.source | type) == "object" then .source | has("subagent") or has("internal") else false end) as $sub
  | ((.cwd // "") | tostring | inside($worktree)) and ((.parent_thread_id or .agent_path or $sub) | not);
def action: if .type == "function_call" or .type == "custom_tool_call" then .name // "tool"
  elif .type == "local_shell_call" or .type == "web_search_call" then .type | rtrimstr("_call")
  elif .type == "message" and .role == "assistant" then "message" else empty end;
def event: (.payload // {}) as $p | (.timestamp // "") as $t
  | if .type == "event_msg" and $p.type == "user_message" then $p.message | select(type == "string" and (blank | not)) | ["human", ., $t]
    elif .type == "response_item" then $p | action | ["agent", ., $t]
    else empty end;
[inputs | fromjson? | objects] as $records
| select(([$records[] | select(.type == "session_meta")][0].payload // {}) | own)
| [$records[] | event] | corrections
```
