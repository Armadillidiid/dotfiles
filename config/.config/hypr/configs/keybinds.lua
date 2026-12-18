-- Keybindings.

local apps = require("configs.apps")
local home = os.getenv("HOME")
local scripts = home .. "/.config/hypr/scripts"
local terminal = apps.terminal
local mainMod = "SUPER"

-- Launch applications
hl.bind(mainMod .. " + semicolon", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + semicolon", hl.dsp.exec_cmd(terminal .. " -1 zellij -l welcome"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(apps.fileManager))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(apps.menu))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(terminal .. " bluetui"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(terminal .. " impala"))
hl.bind(
	mainMod .. " + O",
	hl.dsp.exec_cmd([[
hyprctl clients -j | jq -e '.[] | select(.title == "btop" and .workspace.name == "special:monitor")' \
    && hyprctl dispatch 'hl.dsp.workspace.toggle_special("monitor")' \
    || ]] .. terminal .. [[ --title "btop" -e btop
]])
)
hl.bind(
	mainMod .. " + W",
	hl.dsp.exec_cmd([[
hyprctl clients -j | jq -e '.[] | select(.title == "btop" and .workspace.name == "special:monitor")' \
    && hyprctl dispatch 'hl.dsp.workspace.toggle_special("monitor")' \
    || ]] .. terminal .. [[ --title "btop" -e btop
]])
)
hl.bind("SUPER + V", hl.dsp.exec_cmd(apps.volumeMixer))
hl.bind("SUPER + SHIFT + V", hl.dsp.exec_cmd(apps.equalizer))

-- Switch workspaces
for i = 1, 9 do
	hl.bind(mainMod .. " + " .. i, hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh " .. i))
end
hl.bind(mainMod .. " + 0", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh 10"))
hl.bind(mainMod .. " + mouse_down", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh e+1"))
hl.bind(mainMod .. " + mouse_up", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh e-1"))
-- hl.bind(mainMod .. " + SHIFT + l", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh +1"))
-- hl.bind(mainMod .. " + SHIFT + h", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh -1"))
hl.bind(mainMod .. " + ALT + l", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh +1"))
hl.bind(mainMod .. " + ALT + h", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh -1"))
hl.bind(mainMod .. " + bracketright", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh +1"))
hl.bind(mainMod .. " + bracketleft", hl.dsp.exec_cmd(scripts .. "/switch-workspace.sh -1"))

-- Move window to workspace
for i = 1, 9 do
	hl.bind(mainMod .. " + F" .. i, hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind(mainMod .. " + F10", hl.dsp.window.move({ workspace = 10, follow = false }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ workspace = "+1", follow = true }))
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ workspace = "-1", follow = true }))
-- hl.bind(mainMod .. " + SHIFT + bracketright", hl.dsp.window.move({ workspace = "+1", follow = true }))
-- hl.bind(mainMod .. " + SHIFT + bracketleft", hl.dsp.window.move({ workspace = "-1", follow = true }))

-- Toggle window
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd(scripts .. "/toggle-move-window.sh"))

-- Close window
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd([[hyprctl activewindow | grep pid | tr -d 'pid:' | xargs kill]]))

-- Group windows
hl.bind(mainMod .. " + T", hl.dsp.group.toggle())
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.window.move({ out_of_group = true }))
-- hl.bind(mainMod .. " + bracketleft", hl.dsp.group.prev())
-- hl.bind(mainMod .. " + bracketright", hl.dsp.group.next())

-- Positioning and resizing
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.float())
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.resize({ x = 840, y = 480 }))
hl.bind(mainMod .. " + ALT + h", hl.dsp.window.resize({ x = 1080, y = 1920 }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + SHIFT + F", function()
	local window = hl.get_active_window()
	if not window then
		return
	end

	if window.fullscreen ~= 0 then
		hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = 0, action = "unset" }))
	else
		hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen" }))
	end
end)
hl.bind(mainMod .. " + Return", hl.dsp.layout("swapwithmaster master"))

-- Move window focus
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
-- hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
-- hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Move focus to the next window in the specified direction.
-- If the window is part of a group, focus moves to the next window in the group.
-- If the window is not part of a group, focus moves to the next window in the workspace.
-- hl.bind(mainMod .. " + H", hl.dsp.exec_cmd([[hyprctl activewindow -j | jq --exit-status '.grouped | length > 0' && hyprctl dispatch 'hl.dsp.group.prev()' || hyprctl dispatch 'hl.dsp.focus({ direction = "left" })']]))
-- hl.bind(mainMod .. " + L", hl.dsp.exec_cmd([[hyprctl activewindow -j | jq --exit-status '.grouped | length > 0' && hyprctl dispatch 'hl.dsp.group.next()' || hyprctl dispatch 'hl.dsp.focus({ direction = "right" })']]))
hl.bind(
	mainMod .. " + K",
	hl.dsp.exec_cmd(
		[[hyprctl activewindow -j | jq --exit-status '.grouped | length > 0' && hyprctl dispatch 'hl.dsp.group.prev()' || hyprctl dispatch 'hl.dsp.focus({ direction = "up" })']]
	)
)
hl.bind(
	mainMod .. " + J",
	hl.dsp.exec_cmd(
		[[hyprctl activewindow -j | jq --exit-status '.grouped | length > 0' && hyprctl dispatch 'hl.dsp.group.next()' || hyprctl dispatch 'hl.dsp.focus({ direction = "down" })']]
	)
)
hl.bind(
	"ALT + Tab",
	hl.dsp.exec_cmd(
		[[hyprctl activewindow -j | jq --exit-status '.grouped | length > 0' && hyprctl dispatch 'hl.dsp.group.prev()' || hyprctl dispatch 'hl.dsp.focus({ direction = "up" })']]
	)
)

-- Special workspace
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd(scripts .. "/switch-workspace-special.sh minimized"))
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.exec_cmd(scripts .. "/switch-workspace-special.sh generic"))
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd(scripts .. "/switch-workspace-special.sh generic-2"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(scripts .. "/switch-workspace-special.sh discord"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(scripts .. "/switch-workspace-special.sh whatsapp"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd(scripts .. "/switch-workspace-special.sh slack"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(scripts .. "/switch-workspace-special.sh ai"))
hl.bind(
	mainMod .. " + N",
	hl.dsp.exec_cmd(
		[[hyprctl activewindow -j | jq --exit-status '.workspace.name == "special:minimized"' && hyprctl dispatch 'hl.dsp.window.move({ workspace = "e+0", follow = true })' || hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })']]
	)
)

-- Move/resize windows with LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Window arrangement
hl.bind(mainMod .. " + CTRL + h", hl.dsp.window.move({ into_group = "left" }))
hl.bind(mainMod .. " + CTRL + l", hl.dsp.window.move({ into_group = "right" }))
hl.bind(mainMod .. " + CTRL + k", hl.dsp.window.move({ into_group = "up" }))
hl.bind(mainMod .. " + CTRL + j", hl.dsp.window.move({ into_group = "down" }))

-- Window split ratio
hl.bind(mainMod .. " + comma", hl.dsp.layout("splitratio -0.1"), { repeating = true })
hl.bind(mainMod .. " + period", hl.dsp.layout("splitratio +0.1"), { repeating = true })

-- Pin window
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pin())
hl.bind(
	mainMod .. " + SHIFT + p",
	hl.dsp.exec_cmd([[notify-send 'Pinned window' "The active window has been pinned toggled" -a 'Shell' -t 5000]])
)

-- OBS
-- hl.bind(mainMod .. " + R", hl.dsp.pass({ window = "class:^(com\\.obsproject\\.Studio)$" }))
-- hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("notify-send 'OBS: Recording started' --expire-time=1000"))
-- hl.bind(mainMod .. " + R", hl.dsp.send_shortcut({ mods = "SUPER", key = "R", window = "class:^(com\\.obsproject\\.Studio)$" }))
-- hl.bind(mainMod .. " + SHIFT + R", hl.dsp.pass({ window = "class:^(com\\.obsproject\\.Studio)$" }))
-- hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("notify-send 'OBS: Recording ended' --expire-time=1000"))

-- VNC toggle (remote access via Tailscale)
-- hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(scripts .. "/wayvnc-toggle.sh"))

-- Rofi
-- hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("pkill rofi || rofi -show drun -modi drun,filebrowser,run,window"))
hl.bind(
	mainMod .. " + Space",
	hl.dsp.exec_cmd([[
pkill rofi || rofi -show combi -combi-modes "drun,run" combi
]])
)
-- hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd("hyprctl dispatch 'hl.plugin.hyprexpo.toggle'"))
hl.bind(mainMod .. " + ALT + Space", hl.dsp.exec_cmd(scripts .. "/switch-active-window.sh"))

-- Clipboard
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(scripts .. "/clipboard.sh"))

-- Notification panel
hl.bind(mainMod .. " + SHIFT + Y", hl.dsp.exec_cmd("swaync-client -t -sw"))

-- Screenshot
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("grimblast copy screen"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("grimblast copy area"))

-- Testing notification
-- hl.bind("SUPER + ALT + F12", hl.dsp.exec_cmd([[notify-send 'Test notification' "Here's a really long message to test truncation and wrapping\nYou can middle click or flick this notification to dismiss it!" -a 'Shell' -A "Test1=I got it!" -A "Test2=Another action" -t 5000]]))
-- hl.bind("SUPER + ALT + Equal", hl.dsp.exec_cmd([[notify-send "Urgent notification" "Ah hell no" -u critical -a 'Hyprland keybind']]))

-- Media next and previous
hl.bind(
	"XF86AudioNext",
	hl.dsp.exec_cmd(
		[[playerctl next || playerctl position `bc <<< "100 * $(playerctl metadata mpris:length) / 1000000 / 100"`]]
	),
	{ locked = true }
)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

-- Easyeffects presets
hl.bind(
	mainMod .. " + Z",
	hl.dsp.exec_cmd([[easyeffects -l "Razer BlackShark V2 X" && notify-send "Easyeffects preset: Razer"]])
)
hl.bind(
	mainMod .. " + X",
	hl.dsp.exec_cmd([[easyeffects -l "Galaxy Buds 2" && notify-send "Easyeffects preset: Galaxy Buds 2"]])
)

-- Volume
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(mainMod .. " + Equal", hl.dsp.exec_cmd("playerctl volume 0.05+"), { repeating = true })
hl.bind(mainMod .. " + minus", hl.dsp.exec_cmd("playerctl volume 0.05-"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true })
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })

-- Screen brightness
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd([[brightnessctl set '10%+' && hyprctl dispatch 'hl.dsp.dpms({ action = "on" })']]),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd([[brightnessctl set '10%-']]), { locked = true, repeating = true })
-- Toggle brightness between 33% and 100%
hl.bind(
	mainMod .. " + ALT + g",
	hl.dsp.exec_cmd(
		[[brightnessctl set `brightnessctl get | awk '{print ($1 >= 65535) ? "33%" : "100%"}'` | hyprctl dispatch 'hl.dsp.dpms({ action = "on" })']]
	)
)

hl.bind(mainMod .. " + ALT + v", hl.dsp.exec_cmd([[hyprctl dispatch 'hl.dsp.dpms({ action = "off" })']]))

-- Waybar
hl.bind(mainMod .. " + ALT + b", hl.dsp.exec_cmd("pkill waybar || waybar"))

-- System
hl.bind(mainMod .. " + ALT + R", hl.dsp.exec_cmd(scripts .. "/refresh.sh"))
hl.bind(mainMod .. " + ALT + Delete", hl.dsp.exit())
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd("wlogout"))

-- Voquill (Text-to-speech) class:Voquill-desktop
-- hl.bind(mainMod .. " + R", hl.dsp.pass({ window = "class:^(Voquill-desktop)$" }))
-- hl.bind(mainMod .. " + R", hl.dsp.pass({ window = "class:^(Voquill-gtk-pill)$" }))
-- hl.bind(mainMod .. " + R", hl.dsp.send_shortcut({ mods = "SUPER", key = "R", window = "class:^(Voquill-desktop)$" }))
-- hl.bind(mainMod .. " + R", hl.dsp.send_shortcut({ mods = "SUPER", key = "R", window = "class:^(Voquill-gtk-pill)$" }))
-- hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(scripts .. "/trigger-voquill.sh dictate"))
-- hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("notify-send 'Voquill' --expire-time=1000"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("handy --toggle-transcription"))
-- hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("handy --toggle-post-process"))
-- hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("pkill -USR1 -n handy"))

-- Hex (voice dictation) class:anomaly.hex
-- Hyprland's GlobalShortcuts portal can't bind keys, but Hyprland exposes the
-- shortcuts Hex registers through the `global` dispatcher (see
-- `hyprctl globalshortcuts`). Bind press + release so Hex gets its own
-- hold-to-talk and double-tap lock behaviour.
hl.bind(mainMod .. " + R", hl.dsp.global("anomaly.hex:dictation-SHIFT-LOGO-r"))
hl.bind(mainMod .. " + R", hl.dsp.global("anomaly.hex:dictation-SHIFT-LOGO-r"), { release = true })
