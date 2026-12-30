local themeSwitcher = require("themes.theme_switcher")

local scrPath = (os.getenv("HOME") or "") .. "/.config/hypr/Scripts"
local mainMod = "SUPER"
local TERMINAL = "kitty"
local EDITOR = "code"
local EXPLORER = "thunar"
local BROWSER = scrPath .. "/browser-launcher.sh"
local WORKSPACE = scrPath .. "/workspace.sh"
local SATTY = scrPath .. "/satty.sh"
local WALLPAPER= scrPath .. "/wallpaper-switcher.sh"
local BTOP = "kitty --class btop -e btop"
local HTOP = "kitty --class htop -e htop"
local SYSTEM_MONITOR = "gnome-system-monitor"

-- Clipboard command (Uses Noctalia panel-toggle)
local CLIPBOARD_CMD = "noctalia msg panel-toggle clipboard"
local NOCTALIA_WALLPAPER = "noctalia msg panel-toggle wallpaper"
local ROG_CMD = "rog-control-center"
local TELEGRAM_CMD = "Telegram"
local WIFI_CMD = "noctalia msg panel-toggle control-center network"

local KEY = {
    -- Windows-like App & Shell Bindings
    LAUNCHER = ("ALT + SPACE"):format(mainMod),       -- Windows Start Menu (Super)
    LAUNCHER_ALT = ("SUPER + SPACE"):format(mainMod),   -- Windows Start Menu (Super)
    LAUNCHER_ALT2 = ("SUPER + S"):format(mainMod),   -- Windows Start Menu (Super)
    EXPLORER = ("%s + E"):format(mainMod),          -- Win + E: File Explorer
    SETTINGS = ("%s + I"):format(mainMod),          -- Win + I: Settings
    LOCK = ("%s + L"):format(mainMod),              -- Win + L: Lock screen
    CLIPBOARD = ("%s + V"):format(mainMod),         -- Win + V: Clipboard history
    TERMINAL = ("%s + RETURN"):format(mainMod),     -- Win + Enter: Terminal
    SYSTEM_MONITOR = ("ALT + SHIFT + Escape"):format(mainMod),
    BTOP = ("CTRL + SHIFT + Escape"):format(mainMod),
    HTOP = ("%s + SHIFT + Escape"):format(mainMod),
    EDITOR = ("%s + C"):format(mainMod),
    BROWSER = ("%s + B"):format(mainMod),
    CHEATSHEET_TOGGLE = ("%s + H"):format(mainMod),
    CONTROL_CENTER = ("%s + A"):format(mainMod),    -- Win + A: Control Center / Action Center
    WALLPAPER = ("%s + W"):format(mainMod),         -- Win + W: Wallpaper selector
    TELEGRAM = ("%s + T"):format(mainMod),          -- Win + T: Telegram
    WIFI = ("%s + CTRL + W"):format(mainMod),      -- Win + Shift + W: WiFi
    ROG = "XF86Launch1",     
    NOCTALIA_WALLPAPER = ("%s + SHIFT + W"):format(mainMod),
    POWER_MENU = ("%s + X"):format(mainMod),
    THEME_TOGGLE = ("%s + Z"):format(mainMod),

    -- Windows Window Management
    CLOSE = "ALT + F4",                             -- Alt + F4: Close active window
    FULLSCREEN = ("%s + up"):format(mainMod),       -- Win + Up: Maximize / Fullscreen
    FULLSCREEN_TOGGLE = ("%s + down"):format(mainMod), -- Win + Shift + Up: Toggle Fullscreen
    FLOAT = ("%s + F"):format(mainMod),          -- Win + Down: Restore / Float window
    MINIMIZE = ("%s + M"):format(mainMod),          -- Win + M: Minimize window

    -- Windows Snapping / Directional Focus
    SNAP_LEFT = ("%s + left"):format(mainMod),      -- Win + Left: Snap / Focus left
    SNAP_RIGHT = ("%s + right"):format(mainMod),    -- Win + Right: Snap / Focus right
    FOCUS_UP = ("%s + ALT + up"):format(mainMod),
    FOCUS_DOWN = ("%s + ALT + down"):format(mainMod),

    -- Window Resizing
    RESIZE_RIGHT = ("%s + SHIFT + right"):format(mainMod),
    RESIZE_LEFT = ("%s + SHIFT + left"):format(mainMod),
    RESIZE_UP = ("%s + SHIFT + up"):format(mainMod),
    RESIZE_DOWN = ("%s + SHIFT + down"):format(mainMod),

    -- Move / Swap Window
    MOVE_SWAP_LEFT = ("%s + SHIFT + CTRL + left"):format(mainMod),
    MOVE_SWAP_RIGHT = ("%s + SHIFT + CTRL + right"):format(mainMod),
    MOVE_SWAP_UP = ("%s + SHIFT + CTRL + up"):format(mainMod),
    MOVE_SWAP_DOWN = ("%s + SHIFT + CTRL + down"):format(mainMod),

    -- Windows Virtual Desktops
    WORKSPACE_TAB = ("%s + tab"):format(mainMod),           -- Win + Tab: Task View / Workspace switcher
    WORKSPACE_NEXT = ("%s + right"):format(mainMod),        -- Win + Ctrl + Right: Next Desktop
    WORKSPACE_PREV = ("%s + left"):format(mainMod),         -- Win + Ctrl + Left: Previous Desktop
    MOVE_TO_NEXT_WORKSPACE = ("%s + CTRL + right"):format(mainMod),
    MOVE_TO_PREV_WORKSPACE = ("%s + CTRL + left"):format  (mainMod),

    -- Mouse Binds
    SCROLL_WORKSPACE_NEXT = ("%s + mouse_down"):format(mainMod),
    SCROLL_WORKSPACE_PREV = ("%s + mouse_up"):format(mainMod),
    MOUSE_DRAG = ("%s + mouse:272"):format(mainMod),
    MOUSE_RESIZE = ("%s + mouse:273"):format(mainMod),
}

-- 1. Applications & Clipboard
hl.bind(KEY.TERMINAL, hl.dsp.exec_cmd(TERMINAL), { description = "Terminal" })
hl.bind("SUPER + grave", hl.dsp.exec_cmd(TERMINAL), { description = "Terminal" })
hl.bind(KEY.EXPLORER, hl.dsp.exec_cmd(EXPLORER), { description = "File manager" })
hl.bind(KEY.EDITOR, hl.dsp.exec_cmd(EDITOR), { description = "Code editor" })
hl.bind(KEY.BROWSER, hl.dsp.exec_cmd(BROWSER), { description = "Browser" })
hl.bind(KEY.CLIPBOARD, hl.dsp.exec_cmd(CLIPBOARD_CMD), { description = "Clipboard manager" })
hl.bind(KEY.TELEGRAM, hl.dsp.exec_cmd(TELEGRAM_CMD), { description = "Telegram" })
hl.bind(KEY.SYSTEM_MONITOR, hl.dsp.exec_cmd(SYSTEM_MONITOR), { description = "System Monitor" })
hl.bind(KEY.BTOP, hl.dsp.exec_cmd(BTOP), { description = "System Monitor" })
hl.bind(KEY.HTOP, hl.dsp.exec_cmd(HTOP), { description = "System Monitor" })

-- 2. Noctalia (Start Menu, Lock, Settings, Cheatsheet, Control Center, Wallpaper)
hl.bind(KEY.LAUNCHER, hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"), { description = "Toggle Start menu / launcher" })
hl.bind(KEY.LAUNCHER_ALT, hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"), { description = "Toggle Start menu / launcher" })  
hl.bind(KEY.LAUNCHER_ALT2, hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"), { description = "Toggle Start menu / launcher" })
hl.bind(KEY.LOCK, hl.dsp.exec_cmd("noctalia msg session lock"), { description = "Lock screen" })
hl.bind(KEY.SETTINGS, hl.dsp.exec_cmd("noctalia msg settings-toggle"), { description = "Toggle settings" })
hl.bind(KEY.CHEATSHEET_TOGGLE, hl.dsp.exec_cmd("noctalia msg panel-toggle kenn/keybind-cheatsheet:cheatsheet"), { description = "Toggle cheatsheet" })
hl.bind(KEY.CONTROL_CENTER, hl.dsp.exec_cmd("noctalia msg panel-toggle control-center"), { description = "Toggle control center" })
hl.bind(KEY.WALLPAPER, hl.dsp.exec_cmd(WALLPAPER), { description = "Toggle wallpaper selector" })
hl.bind(KEY.NOCTALIA_WALLPAPER, hl.dsp.exec_cmd(NOCTALIA_WALLPAPER), { description = "Toggle Noctalia" })
hl.bind(KEY.POWER_MENU, hl.dsp.exec_cmd("noctalia msg panel-toggle session"), { description = "Toggle power / session menu" })
hl.bind(KEY.WIFI, hl.dsp.exec_cmd(WIFI_CMD), { description = "Toggle WiFi / Network" })
hl.bind(KEY.THEME_TOGGLE, function()
    themeSwitcher.toggle()
end, { description = "Toggle dark/light theme" })

-- 3. Window Management (Windows-style)
hl.bind(KEY.CLOSE, hl.dsp.window.close(), { description = "Close window (Alt + F4)" })
hl.bind("SUPER + Q", hl.dsp.window.close(), { description = "Close tab / window" })
hl.bind(KEY.FULLSCREEN, hl.dsp.window.fullscreen(), { description = "Maximize / Fullscreen (Win + Up)" })
hl.bind(KEY.FULLSCREEN_TOGGLE, hl.dsp.window.fullscreen(), { description = "Maximize / Fullscreen (Win + Up)" })
hl.bind(KEY.FLOAT, hl.dsp.window.float({ action = "toggle" }), { description = "Restore / Toggle float (Win + Down)" })
hl.bind(KEY.MINIMIZE, hl.dsp.focus({ workspace = "empty" }), { description = "Show Desktop (Win + D)" })

-- 4. Window Navigation, Layout & Snapping
hl.bind(KEY.SNAP_LEFT, hl.dsp.focus({ direction = "left" }), { description = "Focus / Snap left" })
hl.bind(KEY.SNAP_RIGHT, hl.dsp.focus({ direction = "right" }), { description = "Focus / Snap right" })
hl.bind(KEY.FOCUS_UP, hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(KEY.FOCUS_DOWN, hl.dsp.focus({ direction = "down" }), { description = "Focus down" })

-- Standard Windows Alt + Tab
hl.bind("ALT + tab", hl.dsp.window.cycle_next(), { description = "Cycle windows (Alt + Tab)" })

-- Window Resizing
hl.bind(KEY.RESIZE_RIGHT, hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { description = "Resize window right" })
hl.bind(KEY.RESIZE_LEFT, hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { description = "Resize window left" })
hl.bind(KEY.RESIZE_UP, hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { description = "Resize window up" })
hl.bind(KEY.RESIZE_DOWN, hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { description = "Resize window down" })

-- Window Swapping
hl.bind(KEY.MOVE_SWAP_LEFT, hl.dsp.window.move({ direction = "left" }), { description = "Move window left" })
hl.bind(KEY.MOVE_SWAP_RIGHT, hl.dsp.window.move({ direction = "right" }), { description = "Move window right" })
hl.bind(KEY.MOVE_SWAP_UP, hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
hl.bind(KEY.MOVE_SWAP_DOWN, hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })

-- 5. Screenshots (Snipping Tool & PrintScreen)
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m output"), { description = "Full screen capture (PrtScn)" })
hl.bind("ALT + PRINT", hl.dsp.exec_cmd("HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m window"), { description = "Active window capture (Alt + PrtScn)" })
hl.bind("PRINT", hl.dsp.exec_cmd("HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m region"), { description = "Snipping tool selection (Win + Shift + S)" })

-- 6. Taskbar App / Workspace Switchers (Win + 1..9)
for i = 1, 9 do
    local focusKey = ("%s + %d"):format(mainMod, i)
    local moveKey = ("%s + SHIFT + %d"):format(mainMod, i)
    hl.bind(focusKey, hl.dsp.focus({ workspace = i }), { description = "Workspace " .. i })
    hl.bind(moveKey, hl.dsp.window.move({ workspace = i }), { description = "Move to workspace " .. i })
end
hl.bind(("%s + 0"):format(mainMod), hl.dsp.focus({ workspace = 10 }), { description = "Workspace 10" })
hl.bind(("%s + SHIFT + 0"):format(mainMod), hl.dsp.window.move({ workspace = 10 }), { description = "Move to workspace 10" })

-- 7. Virtual Desktop Navigation (Windows standard)
hl.bind(KEY.WORKSPACE_TAB, hl.dsp.exec_cmd(WORKSPACE .. " next"), { description = "Task View / Desktops (Win + Tab)" })
hl.bind(KEY.WORKSPACE_NEXT, hl.dsp.exec_cmd(WORKSPACE .. " next"), { description = "Next desktop (Win + Ctrl + Right)" })
hl.bind(KEY.WORKSPACE_PREV, hl.dsp.exec_cmd(WORKSPACE .. " prev"), { description = "Previous desktop (Win + Ctrl + Left)" })
hl.bind(KEY.MOVE_TO_NEXT_WORKSPACE, hl.dsp.exec_cmd(WORKSPACE .. " move-next"), { description = "Move window to next desktop" })
hl.bind(KEY.MOVE_TO_PREV_WORKSPACE, hl.dsp.exec_cmd(WORKSPACE .. " move-prev"), { description = "Move window to prev desktop" })

-- 8. Mouse Bindings
hl.bind(KEY.SCROLL_WORKSPACE_NEXT, hl.dsp.exec_cmd(WORKSPACE .. " next"), { description = "Scroll next workspace" })
hl.bind(KEY.SCROLL_WORKSPACE_PREV, hl.dsp.exec_cmd(WORKSPACE .. " prev"), { description = "Scroll prev workspace" })
hl.bind(KEY.MOUSE_DRAG, hl.dsp.window.drag(), { mouse = true, description = "Drag window" })
hl.bind(KEY.MOUSE_RESIZE, hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- 9. Media & Volume Controls
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("noctalia msg media toggle"), { locked = true, description = "Play / Pause" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("noctalia msg media next"), { locked = true, description = "Next track" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("noctalia msg media previous"), { locked = true, description = "Previous track" })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up 5%"), { locked = true, repeating = true, description = "Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down 5%"), { locked = true, repeating = true, description = "Volume down" })

-- 10. Brightness & ASUS ROG Controls
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down 5%"), { locked = true, repeating = true, description = "Brightness down" })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("noctalia msg brightness-up 5%"), { locked = true, repeating = true, description = "Brightness up" })
hl.bind(KEY.ROG, hl.dsp.exec_cmd(ROG_CMD), { description = "ROG Control Center" })

return true
