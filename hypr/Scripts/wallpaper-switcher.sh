#!/usr/bin/env bash
# HyprQuickPaper Wallpaper Switcher Launcher

export PATH="$HOME/.local/bin:$PATH"

if pgrep -f "quickshell.*hyprquickpaper" >/dev/null; then
    pkill -f "quickshell.*hyprquickpaper"
else
    exec quickshell -p "$HOME/.config/quickshell/hyprquickpaper/shell.qml"
fi
