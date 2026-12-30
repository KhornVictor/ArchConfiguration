hl.config({
    input = {
        kb_layout = "us",
        kb_options = "",
        numlock_by_default = true,
        repeat_delay = 250,
        repeat_rate = 35,

        -- Mouse settings (flat works well for mice)
        accel_profile = "flat",
        sensitivity = 1.0, -- Max range is 1.0 (-1.0 to 1.0)
        scroll_factor = 1.2,

        touchpad = {
            natural_scroll = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            scroll_factor = 1.2,
        },
        special_fallthrough = true,
        follow_mouse = 1,
    },

    -- Target only the touchpad for higher speed and acceleration curve
    device = {
        {
            name = "touchpad", -- Matches device name pattern or exact libinput name
            accel_profile = "adaptive",
            sensitivity = 1.0, -- Tune between 0.0 and 1.0 for desired speed
        },
    },
})
--------------------------------------------------------------------------------
-- Trackpad Gestures (Hyprland Native Lua API - Windows-like Window States)
--------------------------------------------------------------------------------

-- Windows-style step-up:
--   Floating (Windowed) -> Tiled (Normal) -> Fullscreen
local function window_step_up()
    local win = hl.get_active_window()
    if not win then
        return
    end

    if win.fullscreen and win.fullscreen > 0 then
        -- Already fullscreen: keep it fullscreen (don't accidentally toggle off)
        return
    end

    if win.floating then
        -- Floating -> Snap back into tiled layout
        hl.dispatch(hl.dsp.window.float({ action = "unset" }))
    else
        -- Tiled -> Fullscreen
        hl.dispatch(hl.dsp.window.fullscreen({ action = "set" }))
    end
end

-- Windows-style step-down ("Restore Down"):
--   Fullscreen -> Tiled (Normal) -> Friendly Centered Floating Window
local function window_step_down()
    local win = hl.get_active_window()
    if not win then
        return
    end

    if win.fullscreen and win.fullscreen > 0 then
        -- Fullscreen -> Exit fullscreen back to normal/tiled
        hl.dispatch(hl.dsp.window.fullscreen({ action = "unset" }))
        return
    end

    if not win.floating then
        -- Tiled -> Float with a comfortable Windows-like restored size (75%) and center
        hl.dispatch(hl.dsp.window.float({ action = "set" }))
        local mon = win.monitor or hl.get_active_monitor()
        if mon and mon.width and mon.height then
            local scale = (mon.scale and mon.scale > 0) and mon.scale or 1
            local target_w = math.floor((mon.width / scale) * 0.75)
            local target_h = math.floor((mon.height / scale) * 0.75)
            hl.dispatch(hl.dsp.window.resize({ x = target_w, y = target_h, relative = false }))
        end
        hl.dispatch(hl.dsp.window.center())
    else
        -- Already floating -> Re-center window cleanly
        hl.dispatch(hl.dsp.window.center())
    end
end

-- 3-Finger Gestures
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.gesture({
    fingers = 3,
    direction = "pinchout",
    action = window_step_up,
})

hl.gesture({
    fingers = 3,
    direction = "pinchin",
    action = window_step_down,
})

hl.gesture({
    fingers = 3,
    direction = "up",
    action = window_step_up,
})

hl.gesture({
    fingers = 3,
    direction = "down",
    action = window_step_down,
})

-- 4-Finger Gestures: Swipe left / right to change / cycle windows
hl.gesture({
    fingers = 4,
    direction = "right",
    action = function()
        hl.dispatch(hl.dsp.window.cycle_next({ next = true }))
    end,
})

hl.gesture({
    fingers = 4,
    direction = "left",
    action = function()
        hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
    end,
})

-- 4-Finger Gestures: Swipe up to expand (Tile -> Fullscreen), swipe down to restore/float
hl.gesture({
    fingers = 4,
    direction = "up",
    action = window_step_up,
})

hl.gesture({
    fingers = 4,
    direction = "down",
    action = window_step_down,
})
