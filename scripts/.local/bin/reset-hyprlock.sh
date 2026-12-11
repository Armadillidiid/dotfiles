#!/bin/bash
# Recover from a dead lockscreen.
#
# When hyprlock dies while the session is locked, Hyprland keeps the session
# locked and paints its black "lockscreen app died" fallback. A freshly started
# hyprlock used to be refused ("Cannot re-lock"), so the only way out was this.
#
# Safe to run from another tty (Ctrl+Alt+F3): it finds the running Hyprland
# instance itself. Also brings the panel back to 100% if output was DPMS-off,
# since the lock screen may have been invisible purely because the panel slept.
#
#   reset-hyprlock.sh

set -u

uid=$(id -u)
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$uid}"

# hyprctl needs the compositor signature; the tty you recover from won't have it.
if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
  HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr/" 2>/dev/null | head -n 1)
  export HYPRLAND_INSTANCE_SIGNATURE
fi

if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || ! hyprctl version >/dev/null 2>&1; then
  echo "reset-hyprlock: no reachable Hyprland instance in $XDG_RUNTIME_DIR/hypr/" >&2
  exit 1
fi

# Read DPMS state before touching anything that could wake the outputs.
monitors_json=$(hyprctl -j monitors 2>/dev/null) || {
  echo "reset-hyprlock: could not read monitor state" >&2
  exit 1
}
dpms_off=$(printf '%s' "$monitors_json" | jq -r 'any(.[]; .dpmsStatus == false)') || {
  echo "reset-hyprlock: could not read monitor DPMS state" >&2
  exit 1
}
if [ "$dpms_off" = true ]; then
  dpms_off=1
else
  dpms_off=0
fi

# A live locker cannot be cleared with clear_crashed_lockscreen(). Restart it
# with lock restoration enabled so the session stays protected.
eval_rc=0
eval_out=$(hyprctl eval 'hl.clear_crashed_lockscreen()' 2>&1) || eval_rc=$?
case "$eval_out" in
  *"session is locked with a client"*)
    exec "$HOME/.config/hypr/scripts/refresh-hyprlock.sh"
    ;;
  *"session is not locked"*) lock_msg="no session lock to clear" ;;
  *"error:"*)
    echo "reset-hyprlock: Hyprland refused recovery: $eval_out" >&2
    [ "$eval_rc" -ne 0 ] || eval_rc=1
    exit "$eval_rc"
    ;;
  *) lock_msg="crashed lockscreen cleared; session unlocked" ;;
esac

if [ "$dpms_off" -eq 1 ]; then
  if ! hyprctl dispatch 'hl.dsp.dpms({ action = "on" })' >/dev/null 2>&1; then
    echo "reset-hyprlock: failed to turn DPMS on" >&2
    exit 1
  fi
  brightnessctl --quiet set 100% >/dev/null 2>&1 ||
    echo "reset-hyprlock: warning: brightnessctl could not set 100%" >&2
  echo "$lock_msg; outputs woken and brightness set to 100%."
else
  echo "$lock_msg; outputs already on."
fi
