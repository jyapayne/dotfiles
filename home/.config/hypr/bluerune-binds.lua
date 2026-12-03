-- BlueRune for Hyprland 0.57 or newer.
--
-- Save this file as ~/.config/hypr/bluerune-binds.lua and load it from the end of your
-- ~/.config/hypr/hyprland.lua:
--
--     require("bluerune-binds")   -- this file: binds, rules, starting the shell
--     require("bluerune")         -- the file BlueRune writes (see "BlueRune's own file" below)
--
-- Or copy what you want into your own config. Nothing here is required: every bind can be
-- changed or left out, and the Shortcuts page of Settings can change them later.
-- Don't save it as bluerune.lua: that name is BlueRune's own file.

-- Start ------------------------------------------------------------------------------------

hl.on("hyprland.start", function()
    -- Give systemd and D-Bus the session's environment, then start what the BlueRune session
    -- runs beside Hyprland, bluerune-session.target: the shell as a user service (restarted
    -- if it crashes, stopped with the session), hypridle, the portals, Files as the file
    -- manager, Clocks' alarms, and the extensions installed from the Store. What runs
    -- already, as in the BlueRune session or under uwsm, is left as it is.
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP && systemctl --user start bluerune-session.target")
    -- End them with the login, even when Hyprland can't (killed with its launcher, or the
    -- login closed under it): left running, the next BlueRune login would find a session
    -- "already active" and go back to the login screen. uwsm does this for its sessions.
    -- (`test`, not `[`: a command starting with `[` gives Hyprland rules for its window.)
    hl.exec_cmd('test -n "$XDG_SESSION_ID" && systemctl --user start "bluerune-session-bind@$XDG_SESSION_ID.service"')
    -- BlueRune's Hyprland plugins, such as bluerune-hyprland-dragfix's (a drag started over
    -- another window goes to it without the pointer moving again): each is loaded only into
    -- the Hyprland it was built for, and none is there without its package.
    hl.exec_cmd("/usr/lib/bluerune/bluerune-hypr-plugins")
end)

-- Stop them with Hyprland, so the shell isn't left trying to reach a compositor that is gone.
hl.on("hyprland.shutdown", function()
    hl.exec_cmd("systemctl --user stop bluerune-session.target bluerune.service")
end)

-- Shell ------------------------------------------------------------------------------------

hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("bluerunectl launcher toggle"), { description = "Shell: Launcher" })
hl.bind("SUPER + V", hl.dsp.exec_cmd("bluerunectl launcher clipboard"), { description = "Shell: Clipboard history" })
hl.bind("SUPER + PERIOD", hl.dsp.exec_cmd("bluerunectl launcher emoji"), { description = "Shell: Emoji" })
hl.bind("SUPER + SHIFT + PERIOD", hl.dsp.exec_cmd("bluerunectl launcher characters"), { description = "Shell: Character picker" })
hl.bind("SUPER + N", hl.dsp.exec_cmd("bluerunectl quick toggle"), { description = "Shell: Quick settings" })
hl.bind("SUPER + G", hl.dsp.exec_cmd("bluerunectl widgets toggle"), { description = "Shell: Widgets" })
hl.bind("SUPER + I", hl.dsp.exec_cmd("bluerunectl settings open"), { description = "Shell: Settings" })
hl.bind("SUPER + J", hl.dsp.exec_cmd("bluerunectl bar toggle"), { description = "Shell: Show or hide bar" })
hl.bind("SUPER + SLASH", hl.dsp.exec_cmd("bluerunectl cheatsheet toggle"), { description = "Shell: Keyboard shortcuts" })
hl.bind("CTRL + ALT + DELETE", hl.dsp.exec_cmd("bluerunectl session toggle"), { description = "Shell: Session menu" })

-- The keyboard's way into the bar and the notification popups: Tab and the arrow keys move
-- between their controls, Return selects one, and Esc (or selecting elsewhere) gives the
-- keys back.
hl.bind("CTRL + ALT + TAB", hl.dsp.exec_cmd("bluerunectl bar focus"), { description = "Shell: Focus bar" })
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd("bluerunectl notifications focus"), { description = "Shell: Focus notifications" })

-- The overview: every workspace with its windows. Start typing to find a window.
hl.bind("SUPER + TAB", hl.dsp.exec_cmd("bluerunectl overview toggle"), { description = "Shell: Overview" })

-- The window switcher: hold Alt and press Tab to go through the windows, most recently used
-- first; Shift goes back. Hyprland has no event for a modifier let go, so the release of
-- Alt is bound too: it chooses the window. `non_consuming` and `transparent` leave the
-- release to apps and to every other bind.
hl.bind("ALT + TAB", hl.dsp.exec_cmd("bluerunectl switcher next"), { description = "Shell: Next window" })
hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd("bluerunectl switcher prev"), { description = "Shell: Previous window" })
for _, key in ipairs({ "ALT_L", "ALT_R" }) do
    hl.bind(key, hl.dsp.exec_cmd("bluerunectl switcher done"), { ignore_mods = true, transparent = true, non_consuming = true, release = true })
end

-- The region selector: freeze the screen and drag, select a window, or draw around something.
-- A second record (or `bluerunectl region stop`, or the bar's record button) stops recording.
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("bluerunectl region screenshot"), { description = "Shell: Screenshot a region" })
hl.bind("Print", hl.dsp.exec_cmd("bluerunectl region screenshot"), { description = "Shell: Screenshot a region" })
hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd("bluerunectl region edit"), { description = "Shell: Screenshot a region and edit it" })
hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("bluerunectl region ocr"), { description = "Shell: Copy text from a region" })
hl.bind("SUPER + SHIFT + A", hl.dsp.exec_cmd("bluerunectl region search"), { description = "Shell: Search with a region (when turned on)" })
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd("bluerunectl region record"), { description = "Shell: Record a region" })
hl.bind("SUPER + SHIFT + ALT + R", hl.dsp.exec_cmd("bluerunectl region record-sound"), { description = "Shell: Record a region with sound" })

-- Volume and brightness keys, shown on screen as they change. `locked` keeps them working on
-- the lock screen; `repeating` repeats while held.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("bluerunectl volume up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("bluerunectl volume down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("bluerunectl volume mute"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("bluerunectl brightness up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("bluerunectl brightness down"), { locked = true, repeating = true })

-- Tell the shell while Super is held, so the bar can show workspace numbers. `transparent`
-- leaves every other Super bind working. The release is `locked` and `dont_inhibit` so it
-- still reaches the shell when Super comes up over the lock screen or over a window that
-- takes the keyboard's shortcuts (a VM, a remote desktop); otherwise the numbers stay up.
for _, key in ipairs({ "SUPER_L", "SUPER_R" }) do
    hl.bind(key, hl.dsp.exec_cmd("bluerunectl super down"), { ignore_mods = true, transparent = true })
    hl.bind(key, hl.dsp.exec_cmd("bluerunectl super up"), { ignore_mods = true, transparent = true, release = true, locked = true, dont_inhibit = true })
end
-- Hyprland skips a release bind when another key was pressed while it was held, so after a
-- quick Super+D the release above never fires. Every key event still reaches this handler:
-- Super's release (keycodes 133 and 134, Super_L and Super_R) always tells the shell.
hl.on("input.keyboard.key", function(keycode, _, state)
    if state == 0 and (keycode == 133 or keycode == 134) then
        hl.dispatch(hl.dsp.exec_cmd("bluerunectl super up"))
    end
end)

-- Surfaces ---------------------------------------------------------------------------------

-- BlueRune animates its own surfaces; without this Hyprland would animate them a second time.
hl.layer_rule({ match = { namespace = "bluerune-.*" }, no_anim = true })

-- BlueRune's apps ---------------------------------------------------------------------------

-- The calculator key opens BlueRune's calculator, which floats at a calculator's size.
hl.bind("XF86Calculator", hl.dsp.exec_cmd("bluerune-calc"), { description = "App: Calculator" })
hl.window_rule({ match = { class = "^(bluerune-calc)$" }, float = true })
hl.window_rule({ match = { class = "^(bluerune-calc)$" }, size = { 420, 640 } })
hl.window_rule({ match = { class = "^(bluerune-calc)$" }, center = true })

-- Window motion ----------------------------------------------------------------------------

-- Optional: windows and workspaces move with the same feel as the shell's own surfaces,
-- a quick ease-out of about a quarter of a second in and a little less out (`presence` fits
-- the shell's critically damped spring). The Animations page of Settings can change these
-- later. Leave this section out to keep your own animations.
hl.curve("presence", { type = "bezier", points = { { 0.3, 0.3 }, { 0.22, 1 } } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.4, bezier = "presence", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.6, bezier = "presence", style = "popin 90%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.4, bezier = "presence" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.6, bezier = "presence" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.4, bezier = "presence", style = "slide" })

-- BlueRune's own file ----------------------------------------------------------------------
--
-- What you change in Settings that is Hyprland's to do (gaps, borders, input, displays,
-- shortcuts, window rules, animations) BlueRune keeps in ~/.config/hypr/bluerune.lua and
-- rewrites whole on each change. Load it last, after your own settings, with
-- `require("bluerune")` as shown at the top: then a value your config sets after it wins,
-- and Settings shows it as overridden by your Hyprland config. Without that line the
-- changes still apply, but only while BlueRune runs. `bluerunectl hypr status` shows the
-- file, whether Hyprland loads it, and the exact line to add.
--
-- Window borders follow the accent: Appearance › Colors › Match window borders to accent
-- (on by default) keeps the focused window's border in the accent and the others in a
-- quiet gray, light or dark with the shell, in the same file. To use your own border
-- colors, turn it off, or set `general.col.active_border` after `require("bluerune")`.
