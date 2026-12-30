local config_dir = (os.getenv("HOME") or "") .. "/.config/hypr"
package.path = table.concat({
    config_dir .. "/?.lua",
    config_dir .. "/?/init.lua",
    package.path,
}, ";")

local importpackage = {
    "monitors",
    "startup",
    "inputs",
    "keybind",
    "windowrules",
    "animations",
    "themes.theme",
    "noctalia",
    "themes.theme_switcher",
}

-- Clear cached modules so they re-execute on reload (ensures binds/rules re-register)
for _, mod in ipairs(importpackage) do
    package.loaded[mod] = nil
end

for _, mod in ipairs(importpackage) do
    require(mod)
end

hl.config({
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master",
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        anr_missed_pings = 5,
        allow_session_lock_restore = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    general = {
        snap = {
            enabled = true,
        },
    },
})


-- For Noctalia Color templates
require("noctalia").apply_theme()
