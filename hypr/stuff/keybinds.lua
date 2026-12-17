-- See https://wiki.hypr.land/Configuring/Basics/Binds/
local bind = hl.bind
local gesture = hl.gesture

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

----------------------------------------- Navegacion basica  ------------------------------------------
bind("ALT + TAB", hl.dsp.focus({ workspace = "e+1" }), { repeating = true })
bind("ALT + SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }), { repeating = true })

bind(mainMod .. " + Q", hl.dsp.exec_cmd("kitty"))
bind(mainMod .. " + C", hl.dsp.window.close())
bind(mainMod .. " + M", hl.dsp.exit())
bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
bind(mainMod .. " + P", hl.dsp.window.pseudo()) -- dwindle
bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("/home/falo/.config/rofi/launchers/type-1/launcher.sh"))

-------------------------------------------------- WAYBAR -----------------------------------------------
bind(mainMod .. " + XF86Launch2", hl.dsp.exec_cmd("pkill waybar && waybar&"))
bind(mainMod .. " + SHIFT + XF86Launch2", hl.dsp.exec_cmd("waybar&"))
bind(mainMod .. " + ALT + XF86Launch2", hl.dsp.exec_cmd("pkill waybar"))

----------------------------------------------- Windows -------------------------------------------------
bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))
bind(mainMod .. " + h", hl.dsp.focus({ direction = "right" }))
bind(mainMod .. " + j", hl.dsp.focus({ direction = "up" }))
bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("music"))
bind(mainMod .. " +  ALT +  S", hl.dsp.window.move({ workspace = "special:music" }))
bind(mainMod .. " + D", hl.dsp.workspace.toggle_special("discord"))
bind(mainMod .. " + SHIFT + D", hl.dsp.window.move({ workspace = "special:discord" }))
bind(mainMod .. " + E", hl.dsp.focus({ workspace = 19 }))
bind(mainMod .. " + SHIFT + E", hl.dsp.window.move({ workspace = 19 }))
bind(mainMod .. " + W", hl.dsp.workspace.toggle_special("whatsapp"))
bind(mainMod .. " + SHIFT + W", hl.dsp.window.move({ workspace = "special:whatsapp" }))
-- Example special workspace (scratchpad)
bind(mainMod .. "+ F1", hl.dsp.workspace.toggle_special("magic"))
bind(mainMod .. " + SHIFT + F1", hl.dsp.window.move({ workspace = "special:magic" }))
---------------------------------------------- TRACKPAD ----------------------------------------------------
-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/
gesture({
	fingers = 3,
	direction = "up",
	action = function()
		hl.exec_cmd("swayosd-client --playerctl play-pause")
	end,
})
gesture({
	fingers = 3,
	direction = "down",
	action = function()
		hl.exec_cmd("pidof hyprlock || hyprlock")
	end,
})
gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
gesture({
	fingers = 4,
	direction = "up",
	action = function()
		hl.exec_cmd("swayosd-client --output-volume 100")
	end,
})
gesture({
	fingers = 4,
	direction = "down",
	action = function()
		hl.exec_cmd("swayosd-client --output-volume -100")
	end,
})
gesture({
	fingers = 4,
	direction = "left",
	action = function()
		hl.exec_cmd("swayosd-client --playerctl previous")
	end,
})
gesture({
	fingers = 4,
	direction = "right",
	action = function()
		hl.exec_cmd("swayosd-client --playerctl next")
	end,
})

---------------------------------------------- MOUSE ----------------------------------------------------
bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
-- botones laterales del mouse
bind("mouse:276", hl.dsp.focus({ workspace = "e+1" }))
bind("mouse:275", hl.dsp.focus({ workspace = "e-1" }))
bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

----------------------------------------------- SWAYOSD -----------------------------------------------
bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness raise"), { locked = true, repeating = true })
bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"), { locked = true, repeating = true })
-- Volumen
bind("F7", hl.dsp.exec_cmd("swayosd-client --output-volume raise"), { locked = true, repeating = true })
bind("F6", hl.dsp.exec_cmd("swayosd-client --output-volume lower"), { locked = true, repeating = true })
bind(
	"XF86AudioMute ",
	hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),
	{ locked = true, repeating = true }
)
bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume raise"),
	{ locked = true, repeating = true }
)
bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume lower"),
	{ locked = true, repeating = true }
)
-- Multimedia
bind("F10", hl.dsp.exec_cmd("swayosd-client --playerctl next"), { locked = true })
bind("F9", hl.dsp.exec_cmd("swayosd-client --playerctl play-pause"), { locked = true })
bind("XF86AudioPrev", hl.dsp.exec_cmd("swayosd-client --playerctl prev"), { locked = true })
bind("XF86AudioPlay", hl.dsp.exec_cmd("swayosd-client --playerctl play-pause"), { locked = true })
bind("XF86AudioNext", hl.dsp.exec_cmd("swayosd-client --playerctl next"), { locked = true })

----------------------------------------- VARIOS -----------------------------------------------------
-- cap de pantalla
bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
bind("PRINT", hl.dsp.exec_cmd('grim -g "$(slurp)" ~/images/capturas/$(date +%Y-%m-%d_%H-%M-%S).png'))
-- admin de tareas
bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("kitty -e btop"))
-- bloqueo de pantalla
bind(mainMod .. " + L", hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))
-- menu de apagado
bind("F1", hl.dsp.exec_cmd("/home/falo/.config/rofi/powermenu/type-2/powermenu.sh"))
-- bluetooth
bind(mainMod .. " + B", hl.dsp.exec_cmd("qs ipc call panel toggleBluetooth"))
-- nmtui bindeado y flotante
bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd('kitty --class "kitty-flotante"'))
-- panel lateral: wifi + notificaciones (quickshell)
bind(mainMod .. " + A", hl.dsp.exec_cmd("qs ipc call panel toggle"))

-- Atajo de teclado para abrir el historial del portapapeles
bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("/home/falo/.config/rofi/clipboard/clipboard.sh"))

bind(" XF86Launch2 ", hl.dsp.exec_cmd("ytm-rs"))
bind(" XF86Launch2 ", hl.dsp.workspace.toggle_special("music"))
bind(" XF86Calculator ", hl.dsp.exec_cmd('kitty --class "yazi-flotante" -e yazi '))

-----------------------------------------------------------------------------------------------------

---
