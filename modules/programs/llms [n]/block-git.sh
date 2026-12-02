#! /usr/bin/env bash
# Claude Code PreToolUse hook (matcher: Bash): block mutating bare-git commands
# and tell Claude to use jj instead. Reads the hook JSON on stdin.
# Exit 2 blocks the tool call and feeds stderr back to Claude.

cmd=$(jq -r '.tool_input.command // empty')

subcmds='add|commit|push|pull|fetch|checkout|switch|restore|reset|rebase|merge|cherry-pick|revert|stash|branch|tag|rm|mv|clean|am|apply'

# (?<!jj ) lets `jj git push` / `jj git fetch` through.
# The optional group skips global flags such as `git -C dir` or `git -c k=v`.
pattern="(?<!jj )(?<![\w./-])git(\s+-\S+(\s+[^-\s]\S*)?)*\s+($subcmds)(\s|$)"

if printf '%s' "$cmd" | grep -qP "$pattern"; then
  echo "Bare git write commands are blocked in this repo. Use jj instead (e.g. 'jj commit', 'jj describe', 'jj git push', 'jj bookmark', 'jj rebase'). Read-only git commands are still allowed." >&2
  exit 2
fi

exit 0
