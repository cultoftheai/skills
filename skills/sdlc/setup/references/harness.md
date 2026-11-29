# Harness facts

## Claude Code

- A skill runs as `/<name>`.
- Connected search tools are the MCP tools in the session, named `mcp__<server>__<tool>`. The built-in `WebSearch` tool is the fallback, so it maps to `null`.

## Codex

- A skill runs as `$<name>` (unverified).
- Connected search tools are the MCP servers in the Codex configuration. The built-in web search is the fallback, so it maps to `null` (unverified).
