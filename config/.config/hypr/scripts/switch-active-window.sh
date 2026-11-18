#!/usr/bin/env bash
# rofi -show window for Hyprland, basically

state="$(hyprctl -j clients)"
active_window="$(hyprctl -j activewindow)"

current_addr="$(echo "$active_window" | jq -r '.address')"

window="$(echo "$state" |
	jq -r '.[] | select(.monitor != -1 ) | "\(.address)    \(.workspace.name)    \(.title)"' |
	sed "s|$current_addr|📍 Current ->|" |
	sort -r |
	rofi -i -dmenu -config ~/.config/rofi/config-switch-window.rasi )"

addr="$(echo "$window" | awk '{print $1}')"
ws="$(echo "$window" | awk '{print $2}')"

if [[ "$addr" =~ ^focused* ]]; then
	echo 'already focused, exiting'
	exit 0
fi

fullscreen_on_same_ws="$(echo "$state" | jq -r ".[] | select(.fullscreen == true) | select(.workspace.name == \"$ws\") | .address")"

if [[ "$window" != "" ]]; then
	if [[ "$fullscreen_on_same_ws" == "" ]]; then
		hyprctl dispatch "hl.dsp.focus({ window = 'address:${addr}' })"
	else
		# If we want to focus app_A and app_B is fullscreen on the same workspace,
		# app_A will get focus, but app_B will remain on top.
		# This monstrosity is to make sure app_A will end up on top instead.
		# XXX: doesn't handle fullscreen 0, but I don't care.
		notify-send 'Complex switch' "$window"
		hyprctl dispatch "hl.dsp.focus({ window = 'address:${fullscreen_on_same_ws}' })"
		hyprctl dispatch "hl.dsp.window.fullscreen({ mode = 'fullscreen' })"
		hyprctl dispatch "hl.dsp.focus({ window = 'address:${addr}' })"
		hyprctl dispatch "hl.dsp.window.fullscreen({ mode = 'fullscreen' })"
	fi
fi
