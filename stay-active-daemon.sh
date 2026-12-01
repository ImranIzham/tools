#!/usr/bin/env bash
# stay-active-daemon.sh
# Auto keep-awake + Slack "active" (green dot), WEEKDAYS 09:00-17:00 US Eastern.
# Started automatically by launchd (com.imran.stayactive) at login and kept alive.
# Self-gates on Eastern time via TZ=America/New_York, so it is correct no matter
# what timezone the laptop is set to and it follows EST/EDT automatically.
#
# Turn off / remove: see stay-active-playbook.md ("Turn it off").

LOG="$HOME/workspace/tools/stay-active.log"
CLICLICK="/opt/homebrew/bin/cliclick"
CAFF_PID=""
WARNED=0

log() { echo "$(TZ=America/New_York date '+%Y-%m-%d %H:%M:%S ET') | $1" >> "$LOG"; }

start_caff() {
  if [ -z "$CAFF_PID" ] || ! kill -0 "$CAFF_PID" 2>/dev/null; then
    caffeinate -d -i -w $$ &        # no display sleep, no idle sleep; dies with daemon
    CAFF_PID=$!
    log "WINDOW OPEN   -> keep-awake on (caffeinate pid $CAFF_PID)"
  fi
}
stop_caff() {
  if [ -n "$CAFF_PID" ] && kill -0 "$CAFF_PID" 2>/dev/null; then
    kill "$CAFF_PID" 2>/dev/null
    log "WINDOW CLOSED -> keep-awake off"
  fi
  CAFF_PID=""
}
cleanup() { stop_caff; log "daemon stopping"; exit 0; }
trap cleanup INT TERM

log "daemon started (pid $$)"
while true; do
  DOW=$(TZ=America/New_York date +%u)               # 1=Mon ... 7=Sun
  HM=$((10#$(TZ=America/New_York date +%H%M)))      # e.g. 1130, base-10 forced

  ON_AC=0; pmset -g batt | grep -q "AC Power" && ON_AC=1   # battery = never keep awake (2026-11-12 drain fix)

  # Battery sleep enforcer (2026-11-12): apps like Zen hold the speaker open silently,
  # which blocks idle sleep. On battery, after 15 min with no input and nothing holding
  # the display on (video/calls do), force sleep. On charge: untouched.
  if [ "$ON_AC" -eq 0 ]; then
    IDLE=$(( $(ioreg -c IOHIDSystem | awk '/HIDIdleTime/ {print $NF; exit}') / 1000000000 ))
    DISP_HELD=$(pmset -g assertions | awk '/^ *PreventUserIdleDisplaySleep/ {print $2; exit}')
    if [ "$IDLE" -ge 900 ] && [ "${DISP_HELD:-0}" -eq 0 ]; then
      log "BATTERY + idle ${IDLE}s, display not held -> sleeping now"
      pmset sleepnow >/dev/null 2>&1
      sleep 60
      continue
    fi
  fi

  if [ "$ON_AC" -eq 1 ] && [ "$DOW" -le 5 ] && [ "$HM" -ge 900 ] && [ "$HM" -lt 1700 ]; then
    start_caff
    DX=$(( (RANDOM % 3) + 1 ))                       # 1-3 px nudge
    # Skip the nudge if the cursor sits in a screen corner: bottom-left is a Lock Screen
    # hot corner, and nudging out-and-back re-enters it (locked the Mac 2026-11-12 20:32).
    if [ "$(osascript -l JavaScript "$HOME/workspace/tools/stay-active-corner-check.js" 2>/dev/null | cut -d' ' -f1)" = "1" ]; then
      sleep $(( (RANDOM % 46) + 45 )); continue
    fi
    ERR=$("$CLICLICK" "m:+${DX},+0" "m:-${DX},+0" 2>&1 >/dev/null)
    if echo "$ERR" | grep -qi "accessibilit"; then
      if [ "$WARNED" -eq 0 ]; then
        log "ERROR: cliclick has NO Accessibility permission - cursor is NOT moving, Slack WILL go away. Fix: System Settings > Privacy & Security > Accessibility > add cliclick."
        WARNED=1
      fi
    else
      [ "$WARNED" -eq 1 ] && log "OK: cliclick working again - jiggle active."
      WARNED=0
    fi
    sleep $(( (RANDOM % 46) + 45 ))                  # 45-90s while in window
  else
    stop_caff
    sleep 120                                        # check every 2 min when off
  fi
done
