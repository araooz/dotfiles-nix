-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
local window_rule = hl.window_rule

-- browser y whatsapp
window_rule({
	name = "browser",
	match = { class = "zen" },
	rounding = 20,
})
window_rule({
	name = "whatsapp",
	match = { class = "zen-whatsapp" },
	workspace = "20",
	rounding = 20,
})
-- steam, spotify, discord
window_rule({ match = { class = "steam" }, workspace = "10" })
window_rule({ match = { class = "discord" }, workspace = "18" })
window_rule({
	name = "spotify",
	match = { class = "spotify" },
	pseudo = true,
	size = { 1750, 1000 },
	rounding = 20,
	workspace = "17",
})
-- multimetida
window_rule({
	name = "imagenes",
	match = { class = "imv" },
	float = true,
	center = true,
	size = { 1600, 900 },
})
window_rule({
	name = "videos",
	match = { class = "mpv" },
	float = true,
	center = true,
	size = { 1600, 900 },
})

-- varios
window_rule({
	name = "gtk",
	match = { class = "xdg-desktop-portal-gtk" },
	float = true,
	move = { 80, 69 },
	size = { 550, 390 },
	animation = "popin",
})
window_rule({
	name = "kitty volador",
	match = { class = "kitty-flotante" },
	float = true,
	move = { 15, 700 },
	size = { 600, 375 },
	animation = "popin",
})
window_rule({
	name = "yazi volador",
	match = { class = "yazi-flotante" },
	float = true,
	move = { 15, 700 },
	size = { 600, 375 },
	animation = "popin",
})
window_rule({
	name = "fileManager",
	match = { class = "thunar" },
	workspace = "19",
	float = false,
	pseudo = true,
	center = true,
	size = { 1000, 800 },
	rounding = 20,
})
window_rule({
	name = "abrir en antigravity",
	match = {
		class = "antigravity-ide",
		title = "Open File",
	},
	float = true,
	move = { 9, 55 },
	size = { 700, 500 },
	animation = "popin",
})
window_rule({
	name = "popups de zoom",
	match = {
		class = "zoom",
		title = "negative:^Reunión$",
	},
	float = true,
	no_anim = true,
	no_shadow = true,
	decorate = false,
})
