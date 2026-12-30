local M = {}

-- Returns true if dark mode is active, false otherwise
function M.is_dark_mode()
    local handle = io.popen("noctalia msg theme-mode-get 2>/dev/null")
    if not handle then
        return false
    end

    local result = handle:read("*a")
    handle:close()

    local mode = result:match("^%s*(.-)%s*$"):lower()
    return mode == "dark"
end

function M.setTheme(mode)
    local target = (mode:lower() == "dark") and "dark" or "light"
    -- Noctalia CLI to switch dark/light theme mode
    os.execute(string.format("noctalia msg theme-mode-set %s", target))

    -- Reload Noctalia theme colors in Hyprland
    package.loaded["noctalia"] = nil
    local ok, noctalia = pcall(require, "noctalia")
    if ok and noctalia and type(noctalia.apply_theme) == "function" then
        noctalia.apply_theme()
    end

    -- Send desktop notification
    os.execute(string.format("notify-send -u low -t 1500 -a 'Noctalia' 'Theme Mode' 'Switched to %s mode' &", target))
end

function M.toggle()
    if M.is_dark_mode() then
        M.setTheme("light")
    else
        M.setTheme("dark")
    end
end

return M
