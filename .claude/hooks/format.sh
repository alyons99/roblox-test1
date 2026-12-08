#!/usr/bin/env bash
# PostToolUse: format any Luau file Claude just wrote. Never blocks.
f=$(jq -r '.tool_input.file_path // empty')
[[ $f == *.luau ]] && command -v stylua >/dev/null && stylua "$f" 2>/dev/null
exit 0
