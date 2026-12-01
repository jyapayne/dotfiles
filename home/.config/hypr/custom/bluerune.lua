-- BlueRune instead of Quickshell ii. Loaded last from ~/.config/hypr/hyprland.lua;
-- remove that `require("custom.bluerune")` line (and uncomment the `qs` line in
-- hyprland/execs.lua) to go back. Backups: ~/.config/hypr.pre-bluerune.

-- ii binds that would fire alongside BlueRune's on the same keys.
for _, key in ipairs({
    "SUPER + SUPER_L", "SUPER + SUPER_R", -- ii's Super tap falls back to fuzzel without Quickshell
    "SUPER + Tab", "SUPER + N", "SUPER + I", "SUPER + Slash",
    "CTRL + ALT + Delete", "Print",
    "SUPER + SHIFT + S", "SUPER + SHIFT + A", "SUPER + SHIFT + T",
    "SUPER + SHIFT + R", "SUPER + SHIFT + ALT + R", "SUPER + SHIFT + N",
    "XF86AudioRaiseVolume", "XF86AudioLowerVolume", "XF86AudioMute",
    "XF86MonBrightnessUp", "XF86MonBrightnessDown",
    "CTRL + SUPER + R", -- ii's "restart widgets" would start Quickshell again
    "ALT + Tab", -- custom/keybinds.lua's window cycle; BlueRune's switcher takes Alt+Tab
    "SUPER + V", "SUPER + Period", -- ii's fuzzel clipboard and emoji pickers; BlueRune's launcher has both
    "SUPER + G", -- ii's widget overlay; BlueRune's Widgets panel takes Super+G
    -- ii's panels with no BlueRune counterpart: sidebar, media controls, panel family, on-screen keyboard
    "SUPER + A", "SUPER + ALT + A", "SUPER + B", "SUPER + O", "SUPER + M",
    "CTRL + SUPER + P", "CTRL + SUPER + SHIFT + K",
    "CTRL + SUPER + SHIFT + D", -- ii's light/dark; BlueRune's below
}) do
    hl.unbind(key)
end

require("bluerune-binds")
-- Super+J is Vim's focus-down here (custom/keybinds.lua); BlueRune's bar toggle moves to
-- Ctrl+Super+Shift+J, where ii's was.
hl.unbind("SUPER + J")
hl.bind("SUPER + J", hl.dsp.focus({ direction = "d" }), { description = "Window: Focus Down" })
hl.unbind("CTRL + SUPER + SHIFT + J")
hl.bind("CTRL + SUPER + SHIFT + J", hl.dsp.exec_cmd("bluerunectl bar toggle"), { description = "Shell: Show or hide bar" })
hl.bind("CTRL + SUPER + SHIFT + D", hl.dsp.exec_cmd("bluerunectl settings get appearance.mode | grep -q 'value: *dark' && bluerunectl settings set appearance.mode light || bluerunectl settings set appearance.mode dark"), { description = "Shell: Toggle light/dark mode" })
hl.bind("CTRL + SUPER + R", hl.dsp.exec_cmd("systemctl --user restart bluerune.service"), { description = "Shell: Restart BlueRune" })
-- The file BlueRune writes; it exists once BlueRune has started.
if is_file_exists(HOME .. "/.config/hypr/bluerune.lua") then
    require("bluerune")
end

-- BlueRune's session target: what the BlueRune login entry runs beside Hyprland, here
-- started by hand since this session is the plain Hyprland one. It brings Files as the file
-- manager, Clocks' alarms and timers, and the extensions installed from the Store (each
-- package's unit is wanted by it); the shell, hypridle and the portals it also wants are
-- already running and stay as they are.
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start bluerune-session.target")
end)
