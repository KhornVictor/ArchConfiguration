#!/usr/bin/env bash
# Apply selected wallpaper

img="$1"
[[ -f "$img" ]] || { echo "commands.sh: not a file: $img" >&2; exit 1; }

# 1. Noctalia desktop shell integration
if pgrep -x noctalia >/dev/null; then
    noctalia msg wallpaper-set "$img"
fi

# 2. awww daemon (if running)
if pgrep -x awww-daemon >/dev/null; then
    awww img "$img" -t outer --transition-duration 1
fi

# 3. Dynamic theming with matugen (if installed)
if command -v matugen >/dev/null; then
    matugen image "$img" 2>/dev/null || true
fi

# 4. Refresh Noctalia templates
if pgrep -x noctalia >/dev/null; then
    noctalia msg templates-apply 2>/dev/null || true
fi

# 5. Desktop notification
# if command -v notify-send >/dev/null; then
#     notify-send -a "Wallpaper Switcher" -i "$img" "Wallpaper Updated" "$(basename "$img")" 2>/dev/null || true
# fi
