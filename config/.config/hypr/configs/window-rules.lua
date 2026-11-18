-- Window rules.

hl.window_rule({ match = { class = "(kitty)$", title = "(btop)$" }, workspace = "special:monitor silent" })
hl.window_rule({ match = { class = "^(spotify|Spotify)$" }, workspace = "special:minimized silent" })
hl.window_rule({ match = { class = "^(vesktop)$" }, workspace = "special:discord" })
hl.window_rule({ match = { title = "(WhatsApp Web)" }, workspace = "special:whatsapp" })
hl.window_rule({ match = { title = "(Open WebUI)" }, workspace = "special:ai" })
hl.window_rule({ match = { title = "(Claude)" }, workspace = "special:ai" })
hl.window_rule({ match = { title = "(ChatGPT)" }, workspace = "special:ai" })
hl.window_rule({ match = { title = "(Grok)" }, workspace = "special:ai" })
hl.window_rule({ match = { class = "(slack)" }, workspace = "special:slack" })
hl.window_rule({ match = { class = "(Code)" }, workspace = "special:generic-2" })
hl.window_rule({ match = { class = "(ticktick)" }, workspace = "5" })

-- Float
hl.window_rule({ match = { class = "^(org.kde.polkit-kde-authentication-agent-1)$" }, float = true })
hl.window_rule({ match = { class = "(xdg-desktop-portal-gtk)" }, float = true })
hl.window_rule({ match = { class = "^([Rr]ofi)$" }, float = true })

hl.window_rule({
	name = "firefox-picture-in-picture",
	match = { class = "(firefox)", title = "(Picture-in-Picture)" },

	group = "deny",
	size = { 489, 275 },
	float = true,
	pin = true,
	keep_aspect_ratio = true,
	move = { "(monitor_w*1)-window_w-10", "(monitor_h*1)-window_h-10" },
})

hl.window_rule({
	name = "suppress-maximize",
	match = { class = ".*" },

	suppress_event = "maximize", -- You'll probably like this.
})

-- Windscribe
hl.window_rule({ match = { class = "(Windscribe)" }, size = { 327, 320 }, float = true })

-- Showmethekey
hl.window_rule({
	match = { class = "(showmethekey-gtk)" },

	float = true,
	move = { 670, 800 },
	pin = true,
	border_size = 0,
	no_blur = true,
	force_rgbx = true,
	opacity = "0.9",
	decorate = false,
})

-- hl.window_rule({ match = { class = "(Voquill-gtk-pill)" }, size = { 60, 60 }, float = true, pin = true, border_size = 0, decorate = false })
-- windowrulev2 = size 580 60, class:(showmethekey-gtk),

-- Prevent Davinci Resolve from closing the popup on mouse movement / pointer leave (e.g. "Change Clip Duration")
hl.window_rule({ match = { class = "^(resolve)$", float = true }, tag = "+drpopup" })
hl.window_rule({ match = { tag = "drpopup" }, stay_focused = true })
