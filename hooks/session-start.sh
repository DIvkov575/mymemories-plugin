#!/usr/bin/env bash
# SessionStart hook (plugin edition). Two jobs, both cheap and best-effort:
#   1. Symlink the current project's memory dir into the central repo (autolink).
#   2. Sync the central repo DOWN (git pull --ff-only), in the background.
# Reads the hook JSON on stdin ("cwd"). Never blocks the session; never fails it.
#
# The plugin ships its scripts under ${CLAUDE_PLUGIN_ROOT}; the private memories
# repo lives at $MEM_HOME (default ~/workplace/mymemories, override in env).
set -uo pipefail
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
MEM_HOME="${MEM_HOME:-$HOME/workplace/mymemories}"

payload="$(cat)"
cwd="$(printf '%s' "$payload" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("cwd",""))' 2>/dev/null)"
[ -z "$cwd" ] && cwd="$PWD"

# 1. Symlink this project (local, fast).
[ -x "$PLUGIN_ROOT/autolink.sh" ] && MEM_HOME="$MEM_HOME" "$PLUGIN_ROOT/autolink.sh" "$cwd" >/dev/null 2>&1 || true

# 2. Pull central memories down (background, timed out, detached — never hangs
#    the session or leaks a long-lived process onto it).
if [ -d "$MEM_HOME/.git" ]; then
  ( timeout 20 git -C "$MEM_HOME" pull --ff-only ) >/dev/null 2>&1 &
  disown 2>/dev/null || true
fi
exit 0
