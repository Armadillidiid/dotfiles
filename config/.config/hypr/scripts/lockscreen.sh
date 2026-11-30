# For Hyprlock

# `clear_crashed_lockscreen` is a no-op unless a lock client died while the
# session was locked; without it Hyprland refuses the new lock ("Cannot re-lock")
# and leaves the session stuck on the black "lockscreen app died" fallback.
hyprctl eval 'hl.clear_crashed_lockscreen()' >/dev/null 2>&1

pidof hyprlock || hyprlock -q --grace 3
