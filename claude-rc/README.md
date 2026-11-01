# claude-rc — always-on Remote Control

Lets Imran start Claude Code sessions **from his phone** on this laptop, with VS Code and Terminal fully quit.

- **Phone:** browser → claude.ai/code, logged in as **imran@understoryagency.com** (not the personal Claude app) → pick this laptop.
- **Runs:** launchd agent `com.imran.claude-rc` → `claude-rc-daemon.sh` → `claude remote-control --permission-mode bypassPermissions` in `~/workspace`.
- **Starts** at every login; **restarts** itself ~30s after any crash/exit.
- **Keeps the Mac awake on AC power only** (`caffeinate -s`). Lid closed or on battery = sleeps as normal.
- Phone sessions are full-access (bypass permissions) and get the same PATH, MCPs and API keys as VS Code.
- `ANTHROPIC_API_KEY` is stripped for the server only (it overrides the claude.ai login → org policy blocks RC). Scripts run by the Bash tool still get it from `.zshrc`.
- Sessions see `CLAUDE_RC_REMOTE=1` → no `clip`, reply inline instead (rule in `~/.claude/CLAUDE.md`).

## Commands (`~/workspace/tools/bin/claude-rc`)
| | |
|---|---|
| `claude-rc` / `claude-rc status` | is it on? |
| `claude-rc restart` | phone gone quiet, or after a Claude update |
| `claude-rc logs` | recent start/exit lines + errors |
| `claude-rc stop` | off until next login |
| `claude-rc start` | back on |

## Turn it off for good
```
launchctl bootout gui/$(id -u)/com.imran.claude-rc
rm ~/Library/LaunchAgents/com.imran.claude-rc.plist
```

## Requirements / limits
- Laptop on, logged in, plugged in, lid open. After a reboot, FileVault needs a physical login first.
- Sessions stuck before a restart don't recover — start a new one.
- Browser pop-ups on the laptop (MCP re-auth, OAuth) can't be completed from the phone.
- If a phone session hangs reading ~/Downloads, ~/Desktop or ~/Documents, a macOS privacy prompt is waiting on the laptop: add `/bin/zsh` in System Settings → Privacy & Security → Full Disk Access.
- Anyone logged into the Understory Claude account has full access to this laptop. Keep 2FA on.

## Logs
`claude-rc.log` (start/exit), `claude-rc.err.log`, `claude-rc.out.log` (raw RC screen output).
