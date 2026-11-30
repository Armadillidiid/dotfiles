-- Autostart programs.

local apps = require("configs.apps")
local home = os.getenv("HOME")
local scripts = home .. "/.config/hypr/scripts"
local terminal = apps.terminal

hl.on("hyprland.start", function()
	-- Portal
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP DISPLAY QT_QPA_PLATFORM XDG_SESSION_TYPE QT_QPA_PLATFORMTHEME"
	)
	hl.exec_cmd(
		"systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP DISPLAY QT_QPA_PLATFORM XDG_SESSION_TYPE QT_QPA_PLATFORMTHEME"
	)
	hl.exec_cmd(scripts .. "/xdg-portal.sh")

	-- Authentication Agent
	hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")

	-- SSH Agent
	-- hl.exec_cmd([[eval "$(ssh-agent -s)"]]) -- Using Kwallet ssh integration

	-- Plugins
	hl.exec_cmd("hyprpm reload")

	-- Wallpaper
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("awww img $HOME/.cache/homescreen-wallpaper.png")

	-- System monitor
	hl.exec_cmd(terminal .. " -T btop btop")

	-- Equalizer
	hl.exec_cmd("/usr/bin/easyeffects --gapplication-service")

	-- Clipboard manager
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")

	-- Idle manager
	hl.exec_cmd("hypridle")

	-- Gamma filter
	hl.exec_cmd("hyprsunset")

	-- Notification center
	hl.exec_cmd("swaync")

	-- Panel bar
	hl.exec_cmd("waybar")

	-- Apps
	hl.exec_cmd("vesktop")
	hl.exec_cmd("spotify", { workspace = "special:minimized" })
	hl.exec_cmd("nm-applet")
	hl.exec_cmd("kteatime")
	hl.exec_cmd("firefox")
	hl.exec_cmd("caffeine")
	hl.exec_cmd("/usr/bin/firefoxpwa site launch 01M0WBFVWFK4HRFS5ZHRAB0H3T") -- Whatsapp
	hl.exec_cmd("xdg-open appimagekit_cbe16be480d8ecd574b70091ca6fba01-voquill-desktop.desktop")
	-- hl.exec_cmd("/opt/Cliq/cliq")
	-- hl.exec_cmd(terminal .. " -1 --start-as=minimized")

	-- Brightness
	-- hl.exec_cmd("brightnessctl set 30%")

	-- Windscribe
	-- hl.exec_cmd("windscribe-cli locations")

	-- Kwallet
	hl.exec_cmd("/usr/lib/pam_kwallet_init")
	hl.exec_cmd("qdbus org.kde.kwalletd6 /modules/kwalletd6 org.kde.KWallet.open kdewallet 0 login")

	-- Syncthing
	hl.exec_cmd("syncthing")
	hl.exec_cmd("syncthingtray-qt6 --wait")

	-- Auto-cpufreq
	hl.exec_cmd("sudo auto-cpufreq --force reset")

	-- KDE Connect
	hl.exec_cmd("/usr/bin/kdeconnectd")
	hl.exec_cmd("/usr/bin/kdeconnect-indicator")

	-- AI clients
	hl.exec_cmd("/usr/bin/firefoxpwa site launch 01M02DC3SEESNQ8RXH4J99QA6J") -- Grok
	hl.exec_cmd("/usr/bin/firefoxpwa site launch 01K48HHV275BD2XF43A31MSWE4") -- ChatGPT
	-- hl.exec_cmd("/usr/bin/firefoxpwa site launch 01K0Q49H5FJM5M5TQRM4JA17AH") -- Claude

	-- Zellij
	hl.exec_cmd("/usr/bin/zellij delete-session --force heartbeat")
	hl.exec_cmd("/usr/bin/zellij delete-session --force heartbeats-heartbeat")

	-- VNC remote access (Tailscale)
	-- Started by systemd service
	-- hl.exec_cmd(scripts .. "/wayvnc-toggle.sh")

	-- Dark mode
	hl.exec_cmd([[gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"]])
	hl.exec_cmd([[kvantummanager --set "GraphiteDark"]])

	-- hl.exec_cmd("handy --start-hidden")
	hl.exec_cmd("hex service")
	hl.exec_cmd("slack --startup")
end)
