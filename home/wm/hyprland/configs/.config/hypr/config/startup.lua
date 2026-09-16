-- .▄▄ · ▄▄▄▄▄ ▄▄▄· ▄▄▄  ▄▄▄▄▄▄• ▄▌ ▄▄▄·
-- ▐█ ▀. •██  ▐█ ▀█ ▀▄ █·•██  █▪██▌▐█ ▄█
-- ▄▀▀▀█▄ ▐█.▪▄█▀▀█ ▐▀▀▄  ▐█.▪█▌▐█▌ ██▀·
-- ▐█▄▪▐█ ▐█▌·▐█ ▪▐▌▐█•█▌ ▐█▌·▐█▄█▌▐█▪·•
--  ▀▀▀▀  ▀▀▀  ▀  ▀ .▀  ▀ ▀▀▀  ▀▀▀ .▀
--
-- https://wiki.hypr.land/Configuring/Basics/Autostart/

local startup = {
	"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE",
	"quickshell",
	"wl-clip-persist --clipboard regular",
	"wl-paste --type text --watch cliphist -max-items=35 store",
	"wl-paste --type image --watch cliphist -max-items=10 store",
	"~/.local/bin/at_startup",
  "systemctl --user start hyprpolkitagent",
	"hypridle",
	"sleep 3 && exec cardwire-gui",
}

hl.on("hyprland.start", function()
	for i = 1, #startup do
		hl.exec_cmd(startup[i])
	end
end)
