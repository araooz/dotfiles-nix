-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
local window_rule = hl.window_rule

-- browser
window_rule({
	name = "browser",
	match = { class = "zen" },
})
-- workspace special
window_rule({
	match = { class = "zapfast" },
	workspace = "special:whatsapp",
	pseudo = true,
	size = { 1100, 1000 },
})
window_rule({
	match = { class = "rustcord" },
	workspace = "special:discord",
	pseudo = true,
	size = { 1750, 1000 },
})
window_rule({
	match = { class = "ytm-rs" },
	workspace = "special:music",
	pseudo = true,
	size = { 1500, 900 },
})

window_rule({
	name = "multimedia",
	match = { class = "^(imv|mpv)$" },
	float = true,
	center = true,
	size = { 1600, 900 },
})
-- varios
window_rule({ match = { class = "^(steam|Hollow Knight Silksong)$" }, workspace = "10" })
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
	match = { class = "^(kitty-flotante|yazi-flotante)$" },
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
