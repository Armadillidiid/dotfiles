#!/usr/bin/env bash
# Restart Hyprlock after resume without unlocking the session.
#
# A live hyprlock client can retain the session lock after suspend while its
# surface stops rendering. clear_crashed_lockscreen() cannot clear a live
# client. Hyprland's allow_session_lock_restore option lets a replacement
# locker take over the existing lock.

set -u

uid=$(id -u)
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$uid}"

if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
	HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr/" 2>/dev/null | head -n 1)
	export HYPRLAND_INSTANCE_SIGNATURE
fi

if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || ! hyprctl version >/dev/null 2>&1; then
	echo "refresh-hyprlock: no reachable Hyprland instance" >&2
	exit 1
fi

# A TTY invocation may not inherit the Wayland display name. Reuse it from an
# existing locker before stopping that process; otherwise accept one unique
# Wayland socket in this user's runtime directory.
if [ -z "${WAYLAND_DISPLAY:-}" ]; then
	for pid in $(pgrep -x hyprlock 2>/dev/null || true); do
		[ -r "/proc/$pid/environ" ] || continue
		proc_env=$(tr '\0' '\n' <"/proc/$pid/environ")
		proc_signature=$(printf '%s\n' "$proc_env" | sed -n 's/^HYPRLAND_INSTANCE_SIGNATURE=//p' | head -n 1)
		if [ "$proc_signature" = "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
			WAYLAND_DISPLAY=$(printf '%s\n' "$proc_env" | sed -n 's/^WAYLAND_DISPLAY=//p' | head -n 1)
			[ -z "$WAYLAND_DISPLAY" ] || break
		fi
	done
	if [ -z "${WAYLAND_DISPLAY:-}" ]; then
		wayland_sockets=()
		for socket in "$XDG_RUNTIME_DIR"/wayland-[0-9]*; do
			socket_name=${socket##*/}
			[[ "$socket_name" =~ ^wayland-[0-9]+$ ]] && [ -S "$socket" ] && wayland_sockets+=("$socket_name")
		done
		if [ "${#wayland_sockets[@]}" -eq 1 ]; then
			WAYLAND_DISPLAY=${wayland_sockets[0]}
		else
			echo "refresh-hyprlock: cannot identify a unique Wayland display" >&2
			exit 1
		fi
	fi
	export WAYLAND_DISPLAY
fi

restore_enabled=$(hyprctl -j getoption misc:allow_session_lock_restore 2>/dev/null | jq -r '.bool // false')
if [ "$restore_enabled" != true ]; then
	echo "refresh-hyprlock: misc:allow_session_lock_restore is not enabled; refusing to replace locker" >&2
	exit 1
fi

# Wake outputs before creating replacement lock surfaces. Only force brightness
# to 100% when Hyprland reports DPMS off.
monitors_json=$(hyprctl -j monitors 2>/dev/null) || {
	echo "refresh-hyprlock: could not read monitor state" >&2
	exit 1
}
dpms_off=$(printf '%s' "$monitors_json" | jq -r 'any(.[]; .dpmsStatus == false)') || {
	echo "refresh-hyprlock: could not parse monitor state" >&2
	exit 1
}
if [ "$dpms_off" = true ]; then
	if ! hyprctl dispatch 'hl.dsp.dpms({ action = "on" })' >/dev/null 2>&1; then
		echo "refresh-hyprlock: failed to turn DPMS on" >&2
		exit 1
	fi
	brightnessctl --quiet set 100% >/dev/null 2>&1 ||
		echo "refresh-hyprlock: warning: brightnessctl could not set 100%" >&2
fi

# Restart any existing lock client. Do not clear the compositor's lock state:
# the replacement must inherit it, keeping password authentication required.
locker_pids=$(pgrep -x hyprlock 2>/dev/null || true)
if [ -n "$locker_pids" ]; then
	while read -r pid; do
		[ -n "$pid" ] && kill -TERM "$pid" 2>/dev/null || true
	done <<<"$locker_pids"
	for _ in {1..30}; do
		remaining=$(pgrep -x hyprlock 2>/dev/null || true)
		[ -z "$remaining" ] && break
		sleep 0.1
	done
	if [ -n "${remaining:-}" ]; then
		echo "refresh-hyprlock: old locker did not exit; left it running" >&2
		exit 1
	fi
fi

cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
mkdir -p "$cache_dir"
log_file="$cache_dir/hyprlock-resume.log"
if [ -f "$log_file" ]; then
	log_offset=$(wc -c <"$log_file")
else
	log_offset=0
fi
nohup hyprlock --immediate-render --grace 0 >>"$log_file" 2>&1 </dev/null &
new_pid=$!

locked=0
for _ in {1..50}; do
	if ! kill -0 "$new_pid" 2>/dev/null; then
		break
	fi
	if tail -c +$((log_offset + 1)) "$log_file" 2>/dev/null | grep -Fq 'onLockLocked called'; then
		locked=1
		break
	fi
	sleep 0.1
done
if [ "$locked" -ne 1 ]; then
	echo "refresh-hyprlock: replacement did not confirm lock; inspect $log_file" >&2
	exit 1
fi

echo "refresh-hyprlock: replacement started; session remains locked"
