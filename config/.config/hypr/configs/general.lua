-- General appearance, input, devices and animations.

local colors = require("wallust.wallust-hyprland")

local background = colors.background or "rgb(1E1E2E)"
local foreground = colors.foreground or "rgb(CDD6F4)"
local color12 = colors.color12 or "rgb(89B4FA)"

hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })

-- Lid: blank internal panel on close, restore on open (logind ignores lid switch).
-- `hyprctl keyword` is not available with the Lua config manager, so update the
-- monitor rule directly instead.
hl.bind("switch:off:Lid Switch", function()
	-- hl.monitor() merges with the existing rule; explicitly clear disabled.
	hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1, disabled = false })
end, { locked = true })
hl.bind("switch:on:Lid Switch", function()
	hl.monitor({ output = "eDP-1", disabled = true })
end, { locked = true })

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.config({
	general = {
		border_size = 2,
		gaps_in = 4,
		gaps_out = 10,
		resize_on_border = true,
		layout = "master",

		-- col.active_border   = "rgba(0DB7D4FF)",
		-- col.inactive_border = "rgba(31313600)",

		col = {
			active_border = foreground,
			inactive_border = background,
		},
	},

	dwindle = {
		preserve_split = true,
		permanent_direction_override = true,
	},

	group = {
		col = {
			border_active = foreground,
			border_inactive = background,
			-- border_active   = "rgba(0DB7D4FF)",
			-- border_inactive = "rgba(31313600)",
		},

		groupbar = {
			height = 1,
			font_size = 12,
			text_color_inactive = "rgba(255, 255, 255, 0.75)",
			indicator_height = 16,
			text_offset = -10,
			-- text_color = background,
			-- col.active   = color12,
			-- col.inactive = background,
			-- col.active   = "rgba(0DB7D4FF)",
			-- col.inactive = "rgba(31313600)",
		},
	},

	master = {
		mfact = 0.50,
		new_status = "slave",
	},

	decoration = {
		rounding = 6,
		active_opacity = 1.0,
		inactive_opacity = 0.95,
		fullscreen_opacity = 1.0,

		shadow = {
			enabled = true,
			range = 4,
			offset = { 0, 2 },
			render_power = 3,
			color = color12,
			color_inactive = background,
		},

		blur = {
			enabled = true,
			xray = false,
			size = 5,
			passes = 2,
			ignore_opacity = false,
			new_optimizations = true,
		},
	},

	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "caps:none",
		kb_rules = "",

		repeat_rate = 50,
		repeat_delay = 300,

		left_handed = 0,
		follow_mouse = 1,
		float_switch_override_focus = 0,

		touchpad = {
			disable_while_typing = true,
			natural_scroll = true,
			clickfinger_behavior = 0,
			middle_button_emulation = 1,
			tap_to_click = 1,
			drag_lock = 0,
		},
	},

	xwayland = {
		force_zero_scaling = true,
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		vrr = 1,
		-- Let a freshly started lock client take over a stale lock left behind by
		-- a crashed lockscreen app; otherwise Hyprland refuses to re-lock and the
		-- session is stuck on the black "lockscreen app died" screen.
		allow_session_lock_restore = true,
	},

	debug = {
		disable_logs = false,
		enable_stdout_logs = true,
		colored_stdout_logs = true,
	},

	animations = {
		enabled = true,
	},

	cursor = {
		no_hardware_cursors = true,
		inactive_timeout = 10,
	},
})

-- Enable scrolling with the middle mouse button.
-- Unplugging and replugging the mouse changes its name, hence the suffixes.
for i = 0, 4 do
	local suffix = i == 0 and "" or "-" .. i
	hl.device({
		name = "razer-razer-viper-mini" .. suffix,
		scroll_method = "on_button_down",
		scroll_button = 274,
	})
end

hl.device({
	name = "msft0001:00-06cb:ce2d-touchpad",
	sensitivity = 0.55,
	enabled = true,
})

hl.device({
	name = "syna3071:00-06cb:82f1-touchpad",
	sensitivity = 0.3,
	enabled = true,
})

hl.device({
	name = "kanata",
	enabled = true,
})

hl.device({
	name = "at-translated-set-2-keyboard",
	enabled = true,
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Animation curves
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("md3_standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
hl.curve("md3_decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("md3_accel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.1 } } })
hl.curve("crazyshot", { type = "bezier", points = { { 0.1, 1.5 }, { 0.76, 0.92 } } })
hl.curve("hyprnostretch", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
hl.curve("menu_decel", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.curve("menu_accel", { type = "bezier", points = { { 0.38, 0.04 }, { 1, 0.07 } } })
hl.curve("easeInOutCirc", { type = "bezier", points = { { 0.85, 0 }, { 0.15, 1 } } })
hl.curve("easeOutCirc", { type = "bezier", points = { { 0, 0.55 }, { 0.45, 1 } } })
hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("softAcDecel", { type = "bezier", points = { { 0.26, 0.26 }, { 0.15, 1 } } })
hl.curve("md2", { type = "bezier", points = { { 0.4, 0 }, { 0.2, 1 } } }) -- use with .2s duration

-- Animation configs
hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "md3_accel", style = "popin 60%" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "md3_decel" })
-- hl.animation({ leaf = "layers",        enabled = true, speed = 2,   bezier = "md3_decel",  style = "slide" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 3, bezier = "menu_decel", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.6, bezier = "menu_accel" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 2, bezier = "menu_decel" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 4.5, bezier = "menu_accel" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "menu_decel", style = "slide" })
-- hl.animation({ leaf = "workspaces",    enabled = true, speed = 2.5, bezier = "softAcDecel", style = "slide" })
-- hl.animation({ leaf = "workspaces",    enabled = true, speed = 7,   bezier = "menu_decel", style = "slidefade 15%" })
-- hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "md3_decel", style = "slidefadevert 15%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })
