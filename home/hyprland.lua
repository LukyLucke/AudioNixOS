-- Hyprland 0.57 Lua configuration for uniarm

-- Monitors: laptop panel (eDP-1) and external Xiaomi ultrawide (DP-1, 3440x1440 @ 180 Hz)
hl.monitor({
  output = "eDP-1",
  -- "preferred" = the screen's own default resolution and refresh rate
  mode = "preferred",
  -- "auto" = Hyprland places this screen next to the others for you
  position = "auto",
  -- scale 1.5 = everything is drawn 1.5x bigger (sharp HiDPI laptop screen)
  scale = 1.5,
})

hl.monitor({
  output = "DP-1",
  -- Resolution @ refresh rate in Hz
  mode = "3440x1440@180",
  -- Where the screen sits in the layout (x y in pixels); "auto" puts it next to the others
  position = "0x0",
  scale = 1,
})

-- Environment variables given to every app started by Hyprland: cursor theme and size, Qt theme tool
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "32")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")

-- Main settings block: look, cursor, mouse and keyboard behaviour
hl.config({
  general = {
    -- gaps_in = space between windows; gaps_out = space to the screen edges (top, right, bottom, left)
    -- The bigger bottom gap leaves room for the dock/panel
    gaps_in = 5,
    gaps_out = { top = 10, right = 10, bottom = 50, left = 10 },
    -- Window border thickness in pixels
    border_size = 2,
    col = {
      -- Border colours as RGBA hex (last two digits = transparency): bright for the focused window, grey for the rest
      active_border = "rgba(33ccffee)",
      inactive_border = "rgba(595959aa)",
    },
    -- dwindle: each new window splits the free space in half
    layout = "dwindle",
    -- Drag a window border with the mouse to resize it
    resize_on_border = true,
  },

  decoration = {
    -- How much the background darkens while a special (pop-up) workspace is open; 0 = no dimming
    dim_special = 0,
    -- Window corner roundness in pixels
    rounding = 10,
    -- Window opacity: 1.0 = solid, lower = see-through (active = focused window, inactive = the others)
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    -- true would slightly darken windows that are not focused
    dim_inactive = false,
    -- Frosted-glass blur behind transparent windows
    blur = {
      enabled = true,
      -- Blur strength: size = blur radius in pixels, passes = how many times it is applied (more = smoother but heavier on the GPU)
      size = 3,
      passes = 1,
      -- Makes the colours seen through the blur a bit more vivid
      vibrancy = 0.1696,
    },
  },

  cursor = {
    -- Draw the cursor in software; avoids an invisible or flickering cursor on some GPUs
    no_hardware_cursors = true,
  },

  misc = {
    -- false = a window asking for attention does not steal focus
    focus_on_activate = false,
    -- Variable refresh rate (VRR): the screen follows the game/app frame rate
    vrr = 1,
  },

  input = {
    -- Two keyboard layouts: English and Russian (Ctrl+Space switches, see binds below)
    kb_layout = "us,ru",
    -- Keyboard focus follows the mouse pointer
    follow_mouse = 1,
    -- false = floating windows on a special workspace still block focusing regular windows underneath
    special_fallthrough = false,
    touchpad = {
      -- Two-finger scroll moves the content like on a phone
      natural_scroll = true,
      -- Tapping the touchpad does not click; you have to press it
      tap_to_click = false,
    },
    -- Pointer speed from -1.0 (slowest) to 1.0 (fastest); 0 = default
    sensitivity = 0,
  },
})

-- Animation curves
-- A curve controls how a movement speeds up and slows down; the names below (wind, winIn, ...) are used by the animations further down
hl.curve("wind", {
  type = "bezier",
  points = { { 0.05, 0.9 }, { 0.1, 1.05 } },
})

hl.curve("winIn", {
  type = "bezier",
  points = { { 0.1, 1.1 }, { 0.1, 1.1 } },
})

hl.curve("winOut", {
  type = "bezier",
  points = { { 0.3, -0.3 }, { 0, 1 } },
})

hl.curve("liner", {
  type = "bezier",
  points = { { 1, 1 }, { 1, 1 } },
})

-- Animations
-- speed = duration in 0.1 s units (higher = slower); bezier = curve defined above; style = how it moves
hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "wind", style = "slide" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "winIn", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 6, bezier = "winOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 6, bezier = "wind", style = "slide" })
-- Border colour changes: speed 1 = almost instant
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "liner" })
-- "default" is Hyprland's built-in curve
hl.animation({ leaf = "fade", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "wind" })
-- Special (hidden pop-up) workspaces slide in and fade
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "wind", style = "slidefade 100%" })

-- Firefox / Floorp Picture-in-Picture:
-- floating, pinned, movable, initially anchored bottom-right
hl.window_rule({
  name = "browser-picture-in-picture",
  match = {
    class = "^(firefox|floorp|Floorp)$",
    title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$",
  },
  float = true,
  pin = true,
  -- Keep the video proportions when the popup is resized
  keep_aspect_ratio = true,
  -- A quarter of the monitor width and height (monitor_w / monitor_h are computed per monitor)
  size = "(monitor_w/4) (monitor_h/4)",
  -- Bottom-right corner with a 12 px margin
  move = { "(monitor_w-window_w-12)", "(monitor_h-window_h-12)" },
})

-- Stack multiple Picture-in-Picture popups upward from the bottom-right corner.
local pip_class = "^(firefox|floorp|Floorp)$"
local pip_title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$"
-- Gap in pixels between stacked popups (the code below currently uses the number 12 directly)
local pip_gap = 12

-- True if the window is a Firefox/Floorp Picture-in-Picture popup
local function is_picture_in_picture(win)
  if not win or not win.class or not win.title then
    return false
  end

  local class = win.class:lower()
  local title = win.title:lower()

  return (class == "firefox" or class == "floorp")
    and title == "picture-in-picture"
end

-- Puts all Picture-in-Picture popups one above another in the bottom-right corner
function stack_picture_in_pictures()
  local active = hl.get_active_monitor()
  if not active then
    return
  end

  local popups = {}

  -- Look through the floating windows for Picture-in-Picture popups
  for _, win in ipairs(hl.get_windows({ floating = true })) do
    if is_picture_in_picture(win)
      and win.monitor
      and win.monitor.name == active.name
      and win.size
      and win.size.y > 0 then
      table.insert(popups, win)
    end
  end



  if #popups == 0 then
    return
  end

  -- Order the popups from top to bottom by their vertical position
  table.sort(popups, function(a, b)
    return a.at.y < b.at.y
  end)

  -- Start at the bottom edge of the screen (12 px margin) and place the popups upward from there
  local bottom_y = active.height - 12

  for index = #popups, 1, -1 do
    local win = popups[index]
    local popup_width = win.size.x
    local popup_height = win.size.y

    bottom_y = bottom_y - popup_height


    -- Move this popup to the bottom-right corner, above the previous one
    hl.dispatch(hl.dsp.window.move({
      x = active.width - popup_width - 12,
      y = bottom_y,
      window = "address:" .. win.address,
    }))

    bottom_y = bottom_y - pip_gap
  end
end

-- Automatically restack Picture-in-Picture popups when their count changes.
-- Remembers how many popups there were last time, so we only re-stack when the number changes
local last_pip_count = -1

-- Counts the Picture-in-Picture popups that are open right now
local function count_picture_in_pictures()
  local count = 0

  -- Look through the floating windows for Picture-in-Picture popups
  for _, win in ipairs(hl.get_windows({ floating = true })) do
    if is_picture_in_picture(win) then
      count = count + 1
    end
  end

  return count
end

-- Re-stacks the popups only when their count changed and there are two or more
local function watch_picture_in_pictures()
  local count = count_picture_in_pictures()

  if count ~= last_pip_count then
    last_pip_count = count

    if count > 1 then
      stack_picture_in_pictures()
    end
  end
end

-- Every 500 ms, check whether the number of popups changed and re-stack them
hl.timer(function()
  watch_picture_in_pictures()
end, {
  timeout = 500,
  type = "repeat",
})

-- Launcher, lock, logout
-- Ctrl+Space switches the keyboard layout (English/Russian)
hl.bind("CTRL + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout current next"))
-- Disabled: Super+L would lock the screen with hyprlock
-- hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock"))
-- Super+Esc opens the logout menu
hl.bind("SUPER + Escape", hl.dsp.exec_cmd("wlogout"))

-- Screenshots
-- Super+PrintScreen: select an area and copy the picture to the clipboard; Shift+PrintScreen copies the whole screen
hl.bind("SUPER + Print", hl.dsp.exec_cmd([[sh -c 'grim -g "$(slurp)" - | wl-copy']]))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim - | wl-copy"))

-- Audio and brightness
-- Media keys. repeat = holding the key keeps repeating. wpctl controls PipeWire volume, brightnessctl the screen brightness
-- Volume up/down in 5% steps (-l 1.0 stops the volume at 100%)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), { ["repeat"] = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { ["repeat"] = true })
-- Mute / unmute the speakers and the microphone (toggle)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
-- Screen brightness up/down in 5% steps
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -q s +5%"), { ["repeat"] = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -q s 5%-"), { ["repeat"] = true })

-- Move floating windows with ALT + Left Mouse Button
-- mouse:272 is the left mouse button: hold Alt and drag to move a window
hl.bind("ALT + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- Window management
-- Start the hyprshell visual window switcher daemon
hl.on("hyprland.start", function()
  -- Copy-on-select: whatever you highlight is also put in the normal clipboard,
  -- so Ctrl+V pastes it. The empty-check stops a plain click (which clears
  -- the selection) from wiping your clipboard.
  hl.exec_cmd([[wl-paste -p --watch sh -c 't=$(mktemp); cat >"$t"; [ -s "$t" ] && wl-copy <"$t"; rm -f "$t"']])
  hl.exec_cmd("hyprshell run")
end)

-- Close the window with Super+X or Ctrl+Q. Super+Shift+Q quits Hyprland (logs you out)
hl.bind("SUPER + X", hl.dsp.window.close())
hl.bind("CTRL + Q", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd("hyprctl dispatch exit"))

-- Super+F = fullscreen, Super+Shift+V = toggle floating
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + SHIFT + V", hl.dsp.window.float({ action = "toggle" }))

-- Super+arrows move the window inside the tiling layout
hl.bind("SUPER + LEFT", hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + RIGHT", hl.dsp.window.move({ direction = "right" }))
hl.bind("SUPER + UP", hl.dsp.window.move({ direction = "up" }))
hl.bind("SUPER + DOWN", hl.dsp.window.move({ direction = "down" }))

-- Alt+arrows move keyboard focus; Alt+Tab cycles through windows and raises the chosen one
hl.bind("ALT + LEFT", hl.dsp.focus({ direction = "left" }))
hl.bind("ALT + RIGHT", hl.dsp.focus({ direction = "right" }))
hl.bind("ALT + UP", hl.dsp.focus({ direction = "up" }))
hl.bind("ALT + DOWN", hl.dsp.focus({ direction = "down" }))
-- Alt+Tab = next window, Alt+Shift+Tab = previous; cycle_next moves focus, alter_zorder "top" raises that window above the others
hl.bind("ALT + Tab", function()
  hl.dispatch(hl.dsp.window.cycle_next())
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)
hl.bind("ALT + SHIFT + Tab", function()
  hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- Super+Ctrl+arrows resize the window in 40 px steps
hl.bind("SUPER + CTRL + LEFT", hl.dsp.window.resize({ x = -40, y = 0 }), { ["repeat"] = true })
hl.bind("SUPER + CTRL + RIGHT", hl.dsp.window.resize({ x = 40, y = 0 }), { ["repeat"] = true })
hl.bind("SUPER + CTRL + UP", hl.dsp.window.resize({ x = 0, y = -40 }), { ["repeat"] = true })
hl.bind("SUPER + CTRL + DOWN", hl.dsp.window.resize({ x = 0, y = 40 }), { ["repeat"] = true })

-- Workspaces
-- Ctrl+1..9 switch to that workspace; Ctrl+Shift+1..9 send the window there
for i = 1, 9 do
  hl.bind("CTRL + " .. i, hl.dsp.focus({ workspace = tostring(i) }))
  hl.bind("CTRL + SHIFT + " .. i, hl.dsp.window.move({ workspace = tostring(i) }))
end

-- Ctrl+0 opens workspace 10 through the workspace10-kate script
hl.bind("CTRL + 0", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/workspace10-kate"))
hl.bind("CTRL + SHIFT + 0", hl.dsp.window.move({ workspace = "10" }))

-- Persistent workspaces 1-10
-- persistent = true keeps the workspace in the list even when it has no windows
hl.workspace_rule({ workspace = "1", persistent = true })
hl.workspace_rule({ workspace = "2", persistent = true })
hl.workspace_rule({ workspace = "3", persistent = true })
hl.workspace_rule({ workspace = "4", persistent = true })
hl.workspace_rule({ workspace = "5", persistent = true })
hl.workspace_rule({ workspace = "6", persistent = true })
hl.workspace_rule({ workspace = "7", persistent = true })
hl.workspace_rule({ workspace = "8", persistent = true })
hl.workspace_rule({ workspace = "9", persistent = true })
hl.workspace_rule({ workspace = "10", persistent = true })
hl.window_rule({
  -- Kate always opens on workspace 10, "silent" = without stealing focus
  name = "kate-ws10",
  match = { class = "^(org\\.kde\\.kate)$" },
  workspace = "10 silent",
})

-- Minimized workspace
  -- Super+Shift+H shows / hides the "minimized" special workspace (where minimized windows are parked)
  hl.bind("SUPER + SHIFT + H", hl.dsp.workspace.toggle_special("minimized"))

  -- Thunar dropdown: left side, full height, 35% width, above all windows
  hl.bind("CTRL + E", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/thunar-toggle"))

  hl.window_rule({
    -- Thunar is a floating pop-up in its own hidden special workspace, sized and placed below
    name = "thunar-dropdown",
    match = { class = "^(thunar|Thunar)$" },
                 float = true,
                 workspace = "special:thunar silent",
                 -- Width = 35% of the monitor, height = about 96% (almost full height)
                 size = "(monitor_w*0.35) (monitor_h*0.9583)",
                 -- Position: left edge, with a small gap at the top
                 move = "0 (monitor_h*0.0083)",
  })

  hl.workspace_rule({
    workspace = "special:thunar",
    -- Slide + fade animation for this workspace; the sign and size of the percentage set the slide direction and distance
    animation = "slidefade -100%",
  })




  hl.window_rule({
    -- Mission Center (task manager) uses the same left-side dropdown layout as Thunar
    name = "taskmgr-dropdown",
    match = { class = "^(io\\.missioncenter\\.MissionCenter)$" },
    float = true,
    workspace = "special:taskmgr silent",
    -- Width = 35% of the monitor, height = about 96% (almost full height)
    size = "(monitor_w*0.35) (monitor_h*0.9583)",
    -- Position: left edge, with a small gap at the top
    move = "0 (monitor_h*0.0083)",
  })

  hl.workspace_rule({
    workspace = "special:taskmgr",
    -- Slide + fade animation for this workspace; the sign and size of the percentage set the slide direction and distance
    animation = "slidefade -100%",
  })

  -- qBittorrent: bottom slide-up dropdown
  hl.bind("CTRL + U", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/qbittorrent-toggle"))

  hl.window_rule({
    -- qBittorrent: floating, centred, 70% of the screen, kept in its own special workspace
    name = "qbittorrent-dropdown",
    match = { class = "^(org\\.qbittorrent\\.qBittorrent)$" },
    float = true,
    pin = false,
    workspace = "special:qbittorrent silent",
    -- 70% of the monitor width and height
    size = "(monitor_w*0.7) (monitor_h*0.7)",
    -- Centre of the screen
    move = { "((monitor_w-window_w)/2)", "((monitor_h-window_h)/2)" },
    -- Ignore the app's request to take focus when it opens
    suppress_event = "activate activatefocus",
})

  hl.workspace_rule({
    workspace = "special:qbittorrent",
    -- Slide up from the bottom with a fade (vertical slide)
    animation = "slidefadevert 100%",
  })

  -- MAX: right-side pop-out
  hl.window_rule({
    -- MAX: floating pop-out on the right side, kept in its own special workspace
    name = "max-popout",
    match = { class = "^(max)$" },
    float = true,
    pin = false,
    workspace = "special:max silent",
    -- Width = 35% of the monitor, height = about 96% (almost full height)
    size = "(monitor_w*0.35) (monitor_h*0.9583)",
    -- Position: right edge, small gap at the top
    move = { "(monitor_w-window_w)", "(monitor_h*0.0083)" },
  })

  -- Audio applications open on workspace 5
  hl.window_rule({
    name = "audio-apps-workspace-5",
    match = {
      class = "^(renoise|Renoise|ardour|Ardour|carla|Carla|qjackctl|QjackCtl|audacity|Audacity|strawberry|Strawberry|pavucontrol|Pavucontrol|pulsemixer|PulseMixer)$",
    },
    -- "silent" = move the window there without switching to workspace 5
    workspace = "5 silent",
  })

  -- Float plugin, VST, and editor windows
  hl.window_rule({
    name = "audio-plugin-windows-float",
    match = {
      -- (?i) = ignore upper/lower case; any window whose title contains one of these words floats
      title = "(?i)(vst|vst3|plugin|plug-in|editor|synth|sampler|effect|fx|zyn|carla|patchbay|matrix|mixer|settings|preferences|properties|instrument|browser)",
    },
    float = true,
  })

  -- DMS Spotlight: quick Left Ctrl tap sends Ctrl+F24 through keyd
  hl.bind("F24", hl.dsp.exec_cmd([[sh -c 'f=$XDG_RUNTIME_DIR/cmd-tap; n=$(date +%s%N); p=$(cat $f 2>/dev/null || echo 0); if [ $((n-p)) -lt 400000000 ]; then echo 0 > $f; dms ipc call spotlight toggle; else echo $n > $f; fi']]))
  -- Right Cmd tap (keyd sends F23) toggles the dock
  hl.bind("XF86TouchpadOff", hl.dsp.exec_cmd("dms ipc call dock toggle"))

  -- Mission Center
  -- Task manager dropdown: left side, same geometry as Thunar
  hl.bind("CTRL + SHIFT + Escape", function()
    hl.exec_cmd([[sh -c 'hyprctl clients | grep -qi "class: io.missioncenter" || missioncenter']])
    hl.dispatch(hl.dsp.workspace.toggle_special("taskmgr"))
  end)
  -- Dropdown terminal (DMS plugin, tabs)
  hl.bind("ALT + grave", hl.dsp.exec_cmd("dms ipc call plugins toggle dropdownTerminal"))

  -- Telegram: slide in from the right, always on top
  -- Disabled for now: no shortcut toggles Telegram (it still starts hidden at login)
  -- hl.bind("CTRL + T", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/telegram-toggle"))
  -- hl.bind("ALT + T", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/telegram-toggle"))

  hl.window_rule({
  name = "telegram-dropdown",
  match = { class = "^(org\\.telegram\\.desktop)$" },
  float = true,
  pin = false,
  workspace = "special:telegram silent",
  -- Width = 35% of the monitor, height = about 96% (almost full height)
  size = "(monitor_w*0.35) (monitor_h*0.9583)",
  -- Position: right edge, small gap at the top
  move = { "(monitor_w-window_w)", "(monitor_h*0.0083)" },
})

  hl.workspace_rule({
    workspace = "special:telegram",
    -- Slide + fade in from the right
    animation = "slidefade 100%",
  })

  -- Wofi launcher: Tab + `
  hl.bind("TAB + GRAVE", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/wofi-toggle"))
  -- The ` key alone toggles the terminal
  hl.bind("GRAVE", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/terminal-toggle"))
  -- Wofi power menu: Super + P
  hl.bind("SUPER + P", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/wofi-power-menu"))

  -- Mouse bindings temporarily disabled pending Lua mouse-dispatcher syntax
  -- hl.bind("SUPER + mouse:272", hl.dsp.window.move())
  -- hl.bind("SUPER + mouse:273", hl.dsp.window.resize())

  -- Autostart
  hl.on("hyprland.start", function()
  -- Share the Wayland session variables with D-Bus and systemd so apps they start can find the display
  hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
  hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
  -- Background helpers: idle manager (screen off / lock), network and bluetooth tray icons
  hl.exec_cmd("hypridle")
  hl.exec_cmd("nm-applet")
  hl.exec_cmd("blueman-applet")
  -- Start the systemd user services that wait for the graphical session
  hl.exec_cmd("systemctl --user start hyprland-session.target")
  -- Start the Cool Retro Term desktop background (script: home/start-hyprwinwrap.sh)
  hl.exec_cmd("bash /home/uniarm/.config/hypr/start-hyprwinwrap.sh")
  -- Run the helper script that starts Kate (home/start-kate.sh)
  hl.exec_cmd("bash /home/uniarm/.config/hypr/start-kate.sh")
  -- After 3 seconds, restore the windows saved from the previous session
  hl.exec_cmd("sh -c 'sleep 3; $HOME/.local/bin/hypr-session-restore'")
  -- Run in the background and keep saving your open windows for the restore step above
  hl.exec_cmd("sh -c '$HOME/.local/bin/hypr-session-loop >/dev/null 2>&1 &'")
  end)

  -- Icon theme used by the Quickshell (DMS) interface
  hl.env("QS_ICON_THEME", "Adwaita")

-- DMS Include Configs


-- Loads the extra file home/dms/cursor.lua
require("dms.cursor")

-- Show desktop toggle: SUPER+D focuses the background terminal, again restores previous window
-- Remembers which window was focused before the desktop was shown
local sd_prev = nil
hl.bind("SUPER + D", function()
  local w = hl.get_active_window()
  if w ~= nil and w.class == "cool-retro-term." then
    hl.plugin.hyprwinwrap.focus("cool-retro-term.")
    if sd_prev ~= nil then
      hl.dispatch(hl.dsp.focus({ window = "address:" .. sd_prev }))
    end
    sd_prev = nil
  else
    sd_prev = (w ~= nil) and w.address or nil
    hl.plugin.hyprwinwrap.focus("cool-retro-term.")
  end
end)

-- hyprwinwrap: Cool Retro Term as desktop background

if hl.plugin.hyprwinwrap ~= nil then
  -- Turns a normal window into the desktop background: class = which window, size_x / size_y = percent of the screen it covers
  hl.plugin.hyprwinwrap.window({
    class = "cool-retro-term.",
    layer = 0,
    pos_x = 0,
    pos_y = 0,
    size_x = 100,
    size_y = 100
  })
end

-- MAX: toggle its pop-out
hl.bind("CTRL + M", hl.dsp.exec_cmd(
  os.getenv("HOME") .. "/.local/bin/max-toggle"
))

hl.window_rule({
  -- Happ: floating, kept in its own special workspace
  name = "happ-float",
  match = { class = "Happ" },
  float = true,
  pin = false,
  workspace = "special:happ silent",
})

-- Gaming: workspace 3
hl.window_rule({
  name = "gaming-launchers-ws3",
  match = { class = "(net\\.lutris\\.Lutris|net\\.davidotek\\.pupgui2)" },
  float = true,
  -- Centre the window on the screen
  center = true,
  workspace = "3 silent",
})

hl.window_rule({
  -- Windows programs run through Wine (class ends in .exe) open on workspace 3
  name = "wine-windows-ws3",
  match = { class = ".*\\.[Ee][Xx][Ee]", xwayland = true },
  float = true,
  workspace = "3 silent",
})

hl.window_rule({
  -- Steam / Proton games (class starts with steam_app_) open on workspace 3
  name = "proton-games-ws3",
  match = { class = "steam_app_.*" },
  workspace = "3 silent",
})

-- Autostart apps
hl.on("hyprland.start", function()
  -- Start WaySwitch in the system tray
  hl.exec_cmd("wayswitch-gui --tray")
  -- Start the Floorp web browser
  hl.exec_cmd("floorp")
  -- Start the MAX messenger
  hl.exec_cmd("/run/current-system/sw/bin/max")
  -- Start Thunar (file manager) hidden in its special workspace
  hl.exec_cmd("/run/current-system/sw/bin/thunar", { workspace = "special:thunar silent" })
  -- After 3 seconds, run the Telegram toggle script so Telegram starts in the background
  hl.exec_cmd("sleep 3 && " .. os.getenv("HOME") .. "/.local/bin/telegram-toggle")
  -- After 5 seconds, start Happ in the background
  hl.exec_cmd("sleep 5 && " .. os.getenv("HOME") .. "/.local/bin/happ-toggle start")
  -- Run the Thunar dropdown helper in watch mode
  hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/thunar-toggle --watch")
end)

-- Happ and minimize binds
-- Ctrl+H sends the window to the "minimized" workspace; Ctrl+Shift+H brings it back (unminimize script)
hl.bind("CTRL + H", hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
hl.bind("CTRL + SHIFT + H", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/unminimize"))

-- Happ tray click -> toggle special:happ
hl.on("hyprland.start", function()
  hl.exec_cmd("python3 /home/uniarm/happtray.py")
end)

-- Unibook additions
-- Do not scale old X11 apps (avoids blurry text on the 1.5x laptop screen)
hl.config({ xwayland = { force_zero_scaling = true } })
-- Keyboard backlight up / down
hl.bind("XF86KbdBrightnessUp", hl.dsp.exec_cmd("kbdlight up"), { ["repeat"] = true })
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("kbdlight down"), { ["repeat"] = true })

-- Touchpad: two-finger click = right click
hl.config({ input = { touchpad = { clickfinger_behavior = true } } })

-- Elementary Terminal dropdown: Shift + Enter

hl.window_rule({
  -- Terminal in the special:term workspace: floating, full width, 45% of the height, at the top edge
  name = "dropdown-term",
  match = { class = "^io\\.elementary\\.terminal$" },
  workspace = "special:term",
  float = true,
  size = "monitor_w (monitor_h*0.45)",
  move = "0 0",
})

-- Turns OFF the built-in special-workspace animation; the terminal rule below sets its own
hl.animation({ leaf = "specialWorkspace", enabled = false })
hl.window_rule({
  -- The terminal slides in from the top instead of the default animation
  name = "term-anim",
  match = { class = "io.elementary.terminal" },
  animation = "slide top",
})


-- Cmd+D (arrives as CTRL+D via keyd): show desktop / restore windows
hl.bind("CTRL + D", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/show-desktop"))


-- Shift+Enter: new regular Elementary Terminal window

-- Launch a terminal when the special:term workspace is created empty
hl.on("workspace.created", function(ws)
  if not ws.is_empty then return end
  if ws.name ~= "special:term" and ws.addressable_name ~= "special:term" then return end
  hl.exec_cmd("io.elementary.terminal -n")
end)

-- Shift+Enter: Google Keep (Waydroid)
-- hl.bind("SHIFT + Return", hl.dsp.exec_cmd("waydroid app launch com.google.android.keep"))
-- Cmd+Enter: new Elementary Terminal window
hl.bind("CTRL + Return", hl.dsp.exec_cmd("io.elementary.terminal -n"))

-- Keep pop-outs (3 Firefox profiles)
hl.bind("CTRL + K", hl.dsp.exec_cmd("/home/uniarm/.local/bin/keep-popout next"))
-- Escape is also passed to the keep-popout script
hl.bind("Escape", function()
  hl.exec_cmd("/home/uniarm/.local/bin/keep-popout esc")
end)
-- Three-finger horizontal swipe changes workspace
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
-- Touchpad tuning: this pad sends short flicks, so the thresholds are lower than the defaults.
hl.config({
  gestures = {
    -- How far (in pixels) a swipe must travel; smaller = easier to trigger
    workspace_swipe_distance = 150,
    -- Share of that distance below which a released swipe is cancelled
    workspace_swipe_cancel_ratio = 0.25,
    workspace_swipe_min_speed_to_force = 15,
  },
})
-- bcm5974 reports pinch with 2 fingers only; ALT keeps plain pinch-zoom in apps.
hl.gesture({ fingers = 2, direction = "pinchout", mods = "ALT", action = "fullscreen" })
hl.gesture({ fingers = 2, direction = "pinchin", mods = "ALT", action = "float" })

-- Alt + Backspace -> Delete, Alt + Up/Down -> PageUp/PageDown

-- Alt + Backspace -> Delete, Alt + Up/Down -> PageUp/PageDown
hl.bind("ALT + BackSpace", hl.dsp.send_shortcut({ mods = "", key = "Delete" }))
hl.bind("ALT + Up",        hl.dsp.send_shortcut({ mods = "", key = "Prior" }))
hl.bind("ALT + Down",      hl.dsp.send_shortcut({ mods = "", key = "Next" }))

-- Run selected text / files in the dropdown terminal (scripts/run-in-terminal)
-- hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/run-in-terminal --selection"))
-- hl.bind("SUPER + SHIFT + ALT + R", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/run-in-terminal --paste --selection"))

-- Terminal transparency (75% opacity)
hl.window_rule({
  name = "terminal-opacity",
  match = { class = "^io\\.elementary\\.terminal$" },
  opacity = "0.75 0.75",
})

-- hyprbars: titlebar buttons (right to left: close, maximize, minimize)
if hl.plugin.hyprbars ~= nil then
  hl.config({ plugin = { hyprbars = { bar_height = 24, bar_buttons_alignment = "right" } } })
  hl.plugin.hyprbars.add_button({
    bg_color = "rgb(ff5f57)", fg_color = "rgb(ffffff)", size = 12, icon = "x",
    action = "hyprctl dispatch 'hl.dsp.window.close()'",
  })
  hl.plugin.hyprbars.add_button({
    bg_color = "rgb(28c840)", fg_color = "rgb(ffffff)", size = 12, icon = "+",
    action = "hyprctl dispatch fullscreen 1",
  })
  hl.plugin.hyprbars.add_button({
    bg_color = "rgb(febc2e)", fg_color = "rgb(ffffff)", size = 12, icon = "-",
    action = "hyprctl dispatch movetoworkspacesilent special:minimized",
  })
end

-- Sota Connect: always open as a floating window
hl.window_rule({
  name = "sota-connect-float",
  match = { class = "^org\\.interhive\\.sota\\.connect$" },
  float = true,
  center = true,
  size = "430 820",
})
