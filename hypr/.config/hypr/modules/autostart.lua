-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
   hl.exec_cmd("waybar")
   hl.exec_cmd("quickshell")
   hl.exec_cmd("hyprpaper")
   hl.exec_cmd("hypridle")
   hl.exec_cmd("cliphist wipe; wl-paste --type text --watch cliphist store")
   hl.exec_cmd("sleep 1; wl-paste --type image --watch cliphist store")
   hl.exec_cmd("/usr/lib/pam_kwallet_init")
   hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
end)
