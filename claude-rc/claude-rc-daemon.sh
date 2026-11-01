#!/bin/zsh
# claude-rc-daemon.sh
# Keeps Claude Code Remote Control running so the phone (claude.ai/code, work account)
# can start sessions on this laptop with VS Code / Terminal closed.
# Started by launchd (com.imran.claude-rc) at login and restarted if it exits.
# Turn off / remove: see README.md in this folder.

DIR="$HOME/workspace/tools/claude-rc"
LOG="$DIR/claude-rc.log"
CLAUDE_BIN="$HOME/.local/bin/claude"   # real binary; `claude` in .zshrc is a function

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" >> "$LOG"; }

# Same PATH + API keys as an interactive shell, so phone sessions and MCPs behave like VS Code ones.
source "$HOME/.zshrc" >/dev/null 2>&1
# ANTHROPIC_API_KEY overrides the claude.ai login and org policy blocks RC on it.
# Only stripped for the server; the Bash tool re-sources .zshrc, so scripts still get it.
unset ANTHROPIC_API_KEY
export CLAUDE_RC_REMOTE=1                # lets sessions know they're driven from the phone
cd "$HOME/workspace" || { log "ERROR: no ~/workspace"; exit 1; }

caffeinate -s -w $$ &                     # no system sleep while on AC power; dies with this script
CAFF_PID=$!
RC_PID=""

cleanup() {
  [ -n "$RC_PID" ] && kill "$RC_PID" 2>/dev/null
  kill "$CAFF_PID" 2>/dev/null
  log "daemon stopping"
  exit 0
}
trap cleanup INT TERM

log "starting remote-control (pid $$, $(readlink "$CLAUDE_BIN" | xargs basename))"
"$CLAUDE_BIN" remote-control --permission-mode bypassPermissions </dev/null &
RC_PID=$!
wait $RC_PID
CODE=$?
log "remote-control exited (code $CODE) - launchd will restart it"
kill "$CAFF_PID" 2>/dev/null
exit $CODE
